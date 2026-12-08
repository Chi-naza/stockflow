// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sale.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SaleItem _$SaleItemFromJson(Map<String, dynamic> json) {
  return _SaleItem.fromJson(json);
}

/// @nodoc
mixin _$SaleItem {
  String get productId => throw _privateConstructorUsedError;
  String get productName => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;
  int get quantity => throw _privateConstructorUsedError;
  double get unitPrice => throw _privateConstructorUsedError;
  double get unitCost => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SaleItemCopyWith<SaleItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SaleItemCopyWith<$Res> {
  factory $SaleItemCopyWith(SaleItem value, $Res Function(SaleItem) then) =
      _$SaleItemCopyWithImpl<$Res, SaleItem>;
  @useResult
  $Res call(
      {String productId,
      String productName,
      String category,
      int quantity,
      double unitPrice,
      double unitCost});
}

/// @nodoc
class _$SaleItemCopyWithImpl<$Res, $Val extends SaleItem>
    implements $SaleItemCopyWith<$Res> {
  _$SaleItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? productId = null,
    Object? productName = null,
    Object? category = null,
    Object? quantity = null,
    Object? unitPrice = null,
    Object? unitCost = null,
  }) {
    return _then(_value.copyWith(
      productId: null == productId
          ? _value.productId
          : productId // ignore: cast_nullable_to_non_nullable
              as String,
      productName: null == productName
          ? _value.productName
          : productName // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      unitPrice: null == unitPrice
          ? _value.unitPrice
          : unitPrice // ignore: cast_nullable_to_non_nullable
              as double,
      unitCost: null == unitCost
          ? _value.unitCost
          : unitCost // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SaleItemImplCopyWith<$Res>
    implements $SaleItemCopyWith<$Res> {
  factory _$$SaleItemImplCopyWith(
          _$SaleItemImpl value, $Res Function(_$SaleItemImpl) then) =
      __$$SaleItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String productId,
      String productName,
      String category,
      int quantity,
      double unitPrice,
      double unitCost});
}

/// @nodoc
class __$$SaleItemImplCopyWithImpl<$Res>
    extends _$SaleItemCopyWithImpl<$Res, _$SaleItemImpl>
    implements _$$SaleItemImplCopyWith<$Res> {
  __$$SaleItemImplCopyWithImpl(
      _$SaleItemImpl _value, $Res Function(_$SaleItemImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? productId = null,
    Object? productName = null,
    Object? category = null,
    Object? quantity = null,
    Object? unitPrice = null,
    Object? unitCost = null,
  }) {
    return _then(_$SaleItemImpl(
      productId: null == productId
          ? _value.productId
          : productId // ignore: cast_nullable_to_non_nullable
              as String,
      productName: null == productName
          ? _value.productName
          : productName // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      unitPrice: null == unitPrice
          ? _value.unitPrice
          : unitPrice // ignore: cast_nullable_to_non_nullable
              as double,
      unitCost: null == unitCost
          ? _value.unitCost
          : unitCost // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SaleItemImpl extends _SaleItem {
  const _$SaleItemImpl(
      {required this.productId,
      required this.productName,
      required this.category,
      required this.quantity,
      required this.unitPrice,
      required this.unitCost})
      : super._();

  factory _$SaleItemImpl.fromJson(Map<String, dynamic> json) =>
      _$$SaleItemImplFromJson(json);

  @override
  final String productId;
  @override
  final String productName;
  @override
  final String category;
  @override
  final int quantity;
  @override
  final double unitPrice;
  @override
  final double unitCost;

  @override
  String toString() {
    return 'SaleItem(productId: $productId, productName: $productName, category: $category, quantity: $quantity, unitPrice: $unitPrice, unitCost: $unitCost)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SaleItemImpl &&
            (identical(other.productId, productId) ||
                other.productId == productId) &&
            (identical(other.productName, productName) ||
                other.productName == productName) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.unitPrice, unitPrice) ||
                other.unitPrice == unitPrice) &&
            (identical(other.unitCost, unitCost) ||
                other.unitCost == unitCost));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, productId, productName, category,
      quantity, unitPrice, unitCost);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SaleItemImplCopyWith<_$SaleItemImpl> get copyWith =>
      __$$SaleItemImplCopyWithImpl<_$SaleItemImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SaleItemImplToJson(
      this,
    );
  }
}

