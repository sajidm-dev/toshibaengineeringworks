// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'issuance_item_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetIssuanceItemModelCollection on Isar {
  IsarCollection<IssuanceItemModel> get issuanceItemModels => this.collection();
}

const IssuanceItemModelSchema = CollectionSchema(
  name: r'IssuanceItemModel',
  id: 4356890488878249236,
  properties: {
    r'insertedAt': PropertySchema(
      id: 0,
      name: r'insertedAt',
      type: IsarType.dateTime,
    ),
    r'issuanceId': PropertySchema(
      id: 1,
      name: r'issuanceId',
      type: IsarType.string,
    ),
    r'quantity': PropertySchema(
      id: 2,
      name: r'quantity',
      type: IsarType.long,
    ),
    r'remoteId': PropertySchema(
      id: 3,
      name: r'remoteId',
      type: IsarType.string,
    ),
    r'sparePartId': PropertySchema(
      id: 4,
      name: r'sparePartId',
      type: IsarType.string,
    )
  },
  estimateSize: _issuanceItemModelEstimateSize,
  serialize: _issuanceItemModelSerialize,
  deserialize: _issuanceItemModelDeserialize,
  deserializeProp: _issuanceItemModelDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _issuanceItemModelGetId,
  getLinks: _issuanceItemModelGetLinks,
  attach: _issuanceItemModelAttach,
  version: '3.1.0+1',
);

int _issuanceItemModelEstimateSize(
  IssuanceItemModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.issuanceId.length * 3;
  bytesCount += 3 + object.remoteId.length * 3;
  bytesCount += 3 + object.sparePartId.length * 3;
  return bytesCount;
}

void _issuanceItemModelSerialize(
  IssuanceItemModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.insertedAt);
  writer.writeString(offsets[1], object.issuanceId);
  writer.writeLong(offsets[2], object.quantity);
  writer.writeString(offsets[3], object.remoteId);
  writer.writeString(offsets[4], object.sparePartId);
}

IssuanceItemModel _issuanceItemModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = IssuanceItemModel();
  object.id = id;
  object.insertedAt = reader.readDateTimeOrNull(offsets[0]);
  object.issuanceId = reader.readString(offsets[1]);
  object.quantity = reader.readLong(offsets[2]);
  object.remoteId = reader.readString(offsets[3]);
  object.sparePartId = reader.readString(offsets[4]);
  return object;
}

P _issuanceItemModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _issuanceItemModelGetId(IssuanceItemModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _issuanceItemModelGetLinks(
    IssuanceItemModel object) {
  return [];
}

void _issuanceItemModelAttach(
    IsarCollection<dynamic> col, Id id, IssuanceItemModel object) {
  object.id = id;
}

extension IssuanceItemModelQueryWhereSort
    on QueryBuilder<IssuanceItemModel, IssuanceItemModel, QWhere> {
  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension IssuanceItemModelQueryWhere
    on QueryBuilder<IssuanceItemModel, IssuanceItemModel, QWhereClause> {
  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterWhereClause>
      idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterWhereClause>
      idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension IssuanceItemModelQueryFilter
    on QueryBuilder<IssuanceItemModel, IssuanceItemModel, QFilterCondition> {
  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      insertedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'insertedAt',
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      insertedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'insertedAt',
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      insertedAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'insertedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      insertedAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'insertedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      insertedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'insertedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      insertedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'insertedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      issuanceIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'issuanceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      issuanceIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'issuanceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      issuanceIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'issuanceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      issuanceIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'issuanceId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      issuanceIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'issuanceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      issuanceIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'issuanceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      issuanceIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'issuanceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      issuanceIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'issuanceId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      issuanceIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'issuanceId',
        value: '',
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      issuanceIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'issuanceId',
        value: '',
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      quantityEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'quantity',
        value: value,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      quantityGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'quantity',
        value: value,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      quantityLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'quantity',
        value: value,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      quantityBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'quantity',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      remoteIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'remoteId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      remoteIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'remoteId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      remoteIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'remoteId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      remoteIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'remoteId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      remoteIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'remoteId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      remoteIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'remoteId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      remoteIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'remoteId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      remoteIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'remoteId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      remoteIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'remoteId',
        value: '',
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      remoteIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'remoteId',
        value: '',
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      sparePartIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sparePartId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      sparePartIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sparePartId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      sparePartIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sparePartId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      sparePartIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sparePartId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      sparePartIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sparePartId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      sparePartIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sparePartId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      sparePartIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sparePartId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      sparePartIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sparePartId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      sparePartIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sparePartId',
        value: '',
      ));
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterFilterCondition>
      sparePartIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sparePartId',
        value: '',
      ));
    });
  }
}

