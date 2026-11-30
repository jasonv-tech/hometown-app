// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mileage_dao.dart';

// ignore_for_file: type=lint
mixin _$MileageDaoMixin on DatabaseAccessor<AppDatabase> {
  $CustomersTable get customers => attachedDatabase.customers;
  $JobsTable get jobs => attachedDatabase.jobs;
  $MileageLogsTable get mileageLogs => attachedDatabase.mileageLogs;
  MileageDaoManager get managers => MileageDaoManager(this);
}

class MileageDaoManager {
  final _$MileageDaoMixin _db;
  MileageDaoManager(this._db);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db.attachedDatabase, _db.customers);
  $$JobsTableTableManager get jobs =>
      $$JobsTableTableManager(_db.attachedDatabase, _db.jobs);
  $$MileageLogsTableTableManager get mileageLogs =>
      $$MileageLogsTableTableManager(_db.attachedDatabase, _db.mileageLogs);
}
