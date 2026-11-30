// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'estimates_dao.dart';

// ignore_for_file: type=lint
mixin _$EstimatesDaoMixin on DatabaseAccessor<AppDatabase> {
  $CustomersTable get customers => attachedDatabase.customers;
  $JobsTable get jobs => attachedDatabase.jobs;
  $EstimatesTable get estimates => attachedDatabase.estimates;
  EstimatesDaoManager get managers => EstimatesDaoManager(this);
}

class EstimatesDaoManager {
  final _$EstimatesDaoMixin _db;
  EstimatesDaoManager(this._db);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db.attachedDatabase, _db.customers);
  $$JobsTableTableManager get jobs =>
      $$JobsTableTableManager(_db.attachedDatabase, _db.jobs);
  $$EstimatesTableTableManager get estimates =>
      $$EstimatesTableTableManager(_db.attachedDatabase, _db.estimates);
}
