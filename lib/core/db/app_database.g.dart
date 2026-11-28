// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _emailAddressMeta = const VerificationMeta(
    'emailAddress',
  );
  @override
  late final GeneratedColumn<String> emailAddress = GeneratedColumn<String>(
    'email_address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imapHostMeta = const VerificationMeta(
    'imapHost',
  );
  @override
  late final GeneratedColumn<String> imapHost = GeneratedColumn<String>(
    'imap_host',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imapPortMeta = const VerificationMeta(
    'imapPort',
  );
  @override
  late final GeneratedColumn<int> imapPort = GeneratedColumn<int>(
    'imap_port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _smtpHostMeta = const VerificationMeta(
    'smtpHost',
  );
  @override
  late final GeneratedColumn<String> smtpHost = GeneratedColumn<String>(
    'smtp_host',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _smtpPortMeta = const VerificationMeta(
    'smtpPort',
  );
  @override
  late final GeneratedColumn<int> smtpPort = GeneratedColumn<int>(
    'smtp_port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secureStorageKeyRefMeta =
      const VerificationMeta('secureStorageKeyRef');
  @override
  late final GeneratedColumn<String> secureStorageKeyRef =
      GeneratedColumn<String>(
        'secure_storage_key_ref',
        aliasedName,
        false,
        type: DriftSqlType.string,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    emailAddress,
    imapHost,
    imapPort,
    smtpHost,
    smtpPort,
    secureStorageKeyRef,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('email_address')) {
      context.handle(
        _emailAddressMeta,
        emailAddress.isAcceptableOrUnknown(
          data['email_address']!,
          _emailAddressMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_emailAddressMeta);
    }
    if (data.containsKey('imap_host')) {
      context.handle(
        _imapHostMeta,
        imapHost.isAcceptableOrUnknown(data['imap_host']!, _imapHostMeta),
      );
    } else if (isInserting) {
      context.missing(_imapHostMeta);
    }
    if (data.containsKey('imap_port')) {
      context.handle(
        _imapPortMeta,
        imapPort.isAcceptableOrUnknown(data['imap_port']!, _imapPortMeta),
      );
    } else if (isInserting) {
      context.missing(_imapPortMeta);
    }
    if (data.containsKey('smtp_host')) {
      context.handle(
        _smtpHostMeta,
        smtpHost.isAcceptableOrUnknown(data['smtp_host']!, _smtpHostMeta),
      );
    } else if (isInserting) {
      context.missing(_smtpHostMeta);
    }
    if (data.containsKey('smtp_port')) {
      context.handle(
        _smtpPortMeta,
        smtpPort.isAcceptableOrUnknown(data['smtp_port']!, _smtpPortMeta),
      );
    } else if (isInserting) {
      context.missing(_smtpPortMeta);
    }
    if (data.containsKey('secure_storage_key_ref')) {
      context.handle(
        _secureStorageKeyRefMeta,
        secureStorageKeyRef.isAcceptableOrUnknown(
          data['secure_storage_key_ref']!,
          _secureStorageKeyRefMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_secureStorageKeyRefMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      emailAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email_address'],
      )!,
      imapHost: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}imap_host'],
      )!,
      imapPort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}imap_port'],
      )!,
      smtpHost: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}smtp_host'],
      )!,
      smtpPort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}smtp_port'],
      )!,
      secureStorageKeyRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secure_storage_key_ref'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final int id;
  final String emailAddress;
  final String imapHost;
  final int imapPort;
  final String smtpHost;
  final int smtpPort;
  final String secureStorageKeyRef;
  final DateTime createdAt;
  const Account({
    required this.id,
    required this.emailAddress,
    required this.imapHost,
    required this.imapPort,
    required this.smtpHost,
    required this.smtpPort,
    required this.secureStorageKeyRef,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['email_address'] = Variable<String>(emailAddress);
    map['imap_host'] = Variable<String>(imapHost);
    map['imap_port'] = Variable<int>(imapPort);
    map['smtp_host'] = Variable<String>(smtpHost);
    map['smtp_port'] = Variable<int>(smtpPort);
    map['secure_storage_key_ref'] = Variable<String>(secureStorageKeyRef);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      emailAddress: Value(emailAddress),
      imapHost: Value(imapHost),
      imapPort: Value(imapPort),
      smtpHost: Value(smtpHost),
      smtpPort: Value(smtpPort),
      secureStorageKeyRef: Value(secureStorageKeyRef),
      createdAt: Value(createdAt),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<int>(json['id']),
      emailAddress: serializer.fromJson<String>(json['emailAddress']),
      imapHost: serializer.fromJson<String>(json['imapHost']),
      imapPort: serializer.fromJson<int>(json['imapPort']),
      smtpHost: serializer.fromJson<String>(json['smtpHost']),
      smtpPort: serializer.fromJson<int>(json['smtpPort']),
      secureStorageKeyRef: serializer.fromJson<String>(
        json['secureStorageKeyRef'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'emailAddress': serializer.toJson<String>(emailAddress),
      'imapHost': serializer.toJson<String>(imapHost),
      'imapPort': serializer.toJson<int>(imapPort),
      'smtpHost': serializer.toJson<String>(smtpHost),
      'smtpPort': serializer.toJson<int>(smtpPort),
      'secureStorageKeyRef': serializer.toJson<String>(secureStorageKeyRef),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Account copyWith({
    int? id,
    String? emailAddress,
    String? imapHost,
    int? imapPort,
    String? smtpHost,
    int? smtpPort,
    String? secureStorageKeyRef,
    DateTime? createdAt,
  }) => Account(
    id: id ?? this.id,
    emailAddress: emailAddress ?? this.emailAddress,
    imapHost: imapHost ?? this.imapHost,
    imapPort: imapPort ?? this.imapPort,
    smtpHost: smtpHost ?? this.smtpHost,
    smtpPort: smtpPort ?? this.smtpPort,
    secureStorageKeyRef: secureStorageKeyRef ?? this.secureStorageKeyRef,
    createdAt: createdAt ?? this.createdAt,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      emailAddress: data.emailAddress.present
          ? data.emailAddress.value
          : this.emailAddress,
      imapHost: data.imapHost.present ? data.imapHost.value : this.imapHost,
      imapPort: data.imapPort.present ? data.imapPort.value : this.imapPort,
      smtpHost: data.smtpHost.present ? data.smtpHost.value : this.smtpHost,
      smtpPort: data.smtpPort.present ? data.smtpPort.value : this.smtpPort,
      secureStorageKeyRef: data.secureStorageKeyRef.present
          ? data.secureStorageKeyRef.value
          : this.secureStorageKeyRef,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('emailAddress: $emailAddress, ')
          ..write('imapHost: $imapHost, ')
          ..write('imapPort: $imapPort, ')
          ..write('smtpHost: $smtpHost, ')
          ..write('smtpPort: $smtpPort, ')
          ..write('secureStorageKeyRef: $secureStorageKeyRef, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    emailAddress,
    imapHost,
    imapPort,
    smtpHost,
    smtpPort,
    secureStorageKeyRef,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.emailAddress == this.emailAddress &&
          other.imapHost == this.imapHost &&
          other.imapPort == this.imapPort &&
          other.smtpHost == this.smtpHost &&
          other.smtpPort == this.smtpPort &&
          other.secureStorageKeyRef == this.secureStorageKeyRef &&
          other.createdAt == this.createdAt);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<int> id;
  final Value<String> emailAddress;
  final Value<String> imapHost;
  final Value<int> imapPort;
  final Value<String> smtpHost;
  final Value<int> smtpPort;
  final Value<String> secureStorageKeyRef;
  final Value<DateTime> createdAt;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.emailAddress = const Value.absent(),
    this.imapHost = const Value.absent(),
    this.imapPort = const Value.absent(),
    this.smtpHost = const Value.absent(),
    this.smtpPort = const Value.absent(),
    this.secureStorageKeyRef = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AccountsCompanion.insert({
    this.id = const Value.absent(),
    required String emailAddress,
    required String imapHost,
    required int imapPort,
    required String smtpHost,
    required int smtpPort,
    required String secureStorageKeyRef,
    this.createdAt = const Value.absent(),
  }) : emailAddress = Value(emailAddress),
       imapHost = Value(imapHost),
       imapPort = Value(imapPort),
       smtpHost = Value(smtpHost),
       smtpPort = Value(smtpPort),
       secureStorageKeyRef = Value(secureStorageKeyRef);
  static Insertable<Account> custom({
    Expression<int>? id,
    Expression<String>? emailAddress,
    Expression<String>? imapHost,
    Expression<int>? imapPort,
    Expression<String>? smtpHost,
    Expression<int>? smtpPort,
    Expression<String>? secureStorageKeyRef,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (emailAddress != null) 'email_address': emailAddress,
      if (imapHost != null) 'imap_host': imapHost,
      if (imapPort != null) 'imap_port': imapPort,
      if (smtpHost != null) 'smtp_host': smtpHost,
      if (smtpPort != null) 'smtp_port': smtpPort,
      if (secureStorageKeyRef != null)
        'secure_storage_key_ref': secureStorageKeyRef,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AccountsCompanion copyWith({
    Value<int>? id,
    Value<String>? emailAddress,
    Value<String>? imapHost,
    Value<int>? imapPort,
    Value<String>? smtpHost,
    Value<int>? smtpPort,
    Value<String>? secureStorageKeyRef,
    Value<DateTime>? createdAt,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      emailAddress: emailAddress ?? this.emailAddress,
      imapHost: imapHost ?? this.imapHost,
      imapPort: imapPort ?? this.imapPort,
      smtpHost: smtpHost ?? this.smtpHost,
      smtpPort: smtpPort ?? this.smtpPort,
      secureStorageKeyRef: secureStorageKeyRef ?? this.secureStorageKeyRef,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (emailAddress.present) {
      map['email_address'] = Variable<String>(emailAddress.value);
    }
    if (imapHost.present) {
      map['imap_host'] = Variable<String>(imapHost.value);
    }
    if (imapPort.present) {
      map['imap_port'] = Variable<int>(imapPort.value);
    }
    if (smtpHost.present) {
      map['smtp_host'] = Variable<String>(smtpHost.value);
    }
    if (smtpPort.present) {
      map['smtp_port'] = Variable<int>(smtpPort.value);
    }
    if (secureStorageKeyRef.present) {
      map['secure_storage_key_ref'] = Variable<String>(
        secureStorageKeyRef.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('emailAddress: $emailAddress, ')
          ..write('imapHost: $imapHost, ')
          ..write('imapPort: $imapPort, ')
          ..write('smtpHost: $smtpHost, ')
          ..write('smtpPort: $smtpPort, ')
          ..write('secureStorageKeyRef: $secureStorageKeyRef, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MessagesTable extends Messages with TableInfo<$MessagesTable, Message> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id)',
    ),
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<int> uid = GeneratedColumn<int>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folderMeta = const VerificationMeta('folder');
  @override
  late final GeneratedColumn<String> folder = GeneratedColumn<String>(
    'folder',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromAddressMeta = const VerificationMeta(
    'fromAddress',
  );
  @override
  late final GeneratedColumn<String> fromAddress = GeneratedColumn<String>(
    'from_address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromNameMeta = const VerificationMeta(
    'fromName',
  );
  @override
  late final GeneratedColumn<String> fromName = GeneratedColumn<String>(
    'from_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snippetMeta = const VerificationMeta(
    'snippet',
  );
  @override
  late final GeneratedColumn<String> snippet = GeneratedColumn<String>(
    'snippet',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'received_at',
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
  static const VerificationMeta _categoryConfidenceMeta =
      const VerificationMeta('categoryConfidence');
  @override
  late final GeneratedColumn<double> categoryConfidence =
      GeneratedColumn<double>(
        'category_confidence',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _llmModelUsedMeta = const VerificationMeta(
    'llmModelUsed',
  );
  @override
  late final GeneratedColumn<String> llmModelUsed = GeneratedColumn<String>(
    'llm_model_used',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
    'is_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    uid,
    folder,
    subject,
    fromAddress,
    fromName,
    snippet,
    receivedAt,
    category,
    categoryConfidence,
    llmModelUsed,
    isRead,
    isArchived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Message> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('folder')) {
      context.handle(
        _folderMeta,
        folder.isAcceptableOrUnknown(data['folder']!, _folderMeta),
      );
    } else if (isInserting) {
      context.missing(_folderMeta);
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('from_address')) {
      context.handle(
        _fromAddressMeta,
        fromAddress.isAcceptableOrUnknown(
          data['from_address']!,
          _fromAddressMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fromAddressMeta);
    }
    if (data.containsKey('from_name')) {
      context.handle(
        _fromNameMeta,
        fromName.isAcceptableOrUnknown(data['from_name']!, _fromNameMeta),
      );
    }
    if (data.containsKey('snippet')) {
      context.handle(
        _snippetMeta,
        snippet.isAcceptableOrUnknown(data['snippet']!, _snippetMeta),
      );
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('category_confidence')) {
      context.handle(
        _categoryConfidenceMeta,
        categoryConfidence.isAcceptableOrUnknown(
          data['category_confidence']!,
          _categoryConfidenceMeta,
        ),
      );
    }
    if (data.containsKey('llm_model_used')) {
      context.handle(
        _llmModelUsedMeta,
        llmModelUsed.isAcceptableOrUnknown(
          data['llm_model_used']!,
          _llmModelUsedMeta,
        ),
      );
    }
    if (data.containsKey('is_read')) {
      context.handle(
        _isReadMeta,
        isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Message map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Message(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uid'],
      )!,
      folder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder'],
      )!,
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
      fromAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_address'],
      )!,
      fromName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_name'],
      ),
      snippet: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snippet'],
      ),
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}received_at'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      categoryConfidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}category_confidence'],
      ),
      llmModelUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}llm_model_used'],
      ),
      isRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_read'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
    );
  }

  @override
  $MessagesTable createAlias(String alias) {
    return $MessagesTable(attachedDatabase, alias);
  }
}

class Message extends DataClass implements Insertable<Message> {
  final int id;
  final int accountId;
  final int uid;
  final String folder;
  final String subject;
  final String fromAddress;
  final String? fromName;
  final String? snippet;
  final DateTime receivedAt;
  final String? category;
  final double? categoryConfidence;
  final String? llmModelUsed;
  final bool isRead;
  final bool isArchived;
  const Message({
    required this.id,
    required this.accountId,
    required this.uid,
    required this.folder,
    required this.subject,
    required this.fromAddress,
    this.fromName,
    this.snippet,
    required this.receivedAt,
    this.category,
    this.categoryConfidence,
    this.llmModelUsed,
    required this.isRead,
    required this.isArchived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['account_id'] = Variable<int>(accountId);
    map['uid'] = Variable<int>(uid);
    map['folder'] = Variable<String>(folder);
    map['subject'] = Variable<String>(subject);
    map['from_address'] = Variable<String>(fromAddress);
    if (!nullToAbsent || fromName != null) {
      map['from_name'] = Variable<String>(fromName);
    }
    if (!nullToAbsent || snippet != null) {
      map['snippet'] = Variable<String>(snippet);
    }
    map['received_at'] = Variable<DateTime>(receivedAt);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    if (!nullToAbsent || categoryConfidence != null) {
      map['category_confidence'] = Variable<double>(categoryConfidence);
    }
    if (!nullToAbsent || llmModelUsed != null) {
      map['llm_model_used'] = Variable<String>(llmModelUsed);
    }
    map['is_read'] = Variable<bool>(isRead);
    map['is_archived'] = Variable<bool>(isArchived);
    return map;
  }

  MessagesCompanion toCompanion(bool nullToAbsent) {
    return MessagesCompanion(
      id: Value(id),
      accountId: Value(accountId),
      uid: Value(uid),
      folder: Value(folder),
      subject: Value(subject),
      fromAddress: Value(fromAddress),
      fromName: fromName == null && nullToAbsent
          ? const Value.absent()
          : Value(fromName),
      snippet: snippet == null && nullToAbsent
          ? const Value.absent()
          : Value(snippet),
      receivedAt: Value(receivedAt),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      categoryConfidence: categoryConfidence == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryConfidence),
      llmModelUsed: llmModelUsed == null && nullToAbsent
          ? const Value.absent()
          : Value(llmModelUsed),
      isRead: Value(isRead),
      isArchived: Value(isArchived),
    );
  }

  factory Message.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Message(
      id: serializer.fromJson<int>(json['id']),
      accountId: serializer.fromJson<int>(json['accountId']),
      uid: serializer.fromJson<int>(json['uid']),
      folder: serializer.fromJson<String>(json['folder']),
      subject: serializer.fromJson<String>(json['subject']),
      fromAddress: serializer.fromJson<String>(json['fromAddress']),
      fromName: serializer.fromJson<String?>(json['fromName']),
      snippet: serializer.fromJson<String?>(json['snippet']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
      category: serializer.fromJson<String?>(json['category']),
      categoryConfidence: serializer.fromJson<double?>(
        json['categoryConfidence'],
      ),
      llmModelUsed: serializer.fromJson<String?>(json['llmModelUsed']),
      isRead: serializer.fromJson<bool>(json['isRead']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'accountId': serializer.toJson<int>(accountId),
      'uid': serializer.toJson<int>(uid),
      'folder': serializer.toJson<String>(folder),
      'subject': serializer.toJson<String>(subject),
      'fromAddress': serializer.toJson<String>(fromAddress),
      'fromName': serializer.toJson<String?>(fromName),
      'snippet': serializer.toJson<String?>(snippet),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
      'category': serializer.toJson<String?>(category),
      'categoryConfidence': serializer.toJson<double?>(categoryConfidence),
      'llmModelUsed': serializer.toJson<String?>(llmModelUsed),
      'isRead': serializer.toJson<bool>(isRead),
      'isArchived': serializer.toJson<bool>(isArchived),
    };
  }

  Message copyWith({
    int? id,
    int? accountId,
    int? uid,
    String? folder,
    String? subject,
    String? fromAddress,
    Value<String?> fromName = const Value.absent(),
    Value<String?> snippet = const Value.absent(),
    DateTime? receivedAt,
    Value<String?> category = const Value.absent(),
    Value<double?> categoryConfidence = const Value.absent(),
    Value<String?> llmModelUsed = const Value.absent(),
    bool? isRead,
    bool? isArchived,
  }) => Message(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    uid: uid ?? this.uid,
    folder: folder ?? this.folder,
    subject: subject ?? this.subject,
    fromAddress: fromAddress ?? this.fromAddress,
    fromName: fromName.present ? fromName.value : this.fromName,
    snippet: snippet.present ? snippet.value : this.snippet,
    receivedAt: receivedAt ?? this.receivedAt,
    category: category.present ? category.value : this.category,
    categoryConfidence: categoryConfidence.present
        ? categoryConfidence.value
        : this.categoryConfidence,
    llmModelUsed: llmModelUsed.present ? llmModelUsed.value : this.llmModelUsed,
    isRead: isRead ?? this.isRead,
    isArchived: isArchived ?? this.isArchived,
  );
  Message copyWithCompanion(MessagesCompanion data) {
    return Message(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      uid: data.uid.present ? data.uid.value : this.uid,
      folder: data.folder.present ? data.folder.value : this.folder,
      subject: data.subject.present ? data.subject.value : this.subject,
      fromAddress: data.fromAddress.present
          ? data.fromAddress.value
          : this.fromAddress,
      fromName: data.fromName.present ? data.fromName.value : this.fromName,
      snippet: data.snippet.present ? data.snippet.value : this.snippet,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      category: data.category.present ? data.category.value : this.category,
      categoryConfidence: data.categoryConfidence.present
          ? data.categoryConfidence.value
          : this.categoryConfidence,
      llmModelUsed: data.llmModelUsed.present
          ? data.llmModelUsed.value
          : this.llmModelUsed,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Message(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('uid: $uid, ')
          ..write('folder: $folder, ')
          ..write('subject: $subject, ')
          ..write('fromAddress: $fromAddress, ')
          ..write('fromName: $fromName, ')
          ..write('snippet: $snippet, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('category: $category, ')
          ..write('categoryConfidence: $categoryConfidence, ')
          ..write('llmModelUsed: $llmModelUsed, ')
          ..write('isRead: $isRead, ')
          ..write('isArchived: $isArchived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    uid,
    folder,
    subject,
    fromAddress,
    fromName,
    snippet,
    receivedAt,
    category,
    categoryConfidence,
    llmModelUsed,
    isRead,
    isArchived,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Message &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.uid == this.uid &&
          other.folder == this.folder &&
          other.subject == this.subject &&
          other.fromAddress == this.fromAddress &&
          other.fromName == this.fromName &&
          other.snippet == this.snippet &&
          other.receivedAt == this.receivedAt &&
          other.category == this.category &&
          other.categoryConfidence == this.categoryConfidence &&
          other.llmModelUsed == this.llmModelUsed &&
          other.isRead == this.isRead &&
          other.isArchived == this.isArchived);
}

class MessagesCompanion extends UpdateCompanion<Message> {
  final Value<int> id;
  final Value<int> accountId;
  final Value<int> uid;
  final Value<String> folder;
  final Value<String> subject;
  final Value<String> fromAddress;
  final Value<String?> fromName;
  final Value<String?> snippet;
  final Value<DateTime> receivedAt;
  final Value<String?> category;
  final Value<double?> categoryConfidence;
  final Value<String?> llmModelUsed;
  final Value<bool> isRead;
  final Value<bool> isArchived;
  const MessagesCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.uid = const Value.absent(),
    this.folder = const Value.absent(),
    this.subject = const Value.absent(),
    this.fromAddress = const Value.absent(),
    this.fromName = const Value.absent(),
    this.snippet = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.category = const Value.absent(),
    this.categoryConfidence = const Value.absent(),
    this.llmModelUsed = const Value.absent(),
    this.isRead = const Value.absent(),
    this.isArchived = const Value.absent(),
  });
  MessagesCompanion.insert({
    this.id = const Value.absent(),
    required int accountId,
    required int uid,
    required String folder,
    required String subject,
    required String fromAddress,
    this.fromName = const Value.absent(),
    this.snippet = const Value.absent(),
    required DateTime receivedAt,
    this.category = const Value.absent(),
    this.categoryConfidence = const Value.absent(),
    this.llmModelUsed = const Value.absent(),
    this.isRead = const Value.absent(),
    this.isArchived = const Value.absent(),
  }) : accountId = Value(accountId),
       uid = Value(uid),
       folder = Value(folder),
       subject = Value(subject),
       fromAddress = Value(fromAddress),
       receivedAt = Value(receivedAt);
  static Insertable<Message> custom({
    Expression<int>? id,
    Expression<int>? accountId,
    Expression<int>? uid,
    Expression<String>? folder,
    Expression<String>? subject,
    Expression<String>? fromAddress,
    Expression<String>? fromName,
    Expression<String>? snippet,
    Expression<DateTime>? receivedAt,
    Expression<String>? category,
    Expression<double>? categoryConfidence,
    Expression<String>? llmModelUsed,
    Expression<bool>? isRead,
    Expression<bool>? isArchived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (uid != null) 'uid': uid,
      if (folder != null) 'folder': folder,
      if (subject != null) 'subject': subject,
      if (fromAddress != null) 'from_address': fromAddress,
      if (fromName != null) 'from_name': fromName,
      if (snippet != null) 'snippet': snippet,
      if (receivedAt != null) 'received_at': receivedAt,
      if (category != null) 'category': category,
      if (categoryConfidence != null) 'category_confidence': categoryConfidence,
      if (llmModelUsed != null) 'llm_model_used': llmModelUsed,
      if (isRead != null) 'is_read': isRead,
      if (isArchived != null) 'is_archived': isArchived,
    });
  }

  MessagesCompanion copyWith({
    Value<int>? id,
    Value<int>? accountId,
    Value<int>? uid,
    Value<String>? folder,
    Value<String>? subject,
    Value<String>? fromAddress,
    Value<String?>? fromName,
    Value<String?>? snippet,
    Value<DateTime>? receivedAt,
    Value<String?>? category,
    Value<double?>? categoryConfidence,
    Value<String?>? llmModelUsed,
    Value<bool>? isRead,
    Value<bool>? isArchived,
  }) {
    return MessagesCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      uid: uid ?? this.uid,
      folder: folder ?? this.folder,
      subject: subject ?? this.subject,
      fromAddress: fromAddress ?? this.fromAddress,
      fromName: fromName ?? this.fromName,
      snippet: snippet ?? this.snippet,
      receivedAt: receivedAt ?? this.receivedAt,
      category: category ?? this.category,
      categoryConfidence: categoryConfidence ?? this.categoryConfidence,
      llmModelUsed: llmModelUsed ?? this.llmModelUsed,
      isRead: isRead ?? this.isRead,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (uid.present) {
      map['uid'] = Variable<int>(uid.value);
    }
    if (folder.present) {
      map['folder'] = Variable<String>(folder.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (fromAddress.present) {
      map['from_address'] = Variable<String>(fromAddress.value);
    }
    if (fromName.present) {
      map['from_name'] = Variable<String>(fromName.value);
    }
    if (snippet.present) {
      map['snippet'] = Variable<String>(snippet.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (categoryConfidence.present) {
      map['category_confidence'] = Variable<double>(categoryConfidence.value);
    }
    if (llmModelUsed.present) {
      map['llm_model_used'] = Variable<String>(llmModelUsed.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessagesCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('uid: $uid, ')
          ..write('folder: $folder, ')
          ..write('subject: $subject, ')
          ..write('fromAddress: $fromAddress, ')
          ..write('fromName: $fromName, ')
          ..write('snippet: $snippet, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('category: $category, ')
          ..write('categoryConfidence: $categoryConfidence, ')
          ..write('llmModelUsed: $llmModelUsed, ')
          ..write('isRead: $isRead, ')
          ..write('isArchived: $isArchived')
          ..write(')'))
        .toString();
  }
}

class $TopicsTable extends Topics with TableInfo<$TopicsTable, Topic> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TopicsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triggerDescriptionMeta =
      const VerificationMeta('triggerDescription');
  @override
  late final GeneratedColumn<String> triggerDescription =
      GeneratedColumn<String>(
        'trigger_description',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    triggerDescription,
    active,
    archivedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'topics';
  @override
  VerificationContext validateIntegrity(
    Insertable<Topic> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('trigger_description')) {
      context.handle(
        _triggerDescriptionMeta,
        triggerDescription.isAcceptableOrUnknown(
          data['trigger_description']!,
          _triggerDescriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_triggerDescriptionMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Topic map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Topic(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      triggerDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger_description'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TopicsTable createAlias(String alias) {
    return $TopicsTable(attachedDatabase, alias);
  }
}

class Topic extends DataClass implements Insertable<Topic> {
  final int id;
  final String name;
  final String triggerDescription;
  final bool active;
  final DateTime? archivedAt;
  final DateTime createdAt;
  const Topic({
    required this.id,
    required this.name,
    required this.triggerDescription,
    required this.active,
    this.archivedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['trigger_description'] = Variable<String>(triggerDescription);
    map['active'] = Variable<bool>(active);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TopicsCompanion toCompanion(bool nullToAbsent) {
    return TopicsCompanion(
      id: Value(id),
      name: Value(name),
      triggerDescription: Value(triggerDescription),
      active: Value(active),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      createdAt: Value(createdAt),
    );
  }

  factory Topic.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Topic(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      triggerDescription: serializer.fromJson<String>(
        json['triggerDescription'],
      ),
      active: serializer.fromJson<bool>(json['active']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'triggerDescription': serializer.toJson<String>(triggerDescription),
      'active': serializer.toJson<bool>(active),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Topic copyWith({
    int? id,
    String? name,
    String? triggerDescription,
    bool? active,
    Value<DateTime?> archivedAt = const Value.absent(),
    DateTime? createdAt,
  }) => Topic(
    id: id ?? this.id,
    name: name ?? this.name,
    triggerDescription: triggerDescription ?? this.triggerDescription,
    active: active ?? this.active,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  Topic copyWithCompanion(TopicsCompanion data) {
    return Topic(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      triggerDescription: data.triggerDescription.present
          ? data.triggerDescription.value
          : this.triggerDescription,
      active: data.active.present ? data.active.value : this.active,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Topic(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('triggerDescription: $triggerDescription, ')
          ..write('active: $active, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, triggerDescription, active, archivedAt, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Topic &&
          other.id == this.id &&
          other.name == this.name &&
          other.triggerDescription == this.triggerDescription &&
          other.active == this.active &&
          other.archivedAt == this.archivedAt &&
          other.createdAt == this.createdAt);
}

class TopicsCompanion extends UpdateCompanion<Topic> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> triggerDescription;
  final Value<bool> active;
  final Value<DateTime?> archivedAt;
  final Value<DateTime> createdAt;
  const TopicsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.triggerDescription = const Value.absent(),
    this.active = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TopicsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String triggerDescription,
    this.active = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       triggerDescription = Value(triggerDescription);
  static Insertable<Topic> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? triggerDescription,
    Expression<bool>? active,
    Expression<DateTime>? archivedAt,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (triggerDescription != null) 'trigger_description': triggerDescription,
      if (active != null) 'active': active,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TopicsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? triggerDescription,
    Value<bool>? active,
    Value<DateTime?>? archivedAt,
    Value<DateTime>? createdAt,
  }) {
    return TopicsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      triggerDescription: triggerDescription ?? this.triggerDescription,
      active: active ?? this.active,
      archivedAt: archivedAt ?? this.archivedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (triggerDescription.present) {
      map['trigger_description'] = Variable<String>(triggerDescription.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TopicsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('triggerDescription: $triggerDescription, ')
          ..write('active: $active, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $FavoriteContactsTable extends FavoriteContacts
    with TableInfo<$FavoriteContactsTable, FavoriteContact> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoriteContactsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _emailAddressMeta = const VerificationMeta(
    'emailAddress',
  );
  @override
  late final GeneratedColumn<String> emailAddress = GeneratedColumn<String>(
    'email_address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _biasCategoryMeta = const VerificationMeta(
    'biasCategory',
  );
  @override
  late final GeneratedColumn<String> biasCategory = GeneratedColumn<String>(
    'bias_category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('friends'),
  );
  static const VerificationMeta _visibilityMeta = const VerificationMeta(
    'visibility',
  );
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('visible'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    emailAddress,
    displayName,
    biasCategory,
    visibility,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorite_contacts';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteContact> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('email_address')) {
      context.handle(
        _emailAddressMeta,
        emailAddress.isAcceptableOrUnknown(
          data['email_address']!,
          _emailAddressMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_emailAddressMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('bias_category')) {
      context.handle(
        _biasCategoryMeta,
        biasCategory.isAcceptableOrUnknown(
          data['bias_category']!,
          _biasCategoryMeta,
        ),
      );
    }
    if (data.containsKey('visibility')) {
      context.handle(
        _visibilityMeta,
        visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FavoriteContact map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteContact(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      emailAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email_address'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      biasCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bias_category'],
      )!,
      visibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visibility'],
      )!,
    );
  }

  @override
  $FavoriteContactsTable createAlias(String alias) {
    return $FavoriteContactsTable(attachedDatabase, alias);
  }
}

class FavoriteContact extends DataClass implements Insertable<FavoriteContact> {
  final int id;
  final String emailAddress;
  final String? displayName;
  final String biasCategory;
  final String visibility;
  const FavoriteContact({
    required this.id,
    required this.emailAddress,
    this.displayName,
    required this.biasCategory,
    required this.visibility,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['email_address'] = Variable<String>(emailAddress);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    map['bias_category'] = Variable<String>(biasCategory);
    map['visibility'] = Variable<String>(visibility);
    return map;
  }

  FavoriteContactsCompanion toCompanion(bool nullToAbsent) {
    return FavoriteContactsCompanion(
      id: Value(id),
      emailAddress: Value(emailAddress),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      biasCategory: Value(biasCategory),
      visibility: Value(visibility),
    );
  }

  factory FavoriteContact.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteContact(
      id: serializer.fromJson<int>(json['id']),
      emailAddress: serializer.fromJson<String>(json['emailAddress']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      biasCategory: serializer.fromJson<String>(json['biasCategory']),
      visibility: serializer.fromJson<String>(json['visibility']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'emailAddress': serializer.toJson<String>(emailAddress),
      'displayName': serializer.toJson<String?>(displayName),
      'biasCategory': serializer.toJson<String>(biasCategory),
      'visibility': serializer.toJson<String>(visibility),
    };
  }

  FavoriteContact copyWith({
    int? id,
    String? emailAddress,
    Value<String?> displayName = const Value.absent(),
    String? biasCategory,
    String? visibility,
  }) => FavoriteContact(
    id: id ?? this.id,
    emailAddress: emailAddress ?? this.emailAddress,
    displayName: displayName.present ? displayName.value : this.displayName,
    biasCategory: biasCategory ?? this.biasCategory,
    visibility: visibility ?? this.visibility,
  );
  FavoriteContact copyWithCompanion(FavoriteContactsCompanion data) {
    return FavoriteContact(
      id: data.id.present ? data.id.value : this.id,
      emailAddress: data.emailAddress.present
          ? data.emailAddress.value
          : this.emailAddress,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      biasCategory: data.biasCategory.present
          ? data.biasCategory.value
          : this.biasCategory,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteContact(')
          ..write('id: $id, ')
          ..write('emailAddress: $emailAddress, ')
          ..write('displayName: $displayName, ')
          ..write('biasCategory: $biasCategory, ')
          ..write('visibility: $visibility')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, emailAddress, displayName, biasCategory, visibility);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteContact &&
          other.id == this.id &&
          other.emailAddress == this.emailAddress &&
          other.displayName == this.displayName &&
          other.biasCategory == this.biasCategory &&
          other.visibility == this.visibility);
}

class FavoriteContactsCompanion extends UpdateCompanion<FavoriteContact> {
  final Value<int> id;
  final Value<String> emailAddress;
  final Value<String?> displayName;
  final Value<String> biasCategory;
  final Value<String> visibility;
  const FavoriteContactsCompanion({
    this.id = const Value.absent(),
    this.emailAddress = const Value.absent(),
    this.displayName = const Value.absent(),
    this.biasCategory = const Value.absent(),
    this.visibility = const Value.absent(),
  });
  FavoriteContactsCompanion.insert({
    this.id = const Value.absent(),
    required String emailAddress,
    this.displayName = const Value.absent(),
    this.biasCategory = const Value.absent(),
    this.visibility = const Value.absent(),
  }) : emailAddress = Value(emailAddress);
  static Insertable<FavoriteContact> custom({
    Expression<int>? id,
    Expression<String>? emailAddress,
    Expression<String>? displayName,
    Expression<String>? biasCategory,
    Expression<String>? visibility,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (emailAddress != null) 'email_address': emailAddress,
      if (displayName != null) 'display_name': displayName,
      if (biasCategory != null) 'bias_category': biasCategory,
      if (visibility != null) 'visibility': visibility,
    });
  }

  FavoriteContactsCompanion copyWith({
    Value<int>? id,
    Value<String>? emailAddress,
    Value<String?>? displayName,
    Value<String>? biasCategory,
    Value<String>? visibility,
  }) {
    return FavoriteContactsCompanion(
      id: id ?? this.id,
      emailAddress: emailAddress ?? this.emailAddress,
      displayName: displayName ?? this.displayName,
      biasCategory: biasCategory ?? this.biasCategory,
      visibility: visibility ?? this.visibility,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (emailAddress.present) {
      map['email_address'] = Variable<String>(emailAddress.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (biasCategory.present) {
      map['bias_category'] = Variable<String>(biasCategory.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteContactsCompanion(')
          ..write('id: $id, ')
          ..write('emailAddress: $emailAddress, ')
          ..write('displayName: $displayName, ')
          ..write('biasCategory: $biasCategory, ')
          ..write('visibility: $visibility')
          ..write(')'))
        .toString();
  }
}

class $PromptAdjustmentsTable extends PromptAdjustments
    with TableInfo<$PromptAdjustmentsTable, PromptAdjustment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PromptAdjustmentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userCorrectionMeta = const VerificationMeta(
    'userCorrection',
  );
  @override
  late final GeneratedColumn<String> userCorrection = GeneratedColumn<String>(
    'user_correction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exampleSubjectMeta = const VerificationMeta(
    'exampleSubject',
  );
  @override
  late final GeneratedColumn<String> exampleSubject = GeneratedColumn<String>(
    'example_subject',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exampleSnippetMeta = const VerificationMeta(
    'exampleSnippet',
  );
  @override
  late final GeneratedColumn<String> exampleSnippet = GeneratedColumn<String>(
    'example_snippet',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    userCorrection,
    exampleSubject,
    exampleSnippet,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prompt_adjustments';
  @override
  VerificationContext validateIntegrity(
    Insertable<PromptAdjustment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('user_correction')) {
      context.handle(
        _userCorrectionMeta,
        userCorrection.isAcceptableOrUnknown(
          data['user_correction']!,
          _userCorrectionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_userCorrectionMeta);
    }
    if (data.containsKey('example_subject')) {
      context.handle(
        _exampleSubjectMeta,
        exampleSubject.isAcceptableOrUnknown(
          data['example_subject']!,
          _exampleSubjectMeta,
        ),
      );
    }
    if (data.containsKey('example_snippet')) {
      context.handle(
        _exampleSnippetMeta,
        exampleSnippet.isAcceptableOrUnknown(
          data['example_snippet']!,
          _exampleSnippetMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PromptAdjustment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PromptAdjustment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      userCorrection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_correction'],
      )!,
      exampleSubject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_subject'],
      ),
      exampleSnippet: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_snippet'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PromptAdjustmentsTable createAlias(String alias) {
    return $PromptAdjustmentsTable(attachedDatabase, alias);
  }
}

class PromptAdjustment extends DataClass
    implements Insertable<PromptAdjustment> {
  final int id;
  final String category;
  final String userCorrection;
  final String? exampleSubject;
  final String? exampleSnippet;
  final DateTime createdAt;
  const PromptAdjustment({
    required this.id,
    required this.category,
    required this.userCorrection,
    this.exampleSubject,
    this.exampleSnippet,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category'] = Variable<String>(category);
    map['user_correction'] = Variable<String>(userCorrection);
    if (!nullToAbsent || exampleSubject != null) {
      map['example_subject'] = Variable<String>(exampleSubject);
    }
    if (!nullToAbsent || exampleSnippet != null) {
      map['example_snippet'] = Variable<String>(exampleSnippet);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PromptAdjustmentsCompanion toCompanion(bool nullToAbsent) {
    return PromptAdjustmentsCompanion(
      id: Value(id),
      category: Value(category),
      userCorrection: Value(userCorrection),
      exampleSubject: exampleSubject == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleSubject),
      exampleSnippet: exampleSnippet == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleSnippet),
      createdAt: Value(createdAt),
    );
  }

  factory PromptAdjustment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PromptAdjustment(
      id: serializer.fromJson<int>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      userCorrection: serializer.fromJson<String>(json['userCorrection']),
      exampleSubject: serializer.fromJson<String?>(json['exampleSubject']),
      exampleSnippet: serializer.fromJson<String?>(json['exampleSnippet']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'category': serializer.toJson<String>(category),
      'userCorrection': serializer.toJson<String>(userCorrection),
      'exampleSubject': serializer.toJson<String?>(exampleSubject),
      'exampleSnippet': serializer.toJson<String?>(exampleSnippet),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PromptAdjustment copyWith({
    int? id,
    String? category,
    String? userCorrection,
    Value<String?> exampleSubject = const Value.absent(),
    Value<String?> exampleSnippet = const Value.absent(),
    DateTime? createdAt,
  }) => PromptAdjustment(
    id: id ?? this.id,
    category: category ?? this.category,
    userCorrection: userCorrection ?? this.userCorrection,
    exampleSubject: exampleSubject.present
        ? exampleSubject.value
        : this.exampleSubject,
    exampleSnippet: exampleSnippet.present
        ? exampleSnippet.value
        : this.exampleSnippet,
    createdAt: createdAt ?? this.createdAt,
  );
  PromptAdjustment copyWithCompanion(PromptAdjustmentsCompanion data) {
    return PromptAdjustment(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      userCorrection: data.userCorrection.present
          ? data.userCorrection.value
          : this.userCorrection,
      exampleSubject: data.exampleSubject.present
          ? data.exampleSubject.value
          : this.exampleSubject,
      exampleSnippet: data.exampleSnippet.present
          ? data.exampleSnippet.value
          : this.exampleSnippet,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PromptAdjustment(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('userCorrection: $userCorrection, ')
          ..write('exampleSubject: $exampleSubject, ')
          ..write('exampleSnippet: $exampleSnippet, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    category,
    userCorrection,
    exampleSubject,
    exampleSnippet,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PromptAdjustment &&
          other.id == this.id &&
          other.category == this.category &&
          other.userCorrection == this.userCorrection &&
          other.exampleSubject == this.exampleSubject &&
          other.exampleSnippet == this.exampleSnippet &&
          other.createdAt == this.createdAt);
}

class PromptAdjustmentsCompanion extends UpdateCompanion<PromptAdjustment> {
  final Value<int> id;
  final Value<String> category;
  final Value<String> userCorrection;
  final Value<String?> exampleSubject;
  final Value<String?> exampleSnippet;
  final Value<DateTime> createdAt;
  const PromptAdjustmentsCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.userCorrection = const Value.absent(),
    this.exampleSubject = const Value.absent(),
    this.exampleSnippet = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PromptAdjustmentsCompanion.insert({
    this.id = const Value.absent(),
    required String category,
    required String userCorrection,
    this.exampleSubject = const Value.absent(),
    this.exampleSnippet = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : category = Value(category),
       userCorrection = Value(userCorrection);
  static Insertable<PromptAdjustment> custom({
    Expression<int>? id,
    Expression<String>? category,
    Expression<String>? userCorrection,
    Expression<String>? exampleSubject,
    Expression<String>? exampleSnippet,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (userCorrection != null) 'user_correction': userCorrection,
      if (exampleSubject != null) 'example_subject': exampleSubject,
      if (exampleSnippet != null) 'example_snippet': exampleSnippet,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PromptAdjustmentsCompanion copyWith({
    Value<int>? id,
    Value<String>? category,
    Value<String>? userCorrection,
    Value<String?>? exampleSubject,
    Value<String?>? exampleSnippet,
    Value<DateTime>? createdAt,
  }) {
    return PromptAdjustmentsCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      userCorrection: userCorrection ?? this.userCorrection,
      exampleSubject: exampleSubject ?? this.exampleSubject,
      exampleSnippet: exampleSnippet ?? this.exampleSnippet,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (userCorrection.present) {
      map['user_correction'] = Variable<String>(userCorrection.value);
    }
    if (exampleSubject.present) {
      map['example_subject'] = Variable<String>(exampleSubject.value);
    }
    if (exampleSnippet.present) {
      map['example_snippet'] = Variable<String>(exampleSnippet.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PromptAdjustmentsCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('userCorrection: $userCorrection, ')
          ..write('exampleSubject: $exampleSubject, ')
          ..write('exampleSnippet: $exampleSnippet, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $LlmModelsTable extends LlmModels
    with TableInfo<$LlmModelsTable, LlmModel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LlmModelsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _modelIdMeta = const VerificationMeta(
    'modelId',
  );
  @override
  late final GeneratedColumn<String> modelId = GeneratedColumn<String>(
    'model_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFeaturedMeta = const VerificationMeta(
    'isFeatured',
  );
  @override
  late final GeneratedColumn<bool> isFeatured = GeneratedColumn<bool>(
    'is_featured',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_featured" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isOversightDefaultMeta =
      const VerificationMeta('isOversightDefault');
  @override
  late final GeneratedColumn<bool> isOversightDefault = GeneratedColumn<bool>(
    'is_oversight_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_oversight_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDecisionApiMeta = const VerificationMeta(
    'isDecisionApi',
  );
  @override
  late final GeneratedColumn<bool> isDecisionApi = GeneratedColumn<bool>(
    'is_decision_api',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_decision_api" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    modelId,
    displayName,
    isFeatured,
    isDefault,
    isOversightDefault,
    isDecisionApi,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'llm_models';
  @override
  VerificationContext validateIntegrity(
    Insertable<LlmModel> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('model_id')) {
      context.handle(
        _modelIdMeta,
        modelId.isAcceptableOrUnknown(data['model_id']!, _modelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_modelIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('is_featured')) {
      context.handle(
        _isFeaturedMeta,
        isFeatured.isAcceptableOrUnknown(data['is_featured']!, _isFeaturedMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('is_oversight_default')) {
      context.handle(
        _isOversightDefaultMeta,
        isOversightDefault.isAcceptableOrUnknown(
          data['is_oversight_default']!,
          _isOversightDefaultMeta,
        ),
      );
    }
    if (data.containsKey('is_decision_api')) {
      context.handle(
        _isDecisionApiMeta,
        isDecisionApi.isAcceptableOrUnknown(
          data['is_decision_api']!,
          _isDecisionApiMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LlmModel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LlmModel(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      modelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      isFeatured: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_featured'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      isOversightDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_oversight_default'],
      )!,
      isDecisionApi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_decision_api'],
      )!,
    );
  }

  @override
  $LlmModelsTable createAlias(String alias) {
    return $LlmModelsTable(attachedDatabase, alias);
  }
}

class LlmModel extends DataClass implements Insertable<LlmModel> {
  final int id;
  final String modelId;
  final String displayName;
  final bool isFeatured;
  final bool isDefault;
  final bool isOversightDefault;
  final bool isDecisionApi;
  const LlmModel({
    required this.id,
    required this.modelId,
    required this.displayName,
    required this.isFeatured,
    required this.isDefault,
    required this.isOversightDefault,
    required this.isDecisionApi,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['model_id'] = Variable<String>(modelId);
    map['display_name'] = Variable<String>(displayName);
    map['is_featured'] = Variable<bool>(isFeatured);
    map['is_default'] = Variable<bool>(isDefault);
    map['is_oversight_default'] = Variable<bool>(isOversightDefault);
    map['is_decision_api'] = Variable<bool>(isDecisionApi);
    return map;
  }

  LlmModelsCompanion toCompanion(bool nullToAbsent) {
    return LlmModelsCompanion(
      id: Value(id),
      modelId: Value(modelId),
      displayName: Value(displayName),
      isFeatured: Value(isFeatured),
      isDefault: Value(isDefault),
      isOversightDefault: Value(isOversightDefault),
      isDecisionApi: Value(isDecisionApi),
    );
  }

  factory LlmModel.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LlmModel(
      id: serializer.fromJson<int>(json['id']),
      modelId: serializer.fromJson<String>(json['modelId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      isFeatured: serializer.fromJson<bool>(json['isFeatured']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      isOversightDefault: serializer.fromJson<bool>(json['isOversightDefault']),
      isDecisionApi: serializer.fromJson<bool>(json['isDecisionApi']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'modelId': serializer.toJson<String>(modelId),
      'displayName': serializer.toJson<String>(displayName),
      'isFeatured': serializer.toJson<bool>(isFeatured),
      'isDefault': serializer.toJson<bool>(isDefault),
      'isOversightDefault': serializer.toJson<bool>(isOversightDefault),
      'isDecisionApi': serializer.toJson<bool>(isDecisionApi),
    };
  }

  LlmModel copyWith({
    int? id,
    String? modelId,
    String? displayName,
    bool? isFeatured,
    bool? isDefault,
    bool? isOversightDefault,
    bool? isDecisionApi,
  }) => LlmModel(
    id: id ?? this.id,
    modelId: modelId ?? this.modelId,
    displayName: displayName ?? this.displayName,
    isFeatured: isFeatured ?? this.isFeatured,
    isDefault: isDefault ?? this.isDefault,
    isOversightDefault: isOversightDefault ?? this.isOversightDefault,
    isDecisionApi: isDecisionApi ?? this.isDecisionApi,
  );
  LlmModel copyWithCompanion(LlmModelsCompanion data) {
    return LlmModel(
      id: data.id.present ? data.id.value : this.id,
      modelId: data.modelId.present ? data.modelId.value : this.modelId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      isFeatured: data.isFeatured.present
          ? data.isFeatured.value
          : this.isFeatured,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      isOversightDefault: data.isOversightDefault.present
          ? data.isOversightDefault.value
          : this.isOversightDefault,
      isDecisionApi: data.isDecisionApi.present
          ? data.isDecisionApi.value
          : this.isDecisionApi,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LlmModel(')
          ..write('id: $id, ')
          ..write('modelId: $modelId, ')
          ..write('displayName: $displayName, ')
          ..write('isFeatured: $isFeatured, ')
          ..write('isDefault: $isDefault, ')
          ..write('isOversightDefault: $isOversightDefault, ')
          ..write('isDecisionApi: $isDecisionApi')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    modelId,
    displayName,
    isFeatured,
    isDefault,
    isOversightDefault,
    isDecisionApi,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LlmModel &&
          other.id == this.id &&
          other.modelId == this.modelId &&
          other.displayName == this.displayName &&
          other.isFeatured == this.isFeatured &&
          other.isDefault == this.isDefault &&
          other.isOversightDefault == this.isOversightDefault &&
          other.isDecisionApi == this.isDecisionApi);
}

class LlmModelsCompanion extends UpdateCompanion<LlmModel> {
  final Value<int> id;
  final Value<String> modelId;
  final Value<String> displayName;
  final Value<bool> isFeatured;
  final Value<bool> isDefault;
  final Value<bool> isOversightDefault;
  final Value<bool> isDecisionApi;
  const LlmModelsCompanion({
    this.id = const Value.absent(),
    this.modelId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.isFeatured = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.isOversightDefault = const Value.absent(),
    this.isDecisionApi = const Value.absent(),
  });
  LlmModelsCompanion.insert({
    this.id = const Value.absent(),
    required String modelId,
    required String displayName,
    this.isFeatured = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.isOversightDefault = const Value.absent(),
    this.isDecisionApi = const Value.absent(),
  }) : modelId = Value(modelId),
       displayName = Value(displayName);
  static Insertable<LlmModel> custom({
    Expression<int>? id,
    Expression<String>? modelId,
    Expression<String>? displayName,
    Expression<bool>? isFeatured,
    Expression<bool>? isDefault,
    Expression<bool>? isOversightDefault,
    Expression<bool>? isDecisionApi,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (modelId != null) 'model_id': modelId,
      if (displayName != null) 'display_name': displayName,
      if (isFeatured != null) 'is_featured': isFeatured,
      if (isDefault != null) 'is_default': isDefault,
      if (isOversightDefault != null)
        'is_oversight_default': isOversightDefault,
      if (isDecisionApi != null) 'is_decision_api': isDecisionApi,
    });
  }

  LlmModelsCompanion copyWith({
    Value<int>? id,
    Value<String>? modelId,
    Value<String>? displayName,
    Value<bool>? isFeatured,
    Value<bool>? isDefault,
    Value<bool>? isOversightDefault,
    Value<bool>? isDecisionApi,
  }) {
    return LlmModelsCompanion(
      id: id ?? this.id,
      modelId: modelId ?? this.modelId,
      displayName: displayName ?? this.displayName,
      isFeatured: isFeatured ?? this.isFeatured,
      isDefault: isDefault ?? this.isDefault,
      isOversightDefault: isOversightDefault ?? this.isOversightDefault,
      isDecisionApi: isDecisionApi ?? this.isDecisionApi,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (modelId.present) {
      map['model_id'] = Variable<String>(modelId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (isFeatured.present) {
      map['is_featured'] = Variable<bool>(isFeatured.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (isOversightDefault.present) {
      map['is_oversight_default'] = Variable<bool>(isOversightDefault.value);
    }
    if (isDecisionApi.present) {
      map['is_decision_api'] = Variable<bool>(isDecisionApi.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LlmModelsCompanion(')
          ..write('id: $id, ')
          ..write('modelId: $modelId, ')
          ..write('displayName: $displayName, ')
          ..write('isFeatured: $isFeatured, ')
          ..write('isDefault: $isDefault, ')
          ..write('isOversightDefault: $isOversightDefault, ')
          ..write('isDecisionApi: $isDecisionApi')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _visibilityMeta = const VerificationMeta(
    'visibility',
  );
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('visible'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, visibility];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('visibility')) {
      context.handle(
        _visibilityMeta,
        visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      visibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visibility'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final int id;
  final String name;
  final String visibility;
  const Category({
    required this.id,
    required this.name,
    required this.visibility,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['visibility'] = Variable<String>(visibility);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      visibility: Value(visibility),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      visibility: serializer.fromJson<String>(json['visibility']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'visibility': serializer.toJson<String>(visibility),
    };
  }

  Category copyWith({int? id, String? name, String? visibility}) => Category(
    id: id ?? this.id,
    name: name ?? this.name,
    visibility: visibility ?? this.visibility,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('visibility: $visibility')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, visibility);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.name == this.name &&
          other.visibility == this.visibility);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> visibility;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.visibility = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.visibility = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Category> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? visibility,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (visibility != null) 'visibility': visibility,
    });
  }

  CategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? visibility,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      visibility: visibility ?? this.visibility,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('visibility: $visibility')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $MessagesTable messages = $MessagesTable(this);
  late final $TopicsTable topics = $TopicsTable(this);
  late final $FavoriteContactsTable favoriteContacts = $FavoriteContactsTable(
    this,
  );
  late final $PromptAdjustmentsTable promptAdjustments =
      $PromptAdjustmentsTable(this);
  late final $LlmModelsTable llmModels = $LlmModelsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accounts,
    messages,
    topics,
    favoriteContacts,
    promptAdjustments,
    llmModels,
    categories,
  ];
}

typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  required String emailAddress,
  required String imapHost,
  required int imapPort,
  required String smtpHost,
  required int smtpPort,
  required String secureStorageKeyRef,
  Value<DateTime> createdAt,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  Value<String> emailAddress,
  Value<String> imapHost,
  Value<int> imapPort,
  Value<String> smtpHost,
  Value<int> smtpPort,
  Value<String> secureStorageKeyRef,
  Value<DateTime> createdAt,
});

final class $$AccountsTableReferences
    extends BaseReferences<_$AppDatabase, $AccountsTable, Account> {
  $$AccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MessagesTable, List<Message>> _messagesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.messages,
    aliasName: 'accounts__id__messages__account_id',
  );

  $$MessagesTableProcessedTableManager get messagesRefs {
    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_messagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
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

  ColumnFilters<String> get emailAddress => $composableBuilder(
    column: $table.emailAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imapHost => $composableBuilder(
    column: $table.imapHost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get imapPort => $composableBuilder(
    column: $table.imapPort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smtpHost => $composableBuilder(
    column: $table.smtpHost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get smtpPort => $composableBuilder(
    column: $table.smtpPort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secureStorageKeyRef => $composableBuilder(
    column: $table.secureStorageKeyRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> messagesRefs(
    Expression<bool> Function($$MessagesTableFilterComposer f) f,
  ) {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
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

  ColumnOrderings<String> get emailAddress => $composableBuilder(
    column: $table.emailAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imapHost => $composableBuilder(
    column: $table.imapHost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get imapPort => $composableBuilder(
    column: $table.imapPort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smtpHost => $composableBuilder(
    column: $table.smtpHost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get smtpPort => $composableBuilder(
    column: $table.smtpPort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secureStorageKeyRef => $composableBuilder(
    column: $table.secureStorageKeyRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get emailAddress => $composableBuilder(
    column: $table.emailAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imapHost =>
      $composableBuilder(column: $table.imapHost, builder: (column) => column);

  GeneratedColumn<int> get imapPort =>
      $composableBuilder(column: $table.imapPort, builder: (column) => column);

  GeneratedColumn<String> get smtpHost =>
      $composableBuilder(column: $table.smtpHost, builder: (column) => column);

  GeneratedColumn<int> get smtpPort =>
      $composableBuilder(column: $table.smtpPort, builder: (column) => column);

  GeneratedColumn<String> get secureStorageKeyRef => $composableBuilder(
    column: $table.secureStorageKeyRef,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> messagesRefs<T extends Object>(
    Expression<T> Function($$MessagesTableAnnotationComposer a) f,
  ) {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, $$AccountsTableReferences),
          Account,
          PrefetchHooks Function({bool messagesRefs})
        > {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> emailAddress = const Value.absent(),
                Value<String> imapHost = const Value.absent(),
                Value<int> imapPort = const Value.absent(),
                Value<String> smtpHost = const Value.absent(),
                Value<int> smtpPort = const Value.absent(),
                Value<String> secureStorageKeyRef = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                emailAddress: emailAddress,
                imapHost: imapHost,
                imapPort: imapPort,
                smtpHost: smtpHost,
                smtpPort: smtpPort,
                secureStorageKeyRef: secureStorageKeyRef,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String emailAddress,
                required String imapHost,
                required int imapPort,
                required String smtpHost,
                required int smtpPort,
                required String secureStorageKeyRef,
                Value<DateTime> createdAt = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                emailAddress: emailAddress,
                imapHost: imapHost,
                imapPort: imapPort,
                smtpHost: smtpHost,
                smtpPort: smtpPort,
                secureStorageKeyRef: secureStorageKeyRef,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, Account>(table),
                  $$AccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({messagesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (messagesRefs) db.messages],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (messagesRefs)
                    await $_getPrefetchedDataByColumns<
                      Account,
                      $AccountsTable,
                      Message,
                      $MessagesTable
                    >(
                      currentTable: table,
                      referencedTable: $$AccountsTableReferences
                          ._messagesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AccountsTableReferences(db, table, p0).messagesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'account_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, $$AccountsTableReferences),
      Account,
      PrefetchHooks Function({bool messagesRefs})
    >;
typedef $$MessagesTableCreateCompanionBuilder = MessagesCompanion Function({
  Value<int> id,
  required int accountId,
  required int uid,
  required String folder,
  required String subject,
  required String fromAddress,
  Value<String?> fromName,
  Value<String?> snippet,
  required DateTime receivedAt,
  Value<String?> category,
  Value<double?> categoryConfidence,
  Value<String?> llmModelUsed,
  Value<bool> isRead,
  Value<bool> isArchived,
});
typedef $$MessagesTableUpdateCompanionBuilder = MessagesCompanion Function({
  Value<int> id,
  Value<int> accountId,
  Value<int> uid,
  Value<String> folder,
  Value<String> subject,
  Value<String> fromAddress,
  Value<String?> fromName,
  Value<String?> snippet,
  Value<DateTime> receivedAt,
  Value<String?> category,
  Value<double?> categoryConfidence,
  Value<String?> llmModelUsed,
  Value<bool> isRead,
  Value<bool> isArchived,
});

final class $$MessagesTableReferences
    extends BaseReferences<_$AppDatabase, $MessagesTable, Message> {
  $$MessagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('messages__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<int>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MessagesTableFilterComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableFilterComposer({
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

  ColumnFilters<int> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folder => $composableBuilder(
    column: $table.folder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromAddress => $composableBuilder(
    column: $table.fromAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromName => $composableBuilder(
    column: $table.fromName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snippet => $composableBuilder(
    column: $table.snippet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get categoryConfidence => $composableBuilder(
    column: $table.categoryConfidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get llmModelUsed => $composableBuilder(
    column: $table.llmModelUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableOrderingComposer({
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

  ColumnOrderings<int> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folder => $composableBuilder(
    column: $table.folder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromAddress => $composableBuilder(
    column: $table.fromAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromName => $composableBuilder(
    column: $table.fromName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snippet => $composableBuilder(
    column: $table.snippet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get categoryConfidence => $composableBuilder(
    column: $table.categoryConfidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get llmModelUsed => $composableBuilder(
    column: $table.llmModelUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get folder =>
      $composableBuilder(column: $table.folder, builder: (column) => column);

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get fromAddress => $composableBuilder(
    column: $table.fromAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fromName =>
      $composableBuilder(column: $table.fromName, builder: (column) => column);

  GeneratedColumn<String> get snippet =>
      $composableBuilder(column: $table.snippet, builder: (column) => column);

  GeneratedColumn<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get categoryConfidence => $composableBuilder(
    column: $table.categoryConfidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get llmModelUsed => $composableBuilder(
    column: $table.llmModelUsed,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessagesTable,
          Message,
          $$MessagesTableFilterComposer,
          $$MessagesTableOrderingComposer,
          $$MessagesTableAnnotationComposer,
          $$MessagesTableCreateCompanionBuilder,
          $$MessagesTableUpdateCompanionBuilder,
          (Message, $$MessagesTableReferences),
          Message,
          PrefetchHooks Function({bool accountId})
        > {
  $$MessagesTableTableManager(_$AppDatabase db, $MessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> accountId = const Value.absent(),
                Value<int> uid = const Value.absent(),
                Value<String> folder = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String> fromAddress = const Value.absent(),
                Value<String?> fromName = const Value.absent(),
                Value<String?> snippet = const Value.absent(),
                Value<DateTime> receivedAt = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<double?> categoryConfidence = const Value.absent(),
                Value<String?> llmModelUsed = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
              }) => MessagesCompanion(
                id: id,
                accountId: accountId,
                uid: uid,
                folder: folder,
                subject: subject,
                fromAddress: fromAddress,
                fromName: fromName,
                snippet: snippet,
                receivedAt: receivedAt,
                category: category,
                categoryConfidence: categoryConfidence,
                llmModelUsed: llmModelUsed,
                isRead: isRead,
                isArchived: isArchived,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int accountId,
                required int uid,
                required String folder,
                required String subject,
                required String fromAddress,
                Value<String?> fromName = const Value.absent(),
                Value<String?> snippet = const Value.absent(),
                required DateTime receivedAt,
                Value<String?> category = const Value.absent(),
                Value<double?> categoryConfidence = const Value.absent(),
                Value<String?> llmModelUsed = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
              }) => MessagesCompanion.insert(
                id: id,
                accountId: accountId,
                uid: uid,
                folder: folder,
                subject: subject,
                fromAddress: fromAddress,
                fromName: fromName,
                snippet: snippet,
                receivedAt: receivedAt,
                category: category,
                categoryConfidence: categoryConfidence,
                llmModelUsed: llmModelUsed,
                isRead: isRead,
                isArchived: isArchived,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MessagesTable, Message>(table),
                  $$MessagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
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
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$MessagesTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$MessagesTableReferences
                            ._accountIdTable(db)
                            .id,
                      ) as T;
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

typedef $$MessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessagesTable,
      Message,
      $$MessagesTableFilterComposer,
      $$MessagesTableOrderingComposer,
      $$MessagesTableAnnotationComposer,
      $$MessagesTableCreateCompanionBuilder,
      $$MessagesTableUpdateCompanionBuilder,
      (Message, $$MessagesTableReferences),
      Message,
      PrefetchHooks Function({bool accountId})
    >;
typedef $$TopicsTableCreateCompanionBuilder = TopicsCompanion Function({
  Value<int> id,
  required String name,
  required String triggerDescription,
  Value<bool> active,
  Value<DateTime?> archivedAt,
  Value<DateTime> createdAt,
});
typedef $$TopicsTableUpdateCompanionBuilder = TopicsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> triggerDescription,
  Value<bool> active,
  Value<DateTime?> archivedAt,
  Value<DateTime> createdAt,
});

class $$TopicsTableFilterComposer
    extends Composer<_$AppDatabase, $TopicsTable> {
  $$TopicsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triggerDescription => $composableBuilder(
    column: $table.triggerDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TopicsTableOrderingComposer
    extends Composer<_$AppDatabase, $TopicsTable> {
  $$TopicsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triggerDescription => $composableBuilder(
    column: $table.triggerDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TopicsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TopicsTable> {
  $$TopicsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get triggerDescription => $composableBuilder(
    column: $table.triggerDescription,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TopicsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TopicsTable,
          Topic,
          $$TopicsTableFilterComposer,
          $$TopicsTableOrderingComposer,
          $$TopicsTableAnnotationComposer,
          $$TopicsTableCreateCompanionBuilder,
          $$TopicsTableUpdateCompanionBuilder,
          (Topic, BaseReferences<_$AppDatabase, $TopicsTable, Topic>),
          Topic,
          PrefetchHooks Function()
        > {
  $$TopicsTableTableManager(_$AppDatabase db, $TopicsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TopicsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TopicsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TopicsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> triggerDescription = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TopicsCompanion(
                id: id,
                name: name,
                triggerDescription: triggerDescription,
                active: active,
                archivedAt: archivedAt,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String triggerDescription,
                Value<bool> active = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TopicsCompanion.insert(
                id: id,
                name: name,
                triggerDescription: triggerDescription,
                active: active,
                archivedAt: archivedAt,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TopicsTable, Topic>(table),
                  BaseReferences<_$AppDatabase, $TopicsTable, Topic>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TopicsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TopicsTable,
      Topic,
      $$TopicsTableFilterComposer,
      $$TopicsTableOrderingComposer,
      $$TopicsTableAnnotationComposer,
      $$TopicsTableCreateCompanionBuilder,
      $$TopicsTableUpdateCompanionBuilder,
      (Topic, BaseReferences<_$AppDatabase, $TopicsTable, Topic>),
      Topic,
      PrefetchHooks Function()
    >;
typedef $$FavoriteContactsTableCreateCompanionBuilder =
    FavoriteContactsCompanion Function({
      Value<int> id,
      required String emailAddress,
      Value<String?> displayName,
      Value<String> biasCategory,
      Value<String> visibility,
    });
typedef $$FavoriteContactsTableUpdateCompanionBuilder =
    FavoriteContactsCompanion Function({
      Value<int> id,
      Value<String> emailAddress,
      Value<String?> displayName,
      Value<String> biasCategory,
      Value<String> visibility,
    });

class $$FavoriteContactsTableFilterComposer
    extends Composer<_$AppDatabase, $FavoriteContactsTable> {
  $$FavoriteContactsTableFilterComposer({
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

  ColumnFilters<String> get emailAddress => $composableBuilder(
    column: $table.emailAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get biasCategory => $composableBuilder(
    column: $table.biasCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavoriteContactsTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoriteContactsTable> {
  $$FavoriteContactsTableOrderingComposer({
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

  ColumnOrderings<String> get emailAddress => $composableBuilder(
    column: $table.emailAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get biasCategory => $composableBuilder(
    column: $table.biasCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavoriteContactsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoriteContactsTable> {
  $$FavoriteContactsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get emailAddress => $composableBuilder(
    column: $table.emailAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get biasCategory => $composableBuilder(
    column: $table.biasCategory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => column,
  );
}

class $$FavoriteContactsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoriteContactsTable,
          FavoriteContact,
          $$FavoriteContactsTableFilterComposer,
          $$FavoriteContactsTableOrderingComposer,
          $$FavoriteContactsTableAnnotationComposer,
          $$FavoriteContactsTableCreateCompanionBuilder,
          $$FavoriteContactsTableUpdateCompanionBuilder,
          (
            FavoriteContact,
            BaseReferences<
              _$AppDatabase,
              $FavoriteContactsTable,
              FavoriteContact
            >,
          ),
          FavoriteContact,
          PrefetchHooks Function()
        > {
  $$FavoriteContactsTableTableManager(
    _$AppDatabase db,
    $FavoriteContactsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoriteContactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoriteContactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoriteContactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> emailAddress = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String> biasCategory = const Value.absent(),
                Value<String> visibility = const Value.absent(),
              }) => FavoriteContactsCompanion(
                id: id,
                emailAddress: emailAddress,
                displayName: displayName,
                biasCategory: biasCategory,
                visibility: visibility,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String emailAddress,
                Value<String?> displayName = const Value.absent(),
                Value<String> biasCategory = const Value.absent(),
                Value<String> visibility = const Value.absent(),
              }) => FavoriteContactsCompanion.insert(
                id: id,
                emailAddress: emailAddress,
                displayName: displayName,
                biasCategory: biasCategory,
                visibility: visibility,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoriteContactsTable, FavoriteContact>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FavoriteContactsTable,
                    FavoriteContact
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavoriteContactsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoriteContactsTable,
      FavoriteContact,
      $$FavoriteContactsTableFilterComposer,
      $$FavoriteContactsTableOrderingComposer,
      $$FavoriteContactsTableAnnotationComposer,
      $$FavoriteContactsTableCreateCompanionBuilder,
      $$FavoriteContactsTableUpdateCompanionBuilder,
      (
        FavoriteContact,
        BaseReferences<_$AppDatabase, $FavoriteContactsTable, FavoriteContact>,
      ),
      FavoriteContact,
      PrefetchHooks Function()
    >;
typedef $$PromptAdjustmentsTableCreateCompanionBuilder =
    PromptAdjustmentsCompanion Function({
      Value<int> id,
      required String category,
      required String userCorrection,
      Value<String?> exampleSubject,
      Value<String?> exampleSnippet,
      Value<DateTime> createdAt,
    });
typedef $$PromptAdjustmentsTableUpdateCompanionBuilder =
    PromptAdjustmentsCompanion Function({
      Value<int> id,
      Value<String> category,
      Value<String> userCorrection,
      Value<String?> exampleSubject,
      Value<String?> exampleSnippet,
      Value<DateTime> createdAt,
    });

class $$PromptAdjustmentsTableFilterComposer
    extends Composer<_$AppDatabase, $PromptAdjustmentsTable> {
  $$PromptAdjustmentsTableFilterComposer({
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

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userCorrection => $composableBuilder(
    column: $table.userCorrection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleSubject => $composableBuilder(
    column: $table.exampleSubject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleSnippet => $composableBuilder(
    column: $table.exampleSnippet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PromptAdjustmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $PromptAdjustmentsTable> {
  $$PromptAdjustmentsTableOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userCorrection => $composableBuilder(
    column: $table.userCorrection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleSubject => $composableBuilder(
    column: $table.exampleSubject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleSnippet => $composableBuilder(
    column: $table.exampleSnippet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PromptAdjustmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PromptAdjustmentsTable> {
  $$PromptAdjustmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get userCorrection => $composableBuilder(
    column: $table.userCorrection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exampleSubject => $composableBuilder(
    column: $table.exampleSubject,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exampleSnippet => $composableBuilder(
    column: $table.exampleSnippet,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PromptAdjustmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PromptAdjustmentsTable,
          PromptAdjustment,
          $$PromptAdjustmentsTableFilterComposer,
          $$PromptAdjustmentsTableOrderingComposer,
          $$PromptAdjustmentsTableAnnotationComposer,
          $$PromptAdjustmentsTableCreateCompanionBuilder,
          $$PromptAdjustmentsTableUpdateCompanionBuilder,
          (
            PromptAdjustment,
            BaseReferences<
              _$AppDatabase,
              $PromptAdjustmentsTable,
              PromptAdjustment
            >,
          ),
          PromptAdjustment,
          PrefetchHooks Function()
        > {
  $$PromptAdjustmentsTableTableManager(
    _$AppDatabase db,
    $PromptAdjustmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PromptAdjustmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PromptAdjustmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PromptAdjustmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> userCorrection = const Value.absent(),
                Value<String?> exampleSubject = const Value.absent(),
                Value<String?> exampleSnippet = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PromptAdjustmentsCompanion(
                id: id,
                category: category,
                userCorrection: userCorrection,
                exampleSubject: exampleSubject,
                exampleSnippet: exampleSnippet,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String category,
                required String userCorrection,
                Value<String?> exampleSubject = const Value.absent(),
                Value<String?> exampleSnippet = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PromptAdjustmentsCompanion.insert(
                id: id,
                category: category,
                userCorrection: userCorrection,
                exampleSubject: exampleSubject,
                exampleSnippet: exampleSnippet,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PromptAdjustmentsTable, PromptAdjustment>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PromptAdjustmentsTable,
                    PromptAdjustment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PromptAdjustmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PromptAdjustmentsTable,
      PromptAdjustment,
      $$PromptAdjustmentsTableFilterComposer,
      $$PromptAdjustmentsTableOrderingComposer,
      $$PromptAdjustmentsTableAnnotationComposer,
      $$PromptAdjustmentsTableCreateCompanionBuilder,
      $$PromptAdjustmentsTableUpdateCompanionBuilder,
      (
        PromptAdjustment,
        BaseReferences<
          _$AppDatabase,
          $PromptAdjustmentsTable,
          PromptAdjustment
        >,
      ),
      PromptAdjustment,
      PrefetchHooks Function()
    >;
typedef $$LlmModelsTableCreateCompanionBuilder = LlmModelsCompanion Function({
  Value<int> id,
  required String modelId,
  required String displayName,
  Value<bool> isFeatured,
  Value<bool> isDefault,
  Value<bool> isOversightDefault,
  Value<bool> isDecisionApi,
});
typedef $$LlmModelsTableUpdateCompanionBuilder = LlmModelsCompanion Function({
  Value<int> id,
  Value<String> modelId,
  Value<String> displayName,
  Value<bool> isFeatured,
  Value<bool> isDefault,
  Value<bool> isOversightDefault,
  Value<bool> isDecisionApi,
});

class $$LlmModelsTableFilterComposer
    extends Composer<_$AppDatabase, $LlmModelsTable> {
  $$LlmModelsTableFilterComposer({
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

  ColumnFilters<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFeatured => $composableBuilder(
    column: $table.isFeatured,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOversightDefault => $composableBuilder(
    column: $table.isOversightDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDecisionApi => $composableBuilder(
    column: $table.isDecisionApi,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LlmModelsTableOrderingComposer
    extends Composer<_$AppDatabase, $LlmModelsTable> {
  $$LlmModelsTableOrderingComposer({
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

  ColumnOrderings<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFeatured => $composableBuilder(
    column: $table.isFeatured,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOversightDefault => $composableBuilder(
    column: $table.isOversightDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDecisionApi => $composableBuilder(
    column: $table.isDecisionApi,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LlmModelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LlmModelsTable> {
  $$LlmModelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get modelId =>
      $composableBuilder(column: $table.modelId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFeatured => $composableBuilder(
    column: $table.isFeatured,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<bool> get isOversightDefault => $composableBuilder(
    column: $table.isOversightDefault,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDecisionApi => $composableBuilder(
    column: $table.isDecisionApi,
    builder: (column) => column,
  );
}

class $$LlmModelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LlmModelsTable,
          LlmModel,
          $$LlmModelsTableFilterComposer,
          $$LlmModelsTableOrderingComposer,
          $$LlmModelsTableAnnotationComposer,
          $$LlmModelsTableCreateCompanionBuilder,
          $$LlmModelsTableUpdateCompanionBuilder,
          (LlmModel, BaseReferences<_$AppDatabase, $LlmModelsTable, LlmModel>),
          LlmModel,
          PrefetchHooks Function()
        > {
  $$LlmModelsTableTableManager(_$AppDatabase db, $LlmModelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LlmModelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LlmModelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LlmModelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> modelId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<bool> isFeatured = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<bool> isOversightDefault = const Value.absent(),
                Value<bool> isDecisionApi = const Value.absent(),
              }) => LlmModelsCompanion(
                id: id,
                modelId: modelId,
                displayName: displayName,
                isFeatured: isFeatured,
                isDefault: isDefault,
                isOversightDefault: isOversightDefault,
                isDecisionApi: isDecisionApi,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String modelId,
                required String displayName,
                Value<bool> isFeatured = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<bool> isOversightDefault = const Value.absent(),
                Value<bool> isDecisionApi = const Value.absent(),
              }) => LlmModelsCompanion.insert(
                id: id,
                modelId: modelId,
                displayName: displayName,
                isFeatured: isFeatured,
                isDefault: isDefault,
                isOversightDefault: isOversightDefault,
                isDecisionApi: isDecisionApi,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LlmModelsTable, LlmModel>(table),
                  BaseReferences<_$AppDatabase, $LlmModelsTable, LlmModel>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LlmModelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LlmModelsTable,
      LlmModel,
      $$LlmModelsTableFilterComposer,
      $$LlmModelsTableOrderingComposer,
      $$LlmModelsTableAnnotationComposer,
      $$LlmModelsTableCreateCompanionBuilder,
      $$LlmModelsTableUpdateCompanionBuilder,
      (LlmModel, BaseReferences<_$AppDatabase, $LlmModelsTable, LlmModel>),
      LlmModel,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  required String name,
  Value<String> visibility,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> visibility,
});

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => column,
  );
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
          Category,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> visibility = const Value.absent(),
          }) => CategoriesCompanion(id: id, name: name, visibility: visibility),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> visibility = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                visibility: visibility,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, Category>(table),
                  BaseReferences<_$AppDatabase, $CategoriesTable, Category>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
      Category,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$MessagesTableTableManager get messages =>
      $$MessagesTableTableManager(_db, _db.messages);
  $$TopicsTableTableManager get topics =>
      $$TopicsTableTableManager(_db, _db.topics);
  $$FavoriteContactsTableTableManager get favoriteContacts =>
      $$FavoriteContactsTableTableManager(_db, _db.favoriteContacts);
  $$PromptAdjustmentsTableTableManager get promptAdjustments =>
      $$PromptAdjustmentsTableTableManager(_db, _db.promptAdjustments);
  $$LlmModelsTableTableManager get llmModels =>
      $$LlmModelsTableTableManager(_db, _db.llmModels);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
}