abstract class _SaleItem extends SaleItem {
  const factory _SaleItem(
      {required final String productId,
      required final String productName,
      required final String category,
      required final int quantity,
      required final double unitPrice,
      required final double unitCost}) = _$SaleItemImpl;
  const _SaleItem._() : super._();

  factory _SaleItem.fromJson(Map<String, dynamic> json) =
      _$SaleItemImpl.fromJson;

  @override
  String get productId;
  @override
  String get productName;
  @override
  String get category;
  @override
  int get quantity;
  @override
  double get unitPrice;
  @override
  double get unitCost;
  @override
  @JsonKey(ignore: true)
  _$$SaleItemImplCopyWith<_$SaleItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SaleTransaction _$SaleTransactionFromJson(Map<String, dynamic> json) {
  return _SaleTransaction.fromJson(json);
}

/// @nodoc
mixin _$SaleTransaction {
  String get id => throw _privateConstructorUsedError;
  List<SaleItem> get items => throw _privateConstructorUsedError;
  double get subtotal => throw _privateConstructorUsedError;
  double get taxAmount => throw _privateConstructorUsedError;
  double get totalAmount => throw _privateConstructorUsedError;
  PaymentMethod get paymentMethod => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  String? get customerName => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SaleTransactionCopyWith<SaleTransaction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SaleTransactionCopyWith<$Res> {
  factory $SaleTransactionCopyWith(
          SaleTransaction value, $Res Function(SaleTransaction) then) =
      _$SaleTransactionCopyWithImpl<$Res, SaleTransaction>;
  @useResult
  $Res call(
      {String id,
      List<SaleItem> items,
      double subtotal,
      double taxAmount,
      double totalAmount,
      PaymentMethod paymentMethod,
      DateTime createdAt,
      String? customerName,
      String? notes});
}

/// @nodoc
class _$SaleTransactionCopyWithImpl<$Res, $Val extends SaleTransaction>
    implements $SaleTransactionCopyWith<$Res> {
  _$SaleTransactionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? items = null,
    Object? subtotal = null,
    Object? taxAmount = null,
    Object? totalAmount = null,
    Object? paymentMethod = null,
    Object? createdAt = null,
    Object? customerName = freezed,
    Object? notes = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      items: null == items
          ? _value.items
          : items // ignore: cast_nullable_to_non_nullable
              as List<SaleItem>,
      subtotal: null == subtotal
          ? _value.subtotal
          : subtotal // ignore: cast_nullable_to_non_nullable
              as double,
      taxAmount: null == taxAmount
          ? _value.taxAmount
          : taxAmount // ignore: cast_nullable_to_non_nullable
              as double,
      totalAmount: null == totalAmount
          ? _value.totalAmount
          : totalAmount // ignore: cast_nullable_to_non_nullable
              as double,
      paymentMethod: null == paymentMethod
          ? _value.paymentMethod
          : paymentMethod // ignore: cast_nullable_to_non_nullable
              as PaymentMethod,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      customerName: freezed == customerName
          ? _value.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String?,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SaleTransactionImplCopyWith<$Res>
    implements $SaleTransactionCopyWith<$Res> {
  factory _$$SaleTransactionImplCopyWith(_$SaleTransactionImpl value,
          $Res Function(_$SaleTransactionImpl) then) =
      __$$SaleTransactionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      List<SaleItem> items,
      double subtotal,
      double taxAmount,
      double totalAmount,
      PaymentMethod paymentMethod,
      DateTime createdAt,
      String? customerName,
      String? notes});
}

/// @nodoc
class __$$SaleTransactionImplCopyWithImpl<$Res>
    extends _$SaleTransactionCopyWithImpl<$Res, _$SaleTransactionImpl>
    implements _$$SaleTransactionImplCopyWith<$Res> {
  __$$SaleTransactionImplCopyWithImpl(
      _$SaleTransactionImpl _value, $Res Function(_$SaleTransactionImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? items = null,
    Object? subtotal = null,
    Object? taxAmount = null,
    Object? totalAmount = null,
    Object? paymentMethod = null,
    Object? createdAt = null,
    Object? customerName = freezed,
    Object? notes = freezed,
  }) {
    return _then(_$SaleTransactionImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      items: null == items
          ? _value._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<SaleItem>,
      subtotal: null == subtotal
          ? _value.subtotal
          : subtotal // ignore: cast_nullable_to_non_nullable
              as double,
      taxAmount: null == taxAmount
          ? _value.taxAmount
          : taxAmount // ignore: cast_nullable_to_non_nullable
              as double,
      totalAmount: null == totalAmount
          ? _value.totalAmount
          : totalAmount // ignore: cast_nullable_to_non_nullable
              as double,
      paymentMethod: null == paymentMethod
          ? _value.paymentMethod
          : paymentMethod // ignore: cast_nullable_to_non_nullable
              as PaymentMethod,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      customerName: freezed == customerName
          ? _value.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String?,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SaleTransactionImpl extends _SaleTransaction {
  const _$SaleTransactionImpl(
      {required this.id,
      required final List<SaleItem> items,
      required this.subtotal,
      required this.taxAmount,
      required this.totalAmount,
      required this.paymentMethod,
      required this.createdAt,
      this.customerName,
      this.notes})
      : _items = items,
        super._();

  factory _$SaleTransactionImpl.fromJson(Map<String, dynamic> json) =>
      _$$SaleTransactionImplFromJson(json);

  @override
  final String id;
  final List<SaleItem> _items;
  @override
  List<SaleItem> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  final double subtotal;
  @override
  final double taxAmount;
  @override
  final double totalAmount;
  @override
  final PaymentMethod paymentMethod;
  @override
  final DateTime createdAt;
  @override
  final String? customerName;
  @override
  final String? notes;

  @override
  String toString() {
    return 'SaleTransaction(id: $id, items: $items, subtotal: $subtotal, taxAmount: $taxAmount, totalAmount: $totalAmount, paymentMethod: $paymentMethod, createdAt: $createdAt, customerName: $customerName, notes: $notes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SaleTransactionImpl &&
            (identical(other.id, id) || other.id == id) &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.subtotal, subtotal) ||
                other.subtotal == subtotal) &&
            (identical(other.taxAmount, taxAmount) ||
                other.taxAmount == taxAmount) &&
            (identical(other.totalAmount, totalAmount) ||
                other.totalAmount == totalAmount) &&
            (identical(other.paymentMethod, paymentMethod) ||
                other.paymentMethod == paymentMethod) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.customerName, customerName) ||
                other.customerName == customerName) &&
            (identical(other.notes, notes) || other.notes == notes));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      const DeepCollectionEquality().hash(_items),
      subtotal,
      taxAmount,
      totalAmount,
      paymentMethod,
      createdAt,
      customerName,
      notes);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SaleTransactionImplCopyWith<_$SaleTransactionImpl> get copyWith =>
      __$$SaleTransactionImplCopyWithImpl<_$SaleTransactionImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SaleTransactionImplToJson(
      this,
    );
  }
}

abstract class _SaleTransaction extends SaleTransaction {
  const factory _SaleTransaction(
      {required final String id,
      required final List<SaleItem> items,
      required final double subtotal,
      required final double taxAmount,
      required final double totalAmount,
      required final PaymentMethod paymentMethod,
      required final DateTime createdAt,
      final String? customerName,
      final String? notes}) = _$SaleTransactionImpl;
  const _SaleTransaction._() : super._();

  factory _SaleTransaction.fromJson(Map<String, dynamic> json) =
      _$SaleTransactionImpl.fromJson;

  @override
  String get id;
  @override
  List<SaleItem> get items;
  @override
  double get subtotal;
  @override
  double get taxAmount;
  @override
  double get totalAmount;
  @override
  PaymentMethod get paymentMethod;
  @override
  DateTime get createdAt;
  @override
  String? get customerName;
  @override
  String? get notes;
  @override
  @JsonKey(ignore: true)
  _$$SaleTransactionImplCopyWith<_$SaleTransactionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
