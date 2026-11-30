import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/sync/outbox.dart';
import 'package:hometown_workforce/core/sync/sync_coordinator.dart';
import 'package:hometown_workforce/core/sync/sync_operation.dart';
import 'package:hometown_workforce/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'customers_repository.g.dart';

/// Offline-first customer store. Same local-first contract as jobs: read from
/// Drift, write to Drift first, enqueue the cloud sync (docs/06 Rule 2 + 4).
class CustomersRepository {
  CustomersRepository(this._db, this._outbox, this._ownerUserId);

  static const _uuid = Uuid();
  final AppDatabase _db;
  final Outbox _outbox;
  final String _ownerUserId;

  /// Live stream of this owner's customers, alphabetical by first name.
  Stream<List<Customer>> watchAll() => _db.watchCustomers(_ownerUserId);

  /// Live stream of a single customer by local id (detail screen).
  Stream<Customer?> watchById(int id) => _db.watchCustomerById(id);

  /// Create a customer. Writes to Drift, then enqueues the cloud sync.
  Future<Result<int>> create({
    required String firstName,
    String? lastName,
    String? phone,
    String? email,
    String? address,
    String? notes,
  }) async {
    try {
      final now = DateTime.now();
      final clientId = _uuid.v4();
      final id = await _db.upsertCustomer(
        CustomersCompanion.insert(
          remoteId: Value(clientId),
          ownerUserId: _ownerUserId,
          firstName: firstName,
          lastName: Value(lastName),
          phone: Value(phone),
          email: Value(email),
          address: Value(address),
          notes: Value(notes),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await _outbox.enqueue(SyncOperation.customerCreate, {
        'client_id': clientId,
        'first_name': firstName,
        'last_name': lastName,
        'phone': phone,
        'email': email,
        'address': address,
        'notes': notes,
        'updated_at_ms': now.millisecondsSinceEpoch,
      });
      return Success(id);
    } on Object catch (e, st) {
      Log.e('customers.create failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not save the customer.'),
      );
    }
  }

  /// Update an existing customer from a full row.
  Future<Result<Unit>> update(Customer customer) async {
    try {
      final now = DateTime.now();
      await _db.upsertCustomer(
        customer.copyWith(updatedAt: now).toCompanion(true),
      );
      await _outbox.enqueue(SyncOperation.customerUpdate, {
        'client_id': customer.remoteId,
        'first_name': customer.firstName,
        'last_name': customer.lastName,
        'phone': customer.phone,
        'email': customer.email,
        'address': customer.address,
        'notes': customer.notes,
        'updated_at_ms': now.millisecondsSinceEpoch,
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('customers.update failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not update the customer.'),
      );
    }
  }

  /// Find the customer a parsed message is about, or create them.
  ///
  /// Jason, on pasting a text conversation into the job creator: "The AI wont
  /// pull the person's name, phone number, etc. from the conversation and
  /// populate the that info in the appointment card." It did pull them — the
  /// form just wrote them into the notes as prose, where nothing can dial
  /// them, no other job can find them, and the card still says no customer.
  ///
  /// Matching is by phone, on the last ten digits, so "(228) 555-0142" and
  /// "+12285550142" are the same person and a second job for a regular does
  /// not create a second file. With no phone, an exact full-name match is
  /// used instead — narrower on purpose, since two customers really can share
  /// a first name and merging them would be worse than a duplicate.
  ///
  /// Returns null when there is nothing to go on, so the caller leaves the
  /// customer field alone rather than attaching an empty record.
  Future<int?> findOrCreateFromContact({
    String? name,
    String? phone,
    String? email,
    String? address,
  }) async {
    final cleanName = name?.trim();
    final cleanPhone = phone?.trim();
    if ((cleanName == null || cleanName.isEmpty) &&
        (cleanPhone == null || cleanPhone.isEmpty)) {
      return null;
    }

    try {
      if (cleanPhone != null && cleanPhone.isNotEmpty) {
        final match = await _db.customerByPhoneDigits(_ownerUserId, cleanPhone);
        if (match != null) return match.id;
      }

      if (cleanName != null && cleanName.isNotEmpty) {
        final existing = await _db.watchCustomers(_ownerUserId).first;
        final target = cleanName.toLowerCase();
        for (final c in existing) {
          final full = [
            c.firstName,
            c.lastName ?? '',
          ].join(' ').trim().toLowerCase();
          if (full == target) return c.id;
        }
      }

      // A phone with no name still deserves a record — the number is how the
      // contractor reaches them, and "no name yet" is a fact about the
      // message, not a reason to lose the contact.
      final parts = (cleanName ?? '').split(RegExp(r'\s+'))
        ..removeWhere((p) => p.isEmpty);
      final first = parts.isEmpty ? (cleanPhone ?? '') : parts.first;
      final last = parts.length > 1 ? parts.sublist(1).join(' ') : null;

      final created = await create(
        firstName: first,
        lastName: last,
        phone: cleanPhone,
        email: email?.trim(),
        address: address?.trim(),
      );
      return created.valueOrNull;
    } on Object catch (e, st) {
      Log.e(
        'customers.findOrCreateFromContact failed',
        error: e,
        stackTrace: st,
      );
      return null;
    }
  }

  /// Delete a customer locally and enqueue the cloud delete.
  Future<Result<Unit>> delete(Customer customer) async {
    try {
      await _db.deleteCustomer(customer.id);
      await _outbox.enqueue(SyncOperation.customerDelete, {
        'client_id': customer.remoteId,
        'updated_at_ms': DateTime.now().millisecondsSinceEpoch,
      });
      return const Success(unit);
    } on Object catch (e, st) {
      Log.e('customers.delete failed', error: e, stackTrace: st);
      return const Fail(
        Failure.storage(message: 'Could not delete the customer.'),
      );
    }
  }
}

@riverpod
CustomersRepository customersRepository(Ref ref) {
  return CustomersRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(outboxProvider),
    ref.watch(ownerUserIdProvider),
  );
}

/// Live customer list for the customers screen + new-job customer picker.
///
/// Manual [StreamProvider]: the element type [Customer] is a Drift-generated
/// data class that riverpod_generator cannot emit a provider over.
final StreamProvider<List<Customer>> allCustomersProvider =
    StreamProvider.autoDispose<List<Customer>>(
      (ref) => ref.watch(customersRepositoryProvider).watchAll(),
    );

/// Live single customer by id (detail screen).
final customerByIdProvider = StreamProvider.autoDispose.family<Customer?, int>(
  (ref, id) => ref.watch(customersRepositoryProvider).watchById(id),
);
