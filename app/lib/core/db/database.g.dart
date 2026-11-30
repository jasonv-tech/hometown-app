// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _firstNameMeta = const VerificationMeta(
    'firstName',
  );
  @override
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
    'first_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta(
    'lastName',
  );
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'last_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _businessNameMeta = const VerificationMeta(
    'businessName',
  );
  @override
  late final GeneratedColumn<String> businessName = GeneratedColumn<String>(
    'business_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<UserRole, String> role =
      GeneratedColumn<String>(
        'role',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<UserRole>($UsersTable.$converterrole);
  @override
  late final GeneratedColumnWithTypeConverter<VerificationStatus, String>
  verificationStatus = GeneratedColumn<String>(
    'verification_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(VerificationStatus.none.name),
  ).withConverter<VerificationStatus>($UsersTable.$converterverificationStatus);
  static const VerificationMeta _telnyxPhoneMeta = const VerificationMeta(
    'telnyxPhone',
  );
  @override
  late final GeneratedColumn<String> telnyxPhone = GeneratedColumn<String>(
    'telnyx_phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serviceAreaZipMeta = const VerificationMeta(
    'serviceAreaZip',
  );
  @override
  late final GeneratedColumn<String> serviceAreaZip = GeneratedColumn<String>(
    'service_area_zip',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serviceRadiusMiMeta = const VerificationMeta(
    'serviceRadiusMi',
  );
  @override
  late final GeneratedColumn<int> serviceRadiusMi = GeneratedColumn<int>(
    'service_radius_mi',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hourlyRateMeta = const VerificationMeta(
    'hourlyRate',
  );
  @override
  late final GeneratedColumn<double> hourlyRate = GeneratedColumn<double>(
    'hourly_rate',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarUrlMeta = const VerificationMeta(
    'avatarUrl',
  );
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
    'avatar_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    firstName,
    lastName,
    email,
    phone,
    businessName,
    role,
    verificationStatus,
    telnyxPhone,
    serviceAreaZip,
    serviceRadiusMi,
    hourlyRate,
    avatarUrl,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('first_name')) {
      context.handle(
        _firstNameMeta,
        firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta),
      );
    } else if (isInserting) {
      context.missing(_firstNameMeta);
    }
    if (data.containsKey('last_name')) {
      context.handle(
        _lastNameMeta,
        lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('business_name')) {
      context.handle(
        _businessNameMeta,
        businessName.isAcceptableOrUnknown(
          data['business_name']!,
          _businessNameMeta,
        ),
      );
    }
    if (data.containsKey('telnyx_phone')) {
      context.handle(
        _telnyxPhoneMeta,
        telnyxPhone.isAcceptableOrUnknown(
          data['telnyx_phone']!,
          _telnyxPhoneMeta,
        ),
      );
    }
    if (data.containsKey('service_area_zip')) {
      context.handle(
        _serviceAreaZipMeta,
        serviceAreaZip.isAcceptableOrUnknown(
          data['service_area_zip']!,
          _serviceAreaZipMeta,
        ),
      );
    }
    if (data.containsKey('service_radius_mi')) {
      context.handle(
        _serviceRadiusMiMeta,
        serviceRadiusMi.isAcceptableOrUnknown(
          data['service_radius_mi']!,
          _serviceRadiusMiMeta,
        ),
      );
    }
    if (data.containsKey('hourly_rate')) {
      context.handle(
        _hourlyRateMeta,
        hourlyRate.isAcceptableOrUnknown(data['hourly_rate']!, _hourlyRateMeta),
      );
    }
    if (data.containsKey('avatar_url')) {
      context.handle(
        _avatarUrlMeta,
        avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      firstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_name'],
      )!,
      lastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_name'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      businessName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_name'],
      ),
      role: $UsersTable.$converterrole.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}role'],
        )!,
      ),
      verificationStatus: $UsersTable.$converterverificationStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}verification_status'],
        )!,
      ),
      telnyxPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telnyx_phone'],
      ),
      serviceAreaZip: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_area_zip'],
      ),
      serviceRadiusMi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}service_radius_mi'],
      ),
      hourlyRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hourly_rate'],
      ),
      avatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_url'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<UserRole, String, String> $converterrole =
      const EnumNameConverter<UserRole>(UserRole.values);
  static JsonTypeConverter2<VerificationStatus, String, String>
  $converterverificationStatus = const EnumNameConverter<VerificationStatus>(
    VerificationStatus.values,
  );
}

class User extends DataClass implements Insertable<User> {
  final int id;
  final String? remoteId;
  final String firstName;
  final String lastName;
  final String? email;
  final String? phone;
  final String? businessName;
  final UserRole role;
  final VerificationStatus verificationStatus;
  final String? telnyxPhone;
  final String? serviceAreaZip;
  final int? serviceRadiusMi;
  final double? hourlyRate;
  final String? avatarUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  const User({
    required this.id,
    this.remoteId,
    required this.firstName,
    required this.lastName,
    this.email,
    this.phone,
    this.businessName,
    required this.role,
    required this.verificationStatus,
    this.telnyxPhone,
    this.serviceAreaZip,
    this.serviceRadiusMi,
    this.hourlyRate,
    this.avatarUrl,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    map['first_name'] = Variable<String>(firstName);
    map['last_name'] = Variable<String>(lastName);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || businessName != null) {
      map['business_name'] = Variable<String>(businessName);
    }
    {
      map['role'] = Variable<String>($UsersTable.$converterrole.toSql(role));
    }
    {
      map['verification_status'] = Variable<String>(
        $UsersTable.$converterverificationStatus.toSql(verificationStatus),
      );
    }
    if (!nullToAbsent || telnyxPhone != null) {
      map['telnyx_phone'] = Variable<String>(telnyxPhone);
    }
    if (!nullToAbsent || serviceAreaZip != null) {
      map['service_area_zip'] = Variable<String>(serviceAreaZip);
    }
    if (!nullToAbsent || serviceRadiusMi != null) {
      map['service_radius_mi'] = Variable<int>(serviceRadiusMi);
    }
    if (!nullToAbsent || hourlyRate != null) {
      map['hourly_rate'] = Variable<double>(hourlyRate);
    }
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      firstName: Value(firstName),
      lastName: Value(lastName),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      businessName: businessName == null && nullToAbsent
          ? const Value.absent()
          : Value(businessName),
      role: Value(role),
      verificationStatus: Value(verificationStatus),
      telnyxPhone: telnyxPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(telnyxPhone),
      serviceAreaZip: serviceAreaZip == null && nullToAbsent
          ? const Value.absent()
          : Value(serviceAreaZip),
      serviceRadiusMi: serviceRadiusMi == null && nullToAbsent
          ? const Value.absent()
          : Value(serviceRadiusMi),
      hourlyRate: hourlyRate == null && nullToAbsent
          ? const Value.absent()
          : Value(hourlyRate),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      firstName: serializer.fromJson<String>(json['firstName']),
      lastName: serializer.fromJson<String>(json['lastName']),
      email: serializer.fromJson<String?>(json['email']),
      phone: serializer.fromJson<String?>(json['phone']),
      businessName: serializer.fromJson<String?>(json['businessName']),
      role: $UsersTable.$converterrole.fromJson(
        serializer.fromJson<String>(json['role']),
      ),
      verificationStatus: $UsersTable.$converterverificationStatus.fromJson(
        serializer.fromJson<String>(json['verificationStatus']),
      ),
      telnyxPhone: serializer.fromJson<String?>(json['telnyxPhone']),
      serviceAreaZip: serializer.fromJson<String?>(json['serviceAreaZip']),
      serviceRadiusMi: serializer.fromJson<int?>(json['serviceRadiusMi']),
      hourlyRate: serializer.fromJson<double?>(json['hourlyRate']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String?>(remoteId),
      'firstName': serializer.toJson<String>(firstName),
      'lastName': serializer.toJson<String>(lastName),
      'email': serializer.toJson<String?>(email),
      'phone': serializer.toJson<String?>(phone),
      'businessName': serializer.toJson<String?>(businessName),
      'role': serializer.toJson<String>(
        $UsersTable.$converterrole.toJson(role),
      ),
      'verificationStatus': serializer.toJson<String>(
        $UsersTable.$converterverificationStatus.toJson(verificationStatus),
      ),
      'telnyxPhone': serializer.toJson<String?>(telnyxPhone),
      'serviceAreaZip': serializer.toJson<String?>(serviceAreaZip),
      'serviceRadiusMi': serializer.toJson<int?>(serviceRadiusMi),
      'hourlyRate': serializer.toJson<double?>(hourlyRate),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  User copyWith({
    int? id,
    Value<String?> remoteId = const Value.absent(),
    String? firstName,
    String? lastName,
    Value<String?> email = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> businessName = const Value.absent(),
    UserRole? role,
    VerificationStatus? verificationStatus,
    Value<String?> telnyxPhone = const Value.absent(),
    Value<String?> serviceAreaZip = const Value.absent(),
    Value<int?> serviceRadiusMi = const Value.absent(),
    Value<double?> hourlyRate = const Value.absent(),
    Value<String?> avatarUrl = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => User(
    id: id ?? this.id,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    email: email.present ? email.value : this.email,
    phone: phone.present ? phone.value : this.phone,
    businessName: businessName.present ? businessName.value : this.businessName,
    role: role ?? this.role,
    verificationStatus: verificationStatus ?? this.verificationStatus,
    telnyxPhone: telnyxPhone.present ? telnyxPhone.value : this.telnyxPhone,
    serviceAreaZip: serviceAreaZip.present
        ? serviceAreaZip.value
        : this.serviceAreaZip,
    serviceRadiusMi: serviceRadiusMi.present
        ? serviceRadiusMi.value
        : this.serviceRadiusMi,
    hourlyRate: hourlyRate.present ? hourlyRate.value : this.hourlyRate,
    avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      email: data.email.present ? data.email.value : this.email,
      phone: data.phone.present ? data.phone.value : this.phone,
      businessName: data.businessName.present
          ? data.businessName.value
          : this.businessName,
      role: data.role.present ? data.role.value : this.role,
      verificationStatus: data.verificationStatus.present
          ? data.verificationStatus.value
          : this.verificationStatus,
      telnyxPhone: data.telnyxPhone.present
          ? data.telnyxPhone.value
          : this.telnyxPhone,
      serviceAreaZip: data.serviceAreaZip.present
          ? data.serviceAreaZip.value
          : this.serviceAreaZip,
      serviceRadiusMi: data.serviceRadiusMi.present
          ? data.serviceRadiusMi.value
          : this.serviceRadiusMi,
      hourlyRate: data.hourlyRate.present
          ? data.hourlyRate.value
          : this.hourlyRate,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('businessName: $businessName, ')
          ..write('role: $role, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('telnyxPhone: $telnyxPhone, ')
          ..write('serviceAreaZip: $serviceAreaZip, ')
          ..write('serviceRadiusMi: $serviceRadiusMi, ')
          ..write('hourlyRate: $hourlyRate, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    firstName,
    lastName,
    email,
    phone,
    businessName,
    role,
    verificationStatus,
    telnyxPhone,
    serviceAreaZip,
    serviceRadiusMi,
    hourlyRate,
    avatarUrl,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.email == this.email &&
          other.phone == this.phone &&
          other.businessName == this.businessName &&
          other.role == this.role &&
          other.verificationStatus == this.verificationStatus &&
          other.telnyxPhone == this.telnyxPhone &&
          other.serviceAreaZip == this.serviceAreaZip &&
          other.serviceRadiusMi == this.serviceRadiusMi &&
          other.hourlyRate == this.hourlyRate &&
          other.avatarUrl == this.avatarUrl &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<int> id;
  final Value<String?> remoteId;
  final Value<String> firstName;
  final Value<String> lastName;
  final Value<String?> email;
  final Value<String?> phone;
  final Value<String?> businessName;
  final Value<UserRole> role;
  final Value<VerificationStatus> verificationStatus;
  final Value<String?> telnyxPhone;
  final Value<String?> serviceAreaZip;
  final Value<int?> serviceRadiusMi;
  final Value<double?> hourlyRate;
  final Value<String?> avatarUrl;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.businessName = const Value.absent(),
    this.role = const Value.absent(),
    this.verificationStatus = const Value.absent(),
    this.telnyxPhone = const Value.absent(),
    this.serviceAreaZip = const Value.absent(),
    this.serviceRadiusMi = const Value.absent(),
    this.hourlyRate = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  UsersCompanion.insert({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    required String firstName,
    this.lastName = const Value.absent(),
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.businessName = const Value.absent(),
    required UserRole role,
    this.verificationStatus = const Value.absent(),
    this.telnyxPhone = const Value.absent(),
    this.serviceAreaZip = const Value.absent(),
    this.serviceRadiusMi = const Value.absent(),
    this.hourlyRate = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : firstName = Value(firstName),
       role = Value(role),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<User> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<String>? email,
    Expression<String>? phone,
    Expression<String>? businessName,
    Expression<String>? role,
    Expression<String>? verificationStatus,
    Expression<String>? telnyxPhone,
    Expression<String>? serviceAreaZip,
    Expression<int>? serviceRadiusMi,
    Expression<double>? hourlyRate,
    Expression<String>? avatarUrl,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (businessName != null) 'business_name': businessName,
      if (role != null) 'role': role,
      if (verificationStatus != null) 'verification_status': verificationStatus,
      if (telnyxPhone != null) 'telnyx_phone': telnyxPhone,
      if (serviceAreaZip != null) 'service_area_zip': serviceAreaZip,
      if (serviceRadiusMi != null) 'service_radius_mi': serviceRadiusMi,
      if (hourlyRate != null) 'hourly_rate': hourlyRate,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UsersCompanion copyWith({
    Value<int>? id,
    Value<String?>? remoteId,
    Value<String>? firstName,
    Value<String>? lastName,
    Value<String?>? email,
    Value<String?>? phone,
    Value<String?>? businessName,
    Value<UserRole>? role,
    Value<VerificationStatus>? verificationStatus,
    Value<String?>? telnyxPhone,
    Value<String?>? serviceAreaZip,
    Value<int?>? serviceRadiusMi,
    Value<double?>? hourlyRate,
    Value<String?>? avatarUrl,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      businessName: businessName ?? this.businessName,
      role: role ?? this.role,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      telnyxPhone: telnyxPhone ?? this.telnyxPhone,
      serviceAreaZip: serviceAreaZip ?? this.serviceAreaZip,
      serviceRadiusMi: serviceRadiusMi ?? this.serviceRadiusMi,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (businessName.present) {
      map['business_name'] = Variable<String>(businessName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(
        $UsersTable.$converterrole.toSql(role.value),
      );
    }
    if (verificationStatus.present) {
      map['verification_status'] = Variable<String>(
        $UsersTable.$converterverificationStatus.toSql(
          verificationStatus.value,
        ),
      );
    }
    if (telnyxPhone.present) {
      map['telnyx_phone'] = Variable<String>(telnyxPhone.value);
    }
    if (serviceAreaZip.present) {
      map['service_area_zip'] = Variable<String>(serviceAreaZip.value);
    }
    if (serviceRadiusMi.present) {
      map['service_radius_mi'] = Variable<int>(serviceRadiusMi.value);
    }
    if (hourlyRate.present) {
      map['hourly_rate'] = Variable<double>(hourlyRate.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('businessName: $businessName, ')
          ..write('role: $role, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('telnyxPhone: $telnyxPhone, ')
          ..write('serviceAreaZip: $serviceAreaZip, ')
          ..write('serviceRadiusMi: $serviceRadiusMi, ')
          ..write('hourlyRate: $hourlyRate, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, Customer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstNameMeta = const VerificationMeta(
    'firstName',
  );
  @override
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
    'first_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta(
    'lastName',
  );
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _smsOptOutMeta = const VerificationMeta(
    'smsOptOut',
  );
  @override
  late final GeneratedColumn<bool> smsOptOut = GeneratedColumn<bool>(
    'sms_opt_out',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sms_opt_out" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    ownerUserId,
    firstName,
    lastName,
    phone,
    email,
    address,
    lat,
    lng,
    notes,
    smsOptOut,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Customer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('first_name')) {
      context.handle(
        _firstNameMeta,
        firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta),
      );
    } else if (isInserting) {
      context.missing(_firstNameMeta);
    }
    if (data.containsKey('last_name')) {
      context.handle(
        _lastNameMeta,
        lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('sms_opt_out')) {
      context.handle(
        _smsOptOutMeta,
        smsOptOut.isAcceptableOrUnknown(data['sms_opt_out']!, _smsOptOutMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Customer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Customer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      firstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_name'],
      )!,
      lastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_name'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      smsOptOut: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sms_opt_out'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }
}

class Customer extends DataClass implements Insertable<Customer> {
  final int id;
  final String? remoteId;
  final String ownerUserId;
  final String firstName;
  final String? lastName;
  final String? phone;
  final String? email;
  final String? address;
  final double? lat;
  final double? lng;
  final String? notes;
  final bool smsOptOut;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Customer({
    required this.id,
    this.remoteId,
    required this.ownerUserId,
    required this.firstName,
    this.lastName,
    this.phone,
    this.email,
    this.address,
    this.lat,
    this.lng,
    this.notes,
    required this.smsOptOut,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['first_name'] = Variable<String>(firstName);
    if (!nullToAbsent || lastName != null) {
      map['last_name'] = Variable<String>(lastName);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['sms_opt_out'] = Variable<bool>(smsOptOut);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      ownerUserId: Value(ownerUserId),
      firstName: Value(firstName),
      lastName: lastName == null && nullToAbsent
          ? const Value.absent()
          : Value(lastName),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      smsOptOut: Value(smsOptOut),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Customer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Customer(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      firstName: serializer.fromJson<String>(json['firstName']),
      lastName: serializer.fromJson<String?>(json['lastName']),
      phone: serializer.fromJson<String?>(json['phone']),
      email: serializer.fromJson<String?>(json['email']),
      address: serializer.fromJson<String?>(json['address']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
      notes: serializer.fromJson<String?>(json['notes']),
      smsOptOut: serializer.fromJson<bool>(json['smsOptOut']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String?>(remoteId),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'firstName': serializer.toJson<String>(firstName),
      'lastName': serializer.toJson<String?>(lastName),
      'phone': serializer.toJson<String?>(phone),
      'email': serializer.toJson<String?>(email),
      'address': serializer.toJson<String?>(address),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
      'notes': serializer.toJson<String?>(notes),
      'smsOptOut': serializer.toJson<bool>(smsOptOut),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Customer copyWith({
    int? id,
    Value<String?> remoteId = const Value.absent(),
    String? ownerUserId,
    String? firstName,
    Value<String?> lastName = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> address = const Value.absent(),
    Value<double?> lat = const Value.absent(),
    Value<double?> lng = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    bool? smsOptOut,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Customer(
    id: id ?? this.id,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    firstName: firstName ?? this.firstName,
    lastName: lastName.present ? lastName.value : this.lastName,
    phone: phone.present ? phone.value : this.phone,
    email: email.present ? email.value : this.email,
    address: address.present ? address.value : this.address,
    lat: lat.present ? lat.value : this.lat,
    lng: lng.present ? lng.value : this.lng,
    notes: notes.present ? notes.value : this.notes,
    smsOptOut: smsOptOut ?? this.smsOptOut,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Customer copyWithCompanion(CustomersCompanion data) {
    return Customer(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      phone: data.phone.present ? data.phone.value : this.phone,
      email: data.email.present ? data.email.value : this.email,
      address: data.address.present ? data.address.value : this.address,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      notes: data.notes.present ? data.notes.value : this.notes,
      smsOptOut: data.smsOptOut.present ? data.smsOptOut.value : this.smsOptOut,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Customer(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('address: $address, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('notes: $notes, ')
          ..write('smsOptOut: $smsOptOut, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    ownerUserId,
    firstName,
    lastName,
    phone,
    email,
    address,
    lat,
    lng,
    notes,
    smsOptOut,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Customer &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.ownerUserId == this.ownerUserId &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.phone == this.phone &&
          other.email == this.email &&
          other.address == this.address &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.notes == this.notes &&
          other.smsOptOut == this.smsOptOut &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CustomersCompanion extends UpdateCompanion<Customer> {
  final Value<int> id;
  final Value<String?> remoteId;
  final Value<String> ownerUserId;
  final Value<String> firstName;
  final Value<String?> lastName;
  final Value<String?> phone;
  final Value<String?> email;
  final Value<String?> address;
  final Value<double?> lat;
  final Value<double?> lng;
  final Value<String?> notes;
  final Value<bool> smsOptOut;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.address = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.notes = const Value.absent(),
    this.smsOptOut = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CustomersCompanion.insert({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    required String ownerUserId,
    required String firstName,
    this.lastName = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.address = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.notes = const Value.absent(),
    this.smsOptOut = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : ownerUserId = Value(ownerUserId),
       firstName = Value(firstName),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Customer> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? ownerUserId,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<String>? phone,
    Expression<String>? email,
    Expression<String>? address,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<String>? notes,
    Expression<bool>? smsOptOut,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (address != null) 'address': address,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (notes != null) 'notes': notes,
      if (smsOptOut != null) 'sms_opt_out': smsOptOut,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CustomersCompanion copyWith({
    Value<int>? id,
    Value<String?>? remoteId,
    Value<String>? ownerUserId,
    Value<String>? firstName,
    Value<String?>? lastName,
    Value<String?>? phone,
    Value<String?>? email,
    Value<String?>? address,
    Value<double?>? lat,
    Value<double?>? lng,
    Value<String?>? notes,
    Value<bool>? smsOptOut,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return CustomersCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      notes: notes ?? this.notes,
      smsOptOut: smsOptOut ?? this.smsOptOut,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (smsOptOut.present) {
      map['sms_opt_out'] = Variable<bool>(smsOptOut.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('address: $address, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('notes: $notes, ')
          ..write('smsOptOut: $smsOptOut, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $JobsTable extends Jobs with TableInfo<$JobsTable, Job> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _appointmentRemoteIdMeta =
      const VerificationMeta('appointmentRemoteId');
  @override
  late final GeneratedColumn<String> appointmentRemoteId =
      GeneratedColumn<String>(
        'appointment_remote_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<int> customerId = GeneratedColumn<int>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES customers (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<JobStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<JobStatus>($JobsTable.$converterstatus);
  static const VerificationMeta _serviceTitleMeta = const VerificationMeta(
    'serviceTitle',
  );
  @override
  late final GeneratedColumn<String> serviceTitle = GeneratedColumn<String>(
    'service_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serviceDescriptionMeta =
      const VerificationMeta('serviceDescription');
  @override
  late final GeneratedColumn<String> serviceDescription =
      GeneratedColumn<String>(
        'service_description',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _serviceIntentMeta = const VerificationMeta(
    'serviceIntent',
  );
  @override
  late final GeneratedColumn<String> serviceIntent = GeneratedColumn<String>(
    'service_intent',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceMinMeta = const VerificationMeta(
    'priceMin',
  );
  @override
  late final GeneratedColumn<double> priceMin = GeneratedColumn<double>(
    'price_min',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceMaxMeta = const VerificationMeta(
    'priceMax',
  );
  @override
  late final GeneratedColumn<double> priceMax = GeneratedColumn<double>(
    'price_max',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _laborTotalMeta = const VerificationMeta(
    'laborTotal',
  );
  @override
  late final GeneratedColumn<double> laborTotal = GeneratedColumn<double>(
    'labor_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _materialsTotalMeta = const VerificationMeta(
    'materialsTotal',
  );
  @override
  late final GeneratedColumn<double> materialsTotal = GeneratedColumn<double>(
    'materials_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _materialsMarkupPctMeta =
      const VerificationMeta('materialsMarkupPct');
  @override
  late final GeneratedColumn<double> materialsMarkupPct =
      GeneratedColumn<double>(
        'materials_markup_pct',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.15),
      );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scheduledAtMeta = const VerificationMeta(
    'scheduledAt',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledAt = GeneratedColumn<DateTime>(
    'scheduled_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathsJsonMeta = const VerificationMeta(
    'photoPathsJson',
  );
  @override
  late final GeneratedColumn<String> photoPathsJson = GeneratedColumn<String>(
    'photo_paths_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tasksJsonMeta = const VerificationMeta(
    'tasksJson',
  );
  @override
  late final GeneratedColumn<String> tasksJson = GeneratedColumn<String>(
    'tasks_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    appointmentRemoteId,
    ownerUserId,
    customerId,
    status,
    serviceTitle,
    serviceDescription,
    serviceIntent,
    priceMin,
    priceMax,
    laborTotal,
    materialsTotal,
    materialsMarkupPct,
    durationMinutes,
    scheduledAt,
    address,
    lat,
    lng,
    notes,
    photoPathsJson,
    tasksJson,
    completedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Job> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('appointment_remote_id')) {
      context.handle(
        _appointmentRemoteIdMeta,
        appointmentRemoteId.isAcceptableOrUnknown(
          data['appointment_remote_id']!,
          _appointmentRemoteIdMeta,
        ),
      );
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('service_title')) {
      context.handle(
        _serviceTitleMeta,
        serviceTitle.isAcceptableOrUnknown(
          data['service_title']!,
          _serviceTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_serviceTitleMeta);
    }
    if (data.containsKey('service_description')) {
      context.handle(
        _serviceDescriptionMeta,
        serviceDescription.isAcceptableOrUnknown(
          data['service_description']!,
          _serviceDescriptionMeta,
        ),
      );
    }
    if (data.containsKey('service_intent')) {
      context.handle(
        _serviceIntentMeta,
        serviceIntent.isAcceptableOrUnknown(
          data['service_intent']!,
          _serviceIntentMeta,
        ),
      );
    }
    if (data.containsKey('price_min')) {
      context.handle(
        _priceMinMeta,
        priceMin.isAcceptableOrUnknown(data['price_min']!, _priceMinMeta),
      );
    }
    if (data.containsKey('price_max')) {
      context.handle(
        _priceMaxMeta,
        priceMax.isAcceptableOrUnknown(data['price_max']!, _priceMaxMeta),
      );
    }
    if (data.containsKey('labor_total')) {
      context.handle(
        _laborTotalMeta,
        laborTotal.isAcceptableOrUnknown(data['labor_total']!, _laborTotalMeta),
      );
    }
    if (data.containsKey('materials_total')) {
      context.handle(
        _materialsTotalMeta,
        materialsTotal.isAcceptableOrUnknown(
          data['materials_total']!,
          _materialsTotalMeta,
        ),
      );
    }
    if (data.containsKey('materials_markup_pct')) {
      context.handle(
        _materialsMarkupPctMeta,
        materialsMarkupPct.isAcceptableOrUnknown(
          data['materials_markup_pct']!,
          _materialsMarkupPctMeta,
        ),
      );
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('scheduled_at')) {
      context.handle(
        _scheduledAtMeta,
        scheduledAt.isAcceptableOrUnknown(
          data['scheduled_at']!,
          _scheduledAtMeta,
        ),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('photo_paths_json')) {
      context.handle(
        _photoPathsJsonMeta,
        photoPathsJson.isAcceptableOrUnknown(
          data['photo_paths_json']!,
          _photoPathsJsonMeta,
        ),
      );
    }
    if (data.containsKey('tasks_json')) {
      context.handle(
        _tasksJsonMeta,
        tasksJson.isAcceptableOrUnknown(data['tasks_json']!, _tasksJsonMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Job map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Job(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      appointmentRemoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appointment_remote_id'],
      ),
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}customer_id'],
      ),
      status: $JobsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      serviceTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_title'],
      )!,
      serviceDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_description'],
      ),
      serviceIntent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_intent'],
      ),
      priceMin: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_min'],
      ),
      priceMax: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_max'],
      ),
      laborTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}labor_total'],
      ),
      materialsTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}materials_total'],
      ),
      materialsMarkupPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}materials_markup_pct'],
      )!,
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      ),
      scheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_at'],
      ),
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      photoPathsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_paths_json'],
      ),
      tasksJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tasks_json'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $JobsTable createAlias(String alias) {
    return $JobsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<JobStatus, String, String> $converterstatus =
      const EnumNameConverter<JobStatus>(JobStatus.values);
}

class Job extends DataClass implements Insertable<Job> {
  final int id;
  final String? remoteId;
  final String? appointmentRemoteId;
  final String ownerUserId;
  final int? customerId;
  final JobStatus status;
  final String serviceTitle;
  final String? serviceDescription;
  final String? serviceIntent;
  final double? priceMin;
  final double? priceMax;
  final double? laborTotal;
  final double? materialsTotal;
  final double materialsMarkupPct;
  final int? durationMinutes;
  final DateTime? scheduledAt;
  final String? address;
  final double? lat;
  final double? lng;
  final String? notes;
  final String? photoPathsJson;
  final String? tasksJson;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Job({
    required this.id,
    this.remoteId,
    this.appointmentRemoteId,
    required this.ownerUserId,
    this.customerId,
    required this.status,
    required this.serviceTitle,
    this.serviceDescription,
    this.serviceIntent,
    this.priceMin,
    this.priceMax,
    this.laborTotal,
    this.materialsTotal,
    required this.materialsMarkupPct,
    this.durationMinutes,
    this.scheduledAt,
    this.address,
    this.lat,
    this.lng,
    this.notes,
    this.photoPathsJson,
    this.tasksJson,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    if (!nullToAbsent || appointmentRemoteId != null) {
      map['appointment_remote_id'] = Variable<String>(appointmentRemoteId);
    }
    map['owner_user_id'] = Variable<String>(ownerUserId);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<int>(customerId);
    }
    {
      map['status'] = Variable<String>(
        $JobsTable.$converterstatus.toSql(status),
      );
    }
    map['service_title'] = Variable<String>(serviceTitle);
    if (!nullToAbsent || serviceDescription != null) {
      map['service_description'] = Variable<String>(serviceDescription);
    }
    if (!nullToAbsent || serviceIntent != null) {
      map['service_intent'] = Variable<String>(serviceIntent);
    }
    if (!nullToAbsent || priceMin != null) {
      map['price_min'] = Variable<double>(priceMin);
    }
    if (!nullToAbsent || priceMax != null) {
      map['price_max'] = Variable<double>(priceMax);
    }
    if (!nullToAbsent || laborTotal != null) {
      map['labor_total'] = Variable<double>(laborTotal);
    }
    if (!nullToAbsent || materialsTotal != null) {
      map['materials_total'] = Variable<double>(materialsTotal);
    }
    map['materials_markup_pct'] = Variable<double>(materialsMarkupPct);
    if (!nullToAbsent || durationMinutes != null) {
      map['duration_minutes'] = Variable<int>(durationMinutes);
    }
    if (!nullToAbsent || scheduledAt != null) {
      map['scheduled_at'] = Variable<DateTime>(scheduledAt);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || photoPathsJson != null) {
      map['photo_paths_json'] = Variable<String>(photoPathsJson);
    }
    if (!nullToAbsent || tasksJson != null) {
      map['tasks_json'] = Variable<String>(tasksJson);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  JobsCompanion toCompanion(bool nullToAbsent) {
    return JobsCompanion(
      id: Value(id),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      appointmentRemoteId: appointmentRemoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(appointmentRemoteId),
      ownerUserId: Value(ownerUserId),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      status: Value(status),
      serviceTitle: Value(serviceTitle),
      serviceDescription: serviceDescription == null && nullToAbsent
          ? const Value.absent()
          : Value(serviceDescription),
      serviceIntent: serviceIntent == null && nullToAbsent
          ? const Value.absent()
          : Value(serviceIntent),
      priceMin: priceMin == null && nullToAbsent
          ? const Value.absent()
          : Value(priceMin),
      priceMax: priceMax == null && nullToAbsent
          ? const Value.absent()
          : Value(priceMax),
      laborTotal: laborTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(laborTotal),
      materialsTotal: materialsTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(materialsTotal),
      materialsMarkupPct: Value(materialsMarkupPct),
      durationMinutes: durationMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMinutes),
      scheduledAt: scheduledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledAt),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      photoPathsJson: photoPathsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPathsJson),
      tasksJson: tasksJson == null && nullToAbsent
          ? const Value.absent()
          : Value(tasksJson),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Job.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Job(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      appointmentRemoteId: serializer.fromJson<String?>(
        json['appointmentRemoteId'],
      ),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      customerId: serializer.fromJson<int?>(json['customerId']),
      status: $JobsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      serviceTitle: serializer.fromJson<String>(json['serviceTitle']),
      serviceDescription: serializer.fromJson<String?>(
        json['serviceDescription'],
      ),
      serviceIntent: serializer.fromJson<String?>(json['serviceIntent']),
      priceMin: serializer.fromJson<double?>(json['priceMin']),
      priceMax: serializer.fromJson<double?>(json['priceMax']),
      laborTotal: serializer.fromJson<double?>(json['laborTotal']),
      materialsTotal: serializer.fromJson<double?>(json['materialsTotal']),
      materialsMarkupPct: serializer.fromJson<double>(
        json['materialsMarkupPct'],
      ),
      durationMinutes: serializer.fromJson<int?>(json['durationMinutes']),
      scheduledAt: serializer.fromJson<DateTime?>(json['scheduledAt']),
      address: serializer.fromJson<String?>(json['address']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
      notes: serializer.fromJson<String?>(json['notes']),
      photoPathsJson: serializer.fromJson<String?>(json['photoPathsJson']),
      tasksJson: serializer.fromJson<String?>(json['tasksJson']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String?>(remoteId),
      'appointmentRemoteId': serializer.toJson<String?>(appointmentRemoteId),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'customerId': serializer.toJson<int?>(customerId),
      'status': serializer.toJson<String>(
        $JobsTable.$converterstatus.toJson(status),
      ),
      'serviceTitle': serializer.toJson<String>(serviceTitle),
      'serviceDescription': serializer.toJson<String?>(serviceDescription),
      'serviceIntent': serializer.toJson<String?>(serviceIntent),
      'priceMin': serializer.toJson<double?>(priceMin),
      'priceMax': serializer.toJson<double?>(priceMax),
      'laborTotal': serializer.toJson<double?>(laborTotal),
      'materialsTotal': serializer.toJson<double?>(materialsTotal),
      'materialsMarkupPct': serializer.toJson<double>(materialsMarkupPct),
      'durationMinutes': serializer.toJson<int?>(durationMinutes),
      'scheduledAt': serializer.toJson<DateTime?>(scheduledAt),
      'address': serializer.toJson<String?>(address),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
      'notes': serializer.toJson<String?>(notes),
      'photoPathsJson': serializer.toJson<String?>(photoPathsJson),
      'tasksJson': serializer.toJson<String?>(tasksJson),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Job copyWith({
    int? id,
    Value<String?> remoteId = const Value.absent(),
    Value<String?> appointmentRemoteId = const Value.absent(),
    String? ownerUserId,
    Value<int?> customerId = const Value.absent(),
    JobStatus? status,
    String? serviceTitle,
    Value<String?> serviceDescription = const Value.absent(),
    Value<String?> serviceIntent = const Value.absent(),
    Value<double?> priceMin = const Value.absent(),
    Value<double?> priceMax = const Value.absent(),
    Value<double?> laborTotal = const Value.absent(),
    Value<double?> materialsTotal = const Value.absent(),
    double? materialsMarkupPct,
    Value<int?> durationMinutes = const Value.absent(),
    Value<DateTime?> scheduledAt = const Value.absent(),
    Value<String?> address = const Value.absent(),
    Value<double?> lat = const Value.absent(),
    Value<double?> lng = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> photoPathsJson = const Value.absent(),
    Value<String?> tasksJson = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Job(
    id: id ?? this.id,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    appointmentRemoteId: appointmentRemoteId.present
        ? appointmentRemoteId.value
        : this.appointmentRemoteId,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    customerId: customerId.present ? customerId.value : this.customerId,
    status: status ?? this.status,
    serviceTitle: serviceTitle ?? this.serviceTitle,
    serviceDescription: serviceDescription.present
        ? serviceDescription.value
        : this.serviceDescription,
    serviceIntent: serviceIntent.present
        ? serviceIntent.value
        : this.serviceIntent,
    priceMin: priceMin.present ? priceMin.value : this.priceMin,
    priceMax: priceMax.present ? priceMax.value : this.priceMax,
    laborTotal: laborTotal.present ? laborTotal.value : this.laborTotal,
    materialsTotal: materialsTotal.present
        ? materialsTotal.value
        : this.materialsTotal,
    materialsMarkupPct: materialsMarkupPct ?? this.materialsMarkupPct,
    durationMinutes: durationMinutes.present
        ? durationMinutes.value
        : this.durationMinutes,
    scheduledAt: scheduledAt.present ? scheduledAt.value : this.scheduledAt,
    address: address.present ? address.value : this.address,
    lat: lat.present ? lat.value : this.lat,
    lng: lng.present ? lng.value : this.lng,
    notes: notes.present ? notes.value : this.notes,
    photoPathsJson: photoPathsJson.present
        ? photoPathsJson.value
        : this.photoPathsJson,
    tasksJson: tasksJson.present ? tasksJson.value : this.tasksJson,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Job copyWithCompanion(JobsCompanion data) {
    return Job(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      appointmentRemoteId: data.appointmentRemoteId.present
          ? data.appointmentRemoteId.value
          : this.appointmentRemoteId,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      status: data.status.present ? data.status.value : this.status,
      serviceTitle: data.serviceTitle.present
          ? data.serviceTitle.value
          : this.serviceTitle,
      serviceDescription: data.serviceDescription.present
          ? data.serviceDescription.value
          : this.serviceDescription,
      serviceIntent: data.serviceIntent.present
          ? data.serviceIntent.value
          : this.serviceIntent,
      priceMin: data.priceMin.present ? data.priceMin.value : this.priceMin,
      priceMax: data.priceMax.present ? data.priceMax.value : this.priceMax,
      laborTotal: data.laborTotal.present
          ? data.laborTotal.value
          : this.laborTotal,
      materialsTotal: data.materialsTotal.present
          ? data.materialsTotal.value
          : this.materialsTotal,
      materialsMarkupPct: data.materialsMarkupPct.present
          ? data.materialsMarkupPct.value
          : this.materialsMarkupPct,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      scheduledAt: data.scheduledAt.present
          ? data.scheduledAt.value
          : this.scheduledAt,
      address: data.address.present ? data.address.value : this.address,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      notes: data.notes.present ? data.notes.value : this.notes,
      photoPathsJson: data.photoPathsJson.present
          ? data.photoPathsJson.value
          : this.photoPathsJson,
      tasksJson: data.tasksJson.present ? data.tasksJson.value : this.tasksJson,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Job(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('appointmentRemoteId: $appointmentRemoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('customerId: $customerId, ')
          ..write('status: $status, ')
          ..write('serviceTitle: $serviceTitle, ')
          ..write('serviceDescription: $serviceDescription, ')
          ..write('serviceIntent: $serviceIntent, ')
          ..write('priceMin: $priceMin, ')
          ..write('priceMax: $priceMax, ')
          ..write('laborTotal: $laborTotal, ')
          ..write('materialsTotal: $materialsTotal, ')
          ..write('materialsMarkupPct: $materialsMarkupPct, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('address: $address, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('notes: $notes, ')
          ..write('photoPathsJson: $photoPathsJson, ')
          ..write('tasksJson: $tasksJson, ')
          ..write('completedAt: $completedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    remoteId,
    appointmentRemoteId,
    ownerUserId,
    customerId,
    status,
    serviceTitle,
    serviceDescription,
    serviceIntent,
    priceMin,
    priceMax,
    laborTotal,
    materialsTotal,
    materialsMarkupPct,
    durationMinutes,
    scheduledAt,
    address,
    lat,
    lng,
    notes,
    photoPathsJson,
    tasksJson,
    completedAt,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Job &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.appointmentRemoteId == this.appointmentRemoteId &&
          other.ownerUserId == this.ownerUserId &&
          other.customerId == this.customerId &&
          other.status == this.status &&
          other.serviceTitle == this.serviceTitle &&
          other.serviceDescription == this.serviceDescription &&
          other.serviceIntent == this.serviceIntent &&
          other.priceMin == this.priceMin &&
          other.priceMax == this.priceMax &&
          other.laborTotal == this.laborTotal &&
          other.materialsTotal == this.materialsTotal &&
          other.materialsMarkupPct == this.materialsMarkupPct &&
          other.durationMinutes == this.durationMinutes &&
          other.scheduledAt == this.scheduledAt &&
          other.address == this.address &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.notes == this.notes &&
          other.photoPathsJson == this.photoPathsJson &&
          other.tasksJson == this.tasksJson &&
          other.completedAt == this.completedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class JobsCompanion extends UpdateCompanion<Job> {
  final Value<int> id;
  final Value<String?> remoteId;
  final Value<String?> appointmentRemoteId;
  final Value<String> ownerUserId;
  final Value<int?> customerId;
  final Value<JobStatus> status;
  final Value<String> serviceTitle;
  final Value<String?> serviceDescription;
  final Value<String?> serviceIntent;
  final Value<double?> priceMin;
  final Value<double?> priceMax;
  final Value<double?> laborTotal;
  final Value<double?> materialsTotal;
  final Value<double> materialsMarkupPct;
  final Value<int?> durationMinutes;
  final Value<DateTime?> scheduledAt;
  final Value<String?> address;
  final Value<double?> lat;
  final Value<double?> lng;
  final Value<String?> notes;
  final Value<String?> photoPathsJson;
  final Value<String?> tasksJson;
  final Value<DateTime?> completedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const JobsCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.appointmentRemoteId = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.status = const Value.absent(),
    this.serviceTitle = const Value.absent(),
    this.serviceDescription = const Value.absent(),
    this.serviceIntent = const Value.absent(),
    this.priceMin = const Value.absent(),
    this.priceMax = const Value.absent(),
    this.laborTotal = const Value.absent(),
    this.materialsTotal = const Value.absent(),
    this.materialsMarkupPct = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.address = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.notes = const Value.absent(),
    this.photoPathsJson = const Value.absent(),
    this.tasksJson = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  JobsCompanion.insert({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.appointmentRemoteId = const Value.absent(),
    required String ownerUserId,
    this.customerId = const Value.absent(),
    required JobStatus status,
    required String serviceTitle,
    this.serviceDescription = const Value.absent(),
    this.serviceIntent = const Value.absent(),
    this.priceMin = const Value.absent(),
    this.priceMax = const Value.absent(),
    this.laborTotal = const Value.absent(),
    this.materialsTotal = const Value.absent(),
    this.materialsMarkupPct = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.address = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.notes = const Value.absent(),
    this.photoPathsJson = const Value.absent(),
    this.tasksJson = const Value.absent(),
    this.completedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : ownerUserId = Value(ownerUserId),
       status = Value(status),
       serviceTitle = Value(serviceTitle),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Job> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? appointmentRemoteId,
    Expression<String>? ownerUserId,
    Expression<int>? customerId,
    Expression<String>? status,
    Expression<String>? serviceTitle,
    Expression<String>? serviceDescription,
    Expression<String>? serviceIntent,
    Expression<double>? priceMin,
    Expression<double>? priceMax,
    Expression<double>? laborTotal,
    Expression<double>? materialsTotal,
    Expression<double>? materialsMarkupPct,
    Expression<int>? durationMinutes,
    Expression<DateTime>? scheduledAt,
    Expression<String>? address,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<String>? notes,
    Expression<String>? photoPathsJson,
    Expression<String>? tasksJson,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (appointmentRemoteId != null)
        'appointment_remote_id': appointmentRemoteId,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (customerId != null) 'customer_id': customerId,
      if (status != null) 'status': status,
      if (serviceTitle != null) 'service_title': serviceTitle,
      if (serviceDescription != null) 'service_description': serviceDescription,
      if (serviceIntent != null) 'service_intent': serviceIntent,
      if (priceMin != null) 'price_min': priceMin,
      if (priceMax != null) 'price_max': priceMax,
      if (laborTotal != null) 'labor_total': laborTotal,
      if (materialsTotal != null) 'materials_total': materialsTotal,
      if (materialsMarkupPct != null)
        'materials_markup_pct': materialsMarkupPct,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (address != null) 'address': address,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (notes != null) 'notes': notes,
      if (photoPathsJson != null) 'photo_paths_json': photoPathsJson,
      if (tasksJson != null) 'tasks_json': tasksJson,
      if (completedAt != null) 'completed_at': completedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  JobsCompanion copyWith({
    Value<int>? id,
    Value<String?>? remoteId,
    Value<String?>? appointmentRemoteId,
    Value<String>? ownerUserId,
    Value<int?>? customerId,
    Value<JobStatus>? status,
    Value<String>? serviceTitle,
    Value<String?>? serviceDescription,
    Value<String?>? serviceIntent,
    Value<double?>? priceMin,
    Value<double?>? priceMax,
    Value<double?>? laborTotal,
    Value<double?>? materialsTotal,
    Value<double>? materialsMarkupPct,
    Value<int?>? durationMinutes,
    Value<DateTime?>? scheduledAt,
    Value<String?>? address,
    Value<double?>? lat,
    Value<double?>? lng,
    Value<String?>? notes,
    Value<String?>? photoPathsJson,
    Value<String?>? tasksJson,
    Value<DateTime?>? completedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return JobsCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      appointmentRemoteId: appointmentRemoteId ?? this.appointmentRemoteId,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      customerId: customerId ?? this.customerId,
      status: status ?? this.status,
      serviceTitle: serviceTitle ?? this.serviceTitle,
      serviceDescription: serviceDescription ?? this.serviceDescription,
      serviceIntent: serviceIntent ?? this.serviceIntent,
      priceMin: priceMin ?? this.priceMin,
      priceMax: priceMax ?? this.priceMax,
      laborTotal: laborTotal ?? this.laborTotal,
      materialsTotal: materialsTotal ?? this.materialsTotal,
      materialsMarkupPct: materialsMarkupPct ?? this.materialsMarkupPct,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      address: address ?? this.address,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      notes: notes ?? this.notes,
      photoPathsJson: photoPathsJson ?? this.photoPathsJson,
      tasksJson: tasksJson ?? this.tasksJson,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (appointmentRemoteId.present) {
      map['appointment_remote_id'] = Variable<String>(
        appointmentRemoteId.value,
      );
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<int>(customerId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $JobsTable.$converterstatus.toSql(status.value),
      );
    }
    if (serviceTitle.present) {
      map['service_title'] = Variable<String>(serviceTitle.value);
    }
    if (serviceDescription.present) {
      map['service_description'] = Variable<String>(serviceDescription.value);
    }
    if (serviceIntent.present) {
      map['service_intent'] = Variable<String>(serviceIntent.value);
    }
    if (priceMin.present) {
      map['price_min'] = Variable<double>(priceMin.value);
    }
    if (priceMax.present) {
      map['price_max'] = Variable<double>(priceMax.value);
    }
    if (laborTotal.present) {
      map['labor_total'] = Variable<double>(laborTotal.value);
    }
    if (materialsTotal.present) {
      map['materials_total'] = Variable<double>(materialsTotal.value);
    }
    if (materialsMarkupPct.present) {
      map['materials_markup_pct'] = Variable<double>(materialsMarkupPct.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<DateTime>(scheduledAt.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (photoPathsJson.present) {
      map['photo_paths_json'] = Variable<String>(photoPathsJson.value);
    }
    if (tasksJson.present) {
      map['tasks_json'] = Variable<String>(tasksJson.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JobsCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('appointmentRemoteId: $appointmentRemoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('customerId: $customerId, ')
          ..write('status: $status, ')
          ..write('serviceTitle: $serviceTitle, ')
          ..write('serviceDescription: $serviceDescription, ')
          ..write('serviceIntent: $serviceIntent, ')
          ..write('priceMin: $priceMin, ')
          ..write('priceMax: $priceMax, ')
          ..write('laborTotal: $laborTotal, ')
          ..write('materialsTotal: $materialsTotal, ')
          ..write('materialsMarkupPct: $materialsMarkupPct, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('address: $address, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('notes: $notes, ')
          ..write('photoPathsJson: $photoPathsJson, ')
          ..write('tasksJson: $tasksJson, ')
          ..write('completedAt: $completedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ChatThreadsTable extends ChatThreads
    with TableInfo<$ChatThreadsTable, ChatThread> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatThreadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<int> customerId = GeneratedColumn<int>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES customers (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ThreadSource, String> sourceType =
      GeneratedColumn<String>(
        'source_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ThreadSource>($ChatThreadsTable.$convertersourceType);
  static const VerificationMeta _sourceNumberMeta = const VerificationMeta(
    'sourceNumber',
  );
  @override
  late final GeneratedColumn<String> sourceNumber = GeneratedColumn<String>(
    'source_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customerPhoneMeta = const VerificationMeta(
    'customerPhone',
  );
  @override
  late final GeneratedColumn<String> customerPhone = GeneratedColumn<String>(
    'customer_phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isAiActiveMeta = const VerificationMeta(
    'isAiActive',
  );
  @override
  late final GeneratedColumn<bool> isAiActive = GeneratedColumn<bool>(
    'is_ai_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_ai_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isDirectMeta = const VerificationMeta(
    'isDirect',
  );
  @override
  late final GeneratedColumn<bool> isDirect = GeneratedColumn<bool>(
    'is_direct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_direct" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ThreadStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(ThreadStatus.open.name),
      ).withConverter<ThreadStatus>($ChatThreadsTable.$converterstatus);
  static const VerificationMeta _pinnedJobIdMeta = const VerificationMeta(
    'pinnedJobId',
  );
  @override
  late final GeneratedColumn<int> pinnedJobId = GeneratedColumn<int>(
    'pinned_job_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unreadCountMeta = const VerificationMeta(
    'unreadCount',
  );
  @override
  late final GeneratedColumn<int> unreadCount = GeneratedColumn<int>(
    'unread_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastMessageAtMeta = const VerificationMeta(
    'lastMessageAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastMessageAt =
      GeneratedColumn<DateTime>(
        'last_message_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastMessagePreviewMeta =
      const VerificationMeta('lastMessagePreview');
  @override
  late final GeneratedColumn<String> lastMessagePreview =
      GeneratedColumn<String>(
        'last_message_preview',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastMessageMineMeta = const VerificationMeta(
    'lastMessageMine',
  );
  @override
  late final GeneratedColumn<bool> lastMessageMine = GeneratedColumn<bool>(
    'last_message_mine',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("last_message_mine" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _appointmentAtMeta = const VerificationMeta(
    'appointmentAt',
  );
  @override
  late final GeneratedColumn<DateTime> appointmentAt =
      GeneratedColumn<DateTime>(
        'appointment_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _appointmentStatusMeta = const VerificationMeta(
    'appointmentStatus',
  );
  @override
  late final GeneratedColumn<String> appointmentStatus =
      GeneratedColumn<String>(
        'appointment_status',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _apptServiceTitleMeta = const VerificationMeta(
    'apptServiceTitle',
  );
  @override
  late final GeneratedColumn<String> apptServiceTitle = GeneratedColumn<String>(
    'appt_service_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _apptPriceRangeMeta = const VerificationMeta(
    'apptPriceRange',
  );
  @override
  late final GeneratedColumn<String> apptPriceRange = GeneratedColumn<String>(
    'appt_price_range',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _apptCustomerNameMeta = const VerificationMeta(
    'apptCustomerName',
  );
  @override
  late final GeneratedColumn<String> apptCustomerName = GeneratedColumn<String>(
    'appt_customer_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _apptAddressMeta = const VerificationMeta(
    'apptAddress',
  );
  @override
  late final GeneratedColumn<String> apptAddress = GeneratedColumn<String>(
    'appt_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _apptRemoteIdMeta = const VerificationMeta(
    'apptRemoteId',
  );
  @override
  late final GeneratedColumn<String> apptRemoteId = GeneratedColumn<String>(
    'appt_remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _apptListJsonMeta = const VerificationMeta(
    'apptListJson',
  );
  @override
  late final GeneratedColumn<String> apptListJson = GeneratedColumn<String>(
    'appt_list_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _mutedMeta = const VerificationMeta('muted');
  @override
  late final GeneratedColumn<bool> muted = GeneratedColumn<bool>(
    'muted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("muted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _surfaceMeta = const VerificationMeta(
    'surface',
  );
  @override
  late final GeneratedColumn<String> surface = GeneratedColumn<String>(
    'surface',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    ownerUserId,
    customerId,
    sourceType,
    sourceNumber,
    customerPhone,
    isAiActive,
    isDirect,
    status,
    pinnedJobId,
    unreadCount,
    lastMessageAt,
    lastMessagePreview,
    lastMessageMine,
    appointmentAt,
    appointmentStatus,
    apptServiceTitle,
    apptPriceRange,
    apptCustomerName,
    apptAddress,
    apptRemoteId,
    apptListJson,
    pinned,
    muted,
    surface,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_threads';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatThread> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('source_number')) {
      context.handle(
        _sourceNumberMeta,
        sourceNumber.isAcceptableOrUnknown(
          data['source_number']!,
          _sourceNumberMeta,
        ),
      );
    }
    if (data.containsKey('customer_phone')) {
      context.handle(
        _customerPhoneMeta,
        customerPhone.isAcceptableOrUnknown(
          data['customer_phone']!,
          _customerPhoneMeta,
        ),
      );
    }
    if (data.containsKey('is_ai_active')) {
      context.handle(
        _isAiActiveMeta,
        isAiActive.isAcceptableOrUnknown(
          data['is_ai_active']!,
          _isAiActiveMeta,
        ),
      );
    }
    if (data.containsKey('is_direct')) {
      context.handle(
        _isDirectMeta,
        isDirect.isAcceptableOrUnknown(data['is_direct']!, _isDirectMeta),
      );
    }
    if (data.containsKey('pinned_job_id')) {
      context.handle(
        _pinnedJobIdMeta,
        pinnedJobId.isAcceptableOrUnknown(
          data['pinned_job_id']!,
          _pinnedJobIdMeta,
        ),
      );
    }
    if (data.containsKey('unread_count')) {
      context.handle(
        _unreadCountMeta,
        unreadCount.isAcceptableOrUnknown(
          data['unread_count']!,
          _unreadCountMeta,
        ),
      );
    }
    if (data.containsKey('last_message_at')) {
      context.handle(
        _lastMessageAtMeta,
        lastMessageAt.isAcceptableOrUnknown(
          data['last_message_at']!,
          _lastMessageAtMeta,
        ),
      );
    }
    if (data.containsKey('last_message_preview')) {
      context.handle(
        _lastMessagePreviewMeta,
        lastMessagePreview.isAcceptableOrUnknown(
          data['last_message_preview']!,
          _lastMessagePreviewMeta,
        ),
      );
    }
    if (data.containsKey('last_message_mine')) {
      context.handle(
        _lastMessageMineMeta,
        lastMessageMine.isAcceptableOrUnknown(
          data['last_message_mine']!,
          _lastMessageMineMeta,
        ),
      );
    }
    if (data.containsKey('appointment_at')) {
      context.handle(
        _appointmentAtMeta,
        appointmentAt.isAcceptableOrUnknown(
          data['appointment_at']!,
          _appointmentAtMeta,
        ),
      );
    }
    if (data.containsKey('appointment_status')) {
      context.handle(
        _appointmentStatusMeta,
        appointmentStatus.isAcceptableOrUnknown(
          data['appointment_status']!,
          _appointmentStatusMeta,
        ),
      );
    }
    if (data.containsKey('appt_service_title')) {
      context.handle(
        _apptServiceTitleMeta,
        apptServiceTitle.isAcceptableOrUnknown(
          data['appt_service_title']!,
          _apptServiceTitleMeta,
        ),
      );
    }
    if (data.containsKey('appt_price_range')) {
      context.handle(
        _apptPriceRangeMeta,
        apptPriceRange.isAcceptableOrUnknown(
          data['appt_price_range']!,
          _apptPriceRangeMeta,
        ),
      );
    }
    if (data.containsKey('appt_customer_name')) {
      context.handle(
        _apptCustomerNameMeta,
        apptCustomerName.isAcceptableOrUnknown(
          data['appt_customer_name']!,
          _apptCustomerNameMeta,
        ),
      );
    }
    if (data.containsKey('appt_address')) {
      context.handle(
        _apptAddressMeta,
        apptAddress.isAcceptableOrUnknown(
          data['appt_address']!,
          _apptAddressMeta,
        ),
      );
    }
    if (data.containsKey('appt_remote_id')) {
      context.handle(
        _apptRemoteIdMeta,
        apptRemoteId.isAcceptableOrUnknown(
          data['appt_remote_id']!,
          _apptRemoteIdMeta,
        ),
      );
    }
    if (data.containsKey('appt_list_json')) {
      context.handle(
        _apptListJsonMeta,
        apptListJson.isAcceptableOrUnknown(
          data['appt_list_json']!,
          _apptListJsonMeta,
        ),
      );
    }
    if (data.containsKey('pinned')) {
      context.handle(
        _pinnedMeta,
        pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta),
      );
    }
    if (data.containsKey('muted')) {
      context.handle(
        _mutedMeta,
        muted.isAcceptableOrUnknown(data['muted']!, _mutedMeta),
      );
    }
    if (data.containsKey('surface')) {
      context.handle(
        _surfaceMeta,
        surface.isAcceptableOrUnknown(data['surface']!, _surfaceMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatThread map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatThread(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}customer_id'],
      ),
      sourceType: $ChatThreadsTable.$convertersourceType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source_type'],
        )!,
      ),
      sourceNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_number'],
      ),
      customerPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_phone'],
      ),
      isAiActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_ai_active'],
      )!,
      isDirect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_direct'],
      )!,
      status: $ChatThreadsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      pinnedJobId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pinned_job_id'],
      ),
      unreadCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unread_count'],
      )!,
      lastMessageAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_message_at'],
      ),
      lastMessagePreview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_message_preview'],
      ),
      lastMessageMine: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}last_message_mine'],
      )!,
      appointmentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}appointment_at'],
      ),
      appointmentStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appointment_status'],
      ),
      apptServiceTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appt_service_title'],
      ),
      apptPriceRange: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appt_price_range'],
      ),
      apptCustomerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appt_customer_name'],
      ),
      apptAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appt_address'],
      ),
      apptRemoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appt_remote_id'],
      ),
      apptListJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appt_list_json'],
      ),
      pinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pinned'],
      )!,
      muted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}muted'],
      )!,
      surface: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}surface'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ChatThreadsTable createAlias(String alias) {
    return $ChatThreadsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ThreadSource, String, String> $convertersourceType =
      const EnumNameConverter<ThreadSource>(ThreadSource.values);
  static JsonTypeConverter2<ThreadStatus, String, String> $converterstatus =
      const EnumNameConverter<ThreadStatus>(ThreadStatus.values);
}

class ChatThread extends DataClass implements Insertable<ChatThread> {
  final int id;
  final String? remoteId;
  final String ownerUserId;
  final int? customerId;
  final ThreadSource sourceType;

  /// What the conversation is titled with — a name once we know one, so it is
  /// NOT a phone number despite the name. Use [customerPhone] to call someone.
  final String? sourceNumber;

  /// v18: the customer's actual number, kept apart from the title so tapping
  /// "Call" dials instead of trying to dial their name.
  final String? customerPhone;
  final bool isAiActive;

  /// A 1:1 direct message (pro-to-pro or person-to-person), not an AI or
  /// appointment chat — so the conversation hides the AI take-over control.
  final bool isDirect;
  final ThreadStatus status;
  final int? pinnedJobId;
  final int unreadCount;
  final DateTime? lastMessageAt;

  /// One-line preview of the most recent message, for the thread list (so it
  /// reads like a real messaging inbox instead of just a name + date).
  final String? lastMessagePreview;

  /// Whether the last message was sent by the account owner (drives the
  /// "You: …" prefix and read-receipt ticks in the list).
  final bool lastMessageMine;

  /// Scheduled time of the linked appointment, when the thread has one.
  /// Powers the appointment chip and the "by appointment date" sort.
  final DateTime? appointmentAt;
  final String? appointmentStatus;

  /// Appointment snapshot: service name, price range, customer display name and
  /// service address. Populated by _upsertThread when the backend thread
  /// carries an appointment object — lets MessengerJobCard + the in-chat pinned
  /// context (incl. its map) render without a local Job row.
  final String? apptServiceTitle;
  final String? apptPriceRange;
  final String? apptCustomerName;
  final String? apptAddress;
  final String? apptRemoteId;

  /// JSON array of the customer's ACTIVE appointments when there's more than
  /// one, mirrored from the backend's thread.appointments[]. Powers the
  /// swipeable multi-job carousel in the chat. Null/empty = single appointment
  /// (use the appt* snapshot fields above).
  final String? apptListJson;

  /// Inbox organization (device-local, like a real messenger): pinned threads
  /// sort to the top; muted threads suppress notifications.
  final bool pinned;
  final bool muted;

  /// Which surface this thread belongs to for the owner ('contractor' /
  /// 'client'), set from the server's index. Keeps a dual-profile user's
  /// contractor inbox and customer inbox separate — the inbox filters by the
  /// active surface so the two never mix.
  final String? surface;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ChatThread({
    required this.id,
    this.remoteId,
    required this.ownerUserId,
    this.customerId,
    required this.sourceType,
    this.sourceNumber,
    this.customerPhone,
    required this.isAiActive,
    required this.isDirect,
    required this.status,
    this.pinnedJobId,
    required this.unreadCount,
    this.lastMessageAt,
    this.lastMessagePreview,
    required this.lastMessageMine,
    this.appointmentAt,
    this.appointmentStatus,
    this.apptServiceTitle,
    this.apptPriceRange,
    this.apptCustomerName,
    this.apptAddress,
    this.apptRemoteId,
    this.apptListJson,
    required this.pinned,
    required this.muted,
    this.surface,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    map['owner_user_id'] = Variable<String>(ownerUserId);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<int>(customerId);
    }
    {
      map['source_type'] = Variable<String>(
        $ChatThreadsTable.$convertersourceType.toSql(sourceType),
      );
    }
    if (!nullToAbsent || sourceNumber != null) {
      map['source_number'] = Variable<String>(sourceNumber);
    }
    if (!nullToAbsent || customerPhone != null) {
      map['customer_phone'] = Variable<String>(customerPhone);
    }
    map['is_ai_active'] = Variable<bool>(isAiActive);
    map['is_direct'] = Variable<bool>(isDirect);
    {
      map['status'] = Variable<String>(
        $ChatThreadsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || pinnedJobId != null) {
      map['pinned_job_id'] = Variable<int>(pinnedJobId);
    }
    map['unread_count'] = Variable<int>(unreadCount);
    if (!nullToAbsent || lastMessageAt != null) {
      map['last_message_at'] = Variable<DateTime>(lastMessageAt);
    }
    if (!nullToAbsent || lastMessagePreview != null) {
      map['last_message_preview'] = Variable<String>(lastMessagePreview);
    }
    map['last_message_mine'] = Variable<bool>(lastMessageMine);
    if (!nullToAbsent || appointmentAt != null) {
      map['appointment_at'] = Variable<DateTime>(appointmentAt);
    }
    if (!nullToAbsent || appointmentStatus != null) {
      map['appointment_status'] = Variable<String>(appointmentStatus);
    }
    if (!nullToAbsent || apptServiceTitle != null) {
      map['appt_service_title'] = Variable<String>(apptServiceTitle);
    }
    if (!nullToAbsent || apptPriceRange != null) {
      map['appt_price_range'] = Variable<String>(apptPriceRange);
    }
    if (!nullToAbsent || apptCustomerName != null) {
      map['appt_customer_name'] = Variable<String>(apptCustomerName);
    }
    if (!nullToAbsent || apptAddress != null) {
      map['appt_address'] = Variable<String>(apptAddress);
    }
    if (!nullToAbsent || apptRemoteId != null) {
      map['appt_remote_id'] = Variable<String>(apptRemoteId);
    }
    if (!nullToAbsent || apptListJson != null) {
      map['appt_list_json'] = Variable<String>(apptListJson);
    }
    map['pinned'] = Variable<bool>(pinned);
    map['muted'] = Variable<bool>(muted);
    if (!nullToAbsent || surface != null) {
      map['surface'] = Variable<String>(surface);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ChatThreadsCompanion toCompanion(bool nullToAbsent) {
    return ChatThreadsCompanion(
      id: Value(id),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      ownerUserId: Value(ownerUserId),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      sourceType: Value(sourceType),
      sourceNumber: sourceNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceNumber),
      customerPhone: customerPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(customerPhone),
      isAiActive: Value(isAiActive),
      isDirect: Value(isDirect),
      status: Value(status),
      pinnedJobId: pinnedJobId == null && nullToAbsent
          ? const Value.absent()
          : Value(pinnedJobId),
      unreadCount: Value(unreadCount),
      lastMessageAt: lastMessageAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastMessageAt),
      lastMessagePreview: lastMessagePreview == null && nullToAbsent
          ? const Value.absent()
          : Value(lastMessagePreview),
      lastMessageMine: Value(lastMessageMine),
      appointmentAt: appointmentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(appointmentAt),
      appointmentStatus: appointmentStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(appointmentStatus),
      apptServiceTitle: apptServiceTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(apptServiceTitle),
      apptPriceRange: apptPriceRange == null && nullToAbsent
          ? const Value.absent()
          : Value(apptPriceRange),
      apptCustomerName: apptCustomerName == null && nullToAbsent
          ? const Value.absent()
          : Value(apptCustomerName),
      apptAddress: apptAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(apptAddress),
      apptRemoteId: apptRemoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(apptRemoteId),
      apptListJson: apptListJson == null && nullToAbsent
          ? const Value.absent()
          : Value(apptListJson),
      pinned: Value(pinned),
      muted: Value(muted),
      surface: surface == null && nullToAbsent
          ? const Value.absent()
          : Value(surface),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ChatThread.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatThread(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      customerId: serializer.fromJson<int?>(json['customerId']),
      sourceType: $ChatThreadsTable.$convertersourceType.fromJson(
        serializer.fromJson<String>(json['sourceType']),
      ),
      sourceNumber: serializer.fromJson<String?>(json['sourceNumber']),
      customerPhone: serializer.fromJson<String?>(json['customerPhone']),
      isAiActive: serializer.fromJson<bool>(json['isAiActive']),
      isDirect: serializer.fromJson<bool>(json['isDirect']),
      status: $ChatThreadsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      pinnedJobId: serializer.fromJson<int?>(json['pinnedJobId']),
      unreadCount: serializer.fromJson<int>(json['unreadCount']),
      lastMessageAt: serializer.fromJson<DateTime?>(json['lastMessageAt']),
      lastMessagePreview: serializer.fromJson<String?>(
        json['lastMessagePreview'],
      ),
      lastMessageMine: serializer.fromJson<bool>(json['lastMessageMine']),
      appointmentAt: serializer.fromJson<DateTime?>(json['appointmentAt']),
      appointmentStatus: serializer.fromJson<String?>(
        json['appointmentStatus'],
      ),
      apptServiceTitle: serializer.fromJson<String?>(json['apptServiceTitle']),
      apptPriceRange: serializer.fromJson<String?>(json['apptPriceRange']),
      apptCustomerName: serializer.fromJson<String?>(json['apptCustomerName']),
      apptAddress: serializer.fromJson<String?>(json['apptAddress']),
      apptRemoteId: serializer.fromJson<String?>(json['apptRemoteId']),
      apptListJson: serializer.fromJson<String?>(json['apptListJson']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      muted: serializer.fromJson<bool>(json['muted']),
      surface: serializer.fromJson<String?>(json['surface']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String?>(remoteId),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'customerId': serializer.toJson<int?>(customerId),
      'sourceType': serializer.toJson<String>(
        $ChatThreadsTable.$convertersourceType.toJson(sourceType),
      ),
      'sourceNumber': serializer.toJson<String?>(sourceNumber),
      'customerPhone': serializer.toJson<String?>(customerPhone),
      'isAiActive': serializer.toJson<bool>(isAiActive),
      'isDirect': serializer.toJson<bool>(isDirect),
      'status': serializer.toJson<String>(
        $ChatThreadsTable.$converterstatus.toJson(status),
      ),
      'pinnedJobId': serializer.toJson<int?>(pinnedJobId),
      'unreadCount': serializer.toJson<int>(unreadCount),
      'lastMessageAt': serializer.toJson<DateTime?>(lastMessageAt),
      'lastMessagePreview': serializer.toJson<String?>(lastMessagePreview),
      'lastMessageMine': serializer.toJson<bool>(lastMessageMine),
      'appointmentAt': serializer.toJson<DateTime?>(appointmentAt),
      'appointmentStatus': serializer.toJson<String?>(appointmentStatus),
      'apptServiceTitle': serializer.toJson<String?>(apptServiceTitle),
      'apptPriceRange': serializer.toJson<String?>(apptPriceRange),
      'apptCustomerName': serializer.toJson<String?>(apptCustomerName),
      'apptAddress': serializer.toJson<String?>(apptAddress),
      'apptRemoteId': serializer.toJson<String?>(apptRemoteId),
      'apptListJson': serializer.toJson<String?>(apptListJson),
      'pinned': serializer.toJson<bool>(pinned),
      'muted': serializer.toJson<bool>(muted),
      'surface': serializer.toJson<String?>(surface),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ChatThread copyWith({
    int? id,
    Value<String?> remoteId = const Value.absent(),
    String? ownerUserId,
    Value<int?> customerId = const Value.absent(),
    ThreadSource? sourceType,
    Value<String?> sourceNumber = const Value.absent(),
    Value<String?> customerPhone = const Value.absent(),
    bool? isAiActive,
    bool? isDirect,
    ThreadStatus? status,
    Value<int?> pinnedJobId = const Value.absent(),
    int? unreadCount,
    Value<DateTime?> lastMessageAt = const Value.absent(),
    Value<String?> lastMessagePreview = const Value.absent(),
    bool? lastMessageMine,
    Value<DateTime?> appointmentAt = const Value.absent(),
    Value<String?> appointmentStatus = const Value.absent(),
    Value<String?> apptServiceTitle = const Value.absent(),
    Value<String?> apptPriceRange = const Value.absent(),
    Value<String?> apptCustomerName = const Value.absent(),
    Value<String?> apptAddress = const Value.absent(),
    Value<String?> apptRemoteId = const Value.absent(),
    Value<String?> apptListJson = const Value.absent(),
    bool? pinned,
    bool? muted,
    Value<String?> surface = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ChatThread(
    id: id ?? this.id,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    customerId: customerId.present ? customerId.value : this.customerId,
    sourceType: sourceType ?? this.sourceType,
    sourceNumber: sourceNumber.present ? sourceNumber.value : this.sourceNumber,
    customerPhone: customerPhone.present
        ? customerPhone.value
        : this.customerPhone,
    isAiActive: isAiActive ?? this.isAiActive,
    isDirect: isDirect ?? this.isDirect,
    status: status ?? this.status,
    pinnedJobId: pinnedJobId.present ? pinnedJobId.value : this.pinnedJobId,
    unreadCount: unreadCount ?? this.unreadCount,
    lastMessageAt: lastMessageAt.present
        ? lastMessageAt.value
        : this.lastMessageAt,
    lastMessagePreview: lastMessagePreview.present
        ? lastMessagePreview.value
        : this.lastMessagePreview,
    lastMessageMine: lastMessageMine ?? this.lastMessageMine,
    appointmentAt: appointmentAt.present
        ? appointmentAt.value
        : this.appointmentAt,
    appointmentStatus: appointmentStatus.present
        ? appointmentStatus.value
        : this.appointmentStatus,
    apptServiceTitle: apptServiceTitle.present
        ? apptServiceTitle.value
        : this.apptServiceTitle,
    apptPriceRange: apptPriceRange.present
        ? apptPriceRange.value
        : this.apptPriceRange,
    apptCustomerName: apptCustomerName.present
        ? apptCustomerName.value
        : this.apptCustomerName,
    apptAddress: apptAddress.present ? apptAddress.value : this.apptAddress,
    apptRemoteId: apptRemoteId.present ? apptRemoteId.value : this.apptRemoteId,
    apptListJson: apptListJson.present ? apptListJson.value : this.apptListJson,
    pinned: pinned ?? this.pinned,
    muted: muted ?? this.muted,
    surface: surface.present ? surface.value : this.surface,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ChatThread copyWithCompanion(ChatThreadsCompanion data) {
    return ChatThread(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceNumber: data.sourceNumber.present
          ? data.sourceNumber.value
          : this.sourceNumber,
      customerPhone: data.customerPhone.present
          ? data.customerPhone.value
          : this.customerPhone,
      isAiActive: data.isAiActive.present
          ? data.isAiActive.value
          : this.isAiActive,
      isDirect: data.isDirect.present ? data.isDirect.value : this.isDirect,
      status: data.status.present ? data.status.value : this.status,
      pinnedJobId: data.pinnedJobId.present
          ? data.pinnedJobId.value
          : this.pinnedJobId,
      unreadCount: data.unreadCount.present
          ? data.unreadCount.value
          : this.unreadCount,
      lastMessageAt: data.lastMessageAt.present
          ? data.lastMessageAt.value
          : this.lastMessageAt,
      lastMessagePreview: data.lastMessagePreview.present
          ? data.lastMessagePreview.value
          : this.lastMessagePreview,
      lastMessageMine: data.lastMessageMine.present
          ? data.lastMessageMine.value
          : this.lastMessageMine,
      appointmentAt: data.appointmentAt.present
          ? data.appointmentAt.value
          : this.appointmentAt,
      appointmentStatus: data.appointmentStatus.present
          ? data.appointmentStatus.value
          : this.appointmentStatus,
      apptServiceTitle: data.apptServiceTitle.present
          ? data.apptServiceTitle.value
          : this.apptServiceTitle,
      apptPriceRange: data.apptPriceRange.present
          ? data.apptPriceRange.value
          : this.apptPriceRange,
      apptCustomerName: data.apptCustomerName.present
          ? data.apptCustomerName.value
          : this.apptCustomerName,
      apptAddress: data.apptAddress.present
          ? data.apptAddress.value
          : this.apptAddress,
      apptRemoteId: data.apptRemoteId.present
          ? data.apptRemoteId.value
          : this.apptRemoteId,
      apptListJson: data.apptListJson.present
          ? data.apptListJson.value
          : this.apptListJson,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      muted: data.muted.present ? data.muted.value : this.muted,
      surface: data.surface.present ? data.surface.value : this.surface,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatThread(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('customerId: $customerId, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceNumber: $sourceNumber, ')
          ..write('customerPhone: $customerPhone, ')
          ..write('isAiActive: $isAiActive, ')
          ..write('isDirect: $isDirect, ')
          ..write('status: $status, ')
          ..write('pinnedJobId: $pinnedJobId, ')
          ..write('unreadCount: $unreadCount, ')
          ..write('lastMessageAt: $lastMessageAt, ')
          ..write('lastMessagePreview: $lastMessagePreview, ')
          ..write('lastMessageMine: $lastMessageMine, ')
          ..write('appointmentAt: $appointmentAt, ')
          ..write('appointmentStatus: $appointmentStatus, ')
          ..write('apptServiceTitle: $apptServiceTitle, ')
          ..write('apptPriceRange: $apptPriceRange, ')
          ..write('apptCustomerName: $apptCustomerName, ')
          ..write('apptAddress: $apptAddress, ')
          ..write('apptRemoteId: $apptRemoteId, ')
          ..write('apptListJson: $apptListJson, ')
          ..write('pinned: $pinned, ')
          ..write('muted: $muted, ')
          ..write('surface: $surface, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    remoteId,
    ownerUserId,
    customerId,
    sourceType,
    sourceNumber,
    customerPhone,
    isAiActive,
    isDirect,
    status,
    pinnedJobId,
    unreadCount,
    lastMessageAt,
    lastMessagePreview,
    lastMessageMine,
    appointmentAt,
    appointmentStatus,
    apptServiceTitle,
    apptPriceRange,
    apptCustomerName,
    apptAddress,
    apptRemoteId,
    apptListJson,
    pinned,
    muted,
    surface,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatThread &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.ownerUserId == this.ownerUserId &&
          other.customerId == this.customerId &&
          other.sourceType == this.sourceType &&
          other.sourceNumber == this.sourceNumber &&
          other.customerPhone == this.customerPhone &&
          other.isAiActive == this.isAiActive &&
          other.isDirect == this.isDirect &&
          other.status == this.status &&
          other.pinnedJobId == this.pinnedJobId &&
          other.unreadCount == this.unreadCount &&
          other.lastMessageAt == this.lastMessageAt &&
          other.lastMessagePreview == this.lastMessagePreview &&
          other.lastMessageMine == this.lastMessageMine &&
          other.appointmentAt == this.appointmentAt &&
          other.appointmentStatus == this.appointmentStatus &&
          other.apptServiceTitle == this.apptServiceTitle &&
          other.apptPriceRange == this.apptPriceRange &&
          other.apptCustomerName == this.apptCustomerName &&
          other.apptAddress == this.apptAddress &&
          other.apptRemoteId == this.apptRemoteId &&
          other.apptListJson == this.apptListJson &&
          other.pinned == this.pinned &&
          other.muted == this.muted &&
          other.surface == this.surface &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ChatThreadsCompanion extends UpdateCompanion<ChatThread> {
  final Value<int> id;
  final Value<String?> remoteId;
  final Value<String> ownerUserId;
  final Value<int?> customerId;
  final Value<ThreadSource> sourceType;
  final Value<String?> sourceNumber;
  final Value<String?> customerPhone;
  final Value<bool> isAiActive;
  final Value<bool> isDirect;
  final Value<ThreadStatus> status;
  final Value<int?> pinnedJobId;
  final Value<int> unreadCount;
  final Value<DateTime?> lastMessageAt;
  final Value<String?> lastMessagePreview;
  final Value<bool> lastMessageMine;
  final Value<DateTime?> appointmentAt;
  final Value<String?> appointmentStatus;
  final Value<String?> apptServiceTitle;
  final Value<String?> apptPriceRange;
  final Value<String?> apptCustomerName;
  final Value<String?> apptAddress;
  final Value<String?> apptRemoteId;
  final Value<String?> apptListJson;
  final Value<bool> pinned;
  final Value<bool> muted;
  final Value<String?> surface;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ChatThreadsCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceNumber = const Value.absent(),
    this.customerPhone = const Value.absent(),
    this.isAiActive = const Value.absent(),
    this.isDirect = const Value.absent(),
    this.status = const Value.absent(),
    this.pinnedJobId = const Value.absent(),
    this.unreadCount = const Value.absent(),
    this.lastMessageAt = const Value.absent(),
    this.lastMessagePreview = const Value.absent(),
    this.lastMessageMine = const Value.absent(),
    this.appointmentAt = const Value.absent(),
    this.appointmentStatus = const Value.absent(),
    this.apptServiceTitle = const Value.absent(),
    this.apptPriceRange = const Value.absent(),
    this.apptCustomerName = const Value.absent(),
    this.apptAddress = const Value.absent(),
    this.apptRemoteId = const Value.absent(),
    this.apptListJson = const Value.absent(),
    this.pinned = const Value.absent(),
    this.muted = const Value.absent(),
    this.surface = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ChatThreadsCompanion.insert({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    required String ownerUserId,
    this.customerId = const Value.absent(),
    required ThreadSource sourceType,
    this.sourceNumber = const Value.absent(),
    this.customerPhone = const Value.absent(),
    this.isAiActive = const Value.absent(),
    this.isDirect = const Value.absent(),
    this.status = const Value.absent(),
    this.pinnedJobId = const Value.absent(),
    this.unreadCount = const Value.absent(),
    this.lastMessageAt = const Value.absent(),
    this.lastMessagePreview = const Value.absent(),
    this.lastMessageMine = const Value.absent(),
    this.appointmentAt = const Value.absent(),
    this.appointmentStatus = const Value.absent(),
    this.apptServiceTitle = const Value.absent(),
    this.apptPriceRange = const Value.absent(),
    this.apptCustomerName = const Value.absent(),
    this.apptAddress = const Value.absent(),
    this.apptRemoteId = const Value.absent(),
    this.apptListJson = const Value.absent(),
    this.pinned = const Value.absent(),
    this.muted = const Value.absent(),
    this.surface = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : ownerUserId = Value(ownerUserId),
       sourceType = Value(sourceType),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ChatThread> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? ownerUserId,
    Expression<int>? customerId,
    Expression<String>? sourceType,
    Expression<String>? sourceNumber,
    Expression<String>? customerPhone,
    Expression<bool>? isAiActive,
    Expression<bool>? isDirect,
    Expression<String>? status,
    Expression<int>? pinnedJobId,
    Expression<int>? unreadCount,
    Expression<DateTime>? lastMessageAt,
    Expression<String>? lastMessagePreview,
    Expression<bool>? lastMessageMine,
    Expression<DateTime>? appointmentAt,
    Expression<String>? appointmentStatus,
    Expression<String>? apptServiceTitle,
    Expression<String>? apptPriceRange,
    Expression<String>? apptCustomerName,
    Expression<String>? apptAddress,
    Expression<String>? apptRemoteId,
    Expression<String>? apptListJson,
    Expression<bool>? pinned,
    Expression<bool>? muted,
    Expression<String>? surface,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (customerId != null) 'customer_id': customerId,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceNumber != null) 'source_number': sourceNumber,
      if (customerPhone != null) 'customer_phone': customerPhone,
      if (isAiActive != null) 'is_ai_active': isAiActive,
      if (isDirect != null) 'is_direct': isDirect,
      if (status != null) 'status': status,
      if (pinnedJobId != null) 'pinned_job_id': pinnedJobId,
      if (unreadCount != null) 'unread_count': unreadCount,
      if (lastMessageAt != null) 'last_message_at': lastMessageAt,
      if (lastMessagePreview != null)
        'last_message_preview': lastMessagePreview,
      if (lastMessageMine != null) 'last_message_mine': lastMessageMine,
      if (appointmentAt != null) 'appointment_at': appointmentAt,
      if (appointmentStatus != null) 'appointment_status': appointmentStatus,
      if (apptServiceTitle != null) 'appt_service_title': apptServiceTitle,
      if (apptPriceRange != null) 'appt_price_range': apptPriceRange,
      if (apptCustomerName != null) 'appt_customer_name': apptCustomerName,
      if (apptAddress != null) 'appt_address': apptAddress,
      if (apptRemoteId != null) 'appt_remote_id': apptRemoteId,
      if (apptListJson != null) 'appt_list_json': apptListJson,
      if (pinned != null) 'pinned': pinned,
      if (muted != null) 'muted': muted,
      if (surface != null) 'surface': surface,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ChatThreadsCompanion copyWith({
    Value<int>? id,
    Value<String?>? remoteId,
    Value<String>? ownerUserId,
    Value<int?>? customerId,
    Value<ThreadSource>? sourceType,
    Value<String?>? sourceNumber,
    Value<String?>? customerPhone,
    Value<bool>? isAiActive,
    Value<bool>? isDirect,
    Value<ThreadStatus>? status,
    Value<int?>? pinnedJobId,
    Value<int>? unreadCount,
    Value<DateTime?>? lastMessageAt,
    Value<String?>? lastMessagePreview,
    Value<bool>? lastMessageMine,
    Value<DateTime?>? appointmentAt,
    Value<String?>? appointmentStatus,
    Value<String?>? apptServiceTitle,
    Value<String?>? apptPriceRange,
    Value<String?>? apptCustomerName,
    Value<String?>? apptAddress,
    Value<String?>? apptRemoteId,
    Value<String?>? apptListJson,
    Value<bool>? pinned,
    Value<bool>? muted,
    Value<String?>? surface,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return ChatThreadsCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      customerId: customerId ?? this.customerId,
      sourceType: sourceType ?? this.sourceType,
      sourceNumber: sourceNumber ?? this.sourceNumber,
      customerPhone: customerPhone ?? this.customerPhone,
      isAiActive: isAiActive ?? this.isAiActive,
      isDirect: isDirect ?? this.isDirect,
      status: status ?? this.status,
      pinnedJobId: pinnedJobId ?? this.pinnedJobId,
      unreadCount: unreadCount ?? this.unreadCount,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
      lastMessageMine: lastMessageMine ?? this.lastMessageMine,
      appointmentAt: appointmentAt ?? this.appointmentAt,
      appointmentStatus: appointmentStatus ?? this.appointmentStatus,
      apptServiceTitle: apptServiceTitle ?? this.apptServiceTitle,
      apptPriceRange: apptPriceRange ?? this.apptPriceRange,
      apptCustomerName: apptCustomerName ?? this.apptCustomerName,
      apptAddress: apptAddress ?? this.apptAddress,
      apptRemoteId: apptRemoteId ?? this.apptRemoteId,
      apptListJson: apptListJson ?? this.apptListJson,
      pinned: pinned ?? this.pinned,
      muted: muted ?? this.muted,
      surface: surface ?? this.surface,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<int>(customerId.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(
        $ChatThreadsTable.$convertersourceType.toSql(sourceType.value),
      );
    }
    if (sourceNumber.present) {
      map['source_number'] = Variable<String>(sourceNumber.value);
    }
    if (customerPhone.present) {
      map['customer_phone'] = Variable<String>(customerPhone.value);
    }
    if (isAiActive.present) {
      map['is_ai_active'] = Variable<bool>(isAiActive.value);
    }
    if (isDirect.present) {
      map['is_direct'] = Variable<bool>(isDirect.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ChatThreadsTable.$converterstatus.toSql(status.value),
      );
    }
    if (pinnedJobId.present) {
      map['pinned_job_id'] = Variable<int>(pinnedJobId.value);
    }
    if (unreadCount.present) {
      map['unread_count'] = Variable<int>(unreadCount.value);
    }
    if (lastMessageAt.present) {
      map['last_message_at'] = Variable<DateTime>(lastMessageAt.value);
    }
    if (lastMessagePreview.present) {
      map['last_message_preview'] = Variable<String>(lastMessagePreview.value);
    }
    if (lastMessageMine.present) {
      map['last_message_mine'] = Variable<bool>(lastMessageMine.value);
    }
    if (appointmentAt.present) {
      map['appointment_at'] = Variable<DateTime>(appointmentAt.value);
    }
    if (appointmentStatus.present) {
      map['appointment_status'] = Variable<String>(appointmentStatus.value);
    }
    if (apptServiceTitle.present) {
      map['appt_service_title'] = Variable<String>(apptServiceTitle.value);
    }
    if (apptPriceRange.present) {
      map['appt_price_range'] = Variable<String>(apptPriceRange.value);
    }
    if (apptCustomerName.present) {
      map['appt_customer_name'] = Variable<String>(apptCustomerName.value);
    }
    if (apptAddress.present) {
      map['appt_address'] = Variable<String>(apptAddress.value);
    }
    if (apptRemoteId.present) {
      map['appt_remote_id'] = Variable<String>(apptRemoteId.value);
    }
    if (apptListJson.present) {
      map['appt_list_json'] = Variable<String>(apptListJson.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (muted.present) {
      map['muted'] = Variable<bool>(muted.value);
    }
    if (surface.present) {
      map['surface'] = Variable<String>(surface.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatThreadsCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('customerId: $customerId, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceNumber: $sourceNumber, ')
          ..write('customerPhone: $customerPhone, ')
          ..write('isAiActive: $isAiActive, ')
          ..write('isDirect: $isDirect, ')
          ..write('status: $status, ')
          ..write('pinnedJobId: $pinnedJobId, ')
          ..write('unreadCount: $unreadCount, ')
          ..write('lastMessageAt: $lastMessageAt, ')
          ..write('lastMessagePreview: $lastMessagePreview, ')
          ..write('lastMessageMine: $lastMessageMine, ')
          ..write('appointmentAt: $appointmentAt, ')
          ..write('appointmentStatus: $appointmentStatus, ')
          ..write('apptServiceTitle: $apptServiceTitle, ')
          ..write('apptPriceRange: $apptPriceRange, ')
          ..write('apptCustomerName: $apptCustomerName, ')
          ..write('apptAddress: $apptAddress, ')
          ..write('apptRemoteId: $apptRemoteId, ')
          ..write('apptListJson: $apptListJson, ')
          ..write('pinned: $pinned, ')
          ..write('muted: $muted, ')
          ..write('surface: $surface, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ChatMessagesTable extends ChatMessages
    with TableInfo<$ChatMessagesTable, ChatMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _threadIdMeta = const VerificationMeta(
    'threadId',
  );
  @override
  late final GeneratedColumn<int> threadId = GeneratedColumn<int>(
    'thread_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chat_threads (id)',
    ),
  );
  static const VerificationMeta _senderUserIdMeta = const VerificationMeta(
    'senderUserId',
  );
  @override
  late final GeneratedColumn<String> senderUserId = GeneratedColumn<String>(
    'sender_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MessageRole, String> role =
      GeneratedColumn<String>(
        'role',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MessageRole>($ChatMessagesTable.$converterrole);
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attachmentsJsonMeta = const VerificationMeta(
    'attachmentsJson',
  );
  @override
  late final GeneratedColumn<String> attachmentsJson = GeneratedColumn<String>(
    'attachments_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiActionJsonMeta = const VerificationMeta(
    'aiActionJson',
  );
  @override
  late final GeneratedColumn<String> aiActionJson = GeneratedColumn<String>(
    'ai_action_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isInternalMeta = const VerificationMeta(
    'isInternal',
  );
  @override
  late final GeneratedColumn<bool> isInternal = GeneratedColumn<bool>(
    'is_internal',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_internal" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    threadId,
    senderUserId,
    role,
    content,
    attachmentsJson,
    aiActionJson,
    isInternal,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatMessage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('thread_id')) {
      context.handle(
        _threadIdMeta,
        threadId.isAcceptableOrUnknown(data['thread_id']!, _threadIdMeta),
      );
    } else if (isInserting) {
      context.missing(_threadIdMeta);
    }
    if (data.containsKey('sender_user_id')) {
      context.handle(
        _senderUserIdMeta,
        senderUserId.isAcceptableOrUnknown(
          data['sender_user_id']!,
          _senderUserIdMeta,
        ),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('attachments_json')) {
      context.handle(
        _attachmentsJsonMeta,
        attachmentsJson.isAcceptableOrUnknown(
          data['attachments_json']!,
          _attachmentsJsonMeta,
        ),
      );
    }
    if (data.containsKey('ai_action_json')) {
      context.handle(
        _aiActionJsonMeta,
        aiActionJson.isAcceptableOrUnknown(
          data['ai_action_json']!,
          _aiActionJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_internal')) {
      context.handle(
        _isInternalMeta,
        isInternal.isAcceptableOrUnknown(data['is_internal']!, _isInternalMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatMessage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      threadId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}thread_id'],
      )!,
      senderUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_user_id'],
      ),
      role: $ChatMessagesTable.$converterrole.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}role'],
        )!,
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      attachmentsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachments_json'],
      ),
      aiActionJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_action_json'],
      ),
      isInternal: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_internal'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ChatMessagesTable createAlias(String alias) {
    return $ChatMessagesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MessageRole, String, String> $converterrole =
      const EnumNameConverter<MessageRole>(MessageRole.values);
}

class ChatMessage extends DataClass implements Insertable<ChatMessage> {
  final int id;
  final String? remoteId;
  final int threadId;

  /// Server-side author (`user_<id>`); null for locally-written bubbles.
  /// Needed to align human-vs-human chats and to render read receipts.
  final String? senderUserId;
  final MessageRole role;
  final String content;
  final String? attachmentsJson;
  final String? aiActionJson;

  /// A line between the contractor and the assistant that the customer never
  /// receives and never sees. Kept locally too, so the bubble the contractor
  /// just typed renders as private before the server round-trip lands.
  final bool isInternal;
  final DateTime createdAt;
  const ChatMessage({
    required this.id,
    this.remoteId,
    required this.threadId,
    this.senderUserId,
    required this.role,
    required this.content,
    this.attachmentsJson,
    this.aiActionJson,
    required this.isInternal,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    map['thread_id'] = Variable<int>(threadId);
    if (!nullToAbsent || senderUserId != null) {
      map['sender_user_id'] = Variable<String>(senderUserId);
    }
    {
      map['role'] = Variable<String>(
        $ChatMessagesTable.$converterrole.toSql(role),
      );
    }
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || attachmentsJson != null) {
      map['attachments_json'] = Variable<String>(attachmentsJson);
    }
    if (!nullToAbsent || aiActionJson != null) {
      map['ai_action_json'] = Variable<String>(aiActionJson);
    }
    map['is_internal'] = Variable<bool>(isInternal);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ChatMessagesCompanion toCompanion(bool nullToAbsent) {
    return ChatMessagesCompanion(
      id: Value(id),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      threadId: Value(threadId),
      senderUserId: senderUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(senderUserId),
      role: Value(role),
      content: Value(content),
      attachmentsJson: attachmentsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(attachmentsJson),
      aiActionJson: aiActionJson == null && nullToAbsent
          ? const Value.absent()
          : Value(aiActionJson),
      isInternal: Value(isInternal),
      createdAt: Value(createdAt),
    );
  }

  factory ChatMessage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatMessage(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      threadId: serializer.fromJson<int>(json['threadId']),
      senderUserId: serializer.fromJson<String?>(json['senderUserId']),
      role: $ChatMessagesTable.$converterrole.fromJson(
        serializer.fromJson<String>(json['role']),
      ),
      content: serializer.fromJson<String>(json['content']),
      attachmentsJson: serializer.fromJson<String?>(json['attachmentsJson']),
      aiActionJson: serializer.fromJson<String?>(json['aiActionJson']),
      isInternal: serializer.fromJson<bool>(json['isInternal']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String?>(remoteId),
      'threadId': serializer.toJson<int>(threadId),
      'senderUserId': serializer.toJson<String?>(senderUserId),
      'role': serializer.toJson<String>(
        $ChatMessagesTable.$converterrole.toJson(role),
      ),
      'content': serializer.toJson<String>(content),
      'attachmentsJson': serializer.toJson<String?>(attachmentsJson),
      'aiActionJson': serializer.toJson<String?>(aiActionJson),
      'isInternal': serializer.toJson<bool>(isInternal),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ChatMessage copyWith({
    int? id,
    Value<String?> remoteId = const Value.absent(),
    int? threadId,
    Value<String?> senderUserId = const Value.absent(),
    MessageRole? role,
    String? content,
    Value<String?> attachmentsJson = const Value.absent(),
    Value<String?> aiActionJson = const Value.absent(),
    bool? isInternal,
    DateTime? createdAt,
  }) => ChatMessage(
    id: id ?? this.id,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    threadId: threadId ?? this.threadId,
    senderUserId: senderUserId.present ? senderUserId.value : this.senderUserId,
    role: role ?? this.role,
    content: content ?? this.content,
    attachmentsJson: attachmentsJson.present
        ? attachmentsJson.value
        : this.attachmentsJson,
    aiActionJson: aiActionJson.present ? aiActionJson.value : this.aiActionJson,
    isInternal: isInternal ?? this.isInternal,
    createdAt: createdAt ?? this.createdAt,
  );
  ChatMessage copyWithCompanion(ChatMessagesCompanion data) {
    return ChatMessage(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      threadId: data.threadId.present ? data.threadId.value : this.threadId,
      senderUserId: data.senderUserId.present
          ? data.senderUserId.value
          : this.senderUserId,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      attachmentsJson: data.attachmentsJson.present
          ? data.attachmentsJson.value
          : this.attachmentsJson,
      aiActionJson: data.aiActionJson.present
          ? data.aiActionJson.value
          : this.aiActionJson,
      isInternal: data.isInternal.present
          ? data.isInternal.value
          : this.isInternal,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessage(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('threadId: $threadId, ')
          ..write('senderUserId: $senderUserId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('attachmentsJson: $attachmentsJson, ')
          ..write('aiActionJson: $aiActionJson, ')
          ..write('isInternal: $isInternal, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    threadId,
    senderUserId,
    role,
    content,
    attachmentsJson,
    aiActionJson,
    isInternal,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatMessage &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.threadId == this.threadId &&
          other.senderUserId == this.senderUserId &&
          other.role == this.role &&
          other.content == this.content &&
          other.attachmentsJson == this.attachmentsJson &&
          other.aiActionJson == this.aiActionJson &&
          other.isInternal == this.isInternal &&
          other.createdAt == this.createdAt);
}

class ChatMessagesCompanion extends UpdateCompanion<ChatMessage> {
  final Value<int> id;
  final Value<String?> remoteId;
  final Value<int> threadId;
  final Value<String?> senderUserId;
  final Value<MessageRole> role;
  final Value<String> content;
  final Value<String?> attachmentsJson;
  final Value<String?> aiActionJson;
  final Value<bool> isInternal;
  final Value<DateTime> createdAt;
  const ChatMessagesCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.threadId = const Value.absent(),
    this.senderUserId = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.attachmentsJson = const Value.absent(),
    this.aiActionJson = const Value.absent(),
    this.isInternal = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ChatMessagesCompanion.insert({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    required int threadId,
    this.senderUserId = const Value.absent(),
    required MessageRole role,
    required String content,
    this.attachmentsJson = const Value.absent(),
    this.aiActionJson = const Value.absent(),
    this.isInternal = const Value.absent(),
    required DateTime createdAt,
  }) : threadId = Value(threadId),
       role = Value(role),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<ChatMessage> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<int>? threadId,
    Expression<String>? senderUserId,
    Expression<String>? role,
    Expression<String>? content,
    Expression<String>? attachmentsJson,
    Expression<String>? aiActionJson,
    Expression<bool>? isInternal,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (threadId != null) 'thread_id': threadId,
      if (senderUserId != null) 'sender_user_id': senderUserId,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (attachmentsJson != null) 'attachments_json': attachmentsJson,
      if (aiActionJson != null) 'ai_action_json': aiActionJson,
      if (isInternal != null) 'is_internal': isInternal,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ChatMessagesCompanion copyWith({
    Value<int>? id,
    Value<String?>? remoteId,
    Value<int>? threadId,
    Value<String?>? senderUserId,
    Value<MessageRole>? role,
    Value<String>? content,
    Value<String?>? attachmentsJson,
    Value<String?>? aiActionJson,
    Value<bool>? isInternal,
    Value<DateTime>? createdAt,
  }) {
    return ChatMessagesCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      threadId: threadId ?? this.threadId,
      senderUserId: senderUserId ?? this.senderUserId,
      role: role ?? this.role,
      content: content ?? this.content,
      attachmentsJson: attachmentsJson ?? this.attachmentsJson,
      aiActionJson: aiActionJson ?? this.aiActionJson,
      isInternal: isInternal ?? this.isInternal,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (threadId.present) {
      map['thread_id'] = Variable<int>(threadId.value);
    }
    if (senderUserId.present) {
      map['sender_user_id'] = Variable<String>(senderUserId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(
        $ChatMessagesTable.$converterrole.toSql(role.value),
      );
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (attachmentsJson.present) {
      map['attachments_json'] = Variable<String>(attachmentsJson.value);
    }
    if (aiActionJson.present) {
      map['ai_action_json'] = Variable<String>(aiActionJson.value);
    }
    if (isInternal.present) {
      map['is_internal'] = Variable<bool>(isInternal.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessagesCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('threadId: $threadId, ')
          ..write('senderUserId: $senderUserId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('attachmentsJson: $attachmentsJson, ')
          ..write('aiActionJson: $aiActionJson, ')
          ..write('isInternal: $isInternal, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $EstimatesTable extends Estimates
    with TableInfo<$EstimatesTable, Estimate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EstimatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jobIdMeta = const VerificationMeta('jobId');
  @override
  late final GeneratedColumn<int> jobId = GeneratedColumn<int>(
    'job_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES jobs (id)',
    ),
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<int> customerId = GeneratedColumn<int>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES customers (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EstimateStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EstimateStatus>($EstimatesTable.$converterstatus);
  static const VerificationMeta _serviceTitleMeta = const VerificationMeta(
    'serviceTitle',
  );
  @override
  late final GeneratedColumn<String> serviceTitle = GeneratedColumn<String>(
    'service_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serviceDescriptionMeta =
      const VerificationMeta('serviceDescription');
  @override
  late final GeneratedColumn<String> serviceDescription =
      GeneratedColumn<String>(
        'service_description',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _laborTotalMeta = const VerificationMeta(
    'laborTotal',
  );
  @override
  late final GeneratedColumn<double> laborTotal = GeneratedColumn<double>(
    'labor_total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _materialsJsonMeta = const VerificationMeta(
    'materialsJson',
  );
  @override
  late final GeneratedColumn<String> materialsJson = GeneratedColumn<String>(
    'materials_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _materialsTotalMeta = const VerificationMeta(
    'materialsTotal',
  );
  @override
  late final GeneratedColumn<double> materialsTotal = GeneratedColumn<double>(
    'materials_total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _markupPctMeta = const VerificationMeta(
    'markupPct',
  );
  @override
  late final GeneratedColumn<double> markupPct = GeneratedColumn<double>(
    'markup_pct',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.15),
  );
  static const VerificationMeta _priceMinMeta = const VerificationMeta(
    'priceMin',
  );
  @override
  late final GeneratedColumn<double> priceMin = GeneratedColumn<double>(
    'price_min',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceMaxMeta = const VerificationMeta(
    'priceMax',
  );
  @override
  late final GeneratedColumn<double> priceMax = GeneratedColumn<double>(
    'price_max',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EstimateConfidence, String>
  confidence = GeneratedColumn<String>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(EstimateConfidence.medium.name),
  ).withConverter<EstimateConfidence>($EstimatesTable.$converterconfidence);
  static const VerificationMeta _photosJsonMeta = const VerificationMeta(
    'photosJson',
  );
  @override
  late final GeneratedColumn<String> photosJson = GeneratedColumn<String>(
    'photos_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sentAtMeta = const VerificationMeta('sentAt');
  @override
  late final GeneratedColumn<DateTime> sentAt = GeneratedColumn<DateTime>(
    'sent_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _acceptedAtMeta = const VerificationMeta(
    'acceptedAt',
  );
  @override
  late final GeneratedColumn<DateTime> acceptedAt = GeneratedColumn<DateTime>(
    'accepted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    ownerUserId,
    jobId,
    customerId,
    status,
    serviceTitle,
    serviceDescription,
    laborTotal,
    materialsJson,
    materialsTotal,
    markupPct,
    priceMin,
    priceMax,
    confidence,
    photosJson,
    sentAt,
    acceptedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'estimates';
  @override
  VerificationContext validateIntegrity(
    Insertable<Estimate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('job_id')) {
      context.handle(
        _jobIdMeta,
        jobId.isAcceptableOrUnknown(data['job_id']!, _jobIdMeta),
      );
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('service_title')) {
      context.handle(
        _serviceTitleMeta,
        serviceTitle.isAcceptableOrUnknown(
          data['service_title']!,
          _serviceTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_serviceTitleMeta);
    }
    if (data.containsKey('service_description')) {
      context.handle(
        _serviceDescriptionMeta,
        serviceDescription.isAcceptableOrUnknown(
          data['service_description']!,
          _serviceDescriptionMeta,
        ),
      );
    }
    if (data.containsKey('labor_total')) {
      context.handle(
        _laborTotalMeta,
        laborTotal.isAcceptableOrUnknown(data['labor_total']!, _laborTotalMeta),
      );
    }
    if (data.containsKey('materials_json')) {
      context.handle(
        _materialsJsonMeta,
        materialsJson.isAcceptableOrUnknown(
          data['materials_json']!,
          _materialsJsonMeta,
        ),
      );
    }
    if (data.containsKey('materials_total')) {
      context.handle(
        _materialsTotalMeta,
        materialsTotal.isAcceptableOrUnknown(
          data['materials_total']!,
          _materialsTotalMeta,
        ),
      );
    }
    if (data.containsKey('markup_pct')) {
      context.handle(
        _markupPctMeta,
        markupPct.isAcceptableOrUnknown(data['markup_pct']!, _markupPctMeta),
      );
    }
    if (data.containsKey('price_min')) {
      context.handle(
        _priceMinMeta,
        priceMin.isAcceptableOrUnknown(data['price_min']!, _priceMinMeta),
      );
    }
    if (data.containsKey('price_max')) {
      context.handle(
        _priceMaxMeta,
        priceMax.isAcceptableOrUnknown(data['price_max']!, _priceMaxMeta),
      );
    }
    if (data.containsKey('photos_json')) {
      context.handle(
        _photosJsonMeta,
        photosJson.isAcceptableOrUnknown(data['photos_json']!, _photosJsonMeta),
      );
    }
    if (data.containsKey('sent_at')) {
      context.handle(
        _sentAtMeta,
        sentAt.isAcceptableOrUnknown(data['sent_at']!, _sentAtMeta),
      );
    }
    if (data.containsKey('accepted_at')) {
      context.handle(
        _acceptedAtMeta,
        acceptedAt.isAcceptableOrUnknown(data['accepted_at']!, _acceptedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Estimate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Estimate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      jobId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}job_id'],
      ),
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}customer_id'],
      ),
      status: $EstimatesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      serviceTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_title'],
      )!,
      serviceDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_description'],
      ),
      laborTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}labor_total'],
      )!,
      materialsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}materials_json'],
      ),
      materialsTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}materials_total'],
      )!,
      markupPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}markup_pct'],
      )!,
      priceMin: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_min'],
      ),
      priceMax: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_max'],
      ),
      confidence: $EstimatesTable.$converterconfidence.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}confidence'],
        )!,
      ),
      photosJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photos_json'],
      ),
      sentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sent_at'],
      ),
      acceptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}accepted_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $EstimatesTable createAlias(String alias) {
    return $EstimatesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EstimateStatus, String, String> $converterstatus =
      const EnumNameConverter<EstimateStatus>(EstimateStatus.values);
  static JsonTypeConverter2<EstimateConfidence, String, String>
  $converterconfidence = const EnumNameConverter<EstimateConfidence>(
    EstimateConfidence.values,
  );
}

class Estimate extends DataClass implements Insertable<Estimate> {
  final int id;
  final String? remoteId;
  final String ownerUserId;
  final int? jobId;
  final int? customerId;
  final EstimateStatus status;
  final String serviceTitle;
  final String? serviceDescription;
  final double laborTotal;
  final String? materialsJson;
  final double materialsTotal;
  final double markupPct;
  final double? priceMin;
  final double? priceMax;
  final EstimateConfidence confidence;
  final String? photosJson;
  final DateTime? sentAt;
  final DateTime? acceptedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Estimate({
    required this.id,
    this.remoteId,
    required this.ownerUserId,
    this.jobId,
    this.customerId,
    required this.status,
    required this.serviceTitle,
    this.serviceDescription,
    required this.laborTotal,
    this.materialsJson,
    required this.materialsTotal,
    required this.markupPct,
    this.priceMin,
    this.priceMax,
    required this.confidence,
    this.photosJson,
    this.sentAt,
    this.acceptedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    map['owner_user_id'] = Variable<String>(ownerUserId);
    if (!nullToAbsent || jobId != null) {
      map['job_id'] = Variable<int>(jobId);
    }
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<int>(customerId);
    }
    {
      map['status'] = Variable<String>(
        $EstimatesTable.$converterstatus.toSql(status),
      );
    }
    map['service_title'] = Variable<String>(serviceTitle);
    if (!nullToAbsent || serviceDescription != null) {
      map['service_description'] = Variable<String>(serviceDescription);
    }
    map['labor_total'] = Variable<double>(laborTotal);
    if (!nullToAbsent || materialsJson != null) {
      map['materials_json'] = Variable<String>(materialsJson);
    }
    map['materials_total'] = Variable<double>(materialsTotal);
    map['markup_pct'] = Variable<double>(markupPct);
    if (!nullToAbsent || priceMin != null) {
      map['price_min'] = Variable<double>(priceMin);
    }
    if (!nullToAbsent || priceMax != null) {
      map['price_max'] = Variable<double>(priceMax);
    }
    {
      map['confidence'] = Variable<String>(
        $EstimatesTable.$converterconfidence.toSql(confidence),
      );
    }
    if (!nullToAbsent || photosJson != null) {
      map['photos_json'] = Variable<String>(photosJson);
    }
    if (!nullToAbsent || sentAt != null) {
      map['sent_at'] = Variable<DateTime>(sentAt);
    }
    if (!nullToAbsent || acceptedAt != null) {
      map['accepted_at'] = Variable<DateTime>(acceptedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  EstimatesCompanion toCompanion(bool nullToAbsent) {
    return EstimatesCompanion(
      id: Value(id),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      ownerUserId: Value(ownerUserId),
      jobId: jobId == null && nullToAbsent
          ? const Value.absent()
          : Value(jobId),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      status: Value(status),
      serviceTitle: Value(serviceTitle),
      serviceDescription: serviceDescription == null && nullToAbsent
          ? const Value.absent()
          : Value(serviceDescription),
      laborTotal: Value(laborTotal),
      materialsJson: materialsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(materialsJson),
      materialsTotal: Value(materialsTotal),
      markupPct: Value(markupPct),
      priceMin: priceMin == null && nullToAbsent
          ? const Value.absent()
          : Value(priceMin),
      priceMax: priceMax == null && nullToAbsent
          ? const Value.absent()
          : Value(priceMax),
      confidence: Value(confidence),
      photosJson: photosJson == null && nullToAbsent
          ? const Value.absent()
          : Value(photosJson),
      sentAt: sentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(sentAt),
      acceptedAt: acceptedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(acceptedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Estimate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Estimate(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      jobId: serializer.fromJson<int?>(json['jobId']),
      customerId: serializer.fromJson<int?>(json['customerId']),
      status: $EstimatesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      serviceTitle: serializer.fromJson<String>(json['serviceTitle']),
      serviceDescription: serializer.fromJson<String?>(
        json['serviceDescription'],
      ),
      laborTotal: serializer.fromJson<double>(json['laborTotal']),
      materialsJson: serializer.fromJson<String?>(json['materialsJson']),
      materialsTotal: serializer.fromJson<double>(json['materialsTotal']),
      markupPct: serializer.fromJson<double>(json['markupPct']),
      priceMin: serializer.fromJson<double?>(json['priceMin']),
      priceMax: serializer.fromJson<double?>(json['priceMax']),
      confidence: $EstimatesTable.$converterconfidence.fromJson(
        serializer.fromJson<String>(json['confidence']),
      ),
      photosJson: serializer.fromJson<String?>(json['photosJson']),
      sentAt: serializer.fromJson<DateTime?>(json['sentAt']),
      acceptedAt: serializer.fromJson<DateTime?>(json['acceptedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String?>(remoteId),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'jobId': serializer.toJson<int?>(jobId),
      'customerId': serializer.toJson<int?>(customerId),
      'status': serializer.toJson<String>(
        $EstimatesTable.$converterstatus.toJson(status),
      ),
      'serviceTitle': serializer.toJson<String>(serviceTitle),
      'serviceDescription': serializer.toJson<String?>(serviceDescription),
      'laborTotal': serializer.toJson<double>(laborTotal),
      'materialsJson': serializer.toJson<String?>(materialsJson),
      'materialsTotal': serializer.toJson<double>(materialsTotal),
      'markupPct': serializer.toJson<double>(markupPct),
      'priceMin': serializer.toJson<double?>(priceMin),
      'priceMax': serializer.toJson<double?>(priceMax),
      'confidence': serializer.toJson<String>(
        $EstimatesTable.$converterconfidence.toJson(confidence),
      ),
      'photosJson': serializer.toJson<String?>(photosJson),
      'sentAt': serializer.toJson<DateTime?>(sentAt),
      'acceptedAt': serializer.toJson<DateTime?>(acceptedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Estimate copyWith({
    int? id,
    Value<String?> remoteId = const Value.absent(),
    String? ownerUserId,
    Value<int?> jobId = const Value.absent(),
    Value<int?> customerId = const Value.absent(),
    EstimateStatus? status,
    String? serviceTitle,
    Value<String?> serviceDescription = const Value.absent(),
    double? laborTotal,
    Value<String?> materialsJson = const Value.absent(),
    double? materialsTotal,
    double? markupPct,
    Value<double?> priceMin = const Value.absent(),
    Value<double?> priceMax = const Value.absent(),
    EstimateConfidence? confidence,
    Value<String?> photosJson = const Value.absent(),
    Value<DateTime?> sentAt = const Value.absent(),
    Value<DateTime?> acceptedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Estimate(
    id: id ?? this.id,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    jobId: jobId.present ? jobId.value : this.jobId,
    customerId: customerId.present ? customerId.value : this.customerId,
    status: status ?? this.status,
    serviceTitle: serviceTitle ?? this.serviceTitle,
    serviceDescription: serviceDescription.present
        ? serviceDescription.value
        : this.serviceDescription,
    laborTotal: laborTotal ?? this.laborTotal,
    materialsJson: materialsJson.present
        ? materialsJson.value
        : this.materialsJson,
    materialsTotal: materialsTotal ?? this.materialsTotal,
    markupPct: markupPct ?? this.markupPct,
    priceMin: priceMin.present ? priceMin.value : this.priceMin,
    priceMax: priceMax.present ? priceMax.value : this.priceMax,
    confidence: confidence ?? this.confidence,
    photosJson: photosJson.present ? photosJson.value : this.photosJson,
    sentAt: sentAt.present ? sentAt.value : this.sentAt,
    acceptedAt: acceptedAt.present ? acceptedAt.value : this.acceptedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Estimate copyWithCompanion(EstimatesCompanion data) {
    return Estimate(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      jobId: data.jobId.present ? data.jobId.value : this.jobId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      status: data.status.present ? data.status.value : this.status,
      serviceTitle: data.serviceTitle.present
          ? data.serviceTitle.value
          : this.serviceTitle,
      serviceDescription: data.serviceDescription.present
          ? data.serviceDescription.value
          : this.serviceDescription,
      laborTotal: data.laborTotal.present
          ? data.laborTotal.value
          : this.laborTotal,
      materialsJson: data.materialsJson.present
          ? data.materialsJson.value
          : this.materialsJson,
      materialsTotal: data.materialsTotal.present
          ? data.materialsTotal.value
          : this.materialsTotal,
      markupPct: data.markupPct.present ? data.markupPct.value : this.markupPct,
      priceMin: data.priceMin.present ? data.priceMin.value : this.priceMin,
      priceMax: data.priceMax.present ? data.priceMax.value : this.priceMax,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      photosJson: data.photosJson.present
          ? data.photosJson.value
          : this.photosJson,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
      acceptedAt: data.acceptedAt.present
          ? data.acceptedAt.value
          : this.acceptedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Estimate(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('jobId: $jobId, ')
          ..write('customerId: $customerId, ')
          ..write('status: $status, ')
          ..write('serviceTitle: $serviceTitle, ')
          ..write('serviceDescription: $serviceDescription, ')
          ..write('laborTotal: $laborTotal, ')
          ..write('materialsJson: $materialsJson, ')
          ..write('materialsTotal: $materialsTotal, ')
          ..write('markupPct: $markupPct, ')
          ..write('priceMin: $priceMin, ')
          ..write('priceMax: $priceMax, ')
          ..write('confidence: $confidence, ')
          ..write('photosJson: $photosJson, ')
          ..write('sentAt: $sentAt, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    ownerUserId,
    jobId,
    customerId,
    status,
    serviceTitle,
    serviceDescription,
    laborTotal,
    materialsJson,
    materialsTotal,
    markupPct,
    priceMin,
    priceMax,
    confidence,
    photosJson,
    sentAt,
    acceptedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Estimate &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.ownerUserId == this.ownerUserId &&
          other.jobId == this.jobId &&
          other.customerId == this.customerId &&
          other.status == this.status &&
          other.serviceTitle == this.serviceTitle &&
          other.serviceDescription == this.serviceDescription &&
          other.laborTotal == this.laborTotal &&
          other.materialsJson == this.materialsJson &&
          other.materialsTotal == this.materialsTotal &&
          other.markupPct == this.markupPct &&
          other.priceMin == this.priceMin &&
          other.priceMax == this.priceMax &&
          other.confidence == this.confidence &&
          other.photosJson == this.photosJson &&
          other.sentAt == this.sentAt &&
          other.acceptedAt == this.acceptedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class EstimatesCompanion extends UpdateCompanion<Estimate> {
  final Value<int> id;
  final Value<String?> remoteId;
  final Value<String> ownerUserId;
  final Value<int?> jobId;
  final Value<int?> customerId;
  final Value<EstimateStatus> status;
  final Value<String> serviceTitle;
  final Value<String?> serviceDescription;
  final Value<double> laborTotal;
  final Value<String?> materialsJson;
  final Value<double> materialsTotal;
  final Value<double> markupPct;
  final Value<double?> priceMin;
  final Value<double?> priceMax;
  final Value<EstimateConfidence> confidence;
  final Value<String?> photosJson;
  final Value<DateTime?> sentAt;
  final Value<DateTime?> acceptedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const EstimatesCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.jobId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.status = const Value.absent(),
    this.serviceTitle = const Value.absent(),
    this.serviceDescription = const Value.absent(),
    this.laborTotal = const Value.absent(),
    this.materialsJson = const Value.absent(),
    this.materialsTotal = const Value.absent(),
    this.markupPct = const Value.absent(),
    this.priceMin = const Value.absent(),
    this.priceMax = const Value.absent(),
    this.confidence = const Value.absent(),
    this.photosJson = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.acceptedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  EstimatesCompanion.insert({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    required String ownerUserId,
    this.jobId = const Value.absent(),
    this.customerId = const Value.absent(),
    required EstimateStatus status,
    required String serviceTitle,
    this.serviceDescription = const Value.absent(),
    this.laborTotal = const Value.absent(),
    this.materialsJson = const Value.absent(),
    this.materialsTotal = const Value.absent(),
    this.markupPct = const Value.absent(),
    this.priceMin = const Value.absent(),
    this.priceMax = const Value.absent(),
    this.confidence = const Value.absent(),
    this.photosJson = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.acceptedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : ownerUserId = Value(ownerUserId),
       status = Value(status),
       serviceTitle = Value(serviceTitle),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Estimate> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? ownerUserId,
    Expression<int>? jobId,
    Expression<int>? customerId,
    Expression<String>? status,
    Expression<String>? serviceTitle,
    Expression<String>? serviceDescription,
    Expression<double>? laborTotal,
    Expression<String>? materialsJson,
    Expression<double>? materialsTotal,
    Expression<double>? markupPct,
    Expression<double>? priceMin,
    Expression<double>? priceMax,
    Expression<String>? confidence,
    Expression<String>? photosJson,
    Expression<DateTime>? sentAt,
    Expression<DateTime>? acceptedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (jobId != null) 'job_id': jobId,
      if (customerId != null) 'customer_id': customerId,
      if (status != null) 'status': status,
      if (serviceTitle != null) 'service_title': serviceTitle,
      if (serviceDescription != null) 'service_description': serviceDescription,
      if (laborTotal != null) 'labor_total': laborTotal,
      if (materialsJson != null) 'materials_json': materialsJson,
      if (materialsTotal != null) 'materials_total': materialsTotal,
      if (markupPct != null) 'markup_pct': markupPct,
      if (priceMin != null) 'price_min': priceMin,
      if (priceMax != null) 'price_max': priceMax,
      if (confidence != null) 'confidence': confidence,
      if (photosJson != null) 'photos_json': photosJson,
      if (sentAt != null) 'sent_at': sentAt,
      if (acceptedAt != null) 'accepted_at': acceptedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  EstimatesCompanion copyWith({
    Value<int>? id,
    Value<String?>? remoteId,
    Value<String>? ownerUserId,
    Value<int?>? jobId,
    Value<int?>? customerId,
    Value<EstimateStatus>? status,
    Value<String>? serviceTitle,
    Value<String?>? serviceDescription,
    Value<double>? laborTotal,
    Value<String?>? materialsJson,
    Value<double>? materialsTotal,
    Value<double>? markupPct,
    Value<double?>? priceMin,
    Value<double?>? priceMax,
    Value<EstimateConfidence>? confidence,
    Value<String?>? photosJson,
    Value<DateTime?>? sentAt,
    Value<DateTime?>? acceptedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return EstimatesCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      jobId: jobId ?? this.jobId,
      customerId: customerId ?? this.customerId,
      status: status ?? this.status,
      serviceTitle: serviceTitle ?? this.serviceTitle,
      serviceDescription: serviceDescription ?? this.serviceDescription,
      laborTotal: laborTotal ?? this.laborTotal,
      materialsJson: materialsJson ?? this.materialsJson,
      materialsTotal: materialsTotal ?? this.materialsTotal,
      markupPct: markupPct ?? this.markupPct,
      priceMin: priceMin ?? this.priceMin,
      priceMax: priceMax ?? this.priceMax,
      confidence: confidence ?? this.confidence,
      photosJson: photosJson ?? this.photosJson,
      sentAt: sentAt ?? this.sentAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (jobId.present) {
      map['job_id'] = Variable<int>(jobId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<int>(customerId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $EstimatesTable.$converterstatus.toSql(status.value),
      );
    }
    if (serviceTitle.present) {
      map['service_title'] = Variable<String>(serviceTitle.value);
    }
    if (serviceDescription.present) {
      map['service_description'] = Variable<String>(serviceDescription.value);
    }
    if (laborTotal.present) {
      map['labor_total'] = Variable<double>(laborTotal.value);
    }
    if (materialsJson.present) {
      map['materials_json'] = Variable<String>(materialsJson.value);
    }
    if (materialsTotal.present) {
      map['materials_total'] = Variable<double>(materialsTotal.value);
    }
    if (markupPct.present) {
      map['markup_pct'] = Variable<double>(markupPct.value);
    }
    if (priceMin.present) {
      map['price_min'] = Variable<double>(priceMin.value);
    }
    if (priceMax.present) {
      map['price_max'] = Variable<double>(priceMax.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<String>(
        $EstimatesTable.$converterconfidence.toSql(confidence.value),
      );
    }
    if (photosJson.present) {
      map['photos_json'] = Variable<String>(photosJson.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<DateTime>(sentAt.value);
    }
    if (acceptedAt.present) {
      map['accepted_at'] = Variable<DateTime>(acceptedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EstimatesCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('jobId: $jobId, ')
          ..write('customerId: $customerId, ')
          ..write('status: $status, ')
          ..write('serviceTitle: $serviceTitle, ')
          ..write('serviceDescription: $serviceDescription, ')
          ..write('laborTotal: $laborTotal, ')
          ..write('materialsJson: $materialsJson, ')
          ..write('materialsTotal: $materialsTotal, ')
          ..write('markupPct: $markupPct, ')
          ..write('priceMin: $priceMin, ')
          ..write('priceMax: $priceMax, ')
          ..write('confidence: $confidence, ')
          ..write('photosJson: $photosJson, ')
          ..write('sentAt: $sentAt, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AppointmentsTable extends Appointments
    with TableInfo<$AppointmentsTable, Appointment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppointmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _jobIdMeta = const VerificationMeta('jobId');
  @override
  late final GeneratedColumn<int> jobId = GeneratedColumn<int>(
    'job_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES jobs (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AppointmentStatus, String>
  status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<AppointmentStatus>($AppointmentsTable.$converterstatus);
  static const VerificationMeta _startsAtMeta = const VerificationMeta(
    'startsAt',
  );
  @override
  late final GeneratedColumn<DateTime> startsAt = GeneratedColumn<DateTime>(
    'starts_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endsAtMeta = const VerificationMeta('endsAt');
  @override
  late final GeneratedColumn<DateTime> endsAt = GeneratedColumn<DateTime>(
    'ends_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    jobId,
    status,
    startsAt,
    endsAt,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'appointments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Appointment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('job_id')) {
      context.handle(
        _jobIdMeta,
        jobId.isAcceptableOrUnknown(data['job_id']!, _jobIdMeta),
      );
    } else if (isInserting) {
      context.missing(_jobIdMeta);
    }
    if (data.containsKey('starts_at')) {
      context.handle(
        _startsAtMeta,
        startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startsAtMeta);
    }
    if (data.containsKey('ends_at')) {
      context.handle(
        _endsAtMeta,
        endsAt.isAcceptableOrUnknown(data['ends_at']!, _endsAtMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Appointment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Appointment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      jobId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}job_id'],
      )!,
      status: $AppointmentsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      startsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}starts_at'],
      )!,
      endsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ends_at'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppointmentsTable createAlias(String alias) {
    return $AppointmentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AppointmentStatus, String, String>
  $converterstatus = const EnumNameConverter<AppointmentStatus>(
    AppointmentStatus.values,
  );
}

class Appointment extends DataClass implements Insertable<Appointment> {
  final int id;
  final String? remoteId;
  final int jobId;
  final AppointmentStatus status;
  final DateTime startsAt;
  final DateTime? endsAt;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Appointment({
    required this.id,
    this.remoteId,
    required this.jobId,
    required this.status,
    required this.startsAt,
    this.endsAt,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    map['job_id'] = Variable<int>(jobId);
    {
      map['status'] = Variable<String>(
        $AppointmentsTable.$converterstatus.toSql(status),
      );
    }
    map['starts_at'] = Variable<DateTime>(startsAt);
    if (!nullToAbsent || endsAt != null) {
      map['ends_at'] = Variable<DateTime>(endsAt);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppointmentsCompanion toCompanion(bool nullToAbsent) {
    return AppointmentsCompanion(
      id: Value(id),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      jobId: Value(jobId),
      status: Value(status),
      startsAt: Value(startsAt),
      endsAt: endsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endsAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Appointment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Appointment(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      jobId: serializer.fromJson<int>(json['jobId']),
      status: $AppointmentsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      startsAt: serializer.fromJson<DateTime>(json['startsAt']),
      endsAt: serializer.fromJson<DateTime?>(json['endsAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String?>(remoteId),
      'jobId': serializer.toJson<int>(jobId),
      'status': serializer.toJson<String>(
        $AppointmentsTable.$converterstatus.toJson(status),
      ),
      'startsAt': serializer.toJson<DateTime>(startsAt),
      'endsAt': serializer.toJson<DateTime?>(endsAt),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Appointment copyWith({
    int? id,
    Value<String?> remoteId = const Value.absent(),
    int? jobId,
    AppointmentStatus? status,
    DateTime? startsAt,
    Value<DateTime?> endsAt = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Appointment(
    id: id ?? this.id,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    jobId: jobId ?? this.jobId,
    status: status ?? this.status,
    startsAt: startsAt ?? this.startsAt,
    endsAt: endsAt.present ? endsAt.value : this.endsAt,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Appointment copyWithCompanion(AppointmentsCompanion data) {
    return Appointment(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      jobId: data.jobId.present ? data.jobId.value : this.jobId,
      status: data.status.present ? data.status.value : this.status,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      endsAt: data.endsAt.present ? data.endsAt.value : this.endsAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Appointment(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('jobId: $jobId, ')
          ..write('status: $status, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    jobId,
    status,
    startsAt,
    endsAt,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Appointment &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.jobId == this.jobId &&
          other.status == this.status &&
          other.startsAt == this.startsAt &&
          other.endsAt == this.endsAt &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AppointmentsCompanion extends UpdateCompanion<Appointment> {
  final Value<int> id;
  final Value<String?> remoteId;
  final Value<int> jobId;
  final Value<AppointmentStatus> status;
  final Value<DateTime> startsAt;
  final Value<DateTime?> endsAt;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const AppointmentsCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.jobId = const Value.absent(),
    this.status = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AppointmentsCompanion.insert({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    required int jobId,
    required AppointmentStatus status,
    required DateTime startsAt,
    this.endsAt = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : jobId = Value(jobId),
       status = Value(status),
       startsAt = Value(startsAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Appointment> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<int>? jobId,
    Expression<String>? status,
    Expression<DateTime>? startsAt,
    Expression<DateTime>? endsAt,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (jobId != null) 'job_id': jobId,
      if (status != null) 'status': status,
      if (startsAt != null) 'starts_at': startsAt,
      if (endsAt != null) 'ends_at': endsAt,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AppointmentsCompanion copyWith({
    Value<int>? id,
    Value<String?>? remoteId,
    Value<int>? jobId,
    Value<AppointmentStatus>? status,
    Value<DateTime>? startsAt,
    Value<DateTime?>? endsAt,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return AppointmentsCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      jobId: jobId ?? this.jobId,
      status: status ?? this.status,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (jobId.present) {
      map['job_id'] = Variable<int>(jobId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $AppointmentsTable.$converterstatus.toSql(status.value),
      );
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<DateTime>(startsAt.value);
    }
    if (endsAt.present) {
      map['ends_at'] = Variable<DateTime>(endsAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppointmentsCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('jobId: $jobId, ')
          ..write('status: $status, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $InvoicesTable extends Invoices with TableInfo<$InvoicesTable, Invoice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jobIdMeta = const VerificationMeta('jobId');
  @override
  late final GeneratedColumn<int> jobId = GeneratedColumn<int>(
    'job_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES jobs (id)',
    ),
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<int> customerId = GeneratedColumn<int>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES customers (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<InvoiceStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<InvoiceStatus>($InvoicesTable.$converterstatus);
  static const VerificationMeta _totalCentsMeta = const VerificationMeta(
    'totalCents',
  );
  @override
  late final GeneratedColumn<double> totalCents = GeneratedColumn<double>(
    'total_cents',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pdfUrlMeta = const VerificationMeta('pdfUrl');
  @override
  late final GeneratedColumn<String> pdfUrl = GeneratedColumn<String>(
    'pdf_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sentAtMeta = const VerificationMeta('sentAt');
  @override
  late final GeneratedColumn<DateTime> sentAt = GeneratedColumn<DateTime>(
    'sent_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<DateTime> paidAt = GeneratedColumn<DateTime>(
    'paid_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemsJsonMeta = const VerificationMeta(
    'itemsJson',
  );
  @override
  late final GeneratedColumn<String> itemsJson = GeneratedColumn<String>(
    'items_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taxRateMeta = const VerificationMeta(
    'taxRate',
  );
  @override
  late final GeneratedColumn<double> taxRate = GeneratedColumn<double>(
    'tax_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _discountCentsMeta = const VerificationMeta(
    'discountCents',
  );
  @override
  late final GeneratedColumn<double> discountCents = GeneratedColumn<double>(
    'discount_cents',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    ownerUserId,
    jobId,
    customerId,
    status,
    totalCents,
    pdfUrl,
    sentAt,
    paidAt,
    createdAt,
    updatedAt,
    itemsJson,
    taxRate,
    discountCents,
    notes,
    dueAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoices';
  @override
  VerificationContext validateIntegrity(
    Insertable<Invoice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('job_id')) {
      context.handle(
        _jobIdMeta,
        jobId.isAcceptableOrUnknown(data['job_id']!, _jobIdMeta),
      );
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('total_cents')) {
      context.handle(
        _totalCentsMeta,
        totalCents.isAcceptableOrUnknown(data['total_cents']!, _totalCentsMeta),
      );
    }
    if (data.containsKey('pdf_url')) {
      context.handle(
        _pdfUrlMeta,
        pdfUrl.isAcceptableOrUnknown(data['pdf_url']!, _pdfUrlMeta),
      );
    }
    if (data.containsKey('sent_at')) {
      context.handle(
        _sentAtMeta,
        sentAt.isAcceptableOrUnknown(data['sent_at']!, _sentAtMeta),
      );
    }
    if (data.containsKey('paid_at')) {
      context.handle(
        _paidAtMeta,
        paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('items_json')) {
      context.handle(
        _itemsJsonMeta,
        itemsJson.isAcceptableOrUnknown(data['items_json']!, _itemsJsonMeta),
      );
    }
    if (data.containsKey('tax_rate')) {
      context.handle(
        _taxRateMeta,
        taxRate.isAcceptableOrUnknown(data['tax_rate']!, _taxRateMeta),
      );
    }
    if (data.containsKey('discount_cents')) {
      context.handle(
        _discountCentsMeta,
        discountCents.isAcceptableOrUnknown(
          data['discount_cents']!,
          _discountCentsMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Invoice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Invoice(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      jobId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}job_id'],
      ),
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}customer_id'],
      ),
      status: $InvoicesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      totalCents: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_cents'],
      )!,
      pdfUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pdf_url'],
      ),
      sentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sent_at'],
      ),
      paidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paid_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      itemsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}items_json'],
      ),
      taxRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tax_rate'],
      )!,
      discountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}discount_cents'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      ),
    );
  }

  @override
  $InvoicesTable createAlias(String alias) {
    return $InvoicesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<InvoiceStatus, String, String> $converterstatus =
      const EnumNameConverter<InvoiceStatus>(InvoiceStatus.values);
}

class Invoice extends DataClass implements Insertable<Invoice> {
  final int id;
  final String? remoteId;
  final String ownerUserId;
  final int? jobId;
  final int? customerId;
  final InvoiceStatus status;
  final double totalCents;
  final String? pdfUrl;
  final DateTime? sentAt;
  final DateTime? paidAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? itemsJson;
  final double taxRate;
  final double discountCents;
  final String? notes;
  final DateTime? dueAt;
  const Invoice({
    required this.id,
    this.remoteId,
    required this.ownerUserId,
    this.jobId,
    this.customerId,
    required this.status,
    required this.totalCents,
    this.pdfUrl,
    this.sentAt,
    this.paidAt,
    required this.createdAt,
    required this.updatedAt,
    this.itemsJson,
    required this.taxRate,
    required this.discountCents,
    this.notes,
    this.dueAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    map['owner_user_id'] = Variable<String>(ownerUserId);
    if (!nullToAbsent || jobId != null) {
      map['job_id'] = Variable<int>(jobId);
    }
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<int>(customerId);
    }
    {
      map['status'] = Variable<String>(
        $InvoicesTable.$converterstatus.toSql(status),
      );
    }
    map['total_cents'] = Variable<double>(totalCents);
    if (!nullToAbsent || pdfUrl != null) {
      map['pdf_url'] = Variable<String>(pdfUrl);
    }
    if (!nullToAbsent || sentAt != null) {
      map['sent_at'] = Variable<DateTime>(sentAt);
    }
    if (!nullToAbsent || paidAt != null) {
      map['paid_at'] = Variable<DateTime>(paidAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || itemsJson != null) {
      map['items_json'] = Variable<String>(itemsJson);
    }
    map['tax_rate'] = Variable<double>(taxRate);
    map['discount_cents'] = Variable<double>(discountCents);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<DateTime>(dueAt);
    }
    return map;
  }

  InvoicesCompanion toCompanion(bool nullToAbsent) {
    return InvoicesCompanion(
      id: Value(id),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      ownerUserId: Value(ownerUserId),
      jobId: jobId == null && nullToAbsent
          ? const Value.absent()
          : Value(jobId),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      status: Value(status),
      totalCents: Value(totalCents),
      pdfUrl: pdfUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(pdfUrl),
      sentAt: sentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(sentAt),
      paidAt: paidAt == null && nullToAbsent
          ? const Value.absent()
          : Value(paidAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      itemsJson: itemsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(itemsJson),
      taxRate: Value(taxRate),
      discountCents: Value(discountCents),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      dueAt: dueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dueAt),
    );
  }

  factory Invoice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Invoice(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      jobId: serializer.fromJson<int?>(json['jobId']),
      customerId: serializer.fromJson<int?>(json['customerId']),
      status: $InvoicesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      totalCents: serializer.fromJson<double>(json['totalCents']),
      pdfUrl: serializer.fromJson<String?>(json['pdfUrl']),
      sentAt: serializer.fromJson<DateTime?>(json['sentAt']),
      paidAt: serializer.fromJson<DateTime?>(json['paidAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      itemsJson: serializer.fromJson<String?>(json['itemsJson']),
      taxRate: serializer.fromJson<double>(json['taxRate']),
      discountCents: serializer.fromJson<double>(json['discountCents']),
      notes: serializer.fromJson<String?>(json['notes']),
      dueAt: serializer.fromJson<DateTime?>(json['dueAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String?>(remoteId),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'jobId': serializer.toJson<int?>(jobId),
      'customerId': serializer.toJson<int?>(customerId),
      'status': serializer.toJson<String>(
        $InvoicesTable.$converterstatus.toJson(status),
      ),
      'totalCents': serializer.toJson<double>(totalCents),
      'pdfUrl': serializer.toJson<String?>(pdfUrl),
      'sentAt': serializer.toJson<DateTime?>(sentAt),
      'paidAt': serializer.toJson<DateTime?>(paidAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'itemsJson': serializer.toJson<String?>(itemsJson),
      'taxRate': serializer.toJson<double>(taxRate),
      'discountCents': serializer.toJson<double>(discountCents),
      'notes': serializer.toJson<String?>(notes),
      'dueAt': serializer.toJson<DateTime?>(dueAt),
    };
  }

  Invoice copyWith({
    int? id,
    Value<String?> remoteId = const Value.absent(),
    String? ownerUserId,
    Value<int?> jobId = const Value.absent(),
    Value<int?> customerId = const Value.absent(),
    InvoiceStatus? status,
    double? totalCents,
    Value<String?> pdfUrl = const Value.absent(),
    Value<DateTime?> sentAt = const Value.absent(),
    Value<DateTime?> paidAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<String?> itemsJson = const Value.absent(),
    double? taxRate,
    double? discountCents,
    Value<String?> notes = const Value.absent(),
    Value<DateTime?> dueAt = const Value.absent(),
  }) => Invoice(
    id: id ?? this.id,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    jobId: jobId.present ? jobId.value : this.jobId,
    customerId: customerId.present ? customerId.value : this.customerId,
    status: status ?? this.status,
    totalCents: totalCents ?? this.totalCents,
    pdfUrl: pdfUrl.present ? pdfUrl.value : this.pdfUrl,
    sentAt: sentAt.present ? sentAt.value : this.sentAt,
    paidAt: paidAt.present ? paidAt.value : this.paidAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    itemsJson: itemsJson.present ? itemsJson.value : this.itemsJson,
    taxRate: taxRate ?? this.taxRate,
    discountCents: discountCents ?? this.discountCents,
    notes: notes.present ? notes.value : this.notes,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
  );
  Invoice copyWithCompanion(InvoicesCompanion data) {
    return Invoice(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      jobId: data.jobId.present ? data.jobId.value : this.jobId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      status: data.status.present ? data.status.value : this.status,
      totalCents: data.totalCents.present
          ? data.totalCents.value
          : this.totalCents,
      pdfUrl: data.pdfUrl.present ? data.pdfUrl.value : this.pdfUrl,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      itemsJson: data.itemsJson.present ? data.itemsJson.value : this.itemsJson,
      taxRate: data.taxRate.present ? data.taxRate.value : this.taxRate,
      discountCents: data.discountCents.present
          ? data.discountCents.value
          : this.discountCents,
      notes: data.notes.present ? data.notes.value : this.notes,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Invoice(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('jobId: $jobId, ')
          ..write('customerId: $customerId, ')
          ..write('status: $status, ')
          ..write('totalCents: $totalCents, ')
          ..write('pdfUrl: $pdfUrl, ')
          ..write('sentAt: $sentAt, ')
          ..write('paidAt: $paidAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('itemsJson: $itemsJson, ')
          ..write('taxRate: $taxRate, ')
          ..write('discountCents: $discountCents, ')
          ..write('notes: $notes, ')
          ..write('dueAt: $dueAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    ownerUserId,
    jobId,
    customerId,
    status,
    totalCents,
    pdfUrl,
    sentAt,
    paidAt,
    createdAt,
    updatedAt,
    itemsJson,
    taxRate,
    discountCents,
    notes,
    dueAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Invoice &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.ownerUserId == this.ownerUserId &&
          other.jobId == this.jobId &&
          other.customerId == this.customerId &&
          other.status == this.status &&
          other.totalCents == this.totalCents &&
          other.pdfUrl == this.pdfUrl &&
          other.sentAt == this.sentAt &&
          other.paidAt == this.paidAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.itemsJson == this.itemsJson &&
          other.taxRate == this.taxRate &&
          other.discountCents == this.discountCents &&
          other.notes == this.notes &&
          other.dueAt == this.dueAt);
}

class InvoicesCompanion extends UpdateCompanion<Invoice> {
  final Value<int> id;
  final Value<String?> remoteId;
  final Value<String> ownerUserId;
  final Value<int?> jobId;
  final Value<int?> customerId;
  final Value<InvoiceStatus> status;
  final Value<double> totalCents;
  final Value<String?> pdfUrl;
  final Value<DateTime?> sentAt;
  final Value<DateTime?> paidAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String?> itemsJson;
  final Value<double> taxRate;
  final Value<double> discountCents;
  final Value<String?> notes;
  final Value<DateTime?> dueAt;
  const InvoicesCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.jobId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.status = const Value.absent(),
    this.totalCents = const Value.absent(),
    this.pdfUrl = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.itemsJson = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.discountCents = const Value.absent(),
    this.notes = const Value.absent(),
    this.dueAt = const Value.absent(),
  });
  InvoicesCompanion.insert({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    required String ownerUserId,
    this.jobId = const Value.absent(),
    this.customerId = const Value.absent(),
    required InvoiceStatus status,
    this.totalCents = const Value.absent(),
    this.pdfUrl = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.paidAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.itemsJson = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.discountCents = const Value.absent(),
    this.notes = const Value.absent(),
    this.dueAt = const Value.absent(),
  }) : ownerUserId = Value(ownerUserId),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Invoice> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? ownerUserId,
    Expression<int>? jobId,
    Expression<int>? customerId,
    Expression<String>? status,
    Expression<double>? totalCents,
    Expression<String>? pdfUrl,
    Expression<DateTime>? sentAt,
    Expression<DateTime>? paidAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? itemsJson,
    Expression<double>? taxRate,
    Expression<double>? discountCents,
    Expression<String>? notes,
    Expression<DateTime>? dueAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (jobId != null) 'job_id': jobId,
      if (customerId != null) 'customer_id': customerId,
      if (status != null) 'status': status,
      if (totalCents != null) 'total_cents': totalCents,
      if (pdfUrl != null) 'pdf_url': pdfUrl,
      if (sentAt != null) 'sent_at': sentAt,
      if (paidAt != null) 'paid_at': paidAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (itemsJson != null) 'items_json': itemsJson,
      if (taxRate != null) 'tax_rate': taxRate,
      if (discountCents != null) 'discount_cents': discountCents,
      if (notes != null) 'notes': notes,
      if (dueAt != null) 'due_at': dueAt,
    });
  }

  InvoicesCompanion copyWith({
    Value<int>? id,
    Value<String?>? remoteId,
    Value<String>? ownerUserId,
    Value<int?>? jobId,
    Value<int?>? customerId,
    Value<InvoiceStatus>? status,
    Value<double>? totalCents,
    Value<String?>? pdfUrl,
    Value<DateTime?>? sentAt,
    Value<DateTime?>? paidAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String?>? itemsJson,
    Value<double>? taxRate,
    Value<double>? discountCents,
    Value<String?>? notes,
    Value<DateTime?>? dueAt,
  }) {
    return InvoicesCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      jobId: jobId ?? this.jobId,
      customerId: customerId ?? this.customerId,
      status: status ?? this.status,
      totalCents: totalCents ?? this.totalCents,
      pdfUrl: pdfUrl ?? this.pdfUrl,
      sentAt: sentAt ?? this.sentAt,
      paidAt: paidAt ?? this.paidAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      itemsJson: itemsJson ?? this.itemsJson,
      taxRate: taxRate ?? this.taxRate,
      discountCents: discountCents ?? this.discountCents,
      notes: notes ?? this.notes,
      dueAt: dueAt ?? this.dueAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (jobId.present) {
      map['job_id'] = Variable<int>(jobId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<int>(customerId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $InvoicesTable.$converterstatus.toSql(status.value),
      );
    }
    if (totalCents.present) {
      map['total_cents'] = Variable<double>(totalCents.value);
    }
    if (pdfUrl.present) {
      map['pdf_url'] = Variable<String>(pdfUrl.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<DateTime>(sentAt.value);
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<DateTime>(paidAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (itemsJson.present) {
      map['items_json'] = Variable<String>(itemsJson.value);
    }
    if (taxRate.present) {
      map['tax_rate'] = Variable<double>(taxRate.value);
    }
    if (discountCents.present) {
      map['discount_cents'] = Variable<double>(discountCents.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoicesCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('jobId: $jobId, ')
          ..write('customerId: $customerId, ')
          ..write('status: $status, ')
          ..write('totalCents: $totalCents, ')
          ..write('pdfUrl: $pdfUrl, ')
          ..write('sentAt: $sentAt, ')
          ..write('paidAt: $paidAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('itemsJson: $itemsJson, ')
          ..write('taxRate: $taxRate, ')
          ..write('discountCents: $discountCents, ')
          ..write('notes: $notes, ')
          ..write('dueAt: $dueAt')
          ..write(')'))
        .toString();
  }
}

class $ReceiptsTable extends Receipts with TableInfo<$ReceiptsTable, Receipt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReceiptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jobIdMeta = const VerificationMeta('jobId');
  @override
  late final GeneratedColumn<int> jobId = GeneratedColumn<int>(
    'job_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES jobs (id)',
    ),
  );
  static const VerificationMeta _vendorMeta = const VerificationMeta('vendor');
  @override
  late final GeneratedColumn<String> vendor = GeneratedColumn<String>(
    'vendor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalCentsMeta = const VerificationMeta(
    'totalCents',
  );
  @override
  late final GeneratedColumn<double> totalCents = GeneratedColumn<double>(
    'total_cents',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemsJsonMeta = const VerificationMeta(
    'itemsJson',
  );
  @override
  late final GeneratedColumn<String> itemsJson = GeneratedColumn<String>(
    'items_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _capturedAtMeta = const VerificationMeta(
    'capturedAt',
  );
  @override
  late final GeneratedColumn<DateTime> capturedAt = GeneratedColumn<DateTime>(
    'captured_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoUrlMeta = const VerificationMeta(
    'photoUrl',
  );
  @override
  late final GeneratedColumn<String> photoUrl = GeneratedColumn<String>(
    'photo_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    ownerUserId,
    jobId,
    vendor,
    totalCents,
    itemsJson,
    photoPath,
    capturedAt,
    createdAt,
    category,
    notes,
    photoUrl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receipts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Receipt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('job_id')) {
      context.handle(
        _jobIdMeta,
        jobId.isAcceptableOrUnknown(data['job_id']!, _jobIdMeta),
      );
    }
    if (data.containsKey('vendor')) {
      context.handle(
        _vendorMeta,
        vendor.isAcceptableOrUnknown(data['vendor']!, _vendorMeta),
      );
    }
    if (data.containsKey('total_cents')) {
      context.handle(
        _totalCentsMeta,
        totalCents.isAcceptableOrUnknown(data['total_cents']!, _totalCentsMeta),
      );
    }
    if (data.containsKey('items_json')) {
      context.handle(
        _itemsJsonMeta,
        itemsJson.isAcceptableOrUnknown(data['items_json']!, _itemsJsonMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    } else if (isInserting) {
      context.missing(_photoPathMeta);
    }
    if (data.containsKey('captured_at')) {
      context.handle(
        _capturedAtMeta,
        capturedAt.isAcceptableOrUnknown(data['captured_at']!, _capturedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('photo_url')) {
      context.handle(
        _photoUrlMeta,
        photoUrl.isAcceptableOrUnknown(data['photo_url']!, _photoUrlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Receipt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Receipt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      jobId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}job_id'],
      ),
      vendor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vendor'],
      ),
      totalCents: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_cents'],
      ),
      itemsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}items_json'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      )!,
      capturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}captured_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      photoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_url'],
      ),
    );
  }

  @override
  $ReceiptsTable createAlias(String alias) {
    return $ReceiptsTable(attachedDatabase, alias);
  }
}

class Receipt extends DataClass implements Insertable<Receipt> {
  final int id;
  final String? remoteId;
  final String ownerUserId;
  final int? jobId;
  final String? vendor;
  final double? totalCents;
  final String? itemsJson;
  final String photoPath;
  final DateTime capturedAt;
  final DateTime createdAt;
  final String? category;
  final String? notes;

  /// v17: where the photo lives in the account. [photoPath] is this device's
  /// copy and is what shows offline; on a new phone that file is gone and this
  /// is the only way the proof behind the deduction still exists.
  final String? photoUrl;
  const Receipt({
    required this.id,
    this.remoteId,
    required this.ownerUserId,
    this.jobId,
    this.vendor,
    this.totalCents,
    this.itemsJson,
    required this.photoPath,
    required this.capturedAt,
    required this.createdAt,
    this.category,
    this.notes,
    this.photoUrl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    map['owner_user_id'] = Variable<String>(ownerUserId);
    if (!nullToAbsent || jobId != null) {
      map['job_id'] = Variable<int>(jobId);
    }
    if (!nullToAbsent || vendor != null) {
      map['vendor'] = Variable<String>(vendor);
    }
    if (!nullToAbsent || totalCents != null) {
      map['total_cents'] = Variable<double>(totalCents);
    }
    if (!nullToAbsent || itemsJson != null) {
      map['items_json'] = Variable<String>(itemsJson);
    }
    map['photo_path'] = Variable<String>(photoPath);
    map['captured_at'] = Variable<DateTime>(capturedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || photoUrl != null) {
      map['photo_url'] = Variable<String>(photoUrl);
    }
    return map;
  }

  ReceiptsCompanion toCompanion(bool nullToAbsent) {
    return ReceiptsCompanion(
      id: Value(id),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      ownerUserId: Value(ownerUserId),
      jobId: jobId == null && nullToAbsent
          ? const Value.absent()
          : Value(jobId),
      vendor: vendor == null && nullToAbsent
          ? const Value.absent()
          : Value(vendor),
      totalCents: totalCents == null && nullToAbsent
          ? const Value.absent()
          : Value(totalCents),
      itemsJson: itemsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(itemsJson),
      photoPath: Value(photoPath),
      capturedAt: Value(capturedAt),
      createdAt: Value(createdAt),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      photoUrl: photoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(photoUrl),
    );
  }

  factory Receipt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Receipt(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      jobId: serializer.fromJson<int?>(json['jobId']),
      vendor: serializer.fromJson<String?>(json['vendor']),
      totalCents: serializer.fromJson<double?>(json['totalCents']),
      itemsJson: serializer.fromJson<String?>(json['itemsJson']),
      photoPath: serializer.fromJson<String>(json['photoPath']),
      capturedAt: serializer.fromJson<DateTime>(json['capturedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      category: serializer.fromJson<String?>(json['category']),
      notes: serializer.fromJson<String?>(json['notes']),
      photoUrl: serializer.fromJson<String?>(json['photoUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String?>(remoteId),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'jobId': serializer.toJson<int?>(jobId),
      'vendor': serializer.toJson<String?>(vendor),
      'totalCents': serializer.toJson<double?>(totalCents),
      'itemsJson': serializer.toJson<String?>(itemsJson),
      'photoPath': serializer.toJson<String>(photoPath),
      'capturedAt': serializer.toJson<DateTime>(capturedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'category': serializer.toJson<String?>(category),
      'notes': serializer.toJson<String?>(notes),
      'photoUrl': serializer.toJson<String?>(photoUrl),
    };
  }

  Receipt copyWith({
    int? id,
    Value<String?> remoteId = const Value.absent(),
    String? ownerUserId,
    Value<int?> jobId = const Value.absent(),
    Value<String?> vendor = const Value.absent(),
    Value<double?> totalCents = const Value.absent(),
    Value<String?> itemsJson = const Value.absent(),
    String? photoPath,
    DateTime? capturedAt,
    DateTime? createdAt,
    Value<String?> category = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> photoUrl = const Value.absent(),
  }) => Receipt(
    id: id ?? this.id,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    jobId: jobId.present ? jobId.value : this.jobId,
    vendor: vendor.present ? vendor.value : this.vendor,
    totalCents: totalCents.present ? totalCents.value : this.totalCents,
    itemsJson: itemsJson.present ? itemsJson.value : this.itemsJson,
    photoPath: photoPath ?? this.photoPath,
    capturedAt: capturedAt ?? this.capturedAt,
    createdAt: createdAt ?? this.createdAt,
    category: category.present ? category.value : this.category,
    notes: notes.present ? notes.value : this.notes,
    photoUrl: photoUrl.present ? photoUrl.value : this.photoUrl,
  );
  Receipt copyWithCompanion(ReceiptsCompanion data) {
    return Receipt(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      jobId: data.jobId.present ? data.jobId.value : this.jobId,
      vendor: data.vendor.present ? data.vendor.value : this.vendor,
      totalCents: data.totalCents.present
          ? data.totalCents.value
          : this.totalCents,
      itemsJson: data.itemsJson.present ? data.itemsJson.value : this.itemsJson,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      capturedAt: data.capturedAt.present
          ? data.capturedAt.value
          : this.capturedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      category: data.category.present ? data.category.value : this.category,
      notes: data.notes.present ? data.notes.value : this.notes,
      photoUrl: data.photoUrl.present ? data.photoUrl.value : this.photoUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Receipt(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('jobId: $jobId, ')
          ..write('vendor: $vendor, ')
          ..write('totalCents: $totalCents, ')
          ..write('itemsJson: $itemsJson, ')
          ..write('photoPath: $photoPath, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('category: $category, ')
          ..write('notes: $notes, ')
          ..write('photoUrl: $photoUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    ownerUserId,
    jobId,
    vendor,
    totalCents,
    itemsJson,
    photoPath,
    capturedAt,
    createdAt,
    category,
    notes,
    photoUrl,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Receipt &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.ownerUserId == this.ownerUserId &&
          other.jobId == this.jobId &&
          other.vendor == this.vendor &&
          other.totalCents == this.totalCents &&
          other.itemsJson == this.itemsJson &&
          other.photoPath == this.photoPath &&
          other.capturedAt == this.capturedAt &&
          other.createdAt == this.createdAt &&
          other.category == this.category &&
          other.notes == this.notes &&
          other.photoUrl == this.photoUrl);
}

class ReceiptsCompanion extends UpdateCompanion<Receipt> {
  final Value<int> id;
  final Value<String?> remoteId;
  final Value<String> ownerUserId;
  final Value<int?> jobId;
  final Value<String?> vendor;
  final Value<double?> totalCents;
  final Value<String?> itemsJson;
  final Value<String> photoPath;
  final Value<DateTime> capturedAt;
  final Value<DateTime> createdAt;
  final Value<String?> category;
  final Value<String?> notes;
  final Value<String?> photoUrl;
  const ReceiptsCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.jobId = const Value.absent(),
    this.vendor = const Value.absent(),
    this.totalCents = const Value.absent(),
    this.itemsJson = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.category = const Value.absent(),
    this.notes = const Value.absent(),
    this.photoUrl = const Value.absent(),
  });
  ReceiptsCompanion.insert({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    required String ownerUserId,
    this.jobId = const Value.absent(),
    this.vendor = const Value.absent(),
    this.totalCents = const Value.absent(),
    this.itemsJson = const Value.absent(),
    required String photoPath,
    required DateTime capturedAt,
    required DateTime createdAt,
    this.category = const Value.absent(),
    this.notes = const Value.absent(),
    this.photoUrl = const Value.absent(),
  }) : ownerUserId = Value(ownerUserId),
       photoPath = Value(photoPath),
       capturedAt = Value(capturedAt),
       createdAt = Value(createdAt);
  static Insertable<Receipt> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? ownerUserId,
    Expression<int>? jobId,
    Expression<String>? vendor,
    Expression<double>? totalCents,
    Expression<String>? itemsJson,
    Expression<String>? photoPath,
    Expression<DateTime>? capturedAt,
    Expression<DateTime>? createdAt,
    Expression<String>? category,
    Expression<String>? notes,
    Expression<String>? photoUrl,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (jobId != null) 'job_id': jobId,
      if (vendor != null) 'vendor': vendor,
      if (totalCents != null) 'total_cents': totalCents,
      if (itemsJson != null) 'items_json': itemsJson,
      if (photoPath != null) 'photo_path': photoPath,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (category != null) 'category': category,
      if (notes != null) 'notes': notes,
      if (photoUrl != null) 'photo_url': photoUrl,
    });
  }

  ReceiptsCompanion copyWith({
    Value<int>? id,
    Value<String?>? remoteId,
    Value<String>? ownerUserId,
    Value<int?>? jobId,
    Value<String?>? vendor,
    Value<double?>? totalCents,
    Value<String?>? itemsJson,
    Value<String>? photoPath,
    Value<DateTime>? capturedAt,
    Value<DateTime>? createdAt,
    Value<String?>? category,
    Value<String?>? notes,
    Value<String?>? photoUrl,
  }) {
    return ReceiptsCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      jobId: jobId ?? this.jobId,
      vendor: vendor ?? this.vendor,
      totalCents: totalCents ?? this.totalCents,
      itemsJson: itemsJson ?? this.itemsJson,
      photoPath: photoPath ?? this.photoPath,
      capturedAt: capturedAt ?? this.capturedAt,
      createdAt: createdAt ?? this.createdAt,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (jobId.present) {
      map['job_id'] = Variable<int>(jobId.value);
    }
    if (vendor.present) {
      map['vendor'] = Variable<String>(vendor.value);
    }
    if (totalCents.present) {
      map['total_cents'] = Variable<double>(totalCents.value);
    }
    if (itemsJson.present) {
      map['items_json'] = Variable<String>(itemsJson.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<DateTime>(capturedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (photoUrl.present) {
      map['photo_url'] = Variable<String>(photoUrl.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptsCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('jobId: $jobId, ')
          ..write('vendor: $vendor, ')
          ..write('totalCents: $totalCents, ')
          ..write('itemsJson: $itemsJson, ')
          ..write('photoPath: $photoPath, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('category: $category, ')
          ..write('notes: $notes, ')
          ..write('photoUrl: $photoUrl')
          ..write(')'))
        .toString();
  }
}

class $MileageLogsTable extends MileageLogs
    with TableInfo<$MileageLogsTable, MileageLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MileageLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jobIdMeta = const VerificationMeta('jobId');
  @override
  late final GeneratedColumn<int> jobId = GeneratedColumn<int>(
    'job_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES jobs (id)',
    ),
  );
  static const VerificationMeta _milesMeta = const VerificationMeta('miles');
  @override
  late final GeneratedColumn<double> miles = GeneratedColumn<double>(
    'miles',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _polylineJsonMeta = const VerificationMeta(
    'polylineJson',
  );
  @override
  late final GeneratedColumn<String> polylineJson = GeneratedColumn<String>(
    'polyline_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _purposeMeta = const VerificationMeta(
    'purpose',
  );
  @override
  late final GeneratedColumn<String> purpose = GeneratedColumn<String>(
    'purpose',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    ownerUserId,
    jobId,
    miles,
    polylineJson,
    startedAt,
    endedAt,
    notes,
    createdAt,
    purpose,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mileage_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<MileageLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('job_id')) {
      context.handle(
        _jobIdMeta,
        jobId.isAcceptableOrUnknown(data['job_id']!, _jobIdMeta),
      );
    }
    if (data.containsKey('miles')) {
      context.handle(
        _milesMeta,
        miles.isAcceptableOrUnknown(data['miles']!, _milesMeta),
      );
    } else if (isInserting) {
      context.missing(_milesMeta);
    }
    if (data.containsKey('polyline_json')) {
      context.handle(
        _polylineJsonMeta,
        polylineJson.isAcceptableOrUnknown(
          data['polyline_json']!,
          _polylineJsonMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('purpose')) {
      context.handle(
        _purposeMeta,
        purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MileageLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MileageLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      jobId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}job_id'],
      ),
      miles: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}miles'],
      )!,
      polylineJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}polyline_json'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      purpose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purpose'],
      ),
    );
  }

  @override
  $MileageLogsTable createAlias(String alias) {
    return $MileageLogsTable(attachedDatabase, alias);
  }
}

class MileageLog extends DataClass implements Insertable<MileageLog> {
  final int id;
  final String? remoteId;
  final String ownerUserId;
  final int? jobId;
  final double miles;
  final String? polylineJson;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String? notes;
  final DateTime createdAt;
  final String? purpose;
  const MileageLog({
    required this.id,
    this.remoteId,
    required this.ownerUserId,
    this.jobId,
    required this.miles,
    this.polylineJson,
    required this.startedAt,
    this.endedAt,
    this.notes,
    required this.createdAt,
    this.purpose,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    map['owner_user_id'] = Variable<String>(ownerUserId);
    if (!nullToAbsent || jobId != null) {
      map['job_id'] = Variable<int>(jobId);
    }
    map['miles'] = Variable<double>(miles);
    if (!nullToAbsent || polylineJson != null) {
      map['polyline_json'] = Variable<String>(polylineJson);
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || purpose != null) {
      map['purpose'] = Variable<String>(purpose);
    }
    return map;
  }

  MileageLogsCompanion toCompanion(bool nullToAbsent) {
    return MileageLogsCompanion(
      id: Value(id),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      ownerUserId: Value(ownerUserId),
      jobId: jobId == null && nullToAbsent
          ? const Value.absent()
          : Value(jobId),
      miles: Value(miles),
      polylineJson: polylineJson == null && nullToAbsent
          ? const Value.absent()
          : Value(polylineJson),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      purpose: purpose == null && nullToAbsent
          ? const Value.absent()
          : Value(purpose),
    );
  }

  factory MileageLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MileageLog(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      jobId: serializer.fromJson<int?>(json['jobId']),
      miles: serializer.fromJson<double>(json['miles']),
      polylineJson: serializer.fromJson<String?>(json['polylineJson']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      purpose: serializer.fromJson<String?>(json['purpose']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String?>(remoteId),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'jobId': serializer.toJson<int?>(jobId),
      'miles': serializer.toJson<double>(miles),
      'polylineJson': serializer.toJson<String?>(polylineJson),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'purpose': serializer.toJson<String?>(purpose),
    };
  }

  MileageLog copyWith({
    int? id,
    Value<String?> remoteId = const Value.absent(),
    String? ownerUserId,
    Value<int?> jobId = const Value.absent(),
    double? miles,
    Value<String?> polylineJson = const Value.absent(),
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    Value<String?> purpose = const Value.absent(),
  }) => MileageLog(
    id: id ?? this.id,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    jobId: jobId.present ? jobId.value : this.jobId,
    miles: miles ?? this.miles,
    polylineJson: polylineJson.present ? polylineJson.value : this.polylineJson,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    purpose: purpose.present ? purpose.value : this.purpose,
  );
  MileageLog copyWithCompanion(MileageLogsCompanion data) {
    return MileageLog(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      jobId: data.jobId.present ? data.jobId.value : this.jobId,
      miles: data.miles.present ? data.miles.value : this.miles,
      polylineJson: data.polylineJson.present
          ? data.polylineJson.value
          : this.polylineJson,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MileageLog(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('jobId: $jobId, ')
          ..write('miles: $miles, ')
          ..write('polylineJson: $polylineJson, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('purpose: $purpose')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    ownerUserId,
    jobId,
    miles,
    polylineJson,
    startedAt,
    endedAt,
    notes,
    createdAt,
    purpose,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MileageLog &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.ownerUserId == this.ownerUserId &&
          other.jobId == this.jobId &&
          other.miles == this.miles &&
          other.polylineJson == this.polylineJson &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.purpose == this.purpose);
}

class MileageLogsCompanion extends UpdateCompanion<MileageLog> {
  final Value<int> id;
  final Value<String?> remoteId;
  final Value<String> ownerUserId;
  final Value<int?> jobId;
  final Value<double> miles;
  final Value<String?> polylineJson;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<String?> purpose;
  const MileageLogsCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.jobId = const Value.absent(),
    this.miles = const Value.absent(),
    this.polylineJson = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.purpose = const Value.absent(),
  });
  MileageLogsCompanion.insert({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    required String ownerUserId,
    this.jobId = const Value.absent(),
    required double miles,
    this.polylineJson = const Value.absent(),
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    this.purpose = const Value.absent(),
  }) : ownerUserId = Value(ownerUserId),
       miles = Value(miles),
       startedAt = Value(startedAt),
       createdAt = Value(createdAt);
  static Insertable<MileageLog> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? ownerUserId,
    Expression<int>? jobId,
    Expression<double>? miles,
    Expression<String>? polylineJson,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<String>? purpose,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (jobId != null) 'job_id': jobId,
      if (miles != null) 'miles': miles,
      if (polylineJson != null) 'polyline_json': polylineJson,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (purpose != null) 'purpose': purpose,
    });
  }

  MileageLogsCompanion copyWith({
    Value<int>? id,
    Value<String?>? remoteId,
    Value<String>? ownerUserId,
    Value<int?>? jobId,
    Value<double>? miles,
    Value<String?>? polylineJson,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<String?>? purpose,
  }) {
    return MileageLogsCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      jobId: jobId ?? this.jobId,
      miles: miles ?? this.miles,
      polylineJson: polylineJson ?? this.polylineJson,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      purpose: purpose ?? this.purpose,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (jobId.present) {
      map['job_id'] = Variable<int>(jobId.value);
    }
    if (miles.present) {
      map['miles'] = Variable<double>(miles.value);
    }
    if (polylineJson.present) {
      map['polyline_json'] = Variable<String>(polylineJson.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MileageLogsCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('jobId: $jobId, ')
          ..write('miles: $miles, ')
          ..write('polylineJson: $polylineJson, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('purpose: $purpose')
          ..write(')'))
        .toString();
  }
}

class $PostsTable extends Posts with TableInfo<$PostsTable, Post> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PostsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta(
    'authorName',
  );
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jobIdMeta = const VerificationMeta('jobId');
  @override
  late final GeneratedColumn<int> jobId = GeneratedColumn<int>(
    'job_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES jobs (id)',
    ),
  );
  static const VerificationMeta _captionMeta = const VerificationMeta(
    'caption',
  );
  @override
  late final GeneratedColumn<String> caption = GeneratedColumn<String>(
    'caption',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _beforePhotosJsonMeta = const VerificationMeta(
    'beforePhotosJson',
  );
  @override
  late final GeneratedColumn<String> beforePhotosJson = GeneratedColumn<String>(
    'before_photos_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _afterPhotosJsonMeta = const VerificationMeta(
    'afterPhotosJson',
  );
  @override
  late final GeneratedColumn<String> afterPhotosJson = GeneratedColumn<String>(
    'after_photos_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _videoJsonMeta = const VerificationMeta(
    'videoJson',
  );
  @override
  late final GeneratedColumn<String> videoJson = GeneratedColumn<String>(
    'video_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoriesJsonMeta = const VerificationMeta(
    'categoriesJson',
  );
  @override
  late final GeneratedColumn<String> categoriesJson = GeneratedColumn<String>(
    'categories_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceBreakdownJsonMeta =
      const VerificationMeta('priceBreakdownJson');
  @override
  late final GeneratedColumn<String> priceBreakdownJson =
      GeneratedColumn<String>(
        'price_breakdown_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<PriceVisibility, String>
  priceVisibility = GeneratedColumn<String>(
    'price_visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(PriceVisibility.ranged.name),
  ).withConverter<PriceVisibility>($PostsTable.$converterpriceVisibility);
  @override
  late final GeneratedColumnWithTypeConverter<PostAudience, String> audience =
      GeneratedColumn<String>(
        'audience',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(PostAudience.local.name),
      ).withConverter<PostAudience>($PostsTable.$converteraudience);
  static const VerificationMeta _neighborhoodMeta = const VerificationMeta(
    'neighborhood',
  );
  @override
  late final GeneratedColumn<String> neighborhood = GeneratedColumn<String>(
    'neighborhood',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _starRatingMeta = const VerificationMeta(
    'starRating',
  );
  @override
  late final GeneratedColumn<double> starRating = GeneratedColumn<double>(
    'star_rating',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _likeCountMeta = const VerificationMeta(
    'likeCount',
  );
  @override
  late final GeneratedColumn<int> likeCount = GeneratedColumn<int>(
    'like_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _commentCountMeta = const VerificationMeta(
    'commentCount',
  );
  @override
  late final GeneratedColumn<int> commentCount = GeneratedColumn<int>(
    'comment_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _shareCountMeta = const VerificationMeta(
    'shareCount',
  );
  @override
  late final GeneratedColumn<int> shareCount = GeneratedColumn<int>(
    'share_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _likedByMeMeta = const VerificationMeta(
    'likedByMe',
  );
  @override
  late final GeneratedColumn<bool> likedByMe = GeneratedColumn<bool>(
    'liked_by_me',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("liked_by_me" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PostStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(PostStatus.published.name),
      ).withConverter<PostStatus>($PostsTable.$converterstatus);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    ownerUserId,
    authorName,
    jobId,
    caption,
    beforePhotosJson,
    afterPhotosJson,
    videoJson,
    categoriesJson,
    priceBreakdownJson,
    priceVisibility,
    audience,
    neighborhood,
    city,
    state,
    starRating,
    likeCount,
    commentCount,
    shareCount,
    likedByMe,
    status,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'posts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Post> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
      );
    }
    if (data.containsKey('job_id')) {
      context.handle(
        _jobIdMeta,
        jobId.isAcceptableOrUnknown(data['job_id']!, _jobIdMeta),
      );
    }
    if (data.containsKey('caption')) {
      context.handle(
        _captionMeta,
        caption.isAcceptableOrUnknown(data['caption']!, _captionMeta),
      );
    }
    if (data.containsKey('before_photos_json')) {
      context.handle(
        _beforePhotosJsonMeta,
        beforePhotosJson.isAcceptableOrUnknown(
          data['before_photos_json']!,
          _beforePhotosJsonMeta,
        ),
      );
    }
    if (data.containsKey('after_photos_json')) {
      context.handle(
        _afterPhotosJsonMeta,
        afterPhotosJson.isAcceptableOrUnknown(
          data['after_photos_json']!,
          _afterPhotosJsonMeta,
        ),
      );
    }
    if (data.containsKey('video_json')) {
      context.handle(
        _videoJsonMeta,
        videoJson.isAcceptableOrUnknown(data['video_json']!, _videoJsonMeta),
      );
    }
    if (data.containsKey('categories_json')) {
      context.handle(
        _categoriesJsonMeta,
        categoriesJson.isAcceptableOrUnknown(
          data['categories_json']!,
          _categoriesJsonMeta,
        ),
      );
    }
    if (data.containsKey('price_breakdown_json')) {
      context.handle(
        _priceBreakdownJsonMeta,
        priceBreakdownJson.isAcceptableOrUnknown(
          data['price_breakdown_json']!,
          _priceBreakdownJsonMeta,
        ),
      );
    }
    if (data.containsKey('neighborhood')) {
      context.handle(
        _neighborhoodMeta,
        neighborhood.isAcceptableOrUnknown(
          data['neighborhood']!,
          _neighborhoodMeta,
        ),
      );
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('star_rating')) {
      context.handle(
        _starRatingMeta,
        starRating.isAcceptableOrUnknown(data['star_rating']!, _starRatingMeta),
      );
    }
    if (data.containsKey('like_count')) {
      context.handle(
        _likeCountMeta,
        likeCount.isAcceptableOrUnknown(data['like_count']!, _likeCountMeta),
      );
    }
    if (data.containsKey('comment_count')) {
      context.handle(
        _commentCountMeta,
        commentCount.isAcceptableOrUnknown(
          data['comment_count']!,
          _commentCountMeta,
        ),
      );
    }
    if (data.containsKey('share_count')) {
      context.handle(
        _shareCountMeta,
        shareCount.isAcceptableOrUnknown(data['share_count']!, _shareCountMeta),
      );
    }
    if (data.containsKey('liked_by_me')) {
      context.handle(
        _likedByMeMeta,
        likedByMe.isAcceptableOrUnknown(data['liked_by_me']!, _likedByMeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Post map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Post(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      ),
      jobId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}job_id'],
      ),
      caption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caption'],
      ),
      beforePhotosJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}before_photos_json'],
      ),
      afterPhotosJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}after_photos_json'],
      ),
      videoJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_json'],
      ),
      categoriesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categories_json'],
      ),
      priceBreakdownJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_breakdown_json'],
      ),
      priceVisibility: $PostsTable.$converterpriceVisibility.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}price_visibility'],
        )!,
      ),
      audience: $PostsTable.$converteraudience.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}audience'],
        )!,
      ),
      neighborhood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}neighborhood'],
      ),
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      ),
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      ),
      starRating: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}star_rating'],
      ),
      likeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}like_count'],
      )!,
      commentCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}comment_count'],
      )!,
      shareCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}share_count'],
      )!,
      likedByMe: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}liked_by_me'],
      )!,
      status: $PostsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PostsTable createAlias(String alias) {
    return $PostsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PriceVisibility, String, String>
  $converterpriceVisibility = const EnumNameConverter<PriceVisibility>(
    PriceVisibility.values,
  );
  static JsonTypeConverter2<PostAudience, String, String> $converteraudience =
      const EnumNameConverter<PostAudience>(PostAudience.values);
  static JsonTypeConverter2<PostStatus, String, String> $converterstatus =
      const EnumNameConverter<PostStatus>(PostStatus.values);
}

class Post extends DataClass implements Insertable<Post> {
  final int id;
  final String? remoteId;
  final String ownerUserId;
  final String? authorName;
  final int? jobId;
  final String? caption;
  final String? beforePhotosJson;
  final String? afterPhotosJson;

  /// Video media (JSON list of {url, thumbnail, processing, duration}), kept
  /// apart from photos so the card can render a player + an encoding state.
  final String? videoJson;
  final String? categoriesJson;
  final String? priceBreakdownJson;
  final PriceVisibility priceVisibility;
  final PostAudience audience;
  final String? neighborhood;
  final String? city;
  final String? state;
  final double? starRating;
  final int likeCount;
  final int commentCount;
  final int shareCount;
  final bool likedByMe;
  final PostStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Post({
    required this.id,
    this.remoteId,
    required this.ownerUserId,
    this.authorName,
    this.jobId,
    this.caption,
    this.beforePhotosJson,
    this.afterPhotosJson,
    this.videoJson,
    this.categoriesJson,
    this.priceBreakdownJson,
    required this.priceVisibility,
    required this.audience,
    this.neighborhood,
    this.city,
    this.state,
    this.starRating,
    required this.likeCount,
    required this.commentCount,
    required this.shareCount,
    required this.likedByMe,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    map['owner_user_id'] = Variable<String>(ownerUserId);
    if (!nullToAbsent || authorName != null) {
      map['author_name'] = Variable<String>(authorName);
    }
    if (!nullToAbsent || jobId != null) {
      map['job_id'] = Variable<int>(jobId);
    }
    if (!nullToAbsent || caption != null) {
      map['caption'] = Variable<String>(caption);
    }
    if (!nullToAbsent || beforePhotosJson != null) {
      map['before_photos_json'] = Variable<String>(beforePhotosJson);
    }
    if (!nullToAbsent || afterPhotosJson != null) {
      map['after_photos_json'] = Variable<String>(afterPhotosJson);
    }
    if (!nullToAbsent || videoJson != null) {
      map['video_json'] = Variable<String>(videoJson);
    }
    if (!nullToAbsent || categoriesJson != null) {
      map['categories_json'] = Variable<String>(categoriesJson);
    }
    if (!nullToAbsent || priceBreakdownJson != null) {
      map['price_breakdown_json'] = Variable<String>(priceBreakdownJson);
    }
    {
      map['price_visibility'] = Variable<String>(
        $PostsTable.$converterpriceVisibility.toSql(priceVisibility),
      );
    }
    {
      map['audience'] = Variable<String>(
        $PostsTable.$converteraudience.toSql(audience),
      );
    }
    if (!nullToAbsent || neighborhood != null) {
      map['neighborhood'] = Variable<String>(neighborhood);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || state != null) {
      map['state'] = Variable<String>(state);
    }
    if (!nullToAbsent || starRating != null) {
      map['star_rating'] = Variable<double>(starRating);
    }
    map['like_count'] = Variable<int>(likeCount);
    map['comment_count'] = Variable<int>(commentCount);
    map['share_count'] = Variable<int>(shareCount);
    map['liked_by_me'] = Variable<bool>(likedByMe);
    {
      map['status'] = Variable<String>(
        $PostsTable.$converterstatus.toSql(status),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PostsCompanion toCompanion(bool nullToAbsent) {
    return PostsCompanion(
      id: Value(id),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      ownerUserId: Value(ownerUserId),
      authorName: authorName == null && nullToAbsent
          ? const Value.absent()
          : Value(authorName),
      jobId: jobId == null && nullToAbsent
          ? const Value.absent()
          : Value(jobId),
      caption: caption == null && nullToAbsent
          ? const Value.absent()
          : Value(caption),
      beforePhotosJson: beforePhotosJson == null && nullToAbsent
          ? const Value.absent()
          : Value(beforePhotosJson),
      afterPhotosJson: afterPhotosJson == null && nullToAbsent
          ? const Value.absent()
          : Value(afterPhotosJson),
      videoJson: videoJson == null && nullToAbsent
          ? const Value.absent()
          : Value(videoJson),
      categoriesJson: categoriesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(categoriesJson),
      priceBreakdownJson: priceBreakdownJson == null && nullToAbsent
          ? const Value.absent()
          : Value(priceBreakdownJson),
      priceVisibility: Value(priceVisibility),
      audience: Value(audience),
      neighborhood: neighborhood == null && nullToAbsent
          ? const Value.absent()
          : Value(neighborhood),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      state: state == null && nullToAbsent
          ? const Value.absent()
          : Value(state),
      starRating: starRating == null && nullToAbsent
          ? const Value.absent()
          : Value(starRating),
      likeCount: Value(likeCount),
      commentCount: Value(commentCount),
      shareCount: Value(shareCount),
      likedByMe: Value(likedByMe),
      status: Value(status),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Post.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Post(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      authorName: serializer.fromJson<String?>(json['authorName']),
      jobId: serializer.fromJson<int?>(json['jobId']),
      caption: serializer.fromJson<String?>(json['caption']),
      beforePhotosJson: serializer.fromJson<String?>(json['beforePhotosJson']),
      afterPhotosJson: serializer.fromJson<String?>(json['afterPhotosJson']),
      videoJson: serializer.fromJson<String?>(json['videoJson']),
      categoriesJson: serializer.fromJson<String?>(json['categoriesJson']),
      priceBreakdownJson: serializer.fromJson<String?>(
        json['priceBreakdownJson'],
      ),
      priceVisibility: $PostsTable.$converterpriceVisibility.fromJson(
        serializer.fromJson<String>(json['priceVisibility']),
      ),
      audience: $PostsTable.$converteraudience.fromJson(
        serializer.fromJson<String>(json['audience']),
      ),
      neighborhood: serializer.fromJson<String?>(json['neighborhood']),
      city: serializer.fromJson<String?>(json['city']),
      state: serializer.fromJson<String?>(json['state']),
      starRating: serializer.fromJson<double?>(json['starRating']),
      likeCount: serializer.fromJson<int>(json['likeCount']),
      commentCount: serializer.fromJson<int>(json['commentCount']),
      shareCount: serializer.fromJson<int>(json['shareCount']),
      likedByMe: serializer.fromJson<bool>(json['likedByMe']),
      status: $PostsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String?>(remoteId),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'authorName': serializer.toJson<String?>(authorName),
      'jobId': serializer.toJson<int?>(jobId),
      'caption': serializer.toJson<String?>(caption),
      'beforePhotosJson': serializer.toJson<String?>(beforePhotosJson),
      'afterPhotosJson': serializer.toJson<String?>(afterPhotosJson),
      'videoJson': serializer.toJson<String?>(videoJson),
      'categoriesJson': serializer.toJson<String?>(categoriesJson),
      'priceBreakdownJson': serializer.toJson<String?>(priceBreakdownJson),
      'priceVisibility': serializer.toJson<String>(
        $PostsTable.$converterpriceVisibility.toJson(priceVisibility),
      ),
      'audience': serializer.toJson<String>(
        $PostsTable.$converteraudience.toJson(audience),
      ),
      'neighborhood': serializer.toJson<String?>(neighborhood),
      'city': serializer.toJson<String?>(city),
      'state': serializer.toJson<String?>(state),
      'starRating': serializer.toJson<double?>(starRating),
      'likeCount': serializer.toJson<int>(likeCount),
      'commentCount': serializer.toJson<int>(commentCount),
      'shareCount': serializer.toJson<int>(shareCount),
      'likedByMe': serializer.toJson<bool>(likedByMe),
      'status': serializer.toJson<String>(
        $PostsTable.$converterstatus.toJson(status),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Post copyWith({
    int? id,
    Value<String?> remoteId = const Value.absent(),
    String? ownerUserId,
    Value<String?> authorName = const Value.absent(),
    Value<int?> jobId = const Value.absent(),
    Value<String?> caption = const Value.absent(),
    Value<String?> beforePhotosJson = const Value.absent(),
    Value<String?> afterPhotosJson = const Value.absent(),
    Value<String?> videoJson = const Value.absent(),
    Value<String?> categoriesJson = const Value.absent(),
    Value<String?> priceBreakdownJson = const Value.absent(),
    PriceVisibility? priceVisibility,
    PostAudience? audience,
    Value<String?> neighborhood = const Value.absent(),
    Value<String?> city = const Value.absent(),
    Value<String?> state = const Value.absent(),
    Value<double?> starRating = const Value.absent(),
    int? likeCount,
    int? commentCount,
    int? shareCount,
    bool? likedByMe,
    PostStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Post(
    id: id ?? this.id,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    authorName: authorName.present ? authorName.value : this.authorName,
    jobId: jobId.present ? jobId.value : this.jobId,
    caption: caption.present ? caption.value : this.caption,
    beforePhotosJson: beforePhotosJson.present
        ? beforePhotosJson.value
        : this.beforePhotosJson,
    afterPhotosJson: afterPhotosJson.present
        ? afterPhotosJson.value
        : this.afterPhotosJson,
    videoJson: videoJson.present ? videoJson.value : this.videoJson,
    categoriesJson: categoriesJson.present
        ? categoriesJson.value
        : this.categoriesJson,
    priceBreakdownJson: priceBreakdownJson.present
        ? priceBreakdownJson.value
        : this.priceBreakdownJson,
    priceVisibility: priceVisibility ?? this.priceVisibility,
    audience: audience ?? this.audience,
    neighborhood: neighborhood.present ? neighborhood.value : this.neighborhood,
    city: city.present ? city.value : this.city,
    state: state.present ? state.value : this.state,
    starRating: starRating.present ? starRating.value : this.starRating,
    likeCount: likeCount ?? this.likeCount,
    commentCount: commentCount ?? this.commentCount,
    shareCount: shareCount ?? this.shareCount,
    likedByMe: likedByMe ?? this.likedByMe,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Post copyWithCompanion(PostsCompanion data) {
    return Post(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      jobId: data.jobId.present ? data.jobId.value : this.jobId,
      caption: data.caption.present ? data.caption.value : this.caption,
      beforePhotosJson: data.beforePhotosJson.present
          ? data.beforePhotosJson.value
          : this.beforePhotosJson,
      afterPhotosJson: data.afterPhotosJson.present
          ? data.afterPhotosJson.value
          : this.afterPhotosJson,
      videoJson: data.videoJson.present ? data.videoJson.value : this.videoJson,
      categoriesJson: data.categoriesJson.present
          ? data.categoriesJson.value
          : this.categoriesJson,
      priceBreakdownJson: data.priceBreakdownJson.present
          ? data.priceBreakdownJson.value
          : this.priceBreakdownJson,
      priceVisibility: data.priceVisibility.present
          ? data.priceVisibility.value
          : this.priceVisibility,
      audience: data.audience.present ? data.audience.value : this.audience,
      neighborhood: data.neighborhood.present
          ? data.neighborhood.value
          : this.neighborhood,
      city: data.city.present ? data.city.value : this.city,
      state: data.state.present ? data.state.value : this.state,
      starRating: data.starRating.present
          ? data.starRating.value
          : this.starRating,
      likeCount: data.likeCount.present ? data.likeCount.value : this.likeCount,
      commentCount: data.commentCount.present
          ? data.commentCount.value
          : this.commentCount,
      shareCount: data.shareCount.present
          ? data.shareCount.value
          : this.shareCount,
      likedByMe: data.likedByMe.present ? data.likedByMe.value : this.likedByMe,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Post(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('authorName: $authorName, ')
          ..write('jobId: $jobId, ')
          ..write('caption: $caption, ')
          ..write('beforePhotosJson: $beforePhotosJson, ')
          ..write('afterPhotosJson: $afterPhotosJson, ')
          ..write('videoJson: $videoJson, ')
          ..write('categoriesJson: $categoriesJson, ')
          ..write('priceBreakdownJson: $priceBreakdownJson, ')
          ..write('priceVisibility: $priceVisibility, ')
          ..write('audience: $audience, ')
          ..write('neighborhood: $neighborhood, ')
          ..write('city: $city, ')
          ..write('state: $state, ')
          ..write('starRating: $starRating, ')
          ..write('likeCount: $likeCount, ')
          ..write('commentCount: $commentCount, ')
          ..write('shareCount: $shareCount, ')
          ..write('likedByMe: $likedByMe, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    remoteId,
    ownerUserId,
    authorName,
    jobId,
    caption,
    beforePhotosJson,
    afterPhotosJson,
    videoJson,
    categoriesJson,
    priceBreakdownJson,
    priceVisibility,
    audience,
    neighborhood,
    city,
    state,
    starRating,
    likeCount,
    commentCount,
    shareCount,
    likedByMe,
    status,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Post &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.ownerUserId == this.ownerUserId &&
          other.authorName == this.authorName &&
          other.jobId == this.jobId &&
          other.caption == this.caption &&
          other.beforePhotosJson == this.beforePhotosJson &&
          other.afterPhotosJson == this.afterPhotosJson &&
          other.videoJson == this.videoJson &&
          other.categoriesJson == this.categoriesJson &&
          other.priceBreakdownJson == this.priceBreakdownJson &&
          other.priceVisibility == this.priceVisibility &&
          other.audience == this.audience &&
          other.neighborhood == this.neighborhood &&
          other.city == this.city &&
          other.state == this.state &&
          other.starRating == this.starRating &&
          other.likeCount == this.likeCount &&
          other.commentCount == this.commentCount &&
          other.shareCount == this.shareCount &&
          other.likedByMe == this.likedByMe &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PostsCompanion extends UpdateCompanion<Post> {
  final Value<int> id;
  final Value<String?> remoteId;
  final Value<String> ownerUserId;
  final Value<String?> authorName;
  final Value<int?> jobId;
  final Value<String?> caption;
  final Value<String?> beforePhotosJson;
  final Value<String?> afterPhotosJson;
  final Value<String?> videoJson;
  final Value<String?> categoriesJson;
  final Value<String?> priceBreakdownJson;
  final Value<PriceVisibility> priceVisibility;
  final Value<PostAudience> audience;
  final Value<String?> neighborhood;
  final Value<String?> city;
  final Value<String?> state;
  final Value<double?> starRating;
  final Value<int> likeCount;
  final Value<int> commentCount;
  final Value<int> shareCount;
  final Value<bool> likedByMe;
  final Value<PostStatus> status;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const PostsCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.authorName = const Value.absent(),
    this.jobId = const Value.absent(),
    this.caption = const Value.absent(),
    this.beforePhotosJson = const Value.absent(),
    this.afterPhotosJson = const Value.absent(),
    this.videoJson = const Value.absent(),
    this.categoriesJson = const Value.absent(),
    this.priceBreakdownJson = const Value.absent(),
    this.priceVisibility = const Value.absent(),
    this.audience = const Value.absent(),
    this.neighborhood = const Value.absent(),
    this.city = const Value.absent(),
    this.state = const Value.absent(),
    this.starRating = const Value.absent(),
    this.likeCount = const Value.absent(),
    this.commentCount = const Value.absent(),
    this.shareCount = const Value.absent(),
    this.likedByMe = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PostsCompanion.insert({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    required String ownerUserId,
    this.authorName = const Value.absent(),
    this.jobId = const Value.absent(),
    this.caption = const Value.absent(),
    this.beforePhotosJson = const Value.absent(),
    this.afterPhotosJson = const Value.absent(),
    this.videoJson = const Value.absent(),
    this.categoriesJson = const Value.absent(),
    this.priceBreakdownJson = const Value.absent(),
    this.priceVisibility = const Value.absent(),
    this.audience = const Value.absent(),
    this.neighborhood = const Value.absent(),
    this.city = const Value.absent(),
    this.state = const Value.absent(),
    this.starRating = const Value.absent(),
    this.likeCount = const Value.absent(),
    this.commentCount = const Value.absent(),
    this.shareCount = const Value.absent(),
    this.likedByMe = const Value.absent(),
    this.status = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : ownerUserId = Value(ownerUserId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Post> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? ownerUserId,
    Expression<String>? authorName,
    Expression<int>? jobId,
    Expression<String>? caption,
    Expression<String>? beforePhotosJson,
    Expression<String>? afterPhotosJson,
    Expression<String>? videoJson,
    Expression<String>? categoriesJson,
    Expression<String>? priceBreakdownJson,
    Expression<String>? priceVisibility,
    Expression<String>? audience,
    Expression<String>? neighborhood,
    Expression<String>? city,
    Expression<String>? state,
    Expression<double>? starRating,
    Expression<int>? likeCount,
    Expression<int>? commentCount,
    Expression<int>? shareCount,
    Expression<bool>? likedByMe,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (authorName != null) 'author_name': authorName,
      if (jobId != null) 'job_id': jobId,
      if (caption != null) 'caption': caption,
      if (beforePhotosJson != null) 'before_photos_json': beforePhotosJson,
      if (afterPhotosJson != null) 'after_photos_json': afterPhotosJson,
      if (videoJson != null) 'video_json': videoJson,
      if (categoriesJson != null) 'categories_json': categoriesJson,
      if (priceBreakdownJson != null)
        'price_breakdown_json': priceBreakdownJson,
      if (priceVisibility != null) 'price_visibility': priceVisibility,
      if (audience != null) 'audience': audience,
      if (neighborhood != null) 'neighborhood': neighborhood,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (starRating != null) 'star_rating': starRating,
      if (likeCount != null) 'like_count': likeCount,
      if (commentCount != null) 'comment_count': commentCount,
      if (shareCount != null) 'share_count': shareCount,
      if (likedByMe != null) 'liked_by_me': likedByMe,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PostsCompanion copyWith({
    Value<int>? id,
    Value<String?>? remoteId,
    Value<String>? ownerUserId,
    Value<String?>? authorName,
    Value<int?>? jobId,
    Value<String?>? caption,
    Value<String?>? beforePhotosJson,
    Value<String?>? afterPhotosJson,
    Value<String?>? videoJson,
    Value<String?>? categoriesJson,
    Value<String?>? priceBreakdownJson,
    Value<PriceVisibility>? priceVisibility,
    Value<PostAudience>? audience,
    Value<String?>? neighborhood,
    Value<String?>? city,
    Value<String?>? state,
    Value<double?>? starRating,
    Value<int>? likeCount,
    Value<int>? commentCount,
    Value<int>? shareCount,
    Value<bool>? likedByMe,
    Value<PostStatus>? status,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return PostsCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      authorName: authorName ?? this.authorName,
      jobId: jobId ?? this.jobId,
      caption: caption ?? this.caption,
      beforePhotosJson: beforePhotosJson ?? this.beforePhotosJson,
      afterPhotosJson: afterPhotosJson ?? this.afterPhotosJson,
      videoJson: videoJson ?? this.videoJson,
      categoriesJson: categoriesJson ?? this.categoriesJson,
      priceBreakdownJson: priceBreakdownJson ?? this.priceBreakdownJson,
      priceVisibility: priceVisibility ?? this.priceVisibility,
      audience: audience ?? this.audience,
      neighborhood: neighborhood ?? this.neighborhood,
      city: city ?? this.city,
      state: state ?? this.state,
      starRating: starRating ?? this.starRating,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      shareCount: shareCount ?? this.shareCount,
      likedByMe: likedByMe ?? this.likedByMe,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (jobId.present) {
      map['job_id'] = Variable<int>(jobId.value);
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
    }
    if (beforePhotosJson.present) {
      map['before_photos_json'] = Variable<String>(beforePhotosJson.value);
    }
    if (afterPhotosJson.present) {
      map['after_photos_json'] = Variable<String>(afterPhotosJson.value);
    }
    if (videoJson.present) {
      map['video_json'] = Variable<String>(videoJson.value);
    }
    if (categoriesJson.present) {
      map['categories_json'] = Variable<String>(categoriesJson.value);
    }
    if (priceBreakdownJson.present) {
      map['price_breakdown_json'] = Variable<String>(priceBreakdownJson.value);
    }
    if (priceVisibility.present) {
      map['price_visibility'] = Variable<String>(
        $PostsTable.$converterpriceVisibility.toSql(priceVisibility.value),
      );
    }
    if (audience.present) {
      map['audience'] = Variable<String>(
        $PostsTable.$converteraudience.toSql(audience.value),
      );
    }
    if (neighborhood.present) {
      map['neighborhood'] = Variable<String>(neighborhood.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (starRating.present) {
      map['star_rating'] = Variable<double>(starRating.value);
    }
    if (likeCount.present) {
      map['like_count'] = Variable<int>(likeCount.value);
    }
    if (commentCount.present) {
      map['comment_count'] = Variable<int>(commentCount.value);
    }
    if (shareCount.present) {
      map['share_count'] = Variable<int>(shareCount.value);
    }
    if (likedByMe.present) {
      map['liked_by_me'] = Variable<bool>(likedByMe.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $PostsTable.$converterstatus.toSql(status.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PostsCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('authorName: $authorName, ')
          ..write('jobId: $jobId, ')
          ..write('caption: $caption, ')
          ..write('beforePhotosJson: $beforePhotosJson, ')
          ..write('afterPhotosJson: $afterPhotosJson, ')
          ..write('videoJson: $videoJson, ')
          ..write('categoriesJson: $categoriesJson, ')
          ..write('priceBreakdownJson: $priceBreakdownJson, ')
          ..write('priceVisibility: $priceVisibility, ')
          ..write('audience: $audience, ')
          ..write('neighborhood: $neighborhood, ')
          ..write('city: $city, ')
          ..write('state: $state, ')
          ..write('starRating: $starRating, ')
          ..write('likeCount: $likeCount, ')
          ..write('commentCount: $commentCount, ')
          ..write('shareCount: $shareCount, ')
          ..write('likedByMe: $likedByMe, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CommentsTable extends Comments with TableInfo<$CommentsTable, Comment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _postRemoteIdMeta = const VerificationMeta(
    'postRemoteId',
  );
  @override
  late final GeneratedColumn<String> postRemoteId = GeneratedColumn<String>(
    'post_remote_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta(
    'authorName',
  );
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentCommentRemoteIdMeta =
      const VerificationMeta('parentCommentRemoteId');
  @override
  late final GeneratedColumn<String> parentCommentRemoteId =
      GeneratedColumn<String>(
        'parent_comment_remote_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _pendingMeta = const VerificationMeta(
    'pending',
  );
  @override
  late final GeneratedColumn<bool> pending = GeneratedColumn<bool>(
    'pending',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    postRemoteId,
    ownerUserId,
    authorName,
    body,
    parentCommentRemoteId,
    pending,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Comment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('post_remote_id')) {
      context.handle(
        _postRemoteIdMeta,
        postRemoteId.isAcceptableOrUnknown(
          data['post_remote_id']!,
          _postRemoteIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_postRemoteIdMeta);
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
      );
    } else if (isInserting) {
      context.missing(_authorNameMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('parent_comment_remote_id')) {
      context.handle(
        _parentCommentRemoteIdMeta,
        parentCommentRemoteId.isAcceptableOrUnknown(
          data['parent_comment_remote_id']!,
          _parentCommentRemoteIdMeta,
        ),
      );
    }
    if (data.containsKey('pending')) {
      context.handle(
        _pendingMeta,
        pending.isAcceptableOrUnknown(data['pending']!, _pendingMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Comment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Comment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      postRemoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}post_remote_id'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      parentCommentRemoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_comment_remote_id'],
      ),
      pending: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CommentsTable createAlias(String alias) {
    return $CommentsTable(attachedDatabase, alias);
  }
}

class Comment extends DataClass implements Insertable<Comment> {
  final int id;
  final String? remoteId;
  final String postRemoteId;
  final String ownerUserId;
  final String authorName;
  final String body;
  final String? parentCommentRemoteId;
  final bool pending;
  final DateTime createdAt;
  const Comment({
    required this.id,
    this.remoteId,
    required this.postRemoteId,
    required this.ownerUserId,
    required this.authorName,
    required this.body,
    this.parentCommentRemoteId,
    required this.pending,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    map['post_remote_id'] = Variable<String>(postRemoteId);
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['author_name'] = Variable<String>(authorName);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || parentCommentRemoteId != null) {
      map['parent_comment_remote_id'] = Variable<String>(parentCommentRemoteId);
    }
    map['pending'] = Variable<bool>(pending);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CommentsCompanion toCompanion(bool nullToAbsent) {
    return CommentsCompanion(
      id: Value(id),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      postRemoteId: Value(postRemoteId),
      ownerUserId: Value(ownerUserId),
      authorName: Value(authorName),
      body: Value(body),
      parentCommentRemoteId: parentCommentRemoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentCommentRemoteId),
      pending: Value(pending),
      createdAt: Value(createdAt),
    );
  }

  factory Comment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Comment(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      postRemoteId: serializer.fromJson<String>(json['postRemoteId']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      authorName: serializer.fromJson<String>(json['authorName']),
      body: serializer.fromJson<String>(json['body']),
      parentCommentRemoteId: serializer.fromJson<String?>(
        json['parentCommentRemoteId'],
      ),
      pending: serializer.fromJson<bool>(json['pending']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String?>(remoteId),
      'postRemoteId': serializer.toJson<String>(postRemoteId),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'authorName': serializer.toJson<String>(authorName),
      'body': serializer.toJson<String>(body),
      'parentCommentRemoteId': serializer.toJson<String?>(
        parentCommentRemoteId,
      ),
      'pending': serializer.toJson<bool>(pending),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Comment copyWith({
    int? id,
    Value<String?> remoteId = const Value.absent(),
    String? postRemoteId,
    String? ownerUserId,
    String? authorName,
    String? body,
    Value<String?> parentCommentRemoteId = const Value.absent(),
    bool? pending,
    DateTime? createdAt,
  }) => Comment(
    id: id ?? this.id,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    postRemoteId: postRemoteId ?? this.postRemoteId,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    authorName: authorName ?? this.authorName,
    body: body ?? this.body,
    parentCommentRemoteId: parentCommentRemoteId.present
        ? parentCommentRemoteId.value
        : this.parentCommentRemoteId,
    pending: pending ?? this.pending,
    createdAt: createdAt ?? this.createdAt,
  );
  Comment copyWithCompanion(CommentsCompanion data) {
    return Comment(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      postRemoteId: data.postRemoteId.present
          ? data.postRemoteId.value
          : this.postRemoteId,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      body: data.body.present ? data.body.value : this.body,
      parentCommentRemoteId: data.parentCommentRemoteId.present
          ? data.parentCommentRemoteId.value
          : this.parentCommentRemoteId,
      pending: data.pending.present ? data.pending.value : this.pending,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Comment(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('postRemoteId: $postRemoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('authorName: $authorName, ')
          ..write('body: $body, ')
          ..write('parentCommentRemoteId: $parentCommentRemoteId, ')
          ..write('pending: $pending, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    postRemoteId,
    ownerUserId,
    authorName,
    body,
    parentCommentRemoteId,
    pending,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Comment &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.postRemoteId == this.postRemoteId &&
          other.ownerUserId == this.ownerUserId &&
          other.authorName == this.authorName &&
          other.body == this.body &&
          other.parentCommentRemoteId == this.parentCommentRemoteId &&
          other.pending == this.pending &&
          other.createdAt == this.createdAt);
}

class CommentsCompanion extends UpdateCompanion<Comment> {
  final Value<int> id;
  final Value<String?> remoteId;
  final Value<String> postRemoteId;
  final Value<String> ownerUserId;
  final Value<String> authorName;
  final Value<String> body;
  final Value<String?> parentCommentRemoteId;
  final Value<bool> pending;
  final Value<DateTime> createdAt;
  const CommentsCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.postRemoteId = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.authorName = const Value.absent(),
    this.body = const Value.absent(),
    this.parentCommentRemoteId = const Value.absent(),
    this.pending = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CommentsCompanion.insert({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    required String postRemoteId,
    required String ownerUserId,
    required String authorName,
    required String body,
    this.parentCommentRemoteId = const Value.absent(),
    this.pending = const Value.absent(),
    required DateTime createdAt,
  }) : postRemoteId = Value(postRemoteId),
       ownerUserId = Value(ownerUserId),
       authorName = Value(authorName),
       body = Value(body),
       createdAt = Value(createdAt);
  static Insertable<Comment> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? postRemoteId,
    Expression<String>? ownerUserId,
    Expression<String>? authorName,
    Expression<String>? body,
    Expression<String>? parentCommentRemoteId,
    Expression<bool>? pending,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (postRemoteId != null) 'post_remote_id': postRemoteId,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (authorName != null) 'author_name': authorName,
      if (body != null) 'body': body,
      if (parentCommentRemoteId != null)
        'parent_comment_remote_id': parentCommentRemoteId,
      if (pending != null) 'pending': pending,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CommentsCompanion copyWith({
    Value<int>? id,
    Value<String?>? remoteId,
    Value<String>? postRemoteId,
    Value<String>? ownerUserId,
    Value<String>? authorName,
    Value<String>? body,
    Value<String?>? parentCommentRemoteId,
    Value<bool>? pending,
    Value<DateTime>? createdAt,
  }) {
    return CommentsCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      postRemoteId: postRemoteId ?? this.postRemoteId,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      authorName: authorName ?? this.authorName,
      body: body ?? this.body,
      parentCommentRemoteId:
          parentCommentRemoteId ?? this.parentCommentRemoteId,
      pending: pending ?? this.pending,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (postRemoteId.present) {
      map['post_remote_id'] = Variable<String>(postRemoteId.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (parentCommentRemoteId.present) {
      map['parent_comment_remote_id'] = Variable<String>(
        parentCommentRemoteId.value,
      );
    }
    if (pending.present) {
      map['pending'] = Variable<bool>(pending.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommentsCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('postRemoteId: $postRemoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('authorName: $authorName, ')
          ..write('body: $body, ')
          ..write('parentCommentRemoteId: $parentCommentRemoteId, ')
          ..write('pending: $pending, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MagicLinksTable extends MagicLinks
    with TableInfo<$MagicLinksTable, MagicLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MagicLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<int> customerId = GeneratedColumn<int>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES customers (id)',
    ),
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    customerId,
    ownerUserId,
    token,
    note,
    expiresAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'magic_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<MagicLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MagicLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MagicLink(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}customer_id'],
      ),
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MagicLinksTable createAlias(String alias) {
    return $MagicLinksTable(attachedDatabase, alias);
  }
}

class MagicLink extends DataClass implements Insertable<MagicLink> {
  final int id;
  final String? remoteId;
  final int? customerId;
  final String ownerUserId;
  final String token;
  final String? note;
  final DateTime expiresAt;
  final DateTime createdAt;
  const MagicLink({
    required this.id,
    this.remoteId,
    this.customerId,
    required this.ownerUserId,
    required this.token,
    this.note,
    required this.expiresAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<int>(customerId);
    }
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['token'] = Variable<String>(token);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['expires_at'] = Variable<DateTime>(expiresAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MagicLinksCompanion toCompanion(bool nullToAbsent) {
    return MagicLinksCompanion(
      id: Value(id),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      ownerUserId: Value(ownerUserId),
      token: Value(token),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      expiresAt: Value(expiresAt),
      createdAt: Value(createdAt),
    );
  }

  factory MagicLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MagicLink(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      customerId: serializer.fromJson<int?>(json['customerId']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      token: serializer.fromJson<String>(json['token']),
      note: serializer.fromJson<String?>(json['note']),
      expiresAt: serializer.fromJson<DateTime>(json['expiresAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String?>(remoteId),
      'customerId': serializer.toJson<int?>(customerId),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'token': serializer.toJson<String>(token),
      'note': serializer.toJson<String?>(note),
      'expiresAt': serializer.toJson<DateTime>(expiresAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MagicLink copyWith({
    int? id,
    Value<String?> remoteId = const Value.absent(),
    Value<int?> customerId = const Value.absent(),
    String? ownerUserId,
    String? token,
    Value<String?> note = const Value.absent(),
    DateTime? expiresAt,
    DateTime? createdAt,
  }) => MagicLink(
    id: id ?? this.id,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    customerId: customerId.present ? customerId.value : this.customerId,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    token: token ?? this.token,
    note: note.present ? note.value : this.note,
    expiresAt: expiresAt ?? this.expiresAt,
    createdAt: createdAt ?? this.createdAt,
  );
  MagicLink copyWithCompanion(MagicLinksCompanion data) {
    return MagicLink(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      token: data.token.present ? data.token.value : this.token,
      note: data.note.present ? data.note.value : this.note,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MagicLink(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('customerId: $customerId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('token: $token, ')
          ..write('note: $note, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    customerId,
    ownerUserId,
    token,
    note,
    expiresAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MagicLink &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.customerId == this.customerId &&
          other.ownerUserId == this.ownerUserId &&
          other.token == this.token &&
          other.note == this.note &&
          other.expiresAt == this.expiresAt &&
          other.createdAt == this.createdAt);
}

class MagicLinksCompanion extends UpdateCompanion<MagicLink> {
  final Value<int> id;
  final Value<String?> remoteId;
  final Value<int?> customerId;
  final Value<String> ownerUserId;
  final Value<String> token;
  final Value<String?> note;
  final Value<DateTime> expiresAt;
  final Value<DateTime> createdAt;
  const MagicLinksCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.token = const Value.absent(),
    this.note = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  MagicLinksCompanion.insert({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.customerId = const Value.absent(),
    required String ownerUserId,
    required String token,
    this.note = const Value.absent(),
    required DateTime expiresAt,
    required DateTime createdAt,
  }) : ownerUserId = Value(ownerUserId),
       token = Value(token),
       expiresAt = Value(expiresAt),
       createdAt = Value(createdAt);
  static Insertable<MagicLink> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<int>? customerId,
    Expression<String>? ownerUserId,
    Expression<String>? token,
    Expression<String>? note,
    Expression<DateTime>? expiresAt,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (customerId != null) 'customer_id': customerId,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (token != null) 'token': token,
      if (note != null) 'note': note,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  MagicLinksCompanion copyWith({
    Value<int>? id,
    Value<String?>? remoteId,
    Value<int?>? customerId,
    Value<String>? ownerUserId,
    Value<String>? token,
    Value<String?>? note,
    Value<DateTime>? expiresAt,
    Value<DateTime>? createdAt,
  }) {
    return MagicLinksCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      customerId: customerId ?? this.customerId,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      token: token ?? this.token,
      note: note ?? this.note,
      expiresAt: expiresAt ?? this.expiresAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<int>(customerId.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MagicLinksCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('customerId: $customerId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('token: $token, ')
          ..write('note: $note, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ContractorAvailabilityTable extends ContractorAvailability
    with TableInfo<$ContractorAvailabilityTable, ContractorAvailabilityData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContractorAvailabilityTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _workDaysJsonMeta = const VerificationMeta(
    'workDaysJson',
  );
  @override
  late final GeneratedColumn<String> workDaysJson = GeneratedColumn<String>(
    'work_days_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[1,2,3,4,5]'),
  );
  static const VerificationMeta _slotsJsonMeta = const VerificationMeta(
    'slotsJson',
  );
  @override
  late final GeneratedColumn<String> slotsJson = GeneratedColumn<String>(
    'slots_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _vacationDaysJsonMeta = const VerificationMeta(
    'vacationDaysJson',
  );
  @override
  late final GeneratedColumn<String> vacationDaysJson = GeneratedColumn<String>(
    'vacation_days_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _busySlotsJsonMeta = const VerificationMeta(
    'busySlotsJson',
  );
  @override
  late final GeneratedColumn<String> busySlotsJson = GeneratedColumn<String>(
    'busy_slots_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    ownerUserId,
    workDaysJson,
    slotsJson,
    vacationDaysJson,
    busySlotsJson,
    isActive,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contractor_availability';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContractorAvailabilityData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('work_days_json')) {
      context.handle(
        _workDaysJsonMeta,
        workDaysJson.isAcceptableOrUnknown(
          data['work_days_json']!,
          _workDaysJsonMeta,
        ),
      );
    }
    if (data.containsKey('slots_json')) {
      context.handle(
        _slotsJsonMeta,
        slotsJson.isAcceptableOrUnknown(data['slots_json']!, _slotsJsonMeta),
      );
    }
    if (data.containsKey('vacation_days_json')) {
      context.handle(
        _vacationDaysJsonMeta,
        vacationDaysJson.isAcceptableOrUnknown(
          data['vacation_days_json']!,
          _vacationDaysJsonMeta,
        ),
      );
    }
    if (data.containsKey('busy_slots_json')) {
      context.handle(
        _busySlotsJsonMeta,
        busySlotsJson.isAcceptableOrUnknown(
          data['busy_slots_json']!,
          _busySlotsJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContractorAvailabilityData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContractorAvailabilityData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      workDaysJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work_days_json'],
      )!,
      slotsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slots_json'],
      )!,
      vacationDaysJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vacation_days_json'],
      ),
      busySlotsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}busy_slots_json'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ContractorAvailabilityTable createAlias(String alias) {
    return $ContractorAvailabilityTable(attachedDatabase, alias);
  }
}

class ContractorAvailabilityData extends DataClass
    implements Insertable<ContractorAvailabilityData> {
  final int id;
  final String? remoteId;
  final String ownerUserId;
  final String workDaysJson;
  final String slotsJson;
  final String? vacationDaysJson;
  final String? busySlotsJson;
  final bool isActive;
  final DateTime updatedAt;
  const ContractorAvailabilityData({
    required this.id,
    this.remoteId,
    required this.ownerUserId,
    required this.workDaysJson,
    required this.slotsJson,
    this.vacationDaysJson,
    this.busySlotsJson,
    required this.isActive,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['work_days_json'] = Variable<String>(workDaysJson);
    map['slots_json'] = Variable<String>(slotsJson);
    if (!nullToAbsent || vacationDaysJson != null) {
      map['vacation_days_json'] = Variable<String>(vacationDaysJson);
    }
    if (!nullToAbsent || busySlotsJson != null) {
      map['busy_slots_json'] = Variable<String>(busySlotsJson);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ContractorAvailabilityCompanion toCompanion(bool nullToAbsent) {
    return ContractorAvailabilityCompanion(
      id: Value(id),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      ownerUserId: Value(ownerUserId),
      workDaysJson: Value(workDaysJson),
      slotsJson: Value(slotsJson),
      vacationDaysJson: vacationDaysJson == null && nullToAbsent
          ? const Value.absent()
          : Value(vacationDaysJson),
      busySlotsJson: busySlotsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(busySlotsJson),
      isActive: Value(isActive),
      updatedAt: Value(updatedAt),
    );
  }

  factory ContractorAvailabilityData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContractorAvailabilityData(
      id: serializer.fromJson<int>(json['id']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      workDaysJson: serializer.fromJson<String>(json['workDaysJson']),
      slotsJson: serializer.fromJson<String>(json['slotsJson']),
      vacationDaysJson: serializer.fromJson<String?>(json['vacationDaysJson']),
      busySlotsJson: serializer.fromJson<String?>(json['busySlotsJson']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remoteId': serializer.toJson<String?>(remoteId),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'workDaysJson': serializer.toJson<String>(workDaysJson),
      'slotsJson': serializer.toJson<String>(slotsJson),
      'vacationDaysJson': serializer.toJson<String?>(vacationDaysJson),
      'busySlotsJson': serializer.toJson<String?>(busySlotsJson),
      'isActive': serializer.toJson<bool>(isActive),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ContractorAvailabilityData copyWith({
    int? id,
    Value<String?> remoteId = const Value.absent(),
    String? ownerUserId,
    String? workDaysJson,
    String? slotsJson,
    Value<String?> vacationDaysJson = const Value.absent(),
    Value<String?> busySlotsJson = const Value.absent(),
    bool? isActive,
    DateTime? updatedAt,
  }) => ContractorAvailabilityData(
    id: id ?? this.id,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    workDaysJson: workDaysJson ?? this.workDaysJson,
    slotsJson: slotsJson ?? this.slotsJson,
    vacationDaysJson: vacationDaysJson.present
        ? vacationDaysJson.value
        : this.vacationDaysJson,
    busySlotsJson: busySlotsJson.present
        ? busySlotsJson.value
        : this.busySlotsJson,
    isActive: isActive ?? this.isActive,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ContractorAvailabilityData copyWithCompanion(
    ContractorAvailabilityCompanion data,
  ) {
    return ContractorAvailabilityData(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      workDaysJson: data.workDaysJson.present
          ? data.workDaysJson.value
          : this.workDaysJson,
      slotsJson: data.slotsJson.present ? data.slotsJson.value : this.slotsJson,
      vacationDaysJson: data.vacationDaysJson.present
          ? data.vacationDaysJson.value
          : this.vacationDaysJson,
      busySlotsJson: data.busySlotsJson.present
          ? data.busySlotsJson.value
          : this.busySlotsJson,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContractorAvailabilityData(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('workDaysJson: $workDaysJson, ')
          ..write('slotsJson: $slotsJson, ')
          ..write('vacationDaysJson: $vacationDaysJson, ')
          ..write('busySlotsJson: $busySlotsJson, ')
          ..write('isActive: $isActive, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    ownerUserId,
    workDaysJson,
    slotsJson,
    vacationDaysJson,
    busySlotsJson,
    isActive,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContractorAvailabilityData &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.ownerUserId == this.ownerUserId &&
          other.workDaysJson == this.workDaysJson &&
          other.slotsJson == this.slotsJson &&
          other.vacationDaysJson == this.vacationDaysJson &&
          other.busySlotsJson == this.busySlotsJson &&
          other.isActive == this.isActive &&
          other.updatedAt == this.updatedAt);
}

class ContractorAvailabilityCompanion
    extends UpdateCompanion<ContractorAvailabilityData> {
  final Value<int> id;
  final Value<String?> remoteId;
  final Value<String> ownerUserId;
  final Value<String> workDaysJson;
  final Value<String> slotsJson;
  final Value<String?> vacationDaysJson;
  final Value<String?> busySlotsJson;
  final Value<bool> isActive;
  final Value<DateTime> updatedAt;
  const ContractorAvailabilityCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.workDaysJson = const Value.absent(),
    this.slotsJson = const Value.absent(),
    this.vacationDaysJson = const Value.absent(),
    this.busySlotsJson = const Value.absent(),
    this.isActive = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ContractorAvailabilityCompanion.insert({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    required String ownerUserId,
    this.workDaysJson = const Value.absent(),
    this.slotsJson = const Value.absent(),
    this.vacationDaysJson = const Value.absent(),
    this.busySlotsJson = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime updatedAt,
  }) : ownerUserId = Value(ownerUserId),
       updatedAt = Value(updatedAt);
  static Insertable<ContractorAvailabilityData> custom({
    Expression<int>? id,
    Expression<String>? remoteId,
    Expression<String>? ownerUserId,
    Expression<String>? workDaysJson,
    Expression<String>? slotsJson,
    Expression<String>? vacationDaysJson,
    Expression<String>? busySlotsJson,
    Expression<bool>? isActive,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (workDaysJson != null) 'work_days_json': workDaysJson,
      if (slotsJson != null) 'slots_json': slotsJson,
      if (vacationDaysJson != null) 'vacation_days_json': vacationDaysJson,
      if (busySlotsJson != null) 'busy_slots_json': busySlotsJson,
      if (isActive != null) 'is_active': isActive,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ContractorAvailabilityCompanion copyWith({
    Value<int>? id,
    Value<String?>? remoteId,
    Value<String>? ownerUserId,
    Value<String>? workDaysJson,
    Value<String>? slotsJson,
    Value<String?>? vacationDaysJson,
    Value<String?>? busySlotsJson,
    Value<bool>? isActive,
    Value<DateTime>? updatedAt,
  }) {
    return ContractorAvailabilityCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      workDaysJson: workDaysJson ?? this.workDaysJson,
      slotsJson: slotsJson ?? this.slotsJson,
      vacationDaysJson: vacationDaysJson ?? this.vacationDaysJson,
      busySlotsJson: busySlotsJson ?? this.busySlotsJson,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (workDaysJson.present) {
      map['work_days_json'] = Variable<String>(workDaysJson.value);
    }
    if (slotsJson.present) {
      map['slots_json'] = Variable<String>(slotsJson.value);
    }
    if (vacationDaysJson.present) {
      map['vacation_days_json'] = Variable<String>(vacationDaysJson.value);
    }
    if (busySlotsJson.present) {
      map['busy_slots_json'] = Variable<String>(busySlotsJson.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContractorAvailabilityCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('workDaysJson: $workDaysJson, ')
          ..write('slotsJson: $slotsJson, ')
          ..write('vacationDaysJson: $vacationDaysJson, ')
          ..write('busySlotsJson: $busySlotsJson, ')
          ..write('isActive: $isActive, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $OutboxEntriesTable extends OutboxEntries
    with TableInfo<$OutboxEntriesTable, OutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastAttemptAtMeta = const VerificationMeta(
    'lastAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAttemptAt =
      GeneratedColumn<DateTime>(
        'last_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OutboxStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('pending'),
      ).withConverter<OutboxStatus>($OutboxEntriesTable.$converterstatus);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    idempotencyKey,
    operation,
    payloadJson,
    attempts,
    lastAttemptAt,
    lastError,
    status,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_attempt_at')) {
      context.handle(
        _lastAttemptAtMeta,
        lastAttemptAt.isAcceptableOrUnknown(
          data['last_attempt_at']!,
          _lastAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_attempt_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      status: $OutboxEntriesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $OutboxEntriesTable createAlias(String alias) {
    return $OutboxEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OutboxStatus, String, String> $converterstatus =
      const EnumNameConverter<OutboxStatus>(OutboxStatus.values);
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  final int id;
  final String idempotencyKey;
  final String operation;
  final String payloadJson;
  final int attempts;
  final DateTime? lastAttemptAt;
  final String? lastError;
  final OutboxStatus status;
  final DateTime createdAt;
  const OutboxEntry({
    required this.id,
    required this.idempotencyKey,
    required this.operation,
    required this.payloadJson,
    required this.attempts,
    this.lastAttemptAt,
    this.lastError,
    required this.status,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['operation'] = Variable<String>(operation);
    map['payload_json'] = Variable<String>(payloadJson);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    {
      map['status'] = Variable<String>(
        $OutboxEntriesTable.$converterstatus.toSql(status),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OutboxEntriesCompanion toCompanion(bool nullToAbsent) {
    return OutboxEntriesCompanion(
      id: Value(id),
      idempotencyKey: Value(idempotencyKey),
      operation: Value(operation),
      payloadJson: Value(payloadJson),
      attempts: Value(attempts),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory OutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      id: serializer.fromJson<int>(json['id']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      operation: serializer.fromJson<String>(json['operation']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastAttemptAt: serializer.fromJson<DateTime?>(json['lastAttemptAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      status: $OutboxEntriesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'operation': serializer.toJson<String>(operation),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'attempts': serializer.toJson<int>(attempts),
      'lastAttemptAt': serializer.toJson<DateTime?>(lastAttemptAt),
      'lastError': serializer.toJson<String?>(lastError),
      'status': serializer.toJson<String>(
        $OutboxEntriesTable.$converterstatus.toJson(status),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutboxEntry copyWith({
    int? id,
    String? idempotencyKey,
    String? operation,
    String? payloadJson,
    int? attempts,
    Value<DateTime?> lastAttemptAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    OutboxStatus? status,
    DateTime? createdAt,
  }) => OutboxEntry(
    id: id ?? this.id,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    operation: operation ?? this.operation,
    payloadJson: payloadJson ?? this.payloadJson,
    attempts: attempts ?? this.attempts,
    lastAttemptAt: lastAttemptAt.present
        ? lastAttemptAt.value
        : this.lastAttemptAt,
    lastError: lastError.present ? lastError.value : this.lastError,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );
  OutboxEntry copyWithCompanion(OutboxEntriesCompanion data) {
    return OutboxEntry(
      id: data.id.present ? data.id.value : this.id,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      operation: data.operation.present ? data.operation.value : this.operation,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('attempts: $attempts, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    idempotencyKey,
    operation,
    payloadJson,
    attempts,
    lastAttemptAt,
    lastError,
    status,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.id == this.id &&
          other.idempotencyKey == this.idempotencyKey &&
          other.operation == this.operation &&
          other.payloadJson == this.payloadJson &&
          other.attempts == this.attempts &&
          other.lastAttemptAt == this.lastAttemptAt &&
          other.lastError == this.lastError &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class OutboxEntriesCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<int> id;
  final Value<String> idempotencyKey;
  final Value<String> operation;
  final Value<String> payloadJson;
  final Value<int> attempts;
  final Value<DateTime?> lastAttemptAt;
  final Value<String?> lastError;
  final Value<OutboxStatus> status;
  final Value<DateTime> createdAt;
  const OutboxEntriesCompanion({
    this.id = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.operation = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  OutboxEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String idempotencyKey,
    required String operation,
    required String payloadJson,
    this.attempts = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.status = const Value.absent(),
    required DateTime createdAt,
  }) : idempotencyKey = Value(idempotencyKey),
       operation = Value(operation),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt);
  static Insertable<OutboxEntry> custom({
    Expression<int>? id,
    Expression<String>? idempotencyKey,
    Expression<String>? operation,
    Expression<String>? payloadJson,
    Expression<int>? attempts,
    Expression<DateTime>? lastAttemptAt,
    Expression<String>? lastError,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (operation != null) 'operation': operation,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (attempts != null) 'attempts': attempts,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (lastError != null) 'last_error': lastError,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  OutboxEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? idempotencyKey,
    Value<String>? operation,
    Value<String>? payloadJson,
    Value<int>? attempts,
    Value<DateTime?>? lastAttemptAt,
    Value<String?>? lastError,
    Value<OutboxStatus>? status,
    Value<DateTime>? createdAt,
  }) {
    return OutboxEntriesCompanion(
      id: id ?? this.id,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      operation: operation ?? this.operation,
      payloadJson: payloadJson ?? this.payloadJson,
      attempts: attempts ?? this.attempts,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      lastError: lastError ?? this.lastError,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $OutboxEntriesTable.$converterstatus.toSql(status.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntriesCompanion(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('attempts: $attempts, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $JobsTable jobs = $JobsTable(this);
  late final $ChatThreadsTable chatThreads = $ChatThreadsTable(this);
  late final $ChatMessagesTable chatMessages = $ChatMessagesTable(this);
  late final $EstimatesTable estimates = $EstimatesTable(this);
  late final $AppointmentsTable appointments = $AppointmentsTable(this);
  late final $InvoicesTable invoices = $InvoicesTable(this);
  late final $ReceiptsTable receipts = $ReceiptsTable(this);
  late final $MileageLogsTable mileageLogs = $MileageLogsTable(this);
  late final $PostsTable posts = $PostsTable(this);
  late final $CommentsTable comments = $CommentsTable(this);
  late final $MagicLinksTable magicLinks = $MagicLinksTable(this);
  late final $ContractorAvailabilityTable contractorAvailability =
      $ContractorAvailabilityTable(this);
  late final $OutboxEntriesTable outboxEntries = $OutboxEntriesTable(this);
  late final EstimatesDao estimatesDao = EstimatesDao(this as AppDatabase);
  late final InvoicesDao invoicesDao = InvoicesDao(this as AppDatabase);
  late final ReceiptsDao receiptsDao = ReceiptsDao(this as AppDatabase);
  late final MileageDao mileageDao = MileageDao(this as AppDatabase);
  late final FeedDao feedDao = FeedDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    customers,
    jobs,
    chatThreads,
    chatMessages,
    estimates,
    appointments,
    invoices,
    receipts,
    mileageLogs,
    posts,
    comments,
    magicLinks,
    contractorAvailability,
    outboxEntries,
  ];
}

typedef $$UsersTableCreateCompanionBuilder =
    UsersCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      required String firstName,
      Value<String> lastName,
      Value<String?> email,
      Value<String?> phone,
      Value<String?> businessName,
      required UserRole role,
      Value<VerificationStatus> verificationStatus,
      Value<String?> telnyxPhone,
      Value<String?> serviceAreaZip,
      Value<int?> serviceRadiusMi,
      Value<double?> hourlyRate,
      Value<String?> avatarUrl,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$UsersTableUpdateCompanionBuilder =
    UsersCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<String> firstName,
      Value<String> lastName,
      Value<String?> email,
      Value<String?> phone,
      Value<String?> businessName,
      Value<UserRole> role,
      Value<VerificationStatus> verificationStatus,
      Value<String?> telnyxPhone,
      Value<String?> serviceAreaZip,
      Value<int?> serviceRadiusMi,
      Value<double?> hourlyRate,
      Value<String?> avatarUrl,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessName => $composableBuilder(
    column: $table.businessName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<UserRole, UserRole, String> get role =>
      $composableBuilder(
        column: $table.role,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<VerificationStatus, VerificationStatus, String>
  get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get telnyxPhone => $composableBuilder(
    column: $table.telnyxPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serviceAreaZip => $composableBuilder(
    column: $table.serviceAreaZip,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serviceRadiusMi => $composableBuilder(
    column: $table.serviceRadiusMi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hourlyRate => $composableBuilder(
    column: $table.hourlyRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessName => $composableBuilder(
    column: $table.businessName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telnyxPhone => $composableBuilder(
    column: $table.telnyxPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serviceAreaZip => $composableBuilder(
    column: $table.serviceAreaZip,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serviceRadiusMi => $composableBuilder(
    column: $table.serviceRadiusMi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hourlyRate => $composableBuilder(
    column: $table.hourlyRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get businessName => $composableBuilder(
    column: $table.businessName,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<UserRole, String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumnWithTypeConverter<VerificationStatus, String>
  get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get telnyxPhone => $composableBuilder(
    column: $table.telnyxPhone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serviceAreaZip => $composableBuilder(
    column: $table.serviceAreaZip,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serviceRadiusMi => $composableBuilder(
    column: $table.serviceRadiusMi,
    builder: (column) => column,
  );

  GeneratedColumn<double> get hourlyRate => $composableBuilder(
    column: $table.hourlyRate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, BaseReferences<_$AppDatabase, $UsersTable, User>),
          User,
          PrefetchHooks Function()
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String> firstName = const Value.absent(),
                Value<String> lastName = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> businessName = const Value.absent(),
                Value<UserRole> role = const Value.absent(),
                Value<VerificationStatus> verificationStatus =
                    const Value.absent(),
                Value<String?> telnyxPhone = const Value.absent(),
                Value<String?> serviceAreaZip = const Value.absent(),
                Value<int?> serviceRadiusMi = const Value.absent(),
                Value<double?> hourlyRate = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                remoteId: remoteId,
                firstName: firstName,
                lastName: lastName,
                email: email,
                phone: phone,
                businessName: businessName,
                role: role,
                verificationStatus: verificationStatus,
                telnyxPhone: telnyxPhone,
                serviceAreaZip: serviceAreaZip,
                serviceRadiusMi: serviceRadiusMi,
                hourlyRate: hourlyRate,
                avatarUrl: avatarUrl,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                required String firstName,
                Value<String> lastName = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> businessName = const Value.absent(),
                required UserRole role,
                Value<VerificationStatus> verificationStatus =
                    const Value.absent(),
                Value<String?> telnyxPhone = const Value.absent(),
                Value<String?> serviceAreaZip = const Value.absent(),
                Value<int?> serviceRadiusMi = const Value.absent(),
                Value<double?> hourlyRate = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => UsersCompanion.insert(
                id: id,
                remoteId: remoteId,
                firstName: firstName,
                lastName: lastName,
                email: email,
                phone: phone,
                businessName: businessName,
                role: role,
                verificationStatus: verificationStatus,
                telnyxPhone: telnyxPhone,
                serviceAreaZip: serviceAreaZip,
                serviceRadiusMi: serviceRadiusMi,
                hourlyRate: hourlyRate,
                avatarUrl: avatarUrl,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, BaseReferences<_$AppDatabase, $UsersTable, User>),
      User,
      PrefetchHooks Function()
    >;
typedef $$CustomersTableCreateCompanionBuilder =
    CustomersCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      required String ownerUserId,
      required String firstName,
      Value<String?> lastName,
      Value<String?> phone,
      Value<String?> email,
      Value<String?> address,
      Value<double?> lat,
      Value<double?> lng,
      Value<String?> notes,
      Value<bool> smsOptOut,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$CustomersTableUpdateCompanionBuilder =
    CustomersCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<String> ownerUserId,
      Value<String> firstName,
      Value<String?> lastName,
      Value<String?> phone,
      Value<String?> email,
      Value<String?> address,
      Value<double?> lat,
      Value<double?> lng,
      Value<String?> notes,
      Value<bool> smsOptOut,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$CustomersTableReferences
    extends BaseReferences<_$AppDatabase, $CustomersTable, Customer> {
  $$CustomersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$JobsTable, List<Job>> _jobsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.jobs,
    aliasName: $_aliasNameGenerator(db.customers.id, db.jobs.customerId),
  );

  $$JobsTableProcessedTableManager get jobsRefs {
    final manager = $$JobsTableTableManager(
      $_db,
      $_db.jobs,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_jobsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ChatThreadsTable, List<ChatThread>>
  _chatThreadsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.chatThreads,
    aliasName: $_aliasNameGenerator(db.customers.id, db.chatThreads.customerId),
  );

  $$ChatThreadsTableProcessedTableManager get chatThreadsRefs {
    final manager = $$ChatThreadsTableTableManager(
      $_db,
      $_db.chatThreads,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_chatThreadsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EstimatesTable, List<Estimate>>
  _estimatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.estimates,
    aliasName: $_aliasNameGenerator(db.customers.id, db.estimates.customerId),
  );

  $$EstimatesTableProcessedTableManager get estimatesRefs {
    final manager = $$EstimatesTableTableManager(
      $_db,
      $_db.estimates,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_estimatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InvoicesTable, List<Invoice>> _invoicesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.invoices,
    aliasName: $_aliasNameGenerator(db.customers.id, db.invoices.customerId),
  );

  $$InvoicesTableProcessedTableManager get invoicesRefs {
    final manager = $$InvoicesTableTableManager(
      $_db,
      $_db.invoices,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_invoicesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MagicLinksTable, List<MagicLink>>
  _magicLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.magicLinks,
    aliasName: $_aliasNameGenerator(db.customers.id, db.magicLinks.customerId),
  );

  $$MagicLinksTableProcessedTableManager get magicLinksRefs {
    final manager = $$MagicLinksTableTableManager(
      $_db,
      $_db.magicLinks,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_magicLinksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CustomersTableFilterComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get smsOptOut => $composableBuilder(
    column: $table.smsOptOut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> jobsRefs(
    Expression<bool> Function($$JobsTableFilterComposer f) f,
  ) {
    final $$JobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableFilterComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> chatThreadsRefs(
    Expression<bool> Function($$ChatThreadsTableFilterComposer f) f,
  ) {
    final $$ChatThreadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chatThreads,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatThreadsTableFilterComposer(
            $db: $db,
            $table: $db.chatThreads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> estimatesRefs(
    Expression<bool> Function($$EstimatesTableFilterComposer f) f,
  ) {
    final $$EstimatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.estimates,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EstimatesTableFilterComposer(
            $db: $db,
            $table: $db.estimates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> invoicesRefs(
    Expression<bool> Function($$InvoicesTableFilterComposer f) f,
  ) {
    final $$InvoicesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.invoices,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvoicesTableFilterComposer(
            $db: $db,
            $table: $db.invoices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> magicLinksRefs(
    Expression<bool> Function($$MagicLinksTableFilterComposer f) f,
  ) {
    final $$MagicLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.magicLinks,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MagicLinksTableFilterComposer(
            $db: $db,
            $table: $db.magicLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomersTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get smsOptOut => $composableBuilder(
    column: $table.smsOptOut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get smsOptOut =>
      $composableBuilder(column: $table.smsOptOut, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> jobsRefs<T extends Object>(
    Expression<T> Function($$JobsTableAnnotationComposer a) f,
  ) {
    final $$JobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableAnnotationComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> chatThreadsRefs<T extends Object>(
    Expression<T> Function($$ChatThreadsTableAnnotationComposer a) f,
  ) {
    final $$ChatThreadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chatThreads,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatThreadsTableAnnotationComposer(
            $db: $db,
            $table: $db.chatThreads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> estimatesRefs<T extends Object>(
    Expression<T> Function($$EstimatesTableAnnotationComposer a) f,
  ) {
    final $$EstimatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.estimates,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EstimatesTableAnnotationComposer(
            $db: $db,
            $table: $db.estimates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> invoicesRefs<T extends Object>(
    Expression<T> Function($$InvoicesTableAnnotationComposer a) f,
  ) {
    final $$InvoicesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.invoices,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvoicesTableAnnotationComposer(
            $db: $db,
            $table: $db.invoices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> magicLinksRefs<T extends Object>(
    Expression<T> Function($$MagicLinksTableAnnotationComposer a) f,
  ) {
    final $$MagicLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.magicLinks,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MagicLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.magicLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomersTable,
          Customer,
          $$CustomersTableFilterComposer,
          $$CustomersTableOrderingComposer,
          $$CustomersTableAnnotationComposer,
          $$CustomersTableCreateCompanionBuilder,
          $$CustomersTableUpdateCompanionBuilder,
          (Customer, $$CustomersTableReferences),
          Customer,
          PrefetchHooks Function({
            bool jobsRefs,
            bool chatThreadsRefs,
            bool estimatesRefs,
            bool invoicesRefs,
            bool magicLinksRefs,
          })
        > {
  $$CustomersTableTableManager(_$AppDatabase db, $CustomersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<String> firstName = const Value.absent(),
                Value<String?> lastName = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> smsOptOut = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => CustomersCompanion(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                firstName: firstName,
                lastName: lastName,
                phone: phone,
                email: email,
                address: address,
                lat: lat,
                lng: lng,
                notes: notes,
                smsOptOut: smsOptOut,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                required String ownerUserId,
                required String firstName,
                Value<String?> lastName = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> smsOptOut = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => CustomersCompanion.insert(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                firstName: firstName,
                lastName: lastName,
                phone: phone,
                email: email,
                address: address,
                lat: lat,
                lng: lng,
                notes: notes,
                smsOptOut: smsOptOut,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CustomersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                jobsRefs = false,
                chatThreadsRefs = false,
                estimatesRefs = false,
                invoicesRefs = false,
                magicLinksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (jobsRefs) db.jobs,
                    if (chatThreadsRefs) db.chatThreads,
                    if (estimatesRefs) db.estimates,
                    if (invoicesRefs) db.invoices,
                    if (magicLinksRefs) db.magicLinks,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (jobsRefs)
                        await $_getPrefetchedData<
                          Customer,
                          $CustomersTable,
                          Job
                        >(
                          currentTable: table,
                          referencedTable: $$CustomersTableReferences
                              ._jobsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CustomersTableReferences(
                                db,
                                table,
                                p0,
                              ).jobsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.customerId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (chatThreadsRefs)
                        await $_getPrefetchedData<
                          Customer,
                          $CustomersTable,
                          ChatThread
                        >(
                          currentTable: table,
                          referencedTable: $$CustomersTableReferences
                              ._chatThreadsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CustomersTableReferences(
                                db,
                                table,
                                p0,
                              ).chatThreadsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.customerId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (estimatesRefs)
                        await $_getPrefetchedData<
                          Customer,
                          $CustomersTable,
                          Estimate
                        >(
                          currentTable: table,
                          referencedTable: $$CustomersTableReferences
                              ._estimatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CustomersTableReferences(
                                db,
                                table,
                                p0,
                              ).estimatesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.customerId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (invoicesRefs)
                        await $_getPrefetchedData<
                          Customer,
                          $CustomersTable,
                          Invoice
                        >(
                          currentTable: table,
                          referencedTable: $$CustomersTableReferences
                              ._invoicesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CustomersTableReferences(
                                db,
                                table,
                                p0,
                              ).invoicesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.customerId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (magicLinksRefs)
                        await $_getPrefetchedData<
                          Customer,
                          $CustomersTable,
                          MagicLink
                        >(
                          currentTable: table,
                          referencedTable: $$CustomersTableReferences
                              ._magicLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CustomersTableReferences(
                                db,
                                table,
                                p0,
                              ).magicLinksRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.customerId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomersTable,
      Customer,
      $$CustomersTableFilterComposer,
      $$CustomersTableOrderingComposer,
      $$CustomersTableAnnotationComposer,
      $$CustomersTableCreateCompanionBuilder,
      $$CustomersTableUpdateCompanionBuilder,
      (Customer, $$CustomersTableReferences),
      Customer,
      PrefetchHooks Function({
        bool jobsRefs,
        bool chatThreadsRefs,
        bool estimatesRefs,
        bool invoicesRefs,
        bool magicLinksRefs,
      })
    >;
typedef $$JobsTableCreateCompanionBuilder =
    JobsCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<String?> appointmentRemoteId,
      required String ownerUserId,
      Value<int?> customerId,
      required JobStatus status,
      required String serviceTitle,
      Value<String?> serviceDescription,
      Value<String?> serviceIntent,
      Value<double?> priceMin,
      Value<double?> priceMax,
      Value<double?> laborTotal,
      Value<double?> materialsTotal,
      Value<double> materialsMarkupPct,
      Value<int?> durationMinutes,
      Value<DateTime?> scheduledAt,
      Value<String?> address,
      Value<double?> lat,
      Value<double?> lng,
      Value<String?> notes,
      Value<String?> photoPathsJson,
      Value<String?> tasksJson,
      Value<DateTime?> completedAt,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$JobsTableUpdateCompanionBuilder =
    JobsCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<String?> appointmentRemoteId,
      Value<String> ownerUserId,
      Value<int?> customerId,
      Value<JobStatus> status,
      Value<String> serviceTitle,
      Value<String?> serviceDescription,
      Value<String?> serviceIntent,
      Value<double?> priceMin,
      Value<double?> priceMax,
      Value<double?> laborTotal,
      Value<double?> materialsTotal,
      Value<double> materialsMarkupPct,
      Value<int?> durationMinutes,
      Value<DateTime?> scheduledAt,
      Value<String?> address,
      Value<double?> lat,
      Value<double?> lng,
      Value<String?> notes,
      Value<String?> photoPathsJson,
      Value<String?> tasksJson,
      Value<DateTime?> completedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$JobsTableReferences
    extends BaseReferences<_$AppDatabase, $JobsTable, Job> {
  $$JobsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CustomersTable _customerIdTable(_$AppDatabase db) => db.customers
      .createAlias($_aliasNameGenerator(db.jobs.customerId, db.customers.id));

  $$CustomersTableProcessedTableManager? get customerId {
    final $_column = $_itemColumn<int>('customer_id');
    if ($_column == null) return null;
    final manager = $$CustomersTableTableManager(
      $_db,
      $_db.customers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$EstimatesTable, List<Estimate>>
  _estimatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.estimates,
    aliasName: $_aliasNameGenerator(db.jobs.id, db.estimates.jobId),
  );

  $$EstimatesTableProcessedTableManager get estimatesRefs {
    final manager = $$EstimatesTableTableManager(
      $_db,
      $_db.estimates,
    ).filter((f) => f.jobId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_estimatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AppointmentsTable, List<Appointment>>
  _appointmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.appointments,
    aliasName: $_aliasNameGenerator(db.jobs.id, db.appointments.jobId),
  );

  $$AppointmentsTableProcessedTableManager get appointmentsRefs {
    final manager = $$AppointmentsTableTableManager(
      $_db,
      $_db.appointments,
    ).filter((f) => f.jobId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_appointmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InvoicesTable, List<Invoice>> _invoicesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.invoices,
    aliasName: $_aliasNameGenerator(db.jobs.id, db.invoices.jobId),
  );

  $$InvoicesTableProcessedTableManager get invoicesRefs {
    final manager = $$InvoicesTableTableManager(
      $_db,
      $_db.invoices,
    ).filter((f) => f.jobId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_invoicesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReceiptsTable, List<Receipt>> _receiptsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.receipts,
    aliasName: $_aliasNameGenerator(db.jobs.id, db.receipts.jobId),
  );

  $$ReceiptsTableProcessedTableManager get receiptsRefs {
    final manager = $$ReceiptsTableTableManager(
      $_db,
      $_db.receipts,
    ).filter((f) => f.jobId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_receiptsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MileageLogsTable, List<MileageLog>>
  _mileageLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mileageLogs,
    aliasName: $_aliasNameGenerator(db.jobs.id, db.mileageLogs.jobId),
  );

  $$MileageLogsTableProcessedTableManager get mileageLogsRefs {
    final manager = $$MileageLogsTableTableManager(
      $_db,
      $_db.mileageLogs,
    ).filter((f) => f.jobId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mileageLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PostsTable, List<Post>> _postsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.posts,
    aliasName: $_aliasNameGenerator(db.jobs.id, db.posts.jobId),
  );

  $$PostsTableProcessedTableManager get postsRefs {
    final manager = $$PostsTableTableManager(
      $_db,
      $_db.posts,
    ).filter((f) => f.jobId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_postsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$JobsTableFilterComposer extends Composer<_$AppDatabase, $JobsTable> {
  $$JobsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appointmentRemoteId => $composableBuilder(
    column: $table.appointmentRemoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<JobStatus, JobStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get serviceTitle => $composableBuilder(
    column: $table.serviceTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serviceDescription => $composableBuilder(
    column: $table.serviceDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serviceIntent => $composableBuilder(
    column: $table.serviceIntent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get priceMin => $composableBuilder(
    column: $table.priceMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get priceMax => $composableBuilder(
    column: $table.priceMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get laborTotal => $composableBuilder(
    column: $table.laborTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get materialsTotal => $composableBuilder(
    column: $table.materialsTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get materialsMarkupPct => $composableBuilder(
    column: $table.materialsMarkupPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPathsJson => $composableBuilder(
    column: $table.photoPathsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tasksJson => $composableBuilder(
    column: $table.tasksJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CustomersTableFilterComposer get customerId {
    final $$CustomersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableFilterComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> estimatesRefs(
    Expression<bool> Function($$EstimatesTableFilterComposer f) f,
  ) {
    final $$EstimatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.estimates,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EstimatesTableFilterComposer(
            $db: $db,
            $table: $db.estimates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> appointmentsRefs(
    Expression<bool> Function($$AppointmentsTableFilterComposer f) f,
  ) {
    final $$AppointmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appointments,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppointmentsTableFilterComposer(
            $db: $db,
            $table: $db.appointments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> invoicesRefs(
    Expression<bool> Function($$InvoicesTableFilterComposer f) f,
  ) {
    final $$InvoicesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.invoices,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvoicesTableFilterComposer(
            $db: $db,
            $table: $db.invoices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> receiptsRefs(
    Expression<bool> Function($$ReceiptsTableFilterComposer f) f,
  ) {
    final $$ReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mileageLogsRefs(
    Expression<bool> Function($$MileageLogsTableFilterComposer f) f,
  ) {
    final $$MileageLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mileageLogs,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MileageLogsTableFilterComposer(
            $db: $db,
            $table: $db.mileageLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> postsRefs(
    Expression<bool> Function($$PostsTableFilterComposer f) f,
  ) {
    final $$PostsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.posts,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PostsTableFilterComposer(
            $db: $db,
            $table: $db.posts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$JobsTableOrderingComposer extends Composer<_$AppDatabase, $JobsTable> {
  $$JobsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appointmentRemoteId => $composableBuilder(
    column: $table.appointmentRemoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serviceTitle => $composableBuilder(
    column: $table.serviceTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serviceDescription => $composableBuilder(
    column: $table.serviceDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serviceIntent => $composableBuilder(
    column: $table.serviceIntent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get priceMin => $composableBuilder(
    column: $table.priceMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get priceMax => $composableBuilder(
    column: $table.priceMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get laborTotal => $composableBuilder(
    column: $table.laborTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get materialsTotal => $composableBuilder(
    column: $table.materialsTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get materialsMarkupPct => $composableBuilder(
    column: $table.materialsMarkupPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPathsJson => $composableBuilder(
    column: $table.photoPathsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tasksJson => $composableBuilder(
    column: $table.tasksJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CustomersTableOrderingComposer get customerId {
    final $$CustomersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableOrderingComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $JobsTable> {
  $$JobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get appointmentRemoteId => $composableBuilder(
    column: $table.appointmentRemoteId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<JobStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get serviceTitle => $composableBuilder(
    column: $table.serviceTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serviceDescription => $composableBuilder(
    column: $table.serviceDescription,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serviceIntent => $composableBuilder(
    column: $table.serviceIntent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get priceMin =>
      $composableBuilder(column: $table.priceMin, builder: (column) => column);

  GeneratedColumn<double> get priceMax =>
      $composableBuilder(column: $table.priceMax, builder: (column) => column);

  GeneratedColumn<double> get laborTotal => $composableBuilder(
    column: $table.laborTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get materialsTotal => $composableBuilder(
    column: $table.materialsTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get materialsMarkupPct => $composableBuilder(
    column: $table.materialsMarkupPct,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get photoPathsJson => $composableBuilder(
    column: $table.photoPathsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tasksJson =>
      $composableBuilder(column: $table.tasksJson, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CustomersTableAnnotationComposer get customerId {
    final $$CustomersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableAnnotationComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> estimatesRefs<T extends Object>(
    Expression<T> Function($$EstimatesTableAnnotationComposer a) f,
  ) {
    final $$EstimatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.estimates,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EstimatesTableAnnotationComposer(
            $db: $db,
            $table: $db.estimates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> appointmentsRefs<T extends Object>(
    Expression<T> Function($$AppointmentsTableAnnotationComposer a) f,
  ) {
    final $$AppointmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appointments,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppointmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.appointments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> invoicesRefs<T extends Object>(
    Expression<T> Function($$InvoicesTableAnnotationComposer a) f,
  ) {
    final $$InvoicesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.invoices,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvoicesTableAnnotationComposer(
            $db: $db,
            $table: $db.invoices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> receiptsRefs<T extends Object>(
    Expression<T> Function($$ReceiptsTableAnnotationComposer a) f,
  ) {
    final $$ReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mileageLogsRefs<T extends Object>(
    Expression<T> Function($$MileageLogsTableAnnotationComposer a) f,
  ) {
    final $$MileageLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mileageLogs,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MileageLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.mileageLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> postsRefs<T extends Object>(
    Expression<T> Function($$PostsTableAnnotationComposer a) f,
  ) {
    final $$PostsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.posts,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PostsTableAnnotationComposer(
            $db: $db,
            $table: $db.posts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$JobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JobsTable,
          Job,
          $$JobsTableFilterComposer,
          $$JobsTableOrderingComposer,
          $$JobsTableAnnotationComposer,
          $$JobsTableCreateCompanionBuilder,
          $$JobsTableUpdateCompanionBuilder,
          (Job, $$JobsTableReferences),
          Job,
          PrefetchHooks Function({
            bool customerId,
            bool estimatesRefs,
            bool appointmentsRefs,
            bool invoicesRefs,
            bool receiptsRefs,
            bool mileageLogsRefs,
            bool postsRefs,
          })
        > {
  $$JobsTableTableManager(_$AppDatabase db, $JobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String?> appointmentRemoteId = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<int?> customerId = const Value.absent(),
                Value<JobStatus> status = const Value.absent(),
                Value<String> serviceTitle = const Value.absent(),
                Value<String?> serviceDescription = const Value.absent(),
                Value<String?> serviceIntent = const Value.absent(),
                Value<double?> priceMin = const Value.absent(),
                Value<double?> priceMax = const Value.absent(),
                Value<double?> laborTotal = const Value.absent(),
                Value<double?> materialsTotal = const Value.absent(),
                Value<double> materialsMarkupPct = const Value.absent(),
                Value<int?> durationMinutes = const Value.absent(),
                Value<DateTime?> scheduledAt = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> photoPathsJson = const Value.absent(),
                Value<String?> tasksJson = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => JobsCompanion(
                id: id,
                remoteId: remoteId,
                appointmentRemoteId: appointmentRemoteId,
                ownerUserId: ownerUserId,
                customerId: customerId,
                status: status,
                serviceTitle: serviceTitle,
                serviceDescription: serviceDescription,
                serviceIntent: serviceIntent,
                priceMin: priceMin,
                priceMax: priceMax,
                laborTotal: laborTotal,
                materialsTotal: materialsTotal,
                materialsMarkupPct: materialsMarkupPct,
                durationMinutes: durationMinutes,
                scheduledAt: scheduledAt,
                address: address,
                lat: lat,
                lng: lng,
                notes: notes,
                photoPathsJson: photoPathsJson,
                tasksJson: tasksJson,
                completedAt: completedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String?> appointmentRemoteId = const Value.absent(),
                required String ownerUserId,
                Value<int?> customerId = const Value.absent(),
                required JobStatus status,
                required String serviceTitle,
                Value<String?> serviceDescription = const Value.absent(),
                Value<String?> serviceIntent = const Value.absent(),
                Value<double?> priceMin = const Value.absent(),
                Value<double?> priceMax = const Value.absent(),
                Value<double?> laborTotal = const Value.absent(),
                Value<double?> materialsTotal = const Value.absent(),
                Value<double> materialsMarkupPct = const Value.absent(),
                Value<int?> durationMinutes = const Value.absent(),
                Value<DateTime?> scheduledAt = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> photoPathsJson = const Value.absent(),
                Value<String?> tasksJson = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => JobsCompanion.insert(
                id: id,
                remoteId: remoteId,
                appointmentRemoteId: appointmentRemoteId,
                ownerUserId: ownerUserId,
                customerId: customerId,
                status: status,
                serviceTitle: serviceTitle,
                serviceDescription: serviceDescription,
                serviceIntent: serviceIntent,
                priceMin: priceMin,
                priceMax: priceMax,
                laborTotal: laborTotal,
                materialsTotal: materialsTotal,
                materialsMarkupPct: materialsMarkupPct,
                durationMinutes: durationMinutes,
                scheduledAt: scheduledAt,
                address: address,
                lat: lat,
                lng: lng,
                notes: notes,
                photoPathsJson: photoPathsJson,
                tasksJson: tasksJson,
                completedAt: completedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$JobsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                customerId = false,
                estimatesRefs = false,
                appointmentsRefs = false,
                invoicesRefs = false,
                receiptsRefs = false,
                mileageLogsRefs = false,
                postsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (estimatesRefs) db.estimates,
                    if (appointmentsRefs) db.appointments,
                    if (invoicesRefs) db.invoices,
                    if (receiptsRefs) db.receipts,
                    if (mileageLogsRefs) db.mileageLogs,
                    if (postsRefs) db.posts,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (customerId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.customerId,
                                    referencedTable: $$JobsTableReferences
                                        ._customerIdTable(db),
                                    referencedColumn: $$JobsTableReferences
                                        ._customerIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (estimatesRefs)
                        await $_getPrefetchedData<Job, $JobsTable, Estimate>(
                          currentTable: table,
                          referencedTable: $$JobsTableReferences
                              ._estimatesRefsTable(db),
                          managerFromTypedResult: (p0) => $$JobsTableReferences(
                            db,
                            table,
                            p0,
                          ).estimatesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.jobId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (appointmentsRefs)
                        await $_getPrefetchedData<Job, $JobsTable, Appointment>(
                          currentTable: table,
                          referencedTable: $$JobsTableReferences
                              ._appointmentsRefsTable(db),
                          managerFromTypedResult: (p0) => $$JobsTableReferences(
                            db,
                            table,
                            p0,
                          ).appointmentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.jobId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (invoicesRefs)
                        await $_getPrefetchedData<Job, $JobsTable, Invoice>(
                          currentTable: table,
                          referencedTable: $$JobsTableReferences
                              ._invoicesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$JobsTableReferences(db, table, p0).invoicesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.jobId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (receiptsRefs)
                        await $_getPrefetchedData<Job, $JobsTable, Receipt>(
                          currentTable: table,
                          referencedTable: $$JobsTableReferences
                              ._receiptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$JobsTableReferences(db, table, p0).receiptsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.jobId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (mileageLogsRefs)
                        await $_getPrefetchedData<Job, $JobsTable, MileageLog>(
                          currentTable: table,
                          referencedTable: $$JobsTableReferences
                              ._mileageLogsRefsTable(db),
                          managerFromTypedResult: (p0) => $$JobsTableReferences(
                            db,
                            table,
                            p0,
                          ).mileageLogsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.jobId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (postsRefs)
                        await $_getPrefetchedData<Job, $JobsTable, Post>(
                          currentTable: table,
                          referencedTable: $$JobsTableReferences
                              ._postsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$JobsTableReferences(db, table, p0).postsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.jobId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$JobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JobsTable,
      Job,
      $$JobsTableFilterComposer,
      $$JobsTableOrderingComposer,
      $$JobsTableAnnotationComposer,
      $$JobsTableCreateCompanionBuilder,
      $$JobsTableUpdateCompanionBuilder,
      (Job, $$JobsTableReferences),
      Job,
      PrefetchHooks Function({
        bool customerId,
        bool estimatesRefs,
        bool appointmentsRefs,
        bool invoicesRefs,
        bool receiptsRefs,
        bool mileageLogsRefs,
        bool postsRefs,
      })
    >;
typedef $$ChatThreadsTableCreateCompanionBuilder =
    ChatThreadsCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      required String ownerUserId,
      Value<int?> customerId,
      required ThreadSource sourceType,
      Value<String?> sourceNumber,
      Value<String?> customerPhone,
      Value<bool> isAiActive,
      Value<bool> isDirect,
      Value<ThreadStatus> status,
      Value<int?> pinnedJobId,
      Value<int> unreadCount,
      Value<DateTime?> lastMessageAt,
      Value<String?> lastMessagePreview,
      Value<bool> lastMessageMine,
      Value<DateTime?> appointmentAt,
      Value<String?> appointmentStatus,
      Value<String?> apptServiceTitle,
      Value<String?> apptPriceRange,
      Value<String?> apptCustomerName,
      Value<String?> apptAddress,
      Value<String?> apptRemoteId,
      Value<String?> apptListJson,
      Value<bool> pinned,
      Value<bool> muted,
      Value<String?> surface,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$ChatThreadsTableUpdateCompanionBuilder =
    ChatThreadsCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<String> ownerUserId,
      Value<int?> customerId,
      Value<ThreadSource> sourceType,
      Value<String?> sourceNumber,
      Value<String?> customerPhone,
      Value<bool> isAiActive,
      Value<bool> isDirect,
      Value<ThreadStatus> status,
      Value<int?> pinnedJobId,
      Value<int> unreadCount,
      Value<DateTime?> lastMessageAt,
      Value<String?> lastMessagePreview,
      Value<bool> lastMessageMine,
      Value<DateTime?> appointmentAt,
      Value<String?> appointmentStatus,
      Value<String?> apptServiceTitle,
      Value<String?> apptPriceRange,
      Value<String?> apptCustomerName,
      Value<String?> apptAddress,
      Value<String?> apptRemoteId,
      Value<String?> apptListJson,
      Value<bool> pinned,
      Value<bool> muted,
      Value<String?> surface,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$ChatThreadsTableReferences
    extends BaseReferences<_$AppDatabase, $ChatThreadsTable, ChatThread> {
  $$ChatThreadsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CustomersTable _customerIdTable(_$AppDatabase db) =>
      db.customers.createAlias(
        $_aliasNameGenerator(db.chatThreads.customerId, db.customers.id),
      );

  $$CustomersTableProcessedTableManager? get customerId {
    final $_column = $_itemColumn<int>('customer_id');
    if ($_column == null) return null;
    final manager = $$CustomersTableTableManager(
      $_db,
      $_db.customers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ChatMessagesTable, List<ChatMessage>>
  _chatMessagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.chatMessages,
    aliasName: $_aliasNameGenerator(
      db.chatThreads.id,
      db.chatMessages.threadId,
    ),
  );

  $$ChatMessagesTableProcessedTableManager get chatMessagesRefs {
    final manager = $$ChatMessagesTableTableManager(
      $_db,
      $_db.chatMessages,
    ).filter((f) => f.threadId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_chatMessagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ChatThreadsTableFilterComposer
    extends Composer<_$AppDatabase, $ChatThreadsTable> {
  $$ChatThreadsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ThreadSource, ThreadSource, String>
  get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get sourceNumber => $composableBuilder(
    column: $table.sourceNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerPhone => $composableBuilder(
    column: $table.customerPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAiActive => $composableBuilder(
    column: $table.isAiActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDirect => $composableBuilder(
    column: $table.isDirect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ThreadStatus, ThreadStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get pinnedJobId => $composableBuilder(
    column: $table.pinnedJobId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unreadCount => $composableBuilder(
    column: $table.unreadCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastMessageAt => $composableBuilder(
    column: $table.lastMessageAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastMessagePreview => $composableBuilder(
    column: $table.lastMessagePreview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get lastMessageMine => $composableBuilder(
    column: $table.lastMessageMine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get appointmentAt => $composableBuilder(
    column: $table.appointmentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appointmentStatus => $composableBuilder(
    column: $table.appointmentStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apptServiceTitle => $composableBuilder(
    column: $table.apptServiceTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apptPriceRange => $composableBuilder(
    column: $table.apptPriceRange,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apptCustomerName => $composableBuilder(
    column: $table.apptCustomerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apptAddress => $composableBuilder(
    column: $table.apptAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apptRemoteId => $composableBuilder(
    column: $table.apptRemoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apptListJson => $composableBuilder(
    column: $table.apptListJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get muted => $composableBuilder(
    column: $table.muted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get surface => $composableBuilder(
    column: $table.surface,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CustomersTableFilterComposer get customerId {
    final $$CustomersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableFilterComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> chatMessagesRefs(
    Expression<bool> Function($$ChatMessagesTableFilterComposer f) f,
  ) {
    final $$ChatMessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chatMessages,
      getReferencedColumn: (t) => t.threadId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatMessagesTableFilterComposer(
            $db: $db,
            $table: $db.chatMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChatThreadsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatThreadsTable> {
  $$ChatThreadsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceNumber => $composableBuilder(
    column: $table.sourceNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerPhone => $composableBuilder(
    column: $table.customerPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAiActive => $composableBuilder(
    column: $table.isAiActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDirect => $composableBuilder(
    column: $table.isDirect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pinnedJobId => $composableBuilder(
    column: $table.pinnedJobId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unreadCount => $composableBuilder(
    column: $table.unreadCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastMessageAt => $composableBuilder(
    column: $table.lastMessageAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastMessagePreview => $composableBuilder(
    column: $table.lastMessagePreview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get lastMessageMine => $composableBuilder(
    column: $table.lastMessageMine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get appointmentAt => $composableBuilder(
    column: $table.appointmentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appointmentStatus => $composableBuilder(
    column: $table.appointmentStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apptServiceTitle => $composableBuilder(
    column: $table.apptServiceTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apptPriceRange => $composableBuilder(
    column: $table.apptPriceRange,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apptCustomerName => $composableBuilder(
    column: $table.apptCustomerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apptAddress => $composableBuilder(
    column: $table.apptAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apptRemoteId => $composableBuilder(
    column: $table.apptRemoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apptListJson => $composableBuilder(
    column: $table.apptListJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get muted => $composableBuilder(
    column: $table.muted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surface => $composableBuilder(
    column: $table.surface,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CustomersTableOrderingComposer get customerId {
    final $$CustomersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableOrderingComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatThreadsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatThreadsTable> {
  $$ChatThreadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ThreadSource, String> get sourceType =>
      $composableBuilder(
        column: $table.sourceType,
        builder: (column) => column,
      );

  GeneratedColumn<String> get sourceNumber => $composableBuilder(
    column: $table.sourceNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerPhone => $composableBuilder(
    column: $table.customerPhone,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAiActive => $composableBuilder(
    column: $table.isAiActive,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDirect =>
      $composableBuilder(column: $table.isDirect, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ThreadStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get pinnedJobId => $composableBuilder(
    column: $table.pinnedJobId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unreadCount => $composableBuilder(
    column: $table.unreadCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastMessageAt => $composableBuilder(
    column: $table.lastMessageAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastMessagePreview => $composableBuilder(
    column: $table.lastMessagePreview,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get lastMessageMine => $composableBuilder(
    column: $table.lastMessageMine,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get appointmentAt => $composableBuilder(
    column: $table.appointmentAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appointmentStatus => $composableBuilder(
    column: $table.appointmentStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get apptServiceTitle => $composableBuilder(
    column: $table.apptServiceTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get apptPriceRange => $composableBuilder(
    column: $table.apptPriceRange,
    builder: (column) => column,
  );

  GeneratedColumn<String> get apptCustomerName => $composableBuilder(
    column: $table.apptCustomerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get apptAddress => $composableBuilder(
    column: $table.apptAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get apptRemoteId => $composableBuilder(
    column: $table.apptRemoteId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get apptListJson => $composableBuilder(
    column: $table.apptListJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<bool> get muted =>
      $composableBuilder(column: $table.muted, builder: (column) => column);

  GeneratedColumn<String> get surface =>
      $composableBuilder(column: $table.surface, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CustomersTableAnnotationComposer get customerId {
    final $$CustomersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableAnnotationComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> chatMessagesRefs<T extends Object>(
    Expression<T> Function($$ChatMessagesTableAnnotationComposer a) f,
  ) {
    final $$ChatMessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chatMessages,
      getReferencedColumn: (t) => t.threadId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatMessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.chatMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChatThreadsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatThreadsTable,
          ChatThread,
          $$ChatThreadsTableFilterComposer,
          $$ChatThreadsTableOrderingComposer,
          $$ChatThreadsTableAnnotationComposer,
          $$ChatThreadsTableCreateCompanionBuilder,
          $$ChatThreadsTableUpdateCompanionBuilder,
          (ChatThread, $$ChatThreadsTableReferences),
          ChatThread,
          PrefetchHooks Function({bool customerId, bool chatMessagesRefs})
        > {
  $$ChatThreadsTableTableManager(_$AppDatabase db, $ChatThreadsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatThreadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatThreadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatThreadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<int?> customerId = const Value.absent(),
                Value<ThreadSource> sourceType = const Value.absent(),
                Value<String?> sourceNumber = const Value.absent(),
                Value<String?> customerPhone = const Value.absent(),
                Value<bool> isAiActive = const Value.absent(),
                Value<bool> isDirect = const Value.absent(),
                Value<ThreadStatus> status = const Value.absent(),
                Value<int?> pinnedJobId = const Value.absent(),
                Value<int> unreadCount = const Value.absent(),
                Value<DateTime?> lastMessageAt = const Value.absent(),
                Value<String?> lastMessagePreview = const Value.absent(),
                Value<bool> lastMessageMine = const Value.absent(),
                Value<DateTime?> appointmentAt = const Value.absent(),
                Value<String?> appointmentStatus = const Value.absent(),
                Value<String?> apptServiceTitle = const Value.absent(),
                Value<String?> apptPriceRange = const Value.absent(),
                Value<String?> apptCustomerName = const Value.absent(),
                Value<String?> apptAddress = const Value.absent(),
                Value<String?> apptRemoteId = const Value.absent(),
                Value<String?> apptListJson = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<bool> muted = const Value.absent(),
                Value<String?> surface = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ChatThreadsCompanion(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                customerId: customerId,
                sourceType: sourceType,
                sourceNumber: sourceNumber,
                customerPhone: customerPhone,
                isAiActive: isAiActive,
                isDirect: isDirect,
                status: status,
                pinnedJobId: pinnedJobId,
                unreadCount: unreadCount,
                lastMessageAt: lastMessageAt,
                lastMessagePreview: lastMessagePreview,
                lastMessageMine: lastMessageMine,
                appointmentAt: appointmentAt,
                appointmentStatus: appointmentStatus,
                apptServiceTitle: apptServiceTitle,
                apptPriceRange: apptPriceRange,
                apptCustomerName: apptCustomerName,
                apptAddress: apptAddress,
                apptRemoteId: apptRemoteId,
                apptListJson: apptListJson,
                pinned: pinned,
                muted: muted,
                surface: surface,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                required String ownerUserId,
                Value<int?> customerId = const Value.absent(),
                required ThreadSource sourceType,
                Value<String?> sourceNumber = const Value.absent(),
                Value<String?> customerPhone = const Value.absent(),
                Value<bool> isAiActive = const Value.absent(),
                Value<bool> isDirect = const Value.absent(),
                Value<ThreadStatus> status = const Value.absent(),
                Value<int?> pinnedJobId = const Value.absent(),
                Value<int> unreadCount = const Value.absent(),
                Value<DateTime?> lastMessageAt = const Value.absent(),
                Value<String?> lastMessagePreview = const Value.absent(),
                Value<bool> lastMessageMine = const Value.absent(),
                Value<DateTime?> appointmentAt = const Value.absent(),
                Value<String?> appointmentStatus = const Value.absent(),
                Value<String?> apptServiceTitle = const Value.absent(),
                Value<String?> apptPriceRange = const Value.absent(),
                Value<String?> apptCustomerName = const Value.absent(),
                Value<String?> apptAddress = const Value.absent(),
                Value<String?> apptRemoteId = const Value.absent(),
                Value<String?> apptListJson = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<bool> muted = const Value.absent(),
                Value<String?> surface = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => ChatThreadsCompanion.insert(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                customerId: customerId,
                sourceType: sourceType,
                sourceNumber: sourceNumber,
                customerPhone: customerPhone,
                isAiActive: isAiActive,
                isDirect: isDirect,
                status: status,
                pinnedJobId: pinnedJobId,
                unreadCount: unreadCount,
                lastMessageAt: lastMessageAt,
                lastMessagePreview: lastMessagePreview,
                lastMessageMine: lastMessageMine,
                appointmentAt: appointmentAt,
                appointmentStatus: appointmentStatus,
                apptServiceTitle: apptServiceTitle,
                apptPriceRange: apptPriceRange,
                apptCustomerName: apptCustomerName,
                apptAddress: apptAddress,
                apptRemoteId: apptRemoteId,
                apptListJson: apptListJson,
                pinned: pinned,
                muted: muted,
                surface: surface,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChatThreadsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({customerId = false, chatMessagesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (chatMessagesRefs) db.chatMessages,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (customerId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.customerId,
                                    referencedTable:
                                        $$ChatThreadsTableReferences
                                            ._customerIdTable(db),
                                    referencedColumn:
                                        $$ChatThreadsTableReferences
                                            ._customerIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (chatMessagesRefs)
                        await $_getPrefetchedData<
                          ChatThread,
                          $ChatThreadsTable,
                          ChatMessage
                        >(
                          currentTable: table,
                          referencedTable: $$ChatThreadsTableReferences
                              ._chatMessagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChatThreadsTableReferences(
                                db,
                                table,
                                p0,
                              ).chatMessagesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.threadId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ChatThreadsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatThreadsTable,
      ChatThread,
      $$ChatThreadsTableFilterComposer,
      $$ChatThreadsTableOrderingComposer,
      $$ChatThreadsTableAnnotationComposer,
      $$ChatThreadsTableCreateCompanionBuilder,
      $$ChatThreadsTableUpdateCompanionBuilder,
      (ChatThread, $$ChatThreadsTableReferences),
      ChatThread,
      PrefetchHooks Function({bool customerId, bool chatMessagesRefs})
    >;
typedef $$ChatMessagesTableCreateCompanionBuilder =
    ChatMessagesCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      required int threadId,
      Value<String?> senderUserId,
      required MessageRole role,
      required String content,
      Value<String?> attachmentsJson,
      Value<String?> aiActionJson,
      Value<bool> isInternal,
      required DateTime createdAt,
    });
typedef $$ChatMessagesTableUpdateCompanionBuilder =
    ChatMessagesCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<int> threadId,
      Value<String?> senderUserId,
      Value<MessageRole> role,
      Value<String> content,
      Value<String?> attachmentsJson,
      Value<String?> aiActionJson,
      Value<bool> isInternal,
      Value<DateTime> createdAt,
    });

final class $$ChatMessagesTableReferences
    extends BaseReferences<_$AppDatabase, $ChatMessagesTable, ChatMessage> {
  $$ChatMessagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChatThreadsTable _threadIdTable(_$AppDatabase db) =>
      db.chatThreads.createAlias(
        $_aliasNameGenerator(db.chatMessages.threadId, db.chatThreads.id),
      );

  $$ChatThreadsTableProcessedTableManager get threadId {
    final $_column = $_itemColumn<int>('thread_id')!;

    final manager = $$ChatThreadsTableTableManager(
      $_db,
      $_db.chatThreads,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_threadIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChatMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderUserId => $composableBuilder(
    column: $table.senderUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MessageRole, MessageRole, String> get role =>
      $composableBuilder(
        column: $table.role,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attachmentsJson => $composableBuilder(
    column: $table.attachmentsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiActionJson => $composableBuilder(
    column: $table.aiActionJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isInternal => $composableBuilder(
    column: $table.isInternal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ChatThreadsTableFilterComposer get threadId {
    final $$ChatThreadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.threadId,
      referencedTable: $db.chatThreads,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatThreadsTableFilterComposer(
            $db: $db,
            $table: $db.chatThreads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderUserId => $composableBuilder(
    column: $table.senderUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attachmentsJson => $composableBuilder(
    column: $table.attachmentsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiActionJson => $composableBuilder(
    column: $table.aiActionJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isInternal => $composableBuilder(
    column: $table.isInternal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChatThreadsTableOrderingComposer get threadId {
    final $$ChatThreadsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.threadId,
      referencedTable: $db.chatThreads,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatThreadsTableOrderingComposer(
            $db: $db,
            $table: $db.chatThreads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get senderUserId => $composableBuilder(
    column: $table.senderUserId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<MessageRole, String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get attachmentsJson => $composableBuilder(
    column: $table.attachmentsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiActionJson => $composableBuilder(
    column: $table.aiActionJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isInternal => $composableBuilder(
    column: $table.isInternal,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ChatThreadsTableAnnotationComposer get threadId {
    final $$ChatThreadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.threadId,
      referencedTable: $db.chatThreads,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatThreadsTableAnnotationComposer(
            $db: $db,
            $table: $db.chatThreads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatMessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatMessagesTable,
          ChatMessage,
          $$ChatMessagesTableFilterComposer,
          $$ChatMessagesTableOrderingComposer,
          $$ChatMessagesTableAnnotationComposer,
          $$ChatMessagesTableCreateCompanionBuilder,
          $$ChatMessagesTableUpdateCompanionBuilder,
          (ChatMessage, $$ChatMessagesTableReferences),
          ChatMessage,
          PrefetchHooks Function({bool threadId})
        > {
  $$ChatMessagesTableTableManager(_$AppDatabase db, $ChatMessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<int> threadId = const Value.absent(),
                Value<String?> senderUserId = const Value.absent(),
                Value<MessageRole> role = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> attachmentsJson = const Value.absent(),
                Value<String?> aiActionJson = const Value.absent(),
                Value<bool> isInternal = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ChatMessagesCompanion(
                id: id,
                remoteId: remoteId,
                threadId: threadId,
                senderUserId: senderUserId,
                role: role,
                content: content,
                attachmentsJson: attachmentsJson,
                aiActionJson: aiActionJson,
                isInternal: isInternal,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                required int threadId,
                Value<String?> senderUserId = const Value.absent(),
                required MessageRole role,
                required String content,
                Value<String?> attachmentsJson = const Value.absent(),
                Value<String?> aiActionJson = const Value.absent(),
                Value<bool> isInternal = const Value.absent(),
                required DateTime createdAt,
              }) => ChatMessagesCompanion.insert(
                id: id,
                remoteId: remoteId,
                threadId: threadId,
                senderUserId: senderUserId,
                role: role,
                content: content,
                attachmentsJson: attachmentsJson,
                aiActionJson: aiActionJson,
                isInternal: isInternal,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChatMessagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({threadId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (threadId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.threadId,
                                referencedTable: $$ChatMessagesTableReferences
                                    ._threadIdTable(db),
                                referencedColumn: $$ChatMessagesTableReferences
                                    ._threadIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ChatMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatMessagesTable,
      ChatMessage,
      $$ChatMessagesTableFilterComposer,
      $$ChatMessagesTableOrderingComposer,
      $$ChatMessagesTableAnnotationComposer,
      $$ChatMessagesTableCreateCompanionBuilder,
      $$ChatMessagesTableUpdateCompanionBuilder,
      (ChatMessage, $$ChatMessagesTableReferences),
      ChatMessage,
      PrefetchHooks Function({bool threadId})
    >;
typedef $$EstimatesTableCreateCompanionBuilder =
    EstimatesCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      required String ownerUserId,
      Value<int?> jobId,
      Value<int?> customerId,
      required EstimateStatus status,
      required String serviceTitle,
      Value<String?> serviceDescription,
      Value<double> laborTotal,
      Value<String?> materialsJson,
      Value<double> materialsTotal,
      Value<double> markupPct,
      Value<double?> priceMin,
      Value<double?> priceMax,
      Value<EstimateConfidence> confidence,
      Value<String?> photosJson,
      Value<DateTime?> sentAt,
      Value<DateTime?> acceptedAt,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$EstimatesTableUpdateCompanionBuilder =
    EstimatesCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<String> ownerUserId,
      Value<int?> jobId,
      Value<int?> customerId,
      Value<EstimateStatus> status,
      Value<String> serviceTitle,
      Value<String?> serviceDescription,
      Value<double> laborTotal,
      Value<String?> materialsJson,
      Value<double> materialsTotal,
      Value<double> markupPct,
      Value<double?> priceMin,
      Value<double?> priceMax,
      Value<EstimateConfidence> confidence,
      Value<String?> photosJson,
      Value<DateTime?> sentAt,
      Value<DateTime?> acceptedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$EstimatesTableReferences
    extends BaseReferences<_$AppDatabase, $EstimatesTable, Estimate> {
  $$EstimatesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $JobsTable _jobIdTable(_$AppDatabase db) =>
      db.jobs.createAlias($_aliasNameGenerator(db.estimates.jobId, db.jobs.id));

  $$JobsTableProcessedTableManager? get jobId {
    final $_column = $_itemColumn<int>('job_id');
    if ($_column == null) return null;
    final manager = $$JobsTableTableManager(
      $_db,
      $_db.jobs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_jobIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CustomersTable _customerIdTable(_$AppDatabase db) =>
      db.customers.createAlias(
        $_aliasNameGenerator(db.estimates.customerId, db.customers.id),
      );

  $$CustomersTableProcessedTableManager? get customerId {
    final $_column = $_itemColumn<int>('customer_id');
    if ($_column == null) return null;
    final manager = $$CustomersTableTableManager(
      $_db,
      $_db.customers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EstimatesTableFilterComposer
    extends Composer<_$AppDatabase, $EstimatesTable> {
  $$EstimatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EstimateStatus, EstimateStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get serviceTitle => $composableBuilder(
    column: $table.serviceTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serviceDescription => $composableBuilder(
    column: $table.serviceDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get laborTotal => $composableBuilder(
    column: $table.laborTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materialsJson => $composableBuilder(
    column: $table.materialsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get materialsTotal => $composableBuilder(
    column: $table.materialsTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get markupPct => $composableBuilder(
    column: $table.markupPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get priceMin => $composableBuilder(
    column: $table.priceMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get priceMax => $composableBuilder(
    column: $table.priceMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EstimateConfidence, EstimateConfidence, String>
  get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get photosJson => $composableBuilder(
    column: $table.photosJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$JobsTableFilterComposer get jobId {
    final $$JobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableFilterComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomersTableFilterComposer get customerId {
    final $$CustomersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableFilterComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EstimatesTableOrderingComposer
    extends Composer<_$AppDatabase, $EstimatesTable> {
  $$EstimatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serviceTitle => $composableBuilder(
    column: $table.serviceTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serviceDescription => $composableBuilder(
    column: $table.serviceDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get laborTotal => $composableBuilder(
    column: $table.laborTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materialsJson => $composableBuilder(
    column: $table.materialsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get materialsTotal => $composableBuilder(
    column: $table.materialsTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get markupPct => $composableBuilder(
    column: $table.markupPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get priceMin => $composableBuilder(
    column: $table.priceMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get priceMax => $composableBuilder(
    column: $table.priceMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photosJson => $composableBuilder(
    column: $table.photosJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$JobsTableOrderingComposer get jobId {
    final $$JobsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableOrderingComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomersTableOrderingComposer get customerId {
    final $$CustomersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableOrderingComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EstimatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EstimatesTable> {
  $$EstimatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<EstimateStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get serviceTitle => $composableBuilder(
    column: $table.serviceTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serviceDescription => $composableBuilder(
    column: $table.serviceDescription,
    builder: (column) => column,
  );

  GeneratedColumn<double> get laborTotal => $composableBuilder(
    column: $table.laborTotal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get materialsJson => $composableBuilder(
    column: $table.materialsJson,
    builder: (column) => column,
  );

  GeneratedColumn<double> get materialsTotal => $composableBuilder(
    column: $table.materialsTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get markupPct =>
      $composableBuilder(column: $table.markupPct, builder: (column) => column);

  GeneratedColumn<double> get priceMin =>
      $composableBuilder(column: $table.priceMin, builder: (column) => column);

  GeneratedColumn<double> get priceMax =>
      $composableBuilder(column: $table.priceMax, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EstimateConfidence, String> get confidence =>
      $composableBuilder(
        column: $table.confidence,
        builder: (column) => column,
      );

  GeneratedColumn<String> get photosJson => $composableBuilder(
    column: $table.photosJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);

  GeneratedColumn<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$JobsTableAnnotationComposer get jobId {
    final $$JobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableAnnotationComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomersTableAnnotationComposer get customerId {
    final $$CustomersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableAnnotationComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EstimatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EstimatesTable,
          Estimate,
          $$EstimatesTableFilterComposer,
          $$EstimatesTableOrderingComposer,
          $$EstimatesTableAnnotationComposer,
          $$EstimatesTableCreateCompanionBuilder,
          $$EstimatesTableUpdateCompanionBuilder,
          (Estimate, $$EstimatesTableReferences),
          Estimate,
          PrefetchHooks Function({bool jobId, bool customerId})
        > {
  $$EstimatesTableTableManager(_$AppDatabase db, $EstimatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EstimatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EstimatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EstimatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<int?> jobId = const Value.absent(),
                Value<int?> customerId = const Value.absent(),
                Value<EstimateStatus> status = const Value.absent(),
                Value<String> serviceTitle = const Value.absent(),
                Value<String?> serviceDescription = const Value.absent(),
                Value<double> laborTotal = const Value.absent(),
                Value<String?> materialsJson = const Value.absent(),
                Value<double> materialsTotal = const Value.absent(),
                Value<double> markupPct = const Value.absent(),
                Value<double?> priceMin = const Value.absent(),
                Value<double?> priceMax = const Value.absent(),
                Value<EstimateConfidence> confidence = const Value.absent(),
                Value<String?> photosJson = const Value.absent(),
                Value<DateTime?> sentAt = const Value.absent(),
                Value<DateTime?> acceptedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => EstimatesCompanion(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                jobId: jobId,
                customerId: customerId,
                status: status,
                serviceTitle: serviceTitle,
                serviceDescription: serviceDescription,
                laborTotal: laborTotal,
                materialsJson: materialsJson,
                materialsTotal: materialsTotal,
                markupPct: markupPct,
                priceMin: priceMin,
                priceMax: priceMax,
                confidence: confidence,
                photosJson: photosJson,
                sentAt: sentAt,
                acceptedAt: acceptedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                required String ownerUserId,
                Value<int?> jobId = const Value.absent(),
                Value<int?> customerId = const Value.absent(),
                required EstimateStatus status,
                required String serviceTitle,
                Value<String?> serviceDescription = const Value.absent(),
                Value<double> laborTotal = const Value.absent(),
                Value<String?> materialsJson = const Value.absent(),
                Value<double> materialsTotal = const Value.absent(),
                Value<double> markupPct = const Value.absent(),
                Value<double?> priceMin = const Value.absent(),
                Value<double?> priceMax = const Value.absent(),
                Value<EstimateConfidence> confidence = const Value.absent(),
                Value<String?> photosJson = const Value.absent(),
                Value<DateTime?> sentAt = const Value.absent(),
                Value<DateTime?> acceptedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => EstimatesCompanion.insert(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                jobId: jobId,
                customerId: customerId,
                status: status,
                serviceTitle: serviceTitle,
                serviceDescription: serviceDescription,
                laborTotal: laborTotal,
                materialsJson: materialsJson,
                materialsTotal: materialsTotal,
                markupPct: markupPct,
                priceMin: priceMin,
                priceMax: priceMax,
                confidence: confidence,
                photosJson: photosJson,
                sentAt: sentAt,
                acceptedAt: acceptedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$EstimatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({jobId = false, customerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (jobId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.jobId,
                                referencedTable: $$EstimatesTableReferences
                                    ._jobIdTable(db),
                                referencedColumn: $$EstimatesTableReferences
                                    ._jobIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (customerId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.customerId,
                                referencedTable: $$EstimatesTableReferences
                                    ._customerIdTable(db),
                                referencedColumn: $$EstimatesTableReferences
                                    ._customerIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EstimatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EstimatesTable,
      Estimate,
      $$EstimatesTableFilterComposer,
      $$EstimatesTableOrderingComposer,
      $$EstimatesTableAnnotationComposer,
      $$EstimatesTableCreateCompanionBuilder,
      $$EstimatesTableUpdateCompanionBuilder,
      (Estimate, $$EstimatesTableReferences),
      Estimate,
      PrefetchHooks Function({bool jobId, bool customerId})
    >;
typedef $$AppointmentsTableCreateCompanionBuilder =
    AppointmentsCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      required int jobId,
      required AppointmentStatus status,
      required DateTime startsAt,
      Value<DateTime?> endsAt,
      Value<String?> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$AppointmentsTableUpdateCompanionBuilder =
    AppointmentsCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<int> jobId,
      Value<AppointmentStatus> status,
      Value<DateTime> startsAt,
      Value<DateTime?> endsAt,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$AppointmentsTableReferences
    extends BaseReferences<_$AppDatabase, $AppointmentsTable, Appointment> {
  $$AppointmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $JobsTable _jobIdTable(_$AppDatabase db) => db.jobs.createAlias(
    $_aliasNameGenerator(db.appointments.jobId, db.jobs.id),
  );

  $$JobsTableProcessedTableManager get jobId {
    final $_column = $_itemColumn<int>('job_id')!;

    final manager = $$JobsTableTableManager(
      $_db,
      $_db.jobs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_jobIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AppointmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AppointmentsTable> {
  $$AppointmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AppointmentStatus, AppointmentStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$JobsTableFilterComposer get jobId {
    final $$JobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableFilterComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppointmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppointmentsTable> {
  $$AppointmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$JobsTableOrderingComposer get jobId {
    final $$JobsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableOrderingComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppointmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppointmentsTable> {
  $$AppointmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AppointmentStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$JobsTableAnnotationComposer get jobId {
    final $$JobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableAnnotationComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppointmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppointmentsTable,
          Appointment,
          $$AppointmentsTableFilterComposer,
          $$AppointmentsTableOrderingComposer,
          $$AppointmentsTableAnnotationComposer,
          $$AppointmentsTableCreateCompanionBuilder,
          $$AppointmentsTableUpdateCompanionBuilder,
          (Appointment, $$AppointmentsTableReferences),
          Appointment,
          PrefetchHooks Function({bool jobId})
        > {
  $$AppointmentsTableTableManager(_$AppDatabase db, $AppointmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppointmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppointmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppointmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<int> jobId = const Value.absent(),
                Value<AppointmentStatus> status = const Value.absent(),
                Value<DateTime> startsAt = const Value.absent(),
                Value<DateTime?> endsAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => AppointmentsCompanion(
                id: id,
                remoteId: remoteId,
                jobId: jobId,
                status: status,
                startsAt: startsAt,
                endsAt: endsAt,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                required int jobId,
                required AppointmentStatus status,
                required DateTime startsAt,
                Value<DateTime?> endsAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => AppointmentsCompanion.insert(
                id: id,
                remoteId: remoteId,
                jobId: jobId,
                status: status,
                startsAt: startsAt,
                endsAt: endsAt,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AppointmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({jobId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (jobId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.jobId,
                                referencedTable: $$AppointmentsTableReferences
                                    ._jobIdTable(db),
                                referencedColumn: $$AppointmentsTableReferences
                                    ._jobIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AppointmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppointmentsTable,
      Appointment,
      $$AppointmentsTableFilterComposer,
      $$AppointmentsTableOrderingComposer,
      $$AppointmentsTableAnnotationComposer,
      $$AppointmentsTableCreateCompanionBuilder,
      $$AppointmentsTableUpdateCompanionBuilder,
      (Appointment, $$AppointmentsTableReferences),
      Appointment,
      PrefetchHooks Function({bool jobId})
    >;
typedef $$InvoicesTableCreateCompanionBuilder =
    InvoicesCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      required String ownerUserId,
      Value<int?> jobId,
      Value<int?> customerId,
      required InvoiceStatus status,
      Value<double> totalCents,
      Value<String?> pdfUrl,
      Value<DateTime?> sentAt,
      Value<DateTime?> paidAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<String?> itemsJson,
      Value<double> taxRate,
      Value<double> discountCents,
      Value<String?> notes,
      Value<DateTime?> dueAt,
    });
typedef $$InvoicesTableUpdateCompanionBuilder =
    InvoicesCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<String> ownerUserId,
      Value<int?> jobId,
      Value<int?> customerId,
      Value<InvoiceStatus> status,
      Value<double> totalCents,
      Value<String?> pdfUrl,
      Value<DateTime?> sentAt,
      Value<DateTime?> paidAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String?> itemsJson,
      Value<double> taxRate,
      Value<double> discountCents,
      Value<String?> notes,
      Value<DateTime?> dueAt,
    });

final class $$InvoicesTableReferences
    extends BaseReferences<_$AppDatabase, $InvoicesTable, Invoice> {
  $$InvoicesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $JobsTable _jobIdTable(_$AppDatabase db) =>
      db.jobs.createAlias($_aliasNameGenerator(db.invoices.jobId, db.jobs.id));

  $$JobsTableProcessedTableManager? get jobId {
    final $_column = $_itemColumn<int>('job_id');
    if ($_column == null) return null;
    final manager = $$JobsTableTableManager(
      $_db,
      $_db.jobs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_jobIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CustomersTable _customerIdTable(_$AppDatabase db) =>
      db.customers.createAlias(
        $_aliasNameGenerator(db.invoices.customerId, db.customers.id),
      );

  $$CustomersTableProcessedTableManager? get customerId {
    final $_column = $_itemColumn<int>('customer_id');
    if ($_column == null) return null;
    final manager = $$CustomersTableTableManager(
      $_db,
      $_db.customers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InvoicesTableFilterComposer
    extends Composer<_$AppDatabase, $InvoicesTable> {
  $$InvoicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<InvoiceStatus, InvoiceStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pdfUrl => $composableBuilder(
    column: $table.pdfUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemsJson => $composableBuilder(
    column: $table.itemsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get taxRate => $composableBuilder(
    column: $table.taxRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get discountCents => $composableBuilder(
    column: $table.discountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  $$JobsTableFilterComposer get jobId {
    final $$JobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableFilterComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomersTableFilterComposer get customerId {
    final $$CustomersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableFilterComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvoicesTableOrderingComposer
    extends Composer<_$AppDatabase, $InvoicesTable> {
  $$InvoicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pdfUrl => $composableBuilder(
    column: $table.pdfUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemsJson => $composableBuilder(
    column: $table.itemsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get taxRate => $composableBuilder(
    column: $table.taxRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get discountCents => $composableBuilder(
    column: $table.discountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$JobsTableOrderingComposer get jobId {
    final $$JobsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableOrderingComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomersTableOrderingComposer get customerId {
    final $$CustomersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableOrderingComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvoicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvoicesTable> {
  $$InvoicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<InvoiceStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pdfUrl =>
      $composableBuilder(column: $table.pdfUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);

  GeneratedColumn<DateTime> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get itemsJson =>
      $composableBuilder(column: $table.itemsJson, builder: (column) => column);

  GeneratedColumn<double> get taxRate =>
      $composableBuilder(column: $table.taxRate, builder: (column) => column);

  GeneratedColumn<double> get discountCents => $composableBuilder(
    column: $table.discountCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  $$JobsTableAnnotationComposer get jobId {
    final $$JobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableAnnotationComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomersTableAnnotationComposer get customerId {
    final $$CustomersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableAnnotationComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvoicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvoicesTable,
          Invoice,
          $$InvoicesTableFilterComposer,
          $$InvoicesTableOrderingComposer,
          $$InvoicesTableAnnotationComposer,
          $$InvoicesTableCreateCompanionBuilder,
          $$InvoicesTableUpdateCompanionBuilder,
          (Invoice, $$InvoicesTableReferences),
          Invoice,
          PrefetchHooks Function({bool jobId, bool customerId})
        > {
  $$InvoicesTableTableManager(_$AppDatabase db, $InvoicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvoicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvoicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvoicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<int?> jobId = const Value.absent(),
                Value<int?> customerId = const Value.absent(),
                Value<InvoiceStatus> status = const Value.absent(),
                Value<double> totalCents = const Value.absent(),
                Value<String?> pdfUrl = const Value.absent(),
                Value<DateTime?> sentAt = const Value.absent(),
                Value<DateTime?> paidAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> itemsJson = const Value.absent(),
                Value<double> taxRate = const Value.absent(),
                Value<double> discountCents = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
              }) => InvoicesCompanion(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                jobId: jobId,
                customerId: customerId,
                status: status,
                totalCents: totalCents,
                pdfUrl: pdfUrl,
                sentAt: sentAt,
                paidAt: paidAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                itemsJson: itemsJson,
                taxRate: taxRate,
                discountCents: discountCents,
                notes: notes,
                dueAt: dueAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                required String ownerUserId,
                Value<int?> jobId = const Value.absent(),
                Value<int?> customerId = const Value.absent(),
                required InvoiceStatus status,
                Value<double> totalCents = const Value.absent(),
                Value<String?> pdfUrl = const Value.absent(),
                Value<DateTime?> sentAt = const Value.absent(),
                Value<DateTime?> paidAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String?> itemsJson = const Value.absent(),
                Value<double> taxRate = const Value.absent(),
                Value<double> discountCents = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
              }) => InvoicesCompanion.insert(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                jobId: jobId,
                customerId: customerId,
                status: status,
                totalCents: totalCents,
                pdfUrl: pdfUrl,
                sentAt: sentAt,
                paidAt: paidAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                itemsJson: itemsJson,
                taxRate: taxRate,
                discountCents: discountCents,
                notes: notes,
                dueAt: dueAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$InvoicesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({jobId = false, customerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (jobId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.jobId,
                                referencedTable: $$InvoicesTableReferences
                                    ._jobIdTable(db),
                                referencedColumn: $$InvoicesTableReferences
                                    ._jobIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (customerId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.customerId,
                                referencedTable: $$InvoicesTableReferences
                                    ._customerIdTable(db),
                                referencedColumn: $$InvoicesTableReferences
                                    ._customerIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$InvoicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvoicesTable,
      Invoice,
      $$InvoicesTableFilterComposer,
      $$InvoicesTableOrderingComposer,
      $$InvoicesTableAnnotationComposer,
      $$InvoicesTableCreateCompanionBuilder,
      $$InvoicesTableUpdateCompanionBuilder,
      (Invoice, $$InvoicesTableReferences),
      Invoice,
      PrefetchHooks Function({bool jobId, bool customerId})
    >;
typedef $$ReceiptsTableCreateCompanionBuilder =
    ReceiptsCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      required String ownerUserId,
      Value<int?> jobId,
      Value<String?> vendor,
      Value<double?> totalCents,
      Value<String?> itemsJson,
      required String photoPath,
      required DateTime capturedAt,
      required DateTime createdAt,
      Value<String?> category,
      Value<String?> notes,
      Value<String?> photoUrl,
    });
typedef $$ReceiptsTableUpdateCompanionBuilder =
    ReceiptsCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<String> ownerUserId,
      Value<int?> jobId,
      Value<String?> vendor,
      Value<double?> totalCents,
      Value<String?> itemsJson,
      Value<String> photoPath,
      Value<DateTime> capturedAt,
      Value<DateTime> createdAt,
      Value<String?> category,
      Value<String?> notes,
      Value<String?> photoUrl,
    });

final class $$ReceiptsTableReferences
    extends BaseReferences<_$AppDatabase, $ReceiptsTable, Receipt> {
  $$ReceiptsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $JobsTable _jobIdTable(_$AppDatabase db) =>
      db.jobs.createAlias($_aliasNameGenerator(db.receipts.jobId, db.jobs.id));

  $$JobsTableProcessedTableManager? get jobId {
    final $_column = $_itemColumn<int>('job_id');
    if ($_column == null) return null;
    final manager = $$JobsTableTableManager(
      $_db,
      $_db.jobs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_jobIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReceiptsTableFilterComposer
    extends Composer<_$AppDatabase, $ReceiptsTable> {
  $$ReceiptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vendor => $composableBuilder(
    column: $table.vendor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemsJson => $composableBuilder(
    column: $table.itemsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnFilters(column),
  );

  $$JobsTableFilterComposer get jobId {
    final $$JobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableFilterComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReceiptsTable> {
  $$ReceiptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vendor => $composableBuilder(
    column: $table.vendor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemsJson => $composableBuilder(
    column: $table.itemsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  $$JobsTableOrderingComposer get jobId {
    final $$JobsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableOrderingComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReceiptsTable> {
  $$ReceiptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get vendor =>
      $composableBuilder(column: $table.vendor, builder: (column) => column);

  GeneratedColumn<double> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get itemsJson =>
      $composableBuilder(column: $table.itemsJson, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get photoUrl =>
      $composableBuilder(column: $table.photoUrl, builder: (column) => column);

  $$JobsTableAnnotationComposer get jobId {
    final $$JobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableAnnotationComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReceiptsTable,
          Receipt,
          $$ReceiptsTableFilterComposer,
          $$ReceiptsTableOrderingComposer,
          $$ReceiptsTableAnnotationComposer,
          $$ReceiptsTableCreateCompanionBuilder,
          $$ReceiptsTableUpdateCompanionBuilder,
          (Receipt, $$ReceiptsTableReferences),
          Receipt,
          PrefetchHooks Function({bool jobId})
        > {
  $$ReceiptsTableTableManager(_$AppDatabase db, $ReceiptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReceiptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReceiptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReceiptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<int?> jobId = const Value.absent(),
                Value<String?> vendor = const Value.absent(),
                Value<double?> totalCents = const Value.absent(),
                Value<String?> itemsJson = const Value.absent(),
                Value<String> photoPath = const Value.absent(),
                Value<DateTime> capturedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
              }) => ReceiptsCompanion(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                jobId: jobId,
                vendor: vendor,
                totalCents: totalCents,
                itemsJson: itemsJson,
                photoPath: photoPath,
                capturedAt: capturedAt,
                createdAt: createdAt,
                category: category,
                notes: notes,
                photoUrl: photoUrl,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                required String ownerUserId,
                Value<int?> jobId = const Value.absent(),
                Value<String?> vendor = const Value.absent(),
                Value<double?> totalCents = const Value.absent(),
                Value<String?> itemsJson = const Value.absent(),
                required String photoPath,
                required DateTime capturedAt,
                required DateTime createdAt,
                Value<String?> category = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
              }) => ReceiptsCompanion.insert(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                jobId: jobId,
                vendor: vendor,
                totalCents: totalCents,
                itemsJson: itemsJson,
                photoPath: photoPath,
                capturedAt: capturedAt,
                createdAt: createdAt,
                category: category,
                notes: notes,
                photoUrl: photoUrl,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ReceiptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({jobId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (jobId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.jobId,
                                referencedTable: $$ReceiptsTableReferences
                                    ._jobIdTable(db),
                                referencedColumn: $$ReceiptsTableReferences
                                    ._jobIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReceiptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReceiptsTable,
      Receipt,
      $$ReceiptsTableFilterComposer,
      $$ReceiptsTableOrderingComposer,
      $$ReceiptsTableAnnotationComposer,
      $$ReceiptsTableCreateCompanionBuilder,
      $$ReceiptsTableUpdateCompanionBuilder,
      (Receipt, $$ReceiptsTableReferences),
      Receipt,
      PrefetchHooks Function({bool jobId})
    >;
typedef $$MileageLogsTableCreateCompanionBuilder =
    MileageLogsCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      required String ownerUserId,
      Value<int?> jobId,
      required double miles,
      Value<String?> polylineJson,
      required DateTime startedAt,
      Value<DateTime?> endedAt,
      Value<String?> notes,
      required DateTime createdAt,
      Value<String?> purpose,
    });
typedef $$MileageLogsTableUpdateCompanionBuilder =
    MileageLogsCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<String> ownerUserId,
      Value<int?> jobId,
      Value<double> miles,
      Value<String?> polylineJson,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<String?> purpose,
    });

final class $$MileageLogsTableReferences
    extends BaseReferences<_$AppDatabase, $MileageLogsTable, MileageLog> {
  $$MileageLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $JobsTable _jobIdTable(_$AppDatabase db) => db.jobs.createAlias(
    $_aliasNameGenerator(db.mileageLogs.jobId, db.jobs.id),
  );

  $$JobsTableProcessedTableManager? get jobId {
    final $_column = $_itemColumn<int>('job_id');
    if ($_column == null) return null;
    final manager = $$JobsTableTableManager(
      $_db,
      $_db.jobs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_jobIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MileageLogsTableFilterComposer
    extends Composer<_$AppDatabase, $MileageLogsTable> {
  $$MileageLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get miles => $composableBuilder(
    column: $table.miles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get polylineJson => $composableBuilder(
    column: $table.polylineJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnFilters(column),
  );

  $$JobsTableFilterComposer get jobId {
    final $$JobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableFilterComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MileageLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $MileageLogsTable> {
  $$MileageLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get miles => $composableBuilder(
    column: $table.miles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get polylineJson => $composableBuilder(
    column: $table.polylineJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnOrderings(column),
  );

  $$JobsTableOrderingComposer get jobId {
    final $$JobsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableOrderingComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MileageLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MileageLogsTable> {
  $$MileageLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get miles =>
      $composableBuilder(column: $table.miles, builder: (column) => column);

  GeneratedColumn<String> get polylineJson => $composableBuilder(
    column: $table.polylineJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => column);

  $$JobsTableAnnotationComposer get jobId {
    final $$JobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableAnnotationComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MileageLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MileageLogsTable,
          MileageLog,
          $$MileageLogsTableFilterComposer,
          $$MileageLogsTableOrderingComposer,
          $$MileageLogsTableAnnotationComposer,
          $$MileageLogsTableCreateCompanionBuilder,
          $$MileageLogsTableUpdateCompanionBuilder,
          (MileageLog, $$MileageLogsTableReferences),
          MileageLog,
          PrefetchHooks Function({bool jobId})
        > {
  $$MileageLogsTableTableManager(_$AppDatabase db, $MileageLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MileageLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MileageLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MileageLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<int?> jobId = const Value.absent(),
                Value<double> miles = const Value.absent(),
                Value<String?> polylineJson = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> purpose = const Value.absent(),
              }) => MileageLogsCompanion(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                jobId: jobId,
                miles: miles,
                polylineJson: polylineJson,
                startedAt: startedAt,
                endedAt: endedAt,
                notes: notes,
                createdAt: createdAt,
                purpose: purpose,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                required String ownerUserId,
                Value<int?> jobId = const Value.absent(),
                required double miles,
                Value<String?> polylineJson = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                Value<String?> purpose = const Value.absent(),
              }) => MileageLogsCompanion.insert(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                jobId: jobId,
                miles: miles,
                polylineJson: polylineJson,
                startedAt: startedAt,
                endedAt: endedAt,
                notes: notes,
                createdAt: createdAt,
                purpose: purpose,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MileageLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({jobId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (jobId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.jobId,
                                referencedTable: $$MileageLogsTableReferences
                                    ._jobIdTable(db),
                                referencedColumn: $$MileageLogsTableReferences
                                    ._jobIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MileageLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MileageLogsTable,
      MileageLog,
      $$MileageLogsTableFilterComposer,
      $$MileageLogsTableOrderingComposer,
      $$MileageLogsTableAnnotationComposer,
      $$MileageLogsTableCreateCompanionBuilder,
      $$MileageLogsTableUpdateCompanionBuilder,
      (MileageLog, $$MileageLogsTableReferences),
      MileageLog,
      PrefetchHooks Function({bool jobId})
    >;
typedef $$PostsTableCreateCompanionBuilder =
    PostsCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      required String ownerUserId,
      Value<String?> authorName,
      Value<int?> jobId,
      Value<String?> caption,
      Value<String?> beforePhotosJson,
      Value<String?> afterPhotosJson,
      Value<String?> videoJson,
      Value<String?> categoriesJson,
      Value<String?> priceBreakdownJson,
      Value<PriceVisibility> priceVisibility,
      Value<PostAudience> audience,
      Value<String?> neighborhood,
      Value<String?> city,
      Value<String?> state,
      Value<double?> starRating,
      Value<int> likeCount,
      Value<int> commentCount,
      Value<int> shareCount,
      Value<bool> likedByMe,
      Value<PostStatus> status,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$PostsTableUpdateCompanionBuilder =
    PostsCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<String> ownerUserId,
      Value<String?> authorName,
      Value<int?> jobId,
      Value<String?> caption,
      Value<String?> beforePhotosJson,
      Value<String?> afterPhotosJson,
      Value<String?> videoJson,
      Value<String?> categoriesJson,
      Value<String?> priceBreakdownJson,
      Value<PriceVisibility> priceVisibility,
      Value<PostAudience> audience,
      Value<String?> neighborhood,
      Value<String?> city,
      Value<String?> state,
      Value<double?> starRating,
      Value<int> likeCount,
      Value<int> commentCount,
      Value<int> shareCount,
      Value<bool> likedByMe,
      Value<PostStatus> status,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$PostsTableReferences
    extends BaseReferences<_$AppDatabase, $PostsTable, Post> {
  $$PostsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $JobsTable _jobIdTable(_$AppDatabase db) =>
      db.jobs.createAlias($_aliasNameGenerator(db.posts.jobId, db.jobs.id));

  $$JobsTableProcessedTableManager? get jobId {
    final $_column = $_itemColumn<int>('job_id');
    if ($_column == null) return null;
    final manager = $$JobsTableTableManager(
      $_db,
      $_db.jobs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_jobIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PostsTableFilterComposer extends Composer<_$AppDatabase, $PostsTable> {
  $$PostsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get beforePhotosJson => $composableBuilder(
    column: $table.beforePhotosJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get afterPhotosJson => $composableBuilder(
    column: $table.afterPhotosJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoJson => $composableBuilder(
    column: $table.videoJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoriesJson => $composableBuilder(
    column: $table.categoriesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priceBreakdownJson => $composableBuilder(
    column: $table.priceBreakdownJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PriceVisibility, PriceVisibility, String>
  get priceVisibility => $composableBuilder(
    column: $table.priceVisibility,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<PostAudience, PostAudience, String>
  get audience => $composableBuilder(
    column: $table.audience,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get neighborhood => $composableBuilder(
    column: $table.neighborhood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get starRating => $composableBuilder(
    column: $table.starRating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get likeCount => $composableBuilder(
    column: $table.likeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get commentCount => $composableBuilder(
    column: $table.commentCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shareCount => $composableBuilder(
    column: $table.shareCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get likedByMe => $composableBuilder(
    column: $table.likedByMe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PostStatus, PostStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$JobsTableFilterComposer get jobId {
    final $$JobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableFilterComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PostsTableOrderingComposer
    extends Composer<_$AppDatabase, $PostsTable> {
  $$PostsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get beforePhotosJson => $composableBuilder(
    column: $table.beforePhotosJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get afterPhotosJson => $composableBuilder(
    column: $table.afterPhotosJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoJson => $composableBuilder(
    column: $table.videoJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoriesJson => $composableBuilder(
    column: $table.categoriesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceBreakdownJson => $composableBuilder(
    column: $table.priceBreakdownJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceVisibility => $composableBuilder(
    column: $table.priceVisibility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audience => $composableBuilder(
    column: $table.audience,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get neighborhood => $composableBuilder(
    column: $table.neighborhood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get starRating => $composableBuilder(
    column: $table.starRating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get likeCount => $composableBuilder(
    column: $table.likeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get commentCount => $composableBuilder(
    column: $table.commentCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shareCount => $composableBuilder(
    column: $table.shareCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get likedByMe => $composableBuilder(
    column: $table.likedByMe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$JobsTableOrderingComposer get jobId {
    final $$JobsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableOrderingComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PostsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PostsTable> {
  $$PostsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get caption =>
      $composableBuilder(column: $table.caption, builder: (column) => column);

  GeneratedColumn<String> get beforePhotosJson => $composableBuilder(
    column: $table.beforePhotosJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get afterPhotosJson => $composableBuilder(
    column: $table.afterPhotosJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get videoJson =>
      $composableBuilder(column: $table.videoJson, builder: (column) => column);

  GeneratedColumn<String> get categoriesJson => $composableBuilder(
    column: $table.categoriesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priceBreakdownJson => $composableBuilder(
    column: $table.priceBreakdownJson,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<PriceVisibility, String>
  get priceVisibility => $composableBuilder(
    column: $table.priceVisibility,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<PostAudience, String> get audience =>
      $composableBuilder(column: $table.audience, builder: (column) => column);

  GeneratedColumn<String> get neighborhood => $composableBuilder(
    column: $table.neighborhood,
    builder: (column) => column,
  );

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<double> get starRating => $composableBuilder(
    column: $table.starRating,
    builder: (column) => column,
  );

  GeneratedColumn<int> get likeCount =>
      $composableBuilder(column: $table.likeCount, builder: (column) => column);

  GeneratedColumn<int> get commentCount => $composableBuilder(
    column: $table.commentCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get shareCount => $composableBuilder(
    column: $table.shareCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get likedByMe =>
      $composableBuilder(column: $table.likedByMe, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PostStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$JobsTableAnnotationComposer get jobId {
    final $$JobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableAnnotationComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PostsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PostsTable,
          Post,
          $$PostsTableFilterComposer,
          $$PostsTableOrderingComposer,
          $$PostsTableAnnotationComposer,
          $$PostsTableCreateCompanionBuilder,
          $$PostsTableUpdateCompanionBuilder,
          (Post, $$PostsTableReferences),
          Post,
          PrefetchHooks Function({bool jobId})
        > {
  $$PostsTableTableManager(_$AppDatabase db, $PostsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PostsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PostsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PostsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<String?> authorName = const Value.absent(),
                Value<int?> jobId = const Value.absent(),
                Value<String?> caption = const Value.absent(),
                Value<String?> beforePhotosJson = const Value.absent(),
                Value<String?> afterPhotosJson = const Value.absent(),
                Value<String?> videoJson = const Value.absent(),
                Value<String?> categoriesJson = const Value.absent(),
                Value<String?> priceBreakdownJson = const Value.absent(),
                Value<PriceVisibility> priceVisibility = const Value.absent(),
                Value<PostAudience> audience = const Value.absent(),
                Value<String?> neighborhood = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> state = const Value.absent(),
                Value<double?> starRating = const Value.absent(),
                Value<int> likeCount = const Value.absent(),
                Value<int> commentCount = const Value.absent(),
                Value<int> shareCount = const Value.absent(),
                Value<bool> likedByMe = const Value.absent(),
                Value<PostStatus> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PostsCompanion(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                authorName: authorName,
                jobId: jobId,
                caption: caption,
                beforePhotosJson: beforePhotosJson,
                afterPhotosJson: afterPhotosJson,
                videoJson: videoJson,
                categoriesJson: categoriesJson,
                priceBreakdownJson: priceBreakdownJson,
                priceVisibility: priceVisibility,
                audience: audience,
                neighborhood: neighborhood,
                city: city,
                state: state,
                starRating: starRating,
                likeCount: likeCount,
                commentCount: commentCount,
                shareCount: shareCount,
                likedByMe: likedByMe,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                required String ownerUserId,
                Value<String?> authorName = const Value.absent(),
                Value<int?> jobId = const Value.absent(),
                Value<String?> caption = const Value.absent(),
                Value<String?> beforePhotosJson = const Value.absent(),
                Value<String?> afterPhotosJson = const Value.absent(),
                Value<String?> videoJson = const Value.absent(),
                Value<String?> categoriesJson = const Value.absent(),
                Value<String?> priceBreakdownJson = const Value.absent(),
                Value<PriceVisibility> priceVisibility = const Value.absent(),
                Value<PostAudience> audience = const Value.absent(),
                Value<String?> neighborhood = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> state = const Value.absent(),
                Value<double?> starRating = const Value.absent(),
                Value<int> likeCount = const Value.absent(),
                Value<int> commentCount = const Value.absent(),
                Value<int> shareCount = const Value.absent(),
                Value<bool> likedByMe = const Value.absent(),
                Value<PostStatus> status = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => PostsCompanion.insert(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                authorName: authorName,
                jobId: jobId,
                caption: caption,
                beforePhotosJson: beforePhotosJson,
                afterPhotosJson: afterPhotosJson,
                videoJson: videoJson,
                categoriesJson: categoriesJson,
                priceBreakdownJson: priceBreakdownJson,
                priceVisibility: priceVisibility,
                audience: audience,
                neighborhood: neighborhood,
                city: city,
                state: state,
                starRating: starRating,
                likeCount: likeCount,
                commentCount: commentCount,
                shareCount: shareCount,
                likedByMe: likedByMe,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$PostsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({jobId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (jobId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.jobId,
                                referencedTable: $$PostsTableReferences
                                    ._jobIdTable(db),
                                referencedColumn: $$PostsTableReferences
                                    ._jobIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PostsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PostsTable,
      Post,
      $$PostsTableFilterComposer,
      $$PostsTableOrderingComposer,
      $$PostsTableAnnotationComposer,
      $$PostsTableCreateCompanionBuilder,
      $$PostsTableUpdateCompanionBuilder,
      (Post, $$PostsTableReferences),
      Post,
      PrefetchHooks Function({bool jobId})
    >;
typedef $$CommentsTableCreateCompanionBuilder =
    CommentsCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      required String postRemoteId,
      required String ownerUserId,
      required String authorName,
      required String body,
      Value<String?> parentCommentRemoteId,
      Value<bool> pending,
      required DateTime createdAt,
    });
typedef $$CommentsTableUpdateCompanionBuilder =
    CommentsCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<String> postRemoteId,
      Value<String> ownerUserId,
      Value<String> authorName,
      Value<String> body,
      Value<String?> parentCommentRemoteId,
      Value<bool> pending,
      Value<DateTime> createdAt,
    });

class $$CommentsTableFilterComposer
    extends Composer<_$AppDatabase, $CommentsTable> {
  $$CommentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get postRemoteId => $composableBuilder(
    column: $table.postRemoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentCommentRemoteId => $composableBuilder(
    column: $table.parentCommentRemoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pending => $composableBuilder(
    column: $table.pending,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CommentsTableOrderingComposer
    extends Composer<_$AppDatabase, $CommentsTable> {
  $$CommentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get postRemoteId => $composableBuilder(
    column: $table.postRemoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentCommentRemoteId => $composableBuilder(
    column: $table.parentCommentRemoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pending => $composableBuilder(
    column: $table.pending,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CommentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CommentsTable> {
  $$CommentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get postRemoteId => $composableBuilder(
    column: $table.postRemoteId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get parentCommentRemoteId => $composableBuilder(
    column: $table.parentCommentRemoteId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pending =>
      $composableBuilder(column: $table.pending, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CommentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CommentsTable,
          Comment,
          $$CommentsTableFilterComposer,
          $$CommentsTableOrderingComposer,
          $$CommentsTableAnnotationComposer,
          $$CommentsTableCreateCompanionBuilder,
          $$CommentsTableUpdateCompanionBuilder,
          (Comment, BaseReferences<_$AppDatabase, $CommentsTable, Comment>),
          Comment,
          PrefetchHooks Function()
        > {
  $$CommentsTableTableManager(_$AppDatabase db, $CommentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String> postRemoteId = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<String> authorName = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> parentCommentRemoteId = const Value.absent(),
                Value<bool> pending = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CommentsCompanion(
                id: id,
                remoteId: remoteId,
                postRemoteId: postRemoteId,
                ownerUserId: ownerUserId,
                authorName: authorName,
                body: body,
                parentCommentRemoteId: parentCommentRemoteId,
                pending: pending,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                required String postRemoteId,
                required String ownerUserId,
                required String authorName,
                required String body,
                Value<String?> parentCommentRemoteId = const Value.absent(),
                Value<bool> pending = const Value.absent(),
                required DateTime createdAt,
              }) => CommentsCompanion.insert(
                id: id,
                remoteId: remoteId,
                postRemoteId: postRemoteId,
                ownerUserId: ownerUserId,
                authorName: authorName,
                body: body,
                parentCommentRemoteId: parentCommentRemoteId,
                pending: pending,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CommentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CommentsTable,
      Comment,
      $$CommentsTableFilterComposer,
      $$CommentsTableOrderingComposer,
      $$CommentsTableAnnotationComposer,
      $$CommentsTableCreateCompanionBuilder,
      $$CommentsTableUpdateCompanionBuilder,
      (Comment, BaseReferences<_$AppDatabase, $CommentsTable, Comment>),
      Comment,
      PrefetchHooks Function()
    >;
typedef $$MagicLinksTableCreateCompanionBuilder =
    MagicLinksCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<int?> customerId,
      required String ownerUserId,
      required String token,
      Value<String?> note,
      required DateTime expiresAt,
      required DateTime createdAt,
    });
typedef $$MagicLinksTableUpdateCompanionBuilder =
    MagicLinksCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<int?> customerId,
      Value<String> ownerUserId,
      Value<String> token,
      Value<String?> note,
      Value<DateTime> expiresAt,
      Value<DateTime> createdAt,
    });

final class $$MagicLinksTableReferences
    extends BaseReferences<_$AppDatabase, $MagicLinksTable, MagicLink> {
  $$MagicLinksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CustomersTable _customerIdTable(_$AppDatabase db) =>
      db.customers.createAlias(
        $_aliasNameGenerator(db.magicLinks.customerId, db.customers.id),
      );

  $$CustomersTableProcessedTableManager? get customerId {
    final $_column = $_itemColumn<int>('customer_id');
    if ($_column == null) return null;
    final manager = $$CustomersTableTableManager(
      $_db,
      $_db.customers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MagicLinksTableFilterComposer
    extends Composer<_$AppDatabase, $MagicLinksTable> {
  $$MagicLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CustomersTableFilterComposer get customerId {
    final $$CustomersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableFilterComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MagicLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $MagicLinksTable> {
  $$MagicLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CustomersTableOrderingComposer get customerId {
    final $$CustomersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableOrderingComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MagicLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $MagicLinksTable> {
  $$MagicLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CustomersTableAnnotationComposer get customerId {
    final $$CustomersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableAnnotationComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MagicLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MagicLinksTable,
          MagicLink,
          $$MagicLinksTableFilterComposer,
          $$MagicLinksTableOrderingComposer,
          $$MagicLinksTableAnnotationComposer,
          $$MagicLinksTableCreateCompanionBuilder,
          $$MagicLinksTableUpdateCompanionBuilder,
          (MagicLink, $$MagicLinksTableReferences),
          MagicLink,
          PrefetchHooks Function({bool customerId})
        > {
  $$MagicLinksTableTableManager(_$AppDatabase db, $MagicLinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MagicLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MagicLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MagicLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<int?> customerId = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<String> token = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> expiresAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MagicLinksCompanion(
                id: id,
                remoteId: remoteId,
                customerId: customerId,
                ownerUserId: ownerUserId,
                token: token,
                note: note,
                expiresAt: expiresAt,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<int?> customerId = const Value.absent(),
                required String ownerUserId,
                required String token,
                Value<String?> note = const Value.absent(),
                required DateTime expiresAt,
                required DateTime createdAt,
              }) => MagicLinksCompanion.insert(
                id: id,
                remoteId: remoteId,
                customerId: customerId,
                ownerUserId: ownerUserId,
                token: token,
                note: note,
                expiresAt: expiresAt,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MagicLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({customerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (customerId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.customerId,
                                referencedTable: $$MagicLinksTableReferences
                                    ._customerIdTable(db),
                                referencedColumn: $$MagicLinksTableReferences
                                    ._customerIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MagicLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MagicLinksTable,
      MagicLink,
      $$MagicLinksTableFilterComposer,
      $$MagicLinksTableOrderingComposer,
      $$MagicLinksTableAnnotationComposer,
      $$MagicLinksTableCreateCompanionBuilder,
      $$MagicLinksTableUpdateCompanionBuilder,
      (MagicLink, $$MagicLinksTableReferences),
      MagicLink,
      PrefetchHooks Function({bool customerId})
    >;
typedef $$ContractorAvailabilityTableCreateCompanionBuilder =
    ContractorAvailabilityCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      required String ownerUserId,
      Value<String> workDaysJson,
      Value<String> slotsJson,
      Value<String?> vacationDaysJson,
      Value<String?> busySlotsJson,
      Value<bool> isActive,
      required DateTime updatedAt,
    });
typedef $$ContractorAvailabilityTableUpdateCompanionBuilder =
    ContractorAvailabilityCompanion Function({
      Value<int> id,
      Value<String?> remoteId,
      Value<String> ownerUserId,
      Value<String> workDaysJson,
      Value<String> slotsJson,
      Value<String?> vacationDaysJson,
      Value<String?> busySlotsJson,
      Value<bool> isActive,
      Value<DateTime> updatedAt,
    });

class $$ContractorAvailabilityTableFilterComposer
    extends Composer<_$AppDatabase, $ContractorAvailabilityTable> {
  $$ContractorAvailabilityTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workDaysJson => $composableBuilder(
    column: $table.workDaysJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slotsJson => $composableBuilder(
    column: $table.slotsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vacationDaysJson => $composableBuilder(
    column: $table.vacationDaysJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get busySlotsJson => $composableBuilder(
    column: $table.busySlotsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContractorAvailabilityTableOrderingComposer
    extends Composer<_$AppDatabase, $ContractorAvailabilityTable> {
  $$ContractorAvailabilityTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workDaysJson => $composableBuilder(
    column: $table.workDaysJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slotsJson => $composableBuilder(
    column: $table.slotsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vacationDaysJson => $composableBuilder(
    column: $table.vacationDaysJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get busySlotsJson => $composableBuilder(
    column: $table.busySlotsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContractorAvailabilityTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContractorAvailabilityTable> {
  $$ContractorAvailabilityTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get workDaysJson => $composableBuilder(
    column: $table.workDaysJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slotsJson =>
      $composableBuilder(column: $table.slotsJson, builder: (column) => column);

  GeneratedColumn<String> get vacationDaysJson => $composableBuilder(
    column: $table.vacationDaysJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get busySlotsJson => $composableBuilder(
    column: $table.busySlotsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ContractorAvailabilityTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContractorAvailabilityTable,
          ContractorAvailabilityData,
          $$ContractorAvailabilityTableFilterComposer,
          $$ContractorAvailabilityTableOrderingComposer,
          $$ContractorAvailabilityTableAnnotationComposer,
          $$ContractorAvailabilityTableCreateCompanionBuilder,
          $$ContractorAvailabilityTableUpdateCompanionBuilder,
          (
            ContractorAvailabilityData,
            BaseReferences<
              _$AppDatabase,
              $ContractorAvailabilityTable,
              ContractorAvailabilityData
            >,
          ),
          ContractorAvailabilityData,
          PrefetchHooks Function()
        > {
  $$ContractorAvailabilityTableTableManager(
    _$AppDatabase db,
    $ContractorAvailabilityTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContractorAvailabilityTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ContractorAvailabilityTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ContractorAvailabilityTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<String> workDaysJson = const Value.absent(),
                Value<String> slotsJson = const Value.absent(),
                Value<String?> vacationDaysJson = const Value.absent(),
                Value<String?> busySlotsJson = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ContractorAvailabilityCompanion(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                workDaysJson: workDaysJson,
                slotsJson: slotsJson,
                vacationDaysJson: vacationDaysJson,
                busySlotsJson: busySlotsJson,
                isActive: isActive,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                required String ownerUserId,
                Value<String> workDaysJson = const Value.absent(),
                Value<String> slotsJson = const Value.absent(),
                Value<String?> vacationDaysJson = const Value.absent(),
                Value<String?> busySlotsJson = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required DateTime updatedAt,
              }) => ContractorAvailabilityCompanion.insert(
                id: id,
                remoteId: remoteId,
                ownerUserId: ownerUserId,
                workDaysJson: workDaysJson,
                slotsJson: slotsJson,
                vacationDaysJson: vacationDaysJson,
                busySlotsJson: busySlotsJson,
                isActive: isActive,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContractorAvailabilityTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContractorAvailabilityTable,
      ContractorAvailabilityData,
      $$ContractorAvailabilityTableFilterComposer,
      $$ContractorAvailabilityTableOrderingComposer,
      $$ContractorAvailabilityTableAnnotationComposer,
      $$ContractorAvailabilityTableCreateCompanionBuilder,
      $$ContractorAvailabilityTableUpdateCompanionBuilder,
      (
        ContractorAvailabilityData,
        BaseReferences<
          _$AppDatabase,
          $ContractorAvailabilityTable,
          ContractorAvailabilityData
        >,
      ),
      ContractorAvailabilityData,
      PrefetchHooks Function()
    >;
typedef $$OutboxEntriesTableCreateCompanionBuilder =
    OutboxEntriesCompanion Function({
      Value<int> id,
      required String idempotencyKey,
      required String operation,
      required String payloadJson,
      Value<int> attempts,
      Value<DateTime?> lastAttemptAt,
      Value<String?> lastError,
      Value<OutboxStatus> status,
      required DateTime createdAt,
    });
typedef $$OutboxEntriesTableUpdateCompanionBuilder =
    OutboxEntriesCompanion Function({
      Value<int> id,
      Value<String> idempotencyKey,
      Value<String> operation,
      Value<String> payloadJson,
      Value<int> attempts,
      Value<DateTime?> lastAttemptAt,
      Value<String?> lastError,
      Value<OutboxStatus> status,
      Value<DateTime> createdAt,
    });

class $$OutboxEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OutboxStatus, OutboxStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OutboxStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OutboxEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxEntriesTable,
          OutboxEntry,
          $$OutboxEntriesTableFilterComposer,
          $$OutboxEntriesTableOrderingComposer,
          $$OutboxEntriesTableAnnotationComposer,
          $$OutboxEntriesTableCreateCompanionBuilder,
          $$OutboxEntriesTableUpdateCompanionBuilder,
          (
            OutboxEntry,
            BaseReferences<_$AppDatabase, $OutboxEntriesTable, OutboxEntry>,
          ),
          OutboxEntry,
          PrefetchHooks Function()
        > {
  $$OutboxEntriesTableTableManager(_$AppDatabase db, $OutboxEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<OutboxStatus> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => OutboxEntriesCompanion(
                id: id,
                idempotencyKey: idempotencyKey,
                operation: operation,
                payloadJson: payloadJson,
                attempts: attempts,
                lastAttemptAt: lastAttemptAt,
                lastError: lastError,
                status: status,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String idempotencyKey,
                required String operation,
                required String payloadJson,
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<OutboxStatus> status = const Value.absent(),
                required DateTime createdAt,
              }) => OutboxEntriesCompanion.insert(
                id: id,
                idempotencyKey: idempotencyKey,
                operation: operation,
                payloadJson: payloadJson,
                attempts: attempts,
                lastAttemptAt: lastAttemptAt,
                lastError: lastError,
                status: status,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxEntriesTable,
      OutboxEntry,
      $$OutboxEntriesTableFilterComposer,
      $$OutboxEntriesTableOrderingComposer,
      $$OutboxEntriesTableAnnotationComposer,
      $$OutboxEntriesTableCreateCompanionBuilder,
      $$OutboxEntriesTableUpdateCompanionBuilder,
      (
        OutboxEntry,
        BaseReferences<_$AppDatabase, $OutboxEntriesTable, OutboxEntry>,
      ),
      OutboxEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$JobsTableTableManager get jobs => $$JobsTableTableManager(_db, _db.jobs);
  $$ChatThreadsTableTableManager get chatThreads =>
      $$ChatThreadsTableTableManager(_db, _db.chatThreads);
  $$ChatMessagesTableTableManager get chatMessages =>
      $$ChatMessagesTableTableManager(_db, _db.chatMessages);
  $$EstimatesTableTableManager get estimates =>
      $$EstimatesTableTableManager(_db, _db.estimates);
  $$AppointmentsTableTableManager get appointments =>
      $$AppointmentsTableTableManager(_db, _db.appointments);
  $$InvoicesTableTableManager get invoices =>
      $$InvoicesTableTableManager(_db, _db.invoices);
  $$ReceiptsTableTableManager get receipts =>
      $$ReceiptsTableTableManager(_db, _db.receipts);
  $$MileageLogsTableTableManager get mileageLogs =>
      $$MileageLogsTableTableManager(_db, _db.mileageLogs);
  $$PostsTableTableManager get posts =>
      $$PostsTableTableManager(_db, _db.posts);
  $$CommentsTableTableManager get comments =>
      $$CommentsTableTableManager(_db, _db.comments);
  $$MagicLinksTableTableManager get magicLinks =>
      $$MagicLinksTableTableManager(_db, _db.magicLinks);
  $$ContractorAvailabilityTableTableManager get contractorAvailability =>
      $$ContractorAvailabilityTableTableManager(
        _db,
        _db.contractorAvailability,
      );
  $$OutboxEntriesTableTableManager get outboxEntries =>
      $$OutboxEntriesTableTableManager(_db, _db.outboxEntries);
}
