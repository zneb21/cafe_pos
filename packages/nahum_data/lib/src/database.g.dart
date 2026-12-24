// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $OrdersTable extends Orders with TableInfo<$OrdersTable, OrderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessDateMeta = const VerificationMeta(
    'businessDate',
  );
  @override
  late final GeneratedColumn<String> businessDate = GeneratedColumn<String>(
    'business_date',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerNameMeta = const VerificationMeta(
    'customerName',
  );
  @override
  late final GeneratedColumn<String> customerName = GeneratedColumn<String>(
    'customer_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payLaterMeta = const VerificationMeta(
    'payLater',
  );
  @override
  late final GeneratedColumn<String> payLater = GeneratedColumn<String>(
    'pay_later',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voidReasonMeta = const VerificationMeta(
    'voidReason',
  );
  @override
  late final GeneratedColumn<String> voidReason = GeneratedColumn<String>(
    'void_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _staffIdMeta = const VerificationMeta(
    'staffId',
  );
  @override
  late final GeneratedColumn<String> staffId = GeneratedColumn<String>(
    'staff_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _prepStageMeta = const VerificationMeta(
    'prepStage',
  );
  @override
  late final GeneratedColumn<String> prepStage = GeneratedColumn<String>(
    'prep_stage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('queued'),
  );
  static const VerificationMeta _prepAtMeta = const VerificationMeta('prepAt');
  @override
  late final GeneratedColumn<DateTime> prepAt = GeneratedColumn<DateTime>(
    'prep_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _orderTypeMeta = const VerificationMeta(
    'orderType',
  );
  @override
  late final GeneratedColumn<String> orderType = GeneratedColumn<String>(
    'order_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('dineIn'),
  );
  static const VerificationMeta _channelMeta = const VerificationMeta(
    'channel',
  );
  @override
  late final GeneratedColumn<String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tableIdMeta = const VerificationMeta(
    'tableId',
  );
  @override
  late final GeneratedColumn<String> tableId = GeneratedColumn<String>(
    'table_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vatStatusMeta = const VerificationMeta(
    'vatStatus',
  );
  @override
  late final GeneratedColumn<String> vatStatus = GeneratedColumn<String>(
    'vat_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('vatRegistered'),
  );
  static const VerificationMeta _grossMeta = const VerificationMeta('gross');
  @override
  late final GeneratedColumn<int> gross = GeneratedColumn<int>(
    'gross',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _vatMeta = const VerificationMeta('vat');
  @override
  late final GeneratedColumn<int> vat = GeneratedColumn<int>(
    'vat',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    number,
    businessDate,
    createdAt,
    customerName,
    customerId,
    payLater,
    voidReason,
    staffId,
    prepStage,
    prepAt,
    orderType,
    channel,
    tableId,
    vatStatus,
    gross,
    total,
    vat,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('business_date')) {
      context.handle(
        _businessDateMeta,
        businessDate.isAcceptableOrUnknown(
          data['business_date']!,
          _businessDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessDateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('customer_name')) {
      context.handle(
        _customerNameMeta,
        customerName.isAcceptableOrUnknown(
          data['customer_name']!,
          _customerNameMeta,
        ),
      );
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('pay_later')) {
      context.handle(
        _payLaterMeta,
        payLater.isAcceptableOrUnknown(data['pay_later']!, _payLaterMeta),
      );
    }
    if (data.containsKey('void_reason')) {
      context.handle(
        _voidReasonMeta,
        voidReason.isAcceptableOrUnknown(data['void_reason']!, _voidReasonMeta),
      );
    }
    if (data.containsKey('staff_id')) {
      context.handle(
        _staffIdMeta,
        staffId.isAcceptableOrUnknown(data['staff_id']!, _staffIdMeta),
      );
    }
    if (data.containsKey('prep_stage')) {
      context.handle(
        _prepStageMeta,
        prepStage.isAcceptableOrUnknown(data['prep_stage']!, _prepStageMeta),
      );
    }
    if (data.containsKey('prep_at')) {
      context.handle(
        _prepAtMeta,
        prepAt.isAcceptableOrUnknown(data['prep_at']!, _prepAtMeta),
      );
    }
    if (data.containsKey('order_type')) {
      context.handle(
        _orderTypeMeta,
        orderType.isAcceptableOrUnknown(data['order_type']!, _orderTypeMeta),
      );
    }
    if (data.containsKey('channel')) {
      context.handle(
        _channelMeta,
        channel.isAcceptableOrUnknown(data['channel']!, _channelMeta),
      );
    }
    if (data.containsKey('table_id')) {
      context.handle(
        _tableIdMeta,
        tableId.isAcceptableOrUnknown(data['table_id']!, _tableIdMeta),
      );
    }
    if (data.containsKey('vat_status')) {
      context.handle(
        _vatStatusMeta,
        vatStatus.isAcceptableOrUnknown(data['vat_status']!, _vatStatusMeta),
      );
    }
    if (data.containsKey('gross')) {
      context.handle(
        _grossMeta,
        gross.isAcceptableOrUnknown(data['gross']!, _grossMeta),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    }
    if (data.containsKey('vat')) {
      context.handle(
        _vatMeta,
        vat.isAcceptableOrUnknown(data['vat']!, _vatMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OrderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      number:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}number'],
          )!,
      businessDate:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}business_date'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      customerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_name'],
      ),
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      payLater: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pay_later'],
      ),
      voidReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}void_reason'],
      ),
      staffId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staff_id'],
      ),
      prepStage:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}prep_stage'],
          )!,
      prepAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}prep_at'],
      ),
      orderType:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}order_type'],
          )!,
      channel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel'],
      ),
      tableId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_id'],
      ),
      vatStatus:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}vat_status'],
          )!,
      gross:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}gross'],
          )!,
      total:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}total'],
          )!,
      vat:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}vat'],
          )!,
    );
  }

  @override
  $OrdersTable createAlias(String alias) {
    return $OrdersTable(attachedDatabase, alias);
  }
}

class OrderRow extends DataClass implements Insertable<OrderRow> {
  final String id;
  final int number;

  /// The business day the order belongs to, as yyyy-mm-dd.
  final String businessDate;
  final DateTime createdAt;
  final String? customerName;
  final String? customerId;

  /// 'tab' or 'account' when saved to pay later.
  final String? payLater;
  final String? voidReason;

  /// Who took the order (added in schema 4).
  final String? staffId;

  /// queued/making/ready/done on the making queue, and since when
  /// (added in schema 7). Only [PosDatabase.setPrepStage] changes it.
  final String prepStage;
  final DateTime? prepAt;

  /// dineIn/takeOut/pickUp/delivery (added in schema 8).
  final String orderType;

  /// The delivery app it came through (added in schema 14).
  final String? channel;

  /// The table it was ordered at (added in schema 9).
  final String? tableId;

  /// vatRegistered or nonVat when the order was made (added in schema 10).
  final String vatStatus;

  /// What was charged, kept so reports can be added up by the database and
  /// later rule changes never touch past sales (added in schema 12): menu
  /// prices, the amount due, and the VAT in it.
  final int gross;
  final int total;
  final int vat;
  const OrderRow({
    required this.id,
    required this.number,
    required this.businessDate,
    required this.createdAt,
    this.customerName,
    this.customerId,
    this.payLater,
    this.voidReason,
    this.staffId,
    required this.prepStage,
    this.prepAt,
    required this.orderType,
    this.channel,
    this.tableId,
    required this.vatStatus,
    required this.gross,
    required this.total,
    required this.vat,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['number'] = Variable<int>(number);
    map['business_date'] = Variable<String>(businessDate);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || customerName != null) {
      map['customer_name'] = Variable<String>(customerName);
    }
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    if (!nullToAbsent || payLater != null) {
      map['pay_later'] = Variable<String>(payLater);
    }
    if (!nullToAbsent || voidReason != null) {
      map['void_reason'] = Variable<String>(voidReason);
    }
    if (!nullToAbsent || staffId != null) {
      map['staff_id'] = Variable<String>(staffId);
    }
    map['prep_stage'] = Variable<String>(prepStage);
    if (!nullToAbsent || prepAt != null) {
      map['prep_at'] = Variable<DateTime>(prepAt);
    }
    map['order_type'] = Variable<String>(orderType);
    if (!nullToAbsent || channel != null) {
      map['channel'] = Variable<String>(channel);
    }
    if (!nullToAbsent || tableId != null) {
      map['table_id'] = Variable<String>(tableId);
    }
    map['vat_status'] = Variable<String>(vatStatus);
    map['gross'] = Variable<int>(gross);
    map['total'] = Variable<int>(total);
    map['vat'] = Variable<int>(vat);
    return map;
  }

  OrdersCompanion toCompanion(bool nullToAbsent) {
    return OrdersCompanion(
      id: Value(id),
      number: Value(number),
      businessDate: Value(businessDate),
      createdAt: Value(createdAt),
      customerName:
          customerName == null && nullToAbsent
              ? const Value.absent()
              : Value(customerName),
      customerId:
          customerId == null && nullToAbsent
              ? const Value.absent()
              : Value(customerId),
      payLater:
          payLater == null && nullToAbsent
              ? const Value.absent()
              : Value(payLater),
      voidReason:
          voidReason == null && nullToAbsent
              ? const Value.absent()
              : Value(voidReason),
      staffId:
          staffId == null && nullToAbsent
              ? const Value.absent()
              : Value(staffId),
      prepStage: Value(prepStage),
      prepAt:
          prepAt == null && nullToAbsent ? const Value.absent() : Value(prepAt),
      orderType: Value(orderType),
      channel:
          channel == null && nullToAbsent
              ? const Value.absent()
              : Value(channel),
      tableId:
          tableId == null && nullToAbsent
              ? const Value.absent()
              : Value(tableId),
      vatStatus: Value(vatStatus),
      gross: Value(gross),
      total: Value(total),
      vat: Value(vat),
    );
  }

  factory OrderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderRow(
      id: serializer.fromJson<String>(json['id']),
      number: serializer.fromJson<int>(json['number']),
      businessDate: serializer.fromJson<String>(json['businessDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      customerName: serializer.fromJson<String?>(json['customerName']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      payLater: serializer.fromJson<String?>(json['payLater']),
      voidReason: serializer.fromJson<String?>(json['voidReason']),
      staffId: serializer.fromJson<String?>(json['staffId']),
      prepStage: serializer.fromJson<String>(json['prepStage']),
      prepAt: serializer.fromJson<DateTime?>(json['prepAt']),
      orderType: serializer.fromJson<String>(json['orderType']),
      channel: serializer.fromJson<String?>(json['channel']),
      tableId: serializer.fromJson<String?>(json['tableId']),
      vatStatus: serializer.fromJson<String>(json['vatStatus']),
      gross: serializer.fromJson<int>(json['gross']),
      total: serializer.fromJson<int>(json['total']),
      vat: serializer.fromJson<int>(json['vat']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'number': serializer.toJson<int>(number),
      'businessDate': serializer.toJson<String>(businessDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'customerName': serializer.toJson<String?>(customerName),
      'customerId': serializer.toJson<String?>(customerId),
      'payLater': serializer.toJson<String?>(payLater),
      'voidReason': serializer.toJson<String?>(voidReason),
      'staffId': serializer.toJson<String?>(staffId),
      'prepStage': serializer.toJson<String>(prepStage),
      'prepAt': serializer.toJson<DateTime?>(prepAt),
      'orderType': serializer.toJson<String>(orderType),
      'channel': serializer.toJson<String?>(channel),
      'tableId': serializer.toJson<String?>(tableId),
      'vatStatus': serializer.toJson<String>(vatStatus),
      'gross': serializer.toJson<int>(gross),
      'total': serializer.toJson<int>(total),
      'vat': serializer.toJson<int>(vat),
    };
  }

  OrderRow copyWith({
    String? id,
    int? number,
    String? businessDate,
    DateTime? createdAt,
    Value<String?> customerName = const Value.absent(),
    Value<String?> customerId = const Value.absent(),
    Value<String?> payLater = const Value.absent(),
    Value<String?> voidReason = const Value.absent(),
    Value<String?> staffId = const Value.absent(),
    String? prepStage,
    Value<DateTime?> prepAt = const Value.absent(),
    String? orderType,
    Value<String?> channel = const Value.absent(),
    Value<String?> tableId = const Value.absent(),
    String? vatStatus,
    int? gross,
    int? total,
    int? vat,
  }) => OrderRow(
    id: id ?? this.id,
    number: number ?? this.number,
    businessDate: businessDate ?? this.businessDate,
    createdAt: createdAt ?? this.createdAt,
    customerName: customerName.present ? customerName.value : this.customerName,
    customerId: customerId.present ? customerId.value : this.customerId,
    payLater: payLater.present ? payLater.value : this.payLater,
    voidReason: voidReason.present ? voidReason.value : this.voidReason,
    staffId: staffId.present ? staffId.value : this.staffId,
    prepStage: prepStage ?? this.prepStage,
    prepAt: prepAt.present ? prepAt.value : this.prepAt,
    orderType: orderType ?? this.orderType,
    channel: channel.present ? channel.value : this.channel,
    tableId: tableId.present ? tableId.value : this.tableId,
    vatStatus: vatStatus ?? this.vatStatus,
    gross: gross ?? this.gross,
    total: total ?? this.total,
    vat: vat ?? this.vat,
  );
  OrderRow copyWithCompanion(OrdersCompanion data) {
    return OrderRow(
      id: data.id.present ? data.id.value : this.id,
      number: data.number.present ? data.number.value : this.number,
      businessDate:
          data.businessDate.present
              ? data.businessDate.value
              : this.businessDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      customerName:
          data.customerName.present
              ? data.customerName.value
              : this.customerName,
      customerId:
          data.customerId.present ? data.customerId.value : this.customerId,
      payLater: data.payLater.present ? data.payLater.value : this.payLater,
      voidReason:
          data.voidReason.present ? data.voidReason.value : this.voidReason,
      staffId: data.staffId.present ? data.staffId.value : this.staffId,
      prepStage: data.prepStage.present ? data.prepStage.value : this.prepStage,
      prepAt: data.prepAt.present ? data.prepAt.value : this.prepAt,
      orderType: data.orderType.present ? data.orderType.value : this.orderType,
      channel: data.channel.present ? data.channel.value : this.channel,
      tableId: data.tableId.present ? data.tableId.value : this.tableId,
      vatStatus: data.vatStatus.present ? data.vatStatus.value : this.vatStatus,
      gross: data.gross.present ? data.gross.value : this.gross,
      total: data.total.present ? data.total.value : this.total,
      vat: data.vat.present ? data.vat.value : this.vat,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderRow(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('businessDate: $businessDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('customerName: $customerName, ')
          ..write('customerId: $customerId, ')
          ..write('payLater: $payLater, ')
          ..write('voidReason: $voidReason, ')
          ..write('staffId: $staffId, ')
          ..write('prepStage: $prepStage, ')
          ..write('prepAt: $prepAt, ')
          ..write('orderType: $orderType, ')
          ..write('channel: $channel, ')
          ..write('tableId: $tableId, ')
          ..write('vatStatus: $vatStatus, ')
          ..write('gross: $gross, ')
          ..write('total: $total, ')
          ..write('vat: $vat')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    number,
    businessDate,
    createdAt,
    customerName,
    customerId,
    payLater,
    voidReason,
    staffId,
    prepStage,
    prepAt,
    orderType,
    channel,
    tableId,
    vatStatus,
    gross,
    total,
    vat,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderRow &&
          other.id == this.id &&
          other.number == this.number &&
          other.businessDate == this.businessDate &&
          other.createdAt == this.createdAt &&
          other.customerName == this.customerName &&
          other.customerId == this.customerId &&
          other.payLater == this.payLater &&
          other.voidReason == this.voidReason &&
          other.staffId == this.staffId &&
          other.prepStage == this.prepStage &&
          other.prepAt == this.prepAt &&
          other.orderType == this.orderType &&
          other.channel == this.channel &&
          other.tableId == this.tableId &&
          other.vatStatus == this.vatStatus &&
          other.gross == this.gross &&
          other.total == this.total &&
          other.vat == this.vat);
}

class OrdersCompanion extends UpdateCompanion<OrderRow> {
  final Value<String> id;
  final Value<int> number;
  final Value<String> businessDate;
  final Value<DateTime> createdAt;
  final Value<String?> customerName;
  final Value<String?> customerId;
  final Value<String?> payLater;
  final Value<String?> voidReason;
  final Value<String?> staffId;
  final Value<String> prepStage;
  final Value<DateTime?> prepAt;
  final Value<String> orderType;
  final Value<String?> channel;
  final Value<String?> tableId;
  final Value<String> vatStatus;
  final Value<int> gross;
  final Value<int> total;
  final Value<int> vat;
  final Value<int> rowid;
  const OrdersCompanion({
    this.id = const Value.absent(),
    this.number = const Value.absent(),
    this.businessDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.customerName = const Value.absent(),
    this.customerId = const Value.absent(),
    this.payLater = const Value.absent(),
    this.voidReason = const Value.absent(),
    this.staffId = const Value.absent(),
    this.prepStage = const Value.absent(),
    this.prepAt = const Value.absent(),
    this.orderType = const Value.absent(),
    this.channel = const Value.absent(),
    this.tableId = const Value.absent(),
    this.vatStatus = const Value.absent(),
    this.gross = const Value.absent(),
    this.total = const Value.absent(),
    this.vat = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrdersCompanion.insert({
    required String id,
    required int number,
    required String businessDate,
    required DateTime createdAt,
    this.customerName = const Value.absent(),
    this.customerId = const Value.absent(),
    this.payLater = const Value.absent(),
    this.voidReason = const Value.absent(),
    this.staffId = const Value.absent(),
    this.prepStage = const Value.absent(),
    this.prepAt = const Value.absent(),
    this.orderType = const Value.absent(),
    this.channel = const Value.absent(),
    this.tableId = const Value.absent(),
    this.vatStatus = const Value.absent(),
    this.gross = const Value.absent(),
    this.total = const Value.absent(),
    this.vat = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       number = Value(number),
       businessDate = Value(businessDate),
       createdAt = Value(createdAt);
  static Insertable<OrderRow> custom({
    Expression<String>? id,
    Expression<int>? number,
    Expression<String>? businessDate,
    Expression<DateTime>? createdAt,
    Expression<String>? customerName,
    Expression<String>? customerId,
    Expression<String>? payLater,
    Expression<String>? voidReason,
    Expression<String>? staffId,
    Expression<String>? prepStage,
    Expression<DateTime>? prepAt,
    Expression<String>? orderType,
    Expression<String>? channel,
    Expression<String>? tableId,
    Expression<String>? vatStatus,
    Expression<int>? gross,
    Expression<int>? total,
    Expression<int>? vat,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (number != null) 'number': number,
      if (businessDate != null) 'business_date': businessDate,
      if (createdAt != null) 'created_at': createdAt,
      if (customerName != null) 'customer_name': customerName,
      if (customerId != null) 'customer_id': customerId,
      if (payLater != null) 'pay_later': payLater,
      if (voidReason != null) 'void_reason': voidReason,
      if (staffId != null) 'staff_id': staffId,
      if (prepStage != null) 'prep_stage': prepStage,
      if (prepAt != null) 'prep_at': prepAt,
      if (orderType != null) 'order_type': orderType,
      if (channel != null) 'channel': channel,
      if (tableId != null) 'table_id': tableId,
      if (vatStatus != null) 'vat_status': vatStatus,
      if (gross != null) 'gross': gross,
      if (total != null) 'total': total,
      if (vat != null) 'vat': vat,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrdersCompanion copyWith({
    Value<String>? id,
    Value<int>? number,
    Value<String>? businessDate,
    Value<DateTime>? createdAt,
    Value<String?>? customerName,
    Value<String?>? customerId,
    Value<String?>? payLater,
    Value<String?>? voidReason,
    Value<String?>? staffId,
    Value<String>? prepStage,
    Value<DateTime?>? prepAt,
    Value<String>? orderType,
    Value<String?>? channel,
    Value<String?>? tableId,
    Value<String>? vatStatus,
    Value<int>? gross,
    Value<int>? total,
    Value<int>? vat,
    Value<int>? rowid,
  }) {
    return OrdersCompanion(
      id: id ?? this.id,
      number: number ?? this.number,
      businessDate: businessDate ?? this.businessDate,
      createdAt: createdAt ?? this.createdAt,
      customerName: customerName ?? this.customerName,
      customerId: customerId ?? this.customerId,
      payLater: payLater ?? this.payLater,
      voidReason: voidReason ?? this.voidReason,
      staffId: staffId ?? this.staffId,
      prepStage: prepStage ?? this.prepStage,
      prepAt: prepAt ?? this.prepAt,
      orderType: orderType ?? this.orderType,
      channel: channel ?? this.channel,
      tableId: tableId ?? this.tableId,
      vatStatus: vatStatus ?? this.vatStatus,
      gross: gross ?? this.gross,
      total: total ?? this.total,
      vat: vat ?? this.vat,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (businessDate.present) {
      map['business_date'] = Variable<String>(businessDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (customerName.present) {
      map['customer_name'] = Variable<String>(customerName.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (payLater.present) {
      map['pay_later'] = Variable<String>(payLater.value);
    }
    if (voidReason.present) {
      map['void_reason'] = Variable<String>(voidReason.value);
    }
    if (staffId.present) {
      map['staff_id'] = Variable<String>(staffId.value);
    }
    if (prepStage.present) {
      map['prep_stage'] = Variable<String>(prepStage.value);
    }
    if (prepAt.present) {
      map['prep_at'] = Variable<DateTime>(prepAt.value);
    }
    if (orderType.present) {
      map['order_type'] = Variable<String>(orderType.value);
    }
    if (channel.present) {
      map['channel'] = Variable<String>(channel.value);
    }
    if (tableId.present) {
      map['table_id'] = Variable<String>(tableId.value);
    }
    if (vatStatus.present) {
      map['vat_status'] = Variable<String>(vatStatus.value);
    }
    if (gross.present) {
      map['gross'] = Variable<int>(gross.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (vat.present) {
      map['vat'] = Variable<int>(vat.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrdersCompanion(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('businessDate: $businessDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('customerName: $customerName, ')
          ..write('customerId: $customerId, ')
          ..write('payLater: $payLater, ')
          ..write('voidReason: $voidReason, ')
          ..write('staffId: $staffId, ')
          ..write('prepStage: $prepStage, ')
          ..write('prepAt: $prepAt, ')
          ..write('orderType: $orderType, ')
          ..write('channel: $channel, ')
          ..write('tableId: $tableId, ')
          ..write('vatStatus: $vatStatus, ')
          ..write('gross: $gross, ')
          ..write('total: $total, ')
          ..write('vat: $vat, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrderLinesTable extends OrderLines
    with TableInfo<$OrderLinesTable, OrderLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderLinesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES orders (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemNameMeta = const VerificationMeta(
    'itemName',
  );
  @override
  late final GeneratedColumn<String> itemName = GeneratedColumn<String>(
    'item_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stationMeta = const VerificationMeta(
    'station',
  );
  @override
  late final GeneratedColumn<String> station = GeneratedColumn<String>(
    'station',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantIdMeta = const VerificationMeta(
    'variantId',
  );
  @override
  late final GeneratedColumn<String> variantId = GeneratedColumn<String>(
    'variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantNameMeta = const VerificationMeta(
    'variantName',
  );
  @override
  late final GeneratedColumn<String> variantName = GeneratedColumn<String>(
    'variant_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantPriceMeta = const VerificationMeta(
    'variantPrice',
  );
  @override
  late final GeneratedColumn<int> variantPrice = GeneratedColumn<int>(
    'variant_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _netMeta = const VerificationMeta('net');
  @override
  late final GeneratedColumn<int> net = GeneratedColumn<int>(
    'net',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _usedMeta = const VerificationMeta('used');
  @override
  late final GeneratedColumn<String> used = GeneratedColumn<String>(
    'used',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<int> cost = GeneratedColumn<int>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    orderId,
    position,
    itemId,
    itemName,
    categoryId,
    station,
    variantId,
    variantName,
    variantPrice,
    quantity,
    net,
    used,
    cost,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('item_name')) {
      context.handle(
        _itemNameMeta,
        itemName.isAcceptableOrUnknown(data['item_name']!, _itemNameMeta),
      );
    } else if (isInserting) {
      context.missing(_itemNameMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('station')) {
      context.handle(
        _stationMeta,
        station.isAcceptableOrUnknown(data['station']!, _stationMeta),
      );
    } else if (isInserting) {
      context.missing(_stationMeta);
    }
    if (data.containsKey('variant_id')) {
      context.handle(
        _variantIdMeta,
        variantId.isAcceptableOrUnknown(data['variant_id']!, _variantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_variantIdMeta);
    }
    if (data.containsKey('variant_name')) {
      context.handle(
        _variantNameMeta,
        variantName.isAcceptableOrUnknown(
          data['variant_name']!,
          _variantNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_variantNameMeta);
    }
    if (data.containsKey('variant_price')) {
      context.handle(
        _variantPriceMeta,
        variantPrice.isAcceptableOrUnknown(
          data['variant_price']!,
          _variantPriceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_variantPriceMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('net')) {
      context.handle(
        _netMeta,
        net.isAcceptableOrUnknown(data['net']!, _netMeta),
      );
    }
    if (data.containsKey('used')) {
      context.handle(
        _usedMeta,
        used.isAcceptableOrUnknown(data['used']!, _usedMeta),
      );
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OrderLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderLineRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      orderId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}order_id'],
          )!,
      position:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}position'],
          )!,
      itemId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}item_id'],
          )!,
      itemName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}item_name'],
          )!,
      categoryId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}category_id'],
          )!,
      station:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}station'],
          )!,
      variantId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}variant_id'],
          )!,
      variantName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}variant_name'],
          )!,
      variantPrice:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}variant_price'],
          )!,
      quantity:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}quantity'],
          )!,
      net:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}net'],
          )!,
      used: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}used'],
      ),
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $OrderLinesTable createAlias(String alias) {
    return $OrderLinesTable(attachedDatabase, alias);
  }
}

class OrderLineRow extends DataClass implements Insertable<OrderLineRow> {
  final int id;
  final String orderId;
  final int position;
  final String itemId;
  final String itemName;
  final String categoryId;
  final String station;
  final String variantId;
  final String variantName;
  final int variantPrice;
  final int quantity;

  /// The line's share of the order's total (added in schema 12).
  final int net;

  /// What the line used, as {ingredient: [amount, value]}, and what it
  /// cost to make when that was fully known (added in schema 13).
  final String? used;
  final int? cost;
  final String? note;
  const OrderLineRow({
    required this.id,
    required this.orderId,
    required this.position,
    required this.itemId,
    required this.itemName,
    required this.categoryId,
    required this.station,
    required this.variantId,
    required this.variantName,
    required this.variantPrice,
    required this.quantity,
    required this.net,
    this.used,
    this.cost,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['order_id'] = Variable<String>(orderId);
    map['position'] = Variable<int>(position);
    map['item_id'] = Variable<String>(itemId);
    map['item_name'] = Variable<String>(itemName);
    map['category_id'] = Variable<String>(categoryId);
    map['station'] = Variable<String>(station);
    map['variant_id'] = Variable<String>(variantId);
    map['variant_name'] = Variable<String>(variantName);
    map['variant_price'] = Variable<int>(variantPrice);
    map['quantity'] = Variable<int>(quantity);
    map['net'] = Variable<int>(net);
    if (!nullToAbsent || used != null) {
      map['used'] = Variable<String>(used);
    }
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<int>(cost);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  OrderLinesCompanion toCompanion(bool nullToAbsent) {
    return OrderLinesCompanion(
      id: Value(id),
      orderId: Value(orderId),
      position: Value(position),
      itemId: Value(itemId),
      itemName: Value(itemName),
      categoryId: Value(categoryId),
      station: Value(station),
      variantId: Value(variantId),
      variantName: Value(variantName),
      variantPrice: Value(variantPrice),
      quantity: Value(quantity),
      net: Value(net),
      used: used == null && nullToAbsent ? const Value.absent() : Value(used),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory OrderLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderLineRow(
      id: serializer.fromJson<int>(json['id']),
      orderId: serializer.fromJson<String>(json['orderId']),
      position: serializer.fromJson<int>(json['position']),
      itemId: serializer.fromJson<String>(json['itemId']),
      itemName: serializer.fromJson<String>(json['itemName']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      station: serializer.fromJson<String>(json['station']),
      variantId: serializer.fromJson<String>(json['variantId']),
      variantName: serializer.fromJson<String>(json['variantName']),
      variantPrice: serializer.fromJson<int>(json['variantPrice']),
      quantity: serializer.fromJson<int>(json['quantity']),
      net: serializer.fromJson<int>(json['net']),
      used: serializer.fromJson<String?>(json['used']),
      cost: serializer.fromJson<int?>(json['cost']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'orderId': serializer.toJson<String>(orderId),
      'position': serializer.toJson<int>(position),
      'itemId': serializer.toJson<String>(itemId),
      'itemName': serializer.toJson<String>(itemName),
      'categoryId': serializer.toJson<String>(categoryId),
      'station': serializer.toJson<String>(station),
      'variantId': serializer.toJson<String>(variantId),
      'variantName': serializer.toJson<String>(variantName),
      'variantPrice': serializer.toJson<int>(variantPrice),
      'quantity': serializer.toJson<int>(quantity),
      'net': serializer.toJson<int>(net),
      'used': serializer.toJson<String?>(used),
      'cost': serializer.toJson<int?>(cost),
      'note': serializer.toJson<String?>(note),
    };
  }

  OrderLineRow copyWith({
    int? id,
    String? orderId,
    int? position,
    String? itemId,
    String? itemName,
    String? categoryId,
    String? station,
    String? variantId,
    String? variantName,
    int? variantPrice,
    int? quantity,
    int? net,
    Value<String?> used = const Value.absent(),
    Value<int?> cost = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => OrderLineRow(
    id: id ?? this.id,
    orderId: orderId ?? this.orderId,
    position: position ?? this.position,
    itemId: itemId ?? this.itemId,
    itemName: itemName ?? this.itemName,
    categoryId: categoryId ?? this.categoryId,
    station: station ?? this.station,
    variantId: variantId ?? this.variantId,
    variantName: variantName ?? this.variantName,
    variantPrice: variantPrice ?? this.variantPrice,
    quantity: quantity ?? this.quantity,
    net: net ?? this.net,
    used: used.present ? used.value : this.used,
    cost: cost.present ? cost.value : this.cost,
    note: note.present ? note.value : this.note,
  );
  OrderLineRow copyWithCompanion(OrderLinesCompanion data) {
    return OrderLineRow(
      id: data.id.present ? data.id.value : this.id,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      position: data.position.present ? data.position.value : this.position,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      itemName: data.itemName.present ? data.itemName.value : this.itemName,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      station: data.station.present ? data.station.value : this.station,
      variantId: data.variantId.present ? data.variantId.value : this.variantId,
      variantName:
          data.variantName.present ? data.variantName.value : this.variantName,
      variantPrice:
          data.variantPrice.present
              ? data.variantPrice.value
              : this.variantPrice,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      net: data.net.present ? data.net.value : this.net,
      used: data.used.present ? data.used.value : this.used,
      cost: data.cost.present ? data.cost.value : this.cost,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderLineRow(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('position: $position, ')
          ..write('itemId: $itemId, ')
          ..write('itemName: $itemName, ')
          ..write('categoryId: $categoryId, ')
          ..write('station: $station, ')
          ..write('variantId: $variantId, ')
          ..write('variantName: $variantName, ')
          ..write('variantPrice: $variantPrice, ')
          ..write('quantity: $quantity, ')
          ..write('net: $net, ')
          ..write('used: $used, ')
          ..write('cost: $cost, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    orderId,
    position,
    itemId,
    itemName,
    categoryId,
    station,
    variantId,
    variantName,
    variantPrice,
    quantity,
    net,
    used,
    cost,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderLineRow &&
          other.id == this.id &&
          other.orderId == this.orderId &&
          other.position == this.position &&
          other.itemId == this.itemId &&
          other.itemName == this.itemName &&
          other.categoryId == this.categoryId &&
          other.station == this.station &&
          other.variantId == this.variantId &&
          other.variantName == this.variantName &&
          other.variantPrice == this.variantPrice &&
          other.quantity == this.quantity &&
          other.net == this.net &&
          other.used == this.used &&
          other.cost == this.cost &&
          other.note == this.note);
}

class OrderLinesCompanion extends UpdateCompanion<OrderLineRow> {
  final Value<int> id;
  final Value<String> orderId;
  final Value<int> position;
  final Value<String> itemId;
  final Value<String> itemName;
  final Value<String> categoryId;
  final Value<String> station;
  final Value<String> variantId;
  final Value<String> variantName;
  final Value<int> variantPrice;
  final Value<int> quantity;
  final Value<int> net;
  final Value<String?> used;
  final Value<int?> cost;
  final Value<String?> note;
  const OrderLinesCompanion({
    this.id = const Value.absent(),
    this.orderId = const Value.absent(),
    this.position = const Value.absent(),
    this.itemId = const Value.absent(),
    this.itemName = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.station = const Value.absent(),
    this.variantId = const Value.absent(),
    this.variantName = const Value.absent(),
    this.variantPrice = const Value.absent(),
    this.quantity = const Value.absent(),
    this.net = const Value.absent(),
    this.used = const Value.absent(),
    this.cost = const Value.absent(),
    this.note = const Value.absent(),
  });
  OrderLinesCompanion.insert({
    this.id = const Value.absent(),
    required String orderId,
    required int position,
    required String itemId,
    required String itemName,
    required String categoryId,
    required String station,
    required String variantId,
    required String variantName,
    required int variantPrice,
    required int quantity,
    this.net = const Value.absent(),
    this.used = const Value.absent(),
    this.cost = const Value.absent(),
    this.note = const Value.absent(),
  }) : orderId = Value(orderId),
       position = Value(position),
       itemId = Value(itemId),
       itemName = Value(itemName),
       categoryId = Value(categoryId),
       station = Value(station),
       variantId = Value(variantId),
       variantName = Value(variantName),
       variantPrice = Value(variantPrice),
       quantity = Value(quantity);
  static Insertable<OrderLineRow> custom({
    Expression<int>? id,
    Expression<String>? orderId,
    Expression<int>? position,
    Expression<String>? itemId,
    Expression<String>? itemName,
    Expression<String>? categoryId,
    Expression<String>? station,
    Expression<String>? variantId,
    Expression<String>? variantName,
    Expression<int>? variantPrice,
    Expression<int>? quantity,
    Expression<int>? net,
    Expression<String>? used,
    Expression<int>? cost,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (orderId != null) 'order_id': orderId,
      if (position != null) 'position': position,
      if (itemId != null) 'item_id': itemId,
      if (itemName != null) 'item_name': itemName,
      if (categoryId != null) 'category_id': categoryId,
      if (station != null) 'station': station,
      if (variantId != null) 'variant_id': variantId,
      if (variantName != null) 'variant_name': variantName,
      if (variantPrice != null) 'variant_price': variantPrice,
      if (quantity != null) 'quantity': quantity,
      if (net != null) 'net': net,
      if (used != null) 'used': used,
      if (cost != null) 'cost': cost,
      if (note != null) 'note': note,
    });
  }

  OrderLinesCompanion copyWith({
    Value<int>? id,
    Value<String>? orderId,
    Value<int>? position,
    Value<String>? itemId,
    Value<String>? itemName,
    Value<String>? categoryId,
    Value<String>? station,
    Value<String>? variantId,
    Value<String>? variantName,
    Value<int>? variantPrice,
    Value<int>? quantity,
    Value<int>? net,
    Value<String?>? used,
    Value<int?>? cost,
    Value<String?>? note,
  }) {
    return OrderLinesCompanion(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      position: position ?? this.position,
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      categoryId: categoryId ?? this.categoryId,
      station: station ?? this.station,
      variantId: variantId ?? this.variantId,
      variantName: variantName ?? this.variantName,
      variantPrice: variantPrice ?? this.variantPrice,
      quantity: quantity ?? this.quantity,
      net: net ?? this.net,
      used: used ?? this.used,
      cost: cost ?? this.cost,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (itemName.present) {
      map['item_name'] = Variable<String>(itemName.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (station.present) {
      map['station'] = Variable<String>(station.value);
    }
    if (variantId.present) {
      map['variant_id'] = Variable<String>(variantId.value);
    }
    if (variantName.present) {
      map['variant_name'] = Variable<String>(variantName.value);
    }
    if (variantPrice.present) {
      map['variant_price'] = Variable<int>(variantPrice.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (net.present) {
      map['net'] = Variable<int>(net.value);
    }
    if (used.present) {
      map['used'] = Variable<String>(used.value);
    }
    if (cost.present) {
      map['cost'] = Variable<int>(cost.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderLinesCompanion(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('position: $position, ')
          ..write('itemId: $itemId, ')
          ..write('itemName: $itemName, ')
          ..write('categoryId: $categoryId, ')
          ..write('station: $station, ')
          ..write('variantId: $variantId, ')
          ..write('variantName: $variantName, ')
          ..write('variantPrice: $variantPrice, ')
          ..write('quantity: $quantity, ')
          ..write('net: $net, ')
          ..write('used: $used, ')
          ..write('cost: $cost, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $LineModifiersTable extends LineModifiers
    with TableInfo<$LineModifiersTable, LineModifierRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LineModifiersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _lineIdMeta = const VerificationMeta('lineId');
  @override
  late final GeneratedColumn<int> lineId = GeneratedColumn<int>(
    'line_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES order_lines (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifierIdMeta = const VerificationMeta(
    'modifierId',
  );
  @override
  late final GeneratedColumn<String> modifierId = GeneratedColumn<String>(
    'modifier_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lineId,
    position,
    modifierId,
    name,
    price,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'line_modifiers';
  @override
  VerificationContext validateIntegrity(
    Insertable<LineModifierRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('line_id')) {
      context.handle(
        _lineIdMeta,
        lineId.isAcceptableOrUnknown(data['line_id']!, _lineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lineIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('modifier_id')) {
      context.handle(
        _modifierIdMeta,
        modifierId.isAcceptableOrUnknown(data['modifier_id']!, _modifierIdMeta),
      );
    } else if (isInserting) {
      context.missing(_modifierIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LineModifierRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LineModifierRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      lineId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}line_id'],
          )!,
      position:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}position'],
          )!,
      modifierId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}modifier_id'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      price:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}price'],
          )!,
    );
  }

  @override
  $LineModifiersTable createAlias(String alias) {
    return $LineModifiersTable(attachedDatabase, alias);
  }
}

class LineModifierRow extends DataClass implements Insertable<LineModifierRow> {
  final int id;
  final int lineId;
  final int position;
  final String modifierId;
  final String name;
  final int price;
  const LineModifierRow({
    required this.id,
    required this.lineId,
    required this.position,
    required this.modifierId,
    required this.name,
    required this.price,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['line_id'] = Variable<int>(lineId);
    map['position'] = Variable<int>(position);
    map['modifier_id'] = Variable<String>(modifierId);
    map['name'] = Variable<String>(name);
    map['price'] = Variable<int>(price);
    return map;
  }

  LineModifiersCompanion toCompanion(bool nullToAbsent) {
    return LineModifiersCompanion(
      id: Value(id),
      lineId: Value(lineId),
      position: Value(position),
      modifierId: Value(modifierId),
      name: Value(name),
      price: Value(price),
    );
  }

  factory LineModifierRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LineModifierRow(
      id: serializer.fromJson<int>(json['id']),
      lineId: serializer.fromJson<int>(json['lineId']),
      position: serializer.fromJson<int>(json['position']),
      modifierId: serializer.fromJson<String>(json['modifierId']),
      name: serializer.fromJson<String>(json['name']),
      price: serializer.fromJson<int>(json['price']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lineId': serializer.toJson<int>(lineId),
      'position': serializer.toJson<int>(position),
      'modifierId': serializer.toJson<String>(modifierId),
      'name': serializer.toJson<String>(name),
      'price': serializer.toJson<int>(price),
    };
  }

  LineModifierRow copyWith({
    int? id,
    int? lineId,
    int? position,
    String? modifierId,
    String? name,
    int? price,
  }) => LineModifierRow(
    id: id ?? this.id,
    lineId: lineId ?? this.lineId,
    position: position ?? this.position,
    modifierId: modifierId ?? this.modifierId,
    name: name ?? this.name,
    price: price ?? this.price,
  );
  LineModifierRow copyWithCompanion(LineModifiersCompanion data) {
    return LineModifierRow(
      id: data.id.present ? data.id.value : this.id,
      lineId: data.lineId.present ? data.lineId.value : this.lineId,
      position: data.position.present ? data.position.value : this.position,
      modifierId:
          data.modifierId.present ? data.modifierId.value : this.modifierId,
      name: data.name.present ? data.name.value : this.name,
      price: data.price.present ? data.price.value : this.price,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LineModifierRow(')
          ..write('id: $id, ')
          ..write('lineId: $lineId, ')
          ..write('position: $position, ')
          ..write('modifierId: $modifierId, ')
          ..write('name: $name, ')
          ..write('price: $price')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, lineId, position, modifierId, name, price);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LineModifierRow &&
          other.id == this.id &&
          other.lineId == this.lineId &&
          other.position == this.position &&
          other.modifierId == this.modifierId &&
          other.name == this.name &&
          other.price == this.price);
}

class LineModifiersCompanion extends UpdateCompanion<LineModifierRow> {
  final Value<int> id;
  final Value<int> lineId;
  final Value<int> position;
  final Value<String> modifierId;
  final Value<String> name;
  final Value<int> price;
  const LineModifiersCompanion({
    this.id = const Value.absent(),
    this.lineId = const Value.absent(),
    this.position = const Value.absent(),
    this.modifierId = const Value.absent(),
    this.name = const Value.absent(),
    this.price = const Value.absent(),
  });
  LineModifiersCompanion.insert({
    this.id = const Value.absent(),
    required int lineId,
    required int position,
    required String modifierId,
    required String name,
    required int price,
  }) : lineId = Value(lineId),
       position = Value(position),
       modifierId = Value(modifierId),
       name = Value(name),
       price = Value(price);
  static Insertable<LineModifierRow> custom({
    Expression<int>? id,
    Expression<int>? lineId,
    Expression<int>? position,
    Expression<String>? modifierId,
    Expression<String>? name,
    Expression<int>? price,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lineId != null) 'line_id': lineId,
      if (position != null) 'position': position,
      if (modifierId != null) 'modifier_id': modifierId,
      if (name != null) 'name': name,
      if (price != null) 'price': price,
    });
  }

  LineModifiersCompanion copyWith({
    Value<int>? id,
    Value<int>? lineId,
    Value<int>? position,
    Value<String>? modifierId,
    Value<String>? name,
    Value<int>? price,
  }) {
    return LineModifiersCompanion(
      id: id ?? this.id,
      lineId: lineId ?? this.lineId,
      position: position ?? this.position,
      modifierId: modifierId ?? this.modifierId,
      name: name ?? this.name,
      price: price ?? this.price,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lineId.present) {
      map['line_id'] = Variable<int>(lineId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (modifierId.present) {
      map['modifier_id'] = Variable<String>(modifierId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LineModifiersCompanion(')
          ..write('id: $id, ')
          ..write('lineId: $lineId, ')
          ..write('position: $position, ')
          ..write('modifierId: $modifierId, ')
          ..write('name: $name, ')
          ..write('price: $price')
          ..write(')'))
        .toString();
  }
}

class $PaymentsTable extends Payments
    with TableInfo<$PaymentsTable, PaymentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES orders (id)',
    ),
  );
  static const VerificationMeta _methodIdMeta = const VerificationMeta(
    'methodId',
  );
  @override
  late final GeneratedColumn<String> methodId = GeneratedColumn<String>(
    'method_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodNameMeta = const VerificationMeta(
    'methodName',
  );
  @override
  late final GeneratedColumn<String> methodName = GeneratedColumn<String>(
    'method_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodKindMeta = const VerificationMeta(
    'methodKind',
  );
  @override
  late final GeneratedColumn<String> methodKind = GeneratedColumn<String>(
    'method_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feeBasisPointsMeta = const VerificationMeta(
    'feeBasisPoints',
  );
  @override
  late final GeneratedColumn<int> feeBasisPoints = GeneratedColumn<int>(
    'fee_basis_points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenderedMeta = const VerificationMeta(
    'tendered',
  );
  @override
  late final GeneratedColumn<int> tendered = GeneratedColumn<int>(
    'tendered',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _staffIdMeta = const VerificationMeta(
    'staffId',
  );
  @override
  late final GeneratedColumn<String> staffId = GeneratedColumn<String>(
    'staff_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verifiedMeta = const VerificationMeta(
    'verified',
  );
  @override
  late final GeneratedColumn<bool> verified = GeneratedColumn<bool>(
    'verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("verified" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    orderId,
    methodId,
    methodName,
    methodKind,
    feeBasisPoints,
    amount,
    tendered,
    at,
    reference,
    staffId,
    verified,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaymentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('method_id')) {
      context.handle(
        _methodIdMeta,
        methodId.isAcceptableOrUnknown(data['method_id']!, _methodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_methodIdMeta);
    }
    if (data.containsKey('method_name')) {
      context.handle(
        _methodNameMeta,
        methodName.isAcceptableOrUnknown(data['method_name']!, _methodNameMeta),
      );
    } else if (isInserting) {
      context.missing(_methodNameMeta);
    }
    if (data.containsKey('method_kind')) {
      context.handle(
        _methodKindMeta,
        methodKind.isAcceptableOrUnknown(data['method_kind']!, _methodKindMeta),
      );
    } else if (isInserting) {
      context.missing(_methodKindMeta);
    }
    if (data.containsKey('fee_basis_points')) {
      context.handle(
        _feeBasisPointsMeta,
        feeBasisPoints.isAcceptableOrUnknown(
          data['fee_basis_points']!,
          _feeBasisPointsMeta,
        ),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('tendered')) {
      context.handle(
        _tenderedMeta,
        tendered.isAcceptableOrUnknown(data['tendered']!, _tenderedMeta),
      );
    } else if (isInserting) {
      context.missing(_tenderedMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('staff_id')) {
      context.handle(
        _staffIdMeta,
        staffId.isAcceptableOrUnknown(data['staff_id']!, _staffIdMeta),
      );
    }
    if (data.containsKey('verified')) {
      context.handle(
        _verifiedMeta,
        verified.isAcceptableOrUnknown(data['verified']!, _verifiedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      orderId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}order_id'],
          )!,
      methodId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}method_id'],
          )!,
      methodName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}method_name'],
          )!,
      methodKind:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}method_kind'],
          )!,
      feeBasisPoints:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}fee_basis_points'],
          )!,
      amount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}amount'],
          )!,
      tendered:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}tendered'],
          )!,
      at:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}at'],
          )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      staffId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staff_id'],
      ),
      verified:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}verified'],
          )!,
    );
  }

  @override
  $PaymentsTable createAlias(String alias) {
    return $PaymentsTable(attachedDatabase, alias);
  }
}

class PaymentRow extends DataClass implements Insertable<PaymentRow> {
  final String id;
  final String orderId;
  final String methodId;
  final String methodName;
  final String methodKind;
  final int feeBasisPoints;
  final int amount;
  final int tendered;
  final DateTime at;
  final String? reference;
  final String? staffId;
  final bool verified;
  const PaymentRow({
    required this.id,
    required this.orderId,
    required this.methodId,
    required this.methodName,
    required this.methodKind,
    required this.feeBasisPoints,
    required this.amount,
    required this.tendered,
    required this.at,
    this.reference,
    this.staffId,
    required this.verified,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['order_id'] = Variable<String>(orderId);
    map['method_id'] = Variable<String>(methodId);
    map['method_name'] = Variable<String>(methodName);
    map['method_kind'] = Variable<String>(methodKind);
    map['fee_basis_points'] = Variable<int>(feeBasisPoints);
    map['amount'] = Variable<int>(amount);
    map['tendered'] = Variable<int>(tendered);
    map['at'] = Variable<DateTime>(at);
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    if (!nullToAbsent || staffId != null) {
      map['staff_id'] = Variable<String>(staffId);
    }
    map['verified'] = Variable<bool>(verified);
    return map;
  }

  PaymentsCompanion toCompanion(bool nullToAbsent) {
    return PaymentsCompanion(
      id: Value(id),
      orderId: Value(orderId),
      methodId: Value(methodId),
      methodName: Value(methodName),
      methodKind: Value(methodKind),
      feeBasisPoints: Value(feeBasisPoints),
      amount: Value(amount),
      tendered: Value(tendered),
      at: Value(at),
      reference:
          reference == null && nullToAbsent
              ? const Value.absent()
              : Value(reference),
      staffId:
          staffId == null && nullToAbsent
              ? const Value.absent()
              : Value(staffId),
      verified: Value(verified),
    );
  }

  factory PaymentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentRow(
      id: serializer.fromJson<String>(json['id']),
      orderId: serializer.fromJson<String>(json['orderId']),
      methodId: serializer.fromJson<String>(json['methodId']),
      methodName: serializer.fromJson<String>(json['methodName']),
      methodKind: serializer.fromJson<String>(json['methodKind']),
      feeBasisPoints: serializer.fromJson<int>(json['feeBasisPoints']),
      amount: serializer.fromJson<int>(json['amount']),
      tendered: serializer.fromJson<int>(json['tendered']),
      at: serializer.fromJson<DateTime>(json['at']),
      reference: serializer.fromJson<String?>(json['reference']),
      staffId: serializer.fromJson<String?>(json['staffId']),
      verified: serializer.fromJson<bool>(json['verified']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'orderId': serializer.toJson<String>(orderId),
      'methodId': serializer.toJson<String>(methodId),
      'methodName': serializer.toJson<String>(methodName),
      'methodKind': serializer.toJson<String>(methodKind),
      'feeBasisPoints': serializer.toJson<int>(feeBasisPoints),
      'amount': serializer.toJson<int>(amount),
      'tendered': serializer.toJson<int>(tendered),
      'at': serializer.toJson<DateTime>(at),
      'reference': serializer.toJson<String?>(reference),
      'staffId': serializer.toJson<String?>(staffId),
      'verified': serializer.toJson<bool>(verified),
    };
  }

  PaymentRow copyWith({
    String? id,
    String? orderId,
    String? methodId,
    String? methodName,
    String? methodKind,
    int? feeBasisPoints,
    int? amount,
    int? tendered,
    DateTime? at,
    Value<String?> reference = const Value.absent(),
    Value<String?> staffId = const Value.absent(),
    bool? verified,
  }) => PaymentRow(
    id: id ?? this.id,
    orderId: orderId ?? this.orderId,
    methodId: methodId ?? this.methodId,
    methodName: methodName ?? this.methodName,
    methodKind: methodKind ?? this.methodKind,
    feeBasisPoints: feeBasisPoints ?? this.feeBasisPoints,
    amount: amount ?? this.amount,
    tendered: tendered ?? this.tendered,
    at: at ?? this.at,
    reference: reference.present ? reference.value : this.reference,
    staffId: staffId.present ? staffId.value : this.staffId,
    verified: verified ?? this.verified,
  );
  PaymentRow copyWithCompanion(PaymentsCompanion data) {
    return PaymentRow(
      id: data.id.present ? data.id.value : this.id,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      methodId: data.methodId.present ? data.methodId.value : this.methodId,
      methodName:
          data.methodName.present ? data.methodName.value : this.methodName,
      methodKind:
          data.methodKind.present ? data.methodKind.value : this.methodKind,
      feeBasisPoints:
          data.feeBasisPoints.present
              ? data.feeBasisPoints.value
              : this.feeBasisPoints,
      amount: data.amount.present ? data.amount.value : this.amount,
      tendered: data.tendered.present ? data.tendered.value : this.tendered,
      at: data.at.present ? data.at.value : this.at,
      reference: data.reference.present ? data.reference.value : this.reference,
      staffId: data.staffId.present ? data.staffId.value : this.staffId,
      verified: data.verified.present ? data.verified.value : this.verified,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentRow(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('methodId: $methodId, ')
          ..write('methodName: $methodName, ')
          ..write('methodKind: $methodKind, ')
          ..write('feeBasisPoints: $feeBasisPoints, ')
          ..write('amount: $amount, ')
          ..write('tendered: $tendered, ')
          ..write('at: $at, ')
          ..write('reference: $reference, ')
          ..write('staffId: $staffId, ')
          ..write('verified: $verified')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    orderId,
    methodId,
    methodName,
    methodKind,
    feeBasisPoints,
    amount,
    tendered,
    at,
    reference,
    staffId,
    verified,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentRow &&
          other.id == this.id &&
          other.orderId == this.orderId &&
          other.methodId == this.methodId &&
          other.methodName == this.methodName &&
          other.methodKind == this.methodKind &&
          other.feeBasisPoints == this.feeBasisPoints &&
          other.amount == this.amount &&
          other.tendered == this.tendered &&
          other.at == this.at &&
          other.reference == this.reference &&
          other.staffId == this.staffId &&
          other.verified == this.verified);
}

class PaymentsCompanion extends UpdateCompanion<PaymentRow> {
  final Value<String> id;
  final Value<String> orderId;
  final Value<String> methodId;
  final Value<String> methodName;
  final Value<String> methodKind;
  final Value<int> feeBasisPoints;
  final Value<int> amount;
  final Value<int> tendered;
  final Value<DateTime> at;
  final Value<String?> reference;
  final Value<String?> staffId;
  final Value<bool> verified;
  final Value<int> rowid;
  const PaymentsCompanion({
    this.id = const Value.absent(),
    this.orderId = const Value.absent(),
    this.methodId = const Value.absent(),
    this.methodName = const Value.absent(),
    this.methodKind = const Value.absent(),
    this.feeBasisPoints = const Value.absent(),
    this.amount = const Value.absent(),
    this.tendered = const Value.absent(),
    this.at = const Value.absent(),
    this.reference = const Value.absent(),
    this.staffId = const Value.absent(),
    this.verified = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentsCompanion.insert({
    required String id,
    required String orderId,
    required String methodId,
    required String methodName,
    required String methodKind,
    this.feeBasisPoints = const Value.absent(),
    required int amount,
    required int tendered,
    required DateTime at,
    this.reference = const Value.absent(),
    this.staffId = const Value.absent(),
    this.verified = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       orderId = Value(orderId),
       methodId = Value(methodId),
       methodName = Value(methodName),
       methodKind = Value(methodKind),
       amount = Value(amount),
       tendered = Value(tendered),
       at = Value(at);
  static Insertable<PaymentRow> custom({
    Expression<String>? id,
    Expression<String>? orderId,
    Expression<String>? methodId,
    Expression<String>? methodName,
    Expression<String>? methodKind,
    Expression<int>? feeBasisPoints,
    Expression<int>? amount,
    Expression<int>? tendered,
    Expression<DateTime>? at,
    Expression<String>? reference,
    Expression<String>? staffId,
    Expression<bool>? verified,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (orderId != null) 'order_id': orderId,
      if (methodId != null) 'method_id': methodId,
      if (methodName != null) 'method_name': methodName,
      if (methodKind != null) 'method_kind': methodKind,
      if (feeBasisPoints != null) 'fee_basis_points': feeBasisPoints,
      if (amount != null) 'amount': amount,
      if (tendered != null) 'tendered': tendered,
      if (at != null) 'at': at,
      if (reference != null) 'reference': reference,
      if (staffId != null) 'staff_id': staffId,
      if (verified != null) 'verified': verified,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentsCompanion copyWith({
    Value<String>? id,
    Value<String>? orderId,
    Value<String>? methodId,
    Value<String>? methodName,
    Value<String>? methodKind,
    Value<int>? feeBasisPoints,
    Value<int>? amount,
    Value<int>? tendered,
    Value<DateTime>? at,
    Value<String?>? reference,
    Value<String?>? staffId,
    Value<bool>? verified,
    Value<int>? rowid,
  }) {
    return PaymentsCompanion(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      methodId: methodId ?? this.methodId,
      methodName: methodName ?? this.methodName,
      methodKind: methodKind ?? this.methodKind,
      feeBasisPoints: feeBasisPoints ?? this.feeBasisPoints,
      amount: amount ?? this.amount,
      tendered: tendered ?? this.tendered,
      at: at ?? this.at,
      reference: reference ?? this.reference,
      staffId: staffId ?? this.staffId,
      verified: verified ?? this.verified,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (methodId.present) {
      map['method_id'] = Variable<String>(methodId.value);
    }
    if (methodName.present) {
      map['method_name'] = Variable<String>(methodName.value);
    }
    if (methodKind.present) {
      map['method_kind'] = Variable<String>(methodKind.value);
    }
    if (feeBasisPoints.present) {
      map['fee_basis_points'] = Variable<int>(feeBasisPoints.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (tendered.present) {
      map['tendered'] = Variable<int>(tendered.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (staffId.present) {
      map['staff_id'] = Variable<String>(staffId.value);
    }
    if (verified.present) {
      map['verified'] = Variable<bool>(verified.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentsCompanion(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('methodId: $methodId, ')
          ..write('methodName: $methodName, ')
          ..write('methodKind: $methodKind, ')
          ..write('feeBasisPoints: $feeBasisPoints, ')
          ..write('amount: $amount, ')
          ..write('tendered: $tendered, ')
          ..write('at: $at, ')
          ..write('reference: $reference, ')
          ..write('staffId: $staffId, ')
          ..write('verified: $verified, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PaymentPhotosTable extends PaymentPhotos
    with TableInfo<$PaymentPhotosTable, PaymentPhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentPhotosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _paymentIdMeta = const VerificationMeta(
    'paymentId',
  );
  @override
  late final GeneratedColumn<String> paymentId = GeneratedColumn<String>(
    'payment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES payments (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
    'taken_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, paymentId, fileName, takenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payment_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaymentPhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('payment_id')) {
      context.handle(
        _paymentIdMeta,
        paymentId.isAcceptableOrUnknown(data['payment_id']!, _paymentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_paymentIdMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_takenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentPhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentPhotoRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      paymentId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}payment_id'],
          )!,
      fileName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}file_name'],
          )!,
      takenAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}taken_at'],
          )!,
    );
  }

  @override
  $PaymentPhotosTable createAlias(String alias) {
    return $PaymentPhotosTable(attachedDatabase, alias);
  }
}

class PaymentPhotoRow extends DataClass implements Insertable<PaymentPhotoRow> {
  final int id;
  final String paymentId;
  final String fileName;
  final DateTime takenAt;
  const PaymentPhotoRow({
    required this.id,
    required this.paymentId,
    required this.fileName,
    required this.takenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['payment_id'] = Variable<String>(paymentId);
    map['file_name'] = Variable<String>(fileName);
    map['taken_at'] = Variable<DateTime>(takenAt);
    return map;
  }

  PaymentPhotosCompanion toCompanion(bool nullToAbsent) {
    return PaymentPhotosCompanion(
      id: Value(id),
      paymentId: Value(paymentId),
      fileName: Value(fileName),
      takenAt: Value(takenAt),
    );
  }

  factory PaymentPhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentPhotoRow(
      id: serializer.fromJson<int>(json['id']),
      paymentId: serializer.fromJson<String>(json['paymentId']),
      fileName: serializer.fromJson<String>(json['fileName']),
      takenAt: serializer.fromJson<DateTime>(json['takenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'paymentId': serializer.toJson<String>(paymentId),
      'fileName': serializer.toJson<String>(fileName),
      'takenAt': serializer.toJson<DateTime>(takenAt),
    };
  }

  PaymentPhotoRow copyWith({
    int? id,
    String? paymentId,
    String? fileName,
    DateTime? takenAt,
  }) => PaymentPhotoRow(
    id: id ?? this.id,
    paymentId: paymentId ?? this.paymentId,
    fileName: fileName ?? this.fileName,
    takenAt: takenAt ?? this.takenAt,
  );
  PaymentPhotoRow copyWithCompanion(PaymentPhotosCompanion data) {
    return PaymentPhotoRow(
      id: data.id.present ? data.id.value : this.id,
      paymentId: data.paymentId.present ? data.paymentId.value : this.paymentId,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentPhotoRow(')
          ..write('id: $id, ')
          ..write('paymentId: $paymentId, ')
          ..write('fileName: $fileName, ')
          ..write('takenAt: $takenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, paymentId, fileName, takenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentPhotoRow &&
          other.id == this.id &&
          other.paymentId == this.paymentId &&
          other.fileName == this.fileName &&
          other.takenAt == this.takenAt);
}

class PaymentPhotosCompanion extends UpdateCompanion<PaymentPhotoRow> {
  final Value<int> id;
  final Value<String> paymentId;
  final Value<String> fileName;
  final Value<DateTime> takenAt;
  const PaymentPhotosCompanion({
    this.id = const Value.absent(),
    this.paymentId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.takenAt = const Value.absent(),
  });
  PaymentPhotosCompanion.insert({
    this.id = const Value.absent(),
    required String paymentId,
    required String fileName,
    required DateTime takenAt,
  }) : paymentId = Value(paymentId),
       fileName = Value(fileName),
       takenAt = Value(takenAt);
  static Insertable<PaymentPhotoRow> custom({
    Expression<int>? id,
    Expression<String>? paymentId,
    Expression<String>? fileName,
    Expression<DateTime>? takenAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (paymentId != null) 'payment_id': paymentId,
      if (fileName != null) 'file_name': fileName,
      if (takenAt != null) 'taken_at': takenAt,
    });
  }

  PaymentPhotosCompanion copyWith({
    Value<int>? id,
    Value<String>? paymentId,
    Value<String>? fileName,
    Value<DateTime>? takenAt,
  }) {
    return PaymentPhotosCompanion(
      id: id ?? this.id,
      paymentId: paymentId ?? this.paymentId,
      fileName: fileName ?? this.fileName,
      takenAt: takenAt ?? this.takenAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (paymentId.present) {
      map['payment_id'] = Variable<String>(paymentId.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentPhotosCompanion(')
          ..write('id: $id, ')
          ..write('paymentId: $paymentId, ')
          ..write('fileName: $fileName, ')
          ..write('takenAt: $takenAt')
          ..write(')'))
        .toString();
  }
}

class $ReceiptNumbersTable extends ReceiptNumbers
    with TableInfo<$ReceiptNumbersTable, ReceiptNumberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReceiptNumbersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES orders (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<String> number = GeneratedColumn<String>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [orderId, number, recordedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receipt_numbers';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReceiptNumberRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {orderId};
  @override
  ReceiptNumberRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReceiptNumberRow(
      orderId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}order_id'],
          )!,
      number:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}number'],
          )!,
      recordedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}recorded_at'],
          )!,
    );
  }

  @override
  $ReceiptNumbersTable createAlias(String alias) {
    return $ReceiptNumbersTable(attachedDatabase, alias);
  }
}

class ReceiptNumberRow extends DataClass
    implements Insertable<ReceiptNumberRow> {
  final String orderId;
  final String number;
  final DateTime recordedAt;
  const ReceiptNumberRow({
    required this.orderId,
    required this.number,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['order_id'] = Variable<String>(orderId);
    map['number'] = Variable<String>(number);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  ReceiptNumbersCompanion toCompanion(bool nullToAbsent) {
    return ReceiptNumbersCompanion(
      orderId: Value(orderId),
      number: Value(number),
      recordedAt: Value(recordedAt),
    );
  }

  factory ReceiptNumberRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReceiptNumberRow(
      orderId: serializer.fromJson<String>(json['orderId']),
      number: serializer.fromJson<String>(json['number']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'orderId': serializer.toJson<String>(orderId),
      'number': serializer.toJson<String>(number),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  ReceiptNumberRow copyWith({
    String? orderId,
    String? number,
    DateTime? recordedAt,
  }) => ReceiptNumberRow(
    orderId: orderId ?? this.orderId,
    number: number ?? this.number,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  ReceiptNumberRow copyWithCompanion(ReceiptNumbersCompanion data) {
    return ReceiptNumberRow(
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      number: data.number.present ? data.number.value : this.number,
      recordedAt:
          data.recordedAt.present ? data.recordedAt.value : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptNumberRow(')
          ..write('orderId: $orderId, ')
          ..write('number: $number, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(orderId, number, recordedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReceiptNumberRow &&
          other.orderId == this.orderId &&
          other.number == this.number &&
          other.recordedAt == this.recordedAt);
}

class ReceiptNumbersCompanion extends UpdateCompanion<ReceiptNumberRow> {
  final Value<String> orderId;
  final Value<String> number;
  final Value<DateTime> recordedAt;
  final Value<int> rowid;
  const ReceiptNumbersCompanion({
    this.orderId = const Value.absent(),
    this.number = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReceiptNumbersCompanion.insert({
    required String orderId,
    required String number,
    required DateTime recordedAt,
    this.rowid = const Value.absent(),
  }) : orderId = Value(orderId),
       number = Value(number),
       recordedAt = Value(recordedAt);
  static Insertable<ReceiptNumberRow> custom({
    Expression<String>? orderId,
    Expression<String>? number,
    Expression<DateTime>? recordedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (orderId != null) 'order_id': orderId,
      if (number != null) 'number': number,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReceiptNumbersCompanion copyWith({
    Value<String>? orderId,
    Value<String>? number,
    Value<DateTime>? recordedAt,
    Value<int>? rowid,
  }) {
    return ReceiptNumbersCompanion(
      orderId: orderId ?? this.orderId,
      number: number ?? this.number,
      recordedAt: recordedAt ?? this.recordedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (number.present) {
      map['number'] = Variable<String>(number.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptNumbersCompanion(')
          ..write('orderId: $orderId, ')
          ..write('number: $number, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StaffMembersTable extends StaffMembers
    with TableInfo<$StaffMembersTable, StaffRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StaffMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinSaltMeta = const VerificationMeta(
    'pinSalt',
  );
  @override
  late final GeneratedColumn<String> pinSalt = GeneratedColumn<String>(
    'pin_salt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinHashMeta = const VerificationMeta(
    'pinHash',
  );
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
    'pin_hash',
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
    name,
    role,
    pinSalt,
    pinHash,
    active,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'staff_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<StaffRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('pin_salt')) {
      context.handle(
        _pinSaltMeta,
        pinSalt.isAcceptableOrUnknown(data['pin_salt']!, _pinSaltMeta),
      );
    } else if (isInserting) {
      context.missing(_pinSaltMeta);
    }
    if (data.containsKey('pin_hash')) {
      context.handle(
        _pinHashMeta,
        pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta),
      );
    } else if (isInserting) {
      context.missing(_pinHashMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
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
  StaffRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StaffRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      role:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}role'],
          )!,
      pinSalt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}pin_salt'],
          )!,
      pinHash:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}pin_hash'],
          )!,
      active:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}active'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $StaffMembersTable createAlias(String alias) {
    return $StaffMembersTable(attachedDatabase, alias);
  }
}

class StaffRow extends DataClass implements Insertable<StaffRow> {
  final String id;
  final String name;
  final String role;
  final String pinSalt;
  final String pinHash;
  final bool active;
  final DateTime createdAt;
  const StaffRow({
    required this.id,
    required this.name,
    required this.role,
    required this.pinSalt,
    required this.pinHash,
    required this.active,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['role'] = Variable<String>(role);
    map['pin_salt'] = Variable<String>(pinSalt);
    map['pin_hash'] = Variable<String>(pinHash);
    map['active'] = Variable<bool>(active);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StaffMembersCompanion toCompanion(bool nullToAbsent) {
    return StaffMembersCompanion(
      id: Value(id),
      name: Value(name),
      role: Value(role),
      pinSalt: Value(pinSalt),
      pinHash: Value(pinHash),
      active: Value(active),
      createdAt: Value(createdAt),
    );
  }

  factory StaffRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StaffRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      role: serializer.fromJson<String>(json['role']),
      pinSalt: serializer.fromJson<String>(json['pinSalt']),
      pinHash: serializer.fromJson<String>(json['pinHash']),
      active: serializer.fromJson<bool>(json['active']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'role': serializer.toJson<String>(role),
      'pinSalt': serializer.toJson<String>(pinSalt),
      'pinHash': serializer.toJson<String>(pinHash),
      'active': serializer.toJson<bool>(active),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StaffRow copyWith({
    String? id,
    String? name,
    String? role,
    String? pinSalt,
    String? pinHash,
    bool? active,
    DateTime? createdAt,
  }) => StaffRow(
    id: id ?? this.id,
    name: name ?? this.name,
    role: role ?? this.role,
    pinSalt: pinSalt ?? this.pinSalt,
    pinHash: pinHash ?? this.pinHash,
    active: active ?? this.active,
    createdAt: createdAt ?? this.createdAt,
  );
  StaffRow copyWithCompanion(StaffMembersCompanion data) {
    return StaffRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      role: data.role.present ? data.role.value : this.role,
      pinSalt: data.pinSalt.present ? data.pinSalt.value : this.pinSalt,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      active: data.active.present ? data.active.value : this.active,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StaffRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('pinSalt: $pinSalt, ')
          ..write('pinHash: $pinHash, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, role, pinSalt, pinHash, active, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StaffRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.role == this.role &&
          other.pinSalt == this.pinSalt &&
          other.pinHash == this.pinHash &&
          other.active == this.active &&
          other.createdAt == this.createdAt);
}

class StaffMembersCompanion extends UpdateCompanion<StaffRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> role;
  final Value<String> pinSalt;
  final Value<String> pinHash;
  final Value<bool> active;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const StaffMembersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.role = const Value.absent(),
    this.pinSalt = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.active = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StaffMembersCompanion.insert({
    required String id,
    required String name,
    required String role,
    required String pinSalt,
    required String pinHash,
    this.active = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       role = Value(role),
       pinSalt = Value(pinSalt),
       pinHash = Value(pinHash),
       createdAt = Value(createdAt);
  static Insertable<StaffRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? role,
    Expression<String>? pinSalt,
    Expression<String>? pinHash,
    Expression<bool>? active,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (role != null) 'role': role,
      if (pinSalt != null) 'pin_salt': pinSalt,
      if (pinHash != null) 'pin_hash': pinHash,
      if (active != null) 'active': active,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StaffMembersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? role,
    Value<String>? pinSalt,
    Value<String>? pinHash,
    Value<bool>? active,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return StaffMembersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      pinSalt: pinSalt ?? this.pinSalt,
      pinHash: pinHash ?? this.pinHash,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (pinSalt.present) {
      map['pin_salt'] = Variable<String>(pinSalt.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StaffMembersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('pinSalt: $pinSalt, ')
          ..write('pinHash: $pinHash, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrderDiscountsTable extends OrderDiscounts
    with TableInfo<$OrderDiscountsTable, OrderDiscountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderDiscountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES orders (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dinersMeta = const VerificationMeta('diners');
  @override
  late final GeneratedColumn<int> diners = GeneratedColumn<int>(
    'diners',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lineIndexesMeta = const VerificationMeta(
    'lineIndexes',
  );
  @override
  late final GeneratedColumn<String> lineIndexes = GeneratedColumn<String>(
    'line_indexes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ruleVersionMeta = const VerificationMeta(
    'ruleVersion',
  );
  @override
  late final GeneratedColumn<int> ruleVersion = GeneratedColumn<int>(
    'rule_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _manualKindMeta = const VerificationMeta(
    'manualKind',
  );
  @override
  late final GeneratedColumn<String> manualKind = GeneratedColumn<String>(
    'manual_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _percentBasisPointsMeta =
      const VerificationMeta('percentBasisPoints');
  @override
  late final GeneratedColumn<int> percentBasisPoints = GeneratedColumn<int>(
    'percent_basis_points',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    orderId,
    kind,
    diners,
    lineIndexes,
    ruleVersion,
    manualKind,
    reason,
    percentBasisPoints,
    amount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_discounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderDiscountRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('diners')) {
      context.handle(
        _dinersMeta,
        diners.isAcceptableOrUnknown(data['diners']!, _dinersMeta),
      );
    }
    if (data.containsKey('line_indexes')) {
      context.handle(
        _lineIndexesMeta,
        lineIndexes.isAcceptableOrUnknown(
          data['line_indexes']!,
          _lineIndexesMeta,
        ),
      );
    }
    if (data.containsKey('rule_version')) {
      context.handle(
        _ruleVersionMeta,
        ruleVersion.isAcceptableOrUnknown(
          data['rule_version']!,
          _ruleVersionMeta,
        ),
      );
    }
    if (data.containsKey('manual_kind')) {
      context.handle(
        _manualKindMeta,
        manualKind.isAcceptableOrUnknown(data['manual_kind']!, _manualKindMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('percent_basis_points')) {
      context.handle(
        _percentBasisPointsMeta,
        percentBasisPoints.isAcceptableOrUnknown(
          data['percent_basis_points']!,
          _percentBasisPointsMeta,
        ),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {orderId};
  @override
  OrderDiscountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderDiscountRow(
      orderId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}order_id'],
          )!,
      kind:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}kind'],
          )!,
      diners: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diners'],
      ),
      lineIndexes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}line_indexes'],
      ),
      ruleVersion:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}rule_version'],
          )!,
      manualKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manual_kind'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      percentBasisPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}percent_basis_points'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
    );
  }

  @override
  $OrderDiscountsTable createAlias(String alias) {
    return $OrderDiscountsTable(attachedDatabase, alias);
  }
}

class OrderDiscountRow extends DataClass
    implements Insertable<OrderDiscountRow> {
  final String orderId;
  final String kind;

  /// Statutory: diners sharing the bill, or the discounted line positions
  /// as "0,2".
  final int? diners;
  final String? lineIndexes;

  /// Which version of the discount rules it was worked out with (added in
  /// schema 11; everything before then used version 1).
  final int ruleVersion;

  /// Manual: promo/employeeMeal/other, the reason, and percent or amount.
  final String? manualKind;
  final String? reason;
  final int? percentBasisPoints;
  final int? amount;
  const OrderDiscountRow({
    required this.orderId,
    required this.kind,
    this.diners,
    this.lineIndexes,
    required this.ruleVersion,
    this.manualKind,
    this.reason,
    this.percentBasisPoints,
    this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['order_id'] = Variable<String>(orderId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || diners != null) {
      map['diners'] = Variable<int>(diners);
    }
    if (!nullToAbsent || lineIndexes != null) {
      map['line_indexes'] = Variable<String>(lineIndexes);
    }
    map['rule_version'] = Variable<int>(ruleVersion);
    if (!nullToAbsent || manualKind != null) {
      map['manual_kind'] = Variable<String>(manualKind);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || percentBasisPoints != null) {
      map['percent_basis_points'] = Variable<int>(percentBasisPoints);
    }
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    return map;
  }

  OrderDiscountsCompanion toCompanion(bool nullToAbsent) {
    return OrderDiscountsCompanion(
      orderId: Value(orderId),
      kind: Value(kind),
      diners:
          diners == null && nullToAbsent ? const Value.absent() : Value(diners),
      lineIndexes:
          lineIndexes == null && nullToAbsent
              ? const Value.absent()
              : Value(lineIndexes),
      ruleVersion: Value(ruleVersion),
      manualKind:
          manualKind == null && nullToAbsent
              ? const Value.absent()
              : Value(manualKind),
      reason:
          reason == null && nullToAbsent ? const Value.absent() : Value(reason),
      percentBasisPoints:
          percentBasisPoints == null && nullToAbsent
              ? const Value.absent()
              : Value(percentBasisPoints),
      amount:
          amount == null && nullToAbsent ? const Value.absent() : Value(amount),
    );
  }

  factory OrderDiscountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderDiscountRow(
      orderId: serializer.fromJson<String>(json['orderId']),
      kind: serializer.fromJson<String>(json['kind']),
      diners: serializer.fromJson<int?>(json['diners']),
      lineIndexes: serializer.fromJson<String?>(json['lineIndexes']),
      ruleVersion: serializer.fromJson<int>(json['ruleVersion']),
      manualKind: serializer.fromJson<String?>(json['manualKind']),
      reason: serializer.fromJson<String?>(json['reason']),
      percentBasisPoints: serializer.fromJson<int?>(json['percentBasisPoints']),
      amount: serializer.fromJson<int?>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'orderId': serializer.toJson<String>(orderId),
      'kind': serializer.toJson<String>(kind),
      'diners': serializer.toJson<int?>(diners),
      'lineIndexes': serializer.toJson<String?>(lineIndexes),
      'ruleVersion': serializer.toJson<int>(ruleVersion),
      'manualKind': serializer.toJson<String?>(manualKind),
      'reason': serializer.toJson<String?>(reason),
      'percentBasisPoints': serializer.toJson<int?>(percentBasisPoints),
      'amount': serializer.toJson<int?>(amount),
    };
  }

  OrderDiscountRow copyWith({
    String? orderId,
    String? kind,
    Value<int?> diners = const Value.absent(),
    Value<String?> lineIndexes = const Value.absent(),
    int? ruleVersion,
    Value<String?> manualKind = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    Value<int?> percentBasisPoints = const Value.absent(),
    Value<int?> amount = const Value.absent(),
  }) => OrderDiscountRow(
    orderId: orderId ?? this.orderId,
    kind: kind ?? this.kind,
    diners: diners.present ? diners.value : this.diners,
    lineIndexes: lineIndexes.present ? lineIndexes.value : this.lineIndexes,
    ruleVersion: ruleVersion ?? this.ruleVersion,
    manualKind: manualKind.present ? manualKind.value : this.manualKind,
    reason: reason.present ? reason.value : this.reason,
    percentBasisPoints:
        percentBasisPoints.present
            ? percentBasisPoints.value
            : this.percentBasisPoints,
    amount: amount.present ? amount.value : this.amount,
  );
  OrderDiscountRow copyWithCompanion(OrderDiscountsCompanion data) {
    return OrderDiscountRow(
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      kind: data.kind.present ? data.kind.value : this.kind,
      diners: data.diners.present ? data.diners.value : this.diners,
      lineIndexes:
          data.lineIndexes.present ? data.lineIndexes.value : this.lineIndexes,
      ruleVersion:
          data.ruleVersion.present ? data.ruleVersion.value : this.ruleVersion,
      manualKind:
          data.manualKind.present ? data.manualKind.value : this.manualKind,
      reason: data.reason.present ? data.reason.value : this.reason,
      percentBasisPoints:
          data.percentBasisPoints.present
              ? data.percentBasisPoints.value
              : this.percentBasisPoints,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderDiscountRow(')
          ..write('orderId: $orderId, ')
          ..write('kind: $kind, ')
          ..write('diners: $diners, ')
          ..write('lineIndexes: $lineIndexes, ')
          ..write('ruleVersion: $ruleVersion, ')
          ..write('manualKind: $manualKind, ')
          ..write('reason: $reason, ')
          ..write('percentBasisPoints: $percentBasisPoints, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    orderId,
    kind,
    diners,
    lineIndexes,
    ruleVersion,
    manualKind,
    reason,
    percentBasisPoints,
    amount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderDiscountRow &&
          other.orderId == this.orderId &&
          other.kind == this.kind &&
          other.diners == this.diners &&
          other.lineIndexes == this.lineIndexes &&
          other.ruleVersion == this.ruleVersion &&
          other.manualKind == this.manualKind &&
          other.reason == this.reason &&
          other.percentBasisPoints == this.percentBasisPoints &&
          other.amount == this.amount);
}

class OrderDiscountsCompanion extends UpdateCompanion<OrderDiscountRow> {
  final Value<String> orderId;
  final Value<String> kind;
  final Value<int?> diners;
  final Value<String?> lineIndexes;
  final Value<int> ruleVersion;
  final Value<String?> manualKind;
  final Value<String?> reason;
  final Value<int?> percentBasisPoints;
  final Value<int?> amount;
  final Value<int> rowid;
  const OrderDiscountsCompanion({
    this.orderId = const Value.absent(),
    this.kind = const Value.absent(),
    this.diners = const Value.absent(),
    this.lineIndexes = const Value.absent(),
    this.ruleVersion = const Value.absent(),
    this.manualKind = const Value.absent(),
    this.reason = const Value.absent(),
    this.percentBasisPoints = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrderDiscountsCompanion.insert({
    required String orderId,
    required String kind,
    this.diners = const Value.absent(),
    this.lineIndexes = const Value.absent(),
    this.ruleVersion = const Value.absent(),
    this.manualKind = const Value.absent(),
    this.reason = const Value.absent(),
    this.percentBasisPoints = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : orderId = Value(orderId),
       kind = Value(kind);
  static Insertable<OrderDiscountRow> custom({
    Expression<String>? orderId,
    Expression<String>? kind,
    Expression<int>? diners,
    Expression<String>? lineIndexes,
    Expression<int>? ruleVersion,
    Expression<String>? manualKind,
    Expression<String>? reason,
    Expression<int>? percentBasisPoints,
    Expression<int>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (orderId != null) 'order_id': orderId,
      if (kind != null) 'kind': kind,
      if (diners != null) 'diners': diners,
      if (lineIndexes != null) 'line_indexes': lineIndexes,
      if (ruleVersion != null) 'rule_version': ruleVersion,
      if (manualKind != null) 'manual_kind': manualKind,
      if (reason != null) 'reason': reason,
      if (percentBasisPoints != null)
        'percent_basis_points': percentBasisPoints,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrderDiscountsCompanion copyWith({
    Value<String>? orderId,
    Value<String>? kind,
    Value<int?>? diners,
    Value<String?>? lineIndexes,
    Value<int>? ruleVersion,
    Value<String?>? manualKind,
    Value<String?>? reason,
    Value<int?>? percentBasisPoints,
    Value<int?>? amount,
    Value<int>? rowid,
  }) {
    return OrderDiscountsCompanion(
      orderId: orderId ?? this.orderId,
      kind: kind ?? this.kind,
      diners: diners ?? this.diners,
      lineIndexes: lineIndexes ?? this.lineIndexes,
      ruleVersion: ruleVersion ?? this.ruleVersion,
      manualKind: manualKind ?? this.manualKind,
      reason: reason ?? this.reason,
      percentBasisPoints: percentBasisPoints ?? this.percentBasisPoints,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (diners.present) {
      map['diners'] = Variable<int>(diners.value);
    }
    if (lineIndexes.present) {
      map['line_indexes'] = Variable<String>(lineIndexes.value);
    }
    if (ruleVersion.present) {
      map['rule_version'] = Variable<int>(ruleVersion.value);
    }
    if (manualKind.present) {
      map['manual_kind'] = Variable<String>(manualKind.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (percentBasisPoints.present) {
      map['percent_basis_points'] = Variable<int>(percentBasisPoints.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderDiscountsCompanion(')
          ..write('orderId: $orderId, ')
          ..write('kind: $kind, ')
          ..write('diners: $diners, ')
          ..write('lineIndexes: $lineIndexes, ')
          ..write('ruleVersion: $ruleVersion, ')
          ..write('manualKind: $manualKind, ')
          ..write('reason: $reason, ')
          ..write('percentBasisPoints: $percentBasisPoints, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DiscountHoldersTable extends DiscountHolders
    with TableInfo<$DiscountHoldersTable, DiscountHolderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DiscountHoldersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES orders (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idNumberMeta = const VerificationMeta(
    'idNumber',
  );
  @override
  late final GeneratedColumn<String> idNumber = GeneratedColumn<String>(
    'id_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    orderId,
    position,
    type,
    idNumber,
    name,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'discount_holders';
  @override
  VerificationContext validateIntegrity(
    Insertable<DiscountHolderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('id_number')) {
      context.handle(
        _idNumberMeta,
        idNumber.isAcceptableOrUnknown(data['id_number']!, _idNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_idNumberMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DiscountHolderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DiscountHolderRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      orderId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}order_id'],
          )!,
      position:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}position'],
          )!,
      type:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}type'],
          )!,
      idNumber:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id_number'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
    );
  }

  @override
  $DiscountHoldersTable createAlias(String alias) {
    return $DiscountHoldersTable(attachedDatabase, alias);
  }
}

class DiscountHolderRow extends DataClass
    implements Insertable<DiscountHolderRow> {
  final int id;
  final String orderId;
  final int position;
  final String type;
  final String idNumber;
  final String name;
  const DiscountHolderRow({
    required this.id,
    required this.orderId,
    required this.position,
    required this.type,
    required this.idNumber,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['order_id'] = Variable<String>(orderId);
    map['position'] = Variable<int>(position);
    map['type'] = Variable<String>(type);
    map['id_number'] = Variable<String>(idNumber);
    map['name'] = Variable<String>(name);
    return map;
  }

  DiscountHoldersCompanion toCompanion(bool nullToAbsent) {
    return DiscountHoldersCompanion(
      id: Value(id),
      orderId: Value(orderId),
      position: Value(position),
      type: Value(type),
      idNumber: Value(idNumber),
      name: Value(name),
    );
  }

  factory DiscountHolderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DiscountHolderRow(
      id: serializer.fromJson<int>(json['id']),
      orderId: serializer.fromJson<String>(json['orderId']),
      position: serializer.fromJson<int>(json['position']),
      type: serializer.fromJson<String>(json['type']),
      idNumber: serializer.fromJson<String>(json['idNumber']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'orderId': serializer.toJson<String>(orderId),
      'position': serializer.toJson<int>(position),
      'type': serializer.toJson<String>(type),
      'idNumber': serializer.toJson<String>(idNumber),
      'name': serializer.toJson<String>(name),
    };
  }

  DiscountHolderRow copyWith({
    int? id,
    String? orderId,
    int? position,
    String? type,
    String? idNumber,
    String? name,
  }) => DiscountHolderRow(
    id: id ?? this.id,
    orderId: orderId ?? this.orderId,
    position: position ?? this.position,
    type: type ?? this.type,
    idNumber: idNumber ?? this.idNumber,
    name: name ?? this.name,
  );
  DiscountHolderRow copyWithCompanion(DiscountHoldersCompanion data) {
    return DiscountHolderRow(
      id: data.id.present ? data.id.value : this.id,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      position: data.position.present ? data.position.value : this.position,
      type: data.type.present ? data.type.value : this.type,
      idNumber: data.idNumber.present ? data.idNumber.value : this.idNumber,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DiscountHolderRow(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('position: $position, ')
          ..write('type: $type, ')
          ..write('idNumber: $idNumber, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, orderId, position, type, idNumber, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DiscountHolderRow &&
          other.id == this.id &&
          other.orderId == this.orderId &&
          other.position == this.position &&
          other.type == this.type &&
          other.idNumber == this.idNumber &&
          other.name == this.name);
}

class DiscountHoldersCompanion extends UpdateCompanion<DiscountHolderRow> {
  final Value<int> id;
  final Value<String> orderId;
  final Value<int> position;
  final Value<String> type;
  final Value<String> idNumber;
  final Value<String> name;
  const DiscountHoldersCompanion({
    this.id = const Value.absent(),
    this.orderId = const Value.absent(),
    this.position = const Value.absent(),
    this.type = const Value.absent(),
    this.idNumber = const Value.absent(),
    this.name = const Value.absent(),
  });
  DiscountHoldersCompanion.insert({
    this.id = const Value.absent(),
    required String orderId,
    required int position,
    required String type,
    required String idNumber,
    required String name,
  }) : orderId = Value(orderId),
       position = Value(position),
       type = Value(type),
       idNumber = Value(idNumber),
       name = Value(name);
  static Insertable<DiscountHolderRow> custom({
    Expression<int>? id,
    Expression<String>? orderId,
    Expression<int>? position,
    Expression<String>? type,
    Expression<String>? idNumber,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (orderId != null) 'order_id': orderId,
      if (position != null) 'position': position,
      if (type != null) 'type': type,
      if (idNumber != null) 'id_number': idNumber,
      if (name != null) 'name': name,
    });
  }

  DiscountHoldersCompanion copyWith({
    Value<int>? id,
    Value<String>? orderId,
    Value<int>? position,
    Value<String>? type,
    Value<String>? idNumber,
    Value<String>? name,
  }) {
    return DiscountHoldersCompanion(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      position: position ?? this.position,
      type: type ?? this.type,
      idNumber: idNumber ?? this.idNumber,
      name: name ?? this.name,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (idNumber.present) {
      map['id_number'] = Variable<String>(idNumber.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DiscountHoldersCompanion(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('position: $position, ')
          ..write('type: $type, ')
          ..write('idNumber: $idNumber, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $AuditLogTable extends AuditLog with TableInfo<$AuditLogTable, AuditRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditLogTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _staffIdMeta = const VerificationMeta(
    'staffId',
  );
  @override
  late final GeneratedColumn<String> staffId = GeneratedColumn<String>(
    'staff_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    action,
    detail,
    staffId,
    orderId,
    amount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    } else if (isInserting) {
      context.missing(_detailMeta);
    }
    if (data.containsKey('staff_id')) {
      context.handle(
        _staffIdMeta,
        staffId.isAcceptableOrUnknown(data['staff_id']!, _staffIdMeta),
      );
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuditRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      at:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}at'],
          )!,
      action:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}action'],
          )!,
      detail:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}detail'],
          )!,
      staffId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staff_id'],
      ),
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
    );
  }

  @override
  $AuditLogTable createAlias(String alias) {
    return $AuditLogTable(attachedDatabase, alias);
  }
}

class AuditRow extends DataClass implements Insertable<AuditRow> {
  final int id;
  final DateTime at;
  final String action;
  final String detail;
  final String? staffId;
  final String? orderId;
  final int? amount;
  const AuditRow({
    required this.id,
    required this.at,
    required this.action,
    required this.detail,
    this.staffId,
    this.orderId,
    this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<DateTime>(at);
    map['action'] = Variable<String>(action);
    map['detail'] = Variable<String>(detail);
    if (!nullToAbsent || staffId != null) {
      map['staff_id'] = Variable<String>(staffId);
    }
    if (!nullToAbsent || orderId != null) {
      map['order_id'] = Variable<String>(orderId);
    }
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    return map;
  }

  AuditLogCompanion toCompanion(bool nullToAbsent) {
    return AuditLogCompanion(
      id: Value(id),
      at: Value(at),
      action: Value(action),
      detail: Value(detail),
      staffId:
          staffId == null && nullToAbsent
              ? const Value.absent()
              : Value(staffId),
      orderId:
          orderId == null && nullToAbsent
              ? const Value.absent()
              : Value(orderId),
      amount:
          amount == null && nullToAbsent ? const Value.absent() : Value(amount),
    );
  }

  factory AuditRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditRow(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      action: serializer.fromJson<String>(json['action']),
      detail: serializer.fromJson<String>(json['detail']),
      staffId: serializer.fromJson<String?>(json['staffId']),
      orderId: serializer.fromJson<String?>(json['orderId']),
      amount: serializer.fromJson<int?>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<DateTime>(at),
      'action': serializer.toJson<String>(action),
      'detail': serializer.toJson<String>(detail),
      'staffId': serializer.toJson<String?>(staffId),
      'orderId': serializer.toJson<String?>(orderId),
      'amount': serializer.toJson<int?>(amount),
    };
  }

  AuditRow copyWith({
    int? id,
    DateTime? at,
    String? action,
    String? detail,
    Value<String?> staffId = const Value.absent(),
    Value<String?> orderId = const Value.absent(),
    Value<int?> amount = const Value.absent(),
  }) => AuditRow(
    id: id ?? this.id,
    at: at ?? this.at,
    action: action ?? this.action,
    detail: detail ?? this.detail,
    staffId: staffId.present ? staffId.value : this.staffId,
    orderId: orderId.present ? orderId.value : this.orderId,
    amount: amount.present ? amount.value : this.amount,
  );
  AuditRow copyWithCompanion(AuditLogCompanion data) {
    return AuditRow(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      action: data.action.present ? data.action.value : this.action,
      detail: data.detail.present ? data.detail.value : this.detail,
      staffId: data.staffId.present ? data.staffId.value : this.staffId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditRow(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('action: $action, ')
          ..write('detail: $detail, ')
          ..write('staffId: $staffId, ')
          ..write('orderId: $orderId, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, at, action, detail, staffId, orderId, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditRow &&
          other.id == this.id &&
          other.at == this.at &&
          other.action == this.action &&
          other.detail == this.detail &&
          other.staffId == this.staffId &&
          other.orderId == this.orderId &&
          other.amount == this.amount);
}

class AuditLogCompanion extends UpdateCompanion<AuditRow> {
  final Value<int> id;
  final Value<DateTime> at;
  final Value<String> action;
  final Value<String> detail;
  final Value<String?> staffId;
  final Value<String?> orderId;
  final Value<int?> amount;
  const AuditLogCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.action = const Value.absent(),
    this.detail = const Value.absent(),
    this.staffId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.amount = const Value.absent(),
  });
  AuditLogCompanion.insert({
    this.id = const Value.absent(),
    required DateTime at,
    required String action,
    required String detail,
    this.staffId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.amount = const Value.absent(),
  }) : at = Value(at),
       action = Value(action),
       detail = Value(detail);
  static Insertable<AuditRow> custom({
    Expression<int>? id,
    Expression<DateTime>? at,
    Expression<String>? action,
    Expression<String>? detail,
    Expression<String>? staffId,
    Expression<String>? orderId,
    Expression<int>? amount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (action != null) 'action': action,
      if (detail != null) 'detail': detail,
      if (staffId != null) 'staff_id': staffId,
      if (orderId != null) 'order_id': orderId,
      if (amount != null) 'amount': amount,
    });
  }

  AuditLogCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? at,
    Value<String>? action,
    Value<String>? detail,
    Value<String?>? staffId,
    Value<String?>? orderId,
    Value<int?>? amount,
  }) {
    return AuditLogCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      action: action ?? this.action,
      detail: detail ?? this.detail,
      staffId: staffId ?? this.staffId,
      orderId: orderId ?? this.orderId,
      amount: amount ?? this.amount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (staffId.present) {
      map['staff_id'] = Variable<String>(staffId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditLogCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('action: $action, ')
          ..write('detail: $detail, ')
          ..write('staffId: $staffId, ')
          ..write('orderId: $orderId, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }
}

class $CafeTablesTable extends CafeTables
    with TableInfo<$CafeTablesTable, CafeTableRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CafeTablesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _areaMeta = const VerificationMeta('area');
  @override
  late final GeneratedColumn<String> area = GeneratedColumn<String>(
    'area',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seatsMeta = const VerificationMeta('seats');
  @override
  late final GeneratedColumn<int> seats = GeneratedColumn<int>(
    'seats',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minimumSpendMeta = const VerificationMeta(
    'minimumSpend',
  );
  @override
  late final GeneratedColumn<int> minimumSpend = GeneratedColumn<int>(
    'minimum_spend',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    area,
    seats,
    minimumSpend,
    position,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cafe_tables';
  @override
  VerificationContext validateIntegrity(
    Insertable<CafeTableRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('area')) {
      context.handle(
        _areaMeta,
        area.isAcceptableOrUnknown(data['area']!, _areaMeta),
      );
    } else if (isInserting) {
      context.missing(_areaMeta);
    }
    if (data.containsKey('seats')) {
      context.handle(
        _seatsMeta,
        seats.isAcceptableOrUnknown(data['seats']!, _seatsMeta),
      );
    } else if (isInserting) {
      context.missing(_seatsMeta);
    }
    if (data.containsKey('minimum_spend')) {
      context.handle(
        _minimumSpendMeta,
        minimumSpend.isAcceptableOrUnknown(
          data['minimum_spend']!,
          _minimumSpendMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CafeTableRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CafeTableRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      area:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}area'],
          )!,
      seats:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}seats'],
          )!,
      minimumSpend: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minimum_spend'],
      ),
      position:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}position'],
          )!,
      active:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}active'],
          )!,
    );
  }

  @override
  $CafeTablesTable createAlias(String alias) {
    return $CafeTablesTable(attachedDatabase, alias);
  }
}

class CafeTableRow extends DataClass implements Insertable<CafeTableRow> {
  final String id;
  final String name;
  final String area;
  final int seats;
  final int? minimumSpend;
  final int position;
  final bool active;
  const CafeTableRow({
    required this.id,
    required this.name,
    required this.area,
    required this.seats,
    this.minimumSpend,
    required this.position,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['area'] = Variable<String>(area);
    map['seats'] = Variable<int>(seats);
    if (!nullToAbsent || minimumSpend != null) {
      map['minimum_spend'] = Variable<int>(minimumSpend);
    }
    map['position'] = Variable<int>(position);
    map['active'] = Variable<bool>(active);
    return map;
  }

  CafeTablesCompanion toCompanion(bool nullToAbsent) {
    return CafeTablesCompanion(
      id: Value(id),
      name: Value(name),
      area: Value(area),
      seats: Value(seats),
      minimumSpend:
          minimumSpend == null && nullToAbsent
              ? const Value.absent()
              : Value(minimumSpend),
      position: Value(position),
      active: Value(active),
    );
  }

  factory CafeTableRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CafeTableRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      area: serializer.fromJson<String>(json['area']),
      seats: serializer.fromJson<int>(json['seats']),
      minimumSpend: serializer.fromJson<int?>(json['minimumSpend']),
      position: serializer.fromJson<int>(json['position']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'area': serializer.toJson<String>(area),
      'seats': serializer.toJson<int>(seats),
      'minimumSpend': serializer.toJson<int?>(minimumSpend),
      'position': serializer.toJson<int>(position),
      'active': serializer.toJson<bool>(active),
    };
  }

  CafeTableRow copyWith({
    String? id,
    String? name,
    String? area,
    int? seats,
    Value<int?> minimumSpend = const Value.absent(),
    int? position,
    bool? active,
  }) => CafeTableRow(
    id: id ?? this.id,
    name: name ?? this.name,
    area: area ?? this.area,
    seats: seats ?? this.seats,
    minimumSpend: minimumSpend.present ? minimumSpend.value : this.minimumSpend,
    position: position ?? this.position,
    active: active ?? this.active,
  );
  CafeTableRow copyWithCompanion(CafeTablesCompanion data) {
    return CafeTableRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      area: data.area.present ? data.area.value : this.area,
      seats: data.seats.present ? data.seats.value : this.seats,
      minimumSpend:
          data.minimumSpend.present
              ? data.minimumSpend.value
              : this.minimumSpend,
      position: data.position.present ? data.position.value : this.position,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CafeTableRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('area: $area, ')
          ..write('seats: $seats, ')
          ..write('minimumSpend: $minimumSpend, ')
          ..write('position: $position, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, area, seats, minimumSpend, position, active);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CafeTableRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.area == this.area &&
          other.seats == this.seats &&
          other.minimumSpend == this.minimumSpend &&
          other.position == this.position &&
          other.active == this.active);
}

class CafeTablesCompanion extends UpdateCompanion<CafeTableRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> area;
  final Value<int> seats;
  final Value<int?> minimumSpend;
  final Value<int> position;
  final Value<bool> active;
  final Value<int> rowid;
  const CafeTablesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.area = const Value.absent(),
    this.seats = const Value.absent(),
    this.minimumSpend = const Value.absent(),
    this.position = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CafeTablesCompanion.insert({
    required String id,
    required String name,
    required String area,
    required int seats,
    this.minimumSpend = const Value.absent(),
    required int position,
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       area = Value(area),
       seats = Value(seats),
       position = Value(position);
  static Insertable<CafeTableRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? area,
    Expression<int>? seats,
    Expression<int>? minimumSpend,
    Expression<int>? position,
    Expression<bool>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (area != null) 'area': area,
      if (seats != null) 'seats': seats,
      if (minimumSpend != null) 'minimum_spend': minimumSpend,
      if (position != null) 'position': position,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CafeTablesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? area,
    Value<int>? seats,
    Value<int?>? minimumSpend,
    Value<int>? position,
    Value<bool>? active,
    Value<int>? rowid,
  }) {
    return CafeTablesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      area: area ?? this.area,
      seats: seats ?? this.seats,
      minimumSpend: minimumSpend ?? this.minimumSpend,
      position: position ?? this.position,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (area.present) {
      map['area'] = Variable<String>(area.value);
    }
    if (seats.present) {
      map['seats'] = Variable<int>(seats.value);
    }
    if (minimumSpend.present) {
      map['minimum_spend'] = Variable<int>(minimumSpend.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CafeTablesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('area: $area, ')
          ..write('seats: $seats, ')
          ..write('minimumSpend: $minimumSpend, ')
          ..write('position: $position, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TableSessionsTable extends TableSessions
    with TableInfo<$TableSessionsTable, TableSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TableSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tableIdMeta = const VerificationMeta(
    'tableId',
  );
  @override
  late final GeneratedColumn<String> tableId = GeneratedColumn<String>(
    'table_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cafe_tables (id)',
    ),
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
  @override
  List<GeneratedColumn> get $columns => [id, tableId, startedAt, endedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'table_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TableSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('table_id')) {
      context.handle(
        _tableIdMeta,
        tableId.isAcceptableOrUnknown(data['table_id']!, _tableIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tableIdMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TableSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TableSessionRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      tableId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}table_id'],
          )!,
      startedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}started_at'],
          )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
    );
  }

  @override
  $TableSessionsTable createAlias(String alias) {
    return $TableSessionsTable(attachedDatabase, alias);
  }
}

class TableSessionRow extends DataClass implements Insertable<TableSessionRow> {
  final String id;
  final String tableId;
  final DateTime startedAt;
  final DateTime? endedAt;
  const TableSessionRow({
    required this.id,
    required this.tableId,
    required this.startedAt,
    this.endedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['table_id'] = Variable<String>(tableId);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    return map;
  }

  TableSessionsCompanion toCompanion(bool nullToAbsent) {
    return TableSessionsCompanion(
      id: Value(id),
      tableId: Value(tableId),
      startedAt: Value(startedAt),
      endedAt:
          endedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(endedAt),
    );
  }

  factory TableSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TableSessionRow(
      id: serializer.fromJson<String>(json['id']),
      tableId: serializer.fromJson<String>(json['tableId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tableId': serializer.toJson<String>(tableId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
    };
  }

  TableSessionRow copyWith({
    String? id,
    String? tableId,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
  }) => TableSessionRow(
    id: id ?? this.id,
    tableId: tableId ?? this.tableId,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
  );
  TableSessionRow copyWithCompanion(TableSessionsCompanion data) {
    return TableSessionRow(
      id: data.id.present ? data.id.value : this.id,
      tableId: data.tableId.present ? data.tableId.value : this.tableId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TableSessionRow(')
          ..write('id: $id, ')
          ..write('tableId: $tableId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, tableId, startedAt, endedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TableSessionRow &&
          other.id == this.id &&
          other.tableId == this.tableId &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt);
}

class TableSessionsCompanion extends UpdateCompanion<TableSessionRow> {
  final Value<String> id;
  final Value<String> tableId;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<int> rowid;
  const TableSessionsCompanion({
    this.id = const Value.absent(),
    this.tableId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TableSessionsCompanion.insert({
    required String id,
    required String tableId,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tableId = Value(tableId),
       startedAt = Value(startedAt);
  static Insertable<TableSessionRow> custom({
    Expression<String>? id,
    Expression<String>? tableId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tableId != null) 'table_id': tableId,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TableSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? tableId,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<int>? rowid,
  }) {
    return TableSessionsCompanion(
      id: id ?? this.id,
      tableId: tableId ?? this.tableId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tableId.present) {
      map['table_id'] = Variable<String>(tableId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TableSessionsCompanion(')
          ..write('id: $id, ')
          ..write('tableId: $tableId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}key'],
          )!,
      value:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}value'],
          )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MenuDocumentsTable extends MenuDocuments
    with TableInfo<$MenuDocumentsTable, MenuDocumentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MenuDocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  List<GeneratedColumn> get $columns => [id, json, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'menu_documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<MenuDocumentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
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
  MenuDocumentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MenuDocumentRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      json:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}json'],
          )!,
      updatedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}updated_at'],
          )!,
    );
  }

  @override
  $MenuDocumentsTable createAlias(String alias) {
    return $MenuDocumentsTable(attachedDatabase, alias);
  }
}

class MenuDocumentRow extends DataClass implements Insertable<MenuDocumentRow> {
  final int id;
  final String json;
  final DateTime updatedAt;
  const MenuDocumentRow({
    required this.id,
    required this.json,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['json'] = Variable<String>(json);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MenuDocumentsCompanion toCompanion(bool nullToAbsent) {
    return MenuDocumentsCompanion(
      id: Value(id),
      json: Value(json),
      updatedAt: Value(updatedAt),
    );
  }

  factory MenuDocumentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MenuDocumentRow(
      id: serializer.fromJson<int>(json['id']),
      json: serializer.fromJson<String>(json['json']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'json': serializer.toJson<String>(json),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MenuDocumentRow copyWith({int? id, String? json, DateTime? updatedAt}) =>
      MenuDocumentRow(
        id: id ?? this.id,
        json: json ?? this.json,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  MenuDocumentRow copyWithCompanion(MenuDocumentsCompanion data) {
    return MenuDocumentRow(
      id: data.id.present ? data.id.value : this.id,
      json: data.json.present ? data.json.value : this.json,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MenuDocumentRow(')
          ..write('id: $id, ')
          ..write('json: $json, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, json, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MenuDocumentRow &&
          other.id == this.id &&
          other.json == this.json &&
          other.updatedAt == this.updatedAt);
}

class MenuDocumentsCompanion extends UpdateCompanion<MenuDocumentRow> {
  final Value<int> id;
  final Value<String> json;
  final Value<DateTime> updatedAt;
  const MenuDocumentsCompanion({
    this.id = const Value.absent(),
    this.json = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MenuDocumentsCompanion.insert({
    this.id = const Value.absent(),
    required String json,
    required DateTime updatedAt,
  }) : json = Value(json),
       updatedAt = Value(updatedAt);
  static Insertable<MenuDocumentRow> custom({
    Expression<int>? id,
    Expression<String>? json,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (json != null) 'json': json,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MenuDocumentsCompanion copyWith({
    Value<int>? id,
    Value<String>? json,
    Value<DateTime>? updatedAt,
  }) {
    return MenuDocumentsCompanion(
      id: id ?? this.id,
      json: json ?? this.json,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MenuDocumentsCompanion(')
          ..write('id: $id, ')
          ..write('json: $json, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PaymentQrsTable extends PaymentQrs
    with TableInfo<$PaymentQrsTable, PaymentQrRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentQrsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _methodIdMeta = const VerificationMeta(
    'methodId',
  );
  @override
  late final GeneratedColumn<String> methodId = GeneratedColumn<String>(
    'method_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<Uint8List> image = GeneratedColumn<Uint8List>(
    'image',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [methodId, image];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payment_qrs';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaymentQrRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('method_id')) {
      context.handle(
        _methodIdMeta,
        methodId.isAcceptableOrUnknown(data['method_id']!, _methodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_methodIdMeta);
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    } else if (isInserting) {
      context.missing(_imageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {methodId};
  @override
  PaymentQrRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentQrRow(
      methodId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}method_id'],
          )!,
      image:
          attachedDatabase.typeMapping.read(
            DriftSqlType.blob,
            data['${effectivePrefix}image'],
          )!,
    );
  }

  @override
  $PaymentQrsTable createAlias(String alias) {
    return $PaymentQrsTable(attachedDatabase, alias);
  }
}

class PaymentQrRow extends DataClass implements Insertable<PaymentQrRow> {
  final String methodId;
  final Uint8List image;
  const PaymentQrRow({required this.methodId, required this.image});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['method_id'] = Variable<String>(methodId);
    map['image'] = Variable<Uint8List>(image);
    return map;
  }

  PaymentQrsCompanion toCompanion(bool nullToAbsent) {
    return PaymentQrsCompanion(methodId: Value(methodId), image: Value(image));
  }

  factory PaymentQrRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentQrRow(
      methodId: serializer.fromJson<String>(json['methodId']),
      image: serializer.fromJson<Uint8List>(json['image']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'methodId': serializer.toJson<String>(methodId),
      'image': serializer.toJson<Uint8List>(image),
    };
  }

  PaymentQrRow copyWith({String? methodId, Uint8List? image}) => PaymentQrRow(
    methodId: methodId ?? this.methodId,
    image: image ?? this.image,
  );
  PaymentQrRow copyWithCompanion(PaymentQrsCompanion data) {
    return PaymentQrRow(
      methodId: data.methodId.present ? data.methodId.value : this.methodId,
      image: data.image.present ? data.image.value : this.image,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentQrRow(')
          ..write('methodId: $methodId, ')
          ..write('image: $image')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(methodId, $driftBlobEquality.hash(image));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentQrRow &&
          other.methodId == this.methodId &&
          $driftBlobEquality.equals(other.image, this.image));
}

class PaymentQrsCompanion extends UpdateCompanion<PaymentQrRow> {
  final Value<String> methodId;
  final Value<Uint8List> image;
  final Value<int> rowid;
  const PaymentQrsCompanion({
    this.methodId = const Value.absent(),
    this.image = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentQrsCompanion.insert({
    required String methodId,
    required Uint8List image,
    this.rowid = const Value.absent(),
  }) : methodId = Value(methodId),
       image = Value(image);
  static Insertable<PaymentQrRow> custom({
    Expression<String>? methodId,
    Expression<Uint8List>? image,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (methodId != null) 'method_id': methodId,
      if (image != null) 'image': image,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentQrsCompanion copyWith({
    Value<String>? methodId,
    Value<Uint8List>? image,
    Value<int>? rowid,
  }) {
    return PaymentQrsCompanion(
      methodId: methodId ?? this.methodId,
      image: image ?? this.image,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (methodId.present) {
      map['method_id'] = Variable<String>(methodId.value);
    }
    if (image.present) {
      map['image'] = Variable<Uint8List>(image.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentQrsCompanion(')
          ..write('methodId: $methodId, ')
          ..write('image: $image, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTable extends Expenses
    with TableInfo<$ExpensesTable, ExpenseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromDrawerMeta = const VerificationMeta(
    'fromDrawer',
  );
  @override
  late final GeneratedColumn<bool> fromDrawer = GeneratedColumn<bool>(
    'from_drawer',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("from_drawer" IN (0, 1))',
    ),
  );
  static const VerificationMeta _staffIdMeta = const VerificationMeta(
    'staffId',
  );
  @override
  late final GeneratedColumn<String> staffId = GeneratedColumn<String>(
    'staff_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    category,
    description,
    amount,
    fromDrawer,
    staffId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('from_drawer')) {
      context.handle(
        _fromDrawerMeta,
        fromDrawer.isAcceptableOrUnknown(data['from_drawer']!, _fromDrawerMeta),
      );
    } else if (isInserting) {
      context.missing(_fromDrawerMeta);
    }
    if (data.containsKey('staff_id')) {
      context.handle(
        _staffIdMeta,
        staffId.isAcceptableOrUnknown(data['staff_id']!, _staffIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      at:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}at'],
          )!,
      category:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}category'],
          )!,
      description:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}description'],
          )!,
      amount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}amount'],
          )!,
      fromDrawer:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}from_drawer'],
          )!,
      staffId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staff_id'],
      ),
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }
}

class ExpenseRow extends DataClass implements Insertable<ExpenseRow> {
  final String id;
  final DateTime at;
  final String category;
  final String description;
  final int amount;
  final bool fromDrawer;
  final String? staffId;
  const ExpenseRow({
    required this.id,
    required this.at,
    required this.category,
    required this.description,
    required this.amount,
    required this.fromDrawer,
    this.staffId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['at'] = Variable<DateTime>(at);
    map['category'] = Variable<String>(category);
    map['description'] = Variable<String>(description);
    map['amount'] = Variable<int>(amount);
    map['from_drawer'] = Variable<bool>(fromDrawer);
    if (!nullToAbsent || staffId != null) {
      map['staff_id'] = Variable<String>(staffId);
    }
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      at: Value(at),
      category: Value(category),
      description: Value(description),
      amount: Value(amount),
      fromDrawer: Value(fromDrawer),
      staffId:
          staffId == null && nullToAbsent
              ? const Value.absent()
              : Value(staffId),
    );
  }

  factory ExpenseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseRow(
      id: serializer.fromJson<String>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      category: serializer.fromJson<String>(json['category']),
      description: serializer.fromJson<String>(json['description']),
      amount: serializer.fromJson<int>(json['amount']),
      fromDrawer: serializer.fromJson<bool>(json['fromDrawer']),
      staffId: serializer.fromJson<String?>(json['staffId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'at': serializer.toJson<DateTime>(at),
      'category': serializer.toJson<String>(category),
      'description': serializer.toJson<String>(description),
      'amount': serializer.toJson<int>(amount),
      'fromDrawer': serializer.toJson<bool>(fromDrawer),
      'staffId': serializer.toJson<String?>(staffId),
    };
  }

  ExpenseRow copyWith({
    String? id,
    DateTime? at,
    String? category,
    String? description,
    int? amount,
    bool? fromDrawer,
    Value<String?> staffId = const Value.absent(),
  }) => ExpenseRow(
    id: id ?? this.id,
    at: at ?? this.at,
    category: category ?? this.category,
    description: description ?? this.description,
    amount: amount ?? this.amount,
    fromDrawer: fromDrawer ?? this.fromDrawer,
    staffId: staffId.present ? staffId.value : this.staffId,
  );
  ExpenseRow copyWithCompanion(ExpensesCompanion data) {
    return ExpenseRow(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      category: data.category.present ? data.category.value : this.category,
      description:
          data.description.present ? data.description.value : this.description,
      amount: data.amount.present ? data.amount.value : this.amount,
      fromDrawer:
          data.fromDrawer.present ? data.fromDrawer.value : this.fromDrawer,
      staffId: data.staffId.present ? data.staffId.value : this.staffId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseRow(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('category: $category, ')
          ..write('description: $description, ')
          ..write('amount: $amount, ')
          ..write('fromDrawer: $fromDrawer, ')
          ..write('staffId: $staffId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, at, category, description, amount, fromDrawer, staffId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseRow &&
          other.id == this.id &&
          other.at == this.at &&
          other.category == this.category &&
          other.description == this.description &&
          other.amount == this.amount &&
          other.fromDrawer == this.fromDrawer &&
          other.staffId == this.staffId);
}

class ExpensesCompanion extends UpdateCompanion<ExpenseRow> {
  final Value<String> id;
  final Value<DateTime> at;
  final Value<String> category;
  final Value<String> description;
  final Value<int> amount;
  final Value<bool> fromDrawer;
  final Value<String?> staffId;
  final Value<int> rowid;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.category = const Value.absent(),
    this.description = const Value.absent(),
    this.amount = const Value.absent(),
    this.fromDrawer = const Value.absent(),
    this.staffId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpensesCompanion.insert({
    required String id,
    required DateTime at,
    required String category,
    required String description,
    required int amount,
    required bool fromDrawer,
    this.staffId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       at = Value(at),
       category = Value(category),
       description = Value(description),
       amount = Value(amount),
       fromDrawer = Value(fromDrawer);
  static Insertable<ExpenseRow> custom({
    Expression<String>? id,
    Expression<DateTime>? at,
    Expression<String>? category,
    Expression<String>? description,
    Expression<int>? amount,
    Expression<bool>? fromDrawer,
    Expression<String>? staffId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (category != null) 'category': category,
      if (description != null) 'description': description,
      if (amount != null) 'amount': amount,
      if (fromDrawer != null) 'from_drawer': fromDrawer,
      if (staffId != null) 'staff_id': staffId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpensesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? at,
    Value<String>? category,
    Value<String>? description,
    Value<int>? amount,
    Value<bool>? fromDrawer,
    Value<String?>? staffId,
    Value<int>? rowid,
  }) {
    return ExpensesCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      category: category ?? this.category,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      fromDrawer: fromDrawer ?? this.fromDrawer,
      staffId: staffId ?? this.staffId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (fromDrawer.present) {
      map['from_drawer'] = Variable<bool>(fromDrawer.value);
    }
    if (staffId.present) {
      map['staff_id'] = Variable<String>(staffId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('category: $category, ')
          ..write('description: $description, ')
          ..write('amount: $amount, ')
          ..write('fromDrawer: $fromDrawer, ')
          ..write('staffId: $staffId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CashMovementsTable extends CashMovements
    with TableInfo<$CashMovementsTable, CashMovementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashMovementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, kind, amount, at, reason];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashMovementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashMovementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashMovementRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      kind:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}kind'],
          )!,
      amount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}amount'],
          )!,
      at:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}at'],
          )!,
      reason:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}reason'],
          )!,
    );
  }

  @override
  $CashMovementsTable createAlias(String alias) {
    return $CashMovementsTable(attachedDatabase, alias);
  }
}

class CashMovementRow extends DataClass implements Insertable<CashMovementRow> {
  final int id;
  final String kind;
  final int amount;
  final DateTime at;
  final String reason;
  const CashMovementRow({
    required this.id,
    required this.kind,
    required this.amount,
    required this.at,
    required this.reason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['amount'] = Variable<int>(amount);
    map['at'] = Variable<DateTime>(at);
    map['reason'] = Variable<String>(reason);
    return map;
  }

  CashMovementsCompanion toCompanion(bool nullToAbsent) {
    return CashMovementsCompanion(
      id: Value(id),
      kind: Value(kind),
      amount: Value(amount),
      at: Value(at),
      reason: Value(reason),
    );
  }

  factory CashMovementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashMovementRow(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      amount: serializer.fromJson<int>(json['amount']),
      at: serializer.fromJson<DateTime>(json['at']),
      reason: serializer.fromJson<String>(json['reason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'amount': serializer.toJson<int>(amount),
      'at': serializer.toJson<DateTime>(at),
      'reason': serializer.toJson<String>(reason),
    };
  }

  CashMovementRow copyWith({
    int? id,
    String? kind,
    int? amount,
    DateTime? at,
    String? reason,
  }) => CashMovementRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    at: at ?? this.at,
    reason: reason ?? this.reason,
  );
  CashMovementRow copyWithCompanion(CashMovementsCompanion data) {
    return CashMovementRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      at: data.at.present ? data.at.value : this.at,
      reason: data.reason.present ? data.reason.value : this.reason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashMovementRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('at: $at, ')
          ..write('reason: $reason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, amount, at, reason);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashMovementRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.at == this.at &&
          other.reason == this.reason);
}

class CashMovementsCompanion extends UpdateCompanion<CashMovementRow> {
  final Value<int> id;
  final Value<String> kind;
  final Value<int> amount;
  final Value<DateTime> at;
  final Value<String> reason;
  const CashMovementsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.at = const Value.absent(),
    this.reason = const Value.absent(),
  });
  CashMovementsCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required int amount,
    required DateTime at,
    required String reason,
  }) : kind = Value(kind),
       amount = Value(amount),
       at = Value(at),
       reason = Value(reason);
  static Insertable<CashMovementRow> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<int>? amount,
    Expression<DateTime>? at,
    Expression<String>? reason,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (at != null) 'at': at,
      if (reason != null) 'reason': reason,
    });
  }

  CashMovementsCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<int>? amount,
    Value<DateTime>? at,
    Value<String>? reason,
  }) {
    return CashMovementsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      at: at ?? this.at,
      reason: reason ?? this.reason,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashMovementsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('at: $at, ')
          ..write('reason: $reason')
          ..write(')'))
        .toString();
  }
}

class $RefundsTable extends Refunds with TableInfo<$RefundsTable, RefundRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RefundsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES orders (id)',
    ),
  );
  static const VerificationMeta _methodIdMeta = const VerificationMeta(
    'methodId',
  );
  @override
  late final GeneratedColumn<String> methodId = GeneratedColumn<String>(
    'method_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodNameMeta = const VerificationMeta(
    'methodName',
  );
  @override
  late final GeneratedColumn<String> methodName = GeneratedColumn<String>(
    'method_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodKindMeta = const VerificationMeta(
    'methodKind',
  );
  @override
  late final GeneratedColumn<String> methodKind = GeneratedColumn<String>(
    'method_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _staffIdMeta = const VerificationMeta(
    'staffId',
  );
  @override
  late final GeneratedColumn<String> staffId = GeneratedColumn<String>(
    'staff_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    orderId,
    methodId,
    methodName,
    methodKind,
    amount,
    at,
    reason,
    staffId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'refunds';
  @override
  VerificationContext validateIntegrity(
    Insertable<RefundRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('method_id')) {
      context.handle(
        _methodIdMeta,
        methodId.isAcceptableOrUnknown(data['method_id']!, _methodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_methodIdMeta);
    }
    if (data.containsKey('method_name')) {
      context.handle(
        _methodNameMeta,
        methodName.isAcceptableOrUnknown(data['method_name']!, _methodNameMeta),
      );
    } else if (isInserting) {
      context.missing(_methodNameMeta);
    }
    if (data.containsKey('method_kind')) {
      context.handle(
        _methodKindMeta,
        methodKind.isAcceptableOrUnknown(data['method_kind']!, _methodKindMeta),
      );
    } else if (isInserting) {
      context.missing(_methodKindMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('staff_id')) {
      context.handle(
        _staffIdMeta,
        staffId.isAcceptableOrUnknown(data['staff_id']!, _staffIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RefundRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RefundRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      orderId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}order_id'],
          )!,
      methodId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}method_id'],
          )!,
      methodName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}method_name'],
          )!,
      methodKind:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}method_kind'],
          )!,
      amount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}amount'],
          )!,
      at:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}at'],
          )!,
      reason:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}reason'],
          )!,
      staffId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staff_id'],
      ),
    );
  }

  @override
  $RefundsTable createAlias(String alias) {
    return $RefundsTable(attachedDatabase, alias);
  }
}

class RefundRow extends DataClass implements Insertable<RefundRow> {
  final int id;
  final String orderId;
  final String methodId;
  final String methodName;
  final String methodKind;
  final int amount;
  final DateTime at;
  final String reason;
  final String? staffId;
  const RefundRow({
    required this.id,
    required this.orderId,
    required this.methodId,
    required this.methodName,
    required this.methodKind,
    required this.amount,
    required this.at,
    required this.reason,
    this.staffId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['order_id'] = Variable<String>(orderId);
    map['method_id'] = Variable<String>(methodId);
    map['method_name'] = Variable<String>(methodName);
    map['method_kind'] = Variable<String>(methodKind);
    map['amount'] = Variable<int>(amount);
    map['at'] = Variable<DateTime>(at);
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || staffId != null) {
      map['staff_id'] = Variable<String>(staffId);
    }
    return map;
  }

  RefundsCompanion toCompanion(bool nullToAbsent) {
    return RefundsCompanion(
      id: Value(id),
      orderId: Value(orderId),
      methodId: Value(methodId),
      methodName: Value(methodName),
      methodKind: Value(methodKind),
      amount: Value(amount),
      at: Value(at),
      reason: Value(reason),
      staffId:
          staffId == null && nullToAbsent
              ? const Value.absent()
              : Value(staffId),
    );
  }

  factory RefundRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RefundRow(
      id: serializer.fromJson<int>(json['id']),
      orderId: serializer.fromJson<String>(json['orderId']),
      methodId: serializer.fromJson<String>(json['methodId']),
      methodName: serializer.fromJson<String>(json['methodName']),
      methodKind: serializer.fromJson<String>(json['methodKind']),
      amount: serializer.fromJson<int>(json['amount']),
      at: serializer.fromJson<DateTime>(json['at']),
      reason: serializer.fromJson<String>(json['reason']),
      staffId: serializer.fromJson<String?>(json['staffId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'orderId': serializer.toJson<String>(orderId),
      'methodId': serializer.toJson<String>(methodId),
      'methodName': serializer.toJson<String>(methodName),
      'methodKind': serializer.toJson<String>(methodKind),
      'amount': serializer.toJson<int>(amount),
      'at': serializer.toJson<DateTime>(at),
      'reason': serializer.toJson<String>(reason),
      'staffId': serializer.toJson<String?>(staffId),
    };
  }

  RefundRow copyWith({
    int? id,
    String? orderId,
    String? methodId,
    String? methodName,
    String? methodKind,
    int? amount,
    DateTime? at,
    String? reason,
    Value<String?> staffId = const Value.absent(),
  }) => RefundRow(
    id: id ?? this.id,
    orderId: orderId ?? this.orderId,
    methodId: methodId ?? this.methodId,
    methodName: methodName ?? this.methodName,
    methodKind: methodKind ?? this.methodKind,
    amount: amount ?? this.amount,
    at: at ?? this.at,
    reason: reason ?? this.reason,
    staffId: staffId.present ? staffId.value : this.staffId,
  );
  RefundRow copyWithCompanion(RefundsCompanion data) {
    return RefundRow(
      id: data.id.present ? data.id.value : this.id,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      methodId: data.methodId.present ? data.methodId.value : this.methodId,
      methodName:
          data.methodName.present ? data.methodName.value : this.methodName,
      methodKind:
          data.methodKind.present ? data.methodKind.value : this.methodKind,
      amount: data.amount.present ? data.amount.value : this.amount,
      at: data.at.present ? data.at.value : this.at,
      reason: data.reason.present ? data.reason.value : this.reason,
      staffId: data.staffId.present ? data.staffId.value : this.staffId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RefundRow(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('methodId: $methodId, ')
          ..write('methodName: $methodName, ')
          ..write('methodKind: $methodKind, ')
          ..write('amount: $amount, ')
          ..write('at: $at, ')
          ..write('reason: $reason, ')
          ..write('staffId: $staffId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    orderId,
    methodId,
    methodName,
    methodKind,
    amount,
    at,
    reason,
    staffId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RefundRow &&
          other.id == this.id &&
          other.orderId == this.orderId &&
          other.methodId == this.methodId &&
          other.methodName == this.methodName &&
          other.methodKind == this.methodKind &&
          other.amount == this.amount &&
          other.at == this.at &&
          other.reason == this.reason &&
          other.staffId == this.staffId);
}

class RefundsCompanion extends UpdateCompanion<RefundRow> {
  final Value<int> id;
  final Value<String> orderId;
  final Value<String> methodId;
  final Value<String> methodName;
  final Value<String> methodKind;
  final Value<int> amount;
  final Value<DateTime> at;
  final Value<String> reason;
  final Value<String?> staffId;
  const RefundsCompanion({
    this.id = const Value.absent(),
    this.orderId = const Value.absent(),
    this.methodId = const Value.absent(),
    this.methodName = const Value.absent(),
    this.methodKind = const Value.absent(),
    this.amount = const Value.absent(),
    this.at = const Value.absent(),
    this.reason = const Value.absent(),
    this.staffId = const Value.absent(),
  });
  RefundsCompanion.insert({
    this.id = const Value.absent(),
    required String orderId,
    required String methodId,
    required String methodName,
    required String methodKind,
    required int amount,
    required DateTime at,
    required String reason,
    this.staffId = const Value.absent(),
  }) : orderId = Value(orderId),
       methodId = Value(methodId),
       methodName = Value(methodName),
       methodKind = Value(methodKind),
       amount = Value(amount),
       at = Value(at),
       reason = Value(reason);
  static Insertable<RefundRow> custom({
    Expression<int>? id,
    Expression<String>? orderId,
    Expression<String>? methodId,
    Expression<String>? methodName,
    Expression<String>? methodKind,
    Expression<int>? amount,
    Expression<DateTime>? at,
    Expression<String>? reason,
    Expression<String>? staffId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (orderId != null) 'order_id': orderId,
      if (methodId != null) 'method_id': methodId,
      if (methodName != null) 'method_name': methodName,
      if (methodKind != null) 'method_kind': methodKind,
      if (amount != null) 'amount': amount,
      if (at != null) 'at': at,
      if (reason != null) 'reason': reason,
      if (staffId != null) 'staff_id': staffId,
    });
  }

  RefundsCompanion copyWith({
    Value<int>? id,
    Value<String>? orderId,
    Value<String>? methodId,
    Value<String>? methodName,
    Value<String>? methodKind,
    Value<int>? amount,
    Value<DateTime>? at,
    Value<String>? reason,
    Value<String?>? staffId,
  }) {
    return RefundsCompanion(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      methodId: methodId ?? this.methodId,
      methodName: methodName ?? this.methodName,
      methodKind: methodKind ?? this.methodKind,
      amount: amount ?? this.amount,
      at: at ?? this.at,
      reason: reason ?? this.reason,
      staffId: staffId ?? this.staffId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (methodId.present) {
      map['method_id'] = Variable<String>(methodId.value);
    }
    if (methodName.present) {
      map['method_name'] = Variable<String>(methodName.value);
    }
    if (methodKind.present) {
      map['method_kind'] = Variable<String>(methodKind.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (staffId.present) {
      map['staff_id'] = Variable<String>(staffId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RefundsCompanion(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('methodId: $methodId, ')
          ..write('methodName: $methodName, ')
          ..write('methodKind: $methodKind, ')
          ..write('amount: $amount, ')
          ..write('at: $at, ')
          ..write('reason: $reason, ')
          ..write('staffId: $staffId')
          ..write(')'))
        .toString();
  }
}

class $BusinessDaysTable extends BusinessDays
    with TableInfo<$BusinessDaysTable, BusinessDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BusinessDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _floatMeta = const VerificationMeta('float');
  @override
  late final GeneratedColumn<int> float = GeneratedColumn<int>(
    'float',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<DateTime> closedAt = GeneratedColumn<DateTime>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countedCashMeta = const VerificationMeta(
    'countedCash',
  );
  @override
  late final GeneratedColumn<int> countedCash = GeneratedColumn<int>(
    'counted_cash',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closingNoteMeta = const VerificationMeta(
    'closingNote',
  );
  @override
  late final GeneratedColumn<String> closingNote = GeneratedColumn<String>(
    'closing_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    float,
    openedAt,
    closedAt,
    countedCash,
    closingNote,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'business_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<BusinessDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('float')) {
      context.handle(
        _floatMeta,
        float.isAcceptableOrUnknown(data['float']!, _floatMeta),
      );
    } else if (isInserting) {
      context.missing(_floatMeta);
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_openedAtMeta);
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    if (data.containsKey('counted_cash')) {
      context.handle(
        _countedCashMeta,
        countedCash.isAcceptableOrUnknown(
          data['counted_cash']!,
          _countedCashMeta,
        ),
      );
    }
    if (data.containsKey('closing_note')) {
      context.handle(
        _closingNoteMeta,
        closingNote.isAcceptableOrUnknown(
          data['closing_note']!,
          _closingNoteMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  BusinessDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BusinessDayRow(
      date:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}date'],
          )!,
      float:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}float'],
          )!,
      openedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}opened_at'],
          )!,
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}closed_at'],
      ),
      countedCash: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}counted_cash'],
      ),
      closingNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}closing_note'],
      ),
    );
  }

  @override
  $BusinessDaysTable createAlias(String alias) {
    return $BusinessDaysTable(attachedDatabase, alias);
  }
}

class BusinessDayRow extends DataClass implements Insertable<BusinessDayRow> {
  final String date;
  final int float;
  final DateTime openedAt;
  final DateTime? closedAt;
  final int? countedCash;
  final String? closingNote;
  const BusinessDayRow({
    required this.date,
    required this.float,
    required this.openedAt,
    this.closedAt,
    this.countedCash,
    this.closingNote,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<String>(date);
    map['float'] = Variable<int>(float);
    map['opened_at'] = Variable<DateTime>(openedAt);
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<DateTime>(closedAt);
    }
    if (!nullToAbsent || countedCash != null) {
      map['counted_cash'] = Variable<int>(countedCash);
    }
    if (!nullToAbsent || closingNote != null) {
      map['closing_note'] = Variable<String>(closingNote);
    }
    return map;
  }

  BusinessDaysCompanion toCompanion(bool nullToAbsent) {
    return BusinessDaysCompanion(
      date: Value(date),
      float: Value(float),
      openedAt: Value(openedAt),
      closedAt:
          closedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(closedAt),
      countedCash:
          countedCash == null && nullToAbsent
              ? const Value.absent()
              : Value(countedCash),
      closingNote:
          closingNote == null && nullToAbsent
              ? const Value.absent()
              : Value(closingNote),
    );
  }

  factory BusinessDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BusinessDayRow(
      date: serializer.fromJson<String>(json['date']),
      float: serializer.fromJson<int>(json['float']),
      openedAt: serializer.fromJson<DateTime>(json['openedAt']),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
      countedCash: serializer.fromJson<int?>(json['countedCash']),
      closingNote: serializer.fromJson<String?>(json['closingNote']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<String>(date),
      'float': serializer.toJson<int>(float),
      'openedAt': serializer.toJson<DateTime>(openedAt),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
      'countedCash': serializer.toJson<int?>(countedCash),
      'closingNote': serializer.toJson<String?>(closingNote),
    };
  }

  BusinessDayRow copyWith({
    String? date,
    int? float,
    DateTime? openedAt,
    Value<DateTime?> closedAt = const Value.absent(),
    Value<int?> countedCash = const Value.absent(),
    Value<String?> closingNote = const Value.absent(),
  }) => BusinessDayRow(
    date: date ?? this.date,
    float: float ?? this.float,
    openedAt: openedAt ?? this.openedAt,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    countedCash: countedCash.present ? countedCash.value : this.countedCash,
    closingNote: closingNote.present ? closingNote.value : this.closingNote,
  );
  BusinessDayRow copyWithCompanion(BusinessDaysCompanion data) {
    return BusinessDayRow(
      date: data.date.present ? data.date.value : this.date,
      float: data.float.present ? data.float.value : this.float,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      countedCash:
          data.countedCash.present ? data.countedCash.value : this.countedCash,
      closingNote:
          data.closingNote.present ? data.closingNote.value : this.closingNote,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BusinessDayRow(')
          ..write('date: $date, ')
          ..write('float: $float, ')
          ..write('openedAt: $openedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('countedCash: $countedCash, ')
          ..write('closingNote: $closingNote')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(date, float, openedAt, closedAt, countedCash, closingNote);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BusinessDayRow &&
          other.date == this.date &&
          other.float == this.float &&
          other.openedAt == this.openedAt &&
          other.closedAt == this.closedAt &&
          other.countedCash == this.countedCash &&
          other.closingNote == this.closingNote);
}

class BusinessDaysCompanion extends UpdateCompanion<BusinessDayRow> {
  final Value<String> date;
  final Value<int> float;
  final Value<DateTime> openedAt;
  final Value<DateTime?> closedAt;
  final Value<int?> countedCash;
  final Value<String?> closingNote;
  final Value<int> rowid;
  const BusinessDaysCompanion({
    this.date = const Value.absent(),
    this.float = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.countedCash = const Value.absent(),
    this.closingNote = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BusinessDaysCompanion.insert({
    required String date,
    required int float,
    required DateTime openedAt,
    this.closedAt = const Value.absent(),
    this.countedCash = const Value.absent(),
    this.closingNote = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       float = Value(float),
       openedAt = Value(openedAt);
  static Insertable<BusinessDayRow> custom({
    Expression<String>? date,
    Expression<int>? float,
    Expression<DateTime>? openedAt,
    Expression<DateTime>? closedAt,
    Expression<int>? countedCash,
    Expression<String>? closingNote,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (float != null) 'float': float,
      if (openedAt != null) 'opened_at': openedAt,
      if (closedAt != null) 'closed_at': closedAt,
      if (countedCash != null) 'counted_cash': countedCash,
      if (closingNote != null) 'closing_note': closingNote,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BusinessDaysCompanion copyWith({
    Value<String>? date,
    Value<int>? float,
    Value<DateTime>? openedAt,
    Value<DateTime?>? closedAt,
    Value<int?>? countedCash,
    Value<String?>? closingNote,
    Value<int>? rowid,
  }) {
    return BusinessDaysCompanion(
      date: date ?? this.date,
      float: float ?? this.float,
      openedAt: openedAt ?? this.openedAt,
      closedAt: closedAt ?? this.closedAt,
      countedCash: countedCash ?? this.countedCash,
      closingNote: closingNote ?? this.closingNote,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (float.present) {
      map['float'] = Variable<int>(float.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<DateTime>(closedAt.value);
    }
    if (countedCash.present) {
      map['counted_cash'] = Variable<int>(countedCash.value);
    }
    if (closingNote.present) {
      map['closing_note'] = Variable<String>(closingNote.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BusinessDaysCompanion(')
          ..write('date: $date, ')
          ..write('float: $float, ')
          ..write('openedAt: $openedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('countedCash: $countedCash, ')
          ..write('closingNote: $closingNote, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppStateTable extends AppState
    with TableInfo<$AppStateTable, AppStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppStateRow(
      key:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}key'],
          )!,
      value:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}value'],
          )!,
    );
  }

  @override
  $AppStateTable createAlias(String alias) {
    return $AppStateTable(attachedDatabase, alias);
  }
}

class AppStateRow extends DataClass implements Insertable<AppStateRow> {
  final String key;
  final String value;
  const AppStateRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppStateCompanion toCompanion(bool nullToAbsent) {
    return AppStateCompanion(key: Value(key), value: Value(value));
  }

  factory AppStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppStateRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppStateRow copyWith({String? key, String? value}) =>
      AppStateRow(key: key ?? this.key, value: value ?? this.value);
  AppStateRow copyWithCompanion(AppStateCompanion data) {
    return AppStateRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppStateRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppStateRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppStateCompanion extends UpdateCompanion<AppStateRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppStateCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppStateCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppStateRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppStateCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppStateCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppStateCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SuppliersTable extends Suppliers
    with TableInfo<$SuppliersTable, SupplierRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SuppliersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _contactMeta = const VerificationMeta(
    'contact',
  );
  @override
  late final GeneratedColumn<String> contact = GeneratedColumn<String>(
    'contact',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, contact];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'suppliers';
  @override
  VerificationContext validateIntegrity(
    Insertable<SupplierRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('contact')) {
      context.handle(
        _contactMeta,
        contact.isAcceptableOrUnknown(data['contact']!, _contactMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SupplierRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SupplierRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      contact:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}contact'],
          )!,
    );
  }

  @override
  $SuppliersTable createAlias(String alias) {
    return $SuppliersTable(attachedDatabase, alias);
  }
}

class SupplierRow extends DataClass implements Insertable<SupplierRow> {
  final String id;
  final String name;
  final String contact;
  const SupplierRow({
    required this.id,
    required this.name,
    required this.contact,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['contact'] = Variable<String>(contact);
    return map;
  }

  SuppliersCompanion toCompanion(bool nullToAbsent) {
    return SuppliersCompanion(
      id: Value(id),
      name: Value(name),
      contact: Value(contact),
    );
  }

  factory SupplierRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SupplierRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      contact: serializer.fromJson<String>(json['contact']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'contact': serializer.toJson<String>(contact),
    };
  }

  SupplierRow copyWith({String? id, String? name, String? contact}) =>
      SupplierRow(
        id: id ?? this.id,
        name: name ?? this.name,
        contact: contact ?? this.contact,
      );
  SupplierRow copyWithCompanion(SuppliersCompanion data) {
    return SupplierRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      contact: data.contact.present ? data.contact.value : this.contact,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SupplierRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('contact: $contact')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, contact);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SupplierRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.contact == this.contact);
}

class SuppliersCompanion extends UpdateCompanion<SupplierRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> contact;
  final Value<int> rowid;
  const SuppliersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.contact = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SuppliersCompanion.insert({
    required String id,
    required String name,
    this.contact = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<SupplierRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? contact,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (contact != null) 'contact': contact,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SuppliersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? contact,
    Value<int>? rowid,
  }) {
    return SuppliersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      contact: contact ?? this.contact,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (contact.present) {
      map['contact'] = Variable<String>(contact.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SuppliersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('contact: $contact, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IngredientsTable extends Ingredients
    with TableInfo<$IngredientsTable, IngredientRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IngredientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packNameMeta = const VerificationMeta(
    'packName',
  );
  @override
  late final GeneratedColumn<String> packName = GeneratedColumn<String>(
    'pack_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _packSizeMeta = const VerificationMeta(
    'packSize',
  );
  @override
  late final GeneratedColumn<int> packSize = GeneratedColumn<int>(
    'pack_size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supplierIdMeta = const VerificationMeta(
    'supplierId',
  );
  @override
  late final GeneratedColumn<String> supplierId = GeneratedColumn<String>(
    'supplier_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lowAtMeta = const VerificationMeta('lowAt');
  @override
  late final GeneratedColumn<int> lowAt = GeneratedColumn<int>(
    'low_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _autoSoldOutMeta = const VerificationMeta(
    'autoSoldOut',
  );
  @override
  late final GeneratedColumn<bool> autoSoldOut = GeneratedColumn<bool>(
    'auto_sold_out',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_sold_out" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _onHandMeta = const VerificationMeta('onHand');
  @override
  late final GeneratedColumn<int> onHand = GeneratedColumn<int>(
    'on_hand',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<int> cost = GeneratedColumn<int>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _batchMakesMeta = const VerificationMeta(
    'batchMakes',
  );
  @override
  late final GeneratedColumn<int> batchMakes = GeneratedColumn<int>(
    'batch_makes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countedAtMeta = const VerificationMeta(
    'countedAt',
  );
  @override
  late final GeneratedColumn<DateTime> countedAt = GeneratedColumn<DateTime>(
    'counted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    unit,
    packName,
    packSize,
    supplierId,
    lowAt,
    target,
    autoSoldOut,
    onHand,
    cost,
    batchMakes,
    countedAt,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ingredients';
  @override
  VerificationContext validateIntegrity(
    Insertable<IngredientRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('pack_name')) {
      context.handle(
        _packNameMeta,
        packName.isAcceptableOrUnknown(data['pack_name']!, _packNameMeta),
      );
    }
    if (data.containsKey('pack_size')) {
      context.handle(
        _packSizeMeta,
        packSize.isAcceptableOrUnknown(data['pack_size']!, _packSizeMeta),
      );
    }
    if (data.containsKey('supplier_id')) {
      context.handle(
        _supplierIdMeta,
        supplierId.isAcceptableOrUnknown(data['supplier_id']!, _supplierIdMeta),
      );
    }
    if (data.containsKey('low_at')) {
      context.handle(
        _lowAtMeta,
        lowAt.isAcceptableOrUnknown(data['low_at']!, _lowAtMeta),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('auto_sold_out')) {
      context.handle(
        _autoSoldOutMeta,
        autoSoldOut.isAcceptableOrUnknown(
          data['auto_sold_out']!,
          _autoSoldOutMeta,
        ),
      );
    }
    if (data.containsKey('on_hand')) {
      context.handle(
        _onHandMeta,
        onHand.isAcceptableOrUnknown(data['on_hand']!, _onHandMeta),
      );
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('batch_makes')) {
      context.handle(
        _batchMakesMeta,
        batchMakes.isAcceptableOrUnknown(data['batch_makes']!, _batchMakesMeta),
      );
    }
    if (data.containsKey('counted_at')) {
      context.handle(
        _countedAtMeta,
        countedAt.isAcceptableOrUnknown(data['counted_at']!, _countedAtMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IngredientRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IngredientRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      unit:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}unit'],
          )!,
      packName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}pack_name'],
          )!,
      packSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pack_size'],
      ),
      supplierId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_id'],
      ),
      lowAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}low_at'],
      ),
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      ),
      autoSoldOut:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}auto_sold_out'],
          )!,
      onHand:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}on_hand'],
          )!,
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost'],
      ),
      batchMakes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}batch_makes'],
      ),
      countedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}counted_at'],
      ),
      active:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}active'],
          )!,
    );
  }

  @override
  $IngredientsTable createAlias(String alias) {
    return $IngredientsTable(attachedDatabase, alias);
  }
}

class IngredientRow extends DataClass implements Insertable<IngredientRow> {
  final String id;
  final String name;
  final String unit;
  final String packName;
  final int? packSize;
  final String? supplierId;
  final int? lowAt;
  final int? target;
  final bool autoSoldOut;

  /// Always the sum of its movements; kept here so a sale reads one row.
  final int onHand;

  /// Average price of a thousand units, once known.
  final int? cost;

  /// How much one batch makes, when it is made here.
  final int? batchMakes;
  final DateTime? countedAt;
  final bool active;
  const IngredientRow({
    required this.id,
    required this.name,
    required this.unit,
    required this.packName,
    this.packSize,
    this.supplierId,
    this.lowAt,
    this.target,
    required this.autoSoldOut,
    required this.onHand,
    this.cost,
    this.batchMakes,
    this.countedAt,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['unit'] = Variable<String>(unit);
    map['pack_name'] = Variable<String>(packName);
    if (!nullToAbsent || packSize != null) {
      map['pack_size'] = Variable<int>(packSize);
    }
    if (!nullToAbsent || supplierId != null) {
      map['supplier_id'] = Variable<String>(supplierId);
    }
    if (!nullToAbsent || lowAt != null) {
      map['low_at'] = Variable<int>(lowAt);
    }
    if (!nullToAbsent || target != null) {
      map['target'] = Variable<int>(target);
    }
    map['auto_sold_out'] = Variable<bool>(autoSoldOut);
    map['on_hand'] = Variable<int>(onHand);
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<int>(cost);
    }
    if (!nullToAbsent || batchMakes != null) {
      map['batch_makes'] = Variable<int>(batchMakes);
    }
    if (!nullToAbsent || countedAt != null) {
      map['counted_at'] = Variable<DateTime>(countedAt);
    }
    map['active'] = Variable<bool>(active);
    return map;
  }

  IngredientsCompanion toCompanion(bool nullToAbsent) {
    return IngredientsCompanion(
      id: Value(id),
      name: Value(name),
      unit: Value(unit),
      packName: Value(packName),
      packSize:
          packSize == null && nullToAbsent
              ? const Value.absent()
              : Value(packSize),
      supplierId:
          supplierId == null && nullToAbsent
              ? const Value.absent()
              : Value(supplierId),
      lowAt:
          lowAt == null && nullToAbsent ? const Value.absent() : Value(lowAt),
      target:
          target == null && nullToAbsent ? const Value.absent() : Value(target),
      autoSoldOut: Value(autoSoldOut),
      onHand: Value(onHand),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      batchMakes:
          batchMakes == null && nullToAbsent
              ? const Value.absent()
              : Value(batchMakes),
      countedAt:
          countedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(countedAt),
      active: Value(active),
    );
  }

  factory IngredientRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IngredientRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      unit: serializer.fromJson<String>(json['unit']),
      packName: serializer.fromJson<String>(json['packName']),
      packSize: serializer.fromJson<int?>(json['packSize']),
      supplierId: serializer.fromJson<String?>(json['supplierId']),
      lowAt: serializer.fromJson<int?>(json['lowAt']),
      target: serializer.fromJson<int?>(json['target']),
      autoSoldOut: serializer.fromJson<bool>(json['autoSoldOut']),
      onHand: serializer.fromJson<int>(json['onHand']),
      cost: serializer.fromJson<int?>(json['cost']),
      batchMakes: serializer.fromJson<int?>(json['batchMakes']),
      countedAt: serializer.fromJson<DateTime?>(json['countedAt']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'unit': serializer.toJson<String>(unit),
      'packName': serializer.toJson<String>(packName),
      'packSize': serializer.toJson<int?>(packSize),
      'supplierId': serializer.toJson<String?>(supplierId),
      'lowAt': serializer.toJson<int?>(lowAt),
      'target': serializer.toJson<int?>(target),
      'autoSoldOut': serializer.toJson<bool>(autoSoldOut),
      'onHand': serializer.toJson<int>(onHand),
      'cost': serializer.toJson<int?>(cost),
      'batchMakes': serializer.toJson<int?>(batchMakes),
      'countedAt': serializer.toJson<DateTime?>(countedAt),
      'active': serializer.toJson<bool>(active),
    };
  }

  IngredientRow copyWith({
    String? id,
    String? name,
    String? unit,
    String? packName,
    Value<int?> packSize = const Value.absent(),
    Value<String?> supplierId = const Value.absent(),
    Value<int?> lowAt = const Value.absent(),
    Value<int?> target = const Value.absent(),
    bool? autoSoldOut,
    int? onHand,
    Value<int?> cost = const Value.absent(),
    Value<int?> batchMakes = const Value.absent(),
    Value<DateTime?> countedAt = const Value.absent(),
    bool? active,
  }) => IngredientRow(
    id: id ?? this.id,
    name: name ?? this.name,
    unit: unit ?? this.unit,
    packName: packName ?? this.packName,
    packSize: packSize.present ? packSize.value : this.packSize,
    supplierId: supplierId.present ? supplierId.value : this.supplierId,
    lowAt: lowAt.present ? lowAt.value : this.lowAt,
    target: target.present ? target.value : this.target,
    autoSoldOut: autoSoldOut ?? this.autoSoldOut,
    onHand: onHand ?? this.onHand,
    cost: cost.present ? cost.value : this.cost,
    batchMakes: batchMakes.present ? batchMakes.value : this.batchMakes,
    countedAt: countedAt.present ? countedAt.value : this.countedAt,
    active: active ?? this.active,
  );
  IngredientRow copyWithCompanion(IngredientsCompanion data) {
    return IngredientRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      unit: data.unit.present ? data.unit.value : this.unit,
      packName: data.packName.present ? data.packName.value : this.packName,
      packSize: data.packSize.present ? data.packSize.value : this.packSize,
      supplierId:
          data.supplierId.present ? data.supplierId.value : this.supplierId,
      lowAt: data.lowAt.present ? data.lowAt.value : this.lowAt,
      target: data.target.present ? data.target.value : this.target,
      autoSoldOut:
          data.autoSoldOut.present ? data.autoSoldOut.value : this.autoSoldOut,
      onHand: data.onHand.present ? data.onHand.value : this.onHand,
      cost: data.cost.present ? data.cost.value : this.cost,
      batchMakes:
          data.batchMakes.present ? data.batchMakes.value : this.batchMakes,
      countedAt: data.countedAt.present ? data.countedAt.value : this.countedAt,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IngredientRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('unit: $unit, ')
          ..write('packName: $packName, ')
          ..write('packSize: $packSize, ')
          ..write('supplierId: $supplierId, ')
          ..write('lowAt: $lowAt, ')
          ..write('target: $target, ')
          ..write('autoSoldOut: $autoSoldOut, ')
          ..write('onHand: $onHand, ')
          ..write('cost: $cost, ')
          ..write('batchMakes: $batchMakes, ')
          ..write('countedAt: $countedAt, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    unit,
    packName,
    packSize,
    supplierId,
    lowAt,
    target,
    autoSoldOut,
    onHand,
    cost,
    batchMakes,
    countedAt,
    active,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IngredientRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.unit == this.unit &&
          other.packName == this.packName &&
          other.packSize == this.packSize &&
          other.supplierId == this.supplierId &&
          other.lowAt == this.lowAt &&
          other.target == this.target &&
          other.autoSoldOut == this.autoSoldOut &&
          other.onHand == this.onHand &&
          other.cost == this.cost &&
          other.batchMakes == this.batchMakes &&
          other.countedAt == this.countedAt &&
          other.active == this.active);
}

class IngredientsCompanion extends UpdateCompanion<IngredientRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> unit;
  final Value<String> packName;
  final Value<int?> packSize;
  final Value<String?> supplierId;
  final Value<int?> lowAt;
  final Value<int?> target;
  final Value<bool> autoSoldOut;
  final Value<int> onHand;
  final Value<int?> cost;
  final Value<int?> batchMakes;
  final Value<DateTime?> countedAt;
  final Value<bool> active;
  final Value<int> rowid;
  const IngredientsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.unit = const Value.absent(),
    this.packName = const Value.absent(),
    this.packSize = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.lowAt = const Value.absent(),
    this.target = const Value.absent(),
    this.autoSoldOut = const Value.absent(),
    this.onHand = const Value.absent(),
    this.cost = const Value.absent(),
    this.batchMakes = const Value.absent(),
    this.countedAt = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IngredientsCompanion.insert({
    required String id,
    required String name,
    required String unit,
    this.packName = const Value.absent(),
    this.packSize = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.lowAt = const Value.absent(),
    this.target = const Value.absent(),
    this.autoSoldOut = const Value.absent(),
    this.onHand = const Value.absent(),
    this.cost = const Value.absent(),
    this.batchMakes = const Value.absent(),
    this.countedAt = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       unit = Value(unit);
  static Insertable<IngredientRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? unit,
    Expression<String>? packName,
    Expression<int>? packSize,
    Expression<String>? supplierId,
    Expression<int>? lowAt,
    Expression<int>? target,
    Expression<bool>? autoSoldOut,
    Expression<int>? onHand,
    Expression<int>? cost,
    Expression<int>? batchMakes,
    Expression<DateTime>? countedAt,
    Expression<bool>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (unit != null) 'unit': unit,
      if (packName != null) 'pack_name': packName,
      if (packSize != null) 'pack_size': packSize,
      if (supplierId != null) 'supplier_id': supplierId,
      if (lowAt != null) 'low_at': lowAt,
      if (target != null) 'target': target,
      if (autoSoldOut != null) 'auto_sold_out': autoSoldOut,
      if (onHand != null) 'on_hand': onHand,
      if (cost != null) 'cost': cost,
      if (batchMakes != null) 'batch_makes': batchMakes,
      if (countedAt != null) 'counted_at': countedAt,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IngredientsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? unit,
    Value<String>? packName,
    Value<int?>? packSize,
    Value<String?>? supplierId,
    Value<int?>? lowAt,
    Value<int?>? target,
    Value<bool>? autoSoldOut,
    Value<int>? onHand,
    Value<int?>? cost,
    Value<int?>? batchMakes,
    Value<DateTime?>? countedAt,
    Value<bool>? active,
    Value<int>? rowid,
  }) {
    return IngredientsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      packName: packName ?? this.packName,
      packSize: packSize ?? this.packSize,
      supplierId: supplierId ?? this.supplierId,
      lowAt: lowAt ?? this.lowAt,
      target: target ?? this.target,
      autoSoldOut: autoSoldOut ?? this.autoSoldOut,
      onHand: onHand ?? this.onHand,
      cost: cost ?? this.cost,
      batchMakes: batchMakes ?? this.batchMakes,
      countedAt: countedAt ?? this.countedAt,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (packName.present) {
      map['pack_name'] = Variable<String>(packName.value);
    }
    if (packSize.present) {
      map['pack_size'] = Variable<int>(packSize.value);
    }
    if (supplierId.present) {
      map['supplier_id'] = Variable<String>(supplierId.value);
    }
    if (lowAt.present) {
      map['low_at'] = Variable<int>(lowAt.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (autoSoldOut.present) {
      map['auto_sold_out'] = Variable<bool>(autoSoldOut.value);
    }
    if (onHand.present) {
      map['on_hand'] = Variable<int>(onHand.value);
    }
    if (cost.present) {
      map['cost'] = Variable<int>(cost.value);
    }
    if (batchMakes.present) {
      map['batch_makes'] = Variable<int>(batchMakes.value);
    }
    if (countedAt.present) {
      map['counted_at'] = Variable<DateTime>(countedAt.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IngredientsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('unit: $unit, ')
          ..write('packName: $packName, ')
          ..write('packSize: $packSize, ')
          ..write('supplierId: $supplierId, ')
          ..write('lowAt: $lowAt, ')
          ..write('target: $target, ')
          ..write('autoSoldOut: $autoSoldOut, ')
          ..write('onHand: $onHand, ')
          ..write('cost: $cost, ')
          ..write('batchMakes: $batchMakes, ')
          ..write('countedAt: $countedAt, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecipeLinesTable extends RecipeLines
    with TableInfo<$RecipeLinesTable, RecipeLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipeLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantIdMeta = const VerificationMeta(
    'variantId',
  );
  @override
  late final GeneratedColumn<String> variantId = GeneratedColumn<String>(
    'variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ingredientIdMeta = const VerificationMeta(
    'ingredientId',
  );
  @override
  late final GeneratedColumn<String> ingredientId = GeneratedColumn<String>(
    'ingredient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ingredients (id)',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemId,
    variantId,
    ingredientId,
    amount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipe_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipeLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('variant_id')) {
      context.handle(
        _variantIdMeta,
        variantId.isAcceptableOrUnknown(data['variant_id']!, _variantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_variantIdMeta);
    }
    if (data.containsKey('ingredient_id')) {
      context.handle(
        _ingredientIdMeta,
        ingredientId.isAcceptableOrUnknown(
          data['ingredient_id']!,
          _ingredientIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ingredientIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId, variantId, ingredientId};
  @override
  RecipeLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipeLineRow(
      itemId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}item_id'],
          )!,
      variantId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}variant_id'],
          )!,
      ingredientId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}ingredient_id'],
          )!,
      amount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}amount'],
          )!,
    );
  }

  @override
  $RecipeLinesTable createAlias(String alias) {
    return $RecipeLinesTable(attachedDatabase, alias);
  }
}

class RecipeLineRow extends DataClass implements Insertable<RecipeLineRow> {
  final String itemId;
  final String variantId;
  final String ingredientId;
  final int amount;
  const RecipeLineRow({
    required this.itemId,
    required this.variantId,
    required this.ingredientId,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['variant_id'] = Variable<String>(variantId);
    map['ingredient_id'] = Variable<String>(ingredientId);
    map['amount'] = Variable<int>(amount);
    return map;
  }

  RecipeLinesCompanion toCompanion(bool nullToAbsent) {
    return RecipeLinesCompanion(
      itemId: Value(itemId),
      variantId: Value(variantId),
      ingredientId: Value(ingredientId),
      amount: Value(amount),
    );
  }

  factory RecipeLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipeLineRow(
      itemId: serializer.fromJson<String>(json['itemId']),
      variantId: serializer.fromJson<String>(json['variantId']),
      ingredientId: serializer.fromJson<String>(json['ingredientId']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'variantId': serializer.toJson<String>(variantId),
      'ingredientId': serializer.toJson<String>(ingredientId),
      'amount': serializer.toJson<int>(amount),
    };
  }

  RecipeLineRow copyWith({
    String? itemId,
    String? variantId,
    String? ingredientId,
    int? amount,
  }) => RecipeLineRow(
    itemId: itemId ?? this.itemId,
    variantId: variantId ?? this.variantId,
    ingredientId: ingredientId ?? this.ingredientId,
    amount: amount ?? this.amount,
  );
  RecipeLineRow copyWithCompanion(RecipeLinesCompanion data) {
    return RecipeLineRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      variantId: data.variantId.present ? data.variantId.value : this.variantId,
      ingredientId:
          data.ingredientId.present
              ? data.ingredientId.value
              : this.ingredientId,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipeLineRow(')
          ..write('itemId: $itemId, ')
          ..write('variantId: $variantId, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, variantId, ingredientId, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipeLineRow &&
          other.itemId == this.itemId &&
          other.variantId == this.variantId &&
          other.ingredientId == this.ingredientId &&
          other.amount == this.amount);
}

class RecipeLinesCompanion extends UpdateCompanion<RecipeLineRow> {
  final Value<String> itemId;
  final Value<String> variantId;
  final Value<String> ingredientId;
  final Value<int> amount;
  final Value<int> rowid;
  const RecipeLinesCompanion({
    this.itemId = const Value.absent(),
    this.variantId = const Value.absent(),
    this.ingredientId = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecipeLinesCompanion.insert({
    required String itemId,
    required String variantId,
    required String ingredientId,
    required int amount,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       variantId = Value(variantId),
       ingredientId = Value(ingredientId),
       amount = Value(amount);
  static Insertable<RecipeLineRow> custom({
    Expression<String>? itemId,
    Expression<String>? variantId,
    Expression<String>? ingredientId,
    Expression<int>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (variantId != null) 'variant_id': variantId,
      if (ingredientId != null) 'ingredient_id': ingredientId,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecipeLinesCompanion copyWith({
    Value<String>? itemId,
    Value<String>? variantId,
    Value<String>? ingredientId,
    Value<int>? amount,
    Value<int>? rowid,
  }) {
    return RecipeLinesCompanion(
      itemId: itemId ?? this.itemId,
      variantId: variantId ?? this.variantId,
      ingredientId: ingredientId ?? this.ingredientId,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (variantId.present) {
      map['variant_id'] = Variable<String>(variantId.value);
    }
    if (ingredientId.present) {
      map['ingredient_id'] = Variable<String>(ingredientId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipeLinesCompanion(')
          ..write('itemId: $itemId, ')
          ..write('variantId: $variantId, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AddOnPartsTable extends AddOnParts
    with TableInfo<$AddOnPartsTable, AddOnPartRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AddOnPartsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _modifierIdMeta = const VerificationMeta(
    'modifierId',
  );
  @override
  late final GeneratedColumn<String> modifierId = GeneratedColumn<String>(
    'modifier_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ingredientIdMeta = const VerificationMeta(
    'ingredientId',
  );
  @override
  late final GeneratedColumn<String> ingredientId = GeneratedColumn<String>(
    'ingredient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ingredients (id)',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _replacesMeta = const VerificationMeta(
    'replaces',
  );
  @override
  late final GeneratedColumn<String> replaces = GeneratedColumn<String>(
    'replaces',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ingredients (id)',
    ),
  );
  static const VerificationMeta _percentMeta = const VerificationMeta(
    'percent',
  );
  @override
  late final GeneratedColumn<int> percent = GeneratedColumn<int>(
    'percent',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    modifierId,
    position,
    ingredientId,
    amount,
    replaces,
    percent,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'add_on_parts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AddOnPartRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('modifier_id')) {
      context.handle(
        _modifierIdMeta,
        modifierId.isAcceptableOrUnknown(data['modifier_id']!, _modifierIdMeta),
      );
    } else if (isInserting) {
      context.missing(_modifierIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('ingredient_id')) {
      context.handle(
        _ingredientIdMeta,
        ingredientId.isAcceptableOrUnknown(
          data['ingredient_id']!,
          _ingredientIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ingredientIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('replaces')) {
      context.handle(
        _replacesMeta,
        replaces.isAcceptableOrUnknown(data['replaces']!, _replacesMeta),
      );
    }
    if (data.containsKey('percent')) {
      context.handle(
        _percentMeta,
        percent.isAcceptableOrUnknown(data['percent']!, _percentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {modifierId, position};
  @override
  AddOnPartRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AddOnPartRow(
      modifierId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}modifier_id'],
          )!,
      position:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}position'],
          )!,
      ingredientId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}ingredient_id'],
          )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
      replaces: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}replaces'],
      ),
      percent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}percent'],
      ),
    );
  }

  @override
  $AddOnPartsTable createAlias(String alias) {
    return $AddOnPartsTable(attachedDatabase, alias);
  }
}

class AddOnPartRow extends DataClass implements Insertable<AddOnPartRow> {
  final String modifierId;
  final int position;
  final String ingredientId;
  final int? amount;
  final String? replaces;
  final int? percent;
  const AddOnPartRow({
    required this.modifierId,
    required this.position,
    required this.ingredientId,
    this.amount,
    this.replaces,
    this.percent,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['modifier_id'] = Variable<String>(modifierId);
    map['position'] = Variable<int>(position);
    map['ingredient_id'] = Variable<String>(ingredientId);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    if (!nullToAbsent || replaces != null) {
      map['replaces'] = Variable<String>(replaces);
    }
    if (!nullToAbsent || percent != null) {
      map['percent'] = Variable<int>(percent);
    }
    return map;
  }

  AddOnPartsCompanion toCompanion(bool nullToAbsent) {
    return AddOnPartsCompanion(
      modifierId: Value(modifierId),
      position: Value(position),
      ingredientId: Value(ingredientId),
      amount:
          amount == null && nullToAbsent ? const Value.absent() : Value(amount),
      replaces:
          replaces == null && nullToAbsent
              ? const Value.absent()
              : Value(replaces),
      percent:
          percent == null && nullToAbsent
              ? const Value.absent()
              : Value(percent),
    );
  }

  factory AddOnPartRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AddOnPartRow(
      modifierId: serializer.fromJson<String>(json['modifierId']),
      position: serializer.fromJson<int>(json['position']),
      ingredientId: serializer.fromJson<String>(json['ingredientId']),
      amount: serializer.fromJson<int?>(json['amount']),
      replaces: serializer.fromJson<String?>(json['replaces']),
      percent: serializer.fromJson<int?>(json['percent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'modifierId': serializer.toJson<String>(modifierId),
      'position': serializer.toJson<int>(position),
      'ingredientId': serializer.toJson<String>(ingredientId),
      'amount': serializer.toJson<int?>(amount),
      'replaces': serializer.toJson<String?>(replaces),
      'percent': serializer.toJson<int?>(percent),
    };
  }

  AddOnPartRow copyWith({
    String? modifierId,
    int? position,
    String? ingredientId,
    Value<int?> amount = const Value.absent(),
    Value<String?> replaces = const Value.absent(),
    Value<int?> percent = const Value.absent(),
  }) => AddOnPartRow(
    modifierId: modifierId ?? this.modifierId,
    position: position ?? this.position,
    ingredientId: ingredientId ?? this.ingredientId,
    amount: amount.present ? amount.value : this.amount,
    replaces: replaces.present ? replaces.value : this.replaces,
    percent: percent.present ? percent.value : this.percent,
  );
  AddOnPartRow copyWithCompanion(AddOnPartsCompanion data) {
    return AddOnPartRow(
      modifierId:
          data.modifierId.present ? data.modifierId.value : this.modifierId,
      position: data.position.present ? data.position.value : this.position,
      ingredientId:
          data.ingredientId.present
              ? data.ingredientId.value
              : this.ingredientId,
      amount: data.amount.present ? data.amount.value : this.amount,
      replaces: data.replaces.present ? data.replaces.value : this.replaces,
      percent: data.percent.present ? data.percent.value : this.percent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AddOnPartRow(')
          ..write('modifierId: $modifierId, ')
          ..write('position: $position, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('amount: $amount, ')
          ..write('replaces: $replaces, ')
          ..write('percent: $percent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    modifierId,
    position,
    ingredientId,
    amount,
    replaces,
    percent,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AddOnPartRow &&
          other.modifierId == this.modifierId &&
          other.position == this.position &&
          other.ingredientId == this.ingredientId &&
          other.amount == this.amount &&
          other.replaces == this.replaces &&
          other.percent == this.percent);
}

class AddOnPartsCompanion extends UpdateCompanion<AddOnPartRow> {
  final Value<String> modifierId;
  final Value<int> position;
  final Value<String> ingredientId;
  final Value<int?> amount;
  final Value<String?> replaces;
  final Value<int?> percent;
  final Value<int> rowid;
  const AddOnPartsCompanion({
    this.modifierId = const Value.absent(),
    this.position = const Value.absent(),
    this.ingredientId = const Value.absent(),
    this.amount = const Value.absent(),
    this.replaces = const Value.absent(),
    this.percent = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AddOnPartsCompanion.insert({
    required String modifierId,
    required int position,
    required String ingredientId,
    this.amount = const Value.absent(),
    this.replaces = const Value.absent(),
    this.percent = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : modifierId = Value(modifierId),
       position = Value(position),
       ingredientId = Value(ingredientId);
  static Insertable<AddOnPartRow> custom({
    Expression<String>? modifierId,
    Expression<int>? position,
    Expression<String>? ingredientId,
    Expression<int>? amount,
    Expression<String>? replaces,
    Expression<int>? percent,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (modifierId != null) 'modifier_id': modifierId,
      if (position != null) 'position': position,
      if (ingredientId != null) 'ingredient_id': ingredientId,
      if (amount != null) 'amount': amount,
      if (replaces != null) 'replaces': replaces,
      if (percent != null) 'percent': percent,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AddOnPartsCompanion copyWith({
    Value<String>? modifierId,
    Value<int>? position,
    Value<String>? ingredientId,
    Value<int?>? amount,
    Value<String?>? replaces,
    Value<int?>? percent,
    Value<int>? rowid,
  }) {
    return AddOnPartsCompanion(
      modifierId: modifierId ?? this.modifierId,
      position: position ?? this.position,
      ingredientId: ingredientId ?? this.ingredientId,
      amount: amount ?? this.amount,
      replaces: replaces ?? this.replaces,
      percent: percent ?? this.percent,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (modifierId.present) {
      map['modifier_id'] = Variable<String>(modifierId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (ingredientId.present) {
      map['ingredient_id'] = Variable<String>(ingredientId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (replaces.present) {
      map['replaces'] = Variable<String>(replaces.value);
    }
    if (percent.present) {
      map['percent'] = Variable<int>(percent.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AddOnPartsCompanion(')
          ..write('modifierId: $modifierId, ')
          ..write('position: $position, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('amount: $amount, ')
          ..write('replaces: $replaces, ')
          ..write('percent: $percent, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockMovementsTable extends StockMovements
    with TableInfo<$StockMovementsTable, StockMovementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockMovementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessDateMeta = const VerificationMeta(
    'businessDate',
  );
  @override
  late final GeneratedColumn<String> businessDate = GeneratedColumn<String>(
    'business_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ingredientIdMeta = const VerificationMeta(
    'ingredientId',
  );
  @override
  late final GeneratedColumn<String> ingredientId = GeneratedColumn<String>(
    'ingredient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ingredients (id)',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deliveryIdMeta = const VerificationMeta(
    'deliveryId',
  );
  @override
  late final GeneratedColumn<String> deliveryId = GeneratedColumn<String>(
    'delivery_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _staffIdMeta = const VerificationMeta(
    'staffId',
  );
  @override
  late final GeneratedColumn<String> staffId = GeneratedColumn<String>(
    'staff_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    businessDate,
    ingredientId,
    kind,
    amount,
    value,
    reason,
    deliveryId,
    orderId,
    staffId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockMovementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('business_date')) {
      context.handle(
        _businessDateMeta,
        businessDate.isAcceptableOrUnknown(
          data['business_date']!,
          _businessDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessDateMeta);
    }
    if (data.containsKey('ingredient_id')) {
      context.handle(
        _ingredientIdMeta,
        ingredientId.isAcceptableOrUnknown(
          data['ingredient_id']!,
          _ingredientIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ingredientIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('delivery_id')) {
      context.handle(
        _deliveryIdMeta,
        deliveryId.isAcceptableOrUnknown(data['delivery_id']!, _deliveryIdMeta),
      );
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    }
    if (data.containsKey('staff_id')) {
      context.handle(
        _staffIdMeta,
        staffId.isAcceptableOrUnknown(data['staff_id']!, _staffIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockMovementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockMovementRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      at:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}at'],
          )!,
      businessDate:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}business_date'],
          )!,
      ingredientId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}ingredient_id'],
          )!,
      kind:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}kind'],
          )!,
      amount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}amount'],
          )!,
      value:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}value'],
          )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      deliveryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivery_id'],
      ),
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      ),
      staffId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staff_id'],
      ),
    );
  }

  @override
  $StockMovementsTable createAlias(String alias) {
    return $StockMovementsTable(attachedDatabase, alias);
  }
}

class StockMovementRow extends DataClass
    implements Insertable<StockMovementRow> {
  final int id;
  final DateTime at;
  final String businessDate;
  final String ingredientId;
  final String kind;
  final int amount;
  final int value;
  final String? reason;
  final String? deliveryId;
  final String? orderId;
  final String? staffId;
  const StockMovementRow({
    required this.id,
    required this.at,
    required this.businessDate,
    required this.ingredientId,
    required this.kind,
    required this.amount,
    required this.value,
    this.reason,
    this.deliveryId,
    this.orderId,
    this.staffId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<DateTime>(at);
    map['business_date'] = Variable<String>(businessDate);
    map['ingredient_id'] = Variable<String>(ingredientId);
    map['kind'] = Variable<String>(kind);
    map['amount'] = Variable<int>(amount);
    map['value'] = Variable<int>(value);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || deliveryId != null) {
      map['delivery_id'] = Variable<String>(deliveryId);
    }
    if (!nullToAbsent || orderId != null) {
      map['order_id'] = Variable<String>(orderId);
    }
    if (!nullToAbsent || staffId != null) {
      map['staff_id'] = Variable<String>(staffId);
    }
    return map;
  }

  StockMovementsCompanion toCompanion(bool nullToAbsent) {
    return StockMovementsCompanion(
      id: Value(id),
      at: Value(at),
      businessDate: Value(businessDate),
      ingredientId: Value(ingredientId),
      kind: Value(kind),
      amount: Value(amount),
      value: Value(value),
      reason:
          reason == null && nullToAbsent ? const Value.absent() : Value(reason),
      deliveryId:
          deliveryId == null && nullToAbsent
              ? const Value.absent()
              : Value(deliveryId),
      orderId:
          orderId == null && nullToAbsent
              ? const Value.absent()
              : Value(orderId),
      staffId:
          staffId == null && nullToAbsent
              ? const Value.absent()
              : Value(staffId),
    );
  }

  factory StockMovementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockMovementRow(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      businessDate: serializer.fromJson<String>(json['businessDate']),
      ingredientId: serializer.fromJson<String>(json['ingredientId']),
      kind: serializer.fromJson<String>(json['kind']),
      amount: serializer.fromJson<int>(json['amount']),
      value: serializer.fromJson<int>(json['value']),
      reason: serializer.fromJson<String?>(json['reason']),
      deliveryId: serializer.fromJson<String?>(json['deliveryId']),
      orderId: serializer.fromJson<String?>(json['orderId']),
      staffId: serializer.fromJson<String?>(json['staffId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<DateTime>(at),
      'businessDate': serializer.toJson<String>(businessDate),
      'ingredientId': serializer.toJson<String>(ingredientId),
      'kind': serializer.toJson<String>(kind),
      'amount': serializer.toJson<int>(amount),
      'value': serializer.toJson<int>(value),
      'reason': serializer.toJson<String?>(reason),
      'deliveryId': serializer.toJson<String?>(deliveryId),
      'orderId': serializer.toJson<String?>(orderId),
      'staffId': serializer.toJson<String?>(staffId),
    };
  }

  StockMovementRow copyWith({
    int? id,
    DateTime? at,
    String? businessDate,
    String? ingredientId,
    String? kind,
    int? amount,
    int? value,
    Value<String?> reason = const Value.absent(),
    Value<String?> deliveryId = const Value.absent(),
    Value<String?> orderId = const Value.absent(),
    Value<String?> staffId = const Value.absent(),
  }) => StockMovementRow(
    id: id ?? this.id,
    at: at ?? this.at,
    businessDate: businessDate ?? this.businessDate,
    ingredientId: ingredientId ?? this.ingredientId,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    value: value ?? this.value,
    reason: reason.present ? reason.value : this.reason,
    deliveryId: deliveryId.present ? deliveryId.value : this.deliveryId,
    orderId: orderId.present ? orderId.value : this.orderId,
    staffId: staffId.present ? staffId.value : this.staffId,
  );
  StockMovementRow copyWithCompanion(StockMovementsCompanion data) {
    return StockMovementRow(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      businessDate:
          data.businessDate.present
              ? data.businessDate.value
              : this.businessDate,
      ingredientId:
          data.ingredientId.present
              ? data.ingredientId.value
              : this.ingredientId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      value: data.value.present ? data.value.value : this.value,
      reason: data.reason.present ? data.reason.value : this.reason,
      deliveryId:
          data.deliveryId.present ? data.deliveryId.value : this.deliveryId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      staffId: data.staffId.present ? data.staffId.value : this.staffId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockMovementRow(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('businessDate: $businessDate, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('value: $value, ')
          ..write('reason: $reason, ')
          ..write('deliveryId: $deliveryId, ')
          ..write('orderId: $orderId, ')
          ..write('staffId: $staffId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    at,
    businessDate,
    ingredientId,
    kind,
    amount,
    value,
    reason,
    deliveryId,
    orderId,
    staffId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockMovementRow &&
          other.id == this.id &&
          other.at == this.at &&
          other.businessDate == this.businessDate &&
          other.ingredientId == this.ingredientId &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.value == this.value &&
          other.reason == this.reason &&
          other.deliveryId == this.deliveryId &&
          other.orderId == this.orderId &&
          other.staffId == this.staffId);
}

class StockMovementsCompanion extends UpdateCompanion<StockMovementRow> {
  final Value<int> id;
  final Value<DateTime> at;
  final Value<String> businessDate;
  final Value<String> ingredientId;
  final Value<String> kind;
  final Value<int> amount;
  final Value<int> value;
  final Value<String?> reason;
  final Value<String?> deliveryId;
  final Value<String?> orderId;
  final Value<String?> staffId;
  const StockMovementsCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.businessDate = const Value.absent(),
    this.ingredientId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.value = const Value.absent(),
    this.reason = const Value.absent(),
    this.deliveryId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.staffId = const Value.absent(),
  });
  StockMovementsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime at,
    required String businessDate,
    required String ingredientId,
    required String kind,
    required int amount,
    required int value,
    this.reason = const Value.absent(),
    this.deliveryId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.staffId = const Value.absent(),
  }) : at = Value(at),
       businessDate = Value(businessDate),
       ingredientId = Value(ingredientId),
       kind = Value(kind),
       amount = Value(amount),
       value = Value(value);
  static Insertable<StockMovementRow> custom({
    Expression<int>? id,
    Expression<DateTime>? at,
    Expression<String>? businessDate,
    Expression<String>? ingredientId,
    Expression<String>? kind,
    Expression<int>? amount,
    Expression<int>? value,
    Expression<String>? reason,
    Expression<String>? deliveryId,
    Expression<String>? orderId,
    Expression<String>? staffId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (businessDate != null) 'business_date': businessDate,
      if (ingredientId != null) 'ingredient_id': ingredientId,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (value != null) 'value': value,
      if (reason != null) 'reason': reason,
      if (deliveryId != null) 'delivery_id': deliveryId,
      if (orderId != null) 'order_id': orderId,
      if (staffId != null) 'staff_id': staffId,
    });
  }

  StockMovementsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? at,
    Value<String>? businessDate,
    Value<String>? ingredientId,
    Value<String>? kind,
    Value<int>? amount,
    Value<int>? value,
    Value<String?>? reason,
    Value<String?>? deliveryId,
    Value<String?>? orderId,
    Value<String?>? staffId,
  }) {
    return StockMovementsCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      businessDate: businessDate ?? this.businessDate,
      ingredientId: ingredientId ?? this.ingredientId,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      value: value ?? this.value,
      reason: reason ?? this.reason,
      deliveryId: deliveryId ?? this.deliveryId,
      orderId: orderId ?? this.orderId,
      staffId: staffId ?? this.staffId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (businessDate.present) {
      map['business_date'] = Variable<String>(businessDate.value);
    }
    if (ingredientId.present) {
      map['ingredient_id'] = Variable<String>(ingredientId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (deliveryId.present) {
      map['delivery_id'] = Variable<String>(deliveryId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (staffId.present) {
      map['staff_id'] = Variable<String>(staffId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockMovementsCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('businessDate: $businessDate, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('value: $value, ')
          ..write('reason: $reason, ')
          ..write('deliveryId: $deliveryId, ')
          ..write('orderId: $orderId, ')
          ..write('staffId: $staffId')
          ..write(')'))
        .toString();
  }
}

class $DeliveriesTable extends Deliveries
    with TableInfo<$DeliveriesTable, DeliveryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeliveriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplierNameMeta = const VerificationMeta(
    'supplierName',
  );
  @override
  late final GeneratedColumn<String> supplierName = GeneratedColumn<String>(
    'supplier_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expenseIdMeta = const VerificationMeta(
    'expenseId',
  );
  @override
  late final GeneratedColumn<String> expenseId = GeneratedColumn<String>(
    'expense_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _staffIdMeta = const VerificationMeta(
    'staffId',
  );
  @override
  late final GeneratedColumn<String> staffId = GeneratedColumn<String>(
    'staff_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    supplierName,
    total,
    expenseId,
    staffId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deliveries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeliveryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('supplier_name')) {
      context.handle(
        _supplierNameMeta,
        supplierName.isAcceptableOrUnknown(
          data['supplier_name']!,
          _supplierNameMeta,
        ),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('expense_id')) {
      context.handle(
        _expenseIdMeta,
        expenseId.isAcceptableOrUnknown(data['expense_id']!, _expenseIdMeta),
      );
    }
    if (data.containsKey('staff_id')) {
      context.handle(
        _staffIdMeta,
        staffId.isAcceptableOrUnknown(data['staff_id']!, _staffIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeliveryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeliveryRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      at:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}at'],
          )!,
      supplierName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_name'],
      ),
      total:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}total'],
          )!,
      expenseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expense_id'],
      ),
      staffId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staff_id'],
      ),
    );
  }

  @override
  $DeliveriesTable createAlias(String alias) {
    return $DeliveriesTable(attachedDatabase, alias);
  }
}

class DeliveryRow extends DataClass implements Insertable<DeliveryRow> {
  final String id;
  final DateTime at;

  /// Copied, so removing a supplier keeps the history readable.
  final String? supplierName;
  final int total;
  final String? expenseId;
  final String? staffId;
  const DeliveryRow({
    required this.id,
    required this.at,
    this.supplierName,
    required this.total,
    this.expenseId,
    this.staffId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['at'] = Variable<DateTime>(at);
    if (!nullToAbsent || supplierName != null) {
      map['supplier_name'] = Variable<String>(supplierName);
    }
    map['total'] = Variable<int>(total);
    if (!nullToAbsent || expenseId != null) {
      map['expense_id'] = Variable<String>(expenseId);
    }
    if (!nullToAbsent || staffId != null) {
      map['staff_id'] = Variable<String>(staffId);
    }
    return map;
  }

  DeliveriesCompanion toCompanion(bool nullToAbsent) {
    return DeliveriesCompanion(
      id: Value(id),
      at: Value(at),
      supplierName:
          supplierName == null && nullToAbsent
              ? const Value.absent()
              : Value(supplierName),
      total: Value(total),
      expenseId:
          expenseId == null && nullToAbsent
              ? const Value.absent()
              : Value(expenseId),
      staffId:
          staffId == null && nullToAbsent
              ? const Value.absent()
              : Value(staffId),
    );
  }

  factory DeliveryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeliveryRow(
      id: serializer.fromJson<String>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      supplierName: serializer.fromJson<String?>(json['supplierName']),
      total: serializer.fromJson<int>(json['total']),
      expenseId: serializer.fromJson<String?>(json['expenseId']),
      staffId: serializer.fromJson<String?>(json['staffId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'at': serializer.toJson<DateTime>(at),
      'supplierName': serializer.toJson<String?>(supplierName),
      'total': serializer.toJson<int>(total),
      'expenseId': serializer.toJson<String?>(expenseId),
      'staffId': serializer.toJson<String?>(staffId),
    };
  }

  DeliveryRow copyWith({
    String? id,
    DateTime? at,
    Value<String?> supplierName = const Value.absent(),
    int? total,
    Value<String?> expenseId = const Value.absent(),
    Value<String?> staffId = const Value.absent(),
  }) => DeliveryRow(
    id: id ?? this.id,
    at: at ?? this.at,
    supplierName: supplierName.present ? supplierName.value : this.supplierName,
    total: total ?? this.total,
    expenseId: expenseId.present ? expenseId.value : this.expenseId,
    staffId: staffId.present ? staffId.value : this.staffId,
  );
  DeliveryRow copyWithCompanion(DeliveriesCompanion data) {
    return DeliveryRow(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      supplierName:
          data.supplierName.present
              ? data.supplierName.value
              : this.supplierName,
      total: data.total.present ? data.total.value : this.total,
      expenseId: data.expenseId.present ? data.expenseId.value : this.expenseId,
      staffId: data.staffId.present ? data.staffId.value : this.staffId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeliveryRow(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('supplierName: $supplierName, ')
          ..write('total: $total, ')
          ..write('expenseId: $expenseId, ')
          ..write('staffId: $staffId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, at, supplierName, total, expenseId, staffId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeliveryRow &&
          other.id == this.id &&
          other.at == this.at &&
          other.supplierName == this.supplierName &&
          other.total == this.total &&
          other.expenseId == this.expenseId &&
          other.staffId == this.staffId);
}

class DeliveriesCompanion extends UpdateCompanion<DeliveryRow> {
  final Value<String> id;
  final Value<DateTime> at;
  final Value<String?> supplierName;
  final Value<int> total;
  final Value<String?> expenseId;
  final Value<String?> staffId;
  final Value<int> rowid;
  const DeliveriesCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.supplierName = const Value.absent(),
    this.total = const Value.absent(),
    this.expenseId = const Value.absent(),
    this.staffId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeliveriesCompanion.insert({
    required String id,
    required DateTime at,
    this.supplierName = const Value.absent(),
    required int total,
    this.expenseId = const Value.absent(),
    this.staffId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       at = Value(at),
       total = Value(total);
  static Insertable<DeliveryRow> custom({
    Expression<String>? id,
    Expression<DateTime>? at,
    Expression<String>? supplierName,
    Expression<int>? total,
    Expression<String>? expenseId,
    Expression<String>? staffId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (supplierName != null) 'supplier_name': supplierName,
      if (total != null) 'total': total,
      if (expenseId != null) 'expense_id': expenseId,
      if (staffId != null) 'staff_id': staffId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeliveriesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? at,
    Value<String?>? supplierName,
    Value<int>? total,
    Value<String?>? expenseId,
    Value<String?>? staffId,
    Value<int>? rowid,
  }) {
    return DeliveriesCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      supplierName: supplierName ?? this.supplierName,
      total: total ?? this.total,
      expenseId: expenseId ?? this.expenseId,
      staffId: staffId ?? this.staffId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (supplierName.present) {
      map['supplier_name'] = Variable<String>(supplierName.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (expenseId.present) {
      map['expense_id'] = Variable<String>(expenseId.value);
    }
    if (staffId.present) {
      map['staff_id'] = Variable<String>(staffId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeliveriesCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('supplierName: $supplierName, ')
          ..write('total: $total, ')
          ..write('expenseId: $expenseId, ')
          ..write('staffId: $staffId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, CustomerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _agreedAtMeta = const VerificationMeta(
    'agreedAt',
  );
  @override
  late final GeneratedColumn<DateTime> agreedAt = GeneratedColumn<DateTime>(
    'agreed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _allergiesMeta = const VerificationMeta(
    'allergies',
  );
  @override
  late final GeneratedColumn<String> allergies = GeneratedColumn<String>(
    'allergies',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _birthdayMeta = const VerificationMeta(
    'birthday',
  );
  @override
  late final GeneratedColumn<String> birthday = GeneratedColumn<String>(
    'birthday',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _canChargeMeta = const VerificationMeta(
    'canCharge',
  );
  @override
  late final GeneratedColumn<bool> canCharge = GeneratedColumn<bool>(
    'can_charge',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("can_charge" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _creditLimitMeta = const VerificationMeta(
    'creditLimit',
  );
  @override
  late final GeneratedColumn<int> creditLimit = GeneratedColumn<int>(
    'credit_limit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    agreedAt,
    phone,
    allergies,
    note,
    birthday,
    canCharge,
    creditLimit,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('agreed_at')) {
      context.handle(
        _agreedAtMeta,
        agreedAt.isAcceptableOrUnknown(data['agreed_at']!, _agreedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_agreedAtMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('allergies')) {
      context.handle(
        _allergiesMeta,
        allergies.isAcceptableOrUnknown(data['allergies']!, _allergiesMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('birthday')) {
      context.handle(
        _birthdayMeta,
        birthday.isAcceptableOrUnknown(data['birthday']!, _birthdayMeta),
      );
    }
    if (data.containsKey('can_charge')) {
      context.handle(
        _canChargeMeta,
        canCharge.isAcceptableOrUnknown(data['can_charge']!, _canChargeMeta),
      );
    }
    if (data.containsKey('credit_limit')) {
      context.handle(
        _creditLimitMeta,
        creditLimit.isAcceptableOrUnknown(
          data['credit_limit']!,
          _creditLimitMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      agreedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}agreed_at'],
          )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      allergies: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}allergies'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      birthday: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}birthday'],
      ),
      canCharge:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}can_charge'],
          )!,
      creditLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_limit'],
      ),
    );
  }

  @override
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }
}

class CustomerRow extends DataClass implements Insertable<CustomerRow> {
  final String id;
  final String name;
  final DateTime agreedAt;
  final String? phone;
  final String? allergies;
  final String? note;

  /// mm-dd.
  final String? birthday;
  final bool canCharge;
  final int? creditLimit;
  const CustomerRow({
    required this.id,
    required this.name,
    required this.agreedAt,
    this.phone,
    this.allergies,
    this.note,
    this.birthday,
    required this.canCharge,
    this.creditLimit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['agreed_at'] = Variable<DateTime>(agreedAt);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || allergies != null) {
      map['allergies'] = Variable<String>(allergies);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || birthday != null) {
      map['birthday'] = Variable<String>(birthday);
    }
    map['can_charge'] = Variable<bool>(canCharge);
    if (!nullToAbsent || creditLimit != null) {
      map['credit_limit'] = Variable<int>(creditLimit);
    }
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      name: Value(name),
      agreedAt: Value(agreedAt),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      allergies:
          allergies == null && nullToAbsent
              ? const Value.absent()
              : Value(allergies),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      birthday:
          birthday == null && nullToAbsent
              ? const Value.absent()
              : Value(birthday),
      canCharge: Value(canCharge),
      creditLimit:
          creditLimit == null && nullToAbsent
              ? const Value.absent()
              : Value(creditLimit),
    );
  }

  factory CustomerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      agreedAt: serializer.fromJson<DateTime>(json['agreedAt']),
      phone: serializer.fromJson<String?>(json['phone']),
      allergies: serializer.fromJson<String?>(json['allergies']),
      note: serializer.fromJson<String?>(json['note']),
      birthday: serializer.fromJson<String?>(json['birthday']),
      canCharge: serializer.fromJson<bool>(json['canCharge']),
      creditLimit: serializer.fromJson<int?>(json['creditLimit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'agreedAt': serializer.toJson<DateTime>(agreedAt),
      'phone': serializer.toJson<String?>(phone),
      'allergies': serializer.toJson<String?>(allergies),
      'note': serializer.toJson<String?>(note),
      'birthday': serializer.toJson<String?>(birthday),
      'canCharge': serializer.toJson<bool>(canCharge),
      'creditLimit': serializer.toJson<int?>(creditLimit),
    };
  }

  CustomerRow copyWith({
    String? id,
    String? name,
    DateTime? agreedAt,
    Value<String?> phone = const Value.absent(),
    Value<String?> allergies = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> birthday = const Value.absent(),
    bool? canCharge,
    Value<int?> creditLimit = const Value.absent(),
  }) => CustomerRow(
    id: id ?? this.id,
    name: name ?? this.name,
    agreedAt: agreedAt ?? this.agreedAt,
    phone: phone.present ? phone.value : this.phone,
    allergies: allergies.present ? allergies.value : this.allergies,
    note: note.present ? note.value : this.note,
    birthday: birthday.present ? birthday.value : this.birthday,
    canCharge: canCharge ?? this.canCharge,
    creditLimit: creditLimit.present ? creditLimit.value : this.creditLimit,
  );
  CustomerRow copyWithCompanion(CustomersCompanion data) {
    return CustomerRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      agreedAt: data.agreedAt.present ? data.agreedAt.value : this.agreedAt,
      phone: data.phone.present ? data.phone.value : this.phone,
      allergies: data.allergies.present ? data.allergies.value : this.allergies,
      note: data.note.present ? data.note.value : this.note,
      birthday: data.birthday.present ? data.birthday.value : this.birthday,
      canCharge: data.canCharge.present ? data.canCharge.value : this.canCharge,
      creditLimit:
          data.creditLimit.present ? data.creditLimit.value : this.creditLimit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('agreedAt: $agreedAt, ')
          ..write('phone: $phone, ')
          ..write('allergies: $allergies, ')
          ..write('note: $note, ')
          ..write('birthday: $birthday, ')
          ..write('canCharge: $canCharge, ')
          ..write('creditLimit: $creditLimit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    agreedAt,
    phone,
    allergies,
    note,
    birthday,
    canCharge,
    creditLimit,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.agreedAt == this.agreedAt &&
          other.phone == this.phone &&
          other.allergies == this.allergies &&
          other.note == this.note &&
          other.birthday == this.birthday &&
          other.canCharge == this.canCharge &&
          other.creditLimit == this.creditLimit);
}

class CustomersCompanion extends UpdateCompanion<CustomerRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> agreedAt;
  final Value<String?> phone;
  final Value<String?> allergies;
  final Value<String?> note;
  final Value<String?> birthday;
  final Value<bool> canCharge;
  final Value<int?> creditLimit;
  final Value<int> rowid;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.agreedAt = const Value.absent(),
    this.phone = const Value.absent(),
    this.allergies = const Value.absent(),
    this.note = const Value.absent(),
    this.birthday = const Value.absent(),
    this.canCharge = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomersCompanion.insert({
    required String id,
    required String name,
    required DateTime agreedAt,
    this.phone = const Value.absent(),
    this.allergies = const Value.absent(),
    this.note = const Value.absent(),
    this.birthday = const Value.absent(),
    this.canCharge = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       agreedAt = Value(agreedAt);
  static Insertable<CustomerRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? agreedAt,
    Expression<String>? phone,
    Expression<String>? allergies,
    Expression<String>? note,
    Expression<String>? birthday,
    Expression<bool>? canCharge,
    Expression<int>? creditLimit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (agreedAt != null) 'agreed_at': agreedAt,
      if (phone != null) 'phone': phone,
      if (allergies != null) 'allergies': allergies,
      if (note != null) 'note': note,
      if (birthday != null) 'birthday': birthday,
      if (canCharge != null) 'can_charge': canCharge,
      if (creditLimit != null) 'credit_limit': creditLimit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? agreedAt,
    Value<String?>? phone,
    Value<String?>? allergies,
    Value<String?>? note,
    Value<String?>? birthday,
    Value<bool>? canCharge,
    Value<int?>? creditLimit,
    Value<int>? rowid,
  }) {
    return CustomersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      agreedAt: agreedAt ?? this.agreedAt,
      phone: phone ?? this.phone,
      allergies: allergies ?? this.allergies,
      note: note ?? this.note,
      birthday: birthday ?? this.birthday,
      canCharge: canCharge ?? this.canCharge,
      creditLimit: creditLimit ?? this.creditLimit,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (agreedAt.present) {
      map['agreed_at'] = Variable<DateTime>(agreedAt.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (allergies.present) {
      map['allergies'] = Variable<String>(allergies.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (birthday.present) {
      map['birthday'] = Variable<String>(birthday.value);
    }
    if (canCharge.present) {
      map['can_charge'] = Variable<bool>(canCharge.value);
    }
    if (creditLimit.present) {
      map['credit_limit'] = Variable<int>(creditLimit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('agreedAt: $agreedAt, ')
          ..write('phone: $phone, ')
          ..write('allergies: $allergies, ')
          ..write('note: $note, ')
          ..write('birthday: $birthday, ')
          ..write('canCharge: $canCharge, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StampsTable extends Stamps with TableInfo<$StampsTable, StampRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StampsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _earnedMeta = const VerificationMeta('earned');
  @override
  late final GeneratedColumn<int> earned = GeneratedColumn<int>(
    'earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _spentMeta = const VerificationMeta('spent');
  @override
  late final GeneratedColumn<int> spent = GeneratedColumn<int>(
    'spent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    customerId,
    orderId,
    at,
    earned,
    spent,
    reason,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stamps';
  @override
  VerificationContext validateIntegrity(
    Insertable<StampRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('earned')) {
      context.handle(
        _earnedMeta,
        earned.isAcceptableOrUnknown(data['earned']!, _earnedMeta),
      );
    }
    if (data.containsKey('spent')) {
      context.handle(
        _spentMeta,
        spent.isAcceptableOrUnknown(data['spent']!, _spentMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StampRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StampRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      customerId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}customer_id'],
          )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      ),
      at:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}at'],
          )!,
      earned:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}earned'],
          )!,
      spent:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}spent'],
          )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
    );
  }

  @override
  $StampsTable createAlias(String alias) {
    return $StampsTable(attachedDatabase, alias);
  }
}

class StampRow extends DataClass implements Insertable<StampRow> {
  final int id;
  final String customerId;
  final String? orderId;
  final DateTime at;
  final int earned;
  final int spent;
  final String? reason;
  const StampRow({
    required this.id,
    required this.customerId,
    this.orderId,
    required this.at,
    required this.earned,
    required this.spent,
    this.reason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['customer_id'] = Variable<String>(customerId);
    if (!nullToAbsent || orderId != null) {
      map['order_id'] = Variable<String>(orderId);
    }
    map['at'] = Variable<DateTime>(at);
    map['earned'] = Variable<int>(earned);
    map['spent'] = Variable<int>(spent);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    return map;
  }

  StampsCompanion toCompanion(bool nullToAbsent) {
    return StampsCompanion(
      id: Value(id),
      customerId: Value(customerId),
      orderId:
          orderId == null && nullToAbsent
              ? const Value.absent()
              : Value(orderId),
      at: Value(at),
      earned: Value(earned),
      spent: Value(spent),
      reason:
          reason == null && nullToAbsent ? const Value.absent() : Value(reason),
    );
  }

  factory StampRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StampRow(
      id: serializer.fromJson<int>(json['id']),
      customerId: serializer.fromJson<String>(json['customerId']),
      orderId: serializer.fromJson<String?>(json['orderId']),
      at: serializer.fromJson<DateTime>(json['at']),
      earned: serializer.fromJson<int>(json['earned']),
      spent: serializer.fromJson<int>(json['spent']),
      reason: serializer.fromJson<String?>(json['reason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'customerId': serializer.toJson<String>(customerId),
      'orderId': serializer.toJson<String?>(orderId),
      'at': serializer.toJson<DateTime>(at),
      'earned': serializer.toJson<int>(earned),
      'spent': serializer.toJson<int>(spent),
      'reason': serializer.toJson<String?>(reason),
    };
  }

  StampRow copyWith({
    int? id,
    String? customerId,
    Value<String?> orderId = const Value.absent(),
    DateTime? at,
    int? earned,
    int? spent,
    Value<String?> reason = const Value.absent(),
  }) => StampRow(
    id: id ?? this.id,
    customerId: customerId ?? this.customerId,
    orderId: orderId.present ? orderId.value : this.orderId,
    at: at ?? this.at,
    earned: earned ?? this.earned,
    spent: spent ?? this.spent,
    reason: reason.present ? reason.value : this.reason,
  );
  StampRow copyWithCompanion(StampsCompanion data) {
    return StampRow(
      id: data.id.present ? data.id.value : this.id,
      customerId:
          data.customerId.present ? data.customerId.value : this.customerId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      at: data.at.present ? data.at.value : this.at,
      earned: data.earned.present ? data.earned.value : this.earned,
      spent: data.spent.present ? data.spent.value : this.spent,
      reason: data.reason.present ? data.reason.value : this.reason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StampRow(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('orderId: $orderId, ')
          ..write('at: $at, ')
          ..write('earned: $earned, ')
          ..write('spent: $spent, ')
          ..write('reason: $reason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, customerId, orderId, at, earned, spent, reason);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StampRow &&
          other.id == this.id &&
          other.customerId == this.customerId &&
          other.orderId == this.orderId &&
          other.at == this.at &&
          other.earned == this.earned &&
          other.spent == this.spent &&
          other.reason == this.reason);
}

class StampsCompanion extends UpdateCompanion<StampRow> {
  final Value<int> id;
  final Value<String> customerId;
  final Value<String?> orderId;
  final Value<DateTime> at;
  final Value<int> earned;
  final Value<int> spent;
  final Value<String?> reason;
  const StampsCompanion({
    this.id = const Value.absent(),
    this.customerId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.at = const Value.absent(),
    this.earned = const Value.absent(),
    this.spent = const Value.absent(),
    this.reason = const Value.absent(),
  });
  StampsCompanion.insert({
    this.id = const Value.absent(),
    required String customerId,
    this.orderId = const Value.absent(),
    required DateTime at,
    this.earned = const Value.absent(),
    this.spent = const Value.absent(),
    this.reason = const Value.absent(),
  }) : customerId = Value(customerId),
       at = Value(at);
  static Insertable<StampRow> custom({
    Expression<int>? id,
    Expression<String>? customerId,
    Expression<String>? orderId,
    Expression<DateTime>? at,
    Expression<int>? earned,
    Expression<int>? spent,
    Expression<String>? reason,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerId != null) 'customer_id': customerId,
      if (orderId != null) 'order_id': orderId,
      if (at != null) 'at': at,
      if (earned != null) 'earned': earned,
      if (spent != null) 'spent': spent,
      if (reason != null) 'reason': reason,
    });
  }

  StampsCompanion copyWith({
    Value<int>? id,
    Value<String>? customerId,
    Value<String?>? orderId,
    Value<DateTime>? at,
    Value<int>? earned,
    Value<int>? spent,
    Value<String?>? reason,
  }) {
    return StampsCompanion(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      orderId: orderId ?? this.orderId,
      at: at ?? this.at,
      earned: earned ?? this.earned,
      spent: spent ?? this.spent,
      reason: reason ?? this.reason,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (earned.present) {
      map['earned'] = Variable<int>(earned.value);
    }
    if (spent.present) {
      map['spent'] = Variable<int>(spent.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StampsCompanion(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('orderId: $orderId, ')
          ..write('at: $at, ')
          ..write('earned: $earned, ')
          ..write('spent: $spent, ')
          ..write('reason: $reason')
          ..write(')'))
        .toString();
  }
}

class $HeldAccountsTable extends HeldAccounts
    with TableInfo<$HeldAccountsTable, HeldAccountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HeldAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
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
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    name,
    code,
    customerId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'held_accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<HeldAccountRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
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
  HeldAccountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HeldAccountRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      kind:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}kind'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $HeldAccountsTable createAlias(String alias) {
    return $HeldAccountsTable(attachedDatabase, alias);
  }
}

class HeldAccountRow extends DataClass implements Insertable<HeldAccountRow> {
  final String id;
  final String kind;
  final String name;
  final String? code;
  final String? customerId;
  final DateTime createdAt;
  const HeldAccountRow({
    required this.id,
    required this.kind,
    required this.name,
    this.code,
    this.customerId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HeldAccountsCompanion toCompanion(bool nullToAbsent) {
    return HeldAccountsCompanion(
      id: Value(id),
      kind: Value(kind),
      name: Value(name),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      customerId:
          customerId == null && nullToAbsent
              ? const Value.absent()
              : Value(customerId),
      createdAt: Value(createdAt),
    );
  }

  factory HeldAccountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HeldAccountRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      code: serializer.fromJson<String?>(json['code']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'code': serializer.toJson<String?>(code),
      'customerId': serializer.toJson<String?>(customerId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  HeldAccountRow copyWith({
    String? id,
    String? kind,
    String? name,
    Value<String?> code = const Value.absent(),
    Value<String?> customerId = const Value.absent(),
    DateTime? createdAt,
  }) => HeldAccountRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    code: code.present ? code.value : this.code,
    customerId: customerId.present ? customerId.value : this.customerId,
    createdAt: createdAt ?? this.createdAt,
  );
  HeldAccountRow copyWithCompanion(HeldAccountsCompanion data) {
    return HeldAccountRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      code: data.code.present ? data.code.value : this.code,
      customerId:
          data.customerId.present ? data.customerId.value : this.customerId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HeldAccountRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('code: $code, ')
          ..write('customerId: $customerId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, name, code, customerId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HeldAccountRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.code == this.code &&
          other.customerId == this.customerId &&
          other.createdAt == this.createdAt);
}

class HeldAccountsCompanion extends UpdateCompanion<HeldAccountRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> name;
  final Value<String?> code;
  final Value<String?> customerId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const HeldAccountsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.code = const Value.absent(),
    this.customerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HeldAccountsCompanion.insert({
    required String id,
    required String kind,
    required String name,
    this.code = const Value.absent(),
    this.customerId = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<HeldAccountRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? code,
    Expression<String>? customerId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (code != null) 'code': code,
      if (customerId != null) 'customer_id': customerId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HeldAccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? name,
    Value<String?>? code,
    Value<String?>? customerId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return HeldAccountsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      code: code ?? this.code,
      customerId: customerId ?? this.customerId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HeldAccountsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('code: $code, ')
          ..write('customerId: $customerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HeldMovesTable extends HeldMoves
    with TableInfo<$HeldMovesTable, HeldMoveRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HeldMovesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heldIdMeta = const VerificationMeta('heldId');
  @override
  late final GeneratedColumn<String> heldId = GeneratedColumn<String>(
    'held_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES held_accounts (id)',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodIdMeta = const VerificationMeta(
    'methodId',
  );
  @override
  late final GeneratedColumn<String> methodId = GeneratedColumn<String>(
    'method_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodNameMeta = const VerificationMeta(
    'methodName',
  );
  @override
  late final GeneratedColumn<String> methodName = GeneratedColumn<String>(
    'method_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodKindMeta = const VerificationMeta(
    'methodKind',
  );
  @override
  late final GeneratedColumn<String> methodKind = GeneratedColumn<String>(
    'method_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feeBasisPointsMeta = const VerificationMeta(
    'feeBasisPoints',
  );
  @override
  late final GeneratedColumn<int> feeBasisPoints = GeneratedColumn<int>(
    'fee_basis_points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _staffIdMeta = const VerificationMeta(
    'staffId',
  );
  @override
  late final GeneratedColumn<String> staffId = GeneratedColumn<String>(
    'staff_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verifiedMeta = const VerificationMeta(
    'verified',
  );
  @override
  late final GeneratedColumn<bool> verified = GeneratedColumn<bool>(
    'verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("verified" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    heldId,
    at,
    amount,
    methodId,
    methodName,
    methodKind,
    feeBasisPoints,
    reference,
    reason,
    staffId,
    verified,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'held_moves';
  @override
  VerificationContext validateIntegrity(
    Insertable<HeldMoveRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('held_id')) {
      context.handle(
        _heldIdMeta,
        heldId.isAcceptableOrUnknown(data['held_id']!, _heldIdMeta),
      );
    } else if (isInserting) {
      context.missing(_heldIdMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('method_id')) {
      context.handle(
        _methodIdMeta,
        methodId.isAcceptableOrUnknown(data['method_id']!, _methodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_methodIdMeta);
    }
    if (data.containsKey('method_name')) {
      context.handle(
        _methodNameMeta,
        methodName.isAcceptableOrUnknown(data['method_name']!, _methodNameMeta),
      );
    } else if (isInserting) {
      context.missing(_methodNameMeta);
    }
    if (data.containsKey('method_kind')) {
      context.handle(
        _methodKindMeta,
        methodKind.isAcceptableOrUnknown(data['method_kind']!, _methodKindMeta),
      );
    } else if (isInserting) {
      context.missing(_methodKindMeta);
    }
    if (data.containsKey('fee_basis_points')) {
      context.handle(
        _feeBasisPointsMeta,
        feeBasisPoints.isAcceptableOrUnknown(
          data['fee_basis_points']!,
          _feeBasisPointsMeta,
        ),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('staff_id')) {
      context.handle(
        _staffIdMeta,
        staffId.isAcceptableOrUnknown(data['staff_id']!, _staffIdMeta),
      );
    }
    if (data.containsKey('verified')) {
      context.handle(
        _verifiedMeta,
        verified.isAcceptableOrUnknown(data['verified']!, _verifiedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HeldMoveRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HeldMoveRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      heldId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}held_id'],
          )!,
      at:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}at'],
          )!,
      amount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}amount'],
          )!,
      methodId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}method_id'],
          )!,
      methodName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}method_name'],
          )!,
      methodKind:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}method_kind'],
          )!,
      feeBasisPoints:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}fee_basis_points'],
          )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      staffId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staff_id'],
      ),
      verified:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}verified'],
          )!,
    );
  }

  @override
  $HeldMovesTable createAlias(String alias) {
    return $HeldMovesTable(attachedDatabase, alias);
  }
}

class HeldMoveRow extends DataClass implements Insertable<HeldMoveRow> {
  final String id;
  final String heldId;
  final DateTime at;
  final int amount;
  final String methodId;
  final String methodName;
  final String methodKind;
  final int feeBasisPoints;
  final String? reference;
  final String? reason;
  final String? staffId;
  final bool verified;
  const HeldMoveRow({
    required this.id,
    required this.heldId,
    required this.at,
    required this.amount,
    required this.methodId,
    required this.methodName,
    required this.methodKind,
    required this.feeBasisPoints,
    this.reference,
    this.reason,
    this.staffId,
    required this.verified,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['held_id'] = Variable<String>(heldId);
    map['at'] = Variable<DateTime>(at);
    map['amount'] = Variable<int>(amount);
    map['method_id'] = Variable<String>(methodId);
    map['method_name'] = Variable<String>(methodName);
    map['method_kind'] = Variable<String>(methodKind);
    map['fee_basis_points'] = Variable<int>(feeBasisPoints);
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || staffId != null) {
      map['staff_id'] = Variable<String>(staffId);
    }
    map['verified'] = Variable<bool>(verified);
    return map;
  }

  HeldMovesCompanion toCompanion(bool nullToAbsent) {
    return HeldMovesCompanion(
      id: Value(id),
      heldId: Value(heldId),
      at: Value(at),
      amount: Value(amount),
      methodId: Value(methodId),
      methodName: Value(methodName),
      methodKind: Value(methodKind),
      feeBasisPoints: Value(feeBasisPoints),
      reference:
          reference == null && nullToAbsent
              ? const Value.absent()
              : Value(reference),
      reason:
          reason == null && nullToAbsent ? const Value.absent() : Value(reason),
      staffId:
          staffId == null && nullToAbsent
              ? const Value.absent()
              : Value(staffId),
      verified: Value(verified),
    );
  }

  factory HeldMoveRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HeldMoveRow(
      id: serializer.fromJson<String>(json['id']),
      heldId: serializer.fromJson<String>(json['heldId']),
      at: serializer.fromJson<DateTime>(json['at']),
      amount: serializer.fromJson<int>(json['amount']),
      methodId: serializer.fromJson<String>(json['methodId']),
      methodName: serializer.fromJson<String>(json['methodName']),
      methodKind: serializer.fromJson<String>(json['methodKind']),
      feeBasisPoints: serializer.fromJson<int>(json['feeBasisPoints']),
      reference: serializer.fromJson<String?>(json['reference']),
      reason: serializer.fromJson<String?>(json['reason']),
      staffId: serializer.fromJson<String?>(json['staffId']),
      verified: serializer.fromJson<bool>(json['verified']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'heldId': serializer.toJson<String>(heldId),
      'at': serializer.toJson<DateTime>(at),
      'amount': serializer.toJson<int>(amount),
      'methodId': serializer.toJson<String>(methodId),
      'methodName': serializer.toJson<String>(methodName),
      'methodKind': serializer.toJson<String>(methodKind),
      'feeBasisPoints': serializer.toJson<int>(feeBasisPoints),
      'reference': serializer.toJson<String?>(reference),
      'reason': serializer.toJson<String?>(reason),
      'staffId': serializer.toJson<String?>(staffId),
      'verified': serializer.toJson<bool>(verified),
    };
  }

  HeldMoveRow copyWith({
    String? id,
    String? heldId,
    DateTime? at,
    int? amount,
    String? methodId,
    String? methodName,
    String? methodKind,
    int? feeBasisPoints,
    Value<String?> reference = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    Value<String?> staffId = const Value.absent(),
    bool? verified,
  }) => HeldMoveRow(
    id: id ?? this.id,
    heldId: heldId ?? this.heldId,
    at: at ?? this.at,
    amount: amount ?? this.amount,
    methodId: methodId ?? this.methodId,
    methodName: methodName ?? this.methodName,
    methodKind: methodKind ?? this.methodKind,
    feeBasisPoints: feeBasisPoints ?? this.feeBasisPoints,
    reference: reference.present ? reference.value : this.reference,
    reason: reason.present ? reason.value : this.reason,
    staffId: staffId.present ? staffId.value : this.staffId,
    verified: verified ?? this.verified,
  );
  HeldMoveRow copyWithCompanion(HeldMovesCompanion data) {
    return HeldMoveRow(
      id: data.id.present ? data.id.value : this.id,
      heldId: data.heldId.present ? data.heldId.value : this.heldId,
      at: data.at.present ? data.at.value : this.at,
      amount: data.amount.present ? data.amount.value : this.amount,
      methodId: data.methodId.present ? data.methodId.value : this.methodId,
      methodName:
          data.methodName.present ? data.methodName.value : this.methodName,
      methodKind:
          data.methodKind.present ? data.methodKind.value : this.methodKind,
      feeBasisPoints:
          data.feeBasisPoints.present
              ? data.feeBasisPoints.value
              : this.feeBasisPoints,
      reference: data.reference.present ? data.reference.value : this.reference,
      reason: data.reason.present ? data.reason.value : this.reason,
      staffId: data.staffId.present ? data.staffId.value : this.staffId,
      verified: data.verified.present ? data.verified.value : this.verified,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HeldMoveRow(')
          ..write('id: $id, ')
          ..write('heldId: $heldId, ')
          ..write('at: $at, ')
          ..write('amount: $amount, ')
          ..write('methodId: $methodId, ')
          ..write('methodName: $methodName, ')
          ..write('methodKind: $methodKind, ')
          ..write('feeBasisPoints: $feeBasisPoints, ')
          ..write('reference: $reference, ')
          ..write('reason: $reason, ')
          ..write('staffId: $staffId, ')
          ..write('verified: $verified')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    heldId,
    at,
    amount,
    methodId,
    methodName,
    methodKind,
    feeBasisPoints,
    reference,
    reason,
    staffId,
    verified,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HeldMoveRow &&
          other.id == this.id &&
          other.heldId == this.heldId &&
          other.at == this.at &&
          other.amount == this.amount &&
          other.methodId == this.methodId &&
          other.methodName == this.methodName &&
          other.methodKind == this.methodKind &&
          other.feeBasisPoints == this.feeBasisPoints &&
          other.reference == this.reference &&
          other.reason == this.reason &&
          other.staffId == this.staffId &&
          other.verified == this.verified);
}

class HeldMovesCompanion extends UpdateCompanion<HeldMoveRow> {
  final Value<String> id;
  final Value<String> heldId;
  final Value<DateTime> at;
  final Value<int> amount;
  final Value<String> methodId;
  final Value<String> methodName;
  final Value<String> methodKind;
  final Value<int> feeBasisPoints;
  final Value<String?> reference;
  final Value<String?> reason;
  final Value<String?> staffId;
  final Value<bool> verified;
  final Value<int> rowid;
  const HeldMovesCompanion({
    this.id = const Value.absent(),
    this.heldId = const Value.absent(),
    this.at = const Value.absent(),
    this.amount = const Value.absent(),
    this.methodId = const Value.absent(),
    this.methodName = const Value.absent(),
    this.methodKind = const Value.absent(),
    this.feeBasisPoints = const Value.absent(),
    this.reference = const Value.absent(),
    this.reason = const Value.absent(),
    this.staffId = const Value.absent(),
    this.verified = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HeldMovesCompanion.insert({
    required String id,
    required String heldId,
    required DateTime at,
    required int amount,
    required String methodId,
    required String methodName,
    required String methodKind,
    this.feeBasisPoints = const Value.absent(),
    this.reference = const Value.absent(),
    this.reason = const Value.absent(),
    this.staffId = const Value.absent(),
    this.verified = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       heldId = Value(heldId),
       at = Value(at),
       amount = Value(amount),
       methodId = Value(methodId),
       methodName = Value(methodName),
       methodKind = Value(methodKind);
  static Insertable<HeldMoveRow> custom({
    Expression<String>? id,
    Expression<String>? heldId,
    Expression<DateTime>? at,
    Expression<int>? amount,
    Expression<String>? methodId,
    Expression<String>? methodName,
    Expression<String>? methodKind,
    Expression<int>? feeBasisPoints,
    Expression<String>? reference,
    Expression<String>? reason,
    Expression<String>? staffId,
    Expression<bool>? verified,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (heldId != null) 'held_id': heldId,
      if (at != null) 'at': at,
      if (amount != null) 'amount': amount,
      if (methodId != null) 'method_id': methodId,
      if (methodName != null) 'method_name': methodName,
      if (methodKind != null) 'method_kind': methodKind,
      if (feeBasisPoints != null) 'fee_basis_points': feeBasisPoints,
      if (reference != null) 'reference': reference,
      if (reason != null) 'reason': reason,
      if (staffId != null) 'staff_id': staffId,
      if (verified != null) 'verified': verified,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HeldMovesCompanion copyWith({
    Value<String>? id,
    Value<String>? heldId,
    Value<DateTime>? at,
    Value<int>? amount,
    Value<String>? methodId,
    Value<String>? methodName,
    Value<String>? methodKind,
    Value<int>? feeBasisPoints,
    Value<String?>? reference,
    Value<String?>? reason,
    Value<String?>? staffId,
    Value<bool>? verified,
    Value<int>? rowid,
  }) {
    return HeldMovesCompanion(
      id: id ?? this.id,
      heldId: heldId ?? this.heldId,
      at: at ?? this.at,
      amount: amount ?? this.amount,
      methodId: methodId ?? this.methodId,
      methodName: methodName ?? this.methodName,
      methodKind: methodKind ?? this.methodKind,
      feeBasisPoints: feeBasisPoints ?? this.feeBasisPoints,
      reference: reference ?? this.reference,
      reason: reason ?? this.reason,
      staffId: staffId ?? this.staffId,
      verified: verified ?? this.verified,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (heldId.present) {
      map['held_id'] = Variable<String>(heldId.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (methodId.present) {
      map['method_id'] = Variable<String>(methodId.value);
    }
    if (methodName.present) {
      map['method_name'] = Variable<String>(methodName.value);
    }
    if (methodKind.present) {
      map['method_kind'] = Variable<String>(methodKind.value);
    }
    if (feeBasisPoints.present) {
      map['fee_basis_points'] = Variable<int>(feeBasisPoints.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (staffId.present) {
      map['staff_id'] = Variable<String>(staffId.value);
    }
    if (verified.present) {
      map['verified'] = Variable<bool>(verified.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HeldMovesCompanion(')
          ..write('id: $id, ')
          ..write('heldId: $heldId, ')
          ..write('at: $at, ')
          ..write('amount: $amount, ')
          ..write('methodId: $methodId, ')
          ..write('methodName: $methodName, ')
          ..write('methodKind: $methodKind, ')
          ..write('feeBasisPoints: $feeBasisPoints, ')
          ..write('reference: $reference, ')
          ..write('reason: $reason, ')
          ..write('staffId: $staffId, ')
          ..write('verified: $verified, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CakesTable extends Cakes with TableInfo<$CakesTable, CakeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CakesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    requiredDuringInsert: true,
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
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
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
  static const VerificationMeta _pickupAtMeta = const VerificationMeta(
    'pickupAt',
  );
  @override
  late final GeneratedColumn<DateTime> pickupAt = GeneratedColumn<DateTime>(
    'pickup_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailsMeta = const VerificationMeta(
    'details',
  );
  @override
  late final GeneratedColumn<String> details = GeneratedColumn<String>(
    'details',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dedicationMeta = const VerificationMeta(
    'dedication',
  );
  @override
  late final GeneratedColumn<String> dedication = GeneratedColumn<String>(
    'dedication',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoMeta = const VerificationMeta('photo');
  @override
  late final GeneratedColumn<String> photo = GeneratedColumn<String>(
    'photo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isReadyMeta = const VerificationMeta(
    'isReady',
  );
  @override
  late final GeneratedColumn<bool> isReady = GeneratedColumn<bool>(
    'is_ready',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_ready" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _heldIdMeta = const VerificationMeta('heldId');
  @override
  late final GeneratedColumn<String> heldId = GeneratedColumn<String>(
    'held_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES held_accounts (id)',
    ),
  );
  static const VerificationMeta _cancelledAtMeta = const VerificationMeta(
    'cancelledAt',
  );
  @override
  late final GeneratedColumn<DateTime> cancelledAt = GeneratedColumn<DateTime>(
    'cancelled_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    name,
    customerId,
    phone,
    pickupAt,
    details,
    dedication,
    price,
    photo,
    isReady,
    heldId,
    cancelledAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cakes';
  @override
  VerificationContext validateIntegrity(
    Insertable<CakeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('pickup_at')) {
      context.handle(
        _pickupAtMeta,
        pickupAt.isAcceptableOrUnknown(data['pickup_at']!, _pickupAtMeta),
      );
    } else if (isInserting) {
      context.missing(_pickupAtMeta);
    }
    if (data.containsKey('details')) {
      context.handle(
        _detailsMeta,
        details.isAcceptableOrUnknown(data['details']!, _detailsMeta),
      );
    } else if (isInserting) {
      context.missing(_detailsMeta);
    }
    if (data.containsKey('dedication')) {
      context.handle(
        _dedicationMeta,
        dedication.isAcceptableOrUnknown(data['dedication']!, _dedicationMeta),
      );
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('photo')) {
      context.handle(
        _photoMeta,
        photo.isAcceptableOrUnknown(data['photo']!, _photoMeta),
      );
    }
    if (data.containsKey('is_ready')) {
      context.handle(
        _isReadyMeta,
        isReady.isAcceptableOrUnknown(data['is_ready']!, _isReadyMeta),
      );
    }
    if (data.containsKey('held_id')) {
      context.handle(
        _heldIdMeta,
        heldId.isAcceptableOrUnknown(data['held_id']!, _heldIdMeta),
      );
    }
    if (data.containsKey('cancelled_at')) {
      context.handle(
        _cancelledAtMeta,
        cancelledAt.isAcceptableOrUnknown(
          data['cancelled_at']!,
          _cancelledAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CakeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CakeRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      pickupAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}pickup_at'],
          )!,
      details:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}details'],
          )!,
      dedication: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dedication'],
      ),
      price:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}price'],
          )!,
      photo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo'],
      ),
      isReady:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_ready'],
          )!,
      heldId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}held_id'],
      ),
      cancelledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cancelled_at'],
      ),
    );
  }

  @override
  $CakesTable createAlias(String alias) {
    return $CakesTable(attachedDatabase, alias);
  }
}

class CakeRow extends DataClass implements Insertable<CakeRow> {
  final String id;
  final DateTime createdAt;
  final String name;
  final String? customerId;
  final String? phone;
  final DateTime pickupAt;
  final String details;
  final String? dedication;
  final int price;

  /// A file in the photo store.
  final String? photo;
  final bool isReady;
  final String? heldId;
  final DateTime? cancelledAt;
  const CakeRow({
    required this.id,
    required this.createdAt,
    required this.name,
    this.customerId,
    this.phone,
    required this.pickupAt,
    required this.details,
    this.dedication,
    required this.price,
    this.photo,
    required this.isReady,
    this.heldId,
    this.cancelledAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['pickup_at'] = Variable<DateTime>(pickupAt);
    map['details'] = Variable<String>(details);
    if (!nullToAbsent || dedication != null) {
      map['dedication'] = Variable<String>(dedication);
    }
    map['price'] = Variable<int>(price);
    if (!nullToAbsent || photo != null) {
      map['photo'] = Variable<String>(photo);
    }
    map['is_ready'] = Variable<bool>(isReady);
    if (!nullToAbsent || heldId != null) {
      map['held_id'] = Variable<String>(heldId);
    }
    if (!nullToAbsent || cancelledAt != null) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt);
    }
    return map;
  }

  CakesCompanion toCompanion(bool nullToAbsent) {
    return CakesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      name: Value(name),
      customerId:
          customerId == null && nullToAbsent
              ? const Value.absent()
              : Value(customerId),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      pickupAt: Value(pickupAt),
      details: Value(details),
      dedication:
          dedication == null && nullToAbsent
              ? const Value.absent()
              : Value(dedication),
      price: Value(price),
      photo:
          photo == null && nullToAbsent ? const Value.absent() : Value(photo),
      isReady: Value(isReady),
      heldId:
          heldId == null && nullToAbsent ? const Value.absent() : Value(heldId),
      cancelledAt:
          cancelledAt == null && nullToAbsent
              ? const Value.absent()
              : Value(cancelledAt),
    );
  }

  factory CakeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CakeRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      name: serializer.fromJson<String>(json['name']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      phone: serializer.fromJson<String?>(json['phone']),
      pickupAt: serializer.fromJson<DateTime>(json['pickupAt']),
      details: serializer.fromJson<String>(json['details']),
      dedication: serializer.fromJson<String?>(json['dedication']),
      price: serializer.fromJson<int>(json['price']),
      photo: serializer.fromJson<String?>(json['photo']),
      isReady: serializer.fromJson<bool>(json['isReady']),
      heldId: serializer.fromJson<String?>(json['heldId']),
      cancelledAt: serializer.fromJson<DateTime?>(json['cancelledAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'name': serializer.toJson<String>(name),
      'customerId': serializer.toJson<String?>(customerId),
      'phone': serializer.toJson<String?>(phone),
      'pickupAt': serializer.toJson<DateTime>(pickupAt),
      'details': serializer.toJson<String>(details),
      'dedication': serializer.toJson<String?>(dedication),
      'price': serializer.toJson<int>(price),
      'photo': serializer.toJson<String?>(photo),
      'isReady': serializer.toJson<bool>(isReady),
      'heldId': serializer.toJson<String?>(heldId),
      'cancelledAt': serializer.toJson<DateTime?>(cancelledAt),
    };
  }

  CakeRow copyWith({
    String? id,
    DateTime? createdAt,
    String? name,
    Value<String?> customerId = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    DateTime? pickupAt,
    String? details,
    Value<String?> dedication = const Value.absent(),
    int? price,
    Value<String?> photo = const Value.absent(),
    bool? isReady,
    Value<String?> heldId = const Value.absent(),
    Value<DateTime?> cancelledAt = const Value.absent(),
  }) => CakeRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    name: name ?? this.name,
    customerId: customerId.present ? customerId.value : this.customerId,
    phone: phone.present ? phone.value : this.phone,
    pickupAt: pickupAt ?? this.pickupAt,
    details: details ?? this.details,
    dedication: dedication.present ? dedication.value : this.dedication,
    price: price ?? this.price,
    photo: photo.present ? photo.value : this.photo,
    isReady: isReady ?? this.isReady,
    heldId: heldId.present ? heldId.value : this.heldId,
    cancelledAt: cancelledAt.present ? cancelledAt.value : this.cancelledAt,
  );
  CakeRow copyWithCompanion(CakesCompanion data) {
    return CakeRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      name: data.name.present ? data.name.value : this.name,
      customerId:
          data.customerId.present ? data.customerId.value : this.customerId,
      phone: data.phone.present ? data.phone.value : this.phone,
      pickupAt: data.pickupAt.present ? data.pickupAt.value : this.pickupAt,
      details: data.details.present ? data.details.value : this.details,
      dedication:
          data.dedication.present ? data.dedication.value : this.dedication,
      price: data.price.present ? data.price.value : this.price,
      photo: data.photo.present ? data.photo.value : this.photo,
      isReady: data.isReady.present ? data.isReady.value : this.isReady,
      heldId: data.heldId.present ? data.heldId.value : this.heldId,
      cancelledAt:
          data.cancelledAt.present ? data.cancelledAt.value : this.cancelledAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CakeRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('name: $name, ')
          ..write('customerId: $customerId, ')
          ..write('phone: $phone, ')
          ..write('pickupAt: $pickupAt, ')
          ..write('details: $details, ')
          ..write('dedication: $dedication, ')
          ..write('price: $price, ')
          ..write('photo: $photo, ')
          ..write('isReady: $isReady, ')
          ..write('heldId: $heldId, ')
          ..write('cancelledAt: $cancelledAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    name,
    customerId,
    phone,
    pickupAt,
    details,
    dedication,
    price,
    photo,
    isReady,
    heldId,
    cancelledAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CakeRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.name == this.name &&
          other.customerId == this.customerId &&
          other.phone == this.phone &&
          other.pickupAt == this.pickupAt &&
          other.details == this.details &&
          other.dedication == this.dedication &&
          other.price == this.price &&
          other.photo == this.photo &&
          other.isReady == this.isReady &&
          other.heldId == this.heldId &&
          other.cancelledAt == this.cancelledAt);
}

class CakesCompanion extends UpdateCompanion<CakeRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<String> name;
  final Value<String?> customerId;
  final Value<String?> phone;
  final Value<DateTime> pickupAt;
  final Value<String> details;
  final Value<String?> dedication;
  final Value<int> price;
  final Value<String?> photo;
  final Value<bool> isReady;
  final Value<String?> heldId;
  final Value<DateTime?> cancelledAt;
  final Value<int> rowid;
  const CakesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.name = const Value.absent(),
    this.customerId = const Value.absent(),
    this.phone = const Value.absent(),
    this.pickupAt = const Value.absent(),
    this.details = const Value.absent(),
    this.dedication = const Value.absent(),
    this.price = const Value.absent(),
    this.photo = const Value.absent(),
    this.isReady = const Value.absent(),
    this.heldId = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CakesCompanion.insert({
    required String id,
    required DateTime createdAt,
    required String name,
    this.customerId = const Value.absent(),
    this.phone = const Value.absent(),
    required DateTime pickupAt,
    required String details,
    this.dedication = const Value.absent(),
    required int price,
    this.photo = const Value.absent(),
    this.isReady = const Value.absent(),
    this.heldId = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       name = Value(name),
       pickupAt = Value(pickupAt),
       details = Value(details),
       price = Value(price);
  static Insertable<CakeRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? name,
    Expression<String>? customerId,
    Expression<String>? phone,
    Expression<DateTime>? pickupAt,
    Expression<String>? details,
    Expression<String>? dedication,
    Expression<int>? price,
    Expression<String>? photo,
    Expression<bool>? isReady,
    Expression<String>? heldId,
    Expression<DateTime>? cancelledAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (name != null) 'name': name,
      if (customerId != null) 'customer_id': customerId,
      if (phone != null) 'phone': phone,
      if (pickupAt != null) 'pickup_at': pickupAt,
      if (details != null) 'details': details,
      if (dedication != null) 'dedication': dedication,
      if (price != null) 'price': price,
      if (photo != null) 'photo': photo,
      if (isReady != null) 'is_ready': isReady,
      if (heldId != null) 'held_id': heldId,
      if (cancelledAt != null) 'cancelled_at': cancelledAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CakesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<String>? name,
    Value<String?>? customerId,
    Value<String?>? phone,
    Value<DateTime>? pickupAt,
    Value<String>? details,
    Value<String?>? dedication,
    Value<int>? price,
    Value<String?>? photo,
    Value<bool>? isReady,
    Value<String?>? heldId,
    Value<DateTime?>? cancelledAt,
    Value<int>? rowid,
  }) {
    return CakesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      name: name ?? this.name,
      customerId: customerId ?? this.customerId,
      phone: phone ?? this.phone,
      pickupAt: pickupAt ?? this.pickupAt,
      details: details ?? this.details,
      dedication: dedication ?? this.dedication,
      price: price ?? this.price,
      photo: photo ?? this.photo,
      isReady: isReady ?? this.isReady,
      heldId: heldId ?? this.heldId,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (pickupAt.present) {
      map['pickup_at'] = Variable<DateTime>(pickupAt.value);
    }
    if (details.present) {
      map['details'] = Variable<String>(details.value);
    }
    if (dedication.present) {
      map['dedication'] = Variable<String>(dedication.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (photo.present) {
      map['photo'] = Variable<String>(photo.value);
    }
    if (isReady.present) {
      map['is_ready'] = Variable<bool>(isReady.value);
    }
    if (heldId.present) {
      map['held_id'] = Variable<String>(heldId.value);
    }
    if (cancelledAt.present) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CakesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('name: $name, ')
          ..write('customerId: $customerId, ')
          ..write('phone: $phone, ')
          ..write('pickupAt: $pickupAt, ')
          ..write('details: $details, ')
          ..write('dedication: $dedication, ')
          ..write('price: $price, ')
          ..write('photo: $photo, ')
          ..write('isReady: $isReady, ')
          ..write('heldId: $heldId, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShelfItemsTable extends ShelfItems
    with TableInfo<$ShelfItemsTable, ShelfRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShelfItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<int> cost = GeneratedColumn<int>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roastedOnMeta = const VerificationMeta(
    'roastedOn',
  );
  @override
  late final GeneratedColumn<DateTime> roastedOn = GeneratedColumn<DateTime>(
    'roasted_on',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
    'hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    name,
    detail,
    price,
    cost,
    roastedOn,
    count,
    hidden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shelf_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShelfRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('roasted_on')) {
      context.handle(
        _roastedOnMeta,
        roastedOn.isAcceptableOrUnknown(data['roasted_on']!, _roastedOnMeta),
      );
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShelfRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShelfRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      kind:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}kind'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      ),
      price:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}price'],
          )!,
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost'],
      ),
      roastedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}roasted_on'],
      ),
      count:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}count'],
          )!,
      hidden:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}hidden'],
          )!,
    );
  }

  @override
  $ShelfItemsTable createAlias(String alias) {
    return $ShelfItemsTable(attachedDatabase, alias);
  }
}

class ShelfRow extends DataClass implements Insertable<ShelfRow> {
  final String id;
  final String kind;
  final String name;
  final String? detail;
  final int price;
  final int? cost;
  final DateTime? roastedOn;
  final int count;
  final bool hidden;
  const ShelfRow({
    required this.id,
    required this.kind,
    required this.name,
    this.detail,
    required this.price,
    this.cost,
    this.roastedOn,
    required this.count,
    required this.hidden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    map['price'] = Variable<int>(price);
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<int>(cost);
    }
    if (!nullToAbsent || roastedOn != null) {
      map['roasted_on'] = Variable<DateTime>(roastedOn);
    }
    map['count'] = Variable<int>(count);
    map['hidden'] = Variable<bool>(hidden);
    return map;
  }

  ShelfItemsCompanion toCompanion(bool nullToAbsent) {
    return ShelfItemsCompanion(
      id: Value(id),
      kind: Value(kind),
      name: Value(name),
      detail:
          detail == null && nullToAbsent ? const Value.absent() : Value(detail),
      price: Value(price),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      roastedOn:
          roastedOn == null && nullToAbsent
              ? const Value.absent()
              : Value(roastedOn),
      count: Value(count),
      hidden: Value(hidden),
    );
  }

  factory ShelfRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShelfRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      detail: serializer.fromJson<String?>(json['detail']),
      price: serializer.fromJson<int>(json['price']),
      cost: serializer.fromJson<int?>(json['cost']),
      roastedOn: serializer.fromJson<DateTime?>(json['roastedOn']),
      count: serializer.fromJson<int>(json['count']),
      hidden: serializer.fromJson<bool>(json['hidden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'detail': serializer.toJson<String?>(detail),
      'price': serializer.toJson<int>(price),
      'cost': serializer.toJson<int?>(cost),
      'roastedOn': serializer.toJson<DateTime?>(roastedOn),
      'count': serializer.toJson<int>(count),
      'hidden': serializer.toJson<bool>(hidden),
    };
  }

  ShelfRow copyWith({
    String? id,
    String? kind,
    String? name,
    Value<String?> detail = const Value.absent(),
    int? price,
    Value<int?> cost = const Value.absent(),
    Value<DateTime?> roastedOn = const Value.absent(),
    int? count,
    bool? hidden,
  }) => ShelfRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    detail: detail.present ? detail.value : this.detail,
    price: price ?? this.price,
    cost: cost.present ? cost.value : this.cost,
    roastedOn: roastedOn.present ? roastedOn.value : this.roastedOn,
    count: count ?? this.count,
    hidden: hidden ?? this.hidden,
  );
  ShelfRow copyWithCompanion(ShelfItemsCompanion data) {
    return ShelfRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      detail: data.detail.present ? data.detail.value : this.detail,
      price: data.price.present ? data.price.value : this.price,
      cost: data.cost.present ? data.cost.value : this.cost,
      roastedOn: data.roastedOn.present ? data.roastedOn.value : this.roastedOn,
      count: data.count.present ? data.count.value : this.count,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShelfRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('detail: $detail, ')
          ..write('price: $price, ')
          ..write('cost: $cost, ')
          ..write('roastedOn: $roastedOn, ')
          ..write('count: $count, ')
          ..write('hidden: $hidden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    name,
    detail,
    price,
    cost,
    roastedOn,
    count,
    hidden,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShelfRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.detail == this.detail &&
          other.price == this.price &&
          other.cost == this.cost &&
          other.roastedOn == this.roastedOn &&
          other.count == this.count &&
          other.hidden == this.hidden);
}

class ShelfItemsCompanion extends UpdateCompanion<ShelfRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> name;
  final Value<String?> detail;
  final Value<int> price;
  final Value<int?> cost;
  final Value<DateTime?> roastedOn;
  final Value<int> count;
  final Value<bool> hidden;
  final Value<int> rowid;
  const ShelfItemsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.detail = const Value.absent(),
    this.price = const Value.absent(),
    this.cost = const Value.absent(),
    this.roastedOn = const Value.absent(),
    this.count = const Value.absent(),
    this.hidden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShelfItemsCompanion.insert({
    required String id,
    required String kind,
    required String name,
    this.detail = const Value.absent(),
    required int price,
    this.cost = const Value.absent(),
    this.roastedOn = const Value.absent(),
    this.count = const Value.absent(),
    this.hidden = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       name = Value(name),
       price = Value(price);
  static Insertable<ShelfRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? detail,
    Expression<int>? price,
    Expression<int>? cost,
    Expression<DateTime>? roastedOn,
    Expression<int>? count,
    Expression<bool>? hidden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (detail != null) 'detail': detail,
      if (price != null) 'price': price,
      if (cost != null) 'cost': cost,
      if (roastedOn != null) 'roasted_on': roastedOn,
      if (count != null) 'count': count,
      if (hidden != null) 'hidden': hidden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShelfItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? name,
    Value<String?>? detail,
    Value<int>? price,
    Value<int?>? cost,
    Value<DateTime?>? roastedOn,
    Value<int>? count,
    Value<bool>? hidden,
    Value<int>? rowid,
  }) {
    return ShelfItemsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      detail: detail ?? this.detail,
      price: price ?? this.price,
      cost: cost ?? this.cost,
      roastedOn: roastedOn ?? this.roastedOn,
      count: count ?? this.count,
      hidden: hidden ?? this.hidden,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (cost.present) {
      map['cost'] = Variable<int>(cost.value);
    }
    if (roastedOn.present) {
      map['roasted_on'] = Variable<DateTime>(roastedOn.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShelfItemsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('detail: $detail, ')
          ..write('price: $price, ')
          ..write('cost: $cost, ')
          ..write('roastedOn: $roastedOn, ')
          ..write('count: $count, ')
          ..write('hidden: $hidden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookLoansTable extends BookLoans
    with TableInfo<$BookLoansTable, LoanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookLoansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shelfIdMeta = const VerificationMeta(
    'shelfId',
  );
  @override
  late final GeneratedColumn<String> shelfId = GeneratedColumn<String>(
    'shelf_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shelf_items (id)',
    ),
  );
  static const VerificationMeta _borrowerMeta = const VerificationMeta(
    'borrower',
  );
  @override
  late final GeneratedColumn<String> borrower = GeneratedColumn<String>(
    'borrower',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lentAtMeta = const VerificationMeta('lentAt');
  @override
  late final GeneratedColumn<DateTime> lentAt = GeneratedColumn<DateTime>(
    'lent_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueOnMeta = const VerificationMeta('dueOn');
  @override
  late final GeneratedColumn<DateTime> dueOn = GeneratedColumn<DateTime>(
    'due_on',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heldIdMeta = const VerificationMeta('heldId');
  @override
  late final GeneratedColumn<String> heldId = GeneratedColumn<String>(
    'held_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES held_accounts (id)',
    ),
  );
  static const VerificationMeta _returnedAtMeta = const VerificationMeta(
    'returnedAt',
  );
  @override
  late final GeneratedColumn<DateTime> returnedAt = GeneratedColumn<DateTime>(
    'returned_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    shelfId,
    borrower,
    customerId,
    lentAt,
    dueOn,
    heldId,
    returnedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_loans';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shelf_id')) {
      context.handle(
        _shelfIdMeta,
        shelfId.isAcceptableOrUnknown(data['shelf_id']!, _shelfIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shelfIdMeta);
    }
    if (data.containsKey('borrower')) {
      context.handle(
        _borrowerMeta,
        borrower.isAcceptableOrUnknown(data['borrower']!, _borrowerMeta),
      );
    } else if (isInserting) {
      context.missing(_borrowerMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('lent_at')) {
      context.handle(
        _lentAtMeta,
        lentAt.isAcceptableOrUnknown(data['lent_at']!, _lentAtMeta),
      );
    } else if (isInserting) {
      context.missing(_lentAtMeta);
    }
    if (data.containsKey('due_on')) {
      context.handle(
        _dueOnMeta,
        dueOn.isAcceptableOrUnknown(data['due_on']!, _dueOnMeta),
      );
    }
    if (data.containsKey('held_id')) {
      context.handle(
        _heldIdMeta,
        heldId.isAcceptableOrUnknown(data['held_id']!, _heldIdMeta),
      );
    }
    if (data.containsKey('returned_at')) {
      context.handle(
        _returnedAtMeta,
        returnedAt.isAcceptableOrUnknown(data['returned_at']!, _returnedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoanRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      shelfId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}shelf_id'],
          )!,
      borrower:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}borrower'],
          )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      lentAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}lent_at'],
          )!,
      dueOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_on'],
      ),
      heldId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}held_id'],
      ),
      returnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}returned_at'],
      ),
    );
  }

  @override
  $BookLoansTable createAlias(String alias) {
    return $BookLoansTable(attachedDatabase, alias);
  }
}

class LoanRow extends DataClass implements Insertable<LoanRow> {
  final String id;
  final String shelfId;
  final String borrower;
  final String? customerId;
  final DateTime lentAt;
  final DateTime? dueOn;
  final String? heldId;
  final DateTime? returnedAt;
  const LoanRow({
    required this.id,
    required this.shelfId,
    required this.borrower,
    this.customerId,
    required this.lentAt,
    this.dueOn,
    this.heldId,
    this.returnedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shelf_id'] = Variable<String>(shelfId);
    map['borrower'] = Variable<String>(borrower);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    map['lent_at'] = Variable<DateTime>(lentAt);
    if (!nullToAbsent || dueOn != null) {
      map['due_on'] = Variable<DateTime>(dueOn);
    }
    if (!nullToAbsent || heldId != null) {
      map['held_id'] = Variable<String>(heldId);
    }
    if (!nullToAbsent || returnedAt != null) {
      map['returned_at'] = Variable<DateTime>(returnedAt);
    }
    return map;
  }

  BookLoansCompanion toCompanion(bool nullToAbsent) {
    return BookLoansCompanion(
      id: Value(id),
      shelfId: Value(shelfId),
      borrower: Value(borrower),
      customerId:
          customerId == null && nullToAbsent
              ? const Value.absent()
              : Value(customerId),
      lentAt: Value(lentAt),
      dueOn:
          dueOn == null && nullToAbsent ? const Value.absent() : Value(dueOn),
      heldId:
          heldId == null && nullToAbsent ? const Value.absent() : Value(heldId),
      returnedAt:
          returnedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(returnedAt),
    );
  }

  factory LoanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoanRow(
      id: serializer.fromJson<String>(json['id']),
      shelfId: serializer.fromJson<String>(json['shelfId']),
      borrower: serializer.fromJson<String>(json['borrower']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      lentAt: serializer.fromJson<DateTime>(json['lentAt']),
      dueOn: serializer.fromJson<DateTime?>(json['dueOn']),
      heldId: serializer.fromJson<String?>(json['heldId']),
      returnedAt: serializer.fromJson<DateTime?>(json['returnedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shelfId': serializer.toJson<String>(shelfId),
      'borrower': serializer.toJson<String>(borrower),
      'customerId': serializer.toJson<String?>(customerId),
      'lentAt': serializer.toJson<DateTime>(lentAt),
      'dueOn': serializer.toJson<DateTime?>(dueOn),
      'heldId': serializer.toJson<String?>(heldId),
      'returnedAt': serializer.toJson<DateTime?>(returnedAt),
    };
  }

  LoanRow copyWith({
    String? id,
    String? shelfId,
    String? borrower,
    Value<String?> customerId = const Value.absent(),
    DateTime? lentAt,
    Value<DateTime?> dueOn = const Value.absent(),
    Value<String?> heldId = const Value.absent(),
    Value<DateTime?> returnedAt = const Value.absent(),
  }) => LoanRow(
    id: id ?? this.id,
    shelfId: shelfId ?? this.shelfId,
    borrower: borrower ?? this.borrower,
    customerId: customerId.present ? customerId.value : this.customerId,
    lentAt: lentAt ?? this.lentAt,
    dueOn: dueOn.present ? dueOn.value : this.dueOn,
    heldId: heldId.present ? heldId.value : this.heldId,
    returnedAt: returnedAt.present ? returnedAt.value : this.returnedAt,
  );
  LoanRow copyWithCompanion(BookLoansCompanion data) {
    return LoanRow(
      id: data.id.present ? data.id.value : this.id,
      shelfId: data.shelfId.present ? data.shelfId.value : this.shelfId,
      borrower: data.borrower.present ? data.borrower.value : this.borrower,
      customerId:
          data.customerId.present ? data.customerId.value : this.customerId,
      lentAt: data.lentAt.present ? data.lentAt.value : this.lentAt,
      dueOn: data.dueOn.present ? data.dueOn.value : this.dueOn,
      heldId: data.heldId.present ? data.heldId.value : this.heldId,
      returnedAt:
          data.returnedAt.present ? data.returnedAt.value : this.returnedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoanRow(')
          ..write('id: $id, ')
          ..write('shelfId: $shelfId, ')
          ..write('borrower: $borrower, ')
          ..write('customerId: $customerId, ')
          ..write('lentAt: $lentAt, ')
          ..write('dueOn: $dueOn, ')
          ..write('heldId: $heldId, ')
          ..write('returnedAt: $returnedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    shelfId,
    borrower,
    customerId,
    lentAt,
    dueOn,
    heldId,
    returnedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoanRow &&
          other.id == this.id &&
          other.shelfId == this.shelfId &&
          other.borrower == this.borrower &&
          other.customerId == this.customerId &&
          other.lentAt == this.lentAt &&
          other.dueOn == this.dueOn &&
          other.heldId == this.heldId &&
          other.returnedAt == this.returnedAt);
}

class BookLoansCompanion extends UpdateCompanion<LoanRow> {
  final Value<String> id;
  final Value<String> shelfId;
  final Value<String> borrower;
  final Value<String?> customerId;
  final Value<DateTime> lentAt;
  final Value<DateTime?> dueOn;
  final Value<String?> heldId;
  final Value<DateTime?> returnedAt;
  final Value<int> rowid;
  const BookLoansCompanion({
    this.id = const Value.absent(),
    this.shelfId = const Value.absent(),
    this.borrower = const Value.absent(),
    this.customerId = const Value.absent(),
    this.lentAt = const Value.absent(),
    this.dueOn = const Value.absent(),
    this.heldId = const Value.absent(),
    this.returnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookLoansCompanion.insert({
    required String id,
    required String shelfId,
    required String borrower,
    this.customerId = const Value.absent(),
    required DateTime lentAt,
    this.dueOn = const Value.absent(),
    this.heldId = const Value.absent(),
    this.returnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       shelfId = Value(shelfId),
       borrower = Value(borrower),
       lentAt = Value(lentAt);
  static Insertable<LoanRow> custom({
    Expression<String>? id,
    Expression<String>? shelfId,
    Expression<String>? borrower,
    Expression<String>? customerId,
    Expression<DateTime>? lentAt,
    Expression<DateTime>? dueOn,
    Expression<String>? heldId,
    Expression<DateTime>? returnedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shelfId != null) 'shelf_id': shelfId,
      if (borrower != null) 'borrower': borrower,
      if (customerId != null) 'customer_id': customerId,
      if (lentAt != null) 'lent_at': lentAt,
      if (dueOn != null) 'due_on': dueOn,
      if (heldId != null) 'held_id': heldId,
      if (returnedAt != null) 'returned_at': returnedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookLoansCompanion copyWith({
    Value<String>? id,
    Value<String>? shelfId,
    Value<String>? borrower,
    Value<String?>? customerId,
    Value<DateTime>? lentAt,
    Value<DateTime?>? dueOn,
    Value<String?>? heldId,
    Value<DateTime?>? returnedAt,
    Value<int>? rowid,
  }) {
    return BookLoansCompanion(
      id: id ?? this.id,
      shelfId: shelfId ?? this.shelfId,
      borrower: borrower ?? this.borrower,
      customerId: customerId ?? this.customerId,
      lentAt: lentAt ?? this.lentAt,
      dueOn: dueOn ?? this.dueOn,
      heldId: heldId ?? this.heldId,
      returnedAt: returnedAt ?? this.returnedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shelfId.present) {
      map['shelf_id'] = Variable<String>(shelfId.value);
    }
    if (borrower.present) {
      map['borrower'] = Variable<String>(borrower.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (lentAt.present) {
      map['lent_at'] = Variable<DateTime>(lentAt.value);
    }
    if (dueOn.present) {
      map['due_on'] = Variable<DateTime>(dueOn.value);
    }
    if (heldId.present) {
      map['held_id'] = Variable<String>(heldId.value);
    }
    if (returnedAt.present) {
      map['returned_at'] = Variable<DateTime>(returnedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookLoansCompanion(')
          ..write('id: $id, ')
          ..write('shelfId: $shelfId, ')
          ..write('borrower: $borrower, ')
          ..write('customerId: $customerId, ')
          ..write('lentAt: $lentAt, ')
          ..write('dueOn: $dueOn, ')
          ..write('heldId: $heldId, ')
          ..write('returnedAt: $returnedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShiftsTable extends Shifts with TableInfo<$ShiftsTable, ShiftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShiftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _staffIdMeta = const VerificationMeta(
    'staffId',
  );
  @override
  late final GeneratedColumn<String> staffId = GeneratedColumn<String>(
    'staff_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [id, staffId, startedAt, endedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shifts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShiftRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('staff_id')) {
      context.handle(
        _staffIdMeta,
        staffId.isAcceptableOrUnknown(data['staff_id']!, _staffIdMeta),
      );
    } else if (isInserting) {
      context.missing(_staffIdMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShiftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShiftRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      staffId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}staff_id'],
          )!,
      startedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}started_at'],
          )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
    );
  }

  @override
  $ShiftsTable createAlias(String alias) {
    return $ShiftsTable(attachedDatabase, alias);
  }
}

class ShiftRow extends DataClass implements Insertable<ShiftRow> {
  final String id;
  final String staffId;
  final DateTime startedAt;
  final DateTime? endedAt;
  const ShiftRow({
    required this.id,
    required this.staffId,
    required this.startedAt,
    this.endedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['staff_id'] = Variable<String>(staffId);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    return map;
  }

  ShiftsCompanion toCompanion(bool nullToAbsent) {
    return ShiftsCompanion(
      id: Value(id),
      staffId: Value(staffId),
      startedAt: Value(startedAt),
      endedAt:
          endedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(endedAt),
    );
  }

  factory ShiftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShiftRow(
      id: serializer.fromJson<String>(json['id']),
      staffId: serializer.fromJson<String>(json['staffId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'staffId': serializer.toJson<String>(staffId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
    };
  }

  ShiftRow copyWith({
    String? id,
    String? staffId,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
  }) => ShiftRow(
    id: id ?? this.id,
    staffId: staffId ?? this.staffId,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
  );
  ShiftRow copyWithCompanion(ShiftsCompanion data) {
    return ShiftRow(
      id: data.id.present ? data.id.value : this.id,
      staffId: data.staffId.present ? data.staffId.value : this.staffId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShiftRow(')
          ..write('id: $id, ')
          ..write('staffId: $staffId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, staffId, startedAt, endedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShiftRow &&
          other.id == this.id &&
          other.staffId == this.staffId &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt);
}

class ShiftsCompanion extends UpdateCompanion<ShiftRow> {
  final Value<String> id;
  final Value<String> staffId;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<int> rowid;
  const ShiftsCompanion({
    this.id = const Value.absent(),
    this.staffId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShiftsCompanion.insert({
    required String id,
    required String staffId,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       staffId = Value(staffId),
       startedAt = Value(startedAt);
  static Insertable<ShiftRow> custom({
    Expression<String>? id,
    Expression<String>? staffId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (staffId != null) 'staff_id': staffId,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShiftsCompanion copyWith({
    Value<String>? id,
    Value<String>? staffId,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<int>? rowid,
  }) {
    return ShiftsCompanion(
      id: id ?? this.id,
      staffId: staffId ?? this.staffId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (staffId.present) {
      map['staff_id'] = Variable<String>(staffId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShiftsCompanion(')
          ..write('id: $id, ')
          ..write('staffId: $staffId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShiftBreaksTable extends ShiftBreaks
    with TableInfo<$ShiftBreaksTable, ShiftBreakRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShiftBreaksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _shiftIdMeta = const VerificationMeta(
    'shiftId',
  );
  @override
  late final GeneratedColumn<String> shiftId = GeneratedColumn<String>(
    'shift_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shifts (id) ON DELETE CASCADE',
    ),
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
  @override
  List<GeneratedColumn> get $columns => [id, shiftId, startedAt, endedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shift_breaks';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShiftBreakRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('shift_id')) {
      context.handle(
        _shiftIdMeta,
        shiftId.isAcceptableOrUnknown(data['shift_id']!, _shiftIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shiftIdMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShiftBreakRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShiftBreakRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      shiftId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}shift_id'],
          )!,
      startedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}started_at'],
          )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
    );
  }

  @override
  $ShiftBreaksTable createAlias(String alias) {
    return $ShiftBreaksTable(attachedDatabase, alias);
  }
}

class ShiftBreakRow extends DataClass implements Insertable<ShiftBreakRow> {
  final int id;
  final String shiftId;
  final DateTime startedAt;
  final DateTime? endedAt;
  const ShiftBreakRow({
    required this.id,
    required this.shiftId,
    required this.startedAt,
    this.endedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['shift_id'] = Variable<String>(shiftId);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    return map;
  }

  ShiftBreaksCompanion toCompanion(bool nullToAbsent) {
    return ShiftBreaksCompanion(
      id: Value(id),
      shiftId: Value(shiftId),
      startedAt: Value(startedAt),
      endedAt:
          endedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(endedAt),
    );
  }

  factory ShiftBreakRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShiftBreakRow(
      id: serializer.fromJson<int>(json['id']),
      shiftId: serializer.fromJson<String>(json['shiftId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'shiftId': serializer.toJson<String>(shiftId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
    };
  }

  ShiftBreakRow copyWith({
    int? id,
    String? shiftId,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
  }) => ShiftBreakRow(
    id: id ?? this.id,
    shiftId: shiftId ?? this.shiftId,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
  );
  ShiftBreakRow copyWithCompanion(ShiftBreaksCompanion data) {
    return ShiftBreakRow(
      id: data.id.present ? data.id.value : this.id,
      shiftId: data.shiftId.present ? data.shiftId.value : this.shiftId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShiftBreakRow(')
          ..write('id: $id, ')
          ..write('shiftId: $shiftId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, shiftId, startedAt, endedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShiftBreakRow &&
          other.id == this.id &&
          other.shiftId == this.shiftId &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt);
}

class ShiftBreaksCompanion extends UpdateCompanion<ShiftBreakRow> {
  final Value<int> id;
  final Value<String> shiftId;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  const ShiftBreaksCompanion({
    this.id = const Value.absent(),
    this.shiftId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
  });
  ShiftBreaksCompanion.insert({
    this.id = const Value.absent(),
    required String shiftId,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
  }) : shiftId = Value(shiftId),
       startedAt = Value(startedAt);
  static Insertable<ShiftBreakRow> custom({
    Expression<int>? id,
    Expression<String>? shiftId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shiftId != null) 'shift_id': shiftId,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
    });
  }

  ShiftBreaksCompanion copyWith({
    Value<int>? id,
    Value<String>? shiftId,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
  }) {
    return ShiftBreaksCompanion(
      id: id ?? this.id,
      shiftId: shiftId ?? this.shiftId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (shiftId.present) {
      map['shift_id'] = Variable<String>(shiftId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShiftBreaksCompanion(')
          ..write('id: $id, ')
          ..write('shiftId: $shiftId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$PosDatabase extends GeneratedDatabase {
  _$PosDatabase(QueryExecutor e) : super(e);
  $PosDatabaseManager get managers => $PosDatabaseManager(this);
  late final $OrdersTable orders = $OrdersTable(this);
  late final $OrderLinesTable orderLines = $OrderLinesTable(this);
  late final $LineModifiersTable lineModifiers = $LineModifiersTable(this);
  late final $PaymentsTable payments = $PaymentsTable(this);
  late final $PaymentPhotosTable paymentPhotos = $PaymentPhotosTable(this);
  late final $ReceiptNumbersTable receiptNumbers = $ReceiptNumbersTable(this);
  late final $StaffMembersTable staffMembers = $StaffMembersTable(this);
  late final $OrderDiscountsTable orderDiscounts = $OrderDiscountsTable(this);
  late final $DiscountHoldersTable discountHolders = $DiscountHoldersTable(
    this,
  );
  late final $AuditLogTable auditLog = $AuditLogTable(this);
  late final $CafeTablesTable cafeTables = $CafeTablesTable(this);
  late final $TableSessionsTable tableSessions = $TableSessionsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $MenuDocumentsTable menuDocuments = $MenuDocumentsTable(this);
  late final $PaymentQrsTable paymentQrs = $PaymentQrsTable(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  late final $CashMovementsTable cashMovements = $CashMovementsTable(this);
  late final $RefundsTable refunds = $RefundsTable(this);
  late final $BusinessDaysTable businessDays = $BusinessDaysTable(this);
  late final $AppStateTable appState = $AppStateTable(this);
  late final $SuppliersTable suppliers = $SuppliersTable(this);
  late final $IngredientsTable ingredients = $IngredientsTable(this);
  late final $RecipeLinesTable recipeLines = $RecipeLinesTable(this);
  late final $AddOnPartsTable addOnParts = $AddOnPartsTable(this);
  late final $StockMovementsTable stockMovements = $StockMovementsTable(this);
  late final $DeliveriesTable deliveries = $DeliveriesTable(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $StampsTable stamps = $StampsTable(this);
  late final $HeldAccountsTable heldAccounts = $HeldAccountsTable(this);
  late final $HeldMovesTable heldMoves = $HeldMovesTable(this);
  late final $CakesTable cakes = $CakesTable(this);
  late final $ShelfItemsTable shelfItems = $ShelfItemsTable(this);
  late final $BookLoansTable bookLoans = $BookLoansTable(this);
  late final $ShiftsTable shifts = $ShiftsTable(this);
  late final $ShiftBreaksTable shiftBreaks = $ShiftBreaksTable(this);
  late final Index ordersByDate = Index(
    'orders_by_date',
    'CREATE INDEX orders_by_date ON orders (business_date, number)',
  );
  late final Index ordersByTime = Index(
    'orders_by_time',
    'CREATE INDEX orders_by_time ON orders (created_at)',
  );
  late final Index ordersByTable = Index(
    'orders_by_table',
    'CREATE INDEX orders_by_table ON orders (table_id)',
  );
  late final Index ordersPayLater = Index(
    'orders_pay_later',
    'CREATE INDEX orders_pay_later ON orders (pay_later)',
  );
  late final Index ordersByCustomer = Index(
    'orders_by_customer',
    'CREATE INDEX orders_by_customer ON orders (customer_id)',
  );
  late final Index linesByOrder = Index(
    'lines_by_order',
    'CREATE INDEX lines_by_order ON order_lines (order_id)',
  );
  late final Index linesByItem = Index(
    'lines_by_item',
    'CREATE INDEX lines_by_item ON order_lines (item_id)',
  );
  late final Index modifiersByLine = Index(
    'modifiers_by_line',
    'CREATE INDEX modifiers_by_line ON line_modifiers (line_id)',
  );
  late final Index paymentsByOrder = Index(
    'payments_by_order',
    'CREATE INDEX payments_by_order ON payments (order_id)',
  );
  late final Index paymentsByMethod = Index(
    'payments_by_method',
    'CREATE INDEX payments_by_method ON payments (method_id)',
  );
  late final Index paymentsByTime = Index(
    'payments_by_time',
    'CREATE INDEX payments_by_time ON payments (JULIANDAY(at))',
  );
  late final Index photosByPayment = Index(
    'photos_by_payment',
    'CREATE INDEX photos_by_payment ON payment_photos (payment_id)',
  );
  late final Index receiptsByNumber = Index(
    'receipts_by_number',
    'CREATE INDEX receipts_by_number ON receipt_numbers (number)',
  );
  late final Index receiptsByTime = Index(
    'receipts_by_time',
    'CREATE INDEX receipts_by_time ON receipt_numbers (recorded_at)',
  );
  late final Index holdersByOrder = Index(
    'holders_by_order',
    'CREATE INDEX holders_by_order ON discount_holders (order_id)',
  );
  late final Index logByTime = Index(
    'log_by_time',
    'CREATE INDEX log_by_time ON audit_log (JULIANDAY(at))',
  );
  late final Index sessionsByTable = Index(
    'sessions_by_table',
    'CREATE INDEX sessions_by_table ON table_sessions (table_id)',
  );
  late final Index expensesByTime = Index(
    'expenses_by_time',
    'CREATE INDEX expenses_by_time ON expenses (JULIANDAY(at))',
  );
  late final Index movementsByTime = Index(
    'movements_by_time',
    'CREATE INDEX movements_by_time ON cash_movements (JULIANDAY(at))',
  );
  late final Index refundsByOrder = Index(
    'refunds_by_order',
    'CREATE INDEX refunds_by_order ON refunds (order_id)',
  );
  late final Index refundsByTime = Index(
    'refunds_by_time',
    'CREATE INDEX refunds_by_time ON refunds (JULIANDAY(at))',
  );
  late final Index stockByDate = Index(
    'stock_by_date',
    'CREATE INDEX stock_by_date ON stock_movements (business_date, kind)',
  );
  late final Index stockByIngredient = Index(
    'stock_by_ingredient',
    'CREATE INDEX stock_by_ingredient ON stock_movements (ingredient_id, at)',
  );
  late final Index stampsByCustomer = Index(
    'stamps_by_customer',
    'CREATE INDEX stamps_by_customer ON stamps (customer_id)',
  );
  late final Index stampsByOrder = Index(
    'stamps_by_order',
    'CREATE INDEX stamps_by_order ON stamps (order_id)',
  );
  late final Index heldByCustomer = Index(
    'held_by_customer',
    'CREATE INDEX held_by_customer ON held_accounts (customer_id)',
  );
  late final Index heldMovesByAccount = Index(
    'held_moves_by_account',
    'CREATE INDEX held_moves_by_account ON held_moves (held_id)',
  );
  late final Index heldMovesByTime = Index(
    'held_moves_by_time',
    'CREATE INDEX held_moves_by_time ON held_moves (JULIANDAY(at))',
  );
  late final Index shiftsByTime = Index(
    'shifts_by_time',
    'CREATE INDEX shifts_by_time ON shifts (JULIANDAY(started_at))',
  );
  late final Index breaksByShift = Index(
    'breaks_by_shift',
    'CREATE INDEX breaks_by_shift ON shift_breaks (shift_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    orders,
    orderLines,
    lineModifiers,
    payments,
    paymentPhotos,
    receiptNumbers,
    staffMembers,
    orderDiscounts,
    discountHolders,
    auditLog,
    cafeTables,
    tableSessions,
    settings,
    menuDocuments,
    paymentQrs,
    expenses,
    cashMovements,
    refunds,
    businessDays,
    appState,
    suppliers,
    ingredients,
    recipeLines,
    addOnParts,
    stockMovements,
    deliveries,
    customers,
    stamps,
    heldAccounts,
    heldMoves,
    cakes,
    shelfItems,
    bookLoans,
    shifts,
    shiftBreaks,
    ordersByDate,
    ordersByTime,
    ordersByTable,
    ordersPayLater,
    ordersByCustomer,
    linesByOrder,
    linesByItem,
    modifiersByLine,
    paymentsByOrder,
    paymentsByMethod,
    paymentsByTime,
    photosByPayment,
    receiptsByNumber,
    receiptsByTime,
    holdersByOrder,
    logByTime,
    sessionsByTable,
    expensesByTime,
    movementsByTime,
    refundsByOrder,
    refundsByTime,
    stockByDate,
    stockByIngredient,
    stampsByCustomer,
    stampsByOrder,
    heldByCustomer,
    heldMovesByAccount,
    heldMovesByTime,
    shiftsByTime,
    breaksByShift,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'orders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('order_lines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'order_lines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('line_modifiers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'payments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('payment_photos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'orders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('receipt_numbers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'orders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('order_discounts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'orders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('discount_holders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'shifts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('shift_breaks', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$OrdersTableCreateCompanionBuilder =
    OrdersCompanion Function({
      required String id,
      required int number,
      required String businessDate,
      required DateTime createdAt,
      Value<String?> customerName,
      Value<String?> customerId,
      Value<String?> payLater,
      Value<String?> voidReason,
      Value<String?> staffId,
      Value<String> prepStage,
      Value<DateTime?> prepAt,
      Value<String> orderType,
      Value<String?> channel,
      Value<String?> tableId,
      Value<String> vatStatus,
      Value<int> gross,
      Value<int> total,
      Value<int> vat,
      Value<int> rowid,
    });
typedef $$OrdersTableUpdateCompanionBuilder =
    OrdersCompanion Function({
      Value<String> id,
      Value<int> number,
      Value<String> businessDate,
      Value<DateTime> createdAt,
      Value<String?> customerName,
      Value<String?> customerId,
      Value<String?> payLater,
      Value<String?> voidReason,
      Value<String?> staffId,
      Value<String> prepStage,
      Value<DateTime?> prepAt,
      Value<String> orderType,
      Value<String?> channel,
      Value<String?> tableId,
      Value<String> vatStatus,
      Value<int> gross,
      Value<int> total,
      Value<int> vat,
      Value<int> rowid,
    });

final class $$OrdersTableReferences
    extends BaseReferences<_$PosDatabase, $OrdersTable, OrderRow> {
  $$OrdersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$OrderLinesTable, List<OrderLineRow>>
  _orderLinesRefsTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.orderLines,
    aliasName: 'orders__id__order_lines__order_id',
  );

  $$OrderLinesTableProcessedTableManager get orderLinesRefs {
    final manager = $$OrderLinesTableTableManager(
      $_db,
      $_db.orderLines,
    ).filter((f) => f.orderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_orderLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PaymentsTable, List<PaymentRow>>
  _paymentsRefsTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.payments,
    aliasName: 'orders__id__payments__order_id',
  );

  $$PaymentsTableProcessedTableManager get paymentsRefs {
    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.orderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReceiptNumbersTable, List<ReceiptNumberRow>>
  _receiptNumbersRefsTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.receiptNumbers,
    aliasName: 'orders__id__receipt_numbers__order_id',
  );

  $$ReceiptNumbersTableProcessedTableManager get receiptNumbersRefs {
    final manager = $$ReceiptNumbersTableTableManager(
      $_db,
      $_db.receiptNumbers,
    ).filter((f) => f.orderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_receiptNumbersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OrderDiscountsTable, List<OrderDiscountRow>>
  _orderDiscountsRefsTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.orderDiscounts,
    aliasName: 'orders__id__order_discounts__order_id',
  );

  $$OrderDiscountsTableProcessedTableManager get orderDiscountsRefs {
    final manager = $$OrderDiscountsTableTableManager(
      $_db,
      $_db.orderDiscounts,
    ).filter((f) => f.orderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_orderDiscountsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DiscountHoldersTable, List<DiscountHolderRow>>
  _discountHoldersRefsTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.discountHolders,
    aliasName: 'orders__id__discount_holders__order_id',
  );

  $$DiscountHoldersTableProcessedTableManager get discountHoldersRefs {
    final manager = $$DiscountHoldersTableTableManager(
      $_db,
      $_db.discountHolders,
    ).filter((f) => f.orderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _discountHoldersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RefundsTable, List<RefundRow>> _refundsRefsTable(
    _$PosDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.refunds,
    aliasName: 'orders__id__refunds__order_id',
  );

  $$RefundsTableProcessedTableManager get refundsRefs {
    final manager = $$RefundsTableTableManager(
      $_db,
      $_db.refunds,
    ).filter((f) => f.orderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_refundsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OrdersTableFilterComposer
    extends Composer<_$PosDatabase, $OrdersTable> {
  $$OrdersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payLater => $composableBuilder(
    column: $table.payLater,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voidReason => $composableBuilder(
    column: $table.voidReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prepStage => $composableBuilder(
    column: $table.prepStage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get prepAt => $composableBuilder(
    column: $table.prepAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderType => $composableBuilder(
    column: $table.orderType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tableId => $composableBuilder(
    column: $table.tableId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vatStatus => $composableBuilder(
    column: $table.vatStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gross => $composableBuilder(
    column: $table.gross,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get vat => $composableBuilder(
    column: $table.vat,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> orderLinesRefs(
    Expression<bool> Function($$OrderLinesTableFilterComposer f) f,
  ) {
    final $$OrderLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.orderLines,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrderLinesTableFilterComposer(
            $db: $db,
            $table: $db.orderLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> paymentsRefs(
    Expression<bool> Function($$PaymentsTableFilterComposer f) f,
  ) {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> receiptNumbersRefs(
    Expression<bool> Function($$ReceiptNumbersTableFilterComposer f) f,
  ) {
    final $$ReceiptNumbersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.receiptNumbers,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptNumbersTableFilterComposer(
            $db: $db,
            $table: $db.receiptNumbers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> orderDiscountsRefs(
    Expression<bool> Function($$OrderDiscountsTableFilterComposer f) f,
  ) {
    final $$OrderDiscountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.orderDiscounts,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrderDiscountsTableFilterComposer(
            $db: $db,
            $table: $db.orderDiscounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> discountHoldersRefs(
    Expression<bool> Function($$DiscountHoldersTableFilterComposer f) f,
  ) {
    final $$DiscountHoldersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.discountHolders,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DiscountHoldersTableFilterComposer(
            $db: $db,
            $table: $db.discountHolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> refundsRefs(
    Expression<bool> Function($$RefundsTableFilterComposer f) f,
  ) {
    final $$RefundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.refunds,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RefundsTableFilterComposer(
            $db: $db,
            $table: $db.refunds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OrdersTableOrderingComposer
    extends Composer<_$PosDatabase, $OrdersTable> {
  $$OrdersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payLater => $composableBuilder(
    column: $table.payLater,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voidReason => $composableBuilder(
    column: $table.voidReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prepStage => $composableBuilder(
    column: $table.prepStage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get prepAt => $composableBuilder(
    column: $table.prepAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderType => $composableBuilder(
    column: $table.orderType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tableId => $composableBuilder(
    column: $table.tableId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vatStatus => $composableBuilder(
    column: $table.vatStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gross => $composableBuilder(
    column: $table.gross,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get vat => $composableBuilder(
    column: $table.vat,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrdersTableAnnotationComposer
    extends Composer<_$PosDatabase, $OrdersTable> {
  $$OrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payLater =>
      $composableBuilder(column: $table.payLater, builder: (column) => column);

  GeneratedColumn<String> get voidReason => $composableBuilder(
    column: $table.voidReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get staffId =>
      $composableBuilder(column: $table.staffId, builder: (column) => column);

  GeneratedColumn<String> get prepStage =>
      $composableBuilder(column: $table.prepStage, builder: (column) => column);

  GeneratedColumn<DateTime> get prepAt =>
      $composableBuilder(column: $table.prepAt, builder: (column) => column);

  GeneratedColumn<String> get orderType =>
      $composableBuilder(column: $table.orderType, builder: (column) => column);

  GeneratedColumn<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<String> get tableId =>
      $composableBuilder(column: $table.tableId, builder: (column) => column);

  GeneratedColumn<String> get vatStatus =>
      $composableBuilder(column: $table.vatStatus, builder: (column) => column);

  GeneratedColumn<int> get gross =>
      $composableBuilder(column: $table.gross, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<int> get vat =>
      $composableBuilder(column: $table.vat, builder: (column) => column);

  Expression<T> orderLinesRefs<T extends Object>(
    Expression<T> Function($$OrderLinesTableAnnotationComposer a) f,
  ) {
    final $$OrderLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.orderLines,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrderLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.orderLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> paymentsRefs<T extends Object>(
    Expression<T> Function($$PaymentsTableAnnotationComposer a) f,
  ) {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> receiptNumbersRefs<T extends Object>(
    Expression<T> Function($$ReceiptNumbersTableAnnotationComposer a) f,
  ) {
    final $$ReceiptNumbersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.receiptNumbers,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptNumbersTableAnnotationComposer(
            $db: $db,
            $table: $db.receiptNumbers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> orderDiscountsRefs<T extends Object>(
    Expression<T> Function($$OrderDiscountsTableAnnotationComposer a) f,
  ) {
    final $$OrderDiscountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.orderDiscounts,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrderDiscountsTableAnnotationComposer(
            $db: $db,
            $table: $db.orderDiscounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> discountHoldersRefs<T extends Object>(
    Expression<T> Function($$DiscountHoldersTableAnnotationComposer a) f,
  ) {
    final $$DiscountHoldersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.discountHolders,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DiscountHoldersTableAnnotationComposer(
            $db: $db,
            $table: $db.discountHolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> refundsRefs<T extends Object>(
    Expression<T> Function($$RefundsTableAnnotationComposer a) f,
  ) {
    final $$RefundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.refunds,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RefundsTableAnnotationComposer(
            $db: $db,
            $table: $db.refunds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OrdersTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $OrdersTable,
          OrderRow,
          $$OrdersTableFilterComposer,
          $$OrdersTableOrderingComposer,
          $$OrdersTableAnnotationComposer,
          $$OrdersTableCreateCompanionBuilder,
          $$OrdersTableUpdateCompanionBuilder,
          (OrderRow, $$OrdersTableReferences),
          OrderRow,
          PrefetchHooks Function({
            bool orderLinesRefs,
            bool paymentsRefs,
            bool receiptNumbersRefs,
            bool orderDiscountsRefs,
            bool discountHoldersRefs,
            bool refundsRefs,
          })
        > {
  $$OrdersTableTableManager(_$PosDatabase db, $OrdersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$OrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$OrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$OrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> businessDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> customerName = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String?> payLater = const Value.absent(),
                Value<String?> voidReason = const Value.absent(),
                Value<String?> staffId = const Value.absent(),
                Value<String> prepStage = const Value.absent(),
                Value<DateTime?> prepAt = const Value.absent(),
                Value<String> orderType = const Value.absent(),
                Value<String?> channel = const Value.absent(),
                Value<String?> tableId = const Value.absent(),
                Value<String> vatStatus = const Value.absent(),
                Value<int> gross = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> vat = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrdersCompanion(
                id: id,
                number: number,
                businessDate: businessDate,
                createdAt: createdAt,
                customerName: customerName,
                customerId: customerId,
                payLater: payLater,
                voidReason: voidReason,
                staffId: staffId,
                prepStage: prepStage,
                prepAt: prepAt,
                orderType: orderType,
                channel: channel,
                tableId: tableId,
                vatStatus: vatStatus,
                gross: gross,
                total: total,
                vat: vat,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int number,
                required String businessDate,
                required DateTime createdAt,
                Value<String?> customerName = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String?> payLater = const Value.absent(),
                Value<String?> voidReason = const Value.absent(),
                Value<String?> staffId = const Value.absent(),
                Value<String> prepStage = const Value.absent(),
                Value<DateTime?> prepAt = const Value.absent(),
                Value<String> orderType = const Value.absent(),
                Value<String?> channel = const Value.absent(),
                Value<String?> tableId = const Value.absent(),
                Value<String> vatStatus = const Value.absent(),
                Value<int> gross = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> vat = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrdersCompanion.insert(
                id: id,
                number: number,
                businessDate: businessDate,
                createdAt: createdAt,
                customerName: customerName,
                customerId: customerId,
                payLater: payLater,
                voidReason: voidReason,
                staffId: staffId,
                prepStage: prepStage,
                prepAt: prepAt,
                orderType: orderType,
                channel: channel,
                tableId: tableId,
                vatStatus: vatStatus,
                gross: gross,
                total: total,
                vat: vat,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$OrdersTable, OrderRow>(table),
                          $$OrdersTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            orderLinesRefs = false,
            paymentsRefs = false,
            receiptNumbersRefs = false,
            orderDiscountsRefs = false,
            discountHoldersRefs = false,
            refundsRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (orderLinesRefs) db.orderLines,
                if (paymentsRefs) db.payments,
                if (receiptNumbersRefs) db.receiptNumbers,
                if (orderDiscountsRefs) db.orderDiscounts,
                if (discountHoldersRefs) db.discountHolders,
                if (refundsRefs) db.refunds,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (orderLinesRefs)
                    await $_getPrefetchedDataByColumns<
                      OrderRow,
                      $OrdersTable,
                      OrderLineRow,
                      $OrderLinesTable
                    >(
                      currentTable: table,
                      referencedTable: $$OrdersTableReferences
                          ._orderLinesRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$OrdersTableReferences(
                                db,
                                table,
                                p0,
                              ).orderLinesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'order_id',
                      typedResults: items,
                    ),
                  if (paymentsRefs)
                    await $_getPrefetchedDataByColumns<
                      OrderRow,
                      $OrdersTable,
                      PaymentRow,
                      $PaymentsTable
                    >(
                      currentTable: table,
                      referencedTable: $$OrdersTableReferences
                          ._paymentsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$OrdersTableReferences(
                                db,
                                table,
                                p0,
                              ).paymentsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'order_id',
                      typedResults: items,
                    ),
                  if (receiptNumbersRefs)
                    await $_getPrefetchedDataByColumns<
                      OrderRow,
                      $OrdersTable,
                      ReceiptNumberRow,
                      $ReceiptNumbersTable
                    >(
                      currentTable: table,
                      referencedTable: $$OrdersTableReferences
                          ._receiptNumbersRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$OrdersTableReferences(
                                db,
                                table,
                                p0,
                              ).receiptNumbersRefs,
                      currentColumn: 'id',
                      referencedColumn: 'order_id',
                      typedResults: items,
                    ),
                  if (orderDiscountsRefs)
                    await $_getPrefetchedDataByColumns<
                      OrderRow,
                      $OrdersTable,
                      OrderDiscountRow,
                      $OrderDiscountsTable
                    >(
                      currentTable: table,
                      referencedTable: $$OrdersTableReferences
                          ._orderDiscountsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$OrdersTableReferences(
                                db,
                                table,
                                p0,
                              ).orderDiscountsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'order_id',
                      typedResults: items,
                    ),
                  if (discountHoldersRefs)
                    await $_getPrefetchedDataByColumns<
                      OrderRow,
                      $OrdersTable,
                      DiscountHolderRow,
                      $DiscountHoldersTable
                    >(
                      currentTable: table,
                      referencedTable: $$OrdersTableReferences
                          ._discountHoldersRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$OrdersTableReferences(
                                db,
                                table,
                                p0,
                              ).discountHoldersRefs,
                      currentColumn: 'id',
                      referencedColumn: 'order_id',
                      typedResults: items,
                    ),
                  if (refundsRefs)
                    await $_getPrefetchedDataByColumns<
                      OrderRow,
                      $OrdersTable,
                      RefundRow,
                      $RefundsTable
                    >(
                      currentTable: table,
                      referencedTable: $$OrdersTableReferences
                          ._refundsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$OrdersTableReferences(
                                db,
                                table,
                                p0,
                              ).refundsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'order_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$OrdersTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $OrdersTable,
      OrderRow,
      $$OrdersTableFilterComposer,
      $$OrdersTableOrderingComposer,
      $$OrdersTableAnnotationComposer,
      $$OrdersTableCreateCompanionBuilder,
      $$OrdersTableUpdateCompanionBuilder,
      (OrderRow, $$OrdersTableReferences),
      OrderRow,
      PrefetchHooks Function({
        bool orderLinesRefs,
        bool paymentsRefs,
        bool receiptNumbersRefs,
        bool orderDiscountsRefs,
        bool discountHoldersRefs,
        bool refundsRefs,
      })
    >;
typedef $$OrderLinesTableCreateCompanionBuilder =
    OrderLinesCompanion Function({
      Value<int> id,
      required String orderId,
      required int position,
      required String itemId,
      required String itemName,
      required String categoryId,
      required String station,
      required String variantId,
      required String variantName,
      required int variantPrice,
      required int quantity,
      Value<int> net,
      Value<String?> used,
      Value<int?> cost,
      Value<String?> note,
    });
typedef $$OrderLinesTableUpdateCompanionBuilder =
    OrderLinesCompanion Function({
      Value<int> id,
      Value<String> orderId,
      Value<int> position,
      Value<String> itemId,
      Value<String> itemName,
      Value<String> categoryId,
      Value<String> station,
      Value<String> variantId,
      Value<String> variantName,
      Value<int> variantPrice,
      Value<int> quantity,
      Value<int> net,
      Value<String?> used,
      Value<int?> cost,
      Value<String?> note,
    });

final class $$OrderLinesTableReferences
    extends BaseReferences<_$PosDatabase, $OrderLinesTable, OrderLineRow> {
  $$OrderLinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OrdersTable _orderIdTable(_$PosDatabase db) =>
      db.orders.createAlias('order_lines__order_id__orders__id');

  $$OrdersTableProcessedTableManager get orderId {
    final $_column = $_itemColumn<String>('order_id')!;

    final manager = $$OrdersTableTableManager(
      $_db,
      $_db.orders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_orderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LineModifiersTable, List<LineModifierRow>>
  _lineModifiersRefsTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.lineModifiers,
    aliasName: 'order_lines__id__line_modifiers__line_id',
  );

  $$LineModifiersTableProcessedTableManager get lineModifiersRefs {
    final manager = $$LineModifiersTableTableManager(
      $_db,
      $_db.lineModifiers,
    ).filter((f) => f.lineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_lineModifiersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OrderLinesTableFilterComposer
    extends Composer<_$PosDatabase, $OrderLinesTable> {
  $$OrderLinesTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemName => $composableBuilder(
    column: $table.itemName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get station => $composableBuilder(
    column: $table.station,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantName => $composableBuilder(
    column: $table.variantName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get variantPrice => $composableBuilder(
    column: $table.variantPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get net => $composableBuilder(
    column: $table.net,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get used => $composableBuilder(
    column: $table.used,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$OrdersTableFilterComposer get orderId {
    final $$OrdersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableFilterComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> lineModifiersRefs(
    Expression<bool> Function($$LineModifiersTableFilterComposer f) f,
  ) {
    final $$LineModifiersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lineModifiers,
      getReferencedColumn: (t) => t.lineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LineModifiersTableFilterComposer(
            $db: $db,
            $table: $db.lineModifiers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OrderLinesTableOrderingComposer
    extends Composer<_$PosDatabase, $OrderLinesTable> {
  $$OrderLinesTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemName => $composableBuilder(
    column: $table.itemName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get station => $composableBuilder(
    column: $table.station,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantName => $composableBuilder(
    column: $table.variantName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get variantPrice => $composableBuilder(
    column: $table.variantPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get net => $composableBuilder(
    column: $table.net,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get used => $composableBuilder(
    column: $table.used,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$OrdersTableOrderingComposer get orderId {
    final $$OrdersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableOrderingComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OrderLinesTableAnnotationComposer
    extends Composer<_$PosDatabase, $OrderLinesTable> {
  $$OrderLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get itemName =>
      $composableBuilder(column: $table.itemName, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get station =>
      $composableBuilder(column: $table.station, builder: (column) => column);

  GeneratedColumn<String> get variantId =>
      $composableBuilder(column: $table.variantId, builder: (column) => column);

  GeneratedColumn<String> get variantName => $composableBuilder(
    column: $table.variantName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get variantPrice => $composableBuilder(
    column: $table.variantPrice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get net =>
      $composableBuilder(column: $table.net, builder: (column) => column);

  GeneratedColumn<String> get used =>
      $composableBuilder(column: $table.used, builder: (column) => column);

  GeneratedColumn<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$OrdersTableAnnotationComposer get orderId {
    final $$OrdersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableAnnotationComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> lineModifiersRefs<T extends Object>(
    Expression<T> Function($$LineModifiersTableAnnotationComposer a) f,
  ) {
    final $$LineModifiersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lineModifiers,
      getReferencedColumn: (t) => t.lineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LineModifiersTableAnnotationComposer(
            $db: $db,
            $table: $db.lineModifiers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OrderLinesTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $OrderLinesTable,
          OrderLineRow,
          $$OrderLinesTableFilterComposer,
          $$OrderLinesTableOrderingComposer,
          $$OrderLinesTableAnnotationComposer,
          $$OrderLinesTableCreateCompanionBuilder,
          $$OrderLinesTableUpdateCompanionBuilder,
          (OrderLineRow, $$OrderLinesTableReferences),
          OrderLineRow,
          PrefetchHooks Function({bool orderId, bool lineModifiersRefs})
        > {
  $$OrderLinesTableTableManager(_$PosDatabase db, $OrderLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$OrderLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$OrderLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$OrderLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> itemName = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> station = const Value.absent(),
                Value<String> variantId = const Value.absent(),
                Value<String> variantName = const Value.absent(),
                Value<int> variantPrice = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<int> net = const Value.absent(),
                Value<String?> used = const Value.absent(),
                Value<int?> cost = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => OrderLinesCompanion(
                id: id,
                orderId: orderId,
                position: position,
                itemId: itemId,
                itemName: itemName,
                categoryId: categoryId,
                station: station,
                variantId: variantId,
                variantName: variantName,
                variantPrice: variantPrice,
                quantity: quantity,
                net: net,
                used: used,
                cost: cost,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String orderId,
                required int position,
                required String itemId,
                required String itemName,
                required String categoryId,
                required String station,
                required String variantId,
                required String variantName,
                required int variantPrice,
                required int quantity,
                Value<int> net = const Value.absent(),
                Value<String?> used = const Value.absent(),
                Value<int?> cost = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => OrderLinesCompanion.insert(
                id: id,
                orderId: orderId,
                position: position,
                itemId: itemId,
                itemName: itemName,
                categoryId: categoryId,
                station: station,
                variantId: variantId,
                variantName: variantName,
                variantPrice: variantPrice,
                quantity: quantity,
                net: net,
                used: used,
                cost: cost,
                note: note,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$OrderLinesTable, OrderLineRow>(table),
                          $$OrderLinesTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            orderId = false,
            lineModifiersRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (lineModifiersRefs) db.lineModifiers,
              ],
              addJoins: <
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
                if (orderId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.orderId,
                            referencedTable: $$OrderLinesTableReferences
                                ._orderIdTable(db),
                            referencedColumn:
                                $$OrderLinesTableReferences
                                    ._orderIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (lineModifiersRefs)
                    await $_getPrefetchedDataByColumns<
                      OrderLineRow,
                      $OrderLinesTable,
                      LineModifierRow,
                      $LineModifiersTable
                    >(
                      currentTable: table,
                      referencedTable: $$OrderLinesTableReferences
                          ._lineModifiersRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$OrderLinesTableReferences(
                                db,
                                table,
                                p0,
                              ).lineModifiersRefs,
                      currentColumn: 'id',
                      referencedColumn: 'line_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$OrderLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $OrderLinesTable,
      OrderLineRow,
      $$OrderLinesTableFilterComposer,
      $$OrderLinesTableOrderingComposer,
      $$OrderLinesTableAnnotationComposer,
      $$OrderLinesTableCreateCompanionBuilder,
      $$OrderLinesTableUpdateCompanionBuilder,
      (OrderLineRow, $$OrderLinesTableReferences),
      OrderLineRow,
      PrefetchHooks Function({bool orderId, bool lineModifiersRefs})
    >;
typedef $$LineModifiersTableCreateCompanionBuilder =
    LineModifiersCompanion Function({
      Value<int> id,
      required int lineId,
      required int position,
      required String modifierId,
      required String name,
      required int price,
    });
typedef $$LineModifiersTableUpdateCompanionBuilder =
    LineModifiersCompanion Function({
      Value<int> id,
      Value<int> lineId,
      Value<int> position,
      Value<String> modifierId,
      Value<String> name,
      Value<int> price,
    });

final class $$LineModifiersTableReferences
    extends
        BaseReferences<_$PosDatabase, $LineModifiersTable, LineModifierRow> {
  $$LineModifiersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $OrderLinesTable _lineIdTable(_$PosDatabase db) =>
      db.orderLines.createAlias('line_modifiers__line_id__order_lines__id');

  $$OrderLinesTableProcessedTableManager get lineId {
    final $_column = $_itemColumn<int>('line_id')!;

    final manager = $$OrderLinesTableTableManager(
      $_db,
      $_db.orderLines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LineModifiersTableFilterComposer
    extends Composer<_$PosDatabase, $LineModifiersTable> {
  $$LineModifiersTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifierId => $composableBuilder(
    column: $table.modifierId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  $$OrderLinesTableFilterComposer get lineId {
    final $$OrderLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lineId,
      referencedTable: $db.orderLines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrderLinesTableFilterComposer(
            $db: $db,
            $table: $db.orderLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LineModifiersTableOrderingComposer
    extends Composer<_$PosDatabase, $LineModifiersTable> {
  $$LineModifiersTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifierId => $composableBuilder(
    column: $table.modifierId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  $$OrderLinesTableOrderingComposer get lineId {
    final $$OrderLinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lineId,
      referencedTable: $db.orderLines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrderLinesTableOrderingComposer(
            $db: $db,
            $table: $db.orderLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LineModifiersTableAnnotationComposer
    extends Composer<_$PosDatabase, $LineModifiersTable> {
  $$LineModifiersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get modifierId => $composableBuilder(
    column: $table.modifierId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  $$OrderLinesTableAnnotationComposer get lineId {
    final $$OrderLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lineId,
      referencedTable: $db.orderLines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrderLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.orderLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LineModifiersTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $LineModifiersTable,
          LineModifierRow,
          $$LineModifiersTableFilterComposer,
          $$LineModifiersTableOrderingComposer,
          $$LineModifiersTableAnnotationComposer,
          $$LineModifiersTableCreateCompanionBuilder,
          $$LineModifiersTableUpdateCompanionBuilder,
          (LineModifierRow, $$LineModifiersTableReferences),
          LineModifierRow,
          PrefetchHooks Function({bool lineId})
        > {
  $$LineModifiersTableTableManager(_$PosDatabase db, $LineModifiersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$LineModifiersTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$LineModifiersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$LineModifiersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lineId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> modifierId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> price = const Value.absent(),
              }) => LineModifiersCompanion(
                id: id,
                lineId: lineId,
                position: position,
                modifierId: modifierId,
                name: name,
                price: price,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int lineId,
                required int position,
                required String modifierId,
                required String name,
                required int price,
              }) => LineModifiersCompanion.insert(
                id: id,
                lineId: lineId,
                position: position,
                modifierId: modifierId,
                name: name,
                price: price,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$LineModifiersTable, LineModifierRow>(
                            table,
                          ),
                          $$LineModifiersTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({lineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (lineId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.lineId,
                            referencedTable: $$LineModifiersTableReferences
                                ._lineIdTable(db),
                            referencedColumn:
                                $$LineModifiersTableReferences
                                    ._lineIdTable(db)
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

typedef $$LineModifiersTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $LineModifiersTable,
      LineModifierRow,
      $$LineModifiersTableFilterComposer,
      $$LineModifiersTableOrderingComposer,
      $$LineModifiersTableAnnotationComposer,
      $$LineModifiersTableCreateCompanionBuilder,
      $$LineModifiersTableUpdateCompanionBuilder,
      (LineModifierRow, $$LineModifiersTableReferences),
      LineModifierRow,
      PrefetchHooks Function({bool lineId})
    >;
typedef $$PaymentsTableCreateCompanionBuilder =
    PaymentsCompanion Function({
      required String id,
      required String orderId,
      required String methodId,
      required String methodName,
      required String methodKind,
      Value<int> feeBasisPoints,
      required int amount,
      required int tendered,
      required DateTime at,
      Value<String?> reference,
      Value<String?> staffId,
      Value<bool> verified,
      Value<int> rowid,
    });
typedef $$PaymentsTableUpdateCompanionBuilder =
    PaymentsCompanion Function({
      Value<String> id,
      Value<String> orderId,
      Value<String> methodId,
      Value<String> methodName,
      Value<String> methodKind,
      Value<int> feeBasisPoints,
      Value<int> amount,
      Value<int> tendered,
      Value<DateTime> at,
      Value<String?> reference,
      Value<String?> staffId,
      Value<bool> verified,
      Value<int> rowid,
    });

final class $$PaymentsTableReferences
    extends BaseReferences<_$PosDatabase, $PaymentsTable, PaymentRow> {
  $$PaymentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OrdersTable _orderIdTable(_$PosDatabase db) =>
      db.orders.createAlias('payments__order_id__orders__id');

  $$OrdersTableProcessedTableManager get orderId {
    final $_column = $_itemColumn<String>('order_id')!;

    final manager = $$OrdersTableTableManager(
      $_db,
      $_db.orders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_orderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PaymentPhotosTable, List<PaymentPhotoRow>>
  _paymentPhotosRefsTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.paymentPhotos,
    aliasName: 'payments__id__payment_photos__payment_id',
  );

  $$PaymentPhotosTableProcessedTableManager get paymentPhotosRefs {
    final manager = $$PaymentPhotosTableTableManager(
      $_db,
      $_db.paymentPhotos,
    ).filter((f) => f.paymentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentPhotosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PaymentsTableFilterComposer
    extends Composer<_$PosDatabase, $PaymentsTable> {
  $$PaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get methodId => $composableBuilder(
    column: $table.methodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get methodName => $composableBuilder(
    column: $table.methodName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get methodKind => $composableBuilder(
    column: $table.methodKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feeBasisPoints => $composableBuilder(
    column: $table.feeBasisPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tendered => $composableBuilder(
    column: $table.tendered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnFilters(column),
  );

  $$OrdersTableFilterComposer get orderId {
    final $$OrdersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableFilterComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> paymentPhotosRefs(
    Expression<bool> Function($$PaymentPhotosTableFilterComposer f) f,
  ) {
    final $$PaymentPhotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paymentPhotos,
      getReferencedColumn: (t) => t.paymentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentPhotosTableFilterComposer(
            $db: $db,
            $table: $db.paymentPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PaymentsTableOrderingComposer
    extends Composer<_$PosDatabase, $PaymentsTable> {
  $$PaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get methodId => $composableBuilder(
    column: $table.methodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get methodName => $composableBuilder(
    column: $table.methodName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get methodKind => $composableBuilder(
    column: $table.methodKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feeBasisPoints => $composableBuilder(
    column: $table.feeBasisPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tendered => $composableBuilder(
    column: $table.tendered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnOrderings(column),
  );

  $$OrdersTableOrderingComposer get orderId {
    final $$OrdersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableOrderingComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentsTableAnnotationComposer
    extends Composer<_$PosDatabase, $PaymentsTable> {
  $$PaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get methodId =>
      $composableBuilder(column: $table.methodId, builder: (column) => column);

  GeneratedColumn<String> get methodName => $composableBuilder(
    column: $table.methodName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get methodKind => $composableBuilder(
    column: $table.methodKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get feeBasisPoints => $composableBuilder(
    column: $table.feeBasisPoints,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get tendered =>
      $composableBuilder(column: $table.tendered, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get staffId =>
      $composableBuilder(column: $table.staffId, builder: (column) => column);

  GeneratedColumn<bool> get verified =>
      $composableBuilder(column: $table.verified, builder: (column) => column);

  $$OrdersTableAnnotationComposer get orderId {
    final $$OrdersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableAnnotationComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> paymentPhotosRefs<T extends Object>(
    Expression<T> Function($$PaymentPhotosTableAnnotationComposer a) f,
  ) {
    final $$PaymentPhotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paymentPhotos,
      getReferencedColumn: (t) => t.paymentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentPhotosTableAnnotationComposer(
            $db: $db,
            $table: $db.paymentPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PaymentsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $PaymentsTable,
          PaymentRow,
          $$PaymentsTableFilterComposer,
          $$PaymentsTableOrderingComposer,
          $$PaymentsTableAnnotationComposer,
          $$PaymentsTableCreateCompanionBuilder,
          $$PaymentsTableUpdateCompanionBuilder,
          (PaymentRow, $$PaymentsTableReferences),
          PaymentRow,
          PrefetchHooks Function({bool orderId, bool paymentPhotosRefs})
        > {
  $$PaymentsTableTableManager(_$PosDatabase db, $PaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$PaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$PaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$PaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<String> methodId = const Value.absent(),
                Value<String> methodName = const Value.absent(),
                Value<String> methodKind = const Value.absent(),
                Value<int> feeBasisPoints = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> tendered = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String?> staffId = const Value.absent(),
                Value<bool> verified = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaymentsCompanion(
                id: id,
                orderId: orderId,
                methodId: methodId,
                methodName: methodName,
                methodKind: methodKind,
                feeBasisPoints: feeBasisPoints,
                amount: amount,
                tendered: tendered,
                at: at,
                reference: reference,
                staffId: staffId,
                verified: verified,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String orderId,
                required String methodId,
                required String methodName,
                required String methodKind,
                Value<int> feeBasisPoints = const Value.absent(),
                required int amount,
                required int tendered,
                required DateTime at,
                Value<String?> reference = const Value.absent(),
                Value<String?> staffId = const Value.absent(),
                Value<bool> verified = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaymentsCompanion.insert(
                id: id,
                orderId: orderId,
                methodId: methodId,
                methodName: methodName,
                methodKind: methodKind,
                feeBasisPoints: feeBasisPoints,
                amount: amount,
                tendered: tendered,
                at: at,
                reference: reference,
                staffId: staffId,
                verified: verified,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$PaymentsTable, PaymentRow>(table),
                          $$PaymentsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            orderId = false,
            paymentPhotosRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (paymentPhotosRefs) db.paymentPhotos,
              ],
              addJoins: <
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
                if (orderId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.orderId,
                            referencedTable: $$PaymentsTableReferences
                                ._orderIdTable(db),
                            referencedColumn:
                                $$PaymentsTableReferences._orderIdTable(db).id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (paymentPhotosRefs)
                    await $_getPrefetchedDataByColumns<
                      PaymentRow,
                      $PaymentsTable,
                      PaymentPhotoRow,
                      $PaymentPhotosTable
                    >(
                      currentTable: table,
                      referencedTable: $$PaymentsTableReferences
                          ._paymentPhotosRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$PaymentsTableReferences(
                                db,
                                table,
                                p0,
                              ).paymentPhotosRefs,
                      currentColumn: 'id',
                      referencedColumn: 'payment_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $PaymentsTable,
      PaymentRow,
      $$PaymentsTableFilterComposer,
      $$PaymentsTableOrderingComposer,
      $$PaymentsTableAnnotationComposer,
      $$PaymentsTableCreateCompanionBuilder,
      $$PaymentsTableUpdateCompanionBuilder,
      (PaymentRow, $$PaymentsTableReferences),
      PaymentRow,
      PrefetchHooks Function({bool orderId, bool paymentPhotosRefs})
    >;
typedef $$PaymentPhotosTableCreateCompanionBuilder =
    PaymentPhotosCompanion Function({
      Value<int> id,
      required String paymentId,
      required String fileName,
      required DateTime takenAt,
    });
typedef $$PaymentPhotosTableUpdateCompanionBuilder =
    PaymentPhotosCompanion Function({
      Value<int> id,
      Value<String> paymentId,
      Value<String> fileName,
      Value<DateTime> takenAt,
    });

final class $$PaymentPhotosTableReferences
    extends
        BaseReferences<_$PosDatabase, $PaymentPhotosTable, PaymentPhotoRow> {
  $$PaymentPhotosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PaymentsTable _paymentIdTable(_$PosDatabase db) =>
      db.payments.createAlias('payment_photos__payment_id__payments__id');

  $$PaymentsTableProcessedTableManager get paymentId {
    final $_column = $_itemColumn<String>('payment_id')!;

    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_paymentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PaymentPhotosTableFilterComposer
    extends Composer<_$PosDatabase, $PaymentPhotosTable> {
  $$PaymentPhotosTableFilterComposer({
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

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PaymentsTableFilterComposer get paymentId {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentPhotosTableOrderingComposer
    extends Composer<_$PosDatabase, $PaymentPhotosTable> {
  $$PaymentPhotosTableOrderingComposer({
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

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PaymentsTableOrderingComposer get paymentId {
    final $$PaymentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableOrderingComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentPhotosTableAnnotationComposer
    extends Composer<_$PosDatabase, $PaymentPhotosTable> {
  $$PaymentPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  $$PaymentsTableAnnotationComposer get paymentId {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentPhotosTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $PaymentPhotosTable,
          PaymentPhotoRow,
          $$PaymentPhotosTableFilterComposer,
          $$PaymentPhotosTableOrderingComposer,
          $$PaymentPhotosTableAnnotationComposer,
          $$PaymentPhotosTableCreateCompanionBuilder,
          $$PaymentPhotosTableUpdateCompanionBuilder,
          (PaymentPhotoRow, $$PaymentPhotosTableReferences),
          PaymentPhotoRow,
          PrefetchHooks Function({bool paymentId})
        > {
  $$PaymentPhotosTableTableManager(_$PosDatabase db, $PaymentPhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$PaymentPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$PaymentPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$PaymentPhotosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> paymentId = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<DateTime> takenAt = const Value.absent(),
              }) => PaymentPhotosCompanion(
                id: id,
                paymentId: paymentId,
                fileName: fileName,
                takenAt: takenAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String paymentId,
                required String fileName,
                required DateTime takenAt,
              }) => PaymentPhotosCompanion.insert(
                id: id,
                paymentId: paymentId,
                fileName: fileName,
                takenAt: takenAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$PaymentPhotosTable, PaymentPhotoRow>(
                            table,
                          ),
                          $$PaymentPhotosTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({paymentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (paymentId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.paymentId,
                            referencedTable: $$PaymentPhotosTableReferences
                                ._paymentIdTable(db),
                            referencedColumn:
                                $$PaymentPhotosTableReferences
                                    ._paymentIdTable(db)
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

typedef $$PaymentPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $PaymentPhotosTable,
      PaymentPhotoRow,
      $$PaymentPhotosTableFilterComposer,
      $$PaymentPhotosTableOrderingComposer,
      $$PaymentPhotosTableAnnotationComposer,
      $$PaymentPhotosTableCreateCompanionBuilder,
      $$PaymentPhotosTableUpdateCompanionBuilder,
      (PaymentPhotoRow, $$PaymentPhotosTableReferences),
      PaymentPhotoRow,
      PrefetchHooks Function({bool paymentId})
    >;
typedef $$ReceiptNumbersTableCreateCompanionBuilder =
    ReceiptNumbersCompanion Function({
      required String orderId,
      required String number,
      required DateTime recordedAt,
      Value<int> rowid,
    });
typedef $$ReceiptNumbersTableUpdateCompanionBuilder =
    ReceiptNumbersCompanion Function({
      Value<String> orderId,
      Value<String> number,
      Value<DateTime> recordedAt,
      Value<int> rowid,
    });

final class $$ReceiptNumbersTableReferences
    extends
        BaseReferences<_$PosDatabase, $ReceiptNumbersTable, ReceiptNumberRow> {
  $$ReceiptNumbersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $OrdersTable _orderIdTable(_$PosDatabase db) =>
      db.orders.createAlias('receipt_numbers__order_id__orders__id');

  $$OrdersTableProcessedTableManager get orderId {
    final $_column = $_itemColumn<String>('order_id')!;

    final manager = $$OrdersTableTableManager(
      $_db,
      $_db.orders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_orderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReceiptNumbersTableFilterComposer
    extends Composer<_$PosDatabase, $ReceiptNumbersTable> {
  $$ReceiptNumbersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$OrdersTableFilterComposer get orderId {
    final $$OrdersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableFilterComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptNumbersTableOrderingComposer
    extends Composer<_$PosDatabase, $ReceiptNumbersTable> {
  $$ReceiptNumbersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$OrdersTableOrderingComposer get orderId {
    final $$OrdersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableOrderingComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptNumbersTableAnnotationComposer
    extends Composer<_$PosDatabase, $ReceiptNumbersTable> {
  $$ReceiptNumbersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  $$OrdersTableAnnotationComposer get orderId {
    final $$OrdersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableAnnotationComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptNumbersTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $ReceiptNumbersTable,
          ReceiptNumberRow,
          $$ReceiptNumbersTableFilterComposer,
          $$ReceiptNumbersTableOrderingComposer,
          $$ReceiptNumbersTableAnnotationComposer,
          $$ReceiptNumbersTableCreateCompanionBuilder,
          $$ReceiptNumbersTableUpdateCompanionBuilder,
          (ReceiptNumberRow, $$ReceiptNumbersTableReferences),
          ReceiptNumberRow,
          PrefetchHooks Function({bool orderId})
        > {
  $$ReceiptNumbersTableTableManager(
    _$PosDatabase db,
    $ReceiptNumbersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ReceiptNumbersTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$ReceiptNumbersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$ReceiptNumbersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> orderId = const Value.absent(),
                Value<String> number = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceiptNumbersCompanion(
                orderId: orderId,
                number: number,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String orderId,
                required String number,
                required DateTime recordedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReceiptNumbersCompanion.insert(
                orderId: orderId,
                number: number,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$ReceiptNumbersTable, ReceiptNumberRow>(
                            table,
                          ),
                          $$ReceiptNumbersTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({orderId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (orderId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.orderId,
                            referencedTable: $$ReceiptNumbersTableReferences
                                ._orderIdTable(db),
                            referencedColumn:
                                $$ReceiptNumbersTableReferences
                                    ._orderIdTable(db)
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

typedef $$ReceiptNumbersTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $ReceiptNumbersTable,
      ReceiptNumberRow,
      $$ReceiptNumbersTableFilterComposer,
      $$ReceiptNumbersTableOrderingComposer,
      $$ReceiptNumbersTableAnnotationComposer,
      $$ReceiptNumbersTableCreateCompanionBuilder,
      $$ReceiptNumbersTableUpdateCompanionBuilder,
      (ReceiptNumberRow, $$ReceiptNumbersTableReferences),
      ReceiptNumberRow,
      PrefetchHooks Function({bool orderId})
    >;
typedef $$StaffMembersTableCreateCompanionBuilder =
    StaffMembersCompanion Function({
      required String id,
      required String name,
      required String role,
      required String pinSalt,
      required String pinHash,
      Value<bool> active,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$StaffMembersTableUpdateCompanionBuilder =
    StaffMembersCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> role,
      Value<String> pinSalt,
      Value<String> pinHash,
      Value<bool> active,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$StaffMembersTableFilterComposer
    extends Composer<_$PosDatabase, $StaffMembersTable> {
  $$StaffMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinSalt => $composableBuilder(
    column: $table.pinSalt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StaffMembersTableOrderingComposer
    extends Composer<_$PosDatabase, $StaffMembersTable> {
  $$StaffMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinSalt => $composableBuilder(
    column: $table.pinSalt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StaffMembersTableAnnotationComposer
    extends Composer<_$PosDatabase, $StaffMembersTable> {
  $$StaffMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get pinSalt =>
      $composableBuilder(column: $table.pinSalt, builder: (column) => column);

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$StaffMembersTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $StaffMembersTable,
          StaffRow,
          $$StaffMembersTableFilterComposer,
          $$StaffMembersTableOrderingComposer,
          $$StaffMembersTableAnnotationComposer,
          $$StaffMembersTableCreateCompanionBuilder,
          $$StaffMembersTableUpdateCompanionBuilder,
          (
            StaffRow,
            BaseReferences<_$PosDatabase, $StaffMembersTable, StaffRow>,
          ),
          StaffRow,
          PrefetchHooks Function()
        > {
  $$StaffMembersTableTableManager(_$PosDatabase db, $StaffMembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$StaffMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$StaffMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$StaffMembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> pinSalt = const Value.absent(),
                Value<String> pinHash = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StaffMembersCompanion(
                id: id,
                name: name,
                role: role,
                pinSalt: pinSalt,
                pinHash: pinHash,
                active: active,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String role,
                required String pinSalt,
                required String pinHash,
                Value<bool> active = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => StaffMembersCompanion.insert(
                id: id,
                name: name,
                role: role,
                pinSalt: pinSalt,
                pinHash: pinHash,
                active: active,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$StaffMembersTable, StaffRow>(table),
                          BaseReferences<
                            _$PosDatabase,
                            $StaffMembersTable,
                            StaffRow
                          >(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StaffMembersTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $StaffMembersTable,
      StaffRow,
      $$StaffMembersTableFilterComposer,
      $$StaffMembersTableOrderingComposer,
      $$StaffMembersTableAnnotationComposer,
      $$StaffMembersTableCreateCompanionBuilder,
      $$StaffMembersTableUpdateCompanionBuilder,
      (StaffRow, BaseReferences<_$PosDatabase, $StaffMembersTable, StaffRow>),
      StaffRow,
      PrefetchHooks Function()
    >;
typedef $$OrderDiscountsTableCreateCompanionBuilder =
    OrderDiscountsCompanion Function({
      required String orderId,
      required String kind,
      Value<int?> diners,
      Value<String?> lineIndexes,
      Value<int> ruleVersion,
      Value<String?> manualKind,
      Value<String?> reason,
      Value<int?> percentBasisPoints,
      Value<int?> amount,
      Value<int> rowid,
    });
typedef $$OrderDiscountsTableUpdateCompanionBuilder =
    OrderDiscountsCompanion Function({
      Value<String> orderId,
      Value<String> kind,
      Value<int?> diners,
      Value<String?> lineIndexes,
      Value<int> ruleVersion,
      Value<String?> manualKind,
      Value<String?> reason,
      Value<int?> percentBasisPoints,
      Value<int?> amount,
      Value<int> rowid,
    });

final class $$OrderDiscountsTableReferences
    extends
        BaseReferences<_$PosDatabase, $OrderDiscountsTable, OrderDiscountRow> {
  $$OrderDiscountsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $OrdersTable _orderIdTable(_$PosDatabase db) =>
      db.orders.createAlias('order_discounts__order_id__orders__id');

  $$OrdersTableProcessedTableManager get orderId {
    final $_column = $_itemColumn<String>('order_id')!;

    final manager = $$OrdersTableTableManager(
      $_db,
      $_db.orders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_orderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OrderDiscountsTableFilterComposer
    extends Composer<_$PosDatabase, $OrderDiscountsTable> {
  $$OrderDiscountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diners => $composableBuilder(
    column: $table.diners,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lineIndexes => $composableBuilder(
    column: $table.lineIndexes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manualKind => $composableBuilder(
    column: $table.manualKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get percentBasisPoints => $composableBuilder(
    column: $table.percentBasisPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  $$OrdersTableFilterComposer get orderId {
    final $$OrdersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableFilterComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OrderDiscountsTableOrderingComposer
    extends Composer<_$PosDatabase, $OrderDiscountsTable> {
  $$OrderDiscountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diners => $composableBuilder(
    column: $table.diners,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lineIndexes => $composableBuilder(
    column: $table.lineIndexes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manualKind => $composableBuilder(
    column: $table.manualKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get percentBasisPoints => $composableBuilder(
    column: $table.percentBasisPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  $$OrdersTableOrderingComposer get orderId {
    final $$OrdersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableOrderingComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OrderDiscountsTableAnnotationComposer
    extends Composer<_$PosDatabase, $OrderDiscountsTable> {
  $$OrderDiscountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get diners =>
      $composableBuilder(column: $table.diners, builder: (column) => column);

  GeneratedColumn<String> get lineIndexes => $composableBuilder(
    column: $table.lineIndexes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manualKind => $composableBuilder(
    column: $table.manualKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get percentBasisPoints => $composableBuilder(
    column: $table.percentBasisPoints,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $$OrdersTableAnnotationComposer get orderId {
    final $$OrdersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableAnnotationComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OrderDiscountsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $OrderDiscountsTable,
          OrderDiscountRow,
          $$OrderDiscountsTableFilterComposer,
          $$OrderDiscountsTableOrderingComposer,
          $$OrderDiscountsTableAnnotationComposer,
          $$OrderDiscountsTableCreateCompanionBuilder,
          $$OrderDiscountsTableUpdateCompanionBuilder,
          (OrderDiscountRow, $$OrderDiscountsTableReferences),
          OrderDiscountRow,
          PrefetchHooks Function({bool orderId})
        > {
  $$OrderDiscountsTableTableManager(
    _$PosDatabase db,
    $OrderDiscountsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$OrderDiscountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$OrderDiscountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$OrderDiscountsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> orderId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> diners = const Value.absent(),
                Value<String?> lineIndexes = const Value.absent(),
                Value<int> ruleVersion = const Value.absent(),
                Value<String?> manualKind = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<int?> percentBasisPoints = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderDiscountsCompanion(
                orderId: orderId,
                kind: kind,
                diners: diners,
                lineIndexes: lineIndexes,
                ruleVersion: ruleVersion,
                manualKind: manualKind,
                reason: reason,
                percentBasisPoints: percentBasisPoints,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String orderId,
                required String kind,
                Value<int?> diners = const Value.absent(),
                Value<String?> lineIndexes = const Value.absent(),
                Value<int> ruleVersion = const Value.absent(),
                Value<String?> manualKind = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<int?> percentBasisPoints = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderDiscountsCompanion.insert(
                orderId: orderId,
                kind: kind,
                diners: diners,
                lineIndexes: lineIndexes,
                ruleVersion: ruleVersion,
                manualKind: manualKind,
                reason: reason,
                percentBasisPoints: percentBasisPoints,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$OrderDiscountsTable, OrderDiscountRow>(
                            table,
                          ),
                          $$OrderDiscountsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({orderId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (orderId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.orderId,
                            referencedTable: $$OrderDiscountsTableReferences
                                ._orderIdTable(db),
                            referencedColumn:
                                $$OrderDiscountsTableReferences
                                    ._orderIdTable(db)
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

typedef $$OrderDiscountsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $OrderDiscountsTable,
      OrderDiscountRow,
      $$OrderDiscountsTableFilterComposer,
      $$OrderDiscountsTableOrderingComposer,
      $$OrderDiscountsTableAnnotationComposer,
      $$OrderDiscountsTableCreateCompanionBuilder,
      $$OrderDiscountsTableUpdateCompanionBuilder,
      (OrderDiscountRow, $$OrderDiscountsTableReferences),
      OrderDiscountRow,
      PrefetchHooks Function({bool orderId})
    >;
typedef $$DiscountHoldersTableCreateCompanionBuilder =
    DiscountHoldersCompanion Function({
      Value<int> id,
      required String orderId,
      required int position,
      required String type,
      required String idNumber,
      required String name,
    });
typedef $$DiscountHoldersTableUpdateCompanionBuilder =
    DiscountHoldersCompanion Function({
      Value<int> id,
      Value<String> orderId,
      Value<int> position,
      Value<String> type,
      Value<String> idNumber,
      Value<String> name,
    });

final class $$DiscountHoldersTableReferences
    extends
        BaseReferences<
          _$PosDatabase,
          $DiscountHoldersTable,
          DiscountHolderRow
        > {
  $$DiscountHoldersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $OrdersTable _orderIdTable(_$PosDatabase db) =>
      db.orders.createAlias('discount_holders__order_id__orders__id');

  $$OrdersTableProcessedTableManager get orderId {
    final $_column = $_itemColumn<String>('order_id')!;

    final manager = $$OrdersTableTableManager(
      $_db,
      $_db.orders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_orderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DiscountHoldersTableFilterComposer
    extends Composer<_$PosDatabase, $DiscountHoldersTable> {
  $$DiscountHoldersTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idNumber => $composableBuilder(
    column: $table.idNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  $$OrdersTableFilterComposer get orderId {
    final $$OrdersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableFilterComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DiscountHoldersTableOrderingComposer
    extends Composer<_$PosDatabase, $DiscountHoldersTable> {
  $$DiscountHoldersTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idNumber => $composableBuilder(
    column: $table.idNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  $$OrdersTableOrderingComposer get orderId {
    final $$OrdersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableOrderingComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DiscountHoldersTableAnnotationComposer
    extends Composer<_$PosDatabase, $DiscountHoldersTable> {
  $$DiscountHoldersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get idNumber =>
      $composableBuilder(column: $table.idNumber, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  $$OrdersTableAnnotationComposer get orderId {
    final $$OrdersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableAnnotationComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DiscountHoldersTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $DiscountHoldersTable,
          DiscountHolderRow,
          $$DiscountHoldersTableFilterComposer,
          $$DiscountHoldersTableOrderingComposer,
          $$DiscountHoldersTableAnnotationComposer,
          $$DiscountHoldersTableCreateCompanionBuilder,
          $$DiscountHoldersTableUpdateCompanionBuilder,
          (DiscountHolderRow, $$DiscountHoldersTableReferences),
          DiscountHolderRow,
          PrefetchHooks Function({bool orderId})
        > {
  $$DiscountHoldersTableTableManager(
    _$PosDatabase db,
    $DiscountHoldersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () =>
                  $$DiscountHoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$DiscountHoldersTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$DiscountHoldersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> idNumber = const Value.absent(),
                Value<String> name = const Value.absent(),
              }) => DiscountHoldersCompanion(
                id: id,
                orderId: orderId,
                position: position,
                type: type,
                idNumber: idNumber,
                name: name,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String orderId,
                required int position,
                required String type,
                required String idNumber,
                required String name,
              }) => DiscountHoldersCompanion.insert(
                id: id,
                orderId: orderId,
                position: position,
                type: type,
                idNumber: idNumber,
                name: name,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$DiscountHoldersTable, DiscountHolderRow>(
                            table,
                          ),
                          $$DiscountHoldersTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({orderId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (orderId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.orderId,
                            referencedTable: $$DiscountHoldersTableReferences
                                ._orderIdTable(db),
                            referencedColumn:
                                $$DiscountHoldersTableReferences
                                    ._orderIdTable(db)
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

typedef $$DiscountHoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $DiscountHoldersTable,
      DiscountHolderRow,
      $$DiscountHoldersTableFilterComposer,
      $$DiscountHoldersTableOrderingComposer,
      $$DiscountHoldersTableAnnotationComposer,
      $$DiscountHoldersTableCreateCompanionBuilder,
      $$DiscountHoldersTableUpdateCompanionBuilder,
      (DiscountHolderRow, $$DiscountHoldersTableReferences),
      DiscountHolderRow,
      PrefetchHooks Function({bool orderId})
    >;
typedef $$AuditLogTableCreateCompanionBuilder =
    AuditLogCompanion Function({
      Value<int> id,
      required DateTime at,
      required String action,
      required String detail,
      Value<String?> staffId,
      Value<String?> orderId,
      Value<int?> amount,
    });
typedef $$AuditLogTableUpdateCompanionBuilder =
    AuditLogCompanion Function({
      Value<int> id,
      Value<DateTime> at,
      Value<String> action,
      Value<String> detail,
      Value<String?> staffId,
      Value<String?> orderId,
      Value<int?> amount,
    });

class $$AuditLogTableFilterComposer
    extends Composer<_$PosDatabase, $AuditLogTable> {
  $$AuditLogTableFilterComposer({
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

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuditLogTableOrderingComposer
    extends Composer<_$PosDatabase, $AuditLogTable> {
  $$AuditLogTableOrderingComposer({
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

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuditLogTableAnnotationComposer
    extends Composer<_$PosDatabase, $AuditLogTable> {
  $$AuditLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<String> get staffId =>
      $composableBuilder(column: $table.staffId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);
}

class $$AuditLogTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $AuditLogTable,
          AuditRow,
          $$AuditLogTableFilterComposer,
          $$AuditLogTableOrderingComposer,
          $$AuditLogTableAnnotationComposer,
          $$AuditLogTableCreateCompanionBuilder,
          $$AuditLogTableUpdateCompanionBuilder,
          (AuditRow, BaseReferences<_$PosDatabase, $AuditLogTable, AuditRow>),
          AuditRow,
          PrefetchHooks Function()
        > {
  $$AuditLogTableTableManager(_$PosDatabase db, $AuditLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$AuditLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$AuditLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$AuditLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String> detail = const Value.absent(),
                Value<String?> staffId = const Value.absent(),
                Value<String?> orderId = const Value.absent(),
                Value<int?> amount = const Value.absent(),
              }) => AuditLogCompanion(
                id: id,
                at: at,
                action: action,
                detail: detail,
                staffId: staffId,
                orderId: orderId,
                amount: amount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime at,
                required String action,
                required String detail,
                Value<String?> staffId = const Value.absent(),
                Value<String?> orderId = const Value.absent(),
                Value<int?> amount = const Value.absent(),
              }) => AuditLogCompanion.insert(
                id: id,
                at: at,
                action: action,
                detail: detail,
                staffId: staffId,
                orderId: orderId,
                amount: amount,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$AuditLogTable, AuditRow>(table),
                          BaseReferences<
                            _$PosDatabase,
                            $AuditLogTable,
                            AuditRow
                          >(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuditLogTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $AuditLogTable,
      AuditRow,
      $$AuditLogTableFilterComposer,
      $$AuditLogTableOrderingComposer,
      $$AuditLogTableAnnotationComposer,
      $$AuditLogTableCreateCompanionBuilder,
      $$AuditLogTableUpdateCompanionBuilder,
      (AuditRow, BaseReferences<_$PosDatabase, $AuditLogTable, AuditRow>),
      AuditRow,
      PrefetchHooks Function()
    >;
typedef $$CafeTablesTableCreateCompanionBuilder =
    CafeTablesCompanion Function({
      required String id,
      required String name,
      required String area,
      required int seats,
      Value<int?> minimumSpend,
      required int position,
      Value<bool> active,
      Value<int> rowid,
    });
typedef $$CafeTablesTableUpdateCompanionBuilder =
    CafeTablesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> area,
      Value<int> seats,
      Value<int?> minimumSpend,
      Value<int> position,
      Value<bool> active,
      Value<int> rowid,
    });

final class $$CafeTablesTableReferences
    extends BaseReferences<_$PosDatabase, $CafeTablesTable, CafeTableRow> {
  $$CafeTablesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TableSessionsTable, List<TableSessionRow>>
  _tableSessionsRefsTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.tableSessions,
    aliasName: 'cafe_tables__id__table_sessions__table_id',
  );

  $$TableSessionsTableProcessedTableManager get tableSessionsRefs {
    final manager = $$TableSessionsTableTableManager(
      $_db,
      $_db.tableSessions,
    ).filter((f) => f.tableId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tableSessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CafeTablesTableFilterComposer
    extends Composer<_$PosDatabase, $CafeTablesTable> {
  $$CafeTablesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seats => $composableBuilder(
    column: $table.seats,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minimumSpend => $composableBuilder(
    column: $table.minimumSpend,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tableSessionsRefs(
    Expression<bool> Function($$TableSessionsTableFilterComposer f) f,
  ) {
    final $$TableSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tableSessions,
      getReferencedColumn: (t) => t.tableId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TableSessionsTableFilterComposer(
            $db: $db,
            $table: $db.tableSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CafeTablesTableOrderingComposer
    extends Composer<_$PosDatabase, $CafeTablesTable> {
  $$CafeTablesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seats => $composableBuilder(
    column: $table.seats,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minimumSpend => $composableBuilder(
    column: $table.minimumSpend,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CafeTablesTableAnnotationComposer
    extends Composer<_$PosDatabase, $CafeTablesTable> {
  $$CafeTablesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get area =>
      $composableBuilder(column: $table.area, builder: (column) => column);

  GeneratedColumn<int> get seats =>
      $composableBuilder(column: $table.seats, builder: (column) => column);

  GeneratedColumn<int> get minimumSpend => $composableBuilder(
    column: $table.minimumSpend,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  Expression<T> tableSessionsRefs<T extends Object>(
    Expression<T> Function($$TableSessionsTableAnnotationComposer a) f,
  ) {
    final $$TableSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tableSessions,
      getReferencedColumn: (t) => t.tableId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TableSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.tableSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CafeTablesTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $CafeTablesTable,
          CafeTableRow,
          $$CafeTablesTableFilterComposer,
          $$CafeTablesTableOrderingComposer,
          $$CafeTablesTableAnnotationComposer,
          $$CafeTablesTableCreateCompanionBuilder,
          $$CafeTablesTableUpdateCompanionBuilder,
          (CafeTableRow, $$CafeTablesTableReferences),
          CafeTableRow,
          PrefetchHooks Function({bool tableSessionsRefs})
        > {
  $$CafeTablesTableTableManager(_$PosDatabase db, $CafeTablesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$CafeTablesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$CafeTablesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$CafeTablesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> area = const Value.absent(),
                Value<int> seats = const Value.absent(),
                Value<int?> minimumSpend = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CafeTablesCompanion(
                id: id,
                name: name,
                area: area,
                seats: seats,
                minimumSpend: minimumSpend,
                position: position,
                active: active,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String area,
                required int seats,
                Value<int?> minimumSpend = const Value.absent(),
                required int position,
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CafeTablesCompanion.insert(
                id: id,
                name: name,
                area: area,
                seats: seats,
                minimumSpend: minimumSpend,
                position: position,
                active: active,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$CafeTablesTable, CafeTableRow>(table),
                          $$CafeTablesTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({tableSessionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (tableSessionsRefs) db.tableSessions,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (tableSessionsRefs)
                    await $_getPrefetchedDataByColumns<
                      CafeTableRow,
                      $CafeTablesTable,
                      TableSessionRow,
                      $TableSessionsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CafeTablesTableReferences
                          ._tableSessionsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$CafeTablesTableReferences(
                                db,
                                table,
                                p0,
                              ).tableSessionsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'table_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CafeTablesTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $CafeTablesTable,
      CafeTableRow,
      $$CafeTablesTableFilterComposer,
      $$CafeTablesTableOrderingComposer,
      $$CafeTablesTableAnnotationComposer,
      $$CafeTablesTableCreateCompanionBuilder,
      $$CafeTablesTableUpdateCompanionBuilder,
      (CafeTableRow, $$CafeTablesTableReferences),
      CafeTableRow,
      PrefetchHooks Function({bool tableSessionsRefs})
    >;
typedef $$TableSessionsTableCreateCompanionBuilder =
    TableSessionsCompanion Function({
      required String id,
      required String tableId,
      required DateTime startedAt,
      Value<DateTime?> endedAt,
      Value<int> rowid,
    });
typedef $$TableSessionsTableUpdateCompanionBuilder =
    TableSessionsCompanion Function({
      Value<String> id,
      Value<String> tableId,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
      Value<int> rowid,
    });

final class $$TableSessionsTableReferences
    extends
        BaseReferences<_$PosDatabase, $TableSessionsTable, TableSessionRow> {
  $$TableSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CafeTablesTable _tableIdTable(_$PosDatabase db) =>
      db.cafeTables.createAlias('table_sessions__table_id__cafe_tables__id');

  $$CafeTablesTableProcessedTableManager get tableId {
    final $_column = $_itemColumn<String>('table_id')!;

    final manager = $$CafeTablesTableTableManager(
      $_db,
      $_db.cafeTables,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tableIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TableSessionsTableFilterComposer
    extends Composer<_$PosDatabase, $TableSessionsTable> {
  $$TableSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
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

  $$CafeTablesTableFilterComposer get tableId {
    final $$CafeTablesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tableId,
      referencedTable: $db.cafeTables,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CafeTablesTableFilterComposer(
            $db: $db,
            $table: $db.cafeTables,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TableSessionsTableOrderingComposer
    extends Composer<_$PosDatabase, $TableSessionsTable> {
  $$TableSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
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

  $$CafeTablesTableOrderingComposer get tableId {
    final $$CafeTablesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tableId,
      referencedTable: $db.cafeTables,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CafeTablesTableOrderingComposer(
            $db: $db,
            $table: $db.cafeTables,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TableSessionsTableAnnotationComposer
    extends Composer<_$PosDatabase, $TableSessionsTable> {
  $$TableSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  $$CafeTablesTableAnnotationComposer get tableId {
    final $$CafeTablesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tableId,
      referencedTable: $db.cafeTables,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CafeTablesTableAnnotationComposer(
            $db: $db,
            $table: $db.cafeTables,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TableSessionsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $TableSessionsTable,
          TableSessionRow,
          $$TableSessionsTableFilterComposer,
          $$TableSessionsTableOrderingComposer,
          $$TableSessionsTableAnnotationComposer,
          $$TableSessionsTableCreateCompanionBuilder,
          $$TableSessionsTableUpdateCompanionBuilder,
          (TableSessionRow, $$TableSessionsTableReferences),
          TableSessionRow,
          PrefetchHooks Function({bool tableId})
        > {
  $$TableSessionsTableTableManager(_$PosDatabase db, $TableSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$TableSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$TableSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$TableSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tableId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TableSessionsCompanion(
                id: id,
                tableId: tableId,
                startedAt: startedAt,
                endedAt: endedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tableId,
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TableSessionsCompanion.insert(
                id: id,
                tableId: tableId,
                startedAt: startedAt,
                endedAt: endedAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$TableSessionsTable, TableSessionRow>(
                            table,
                          ),
                          $$TableSessionsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({tableId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (tableId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.tableId,
                            referencedTable: $$TableSessionsTableReferences
                                ._tableIdTable(db),
                            referencedColumn:
                                $$TableSessionsTableReferences
                                    ._tableIdTable(db)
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

typedef $$TableSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $TableSessionsTable,
      TableSessionRow,
      $$TableSessionsTableFilterComposer,
      $$TableSessionsTableOrderingComposer,
      $$TableSessionsTableAnnotationComposer,
      $$TableSessionsTableCreateCompanionBuilder,
      $$TableSessionsTableUpdateCompanionBuilder,
      (TableSessionRow, $$TableSessionsTableReferences),
      TableSessionRow,
      PrefetchHooks Function({bool tableId})
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$PosDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$PosDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$PosDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$PosDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$PosDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$SettingsTable, SettingRow>(table),
                          BaseReferences<
                            _$PosDatabase,
                            $SettingsTable,
                            SettingRow
                          >(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$PosDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$MenuDocumentsTableCreateCompanionBuilder =
    MenuDocumentsCompanion Function({
      Value<int> id,
      required String json,
      required DateTime updatedAt,
    });
typedef $$MenuDocumentsTableUpdateCompanionBuilder =
    MenuDocumentsCompanion Function({
      Value<int> id,
      Value<String> json,
      Value<DateTime> updatedAt,
    });

class $$MenuDocumentsTableFilterComposer
    extends Composer<_$PosDatabase, $MenuDocumentsTable> {
  $$MenuDocumentsTableFilterComposer({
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

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MenuDocumentsTableOrderingComposer
    extends Composer<_$PosDatabase, $MenuDocumentsTable> {
  $$MenuDocumentsTableOrderingComposer({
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

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MenuDocumentsTableAnnotationComposer
    extends Composer<_$PosDatabase, $MenuDocumentsTable> {
  $$MenuDocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MenuDocumentsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $MenuDocumentsTable,
          MenuDocumentRow,
          $$MenuDocumentsTableFilterComposer,
          $$MenuDocumentsTableOrderingComposer,
          $$MenuDocumentsTableAnnotationComposer,
          $$MenuDocumentsTableCreateCompanionBuilder,
          $$MenuDocumentsTableUpdateCompanionBuilder,
          (
            MenuDocumentRow,
            BaseReferences<_$PosDatabase, $MenuDocumentsTable, MenuDocumentRow>,
          ),
          MenuDocumentRow,
          PrefetchHooks Function()
        > {
  $$MenuDocumentsTableTableManager(_$PosDatabase db, $MenuDocumentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$MenuDocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$MenuDocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$MenuDocumentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MenuDocumentsCompanion(
                id: id,
                json: json,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String json,
                required DateTime updatedAt,
              }) => MenuDocumentsCompanion.insert(
                id: id,
                json: json,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$MenuDocumentsTable, MenuDocumentRow>(
                            table,
                          ),
                          BaseReferences<
                            _$PosDatabase,
                            $MenuDocumentsTable,
                            MenuDocumentRow
                          >(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MenuDocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $MenuDocumentsTable,
      MenuDocumentRow,
      $$MenuDocumentsTableFilterComposer,
      $$MenuDocumentsTableOrderingComposer,
      $$MenuDocumentsTableAnnotationComposer,
      $$MenuDocumentsTableCreateCompanionBuilder,
      $$MenuDocumentsTableUpdateCompanionBuilder,
      (
        MenuDocumentRow,
        BaseReferences<_$PosDatabase, $MenuDocumentsTable, MenuDocumentRow>,
      ),
      MenuDocumentRow,
      PrefetchHooks Function()
    >;
typedef $$PaymentQrsTableCreateCompanionBuilder =
    PaymentQrsCompanion Function({
      required String methodId,
      required Uint8List image,
      Value<int> rowid,
    });
typedef $$PaymentQrsTableUpdateCompanionBuilder =
    PaymentQrsCompanion Function({
      Value<String> methodId,
      Value<Uint8List> image,
      Value<int> rowid,
    });

class $$PaymentQrsTableFilterComposer
    extends Composer<_$PosDatabase, $PaymentQrsTable> {
  $$PaymentQrsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get methodId => $composableBuilder(
    column: $table.methodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PaymentQrsTableOrderingComposer
    extends Composer<_$PosDatabase, $PaymentQrsTable> {
  $$PaymentQrsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get methodId => $composableBuilder(
    column: $table.methodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PaymentQrsTableAnnotationComposer
    extends Composer<_$PosDatabase, $PaymentQrsTable> {
  $$PaymentQrsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get methodId =>
      $composableBuilder(column: $table.methodId, builder: (column) => column);

  GeneratedColumn<Uint8List> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);
}

class $$PaymentQrsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $PaymentQrsTable,
          PaymentQrRow,
          $$PaymentQrsTableFilterComposer,
          $$PaymentQrsTableOrderingComposer,
          $$PaymentQrsTableAnnotationComposer,
          $$PaymentQrsTableCreateCompanionBuilder,
          $$PaymentQrsTableUpdateCompanionBuilder,
          (
            PaymentQrRow,
            BaseReferences<_$PosDatabase, $PaymentQrsTable, PaymentQrRow>,
          ),
          PaymentQrRow,
          PrefetchHooks Function()
        > {
  $$PaymentQrsTableTableManager(_$PosDatabase db, $PaymentQrsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$PaymentQrsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$PaymentQrsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$PaymentQrsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> methodId = const Value.absent(),
                Value<Uint8List> image = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaymentQrsCompanion(
                methodId: methodId,
                image: image,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String methodId,
                required Uint8List image,
                Value<int> rowid = const Value.absent(),
              }) => PaymentQrsCompanion.insert(
                methodId: methodId,
                image: image,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$PaymentQrsTable, PaymentQrRow>(table),
                          BaseReferences<
                            _$PosDatabase,
                            $PaymentQrsTable,
                            PaymentQrRow
                          >(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PaymentQrsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $PaymentQrsTable,
      PaymentQrRow,
      $$PaymentQrsTableFilterComposer,
      $$PaymentQrsTableOrderingComposer,
      $$PaymentQrsTableAnnotationComposer,
      $$PaymentQrsTableCreateCompanionBuilder,
      $$PaymentQrsTableUpdateCompanionBuilder,
      (
        PaymentQrRow,
        BaseReferences<_$PosDatabase, $PaymentQrsTable, PaymentQrRow>,
      ),
      PaymentQrRow,
      PrefetchHooks Function()
    >;
typedef $$ExpensesTableCreateCompanionBuilder =
    ExpensesCompanion Function({
      required String id,
      required DateTime at,
      required String category,
      required String description,
      required int amount,
      required bool fromDrawer,
      Value<String?> staffId,
      Value<int> rowid,
    });
typedef $$ExpensesTableUpdateCompanionBuilder =
    ExpensesCompanion Function({
      Value<String> id,
      Value<DateTime> at,
      Value<String> category,
      Value<String> description,
      Value<int> amount,
      Value<bool> fromDrawer,
      Value<String?> staffId,
      Value<int> rowid,
    });

class $$ExpensesTableFilterComposer
    extends Composer<_$PosDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fromDrawer => $composableBuilder(
    column: $table.fromDrawer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpensesTableOrderingComposer
    extends Composer<_$PosDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fromDrawer => $composableBuilder(
    column: $table.fromDrawer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpensesTableAnnotationComposer
    extends Composer<_$PosDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<bool> get fromDrawer => $composableBuilder(
    column: $table.fromDrawer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get staffId =>
      $composableBuilder(column: $table.staffId, builder: (column) => column);
}

class $$ExpensesTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $ExpensesTable,
          ExpenseRow,
          $$ExpensesTableFilterComposer,
          $$ExpensesTableOrderingComposer,
          $$ExpensesTableAnnotationComposer,
          $$ExpensesTableCreateCompanionBuilder,
          $$ExpensesTableUpdateCompanionBuilder,
          (
            ExpenseRow,
            BaseReferences<_$PosDatabase, $ExpensesTable, ExpenseRow>,
          ),
          ExpenseRow,
          PrefetchHooks Function()
        > {
  $$ExpensesTableTableManager(_$PosDatabase db, $ExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<bool> fromDrawer = const Value.absent(),
                Value<String?> staffId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion(
                id: id,
                at: at,
                category: category,
                description: description,
                amount: amount,
                fromDrawer: fromDrawer,
                staffId: staffId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime at,
                required String category,
                required String description,
                required int amount,
                required bool fromDrawer,
                Value<String?> staffId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion.insert(
                id: id,
                at: at,
                category: category,
                description: description,
                amount: amount,
                fromDrawer: fromDrawer,
                staffId: staffId,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$ExpensesTable, ExpenseRow>(table),
                          BaseReferences<
                            _$PosDatabase,
                            $ExpensesTable,
                            ExpenseRow
                          >(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $ExpensesTable,
      ExpenseRow,
      $$ExpensesTableFilterComposer,
      $$ExpensesTableOrderingComposer,
      $$ExpensesTableAnnotationComposer,
      $$ExpensesTableCreateCompanionBuilder,
      $$ExpensesTableUpdateCompanionBuilder,
      (ExpenseRow, BaseReferences<_$PosDatabase, $ExpensesTable, ExpenseRow>),
      ExpenseRow,
      PrefetchHooks Function()
    >;
typedef $$CashMovementsTableCreateCompanionBuilder =
    CashMovementsCompanion Function({
      Value<int> id,
      required String kind,
      required int amount,
      required DateTime at,
      required String reason,
    });
typedef $$CashMovementsTableUpdateCompanionBuilder =
    CashMovementsCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<int> amount,
      Value<DateTime> at,
      Value<String> reason,
    });

class $$CashMovementsTableFilterComposer
    extends Composer<_$PosDatabase, $CashMovementsTable> {
  $$CashMovementsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CashMovementsTableOrderingComposer
    extends Composer<_$PosDatabase, $CashMovementsTable> {
  $$CashMovementsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CashMovementsTableAnnotationComposer
    extends Composer<_$PosDatabase, $CashMovementsTable> {
  $$CashMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);
}

class $$CashMovementsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $CashMovementsTable,
          CashMovementRow,
          $$CashMovementsTableFilterComposer,
          $$CashMovementsTableOrderingComposer,
          $$CashMovementsTableAnnotationComposer,
          $$CashMovementsTableCreateCompanionBuilder,
          $$CashMovementsTableUpdateCompanionBuilder,
          (
            CashMovementRow,
            BaseReferences<_$PosDatabase, $CashMovementsTable, CashMovementRow>,
          ),
          CashMovementRow,
          PrefetchHooks Function()
        > {
  $$CashMovementsTableTableManager(_$PosDatabase db, $CashMovementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$CashMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$CashMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$CashMovementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> reason = const Value.absent(),
              }) => CashMovementsCompanion(
                id: id,
                kind: kind,
                amount: amount,
                at: at,
                reason: reason,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required int amount,
                required DateTime at,
                required String reason,
              }) => CashMovementsCompanion.insert(
                id: id,
                kind: kind,
                amount: amount,
                at: at,
                reason: reason,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$CashMovementsTable, CashMovementRow>(
                            table,
                          ),
                          BaseReferences<
                            _$PosDatabase,
                            $CashMovementsTable,
                            CashMovementRow
                          >(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CashMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $CashMovementsTable,
      CashMovementRow,
      $$CashMovementsTableFilterComposer,
      $$CashMovementsTableOrderingComposer,
      $$CashMovementsTableAnnotationComposer,
      $$CashMovementsTableCreateCompanionBuilder,
      $$CashMovementsTableUpdateCompanionBuilder,
      (
        CashMovementRow,
        BaseReferences<_$PosDatabase, $CashMovementsTable, CashMovementRow>,
      ),
      CashMovementRow,
      PrefetchHooks Function()
    >;
typedef $$RefundsTableCreateCompanionBuilder =
    RefundsCompanion Function({
      Value<int> id,
      required String orderId,
      required String methodId,
      required String methodName,
      required String methodKind,
      required int amount,
      required DateTime at,
      required String reason,
      Value<String?> staffId,
    });
typedef $$RefundsTableUpdateCompanionBuilder =
    RefundsCompanion Function({
      Value<int> id,
      Value<String> orderId,
      Value<String> methodId,
      Value<String> methodName,
      Value<String> methodKind,
      Value<int> amount,
      Value<DateTime> at,
      Value<String> reason,
      Value<String?> staffId,
    });

final class $$RefundsTableReferences
    extends BaseReferences<_$PosDatabase, $RefundsTable, RefundRow> {
  $$RefundsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OrdersTable _orderIdTable(_$PosDatabase db) =>
      db.orders.createAlias('refunds__order_id__orders__id');

  $$OrdersTableProcessedTableManager get orderId {
    final $_column = $_itemColumn<String>('order_id')!;

    final manager = $$OrdersTableTableManager(
      $_db,
      $_db.orders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_orderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RefundsTableFilterComposer
    extends Composer<_$PosDatabase, $RefundsTable> {
  $$RefundsTableFilterComposer({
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

  ColumnFilters<String> get methodId => $composableBuilder(
    column: $table.methodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get methodName => $composableBuilder(
    column: $table.methodName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get methodKind => $composableBuilder(
    column: $table.methodKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnFilters(column),
  );

  $$OrdersTableFilterComposer get orderId {
    final $$OrdersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableFilterComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RefundsTableOrderingComposer
    extends Composer<_$PosDatabase, $RefundsTable> {
  $$RefundsTableOrderingComposer({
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

  ColumnOrderings<String> get methodId => $composableBuilder(
    column: $table.methodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get methodName => $composableBuilder(
    column: $table.methodName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get methodKind => $composableBuilder(
    column: $table.methodKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnOrderings(column),
  );

  $$OrdersTableOrderingComposer get orderId {
    final $$OrdersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableOrderingComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RefundsTableAnnotationComposer
    extends Composer<_$PosDatabase, $RefundsTable> {
  $$RefundsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get methodId =>
      $composableBuilder(column: $table.methodId, builder: (column) => column);

  GeneratedColumn<String> get methodName => $composableBuilder(
    column: $table.methodName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get methodKind => $composableBuilder(
    column: $table.methodKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get staffId =>
      $composableBuilder(column: $table.staffId, builder: (column) => column);

  $$OrdersTableAnnotationComposer get orderId {
    final $$OrdersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableAnnotationComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RefundsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $RefundsTable,
          RefundRow,
          $$RefundsTableFilterComposer,
          $$RefundsTableOrderingComposer,
          $$RefundsTableAnnotationComposer,
          $$RefundsTableCreateCompanionBuilder,
          $$RefundsTableUpdateCompanionBuilder,
          (RefundRow, $$RefundsTableReferences),
          RefundRow,
          PrefetchHooks Function({bool orderId})
        > {
  $$RefundsTableTableManager(_$PosDatabase db, $RefundsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$RefundsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$RefundsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$RefundsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<String> methodId = const Value.absent(),
                Value<String> methodName = const Value.absent(),
                Value<String> methodKind = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String?> staffId = const Value.absent(),
              }) => RefundsCompanion(
                id: id,
                orderId: orderId,
                methodId: methodId,
                methodName: methodName,
                methodKind: methodKind,
                amount: amount,
                at: at,
                reason: reason,
                staffId: staffId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String orderId,
                required String methodId,
                required String methodName,
                required String methodKind,
                required int amount,
                required DateTime at,
                required String reason,
                Value<String?> staffId = const Value.absent(),
              }) => RefundsCompanion.insert(
                id: id,
                orderId: orderId,
                methodId: methodId,
                methodName: methodName,
                methodKind: methodKind,
                amount: amount,
                at: at,
                reason: reason,
                staffId: staffId,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$RefundsTable, RefundRow>(table),
                          $$RefundsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({orderId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (orderId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.orderId,
                            referencedTable: $$RefundsTableReferences
                                ._orderIdTable(db),
                            referencedColumn:
                                $$RefundsTableReferences._orderIdTable(db).id,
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

typedef $$RefundsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $RefundsTable,
      RefundRow,
      $$RefundsTableFilterComposer,
      $$RefundsTableOrderingComposer,
      $$RefundsTableAnnotationComposer,
      $$RefundsTableCreateCompanionBuilder,
      $$RefundsTableUpdateCompanionBuilder,
      (RefundRow, $$RefundsTableReferences),
      RefundRow,
      PrefetchHooks Function({bool orderId})
    >;
typedef $$BusinessDaysTableCreateCompanionBuilder =
    BusinessDaysCompanion Function({
      required String date,
      required int float,
      required DateTime openedAt,
      Value<DateTime?> closedAt,
      Value<int?> countedCash,
      Value<String?> closingNote,
      Value<int> rowid,
    });
typedef $$BusinessDaysTableUpdateCompanionBuilder =
    BusinessDaysCompanion Function({
      Value<String> date,
      Value<int> float,
      Value<DateTime> openedAt,
      Value<DateTime?> closedAt,
      Value<int?> countedCash,
      Value<String?> closingNote,
      Value<int> rowid,
    });

class $$BusinessDaysTableFilterComposer
    extends Composer<_$PosDatabase, $BusinessDaysTable> {
  $$BusinessDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get float => $composableBuilder(
    column: $table.float,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get countedCash => $composableBuilder(
    column: $table.countedCash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get closingNote => $composableBuilder(
    column: $table.closingNote,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BusinessDaysTableOrderingComposer
    extends Composer<_$PosDatabase, $BusinessDaysTable> {
  $$BusinessDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get float => $composableBuilder(
    column: $table.float,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get countedCash => $composableBuilder(
    column: $table.countedCash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get closingNote => $composableBuilder(
    column: $table.closingNote,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BusinessDaysTableAnnotationComposer
    extends Composer<_$PosDatabase, $BusinessDaysTable> {
  $$BusinessDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get float =>
      $composableBuilder(column: $table.float, builder: (column) => column);

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumn<int> get countedCash => $composableBuilder(
    column: $table.countedCash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get closingNote => $composableBuilder(
    column: $table.closingNote,
    builder: (column) => column,
  );
}

class $$BusinessDaysTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $BusinessDaysTable,
          BusinessDayRow,
          $$BusinessDaysTableFilterComposer,
          $$BusinessDaysTableOrderingComposer,
          $$BusinessDaysTableAnnotationComposer,
          $$BusinessDaysTableCreateCompanionBuilder,
          $$BusinessDaysTableUpdateCompanionBuilder,
          (
            BusinessDayRow,
            BaseReferences<_$PosDatabase, $BusinessDaysTable, BusinessDayRow>,
          ),
          BusinessDayRow,
          PrefetchHooks Function()
        > {
  $$BusinessDaysTableTableManager(_$PosDatabase db, $BusinessDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$BusinessDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$BusinessDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$BusinessDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> date = const Value.absent(),
                Value<int> float = const Value.absent(),
                Value<DateTime> openedAt = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<int?> countedCash = const Value.absent(),
                Value<String?> closingNote = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BusinessDaysCompanion(
                date: date,
                float: float,
                openedAt: openedAt,
                closedAt: closedAt,
                countedCash: countedCash,
                closingNote: closingNote,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String date,
                required int float,
                required DateTime openedAt,
                Value<DateTime?> closedAt = const Value.absent(),
                Value<int?> countedCash = const Value.absent(),
                Value<String?> closingNote = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BusinessDaysCompanion.insert(
                date: date,
                float: float,
                openedAt: openedAt,
                closedAt: closedAt,
                countedCash: countedCash,
                closingNote: closingNote,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$BusinessDaysTable, BusinessDayRow>(
                            table,
                          ),
                          BaseReferences<
                            _$PosDatabase,
                            $BusinessDaysTable,
                            BusinessDayRow
                          >(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BusinessDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $BusinessDaysTable,
      BusinessDayRow,
      $$BusinessDaysTableFilterComposer,
      $$BusinessDaysTableOrderingComposer,
      $$BusinessDaysTableAnnotationComposer,
      $$BusinessDaysTableCreateCompanionBuilder,
      $$BusinessDaysTableUpdateCompanionBuilder,
      (
        BusinessDayRow,
        BaseReferences<_$PosDatabase, $BusinessDaysTable, BusinessDayRow>,
      ),
      BusinessDayRow,
      PrefetchHooks Function()
    >;
typedef $$AppStateTableCreateCompanionBuilder =
    AppStateCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppStateTableUpdateCompanionBuilder =
    AppStateCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppStateTableFilterComposer
    extends Composer<_$PosDatabase, $AppStateTable> {
  $$AppStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppStateTableOrderingComposer
    extends Composer<_$PosDatabase, $AppStateTable> {
  $$AppStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppStateTableAnnotationComposer
    extends Composer<_$PosDatabase, $AppStateTable> {
  $$AppStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppStateTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $AppStateTable,
          AppStateRow,
          $$AppStateTableFilterComposer,
          $$AppStateTableOrderingComposer,
          $$AppStateTableAnnotationComposer,
          $$AppStateTableCreateCompanionBuilder,
          $$AppStateTableUpdateCompanionBuilder,
          (
            AppStateRow,
            BaseReferences<_$PosDatabase, $AppStateTable, AppStateRow>,
          ),
          AppStateRow,
          PrefetchHooks Function()
        > {
  $$AppStateTableTableManager(_$PosDatabase db, $AppStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$AppStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$AppStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$AppStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppStateCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppStateCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$AppStateTable, AppStateRow>(table),
                          BaseReferences<
                            _$PosDatabase,
                            $AppStateTable,
                            AppStateRow
                          >(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppStateTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $AppStateTable,
      AppStateRow,
      $$AppStateTableFilterComposer,
      $$AppStateTableOrderingComposer,
      $$AppStateTableAnnotationComposer,
      $$AppStateTableCreateCompanionBuilder,
      $$AppStateTableUpdateCompanionBuilder,
      (AppStateRow, BaseReferences<_$PosDatabase, $AppStateTable, AppStateRow>),
      AppStateRow,
      PrefetchHooks Function()
    >;
typedef $$SuppliersTableCreateCompanionBuilder =
    SuppliersCompanion Function({
      required String id,
      required String name,
      Value<String> contact,
      Value<int> rowid,
    });
typedef $$SuppliersTableUpdateCompanionBuilder =
    SuppliersCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> contact,
      Value<int> rowid,
    });

class $$SuppliersTableFilterComposer
    extends Composer<_$PosDatabase, $SuppliersTable> {
  $$SuppliersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contact => $composableBuilder(
    column: $table.contact,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SuppliersTableOrderingComposer
    extends Composer<_$PosDatabase, $SuppliersTable> {
  $$SuppliersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contact => $composableBuilder(
    column: $table.contact,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SuppliersTableAnnotationComposer
    extends Composer<_$PosDatabase, $SuppliersTable> {
  $$SuppliersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get contact =>
      $composableBuilder(column: $table.contact, builder: (column) => column);
}

class $$SuppliersTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $SuppliersTable,
          SupplierRow,
          $$SuppliersTableFilterComposer,
          $$SuppliersTableOrderingComposer,
          $$SuppliersTableAnnotationComposer,
          $$SuppliersTableCreateCompanionBuilder,
          $$SuppliersTableUpdateCompanionBuilder,
          (
            SupplierRow,
            BaseReferences<_$PosDatabase, $SuppliersTable, SupplierRow>,
          ),
          SupplierRow,
          PrefetchHooks Function()
        > {
  $$SuppliersTableTableManager(_$PosDatabase db, $SuppliersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$SuppliersTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$SuppliersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$SuppliersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> contact = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SuppliersCompanion(
                id: id,
                name: name,
                contact: contact,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> contact = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SuppliersCompanion.insert(
                id: id,
                name: name,
                contact: contact,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$SuppliersTable, SupplierRow>(table),
                          BaseReferences<
                            _$PosDatabase,
                            $SuppliersTable,
                            SupplierRow
                          >(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SuppliersTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $SuppliersTable,
      SupplierRow,
      $$SuppliersTableFilterComposer,
      $$SuppliersTableOrderingComposer,
      $$SuppliersTableAnnotationComposer,
      $$SuppliersTableCreateCompanionBuilder,
      $$SuppliersTableUpdateCompanionBuilder,
      (
        SupplierRow,
        BaseReferences<_$PosDatabase, $SuppliersTable, SupplierRow>,
      ),
      SupplierRow,
      PrefetchHooks Function()
    >;
typedef $$IngredientsTableCreateCompanionBuilder =
    IngredientsCompanion Function({
      required String id,
      required String name,
      required String unit,
      Value<String> packName,
      Value<int?> packSize,
      Value<String?> supplierId,
      Value<int?> lowAt,
      Value<int?> target,
      Value<bool> autoSoldOut,
      Value<int> onHand,
      Value<int?> cost,
      Value<int?> batchMakes,
      Value<DateTime?> countedAt,
      Value<bool> active,
      Value<int> rowid,
    });
typedef $$IngredientsTableUpdateCompanionBuilder =
    IngredientsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> unit,
      Value<String> packName,
      Value<int?> packSize,
      Value<String?> supplierId,
      Value<int?> lowAt,
      Value<int?> target,
      Value<bool> autoSoldOut,
      Value<int> onHand,
      Value<int?> cost,
      Value<int?> batchMakes,
      Value<DateTime?> countedAt,
      Value<bool> active,
      Value<int> rowid,
    });

final class $$IngredientsTableReferences
    extends BaseReferences<_$PosDatabase, $IngredientsTable, IngredientRow> {
  $$IngredientsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RecipeLinesTable, List<RecipeLineRow>>
  _recipeLinesRefsTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.recipeLines,
    aliasName: 'ingredients__id__recipe_lines__ingredient_id',
  );

  $$RecipeLinesTableProcessedTableManager get recipeLinesRefs {
    final manager = $$RecipeLinesTableTableManager(
      $_db,
      $_db.recipeLines,
    ).filter((f) => f.ingredientId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_recipeLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AddOnPartsTable, List<AddOnPartRow>>
  _addOnPartsRefsTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.addOnParts,
    aliasName: 'ingredients__id__add_on_parts__ingredient_id',
  );

  $$AddOnPartsTableProcessedTableManager get addOnPartsRefs {
    final manager = $$AddOnPartsTableTableManager(
      $_db,
      $_db.addOnParts,
    ).filter((f) => f.ingredientId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_addOnPartsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AddOnPartsTable, List<AddOnPartRow>>
  _replacedByTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.addOnParts,
    aliasName: 'ingredients__id__add_on_parts__replaces',
  );

  $$AddOnPartsTableProcessedTableManager get replacedBy {
    final manager = $$AddOnPartsTableTableManager(
      $_db,
      $_db.addOnParts,
    ).filter((f) => f.replaces.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_replacedByTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovementRow>>
  _stockMovementsRefsTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.stockMovements,
    aliasName: 'ingredients__id__stock_movements__ingredient_id',
  );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.ingredientId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$IngredientsTableFilterComposer
    extends Composer<_$PosDatabase, $IngredientsTable> {
  $$IngredientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packName => $composableBuilder(
    column: $table.packName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get packSize => $composableBuilder(
    column: $table.packSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lowAt => $composableBuilder(
    column: $table.lowAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoSoldOut => $composableBuilder(
    column: $table.autoSoldOut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get onHand => $composableBuilder(
    column: $table.onHand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get batchMakes => $composableBuilder(
    column: $table.batchMakes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get countedAt => $composableBuilder(
    column: $table.countedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recipeLinesRefs(
    Expression<bool> Function($$RecipeLinesTableFilterComposer f) f,
  ) {
    final $$RecipeLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipeLines,
      getReferencedColumn: (t) => t.ingredientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipeLinesTableFilterComposer(
            $db: $db,
            $table: $db.recipeLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> addOnPartsRefs(
    Expression<bool> Function($$AddOnPartsTableFilterComposer f) f,
  ) {
    final $$AddOnPartsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.addOnParts,
      getReferencedColumn: (t) => t.ingredientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AddOnPartsTableFilterComposer(
            $db: $db,
            $table: $db.addOnParts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> replacedBy(
    Expression<bool> Function($$AddOnPartsTableFilterComposer f) f,
  ) {
    final $$AddOnPartsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.addOnParts,
      getReferencedColumn: (t) => t.replaces,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AddOnPartsTableFilterComposer(
            $db: $db,
            $table: $db.addOnParts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.ingredientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IngredientsTableOrderingComposer
    extends Composer<_$PosDatabase, $IngredientsTable> {
  $$IngredientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packName => $composableBuilder(
    column: $table.packName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get packSize => $composableBuilder(
    column: $table.packSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lowAt => $composableBuilder(
    column: $table.lowAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoSoldOut => $composableBuilder(
    column: $table.autoSoldOut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get onHand => $composableBuilder(
    column: $table.onHand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get batchMakes => $composableBuilder(
    column: $table.batchMakes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get countedAt => $composableBuilder(
    column: $table.countedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IngredientsTableAnnotationComposer
    extends Composer<_$PosDatabase, $IngredientsTable> {
  $$IngredientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get packName =>
      $composableBuilder(column: $table.packName, builder: (column) => column);

  GeneratedColumn<int> get packSize =>
      $composableBuilder(column: $table.packSize, builder: (column) => column);

  GeneratedColumn<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lowAt =>
      $composableBuilder(column: $table.lowAt, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<bool> get autoSoldOut => $composableBuilder(
    column: $table.autoSoldOut,
    builder: (column) => column,
  );

  GeneratedColumn<int> get onHand =>
      $composableBuilder(column: $table.onHand, builder: (column) => column);

  GeneratedColumn<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<int> get batchMakes => $composableBuilder(
    column: $table.batchMakes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get countedAt =>
      $composableBuilder(column: $table.countedAt, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  Expression<T> recipeLinesRefs<T extends Object>(
    Expression<T> Function($$RecipeLinesTableAnnotationComposer a) f,
  ) {
    final $$RecipeLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipeLines,
      getReferencedColumn: (t) => t.ingredientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipeLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.recipeLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> addOnPartsRefs<T extends Object>(
    Expression<T> Function($$AddOnPartsTableAnnotationComposer a) f,
  ) {
    final $$AddOnPartsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.addOnParts,
      getReferencedColumn: (t) => t.ingredientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AddOnPartsTableAnnotationComposer(
            $db: $db,
            $table: $db.addOnParts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> replacedBy<T extends Object>(
    Expression<T> Function($$AddOnPartsTableAnnotationComposer a) f,
  ) {
    final $$AddOnPartsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.addOnParts,
      getReferencedColumn: (t) => t.replaces,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AddOnPartsTableAnnotationComposer(
            $db: $db,
            $table: $db.addOnParts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.ingredientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IngredientsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $IngredientsTable,
          IngredientRow,
          $$IngredientsTableFilterComposer,
          $$IngredientsTableOrderingComposer,
          $$IngredientsTableAnnotationComposer,
          $$IngredientsTableCreateCompanionBuilder,
          $$IngredientsTableUpdateCompanionBuilder,
          (IngredientRow, $$IngredientsTableReferences),
          IngredientRow,
          PrefetchHooks Function({
            bool recipeLinesRefs,
            bool addOnPartsRefs,
            bool replacedBy,
            bool stockMovementsRefs,
          })
        > {
  $$IngredientsTableTableManager(_$PosDatabase db, $IngredientsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$IngredientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$IngredientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$IngredientsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> packName = const Value.absent(),
                Value<int?> packSize = const Value.absent(),
                Value<String?> supplierId = const Value.absent(),
                Value<int?> lowAt = const Value.absent(),
                Value<int?> target = const Value.absent(),
                Value<bool> autoSoldOut = const Value.absent(),
                Value<int> onHand = const Value.absent(),
                Value<int?> cost = const Value.absent(),
                Value<int?> batchMakes = const Value.absent(),
                Value<DateTime?> countedAt = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IngredientsCompanion(
                id: id,
                name: name,
                unit: unit,
                packName: packName,
                packSize: packSize,
                supplierId: supplierId,
                lowAt: lowAt,
                target: target,
                autoSoldOut: autoSoldOut,
                onHand: onHand,
                cost: cost,
                batchMakes: batchMakes,
                countedAt: countedAt,
                active: active,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String unit,
                Value<String> packName = const Value.absent(),
                Value<int?> packSize = const Value.absent(),
                Value<String?> supplierId = const Value.absent(),
                Value<int?> lowAt = const Value.absent(),
                Value<int?> target = const Value.absent(),
                Value<bool> autoSoldOut = const Value.absent(),
                Value<int> onHand = const Value.absent(),
                Value<int?> cost = const Value.absent(),
                Value<int?> batchMakes = const Value.absent(),
                Value<DateTime?> countedAt = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IngredientsCompanion.insert(
                id: id,
                name: name,
                unit: unit,
                packName: packName,
                packSize: packSize,
                supplierId: supplierId,
                lowAt: lowAt,
                target: target,
                autoSoldOut: autoSoldOut,
                onHand: onHand,
                cost: cost,
                batchMakes: batchMakes,
                countedAt: countedAt,
                active: active,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$IngredientsTable, IngredientRow>(table),
                          $$IngredientsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            recipeLinesRefs = false,
            addOnPartsRefs = false,
            replacedBy = false,
            stockMovementsRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (recipeLinesRefs) db.recipeLines,
                if (addOnPartsRefs) db.addOnParts,
                if (replacedBy) db.addOnParts,
                if (stockMovementsRefs) db.stockMovements,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (recipeLinesRefs)
                    await $_getPrefetchedDataByColumns<
                      IngredientRow,
                      $IngredientsTable,
                      RecipeLineRow,
                      $RecipeLinesTable
                    >(
                      currentTable: table,
                      referencedTable: $$IngredientsTableReferences
                          ._recipeLinesRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$IngredientsTableReferences(
                                db,
                                table,
                                p0,
                              ).recipeLinesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'ingredient_id',
                      typedResults: items,
                    ),
                  if (addOnPartsRefs)
                    await $_getPrefetchedDataByColumns<
                      IngredientRow,
                      $IngredientsTable,
                      AddOnPartRow,
                      $AddOnPartsTable
                    >(
                      currentTable: table,
                      referencedTable: $$IngredientsTableReferences
                          ._addOnPartsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$IngredientsTableReferences(
                                db,
                                table,
                                p0,
                              ).addOnPartsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'ingredient_id',
                      typedResults: items,
                    ),
                  if (replacedBy)
                    await $_getPrefetchedDataByColumns<
                      IngredientRow,
                      $IngredientsTable,
                      AddOnPartRow,
                      $AddOnPartsTable
                    >(
                      currentTable: table,
                      referencedTable: $$IngredientsTableReferences
                          ._replacedByTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$IngredientsTableReferences(
                                db,
                                table,
                                p0,
                              ).replacedBy,
                      currentColumn: 'id',
                      referencedColumn: 'replaces',
                      typedResults: items,
                    ),
                  if (stockMovementsRefs)
                    await $_getPrefetchedDataByColumns<
                      IngredientRow,
                      $IngredientsTable,
                      StockMovementRow,
                      $StockMovementsTable
                    >(
                      currentTable: table,
                      referencedTable: $$IngredientsTableReferences
                          ._stockMovementsRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$IngredientsTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovementsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'ingredient_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$IngredientsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $IngredientsTable,
      IngredientRow,
      $$IngredientsTableFilterComposer,
      $$IngredientsTableOrderingComposer,
      $$IngredientsTableAnnotationComposer,
      $$IngredientsTableCreateCompanionBuilder,
      $$IngredientsTableUpdateCompanionBuilder,
      (IngredientRow, $$IngredientsTableReferences),
      IngredientRow,
      PrefetchHooks Function({
        bool recipeLinesRefs,
        bool addOnPartsRefs,
        bool replacedBy,
        bool stockMovementsRefs,
      })
    >;
typedef $$RecipeLinesTableCreateCompanionBuilder =
    RecipeLinesCompanion Function({
      required String itemId,
      required String variantId,
      required String ingredientId,
      required int amount,
      Value<int> rowid,
    });
typedef $$RecipeLinesTableUpdateCompanionBuilder =
    RecipeLinesCompanion Function({
      Value<String> itemId,
      Value<String> variantId,
      Value<String> ingredientId,
      Value<int> amount,
      Value<int> rowid,
    });

final class $$RecipeLinesTableReferences
    extends BaseReferences<_$PosDatabase, $RecipeLinesTable, RecipeLineRow> {
  $$RecipeLinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $IngredientsTable _ingredientIdTable(_$PosDatabase db) => db
      .ingredients
      .createAlias('recipe_lines__ingredient_id__ingredients__id');

  $$IngredientsTableProcessedTableManager get ingredientId {
    final $_column = $_itemColumn<String>('ingredient_id')!;

    final manager = $$IngredientsTableTableManager(
      $_db,
      $_db.ingredients,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ingredientIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecipeLinesTableFilterComposer
    extends Composer<_$PosDatabase, $RecipeLinesTable> {
  $$RecipeLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  $$IngredientsTableFilterComposer get ingredientId {
    final $$IngredientsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.ingredients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableFilterComposer(
            $db: $db,
            $table: $db.ingredients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipeLinesTableOrderingComposer
    extends Composer<_$PosDatabase, $RecipeLinesTable> {
  $$RecipeLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  $$IngredientsTableOrderingComposer get ingredientId {
    final $$IngredientsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.ingredients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableOrderingComposer(
            $db: $db,
            $table: $db.ingredients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipeLinesTableAnnotationComposer
    extends Composer<_$PosDatabase, $RecipeLinesTable> {
  $$RecipeLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get variantId =>
      $composableBuilder(column: $table.variantId, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $$IngredientsTableAnnotationComposer get ingredientId {
    final $$IngredientsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.ingredients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableAnnotationComposer(
            $db: $db,
            $table: $db.ingredients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipeLinesTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $RecipeLinesTable,
          RecipeLineRow,
          $$RecipeLinesTableFilterComposer,
          $$RecipeLinesTableOrderingComposer,
          $$RecipeLinesTableAnnotationComposer,
          $$RecipeLinesTableCreateCompanionBuilder,
          $$RecipeLinesTableUpdateCompanionBuilder,
          (RecipeLineRow, $$RecipeLinesTableReferences),
          RecipeLineRow,
          PrefetchHooks Function({bool ingredientId})
        > {
  $$RecipeLinesTableTableManager(_$PosDatabase db, $RecipeLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$RecipeLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$RecipeLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$RecipeLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> variantId = const Value.absent(),
                Value<String> ingredientId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipeLinesCompanion(
                itemId: itemId,
                variantId: variantId,
                ingredientId: ingredientId,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required String variantId,
                required String ingredientId,
                required int amount,
                Value<int> rowid = const Value.absent(),
              }) => RecipeLinesCompanion.insert(
                itemId: itemId,
                variantId: variantId,
                ingredientId: ingredientId,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$RecipeLinesTable, RecipeLineRow>(table),
                          $$RecipeLinesTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({ingredientId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (ingredientId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.ingredientId,
                            referencedTable: $$RecipeLinesTableReferences
                                ._ingredientIdTable(db),
                            referencedColumn:
                                $$RecipeLinesTableReferences
                                    ._ingredientIdTable(db)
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

typedef $$RecipeLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $RecipeLinesTable,
      RecipeLineRow,
      $$RecipeLinesTableFilterComposer,
      $$RecipeLinesTableOrderingComposer,
      $$RecipeLinesTableAnnotationComposer,
      $$RecipeLinesTableCreateCompanionBuilder,
      $$RecipeLinesTableUpdateCompanionBuilder,
      (RecipeLineRow, $$RecipeLinesTableReferences),
      RecipeLineRow,
      PrefetchHooks Function({bool ingredientId})
    >;
typedef $$AddOnPartsTableCreateCompanionBuilder =
    AddOnPartsCompanion Function({
      required String modifierId,
      required int position,
      required String ingredientId,
      Value<int?> amount,
      Value<String?> replaces,
      Value<int?> percent,
      Value<int> rowid,
    });
typedef $$AddOnPartsTableUpdateCompanionBuilder =
    AddOnPartsCompanion Function({
      Value<String> modifierId,
      Value<int> position,
      Value<String> ingredientId,
      Value<int?> amount,
      Value<String?> replaces,
      Value<int?> percent,
      Value<int> rowid,
    });

final class $$AddOnPartsTableReferences
    extends BaseReferences<_$PosDatabase, $AddOnPartsTable, AddOnPartRow> {
  $$AddOnPartsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $IngredientsTable _ingredientIdTable(_$PosDatabase db) => db
      .ingredients
      .createAlias('add_on_parts__ingredient_id__ingredients__id');

  $$IngredientsTableProcessedTableManager get ingredientId {
    final $_column = $_itemColumn<String>('ingredient_id')!;

    final manager = $$IngredientsTableTableManager(
      $_db,
      $_db.ingredients,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ingredientIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $IngredientsTable _replacesTable(_$PosDatabase db) =>
      db.ingredients.createAlias('add_on_parts__replaces__ingredients__id');

  $$IngredientsTableProcessedTableManager? get replaces {
    final $_column = $_itemColumn<String>('replaces');
    if ($_column == null) return null;
    final manager = $$IngredientsTableTableManager(
      $_db,
      $_db.ingredients,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_replacesTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AddOnPartsTableFilterComposer
    extends Composer<_$PosDatabase, $AddOnPartsTable> {
  $$AddOnPartsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get modifierId => $composableBuilder(
    column: $table.modifierId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get percent => $composableBuilder(
    column: $table.percent,
    builder: (column) => ColumnFilters(column),
  );

  $$IngredientsTableFilterComposer get ingredientId {
    final $$IngredientsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.ingredients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableFilterComposer(
            $db: $db,
            $table: $db.ingredients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IngredientsTableFilterComposer get replaces {
    final $$IngredientsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.replaces,
      referencedTable: $db.ingredients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableFilterComposer(
            $db: $db,
            $table: $db.ingredients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AddOnPartsTableOrderingComposer
    extends Composer<_$PosDatabase, $AddOnPartsTable> {
  $$AddOnPartsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get modifierId => $composableBuilder(
    column: $table.modifierId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get percent => $composableBuilder(
    column: $table.percent,
    builder: (column) => ColumnOrderings(column),
  );

  $$IngredientsTableOrderingComposer get ingredientId {
    final $$IngredientsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.ingredients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableOrderingComposer(
            $db: $db,
            $table: $db.ingredients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IngredientsTableOrderingComposer get replaces {
    final $$IngredientsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.replaces,
      referencedTable: $db.ingredients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableOrderingComposer(
            $db: $db,
            $table: $db.ingredients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AddOnPartsTableAnnotationComposer
    extends Composer<_$PosDatabase, $AddOnPartsTable> {
  $$AddOnPartsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get modifierId => $composableBuilder(
    column: $table.modifierId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get percent =>
      $composableBuilder(column: $table.percent, builder: (column) => column);

  $$IngredientsTableAnnotationComposer get ingredientId {
    final $$IngredientsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.ingredients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableAnnotationComposer(
            $db: $db,
            $table: $db.ingredients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IngredientsTableAnnotationComposer get replaces {
    final $$IngredientsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.replaces,
      referencedTable: $db.ingredients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableAnnotationComposer(
            $db: $db,
            $table: $db.ingredients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AddOnPartsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $AddOnPartsTable,
          AddOnPartRow,
          $$AddOnPartsTableFilterComposer,
          $$AddOnPartsTableOrderingComposer,
          $$AddOnPartsTableAnnotationComposer,
          $$AddOnPartsTableCreateCompanionBuilder,
          $$AddOnPartsTableUpdateCompanionBuilder,
          (AddOnPartRow, $$AddOnPartsTableReferences),
          AddOnPartRow,
          PrefetchHooks Function({bool ingredientId, bool replaces})
        > {
  $$AddOnPartsTableTableManager(_$PosDatabase db, $AddOnPartsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$AddOnPartsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$AddOnPartsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$AddOnPartsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> modifierId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> ingredientId = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<String?> replaces = const Value.absent(),
                Value<int?> percent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AddOnPartsCompanion(
                modifierId: modifierId,
                position: position,
                ingredientId: ingredientId,
                amount: amount,
                replaces: replaces,
                percent: percent,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String modifierId,
                required int position,
                required String ingredientId,
                Value<int?> amount = const Value.absent(),
                Value<String?> replaces = const Value.absent(),
                Value<int?> percent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AddOnPartsCompanion.insert(
                modifierId: modifierId,
                position: position,
                ingredientId: ingredientId,
                amount: amount,
                replaces: replaces,
                percent: percent,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$AddOnPartsTable, AddOnPartRow>(table),
                          $$AddOnPartsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({ingredientId = false, replaces = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (ingredientId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.ingredientId,
                            referencedTable: $$AddOnPartsTableReferences
                                ._ingredientIdTable(db),
                            referencedColumn:
                                $$AddOnPartsTableReferences
                                    ._ingredientIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (replaces) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.replaces,
                            referencedTable: $$AddOnPartsTableReferences
                                ._replacesTable(db),
                            referencedColumn:
                                $$AddOnPartsTableReferences
                                    ._replacesTable(db)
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

typedef $$AddOnPartsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $AddOnPartsTable,
      AddOnPartRow,
      $$AddOnPartsTableFilterComposer,
      $$AddOnPartsTableOrderingComposer,
      $$AddOnPartsTableAnnotationComposer,
      $$AddOnPartsTableCreateCompanionBuilder,
      $$AddOnPartsTableUpdateCompanionBuilder,
      (AddOnPartRow, $$AddOnPartsTableReferences),
      AddOnPartRow,
      PrefetchHooks Function({bool ingredientId, bool replaces})
    >;
typedef $$StockMovementsTableCreateCompanionBuilder =
    StockMovementsCompanion Function({
      Value<int> id,
      required DateTime at,
      required String businessDate,
      required String ingredientId,
      required String kind,
      required int amount,
      required int value,
      Value<String?> reason,
      Value<String?> deliveryId,
      Value<String?> orderId,
      Value<String?> staffId,
    });
typedef $$StockMovementsTableUpdateCompanionBuilder =
    StockMovementsCompanion Function({
      Value<int> id,
      Value<DateTime> at,
      Value<String> businessDate,
      Value<String> ingredientId,
      Value<String> kind,
      Value<int> amount,
      Value<int> value,
      Value<String?> reason,
      Value<String?> deliveryId,
      Value<String?> orderId,
      Value<String?> staffId,
    });

final class $$StockMovementsTableReferences
    extends
        BaseReferences<_$PosDatabase, $StockMovementsTable, StockMovementRow> {
  $$StockMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $IngredientsTable _ingredientIdTable(_$PosDatabase db) => db
      .ingredients
      .createAlias('stock_movements__ingredient_id__ingredients__id');

  $$IngredientsTableProcessedTableManager get ingredientId {
    final $_column = $_itemColumn<String>('ingredient_id')!;

    final manager = $$IngredientsTableTableManager(
      $_db,
      $_db.ingredients,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ingredientIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StockMovementsTableFilterComposer
    extends Composer<_$PosDatabase, $StockMovementsTable> {
  $$StockMovementsTableFilterComposer({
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

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveryId => $composableBuilder(
    column: $table.deliveryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnFilters(column),
  );

  $$IngredientsTableFilterComposer get ingredientId {
    final $$IngredientsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.ingredients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableFilterComposer(
            $db: $db,
            $table: $db.ingredients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableOrderingComposer
    extends Composer<_$PosDatabase, $StockMovementsTable> {
  $$StockMovementsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveryId => $composableBuilder(
    column: $table.deliveryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnOrderings(column),
  );

  $$IngredientsTableOrderingComposer get ingredientId {
    final $$IngredientsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.ingredients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableOrderingComposer(
            $db: $db,
            $table: $db.ingredients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableAnnotationComposer
    extends Composer<_$PosDatabase, $StockMovementsTable> {
  $$StockMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get deliveryId => $composableBuilder(
    column: $table.deliveryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get staffId =>
      $composableBuilder(column: $table.staffId, builder: (column) => column);

  $$IngredientsTableAnnotationComposer get ingredientId {
    final $$IngredientsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.ingredients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableAnnotationComposer(
            $db: $db,
            $table: $db.ingredients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $StockMovementsTable,
          StockMovementRow,
          $$StockMovementsTableFilterComposer,
          $$StockMovementsTableOrderingComposer,
          $$StockMovementsTableAnnotationComposer,
          $$StockMovementsTableCreateCompanionBuilder,
          $$StockMovementsTableUpdateCompanionBuilder,
          (StockMovementRow, $$StockMovementsTableReferences),
          StockMovementRow,
          PrefetchHooks Function({bool ingredientId})
        > {
  $$StockMovementsTableTableManager(
    _$PosDatabase db,
    $StockMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$StockMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$StockMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$StockMovementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> businessDate = const Value.absent(),
                Value<String> ingredientId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> value = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> deliveryId = const Value.absent(),
                Value<String?> orderId = const Value.absent(),
                Value<String?> staffId = const Value.absent(),
              }) => StockMovementsCompanion(
                id: id,
                at: at,
                businessDate: businessDate,
                ingredientId: ingredientId,
                kind: kind,
                amount: amount,
                value: value,
                reason: reason,
                deliveryId: deliveryId,
                orderId: orderId,
                staffId: staffId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime at,
                required String businessDate,
                required String ingredientId,
                required String kind,
                required int amount,
                required int value,
                Value<String?> reason = const Value.absent(),
                Value<String?> deliveryId = const Value.absent(),
                Value<String?> orderId = const Value.absent(),
                Value<String?> staffId = const Value.absent(),
              }) => StockMovementsCompanion.insert(
                id: id,
                at: at,
                businessDate: businessDate,
                ingredientId: ingredientId,
                kind: kind,
                amount: amount,
                value: value,
                reason: reason,
                deliveryId: deliveryId,
                orderId: orderId,
                staffId: staffId,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$StockMovementsTable, StockMovementRow>(
                            table,
                          ),
                          $$StockMovementsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({ingredientId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (ingredientId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.ingredientId,
                            referencedTable: $$StockMovementsTableReferences
                                ._ingredientIdTable(db),
                            referencedColumn:
                                $$StockMovementsTableReferences
                                    ._ingredientIdTable(db)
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

typedef $$StockMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $StockMovementsTable,
      StockMovementRow,
      $$StockMovementsTableFilterComposer,
      $$StockMovementsTableOrderingComposer,
      $$StockMovementsTableAnnotationComposer,
      $$StockMovementsTableCreateCompanionBuilder,
      $$StockMovementsTableUpdateCompanionBuilder,
      (StockMovementRow, $$StockMovementsTableReferences),
      StockMovementRow,
      PrefetchHooks Function({bool ingredientId})
    >;
typedef $$DeliveriesTableCreateCompanionBuilder =
    DeliveriesCompanion Function({
      required String id,
      required DateTime at,
      Value<String?> supplierName,
      required int total,
      Value<String?> expenseId,
      Value<String?> staffId,
      Value<int> rowid,
    });
typedef $$DeliveriesTableUpdateCompanionBuilder =
    DeliveriesCompanion Function({
      Value<String> id,
      Value<DateTime> at,
      Value<String?> supplierName,
      Value<int> total,
      Value<String?> expenseId,
      Value<String?> staffId,
      Value<int> rowid,
    });

class $$DeliveriesTableFilterComposer
    extends Composer<_$PosDatabase, $DeliveriesTable> {
  $$DeliveriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expenseId => $composableBuilder(
    column: $table.expenseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeliveriesTableOrderingComposer
    extends Composer<_$PosDatabase, $DeliveriesTable> {
  $$DeliveriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expenseId => $composableBuilder(
    column: $table.expenseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeliveriesTableAnnotationComposer
    extends Composer<_$PosDatabase, $DeliveriesTable> {
  $$DeliveriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<String> get expenseId =>
      $composableBuilder(column: $table.expenseId, builder: (column) => column);

  GeneratedColumn<String> get staffId =>
      $composableBuilder(column: $table.staffId, builder: (column) => column);
}

class $$DeliveriesTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $DeliveriesTable,
          DeliveryRow,
          $$DeliveriesTableFilterComposer,
          $$DeliveriesTableOrderingComposer,
          $$DeliveriesTableAnnotationComposer,
          $$DeliveriesTableCreateCompanionBuilder,
          $$DeliveriesTableUpdateCompanionBuilder,
          (
            DeliveryRow,
            BaseReferences<_$PosDatabase, $DeliveriesTable, DeliveryRow>,
          ),
          DeliveryRow,
          PrefetchHooks Function()
        > {
  $$DeliveriesTableTableManager(_$PosDatabase db, $DeliveriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$DeliveriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$DeliveriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$DeliveriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String?> supplierName = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<String?> expenseId = const Value.absent(),
                Value<String?> staffId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeliveriesCompanion(
                id: id,
                at: at,
                supplierName: supplierName,
                total: total,
                expenseId: expenseId,
                staffId: staffId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime at,
                Value<String?> supplierName = const Value.absent(),
                required int total,
                Value<String?> expenseId = const Value.absent(),
                Value<String?> staffId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeliveriesCompanion.insert(
                id: id,
                at: at,
                supplierName: supplierName,
                total: total,
                expenseId: expenseId,
                staffId: staffId,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$DeliveriesTable, DeliveryRow>(table),
                          BaseReferences<
                            _$PosDatabase,
                            $DeliveriesTable,
                            DeliveryRow
                          >(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeliveriesTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $DeliveriesTable,
      DeliveryRow,
      $$DeliveriesTableFilterComposer,
      $$DeliveriesTableOrderingComposer,
      $$DeliveriesTableAnnotationComposer,
      $$DeliveriesTableCreateCompanionBuilder,
      $$DeliveriesTableUpdateCompanionBuilder,
      (
        DeliveryRow,
        BaseReferences<_$PosDatabase, $DeliveriesTable, DeliveryRow>,
      ),
      DeliveryRow,
      PrefetchHooks Function()
    >;
typedef $$CustomersTableCreateCompanionBuilder =
    CustomersCompanion Function({
      required String id,
      required String name,
      required DateTime agreedAt,
      Value<String?> phone,
      Value<String?> allergies,
      Value<String?> note,
      Value<String?> birthday,
      Value<bool> canCharge,
      Value<int?> creditLimit,
      Value<int> rowid,
    });
typedef $$CustomersTableUpdateCompanionBuilder =
    CustomersCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<DateTime> agreedAt,
      Value<String?> phone,
      Value<String?> allergies,
      Value<String?> note,
      Value<String?> birthday,
      Value<bool> canCharge,
      Value<int?> creditLimit,
      Value<int> rowid,
    });

class $$CustomersTableFilterComposer
    extends Composer<_$PosDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get agreedAt => $composableBuilder(
    column: $table.agreedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get allergies => $composableBuilder(
    column: $table.allergies,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get birthday => $composableBuilder(
    column: $table.birthday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get canCharge => $composableBuilder(
    column: $table.canCharge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomersTableOrderingComposer
    extends Composer<_$PosDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get agreedAt => $composableBuilder(
    column: $table.agreedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get allergies => $composableBuilder(
    column: $table.allergies,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birthday => $composableBuilder(
    column: $table.birthday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get canCharge => $composableBuilder(
    column: $table.canCharge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomersTableAnnotationComposer
    extends Composer<_$PosDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get agreedAt =>
      $composableBuilder(column: $table.agreedAt, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get allergies =>
      $composableBuilder(column: $table.allergies, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get birthday =>
      $composableBuilder(column: $table.birthday, builder: (column) => column);

  GeneratedColumn<bool> get canCharge =>
      $composableBuilder(column: $table.canCharge, builder: (column) => column);

  GeneratedColumn<int> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => column,
  );
}

class $$CustomersTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $CustomersTable,
          CustomerRow,
          $$CustomersTableFilterComposer,
          $$CustomersTableOrderingComposer,
          $$CustomersTableAnnotationComposer,
          $$CustomersTableCreateCompanionBuilder,
          $$CustomersTableUpdateCompanionBuilder,
          (
            CustomerRow,
            BaseReferences<_$PosDatabase, $CustomersTable, CustomerRow>,
          ),
          CustomerRow,
          PrefetchHooks Function()
        > {
  $$CustomersTableTableManager(_$PosDatabase db, $CustomersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> agreedAt = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> allergies = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> birthday = const Value.absent(),
                Value<bool> canCharge = const Value.absent(),
                Value<int?> creditLimit = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion(
                id: id,
                name: name,
                agreedAt: agreedAt,
                phone: phone,
                allergies: allergies,
                note: note,
                birthday: birthday,
                canCharge: canCharge,
                creditLimit: creditLimit,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required DateTime agreedAt,
                Value<String?> phone = const Value.absent(),
                Value<String?> allergies = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> birthday = const Value.absent(),
                Value<bool> canCharge = const Value.absent(),
                Value<int?> creditLimit = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion.insert(
                id: id,
                name: name,
                agreedAt: agreedAt,
                phone: phone,
                allergies: allergies,
                note: note,
                birthday: birthday,
                canCharge: canCharge,
                creditLimit: creditLimit,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$CustomersTable, CustomerRow>(table),
                          BaseReferences<
                            _$PosDatabase,
                            $CustomersTable,
                            CustomerRow
                          >(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $CustomersTable,
      CustomerRow,
      $$CustomersTableFilterComposer,
      $$CustomersTableOrderingComposer,
      $$CustomersTableAnnotationComposer,
      $$CustomersTableCreateCompanionBuilder,
      $$CustomersTableUpdateCompanionBuilder,
      (
        CustomerRow,
        BaseReferences<_$PosDatabase, $CustomersTable, CustomerRow>,
      ),
      CustomerRow,
      PrefetchHooks Function()
    >;
typedef $$StampsTableCreateCompanionBuilder =
    StampsCompanion Function({
      Value<int> id,
      required String customerId,
      Value<String?> orderId,
      required DateTime at,
      Value<int> earned,
      Value<int> spent,
      Value<String?> reason,
    });
typedef $$StampsTableUpdateCompanionBuilder =
    StampsCompanion Function({
      Value<int> id,
      Value<String> customerId,
      Value<String?> orderId,
      Value<DateTime> at,
      Value<int> earned,
      Value<int> spent,
      Value<String?> reason,
    });

class $$StampsTableFilterComposer
    extends Composer<_$PosDatabase, $StampsTable> {
  $$StampsTableFilterComposer({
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

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get earned => $composableBuilder(
    column: $table.earned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get spent => $composableBuilder(
    column: $table.spent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StampsTableOrderingComposer
    extends Composer<_$PosDatabase, $StampsTable> {
  $$StampsTableOrderingComposer({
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

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get earned => $composableBuilder(
    column: $table.earned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get spent => $composableBuilder(
    column: $table.spent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StampsTableAnnotationComposer
    extends Composer<_$PosDatabase, $StampsTable> {
  $$StampsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<int> get earned =>
      $composableBuilder(column: $table.earned, builder: (column) => column);

  GeneratedColumn<int> get spent =>
      $composableBuilder(column: $table.spent, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);
}

class $$StampsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $StampsTable,
          StampRow,
          $$StampsTableFilterComposer,
          $$StampsTableOrderingComposer,
          $$StampsTableAnnotationComposer,
          $$StampsTableCreateCompanionBuilder,
          $$StampsTableUpdateCompanionBuilder,
          (StampRow, BaseReferences<_$PosDatabase, $StampsTable, StampRow>),
          StampRow,
          PrefetchHooks Function()
        > {
  $$StampsTableTableManager(_$PosDatabase db, $StampsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$StampsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$StampsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$StampsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String?> orderId = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<int> earned = const Value.absent(),
                Value<int> spent = const Value.absent(),
                Value<String?> reason = const Value.absent(),
              }) => StampsCompanion(
                id: id,
                customerId: customerId,
                orderId: orderId,
                at: at,
                earned: earned,
                spent: spent,
                reason: reason,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String customerId,
                Value<String?> orderId = const Value.absent(),
                required DateTime at,
                Value<int> earned = const Value.absent(),
                Value<int> spent = const Value.absent(),
                Value<String?> reason = const Value.absent(),
              }) => StampsCompanion.insert(
                id: id,
                customerId: customerId,
                orderId: orderId,
                at: at,
                earned: earned,
                spent: spent,
                reason: reason,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$StampsTable, StampRow>(table),
                          BaseReferences<_$PosDatabase, $StampsTable, StampRow>(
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

typedef $$StampsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $StampsTable,
      StampRow,
      $$StampsTableFilterComposer,
      $$StampsTableOrderingComposer,
      $$StampsTableAnnotationComposer,
      $$StampsTableCreateCompanionBuilder,
      $$StampsTableUpdateCompanionBuilder,
      (StampRow, BaseReferences<_$PosDatabase, $StampsTable, StampRow>),
      StampRow,
      PrefetchHooks Function()
    >;
typedef $$HeldAccountsTableCreateCompanionBuilder =
    HeldAccountsCompanion Function({
      required String id,
      required String kind,
      required String name,
      Value<String?> code,
      Value<String?> customerId,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$HeldAccountsTableUpdateCompanionBuilder =
    HeldAccountsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> name,
      Value<String?> code,
      Value<String?> customerId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$HeldAccountsTableReferences
    extends BaseReferences<_$PosDatabase, $HeldAccountsTable, HeldAccountRow> {
  $$HeldAccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$HeldMovesTable, List<HeldMoveRow>>
  _heldMovesRefsTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.heldMoves,
    aliasName: 'held_accounts__id__held_moves__held_id',
  );

  $$HeldMovesTableProcessedTableManager get heldMovesRefs {
    final manager = $$HeldMovesTableTableManager(
      $_db,
      $_db.heldMoves,
    ).filter((f) => f.heldId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_heldMovesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CakesTable, List<CakeRow>> _cakesRefsTable(
    _$PosDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cakes,
    aliasName: 'held_accounts__id__cakes__held_id',
  );

  $$CakesTableProcessedTableManager get cakesRefs {
    final manager = $$CakesTableTableManager(
      $_db,
      $_db.cakes,
    ).filter((f) => f.heldId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cakesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BookLoansTable, List<LoanRow>>
  _bookLoansRefsTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.bookLoans,
    aliasName: 'held_accounts__id__book_loans__held_id',
  );

  $$BookLoansTableProcessedTableManager get bookLoansRefs {
    final manager = $$BookLoansTableTableManager(
      $_db,
      $_db.bookLoans,
    ).filter((f) => f.heldId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_bookLoansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$HeldAccountsTableFilterComposer
    extends Composer<_$PosDatabase, $HeldAccountsTable> {
  $$HeldAccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> heldMovesRefs(
    Expression<bool> Function($$HeldMovesTableFilterComposer f) f,
  ) {
    final $$HeldMovesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.heldMoves,
      getReferencedColumn: (t) => t.heldId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HeldMovesTableFilterComposer(
            $db: $db,
            $table: $db.heldMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cakesRefs(
    Expression<bool> Function($$CakesTableFilterComposer f) f,
  ) {
    final $$CakesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cakes,
      getReferencedColumn: (t) => t.heldId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CakesTableFilterComposer(
            $db: $db,
            $table: $db.cakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bookLoansRefs(
    Expression<bool> Function($$BookLoansTableFilterComposer f) f,
  ) {
    final $$BookLoansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookLoans,
      getReferencedColumn: (t) => t.heldId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookLoansTableFilterComposer(
            $db: $db,
            $table: $db.bookLoans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HeldAccountsTableOrderingComposer
    extends Composer<_$PosDatabase, $HeldAccountsTable> {
  $$HeldAccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HeldAccountsTableAnnotationComposer
    extends Composer<_$PosDatabase, $HeldAccountsTable> {
  $$HeldAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> heldMovesRefs<T extends Object>(
    Expression<T> Function($$HeldMovesTableAnnotationComposer a) f,
  ) {
    final $$HeldMovesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.heldMoves,
      getReferencedColumn: (t) => t.heldId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HeldMovesTableAnnotationComposer(
            $db: $db,
            $table: $db.heldMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cakesRefs<T extends Object>(
    Expression<T> Function($$CakesTableAnnotationComposer a) f,
  ) {
    final $$CakesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cakes,
      getReferencedColumn: (t) => t.heldId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CakesTableAnnotationComposer(
            $db: $db,
            $table: $db.cakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bookLoansRefs<T extends Object>(
    Expression<T> Function($$BookLoansTableAnnotationComposer a) f,
  ) {
    final $$BookLoansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookLoans,
      getReferencedColumn: (t) => t.heldId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookLoansTableAnnotationComposer(
            $db: $db,
            $table: $db.bookLoans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HeldAccountsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $HeldAccountsTable,
          HeldAccountRow,
          $$HeldAccountsTableFilterComposer,
          $$HeldAccountsTableOrderingComposer,
          $$HeldAccountsTableAnnotationComposer,
          $$HeldAccountsTableCreateCompanionBuilder,
          $$HeldAccountsTableUpdateCompanionBuilder,
          (HeldAccountRow, $$HeldAccountsTableReferences),
          HeldAccountRow,
          PrefetchHooks Function({
            bool heldMovesRefs,
            bool cakesRefs,
            bool bookLoansRefs,
          })
        > {
  $$HeldAccountsTableTableManager(_$PosDatabase db, $HeldAccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$HeldAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$HeldAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$HeldAccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeldAccountsCompanion(
                id: id,
                kind: kind,
                name: name,
                code: code,
                customerId: customerId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String name,
                Value<String?> code = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => HeldAccountsCompanion.insert(
                id: id,
                kind: kind,
                name: name,
                code: code,
                customerId: customerId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$HeldAccountsTable, HeldAccountRow>(
                            table,
                          ),
                          $$HeldAccountsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            heldMovesRefs = false,
            cakesRefs = false,
            bookLoansRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (heldMovesRefs) db.heldMoves,
                if (cakesRefs) db.cakes,
                if (bookLoansRefs) db.bookLoans,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (heldMovesRefs)
                    await $_getPrefetchedDataByColumns<
                      HeldAccountRow,
                      $HeldAccountsTable,
                      HeldMoveRow,
                      $HeldMovesTable
                    >(
                      currentTable: table,
                      referencedTable: $$HeldAccountsTableReferences
                          ._heldMovesRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$HeldAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).heldMovesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'held_id',
                      typedResults: items,
                    ),
                  if (cakesRefs)
                    await $_getPrefetchedDataByColumns<
                      HeldAccountRow,
                      $HeldAccountsTable,
                      CakeRow,
                      $CakesTable
                    >(
                      currentTable: table,
                      referencedTable: $$HeldAccountsTableReferences
                          ._cakesRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$HeldAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).cakesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'held_id',
                      typedResults: items,
                    ),
                  if (bookLoansRefs)
                    await $_getPrefetchedDataByColumns<
                      HeldAccountRow,
                      $HeldAccountsTable,
                      LoanRow,
                      $BookLoansTable
                    >(
                      currentTable: table,
                      referencedTable: $$HeldAccountsTableReferences
                          ._bookLoansRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$HeldAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).bookLoansRefs,
                      currentColumn: 'id',
                      referencedColumn: 'held_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$HeldAccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $HeldAccountsTable,
      HeldAccountRow,
      $$HeldAccountsTableFilterComposer,
      $$HeldAccountsTableOrderingComposer,
      $$HeldAccountsTableAnnotationComposer,
      $$HeldAccountsTableCreateCompanionBuilder,
      $$HeldAccountsTableUpdateCompanionBuilder,
      (HeldAccountRow, $$HeldAccountsTableReferences),
      HeldAccountRow,
      PrefetchHooks Function({
        bool heldMovesRefs,
        bool cakesRefs,
        bool bookLoansRefs,
      })
    >;
typedef $$HeldMovesTableCreateCompanionBuilder =
    HeldMovesCompanion Function({
      required String id,
      required String heldId,
      required DateTime at,
      required int amount,
      required String methodId,
      required String methodName,
      required String methodKind,
      Value<int> feeBasisPoints,
      Value<String?> reference,
      Value<String?> reason,
      Value<String?> staffId,
      Value<bool> verified,
      Value<int> rowid,
    });
typedef $$HeldMovesTableUpdateCompanionBuilder =
    HeldMovesCompanion Function({
      Value<String> id,
      Value<String> heldId,
      Value<DateTime> at,
      Value<int> amount,
      Value<String> methodId,
      Value<String> methodName,
      Value<String> methodKind,
      Value<int> feeBasisPoints,
      Value<String?> reference,
      Value<String?> reason,
      Value<String?> staffId,
      Value<bool> verified,
      Value<int> rowid,
    });

final class $$HeldMovesTableReferences
    extends BaseReferences<_$PosDatabase, $HeldMovesTable, HeldMoveRow> {
  $$HeldMovesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $HeldAccountsTable _heldIdTable(_$PosDatabase db) =>
      db.heldAccounts.createAlias('held_moves__held_id__held_accounts__id');

  $$HeldAccountsTableProcessedTableManager get heldId {
    final $_column = $_itemColumn<String>('held_id')!;

    final manager = $$HeldAccountsTableTableManager(
      $_db,
      $_db.heldAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_heldIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HeldMovesTableFilterComposer
    extends Composer<_$PosDatabase, $HeldMovesTable> {
  $$HeldMovesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get methodId => $composableBuilder(
    column: $table.methodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get methodName => $composableBuilder(
    column: $table.methodName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get methodKind => $composableBuilder(
    column: $table.methodKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feeBasisPoints => $composableBuilder(
    column: $table.feeBasisPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnFilters(column),
  );

  $$HeldAccountsTableFilterComposer get heldId {
    final $$HeldAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.heldId,
      referencedTable: $db.heldAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HeldAccountsTableFilterComposer(
            $db: $db,
            $table: $db.heldAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HeldMovesTableOrderingComposer
    extends Composer<_$PosDatabase, $HeldMovesTable> {
  $$HeldMovesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get methodId => $composableBuilder(
    column: $table.methodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get methodName => $composableBuilder(
    column: $table.methodName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get methodKind => $composableBuilder(
    column: $table.methodKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feeBasisPoints => $composableBuilder(
    column: $table.feeBasisPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get staffId => $composableBuilder(
    column: $table.staffId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnOrderings(column),
  );

  $$HeldAccountsTableOrderingComposer get heldId {
    final $$HeldAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.heldId,
      referencedTable: $db.heldAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HeldAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.heldAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HeldMovesTableAnnotationComposer
    extends Composer<_$PosDatabase, $HeldMovesTable> {
  $$HeldMovesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get methodId =>
      $composableBuilder(column: $table.methodId, builder: (column) => column);

  GeneratedColumn<String> get methodName => $composableBuilder(
    column: $table.methodName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get methodKind => $composableBuilder(
    column: $table.methodKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get feeBasisPoints => $composableBuilder(
    column: $table.feeBasisPoints,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get staffId =>
      $composableBuilder(column: $table.staffId, builder: (column) => column);

  GeneratedColumn<bool> get verified =>
      $composableBuilder(column: $table.verified, builder: (column) => column);

  $$HeldAccountsTableAnnotationComposer get heldId {
    final $$HeldAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.heldId,
      referencedTable: $db.heldAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HeldAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.heldAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HeldMovesTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $HeldMovesTable,
          HeldMoveRow,
          $$HeldMovesTableFilterComposer,
          $$HeldMovesTableOrderingComposer,
          $$HeldMovesTableAnnotationComposer,
          $$HeldMovesTableCreateCompanionBuilder,
          $$HeldMovesTableUpdateCompanionBuilder,
          (HeldMoveRow, $$HeldMovesTableReferences),
          HeldMoveRow,
          PrefetchHooks Function({bool heldId})
        > {
  $$HeldMovesTableTableManager(_$PosDatabase db, $HeldMovesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$HeldMovesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$HeldMovesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$HeldMovesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> heldId = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> methodId = const Value.absent(),
                Value<String> methodName = const Value.absent(),
                Value<String> methodKind = const Value.absent(),
                Value<int> feeBasisPoints = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> staffId = const Value.absent(),
                Value<bool> verified = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeldMovesCompanion(
                id: id,
                heldId: heldId,
                at: at,
                amount: amount,
                methodId: methodId,
                methodName: methodName,
                methodKind: methodKind,
                feeBasisPoints: feeBasisPoints,
                reference: reference,
                reason: reason,
                staffId: staffId,
                verified: verified,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String heldId,
                required DateTime at,
                required int amount,
                required String methodId,
                required String methodName,
                required String methodKind,
                Value<int> feeBasisPoints = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> staffId = const Value.absent(),
                Value<bool> verified = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeldMovesCompanion.insert(
                id: id,
                heldId: heldId,
                at: at,
                amount: amount,
                methodId: methodId,
                methodName: methodName,
                methodKind: methodKind,
                feeBasisPoints: feeBasisPoints,
                reference: reference,
                reason: reason,
                staffId: staffId,
                verified: verified,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$HeldMovesTable, HeldMoveRow>(table),
                          $$HeldMovesTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({heldId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (heldId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.heldId,
                            referencedTable: $$HeldMovesTableReferences
                                ._heldIdTable(db),
                            referencedColumn:
                                $$HeldMovesTableReferences._heldIdTable(db).id,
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

typedef $$HeldMovesTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $HeldMovesTable,
      HeldMoveRow,
      $$HeldMovesTableFilterComposer,
      $$HeldMovesTableOrderingComposer,
      $$HeldMovesTableAnnotationComposer,
      $$HeldMovesTableCreateCompanionBuilder,
      $$HeldMovesTableUpdateCompanionBuilder,
      (HeldMoveRow, $$HeldMovesTableReferences),
      HeldMoveRow,
      PrefetchHooks Function({bool heldId})
    >;
typedef $$CakesTableCreateCompanionBuilder =
    CakesCompanion Function({
      required String id,
      required DateTime createdAt,
      required String name,
      Value<String?> customerId,
      Value<String?> phone,
      required DateTime pickupAt,
      required String details,
      Value<String?> dedication,
      required int price,
      Value<String?> photo,
      Value<bool> isReady,
      Value<String?> heldId,
      Value<DateTime?> cancelledAt,
      Value<int> rowid,
    });
typedef $$CakesTableUpdateCompanionBuilder =
    CakesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<String> name,
      Value<String?> customerId,
      Value<String?> phone,
      Value<DateTime> pickupAt,
      Value<String> details,
      Value<String?> dedication,
      Value<int> price,
      Value<String?> photo,
      Value<bool> isReady,
      Value<String?> heldId,
      Value<DateTime?> cancelledAt,
      Value<int> rowid,
    });

final class $$CakesTableReferences
    extends BaseReferences<_$PosDatabase, $CakesTable, CakeRow> {
  $$CakesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $HeldAccountsTable _heldIdTable(_$PosDatabase db) =>
      db.heldAccounts.createAlias('cakes__held_id__held_accounts__id');

  $$HeldAccountsTableProcessedTableManager? get heldId {
    final $_column = $_itemColumn<String>('held_id');
    if ($_column == null) return null;
    final manager = $$HeldAccountsTableTableManager(
      $_db,
      $_db.heldAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_heldIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CakesTableFilterComposer extends Composer<_$PosDatabase, $CakesTable> {
  $$CakesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pickupAt => $composableBuilder(
    column: $table.pickupAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dedication => $composableBuilder(
    column: $table.dedication,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isReady => $composableBuilder(
    column: $table.isReady,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => ColumnFilters(column),
  );

  $$HeldAccountsTableFilterComposer get heldId {
    final $$HeldAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.heldId,
      referencedTable: $db.heldAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HeldAccountsTableFilterComposer(
            $db: $db,
            $table: $db.heldAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CakesTableOrderingComposer
    extends Composer<_$PosDatabase, $CakesTable> {
  $$CakesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pickupAt => $composableBuilder(
    column: $table.pickupAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dedication => $composableBuilder(
    column: $table.dedication,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isReady => $composableBuilder(
    column: $table.isReady,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$HeldAccountsTableOrderingComposer get heldId {
    final $$HeldAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.heldId,
      referencedTable: $db.heldAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HeldAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.heldAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CakesTableAnnotationComposer
    extends Composer<_$PosDatabase, $CakesTable> {
  $$CakesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<DateTime> get pickupAt =>
      $composableBuilder(column: $table.pickupAt, builder: (column) => column);

  GeneratedColumn<String> get details =>
      $composableBuilder(column: $table.details, builder: (column) => column);

  GeneratedColumn<String> get dedication => $composableBuilder(
    column: $table.dedication,
    builder: (column) => column,
  );

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get photo =>
      $composableBuilder(column: $table.photo, builder: (column) => column);

  GeneratedColumn<bool> get isReady =>
      $composableBuilder(column: $table.isReady, builder: (column) => column);

  GeneratedColumn<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => column,
  );

  $$HeldAccountsTableAnnotationComposer get heldId {
    final $$HeldAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.heldId,
      referencedTable: $db.heldAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HeldAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.heldAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CakesTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $CakesTable,
          CakeRow,
          $$CakesTableFilterComposer,
          $$CakesTableOrderingComposer,
          $$CakesTableAnnotationComposer,
          $$CakesTableCreateCompanionBuilder,
          $$CakesTableUpdateCompanionBuilder,
          (CakeRow, $$CakesTableReferences),
          CakeRow,
          PrefetchHooks Function({bool heldId})
        > {
  $$CakesTableTableManager(_$PosDatabase db, $CakesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$CakesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$CakesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$CakesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<DateTime> pickupAt = const Value.absent(),
                Value<String> details = const Value.absent(),
                Value<String?> dedication = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<String?> photo = const Value.absent(),
                Value<bool> isReady = const Value.absent(),
                Value<String?> heldId = const Value.absent(),
                Value<DateTime?> cancelledAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CakesCompanion(
                id: id,
                createdAt: createdAt,
                name: name,
                customerId: customerId,
                phone: phone,
                pickupAt: pickupAt,
                details: details,
                dedication: dedication,
                price: price,
                photo: photo,
                isReady: isReady,
                heldId: heldId,
                cancelledAt: cancelledAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required String name,
                Value<String?> customerId = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                required DateTime pickupAt,
                required String details,
                Value<String?> dedication = const Value.absent(),
                required int price,
                Value<String?> photo = const Value.absent(),
                Value<bool> isReady = const Value.absent(),
                Value<String?> heldId = const Value.absent(),
                Value<DateTime?> cancelledAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CakesCompanion.insert(
                id: id,
                createdAt: createdAt,
                name: name,
                customerId: customerId,
                phone: phone,
                pickupAt: pickupAt,
                details: details,
                dedication: dedication,
                price: price,
                photo: photo,
                isReady: isReady,
                heldId: heldId,
                cancelledAt: cancelledAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$CakesTable, CakeRow>(table),
                          $$CakesTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({heldId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (heldId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.heldId,
                            referencedTable: $$CakesTableReferences
                                ._heldIdTable(db),
                            referencedColumn:
                                $$CakesTableReferences._heldIdTable(db).id,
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

typedef $$CakesTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $CakesTable,
      CakeRow,
      $$CakesTableFilterComposer,
      $$CakesTableOrderingComposer,
      $$CakesTableAnnotationComposer,
      $$CakesTableCreateCompanionBuilder,
      $$CakesTableUpdateCompanionBuilder,
      (CakeRow, $$CakesTableReferences),
      CakeRow,
      PrefetchHooks Function({bool heldId})
    >;
typedef $$ShelfItemsTableCreateCompanionBuilder =
    ShelfItemsCompanion Function({
      required String id,
      required String kind,
      required String name,
      Value<String?> detail,
      required int price,
      Value<int?> cost,
      Value<DateTime?> roastedOn,
      Value<int> count,
      Value<bool> hidden,
      Value<int> rowid,
    });
typedef $$ShelfItemsTableUpdateCompanionBuilder =
    ShelfItemsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> name,
      Value<String?> detail,
      Value<int> price,
      Value<int?> cost,
      Value<DateTime?> roastedOn,
      Value<int> count,
      Value<bool> hidden,
      Value<int> rowid,
    });

final class $$ShelfItemsTableReferences
    extends BaseReferences<_$PosDatabase, $ShelfItemsTable, ShelfRow> {
  $$ShelfItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BookLoansTable, List<LoanRow>>
  _bookLoansRefsTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.bookLoans,
    aliasName: 'shelf_items__id__book_loans__shelf_id',
  );

  $$BookLoansTableProcessedTableManager get bookLoansRefs {
    final manager = $$BookLoansTableTableManager(
      $_db,
      $_db.bookLoans,
    ).filter((f) => f.shelfId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_bookLoansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ShelfItemsTableFilterComposer
    extends Composer<_$PosDatabase, $ShelfItemsTable> {
  $$ShelfItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get roastedOn => $composableBuilder(
    column: $table.roastedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> bookLoansRefs(
    Expression<bool> Function($$BookLoansTableFilterComposer f) f,
  ) {
    final $$BookLoansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookLoans,
      getReferencedColumn: (t) => t.shelfId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookLoansTableFilterComposer(
            $db: $db,
            $table: $db.bookLoans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShelfItemsTableOrderingComposer
    extends Composer<_$PosDatabase, $ShelfItemsTable> {
  $$ShelfItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get roastedOn => $composableBuilder(
    column: $table.roastedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShelfItemsTableAnnotationComposer
    extends Composer<_$PosDatabase, $ShelfItemsTable> {
  $$ShelfItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<DateTime> get roastedOn =>
      $composableBuilder(column: $table.roastedOn, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  Expression<T> bookLoansRefs<T extends Object>(
    Expression<T> Function($$BookLoansTableAnnotationComposer a) f,
  ) {
    final $$BookLoansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookLoans,
      getReferencedColumn: (t) => t.shelfId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookLoansTableAnnotationComposer(
            $db: $db,
            $table: $db.bookLoans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShelfItemsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $ShelfItemsTable,
          ShelfRow,
          $$ShelfItemsTableFilterComposer,
          $$ShelfItemsTableOrderingComposer,
          $$ShelfItemsTableAnnotationComposer,
          $$ShelfItemsTableCreateCompanionBuilder,
          $$ShelfItemsTableUpdateCompanionBuilder,
          (ShelfRow, $$ShelfItemsTableReferences),
          ShelfRow,
          PrefetchHooks Function({bool bookLoansRefs})
        > {
  $$ShelfItemsTableTableManager(_$PosDatabase db, $ShelfItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ShelfItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$ShelfItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$ShelfItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<int?> cost = const Value.absent(),
                Value<DateTime?> roastedOn = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShelfItemsCompanion(
                id: id,
                kind: kind,
                name: name,
                detail: detail,
                price: price,
                cost: cost,
                roastedOn: roastedOn,
                count: count,
                hidden: hidden,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String name,
                Value<String?> detail = const Value.absent(),
                required int price,
                Value<int?> cost = const Value.absent(),
                Value<DateTime?> roastedOn = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShelfItemsCompanion.insert(
                id: id,
                kind: kind,
                name: name,
                detail: detail,
                price: price,
                cost: cost,
                roastedOn: roastedOn,
                count: count,
                hidden: hidden,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$ShelfItemsTable, ShelfRow>(table),
                          $$ShelfItemsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({bookLoansRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (bookLoansRefs) db.bookLoans],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (bookLoansRefs)
                    await $_getPrefetchedDataByColumns<
                      ShelfRow,
                      $ShelfItemsTable,
                      LoanRow,
                      $BookLoansTable
                    >(
                      currentTable: table,
                      referencedTable: $$ShelfItemsTableReferences
                          ._bookLoansRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ShelfItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).bookLoansRefs,
                      currentColumn: 'id',
                      referencedColumn: 'shelf_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ShelfItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $ShelfItemsTable,
      ShelfRow,
      $$ShelfItemsTableFilterComposer,
      $$ShelfItemsTableOrderingComposer,
      $$ShelfItemsTableAnnotationComposer,
      $$ShelfItemsTableCreateCompanionBuilder,
      $$ShelfItemsTableUpdateCompanionBuilder,
      (ShelfRow, $$ShelfItemsTableReferences),
      ShelfRow,
      PrefetchHooks Function({bool bookLoansRefs})
    >;
typedef $$BookLoansTableCreateCompanionBuilder =
    BookLoansCompanion Function({
      required String id,
      required String shelfId,
      required String borrower,
      Value<String?> customerId,
      required DateTime lentAt,
      Value<DateTime?> dueOn,
      Value<String?> heldId,
      Value<DateTime?> returnedAt,
      Value<int> rowid,
    });
typedef $$BookLoansTableUpdateCompanionBuilder =
    BookLoansCompanion Function({
      Value<String> id,
      Value<String> shelfId,
      Value<String> borrower,
      Value<String?> customerId,
      Value<DateTime> lentAt,
      Value<DateTime?> dueOn,
      Value<String?> heldId,
      Value<DateTime?> returnedAt,
      Value<int> rowid,
    });

final class $$BookLoansTableReferences
    extends BaseReferences<_$PosDatabase, $BookLoansTable, LoanRow> {
  $$BookLoansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShelfItemsTable _shelfIdTable(_$PosDatabase db) =>
      db.shelfItems.createAlias('book_loans__shelf_id__shelf_items__id');

  $$ShelfItemsTableProcessedTableManager get shelfId {
    final $_column = $_itemColumn<String>('shelf_id')!;

    final manager = $$ShelfItemsTableTableManager(
      $_db,
      $_db.shelfItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shelfIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $HeldAccountsTable _heldIdTable(_$PosDatabase db) =>
      db.heldAccounts.createAlias('book_loans__held_id__held_accounts__id');

  $$HeldAccountsTableProcessedTableManager? get heldId {
    final $_column = $_itemColumn<String>('held_id');
    if ($_column == null) return null;
    final manager = $$HeldAccountsTableTableManager(
      $_db,
      $_db.heldAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_heldIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BookLoansTableFilterComposer
    extends Composer<_$PosDatabase, $BookLoansTable> {
  $$BookLoansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get borrower => $composableBuilder(
    column: $table.borrower,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lentAt => $composableBuilder(
    column: $table.lentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueOn => $composableBuilder(
    column: $table.dueOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get returnedAt => $composableBuilder(
    column: $table.returnedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ShelfItemsTableFilterComposer get shelfId {
    final $$ShelfItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shelfId,
      referencedTable: $db.shelfItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShelfItemsTableFilterComposer(
            $db: $db,
            $table: $db.shelfItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$HeldAccountsTableFilterComposer get heldId {
    final $$HeldAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.heldId,
      referencedTable: $db.heldAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HeldAccountsTableFilterComposer(
            $db: $db,
            $table: $db.heldAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookLoansTableOrderingComposer
    extends Composer<_$PosDatabase, $BookLoansTable> {
  $$BookLoansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get borrower => $composableBuilder(
    column: $table.borrower,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lentAt => $composableBuilder(
    column: $table.lentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueOn => $composableBuilder(
    column: $table.dueOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get returnedAt => $composableBuilder(
    column: $table.returnedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShelfItemsTableOrderingComposer get shelfId {
    final $$ShelfItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shelfId,
      referencedTable: $db.shelfItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShelfItemsTableOrderingComposer(
            $db: $db,
            $table: $db.shelfItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$HeldAccountsTableOrderingComposer get heldId {
    final $$HeldAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.heldId,
      referencedTable: $db.heldAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HeldAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.heldAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookLoansTableAnnotationComposer
    extends Composer<_$PosDatabase, $BookLoansTable> {
  $$BookLoansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get borrower =>
      $composableBuilder(column: $table.borrower, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lentAt =>
      $composableBuilder(column: $table.lentAt, builder: (column) => column);

  GeneratedColumn<DateTime> get dueOn =>
      $composableBuilder(column: $table.dueOn, builder: (column) => column);

  GeneratedColumn<DateTime> get returnedAt => $composableBuilder(
    column: $table.returnedAt,
    builder: (column) => column,
  );

  $$ShelfItemsTableAnnotationComposer get shelfId {
    final $$ShelfItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shelfId,
      referencedTable: $db.shelfItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShelfItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.shelfItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$HeldAccountsTableAnnotationComposer get heldId {
    final $$HeldAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.heldId,
      referencedTable: $db.heldAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HeldAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.heldAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookLoansTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $BookLoansTable,
          LoanRow,
          $$BookLoansTableFilterComposer,
          $$BookLoansTableOrderingComposer,
          $$BookLoansTableAnnotationComposer,
          $$BookLoansTableCreateCompanionBuilder,
          $$BookLoansTableUpdateCompanionBuilder,
          (LoanRow, $$BookLoansTableReferences),
          LoanRow,
          PrefetchHooks Function({bool shelfId, bool heldId})
        > {
  $$BookLoansTableTableManager(_$PosDatabase db, $BookLoansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$BookLoansTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$BookLoansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$BookLoansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> shelfId = const Value.absent(),
                Value<String> borrower = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<DateTime> lentAt = const Value.absent(),
                Value<DateTime?> dueOn = const Value.absent(),
                Value<String?> heldId = const Value.absent(),
                Value<DateTime?> returnedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookLoansCompanion(
                id: id,
                shelfId: shelfId,
                borrower: borrower,
                customerId: customerId,
                lentAt: lentAt,
                dueOn: dueOn,
                heldId: heldId,
                returnedAt: returnedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String shelfId,
                required String borrower,
                Value<String?> customerId = const Value.absent(),
                required DateTime lentAt,
                Value<DateTime?> dueOn = const Value.absent(),
                Value<String?> heldId = const Value.absent(),
                Value<DateTime?> returnedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookLoansCompanion.insert(
                id: id,
                shelfId: shelfId,
                borrower: borrower,
                customerId: customerId,
                lentAt: lentAt,
                dueOn: dueOn,
                heldId: heldId,
                returnedAt: returnedAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$BookLoansTable, LoanRow>(table),
                          $$BookLoansTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({shelfId = false, heldId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (shelfId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.shelfId,
                            referencedTable: $$BookLoansTableReferences
                                ._shelfIdTable(db),
                            referencedColumn:
                                $$BookLoansTableReferences._shelfIdTable(db).id,
                          )
                          as T;
                }
                if (heldId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.heldId,
                            referencedTable: $$BookLoansTableReferences
                                ._heldIdTable(db),
                            referencedColumn:
                                $$BookLoansTableReferences._heldIdTable(db).id,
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

typedef $$BookLoansTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $BookLoansTable,
      LoanRow,
      $$BookLoansTableFilterComposer,
      $$BookLoansTableOrderingComposer,
      $$BookLoansTableAnnotationComposer,
      $$BookLoansTableCreateCompanionBuilder,
      $$BookLoansTableUpdateCompanionBuilder,
      (LoanRow, $$BookLoansTableReferences),
      LoanRow,
      PrefetchHooks Function({bool shelfId, bool heldId})
    >;
typedef $$ShiftsTableCreateCompanionBuilder =
    ShiftsCompanion Function({
      required String id,
      required String staffId,
      required DateTime startedAt,
      Value<DateTime?> endedAt,
      Value<int> rowid,
    });
typedef $$ShiftsTableUpdateCompanionBuilder =
    ShiftsCompanion Function({
      Value<String> id,
      Value<String> staffId,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
      Value<int> rowid,
    });

final class $$ShiftsTableReferences
    extends BaseReferences<_$PosDatabase, $ShiftsTable, ShiftRow> {
  $$ShiftsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ShiftBreaksTable, List<ShiftBreakRow>>
  _shiftBreaksRefsTable(_$PosDatabase db) => MultiTypedResultKey.fromTable(
    db.shiftBreaks,
    aliasName: 'shifts__id__shift_breaks__shift_id',
  );

  $$ShiftBreaksTableProcessedTableManager get shiftBreaksRefs {
    final manager = $$ShiftBreaksTableTableManager(
      $_db,
      $_db.shiftBreaks,
    ).filter((f) => f.shiftId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_shiftBreaksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ShiftsTableFilterComposer
    extends Composer<_$PosDatabase, $ShiftsTable> {
  $$ShiftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get staffId => $composableBuilder(
    column: $table.staffId,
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

  Expression<bool> shiftBreaksRefs(
    Expression<bool> Function($$ShiftBreaksTableFilterComposer f) f,
  ) {
    final $$ShiftBreaksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shiftBreaks,
      getReferencedColumn: (t) => t.shiftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShiftBreaksTableFilterComposer(
            $db: $db,
            $table: $db.shiftBreaks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShiftsTableOrderingComposer
    extends Composer<_$PosDatabase, $ShiftsTable> {
  $$ShiftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get staffId => $composableBuilder(
    column: $table.staffId,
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
}

class $$ShiftsTableAnnotationComposer
    extends Composer<_$PosDatabase, $ShiftsTable> {
  $$ShiftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get staffId =>
      $composableBuilder(column: $table.staffId, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  Expression<T> shiftBreaksRefs<T extends Object>(
    Expression<T> Function($$ShiftBreaksTableAnnotationComposer a) f,
  ) {
    final $$ShiftBreaksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shiftBreaks,
      getReferencedColumn: (t) => t.shiftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShiftBreaksTableAnnotationComposer(
            $db: $db,
            $table: $db.shiftBreaks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShiftsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $ShiftsTable,
          ShiftRow,
          $$ShiftsTableFilterComposer,
          $$ShiftsTableOrderingComposer,
          $$ShiftsTableAnnotationComposer,
          $$ShiftsTableCreateCompanionBuilder,
          $$ShiftsTableUpdateCompanionBuilder,
          (ShiftRow, $$ShiftsTableReferences),
          ShiftRow,
          PrefetchHooks Function({bool shiftBreaksRefs})
        > {
  $$ShiftsTableTableManager(_$PosDatabase db, $ShiftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ShiftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$ShiftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$ShiftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> staffId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShiftsCompanion(
                id: id,
                staffId: staffId,
                startedAt: startedAt,
                endedAt: endedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String staffId,
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShiftsCompanion.insert(
                id: id,
                staffId: staffId,
                startedAt: startedAt,
                endedAt: endedAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$ShiftsTable, ShiftRow>(table),
                          $$ShiftsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({shiftBreaksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (shiftBreaksRefs) db.shiftBreaks],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (shiftBreaksRefs)
                    await $_getPrefetchedDataByColumns<
                      ShiftRow,
                      $ShiftsTable,
                      ShiftBreakRow,
                      $ShiftBreaksTable
                    >(
                      currentTable: table,
                      referencedTable: $$ShiftsTableReferences
                          ._shiftBreaksRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ShiftsTableReferences(
                                db,
                                table,
                                p0,
                              ).shiftBreaksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'shift_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ShiftsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $ShiftsTable,
      ShiftRow,
      $$ShiftsTableFilterComposer,
      $$ShiftsTableOrderingComposer,
      $$ShiftsTableAnnotationComposer,
      $$ShiftsTableCreateCompanionBuilder,
      $$ShiftsTableUpdateCompanionBuilder,
      (ShiftRow, $$ShiftsTableReferences),
      ShiftRow,
      PrefetchHooks Function({bool shiftBreaksRefs})
    >;
typedef $$ShiftBreaksTableCreateCompanionBuilder =
    ShiftBreaksCompanion Function({
      Value<int> id,
      required String shiftId,
      required DateTime startedAt,
      Value<DateTime?> endedAt,
    });
typedef $$ShiftBreaksTableUpdateCompanionBuilder =
    ShiftBreaksCompanion Function({
      Value<int> id,
      Value<String> shiftId,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
    });

final class $$ShiftBreaksTableReferences
    extends BaseReferences<_$PosDatabase, $ShiftBreaksTable, ShiftBreakRow> {
  $$ShiftBreaksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShiftsTable _shiftIdTable(_$PosDatabase db) =>
      db.shifts.createAlias('shift_breaks__shift_id__shifts__id');

  $$ShiftsTableProcessedTableManager get shiftId {
    final $_column = $_itemColumn<String>('shift_id')!;

    final manager = $$ShiftsTableTableManager(
      $_db,
      $_db.shifts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shiftIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ShiftBreaksTableFilterComposer
    extends Composer<_$PosDatabase, $ShiftBreaksTable> {
  $$ShiftBreaksTableFilterComposer({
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

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ShiftsTableFilterComposer get shiftId {
    final $$ShiftsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shiftId,
      referencedTable: $db.shifts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShiftsTableFilterComposer(
            $db: $db,
            $table: $db.shifts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShiftBreaksTableOrderingComposer
    extends Composer<_$PosDatabase, $ShiftBreaksTable> {
  $$ShiftBreaksTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShiftsTableOrderingComposer get shiftId {
    final $$ShiftsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shiftId,
      referencedTable: $db.shifts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShiftsTableOrderingComposer(
            $db: $db,
            $table: $db.shifts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShiftBreaksTableAnnotationComposer
    extends Composer<_$PosDatabase, $ShiftBreaksTable> {
  $$ShiftBreaksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  $$ShiftsTableAnnotationComposer get shiftId {
    final $$ShiftsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shiftId,
      referencedTable: $db.shifts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShiftsTableAnnotationComposer(
            $db: $db,
            $table: $db.shifts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShiftBreaksTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $ShiftBreaksTable,
          ShiftBreakRow,
          $$ShiftBreaksTableFilterComposer,
          $$ShiftBreaksTableOrderingComposer,
          $$ShiftBreaksTableAnnotationComposer,
          $$ShiftBreaksTableCreateCompanionBuilder,
          $$ShiftBreaksTableUpdateCompanionBuilder,
          (ShiftBreakRow, $$ShiftBreaksTableReferences),
          ShiftBreakRow,
          PrefetchHooks Function({bool shiftId})
        > {
  $$ShiftBreaksTableTableManager(_$PosDatabase db, $ShiftBreaksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ShiftBreaksTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$ShiftBreaksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$ShiftBreaksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> shiftId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
              }) => ShiftBreaksCompanion(
                id: id,
                shiftId: shiftId,
                startedAt: startedAt,
                endedAt: endedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String shiftId,
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
              }) => ShiftBreaksCompanion.insert(
                id: id,
                shiftId: shiftId,
                startedAt: startedAt,
                endedAt: endedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable<$ShiftBreaksTable, ShiftBreakRow>(table),
                          $$ShiftBreaksTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({shiftId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                if (shiftId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.shiftId,
                            referencedTable: $$ShiftBreaksTableReferences
                                ._shiftIdTable(db),
                            referencedColumn:
                                $$ShiftBreaksTableReferences
                                    ._shiftIdTable(db)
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

typedef $$ShiftBreaksTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $ShiftBreaksTable,
      ShiftBreakRow,
      $$ShiftBreaksTableFilterComposer,
      $$ShiftBreaksTableOrderingComposer,
      $$ShiftBreaksTableAnnotationComposer,
      $$ShiftBreaksTableCreateCompanionBuilder,
      $$ShiftBreaksTableUpdateCompanionBuilder,
      (ShiftBreakRow, $$ShiftBreaksTableReferences),
      ShiftBreakRow,
      PrefetchHooks Function({bool shiftId})
    >;

class $PosDatabaseManager {
  final _$PosDatabase _db;
  $PosDatabaseManager(this._db);
  $$OrdersTableTableManager get orders =>
      $$OrdersTableTableManager(_db, _db.orders);
  $$OrderLinesTableTableManager get orderLines =>
      $$OrderLinesTableTableManager(_db, _db.orderLines);
  $$LineModifiersTableTableManager get lineModifiers =>
      $$LineModifiersTableTableManager(_db, _db.lineModifiers);
  $$PaymentsTableTableManager get payments =>
      $$PaymentsTableTableManager(_db, _db.payments);
  $$PaymentPhotosTableTableManager get paymentPhotos =>
      $$PaymentPhotosTableTableManager(_db, _db.paymentPhotos);
  $$ReceiptNumbersTableTableManager get receiptNumbers =>
      $$ReceiptNumbersTableTableManager(_db, _db.receiptNumbers);
  $$StaffMembersTableTableManager get staffMembers =>
      $$StaffMembersTableTableManager(_db, _db.staffMembers);
  $$OrderDiscountsTableTableManager get orderDiscounts =>
      $$OrderDiscountsTableTableManager(_db, _db.orderDiscounts);
  $$DiscountHoldersTableTableManager get discountHolders =>
      $$DiscountHoldersTableTableManager(_db, _db.discountHolders);
  $$AuditLogTableTableManager get auditLog =>
      $$AuditLogTableTableManager(_db, _db.auditLog);
  $$CafeTablesTableTableManager get cafeTables =>
      $$CafeTablesTableTableManager(_db, _db.cafeTables);
  $$TableSessionsTableTableManager get tableSessions =>
      $$TableSessionsTableTableManager(_db, _db.tableSessions);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$MenuDocumentsTableTableManager get menuDocuments =>
      $$MenuDocumentsTableTableManager(_db, _db.menuDocuments);
  $$PaymentQrsTableTableManager get paymentQrs =>
      $$PaymentQrsTableTableManager(_db, _db.paymentQrs);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db, _db.expenses);
  $$CashMovementsTableTableManager get cashMovements =>
      $$CashMovementsTableTableManager(_db, _db.cashMovements);
  $$RefundsTableTableManager get refunds =>
      $$RefundsTableTableManager(_db, _db.refunds);
  $$BusinessDaysTableTableManager get businessDays =>
      $$BusinessDaysTableTableManager(_db, _db.businessDays);
  $$AppStateTableTableManager get appState =>
      $$AppStateTableTableManager(_db, _db.appState);
  $$SuppliersTableTableManager get suppliers =>
      $$SuppliersTableTableManager(_db, _db.suppliers);
  $$IngredientsTableTableManager get ingredients =>
      $$IngredientsTableTableManager(_db, _db.ingredients);
  $$RecipeLinesTableTableManager get recipeLines =>
      $$RecipeLinesTableTableManager(_db, _db.recipeLines);
  $$AddOnPartsTableTableManager get addOnParts =>
      $$AddOnPartsTableTableManager(_db, _db.addOnParts);
  $$StockMovementsTableTableManager get stockMovements =>
      $$StockMovementsTableTableManager(_db, _db.stockMovements);
  $$DeliveriesTableTableManager get deliveries =>
      $$DeliveriesTableTableManager(_db, _db.deliveries);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$StampsTableTableManager get stamps =>
      $$StampsTableTableManager(_db, _db.stamps);
  $$HeldAccountsTableTableManager get heldAccounts =>
      $$HeldAccountsTableTableManager(_db, _db.heldAccounts);
  $$HeldMovesTableTableManager get heldMoves =>
      $$HeldMovesTableTableManager(_db, _db.heldMoves);
  $$CakesTableTableManager get cakes =>
      $$CakesTableTableManager(_db, _db.cakes);
  $$ShelfItemsTableTableManager get shelfItems =>
      $$ShelfItemsTableTableManager(_db, _db.shelfItems);
  $$BookLoansTableTableManager get bookLoans =>
      $$BookLoansTableTableManager(_db, _db.bookLoans);
  $$ShiftsTableTableManager get shifts =>
      $$ShiftsTableTableManager(_db, _db.shifts);
  $$ShiftBreaksTableTableManager get shiftBreaks =>
      $$ShiftBreaksTableTableManager(_db, _db.shiftBreaks);
}