extension IssuanceItemModelQueryObject
    on QueryBuilder<IssuanceItemModel, IssuanceItemModel, QFilterCondition> {}

extension IssuanceItemModelQueryLinks
    on QueryBuilder<IssuanceItemModel, IssuanceItemModel, QFilterCondition> {}

extension IssuanceItemModelQuerySortBy
    on QueryBuilder<IssuanceItemModel, IssuanceItemModel, QSortBy> {
  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      sortByInsertedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'insertedAt', Sort.asc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      sortByInsertedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'insertedAt', Sort.desc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      sortByIssuanceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'issuanceId', Sort.asc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      sortByIssuanceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'issuanceId', Sort.desc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      sortByQuantity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantity', Sort.asc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      sortByQuantityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantity', Sort.desc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      sortByRemoteId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remoteId', Sort.asc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      sortByRemoteIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remoteId', Sort.desc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      sortBySparePartId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sparePartId', Sort.asc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      sortBySparePartIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sparePartId', Sort.desc);
    });
  }
}

extension IssuanceItemModelQuerySortThenBy
    on QueryBuilder<IssuanceItemModel, IssuanceItemModel, QSortThenBy> {
  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      thenByInsertedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'insertedAt', Sort.asc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      thenByInsertedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'insertedAt', Sort.desc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      thenByIssuanceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'issuanceId', Sort.asc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      thenByIssuanceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'issuanceId', Sort.desc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      thenByQuantity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantity', Sort.asc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      thenByQuantityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantity', Sort.desc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      thenByRemoteId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remoteId', Sort.asc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      thenByRemoteIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'remoteId', Sort.desc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      thenBySparePartId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sparePartId', Sort.asc);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QAfterSortBy>
      thenBySparePartIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sparePartId', Sort.desc);
    });
  }
}

extension IssuanceItemModelQueryWhereDistinct
    on QueryBuilder<IssuanceItemModel, IssuanceItemModel, QDistinct> {
  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QDistinct>
      distinctByInsertedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'insertedAt');
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QDistinct>
      distinctByIssuanceId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'issuanceId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QDistinct>
      distinctByQuantity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'quantity');
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QDistinct>
      distinctByRemoteId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'remoteId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<IssuanceItemModel, IssuanceItemModel, QDistinct>
      distinctBySparePartId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sparePartId', caseSensitive: caseSensitive);
    });
  }
}

extension IssuanceItemModelQueryProperty
    on QueryBuilder<IssuanceItemModel, IssuanceItemModel, QQueryProperty> {
  QueryBuilder<IssuanceItemModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<IssuanceItemModel, DateTime?, QQueryOperations>
      insertedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'insertedAt');
    });
  }

  QueryBuilder<IssuanceItemModel, String, QQueryOperations>
      issuanceIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'issuanceId');
    });
  }

  QueryBuilder<IssuanceItemModel, int, QQueryOperations> quantityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'quantity');
    });
  }

  QueryBuilder<IssuanceItemModel, String, QQueryOperations> remoteIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'remoteId');
    });
  }

  QueryBuilder<IssuanceItemModel, String, QQueryOperations>
      sparePartIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sparePartId');
    });
  }
}
