// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CategoriesTable extends Categories with TableInfo<$CategoriesTable, Category>{
@override final GeneratedDatabase attachedDatabase;
final String? _alias;
$CategoriesTable(this.attachedDatabase, [this._alias]);
static const VerificationMeta _idMeta = const VerificationMeta('id');
@override
late final GeneratedColumn<int> id = GeneratedColumn<int>('id', aliasedName, false, hasAutoIncrement: true, type: DriftSqlType.int, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
static const VerificationMeta _nameMeta = const VerificationMeta('name');
@override
late final GeneratedColumn<String> name = GeneratedColumn<String>('name', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
@override
late final GeneratedColumn<String> emoji = GeneratedColumn<String>('emoji', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
@override
late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>('created_at', aliasedName, false, type: DriftSqlType.dateTime, requiredDuringInsert: false, defaultValue: currentDateAndTime);
static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
@override
late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>('updated_at', aliasedName, false, type: DriftSqlType.dateTime, requiredDuringInsert: false, defaultValue: currentDateAndTime);
static const VerificationMeta _orderMeta = const VerificationMeta('order');
@override
late final GeneratedColumn<int> order = GeneratedColumn<int>('order', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: false, defaultValue: const Constant(0));
@override
List<GeneratedColumn> get $columns => [id, name, emoji, createdAt, updatedAt, order];
@override
String get aliasedName => _alias ?? actualTableName;
@override
 String get actualTableName => $name;
static const String $name = 'categories';
@override
VerificationContext validateIntegrity(Insertable<Category> instance, {bool isInserting = false}) {
final context = VerificationContext();
final data = instance.toColumns(true);
if (data.containsKey('id')) {
context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));}if (data.containsKey('name')) {
context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));} else if (isInserting) {
context.missing(_nameMeta);
}
if (data.containsKey('emoji')) {
context.handle(_emojiMeta, emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta));} else if (isInserting) {
context.missing(_emojiMeta);
}
if (data.containsKey('created_at')) {
context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));}if (data.containsKey('updated_at')) {
context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));}if (data.containsKey('order')) {
context.handle(_orderMeta, order.isAcceptableOrUnknown(data['order']!, _orderMeta));}return context;
}
@override
Set<GeneratedColumn> get $primaryKey => {id};
@override Category map(Map<String, dynamic> data, {String? tablePrefix})  {
final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';return Category(id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!, name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!, emoji: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}emoji'])!, createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!, updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!, order: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}order'])!, );
}
@override
$CategoriesTable createAlias(String alias) {
return $CategoriesTable(attachedDatabase, alias);}}class Category extends DataClass implements Insertable<Category> 
{
final int id;
final String name;
final String emoji;
final DateTime createdAt;
final DateTime updatedAt;
final int order;
const Category({required this.id, required this.name, required this.emoji, required this.createdAt, required this.updatedAt, required this.order});@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};map['id'] = Variable<int>(id);
map['name'] = Variable<String>(name);
map['emoji'] = Variable<String>(emoji);
map['created_at'] = Variable<DateTime>(createdAt);
map['updated_at'] = Variable<DateTime>(updatedAt);
map['order'] = Variable<int>(order);
return map; 
}
CategoriesCompanion toCompanion(bool nullToAbsent) {
return CategoriesCompanion(id: Value(id),name: Value(name),emoji: Value(emoji),createdAt: Value(createdAt),updatedAt: Value(updatedAt),order: Value(order),);
}
factory Category.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return Category(id: serializer.fromJson<int>(json['id']),name: serializer.fromJson<String>(json['name']),emoji: serializer.fromJson<String>(json['emoji']),createdAt: serializer.fromJson<DateTime>(json['createdAt']),updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),order: serializer.fromJson<int>(json['order']),);}
@override Map<String, dynamic> toJson({ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return <String, dynamic>{
'id': serializer.toJson<int>(id),'name': serializer.toJson<String>(name),'emoji': serializer.toJson<String>(emoji),'createdAt': serializer.toJson<DateTime>(createdAt),'updatedAt': serializer.toJson<DateTime>(updatedAt),'order': serializer.toJson<int>(order),};}Category copyWith({int? id,String? name,String? emoji,DateTime? createdAt,DateTime? updatedAt,int? order}) => Category(id: id ?? this.id,name: name ?? this.name,emoji: emoji ?? this.emoji,createdAt: createdAt ?? this.createdAt,updatedAt: updatedAt ?? this.updatedAt,order: order ?? this.order,);Category copyWithCompanion(CategoriesCompanion data) {
return Category(
id: data.id.present ? data.id.value : this.id,name: data.name.present ? data.name.value : this.name,emoji: data.emoji.present ? data.emoji.value : this.emoji,createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,order: data.order.present ? data.order.value : this.order,);
}
@override
String toString() {return (StringBuffer('Category(')..write('id: $id, ')..write('name: $name, ')..write('emoji: $emoji, ')..write('createdAt: $createdAt, ')..write('updatedAt: $updatedAt, ')..write('order: $order')..write(')')).toString();}
@override
 int get hashCode => Object.hash(id, name, emoji, createdAt, updatedAt, order);@override
bool operator ==(Object other) => identical(this, other) || (other is Category && other.id == this.id && other.name == this.name && other.emoji == this.emoji && other.createdAt == this.createdAt && other.updatedAt == this.updatedAt && other.order == this.order);
}class CategoriesCompanion extends UpdateCompanion<Category> {
final Value<int> id;
final Value<String> name;
final Value<String> emoji;
final Value<DateTime> createdAt;
final Value<DateTime> updatedAt;
final Value<int> order;
const CategoriesCompanion({this.id = const Value.absent(),this.name = const Value.absent(),this.emoji = const Value.absent(),this.createdAt = const Value.absent(),this.updatedAt = const Value.absent(),this.order = const Value.absent(),});
CategoriesCompanion.insert({this.id = const Value.absent(),required String name,required String emoji,this.createdAt = const Value.absent(),this.updatedAt = const Value.absent(),this.order = const Value.absent(),}): name = Value(name), emoji = Value(emoji);
static Insertable<Category> custom({Expression<int>? id, 
Expression<String>? name, 
Expression<String>? emoji, 
Expression<DateTime>? createdAt, 
Expression<DateTime>? updatedAt, 
Expression<int>? order, 
}) {
return RawValuesInsertable({if (id != null)'id': id,if (name != null)'name': name,if (emoji != null)'emoji': emoji,if (createdAt != null)'created_at': createdAt,if (updatedAt != null)'updated_at': updatedAt,if (order != null)'order': order,});
}CategoriesCompanion copyWith({Value<int>? id, Value<String>? name, Value<String>? emoji, Value<DateTime>? createdAt, Value<DateTime>? updatedAt, Value<int>? order}) {
return CategoriesCompanion(id: id ?? this.id,name: name ?? this.name,emoji: emoji ?? this.emoji,createdAt: createdAt ?? this.createdAt,updatedAt: updatedAt ?? this.updatedAt,order: order ?? this.order,);
}
@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};if (id.present) {
map['id'] = Variable<int>(id.value);}
if (name.present) {
map['name'] = Variable<String>(name.value);}
if (emoji.present) {
map['emoji'] = Variable<String>(emoji.value);}
if (createdAt.present) {
map['created_at'] = Variable<DateTime>(createdAt.value);}
if (updatedAt.present) {
map['updated_at'] = Variable<DateTime>(updatedAt.value);}
if (order.present) {
map['order'] = Variable<int>(order.value);}
return map; 
}
@override
String toString() {return (StringBuffer('CategoriesCompanion(')..write('id: $id, ')..write('name: $name, ')..write('emoji: $emoji, ')..write('createdAt: $createdAt, ')..write('updatedAt: $updatedAt, ')..write('order: $order')..write(')')).toString();}
}
class $HobbyObjectsTable extends HobbyObjects with TableInfo<$HobbyObjectsTable, HobbyObject>{
@override final GeneratedDatabase attachedDatabase;
final String? _alias;
$HobbyObjectsTable(this.attachedDatabase, [this._alias]);
static const VerificationMeta _idMeta = const VerificationMeta('id');
@override
late final GeneratedColumn<int> id = GeneratedColumn<int>('id', aliasedName, false, hasAutoIncrement: true, type: DriftSqlType.int, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
static const VerificationMeta _categoryIdMeta = const VerificationMeta('categoryId');
@override
late final GeneratedColumn<int> categoryId = GeneratedColumn<int>('category_id', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
static const VerificationMeta _statusMeta = const VerificationMeta('status');
@override
late final GeneratedColumnWithTypeConverter<HobbyObjectStatus, int> status = GeneratedColumn<int>('status', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: false, defaultValue: Constant(HobbyObjectStatus.queued.index)).withConverter<HobbyObjectStatus>($HobbyObjectsTable.$converterstatus);
static const VerificationMeta _nameMeta = const VerificationMeta('name');
@override
late final GeneratedColumn<String> name = GeneratedColumn<String>('name', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
@override
late final GeneratedColumn<String> emoji = GeneratedColumn<String>('emoji', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
static const VerificationMeta _startDateMeta = const VerificationMeta('startDate');
@override
late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>('start_date', aliasedName, true, type: DriftSqlType.dateTime, requiredDuringInsert: false);
static const VerificationMeta _endDateMeta = const VerificationMeta('endDate');
@override
late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>('end_date', aliasedName, true, type: DriftSqlType.dateTime, requiredDuringInsert: false);
static const VerificationMeta _reviewTextMeta = const VerificationMeta('reviewText');
@override
late final GeneratedColumn<String> reviewText = GeneratedColumn<String>('review_text', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
@override
late final GeneratedColumn<int> rating = GeneratedColumn<int>('rating', aliasedName, true, type: DriftSqlType.int, requiredDuringInsert: false);
static const VerificationMeta _activePeriodsMeta = const VerificationMeta('activePeriods');
@override
late final GeneratedColumn<String> activePeriods = GeneratedColumn<String>('active_periods', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
@override
late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>('created_at', aliasedName, false, type: DriftSqlType.dateTime, requiredDuringInsert: false, defaultValue: currentDateAndTime);
static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
@override
late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>('updated_at', aliasedName, false, type: DriftSqlType.dateTime, requiredDuringInsert: false, defaultValue: currentDateAndTime);
@override
List<GeneratedColumn> get $columns => [id, categoryId, status, name, emoji, startDate, endDate, reviewText, rating, activePeriods, createdAt, updatedAt];
@override
String get aliasedName => _alias ?? actualTableName;
@override
 String get actualTableName => $name;
static const String $name = 'hobby_objects';
@override
VerificationContext validateIntegrity(Insertable<HobbyObject> instance, {bool isInserting = false}) {
final context = VerificationContext();
final data = instance.toColumns(true);
if (data.containsKey('id')) {
context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));}if (data.containsKey('category_id')) {
context.handle(_categoryIdMeta, categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta));} else if (isInserting) {
context.missing(_categoryIdMeta);
}
context.handle(_statusMeta, const VerificationResult.success());if (data.containsKey('name')) {
context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));} else if (isInserting) {
context.missing(_nameMeta);
}
if (data.containsKey('emoji')) {
context.handle(_emojiMeta, emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta));} else if (isInserting) {
context.missing(_emojiMeta);
}
if (data.containsKey('start_date')) {
context.handle(_startDateMeta, startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));}if (data.containsKey('end_date')) {
context.handle(_endDateMeta, endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));}if (data.containsKey('review_text')) {
context.handle(_reviewTextMeta, reviewText.isAcceptableOrUnknown(data['review_text']!, _reviewTextMeta));}if (data.containsKey('rating')) {
context.handle(_ratingMeta, rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta));}if (data.containsKey('active_periods')) {
context.handle(_activePeriodsMeta, activePeriods.isAcceptableOrUnknown(data['active_periods']!, _activePeriodsMeta));}if (data.containsKey('created_at')) {
context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));}if (data.containsKey('updated_at')) {
context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));}return context;
}
@override
Set<GeneratedColumn> get $primaryKey => {id};
@override HobbyObject map(Map<String, dynamic> data, {String? tablePrefix})  {
final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';return HobbyObject(id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!, categoryId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}category_id'])!, status: $HobbyObjectsTable.$converterstatus.fromSql(attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}status'])!), name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!, emoji: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}emoji'])!, startDate: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}start_date']), endDate: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}end_date']), reviewText: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}review_text']), rating: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}rating']), activePeriods: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}active_periods']), createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!, updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!, );
}
@override
$HobbyObjectsTable createAlias(String alias) {
return $HobbyObjectsTable(attachedDatabase, alias);}static JsonTypeConverter2<HobbyObjectStatus,int,int> $converterstatus = const EnumIndexConverter<HobbyObjectStatus>(HobbyObjectStatus.values);}class HobbyObject extends DataClass implements Insertable<HobbyObject> 
{
final int id;
final int categoryId;
final HobbyObjectStatus status;
final String name;
final String emoji;
final DateTime? startDate;
final DateTime? endDate;
final String? reviewText;
final int? rating;
final String? activePeriods;
final DateTime createdAt;
final DateTime updatedAt;
const HobbyObject({required this.id, required this.categoryId, required this.status, required this.name, required this.emoji, this.startDate, this.endDate, this.reviewText, this.rating, this.activePeriods, required this.createdAt, required this.updatedAt});@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};map['id'] = Variable<int>(id);
map['category_id'] = Variable<int>(categoryId);
{map['status'] = Variable<int>($HobbyObjectsTable.$converterstatus.toSql(status));
}map['name'] = Variable<String>(name);
map['emoji'] = Variable<String>(emoji);
if (!nullToAbsent || startDate != null){map['start_date'] = Variable<DateTime>(startDate);
}if (!nullToAbsent || endDate != null){map['end_date'] = Variable<DateTime>(endDate);
}if (!nullToAbsent || reviewText != null){map['review_text'] = Variable<String>(reviewText);
}if (!nullToAbsent || rating != null){map['rating'] = Variable<int>(rating);
}if (!nullToAbsent || activePeriods != null){map['active_periods'] = Variable<String>(activePeriods);
}map['created_at'] = Variable<DateTime>(createdAt);
map['updated_at'] = Variable<DateTime>(updatedAt);
return map; 
}
HobbyObjectsCompanion toCompanion(bool nullToAbsent) {
return HobbyObjectsCompanion(id: Value(id),categoryId: Value(categoryId),status: Value(status),name: Value(name),emoji: Value(emoji),startDate: startDate == null && nullToAbsent ? const Value.absent() : Value(startDate),endDate: endDate == null && nullToAbsent ? const Value.absent() : Value(endDate),reviewText: reviewText == null && nullToAbsent ? const Value.absent() : Value(reviewText),rating: rating == null && nullToAbsent ? const Value.absent() : Value(rating),activePeriods: activePeriods == null && nullToAbsent ? const Value.absent() : Value(activePeriods),createdAt: Value(createdAt),updatedAt: Value(updatedAt),);
}
factory HobbyObject.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return HobbyObject(id: serializer.fromJson<int>(json['id']),categoryId: serializer.fromJson<int>(json['categoryId']),status: $HobbyObjectsTable.$converterstatus.fromJson(serializer.fromJson<int>(json['status'])),name: serializer.fromJson<String>(json['name']),emoji: serializer.fromJson<String>(json['emoji']),startDate: serializer.fromJson<DateTime?>(json['startDate']),endDate: serializer.fromJson<DateTime?>(json['endDate']),reviewText: serializer.fromJson<String?>(json['reviewText']),rating: serializer.fromJson<int?>(json['rating']),activePeriods: serializer.fromJson<String?>(json['activePeriods']),createdAt: serializer.fromJson<DateTime>(json['createdAt']),updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),);}
@override Map<String, dynamic> toJson({ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return <String, dynamic>{
'id': serializer.toJson<int>(id),'categoryId': serializer.toJson<int>(categoryId),'status': serializer.toJson<int>($HobbyObjectsTable.$converterstatus.toJson(status)),'name': serializer.toJson<String>(name),'emoji': serializer.toJson<String>(emoji),'startDate': serializer.toJson<DateTime?>(startDate),'endDate': serializer.toJson<DateTime?>(endDate),'reviewText': serializer.toJson<String?>(reviewText),'rating': serializer.toJson<int?>(rating),'activePeriods': serializer.toJson<String?>(activePeriods),'createdAt': serializer.toJson<DateTime>(createdAt),'updatedAt': serializer.toJson<DateTime>(updatedAt),};}HobbyObject copyWith({int? id,int? categoryId,HobbyObjectStatus? status,String? name,String? emoji,Value<DateTime?> startDate = const Value.absent(),Value<DateTime?> endDate = const Value.absent(),Value<String?> reviewText = const Value.absent(),Value<int?> rating = const Value.absent(),Value<String?> activePeriods = const Value.absent(),DateTime? createdAt,DateTime? updatedAt}) => HobbyObject(id: id ?? this.id,categoryId: categoryId ?? this.categoryId,status: status ?? this.status,name: name ?? this.name,emoji: emoji ?? this.emoji,startDate: startDate.present ? startDate.value : this.startDate,endDate: endDate.present ? endDate.value : this.endDate,reviewText: reviewText.present ? reviewText.value : this.reviewText,rating: rating.present ? rating.value : this.rating,activePeriods: activePeriods.present ? activePeriods.value : this.activePeriods,createdAt: createdAt ?? this.createdAt,updatedAt: updatedAt ?? this.updatedAt,);HobbyObject copyWithCompanion(HobbyObjectsCompanion data) {
return HobbyObject(
id: data.id.present ? data.id.value : this.id,categoryId: data.categoryId.present ? data.categoryId.value : this.categoryId,status: data.status.present ? data.status.value : this.status,name: data.name.present ? data.name.value : this.name,emoji: data.emoji.present ? data.emoji.value : this.emoji,startDate: data.startDate.present ? data.startDate.value : this.startDate,endDate: data.endDate.present ? data.endDate.value : this.endDate,reviewText: data.reviewText.present ? data.reviewText.value : this.reviewText,rating: data.rating.present ? data.rating.value : this.rating,activePeriods: data.activePeriods.present ? data.activePeriods.value : this.activePeriods,createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,);
}
@override
String toString() {return (StringBuffer('HobbyObject(')..write('id: $id, ')..write('categoryId: $categoryId, ')..write('status: $status, ')..write('name: $name, ')..write('emoji: $emoji, ')..write('startDate: $startDate, ')..write('endDate: $endDate, ')..write('reviewText: $reviewText, ')..write('rating: $rating, ')..write('activePeriods: $activePeriods, ')..write('createdAt: $createdAt, ')..write('updatedAt: $updatedAt')..write(')')).toString();}
@override
 int get hashCode => Object.hash(id, categoryId, status, name, emoji, startDate, endDate, reviewText, rating, activePeriods, createdAt, updatedAt);@override
bool operator ==(Object other) => identical(this, other) || (other is HobbyObject && other.id == this.id && other.categoryId == this.categoryId && other.status == this.status && other.name == this.name && other.emoji == this.emoji && other.startDate == this.startDate && other.endDate == this.endDate && other.reviewText == this.reviewText && other.rating == this.rating && other.activePeriods == this.activePeriods && other.createdAt == this.createdAt && other.updatedAt == this.updatedAt);
}class HobbyObjectsCompanion extends UpdateCompanion<HobbyObject> {
final Value<int> id;
final Value<int> categoryId;
final Value<HobbyObjectStatus> status;
final Value<String> name;
final Value<String> emoji;
final Value<DateTime?> startDate;
final Value<DateTime?> endDate;
final Value<String?> reviewText;
final Value<int?> rating;
final Value<String?> activePeriods;
final Value<DateTime> createdAt;
final Value<DateTime> updatedAt;
const HobbyObjectsCompanion({this.id = const Value.absent(),this.categoryId = const Value.absent(),this.status = const Value.absent(),this.name = const Value.absent(),this.emoji = const Value.absent(),this.startDate = const Value.absent(),this.endDate = const Value.absent(),this.reviewText = const Value.absent(),this.rating = const Value.absent(),this.activePeriods = const Value.absent(),this.createdAt = const Value.absent(),this.updatedAt = const Value.absent(),});
HobbyObjectsCompanion.insert({this.id = const Value.absent(),required int categoryId,this.status = const Value.absent(),required String name,required String emoji,this.startDate = const Value.absent(),this.endDate = const Value.absent(),this.reviewText = const Value.absent(),this.rating = const Value.absent(),this.activePeriods = const Value.absent(),this.createdAt = const Value.absent(),this.updatedAt = const Value.absent(),}): categoryId = Value(categoryId), name = Value(name), emoji = Value(emoji);
static Insertable<HobbyObject> custom({Expression<int>? id, 
Expression<int>? categoryId, 
Expression<int>? status, 
Expression<String>? name, 
Expression<String>? emoji, 
Expression<DateTime>? startDate, 
Expression<DateTime>? endDate, 
Expression<String>? reviewText, 
Expression<int>? rating, 
Expression<String>? activePeriods, 
Expression<DateTime>? createdAt, 
Expression<DateTime>? updatedAt, 
}) {
return RawValuesInsertable({if (id != null)'id': id,if (categoryId != null)'category_id': categoryId,if (status != null)'status': status,if (name != null)'name': name,if (emoji != null)'emoji': emoji,if (startDate != null)'start_date': startDate,if (endDate != null)'end_date': endDate,if (reviewText != null)'review_text': reviewText,if (rating != null)'rating': rating,if (activePeriods != null)'active_periods': activePeriods,if (createdAt != null)'created_at': createdAt,if (updatedAt != null)'updated_at': updatedAt,});
}HobbyObjectsCompanion copyWith({Value<int>? id, Value<int>? categoryId, Value<HobbyObjectStatus>? status, Value<String>? name, Value<String>? emoji, Value<DateTime?>? startDate, Value<DateTime?>? endDate, Value<String?>? reviewText, Value<int?>? rating, Value<String?>? activePeriods, Value<DateTime>? createdAt, Value<DateTime>? updatedAt}) {
return HobbyObjectsCompanion(id: id ?? this.id,categoryId: categoryId ?? this.categoryId,status: status ?? this.status,name: name ?? this.name,emoji: emoji ?? this.emoji,startDate: startDate ?? this.startDate,endDate: endDate ?? this.endDate,reviewText: reviewText ?? this.reviewText,rating: rating ?? this.rating,activePeriods: activePeriods ?? this.activePeriods,createdAt: createdAt ?? this.createdAt,updatedAt: updatedAt ?? this.updatedAt,);
}
@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};if (id.present) {
map['id'] = Variable<int>(id.value);}
if (categoryId.present) {
map['category_id'] = Variable<int>(categoryId.value);}
if (status.present) {
map['status'] = Variable<int>($HobbyObjectsTable.$converterstatus.toSql(status.value));}
if (name.present) {
map['name'] = Variable<String>(name.value);}
if (emoji.present) {
map['emoji'] = Variable<String>(emoji.value);}
if (startDate.present) {
map['start_date'] = Variable<DateTime>(startDate.value);}
if (endDate.present) {
map['end_date'] = Variable<DateTime>(endDate.value);}
if (reviewText.present) {
map['review_text'] = Variable<String>(reviewText.value);}
if (rating.present) {
map['rating'] = Variable<int>(rating.value);}
if (activePeriods.present) {
map['active_periods'] = Variable<String>(activePeriods.value);}
if (createdAt.present) {
map['created_at'] = Variable<DateTime>(createdAt.value);}
if (updatedAt.present) {
map['updated_at'] = Variable<DateTime>(updatedAt.value);}
return map; 
}
@override
String toString() {return (StringBuffer('HobbyObjectsCompanion(')..write('id: $id, ')..write('categoryId: $categoryId, ')..write('status: $status, ')..write('name: $name, ')..write('emoji: $emoji, ')..write('startDate: $startDate, ')..write('endDate: $endDate, ')..write('reviewText: $reviewText, ')..write('rating: $rating, ')..write('activePeriods: $activePeriods, ')..write('createdAt: $createdAt, ')..write('updatedAt: $updatedAt')..write(')')).toString();}
}
class $NotesTable extends Notes with TableInfo<$NotesTable, Note>{
@override final GeneratedDatabase attachedDatabase;
final String? _alias;
$NotesTable(this.attachedDatabase, [this._alias]);
static const VerificationMeta _idMeta = const VerificationMeta('id');
@override
late final GeneratedColumn<int> id = GeneratedColumn<int>('id', aliasedName, false, hasAutoIncrement: true, type: DriftSqlType.int, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
static const VerificationMeta _objectIdMeta = const VerificationMeta('objectId');
@override
late final GeneratedColumn<int> objectId = GeneratedColumn<int>('object_id', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
static const VerificationMeta _contentMeta = const VerificationMeta('content');
@override
late final GeneratedColumn<String> content = GeneratedColumn<String>('content', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
@override
late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>('created_at', aliasedName, false, type: DriftSqlType.dateTime, requiredDuringInsert: false, defaultValue: currentDateAndTime);
static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
@override
late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>('updated_at', aliasedName, false, type: DriftSqlType.dateTime, requiredDuringInsert: false, defaultValue: currentDateAndTime);
@override
List<GeneratedColumn> get $columns => [id, objectId, content, createdAt, updatedAt];
@override
String get aliasedName => _alias ?? actualTableName;
@override
 String get actualTableName => $name;
static const String $name = 'notes';
@override
VerificationContext validateIntegrity(Insertable<Note> instance, {bool isInserting = false}) {
final context = VerificationContext();
final data = instance.toColumns(true);
if (data.containsKey('id')) {
context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));}if (data.containsKey('object_id')) {
context.handle(_objectIdMeta, objectId.isAcceptableOrUnknown(data['object_id']!, _objectIdMeta));} else if (isInserting) {
context.missing(_objectIdMeta);
}
if (data.containsKey('content')) {
context.handle(_contentMeta, content.isAcceptableOrUnknown(data['content']!, _contentMeta));} else if (isInserting) {
context.missing(_contentMeta);
}
if (data.containsKey('created_at')) {
context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));}if (data.containsKey('updated_at')) {
context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));}return context;
}
@override
Set<GeneratedColumn> get $primaryKey => {id};
@override Note map(Map<String, dynamic> data, {String? tablePrefix})  {
final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';return Note(id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!, objectId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}object_id'])!, content: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}content'])!, createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!, updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!, );
}
@override
$NotesTable createAlias(String alias) {
return $NotesTable(attachedDatabase, alias);}}class Note extends DataClass implements Insertable<Note> 
{
final int id;
final int objectId;
final String content;
final DateTime createdAt;
final DateTime updatedAt;
const Note({required this.id, required this.objectId, required this.content, required this.createdAt, required this.updatedAt});@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};map['id'] = Variable<int>(id);
map['object_id'] = Variable<int>(objectId);
map['content'] = Variable<String>(content);
map['created_at'] = Variable<DateTime>(createdAt);
map['updated_at'] = Variable<DateTime>(updatedAt);
return map; 
}
NotesCompanion toCompanion(bool nullToAbsent) {
return NotesCompanion(id: Value(id),objectId: Value(objectId),content: Value(content),createdAt: Value(createdAt),updatedAt: Value(updatedAt),);
}
factory Note.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return Note(id: serializer.fromJson<int>(json['id']),objectId: serializer.fromJson<int>(json['objectId']),content: serializer.fromJson<String>(json['content']),createdAt: serializer.fromJson<DateTime>(json['createdAt']),updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),);}
@override Map<String, dynamic> toJson({ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return <String, dynamic>{
'id': serializer.toJson<int>(id),'objectId': serializer.toJson<int>(objectId),'content': serializer.toJson<String>(content),'createdAt': serializer.toJson<DateTime>(createdAt),'updatedAt': serializer.toJson<DateTime>(updatedAt),};}Note copyWith({int? id,int? objectId,String? content,DateTime? createdAt,DateTime? updatedAt}) => Note(id: id ?? this.id,objectId: objectId ?? this.objectId,content: content ?? this.content,createdAt: createdAt ?? this.createdAt,updatedAt: updatedAt ?? this.updatedAt,);Note copyWithCompanion(NotesCompanion data) {
return Note(
id: data.id.present ? data.id.value : this.id,objectId: data.objectId.present ? data.objectId.value : this.objectId,content: data.content.present ? data.content.value : this.content,createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,);
}
@override
String toString() {return (StringBuffer('Note(')..write('id: $id, ')..write('objectId: $objectId, ')..write('content: $content, ')..write('createdAt: $createdAt, ')..write('updatedAt: $updatedAt')..write(')')).toString();}
@override
 int get hashCode => Object.hash(id, objectId, content, createdAt, updatedAt);@override
bool operator ==(Object other) => identical(this, other) || (other is Note && other.id == this.id && other.objectId == this.objectId && other.content == this.content && other.createdAt == this.createdAt && other.updatedAt == this.updatedAt);
}class NotesCompanion extends UpdateCompanion<Note> {
final Value<int> id;
final Value<int> objectId;
final Value<String> content;
final Value<DateTime> createdAt;
final Value<DateTime> updatedAt;
const NotesCompanion({this.id = const Value.absent(),this.objectId = const Value.absent(),this.content = const Value.absent(),this.createdAt = const Value.absent(),this.updatedAt = const Value.absent(),});
NotesCompanion.insert({this.id = const Value.absent(),required int objectId,required String content,this.createdAt = const Value.absent(),this.updatedAt = const Value.absent(),}): objectId = Value(objectId), content = Value(content);
static Insertable<Note> custom({Expression<int>? id, 
Expression<int>? objectId, 
Expression<String>? content, 
Expression<DateTime>? createdAt, 
Expression<DateTime>? updatedAt, 
}) {
return RawValuesInsertable({if (id != null)'id': id,if (objectId != null)'object_id': objectId,if (content != null)'content': content,if (createdAt != null)'created_at': createdAt,if (updatedAt != null)'updated_at': updatedAt,});
}NotesCompanion copyWith({Value<int>? id, Value<int>? objectId, Value<String>? content, Value<DateTime>? createdAt, Value<DateTime>? updatedAt}) {
return NotesCompanion(id: id ?? this.id,objectId: objectId ?? this.objectId,content: content ?? this.content,createdAt: createdAt ?? this.createdAt,updatedAt: updatedAt ?? this.updatedAt,);
}
@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};if (id.present) {
map['id'] = Variable<int>(id.value);}
if (objectId.present) {
map['object_id'] = Variable<int>(objectId.value);}
if (content.present) {
map['content'] = Variable<String>(content.value);}
if (createdAt.present) {
map['created_at'] = Variable<DateTime>(createdAt.value);}
if (updatedAt.present) {
map['updated_at'] = Variable<DateTime>(updatedAt.value);}
return map; 
}
@override
String toString() {return (StringBuffer('NotesCompanion(')..write('id: $id, ')..write('objectId: $objectId, ')..write('content: $content, ')..write('createdAt: $createdAt, ')..write('updatedAt: $updatedAt')..write(')')).toString();}
}
class $JournalSectionsTable extends JournalSections with TableInfo<$JournalSectionsTable, JournalSection>{
@override final GeneratedDatabase attachedDatabase;
final String? _alias;
$JournalSectionsTable(this.attachedDatabase, [this._alias]);
static const VerificationMeta _idMeta = const VerificationMeta('id');
@override
late final GeneratedColumn<int> id = GeneratedColumn<int>('id', aliasedName, false, hasAutoIncrement: true, type: DriftSqlType.int, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
static const VerificationMeta _objectIdMeta = const VerificationMeta('objectId');
@override
late final GeneratedColumn<int> objectId = GeneratedColumn<int>('object_id', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
static const VerificationMeta _nameMeta = const VerificationMeta('name');
@override
late final GeneratedColumn<String> name = GeneratedColumn<String>('name', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
@override
late final GeneratedColumn<String> emoji = GeneratedColumn<String>('emoji', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant('📁'));
static const VerificationMeta _colorIndexMeta = const VerificationMeta('colorIndex');
@override
late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>('color_index', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: false, defaultValue: const Constant(0));
static const VerificationMeta _orderMeta = const VerificationMeta('order');
@override
late final GeneratedColumn<int> order = GeneratedColumn<int>('order', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: false, defaultValue: const Constant(0));
static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
@override
late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>('created_at', aliasedName, false, type: DriftSqlType.dateTime, requiredDuringInsert: false, defaultValue: currentDateAndTime);
static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
@override
late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>('updated_at', aliasedName, false, type: DriftSqlType.dateTime, requiredDuringInsert: false, defaultValue: currentDateAndTime);
@override
List<GeneratedColumn> get $columns => [id, objectId, name, emoji, colorIndex, order, createdAt, updatedAt];
@override
String get aliasedName => _alias ?? actualTableName;
@override
 String get actualTableName => $name;
static const String $name = 'journal_sections';
@override
VerificationContext validateIntegrity(Insertable<JournalSection> instance, {bool isInserting = false}) {
final context = VerificationContext();
final data = instance.toColumns(true);
if (data.containsKey('id')) {
context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));}if (data.containsKey('object_id')) {
context.handle(_objectIdMeta, objectId.isAcceptableOrUnknown(data['object_id']!, _objectIdMeta));} else if (isInserting) {
context.missing(_objectIdMeta);
}
if (data.containsKey('name')) {
context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));} else if (isInserting) {
context.missing(_nameMeta);
}
if (data.containsKey('emoji')) {
context.handle(_emojiMeta, emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta));}if (data.containsKey('color_index')) {
context.handle(_colorIndexMeta, colorIndex.isAcceptableOrUnknown(data['color_index']!, _colorIndexMeta));}if (data.containsKey('order')) {
context.handle(_orderMeta, order.isAcceptableOrUnknown(data['order']!, _orderMeta));}if (data.containsKey('created_at')) {
context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));}if (data.containsKey('updated_at')) {
context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));}return context;
}
@override
Set<GeneratedColumn> get $primaryKey => {id};
@override JournalSection map(Map<String, dynamic> data, {String? tablePrefix})  {
final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';return JournalSection(id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!, objectId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}object_id'])!, name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!, emoji: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}emoji'])!, colorIndex: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}color_index'])!, order: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}order'])!, createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!, updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!, );
}
@override
$JournalSectionsTable createAlias(String alias) {
return $JournalSectionsTable(attachedDatabase, alias);}}class JournalSection extends DataClass implements Insertable<JournalSection> 
{
final int id;
final int objectId;
final String name;
final String emoji;
/// Индекс в палитре из 8 цветов (см. journal_constants.dart).
final int colorIndex;
/// Пользовательский порядок разделов (стрелки ↑↓ в редакторе).
final int order;
final DateTime createdAt;
final DateTime updatedAt;
const JournalSection({required this.id, required this.objectId, required this.name, required this.emoji, required this.colorIndex, required this.order, required this.createdAt, required this.updatedAt});@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};map['id'] = Variable<int>(id);
map['object_id'] = Variable<int>(objectId);
map['name'] = Variable<String>(name);
map['emoji'] = Variable<String>(emoji);
map['color_index'] = Variable<int>(colorIndex);
map['order'] = Variable<int>(order);
map['created_at'] = Variable<DateTime>(createdAt);
map['updated_at'] = Variable<DateTime>(updatedAt);
return map; 
}
JournalSectionsCompanion toCompanion(bool nullToAbsent) {
return JournalSectionsCompanion(id: Value(id),objectId: Value(objectId),name: Value(name),emoji: Value(emoji),colorIndex: Value(colorIndex),order: Value(order),createdAt: Value(createdAt),updatedAt: Value(updatedAt),);
}
factory JournalSection.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return JournalSection(id: serializer.fromJson<int>(json['id']),objectId: serializer.fromJson<int>(json['objectId']),name: serializer.fromJson<String>(json['name']),emoji: serializer.fromJson<String>(json['emoji']),colorIndex: serializer.fromJson<int>(json['colorIndex']),order: serializer.fromJson<int>(json['order']),createdAt: serializer.fromJson<DateTime>(json['createdAt']),updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),);}
@override Map<String, dynamic> toJson({ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return <String, dynamic>{
'id': serializer.toJson<int>(id),'objectId': serializer.toJson<int>(objectId),'name': serializer.toJson<String>(name),'emoji': serializer.toJson<String>(emoji),'colorIndex': serializer.toJson<int>(colorIndex),'order': serializer.toJson<int>(order),'createdAt': serializer.toJson<DateTime>(createdAt),'updatedAt': serializer.toJson<DateTime>(updatedAt),};}JournalSection copyWith({int? id,int? objectId,String? name,String? emoji,int? colorIndex,int? order,DateTime? createdAt,DateTime? updatedAt}) => JournalSection(id: id ?? this.id,objectId: objectId ?? this.objectId,name: name ?? this.name,emoji: emoji ?? this.emoji,colorIndex: colorIndex ?? this.colorIndex,order: order ?? this.order,createdAt: createdAt ?? this.createdAt,updatedAt: updatedAt ?? this.updatedAt,);JournalSection copyWithCompanion(JournalSectionsCompanion data) {
return JournalSection(
id: data.id.present ? data.id.value : this.id,objectId: data.objectId.present ? data.objectId.value : this.objectId,name: data.name.present ? data.name.value : this.name,emoji: data.emoji.present ? data.emoji.value : this.emoji,colorIndex: data.colorIndex.present ? data.colorIndex.value : this.colorIndex,order: data.order.present ? data.order.value : this.order,createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,);
}
@override
String toString() {return (StringBuffer('JournalSection(')..write('id: $id, ')..write('objectId: $objectId, ')..write('name: $name, ')..write('emoji: $emoji, ')..write('colorIndex: $colorIndex, ')..write('order: $order, ')..write('createdAt: $createdAt, ')..write('updatedAt: $updatedAt')..write(')')).toString();}
@override
 int get hashCode => Object.hash(id, objectId, name, emoji, colorIndex, order, createdAt, updatedAt);@override
bool operator ==(Object other) => identical(this, other) || (other is JournalSection && other.id == this.id && other.objectId == this.objectId && other.name == this.name && other.emoji == this.emoji && other.colorIndex == this.colorIndex && other.order == this.order && other.createdAt == this.createdAt && other.updatedAt == this.updatedAt);
}class JournalSectionsCompanion extends UpdateCompanion<JournalSection> {
final Value<int> id;
final Value<int> objectId;
final Value<String> name;
final Value<String> emoji;
final Value<int> colorIndex;
final Value<int> order;
final Value<DateTime> createdAt;
final Value<DateTime> updatedAt;
const JournalSectionsCompanion({this.id = const Value.absent(),this.objectId = const Value.absent(),this.name = const Value.absent(),this.emoji = const Value.absent(),this.colorIndex = const Value.absent(),this.order = const Value.absent(),this.createdAt = const Value.absent(),this.updatedAt = const Value.absent(),});
JournalSectionsCompanion.insert({this.id = const Value.absent(),required int objectId,required String name,this.emoji = const Value.absent(),this.colorIndex = const Value.absent(),this.order = const Value.absent(),this.createdAt = const Value.absent(),this.updatedAt = const Value.absent(),}): objectId = Value(objectId), name = Value(name);
static Insertable<JournalSection> custom({Expression<int>? id, 
Expression<int>? objectId, 
Expression<String>? name, 
Expression<String>? emoji, 
Expression<int>? colorIndex, 
Expression<int>? order, 
Expression<DateTime>? createdAt, 
Expression<DateTime>? updatedAt, 
}) {
return RawValuesInsertable({if (id != null)'id': id,if (objectId != null)'object_id': objectId,if (name != null)'name': name,if (emoji != null)'emoji': emoji,if (colorIndex != null)'color_index': colorIndex,if (order != null)'order': order,if (createdAt != null)'created_at': createdAt,if (updatedAt != null)'updated_at': updatedAt,});
}JournalSectionsCompanion copyWith({Value<int>? id, Value<int>? objectId, Value<String>? name, Value<String>? emoji, Value<int>? colorIndex, Value<int>? order, Value<DateTime>? createdAt, Value<DateTime>? updatedAt}) {
return JournalSectionsCompanion(id: id ?? this.id,objectId: objectId ?? this.objectId,name: name ?? this.name,emoji: emoji ?? this.emoji,colorIndex: colorIndex ?? this.colorIndex,order: order ?? this.order,createdAt: createdAt ?? this.createdAt,updatedAt: updatedAt ?? this.updatedAt,);
}
@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};if (id.present) {
map['id'] = Variable<int>(id.value);}
if (objectId.present) {
map['object_id'] = Variable<int>(objectId.value);}
if (name.present) {
map['name'] = Variable<String>(name.value);}
if (emoji.present) {
map['emoji'] = Variable<String>(emoji.value);}
if (colorIndex.present) {
map['color_index'] = Variable<int>(colorIndex.value);}
if (order.present) {
map['order'] = Variable<int>(order.value);}
if (createdAt.present) {
map['created_at'] = Variable<DateTime>(createdAt.value);}
if (updatedAt.present) {
map['updated_at'] = Variable<DateTime>(updatedAt.value);}
return map; 
}
@override
String toString() {return (StringBuffer('JournalSectionsCompanion(')..write('id: $id, ')..write('objectId: $objectId, ')..write('name: $name, ')..write('emoji: $emoji, ')..write('colorIndex: $colorIndex, ')..write('order: $order, ')..write('createdAt: $createdAt, ')..write('updatedAt: $updatedAt')..write(')')).toString();}
}
class $JournalNotesTable extends JournalNotes with TableInfo<$JournalNotesTable, JournalNote>{
@override final GeneratedDatabase attachedDatabase;
final String? _alias;
$JournalNotesTable(this.attachedDatabase, [this._alias]);
static const VerificationMeta _idMeta = const VerificationMeta('id');
@override
late final GeneratedColumn<int> id = GeneratedColumn<int>('id', aliasedName, false, hasAutoIncrement: true, type: DriftSqlType.int, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
static const VerificationMeta _objectIdMeta = const VerificationMeta('objectId');
@override
late final GeneratedColumn<int> objectId = GeneratedColumn<int>('object_id', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
static const VerificationMeta _sectionIdMeta = const VerificationMeta('sectionId');
@override
late final GeneratedColumn<int> sectionId = GeneratedColumn<int>('section_id', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
static const VerificationMeta _typeMeta = const VerificationMeta('type');
@override
late final GeneratedColumnWithTypeConverter<JournalNoteType, int> type = GeneratedColumn<int>('type', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: false, defaultValue: Constant(JournalNoteType.fact.index)).withConverter<JournalNoteType>($JournalNotesTable.$convertertype);
static const VerificationMeta _titleMeta = const VerificationMeta('title');
@override
late final GeneratedColumn<String> title = GeneratedColumn<String>('title', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
static const VerificationMeta _bodyMeta = const VerificationMeta('body');
@override
late final GeneratedColumn<String> body = GeneratedColumn<String>('body', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
@override
late final GeneratedColumn<String> tags = GeneratedColumn<String>('tags', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
static const VerificationMeta _isPinnedMeta = const VerificationMeta('isPinned');
@override
late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>('is_pinned', aliasedName, false, type: DriftSqlType.bool, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_pinned" IN (0, 1))'), defaultValue: const Constant(false));
static const VerificationMeta _isReminderMeta = const VerificationMeta('isReminder');
@override
late final GeneratedColumn<bool> isReminder = GeneratedColumn<bool>('is_reminder', aliasedName, false, type: DriftSqlType.bool, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_reminder" IN (0, 1))'), defaultValue: const Constant(false));
static const VerificationMeta _isSpoilerMeta = const VerificationMeta('isSpoiler');
@override
late final GeneratedColumn<bool> isSpoiler = GeneratedColumn<bool>('is_spoiler', aliasedName, false, type: DriftSqlType.bool, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_spoiler" IN (0, 1))'), defaultValue: const Constant(false));
static const VerificationMeta _isCompletedMeta = const VerificationMeta('isCompleted');
@override
late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>('is_completed', aliasedName, false, type: DriftSqlType.bool, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_completed" IN (0, 1))'), defaultValue: const Constant(false));
static const VerificationMeta _orderMeta = const VerificationMeta('order');
@override
late final GeneratedColumn<int> order = GeneratedColumn<int>('order', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: false, defaultValue: const Constant(0));
static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
@override
late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>('created_at', aliasedName, false, type: DriftSqlType.dateTime, requiredDuringInsert: false, defaultValue: currentDateAndTime);
static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
@override
late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>('updated_at', aliasedName, false, type: DriftSqlType.dateTime, requiredDuringInsert: false, defaultValue: currentDateAndTime);
@override
List<GeneratedColumn> get $columns => [id, objectId, sectionId, type, title, body, tags, isPinned, isReminder, isSpoiler, isCompleted, order, createdAt, updatedAt];
@override
String get aliasedName => _alias ?? actualTableName;
@override
 String get actualTableName => $name;
static const String $name = 'journal_notes';
@override
VerificationContext validateIntegrity(Insertable<JournalNote> instance, {bool isInserting = false}) {
final context = VerificationContext();
final data = instance.toColumns(true);
if (data.containsKey('id')) {
context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));}if (data.containsKey('object_id')) {
context.handle(_objectIdMeta, objectId.isAcceptableOrUnknown(data['object_id']!, _objectIdMeta));} else if (isInserting) {
context.missing(_objectIdMeta);
}
if (data.containsKey('section_id')) {
context.handle(_sectionIdMeta, sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta));} else if (isInserting) {
context.missing(_sectionIdMeta);
}
context.handle(_typeMeta, const VerificationResult.success());if (data.containsKey('title')) {
context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));}if (data.containsKey('body')) {
context.handle(_bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));} else if (isInserting) {
context.missing(_bodyMeta);
}
if (data.containsKey('tags')) {
context.handle(_tagsMeta, tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta));}if (data.containsKey('is_pinned')) {
context.handle(_isPinnedMeta, isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta));}if (data.containsKey('is_reminder')) {
context.handle(_isReminderMeta, isReminder.isAcceptableOrUnknown(data['is_reminder']!, _isReminderMeta));}if (data.containsKey('is_spoiler')) {
context.handle(_isSpoilerMeta, isSpoiler.isAcceptableOrUnknown(data['is_spoiler']!, _isSpoilerMeta));}if (data.containsKey('is_completed')) {
context.handle(_isCompletedMeta, isCompleted.isAcceptableOrUnknown(data['is_completed']!, _isCompletedMeta));}if (data.containsKey('order')) {
context.handle(_orderMeta, order.isAcceptableOrUnknown(data['order']!, _orderMeta));}if (data.containsKey('created_at')) {
context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));}if (data.containsKey('updated_at')) {
context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));}return context;
}
@override
Set<GeneratedColumn> get $primaryKey => {id};
@override JournalNote map(Map<String, dynamic> data, {String? tablePrefix})  {
final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';return JournalNote(id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!, objectId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}object_id'])!, sectionId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}section_id'])!, type: $JournalNotesTable.$convertertype.fromSql(attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}type'])!), title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title']), body: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}body'])!, tags: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}tags']), isPinned: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_pinned'])!, isReminder: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_reminder'])!, isSpoiler: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_spoiler'])!, isCompleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_completed'])!, order: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}order'])!, createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!, updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!, );
}
@override
$JournalNotesTable createAlias(String alias) {
return $JournalNotesTable(attachedDatabase, alias);}static JsonTypeConverter2<JournalNoteType,int,int> $convertertype = const EnumIndexConverter<JournalNoteType>(JournalNoteType.values);}class JournalNote extends DataClass implements Insertable<JournalNote> 
{
final int id;
final int objectId;
/// Всегда указывает на раздел; «Входящие» создаётся автоматически.
final int sectionId;
final JournalNoteType type;
/// Заголовок опционален (плейсхолдер «Заголовок (необязательно)»).
final String? title;
/// Тело — единственное обязательное поле.
final String body;
/// Теги через запятую (как вводят в редакторе). Пусто = без тегов.
final String? tags;
final bool isPinned;
final bool isReminder;
final bool isSpoiler;
/// Для задач: выполнена ли. Для фактов всегда false.
final bool isCompleted;
/// Пользовательский порядок (драг в пределах раздела, сортировка «Вручную»).
final int order;
final DateTime createdAt;
final DateTime updatedAt;
const JournalNote({required this.id, required this.objectId, required this.sectionId, required this.type, this.title, required this.body, this.tags, required this.isPinned, required this.isReminder, required this.isSpoiler, required this.isCompleted, required this.order, required this.createdAt, required this.updatedAt});@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};map['id'] = Variable<int>(id);
map['object_id'] = Variable<int>(objectId);
map['section_id'] = Variable<int>(sectionId);
{map['type'] = Variable<int>($JournalNotesTable.$convertertype.toSql(type));
}if (!nullToAbsent || title != null){map['title'] = Variable<String>(title);
}map['body'] = Variable<String>(body);
if (!nullToAbsent || tags != null){map['tags'] = Variable<String>(tags);
}map['is_pinned'] = Variable<bool>(isPinned);
map['is_reminder'] = Variable<bool>(isReminder);
map['is_spoiler'] = Variable<bool>(isSpoiler);
map['is_completed'] = Variable<bool>(isCompleted);
map['order'] = Variable<int>(order);
map['created_at'] = Variable<DateTime>(createdAt);
map['updated_at'] = Variable<DateTime>(updatedAt);
return map; 
}
JournalNotesCompanion toCompanion(bool nullToAbsent) {
return JournalNotesCompanion(id: Value(id),objectId: Value(objectId),sectionId: Value(sectionId),type: Value(type),title: title == null && nullToAbsent ? const Value.absent() : Value(title),body: Value(body),tags: tags == null && nullToAbsent ? const Value.absent() : Value(tags),isPinned: Value(isPinned),isReminder: Value(isReminder),isSpoiler: Value(isSpoiler),isCompleted: Value(isCompleted),order: Value(order),createdAt: Value(createdAt),updatedAt: Value(updatedAt),);
}
factory JournalNote.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return JournalNote(id: serializer.fromJson<int>(json['id']),objectId: serializer.fromJson<int>(json['objectId']),sectionId: serializer.fromJson<int>(json['sectionId']),type: $JournalNotesTable.$convertertype.fromJson(serializer.fromJson<int>(json['type'])),title: serializer.fromJson<String?>(json['title']),body: serializer.fromJson<String>(json['body']),tags: serializer.fromJson<String?>(json['tags']),isPinned: serializer.fromJson<bool>(json['isPinned']),isReminder: serializer.fromJson<bool>(json['isReminder']),isSpoiler: serializer.fromJson<bool>(json['isSpoiler']),isCompleted: serializer.fromJson<bool>(json['isCompleted']),order: serializer.fromJson<int>(json['order']),createdAt: serializer.fromJson<DateTime>(json['createdAt']),updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),);}
@override Map<String, dynamic> toJson({ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return <String, dynamic>{
'id': serializer.toJson<int>(id),'objectId': serializer.toJson<int>(objectId),'sectionId': serializer.toJson<int>(sectionId),'type': serializer.toJson<int>($JournalNotesTable.$convertertype.toJson(type)),'title': serializer.toJson<String?>(title),'body': serializer.toJson<String>(body),'tags': serializer.toJson<String?>(tags),'isPinned': serializer.toJson<bool>(isPinned),'isReminder': serializer.toJson<bool>(isReminder),'isSpoiler': serializer.toJson<bool>(isSpoiler),'isCompleted': serializer.toJson<bool>(isCompleted),'order': serializer.toJson<int>(order),'createdAt': serializer.toJson<DateTime>(createdAt),'updatedAt': serializer.toJson<DateTime>(updatedAt),};}JournalNote copyWith({int? id,int? objectId,int? sectionId,JournalNoteType? type,Value<String?> title = const Value.absent(),String? body,Value<String?> tags = const Value.absent(),bool? isPinned,bool? isReminder,bool? isSpoiler,bool? isCompleted,int? order,DateTime? createdAt,DateTime? updatedAt}) => JournalNote(id: id ?? this.id,objectId: objectId ?? this.objectId,sectionId: sectionId ?? this.sectionId,type: type ?? this.type,title: title.present ? title.value : this.title,body: body ?? this.body,tags: tags.present ? tags.value : this.tags,isPinned: isPinned ?? this.isPinned,isReminder: isReminder ?? this.isReminder,isSpoiler: isSpoiler ?? this.isSpoiler,isCompleted: isCompleted ?? this.isCompleted,order: order ?? this.order,createdAt: createdAt ?? this.createdAt,updatedAt: updatedAt ?? this.updatedAt,);JournalNote copyWithCompanion(JournalNotesCompanion data) {
return JournalNote(
id: data.id.present ? data.id.value : this.id,objectId: data.objectId.present ? data.objectId.value : this.objectId,sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,type: data.type.present ? data.type.value : this.type,title: data.title.present ? data.title.value : this.title,body: data.body.present ? data.body.value : this.body,tags: data.tags.present ? data.tags.value : this.tags,isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,isReminder: data.isReminder.present ? data.isReminder.value : this.isReminder,isSpoiler: data.isSpoiler.present ? data.isSpoiler.value : this.isSpoiler,isCompleted: data.isCompleted.present ? data.isCompleted.value : this.isCompleted,order: data.order.present ? data.order.value : this.order,createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,);
}
@override
String toString() {return (StringBuffer('JournalNote(')..write('id: $id, ')..write('objectId: $objectId, ')..write('sectionId: $sectionId, ')..write('type: $type, ')..write('title: $title, ')..write('body: $body, ')..write('tags: $tags, ')..write('isPinned: $isPinned, ')..write('isReminder: $isReminder, ')..write('isSpoiler: $isSpoiler, ')..write('isCompleted: $isCompleted, ')..write('order: $order, ')..write('createdAt: $createdAt, ')..write('updatedAt: $updatedAt')..write(')')).toString();}
@override
 int get hashCode => Object.hash(id, objectId, sectionId, type, title, body, tags, isPinned, isReminder, isSpoiler, isCompleted, order, createdAt, updatedAt);@override
bool operator ==(Object other) => identical(this, other) || (other is JournalNote && other.id == this.id && other.objectId == this.objectId && other.sectionId == this.sectionId && other.type == this.type && other.title == this.title && other.body == this.body && other.tags == this.tags && other.isPinned == this.isPinned && other.isReminder == this.isReminder && other.isSpoiler == this.isSpoiler && other.isCompleted == this.isCompleted && other.order == this.order && other.createdAt == this.createdAt && other.updatedAt == this.updatedAt);
}class JournalNotesCompanion extends UpdateCompanion<JournalNote> {
final Value<int> id;
final Value<int> objectId;
final Value<int> sectionId;
final Value<JournalNoteType> type;
final Value<String?> title;
final Value<String> body;
final Value<String?> tags;
final Value<bool> isPinned;
final Value<bool> isReminder;
final Value<bool> isSpoiler;
final Value<bool> isCompleted;
final Value<int> order;
final Value<DateTime> createdAt;
final Value<DateTime> updatedAt;
const JournalNotesCompanion({this.id = const Value.absent(),this.objectId = const Value.absent(),this.sectionId = const Value.absent(),this.type = const Value.absent(),this.title = const Value.absent(),this.body = const Value.absent(),this.tags = const Value.absent(),this.isPinned = const Value.absent(),this.isReminder = const Value.absent(),this.isSpoiler = const Value.absent(),this.isCompleted = const Value.absent(),this.order = const Value.absent(),this.createdAt = const Value.absent(),this.updatedAt = const Value.absent(),});
JournalNotesCompanion.insert({this.id = const Value.absent(),required int objectId,required int sectionId,this.type = const Value.absent(),this.title = const Value.absent(),required String body,this.tags = const Value.absent(),this.isPinned = const Value.absent(),this.isReminder = const Value.absent(),this.isSpoiler = const Value.absent(),this.isCompleted = const Value.absent(),this.order = const Value.absent(),this.createdAt = const Value.absent(),this.updatedAt = const Value.absent(),}): objectId = Value(objectId), sectionId = Value(sectionId), body = Value(body);
static Insertable<JournalNote> custom({Expression<int>? id, 
Expression<int>? objectId, 
Expression<int>? sectionId, 
Expression<int>? type, 
Expression<String>? title, 
Expression<String>? body, 
Expression<String>? tags, 
Expression<bool>? isPinned, 
Expression<bool>? isReminder, 
Expression<bool>? isSpoiler, 
Expression<bool>? isCompleted, 
Expression<int>? order, 
Expression<DateTime>? createdAt, 
Expression<DateTime>? updatedAt, 
}) {
return RawValuesInsertable({if (id != null)'id': id,if (objectId != null)'object_id': objectId,if (sectionId != null)'section_id': sectionId,if (type != null)'type': type,if (title != null)'title': title,if (body != null)'body': body,if (tags != null)'tags': tags,if (isPinned != null)'is_pinned': isPinned,if (isReminder != null)'is_reminder': isReminder,if (isSpoiler != null)'is_spoiler': isSpoiler,if (isCompleted != null)'is_completed': isCompleted,if (order != null)'order': order,if (createdAt != null)'created_at': createdAt,if (updatedAt != null)'updated_at': updatedAt,});
}JournalNotesCompanion copyWith({Value<int>? id, Value<int>? objectId, Value<int>? sectionId, Value<JournalNoteType>? type, Value<String?>? title, Value<String>? body, Value<String?>? tags, Value<bool>? isPinned, Value<bool>? isReminder, Value<bool>? isSpoiler, Value<bool>? isCompleted, Value<int>? order, Value<DateTime>? createdAt, Value<DateTime>? updatedAt}) {
return JournalNotesCompanion(id: id ?? this.id,objectId: objectId ?? this.objectId,sectionId: sectionId ?? this.sectionId,type: type ?? this.type,title: title ?? this.title,body: body ?? this.body,tags: tags ?? this.tags,isPinned: isPinned ?? this.isPinned,isReminder: isReminder ?? this.isReminder,isSpoiler: isSpoiler ?? this.isSpoiler,isCompleted: isCompleted ?? this.isCompleted,order: order ?? this.order,createdAt: createdAt ?? this.createdAt,updatedAt: updatedAt ?? this.updatedAt,);
}
@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};if (id.present) {
map['id'] = Variable<int>(id.value);}
if (objectId.present) {
map['object_id'] = Variable<int>(objectId.value);}
if (sectionId.present) {
map['section_id'] = Variable<int>(sectionId.value);}
if (type.present) {
map['type'] = Variable<int>($JournalNotesTable.$convertertype.toSql(type.value));}
if (title.present) {
map['title'] = Variable<String>(title.value);}
if (body.present) {
map['body'] = Variable<String>(body.value);}
if (tags.present) {
map['tags'] = Variable<String>(tags.value);}
if (isPinned.present) {
map['is_pinned'] = Variable<bool>(isPinned.value);}
if (isReminder.present) {
map['is_reminder'] = Variable<bool>(isReminder.value);}
if (isSpoiler.present) {
map['is_spoiler'] = Variable<bool>(isSpoiler.value);}
if (isCompleted.present) {
map['is_completed'] = Variable<bool>(isCompleted.value);}
if (order.present) {
map['order'] = Variable<int>(order.value);}
if (createdAt.present) {
map['created_at'] = Variable<DateTime>(createdAt.value);}
if (updatedAt.present) {
map['updated_at'] = Variable<DateTime>(updatedAt.value);}
return map; 
}
@override
String toString() {return (StringBuffer('JournalNotesCompanion(')..write('id: $id, ')..write('objectId: $objectId, ')..write('sectionId: $sectionId, ')..write('type: $type, ')..write('title: $title, ')..write('body: $body, ')..write('tags: $tags, ')..write('isPinned: $isPinned, ')..write('isReminder: $isReminder, ')..write('isSpoiler: $isSpoiler, ')..write('isCompleted: $isCompleted, ')..write('order: $order, ')..write('createdAt: $createdAt, ')..write('updatedAt: $updatedAt')..write(')')).toString();}
}
abstract class _$AppDatabase extends GeneratedDatabase{
_$AppDatabase(QueryExecutor e): super(e);
$AppDatabaseManager get managers => $AppDatabaseManager(this);
late final $CategoriesTable categories = $CategoriesTable(this);
late final $HobbyObjectsTable hobbyObjects = $HobbyObjectsTable(this);
late final $NotesTable notes = $NotesTable(this);
late final $JournalSectionsTable journalSections = $JournalSectionsTable(this);
late final $JournalNotesTable journalNotes = $JournalNotesTable(this);
@override
Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
@override
List<DatabaseSchemaEntity> get allSchemaEntities => [categories, hobbyObjects, notes, journalSections, journalNotes];
}
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({Value<int> id,required String name,required String emoji,Value<DateTime> createdAt,Value<DateTime> updatedAt,Value<int> order,});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({Value<int> id,Value<String> name,Value<String> emoji,Value<DateTime> createdAt,Value<DateTime> updatedAt,Value<int> order,});
class $$CategoriesTableFilterComposer extends Composer<
        _$AppDatabase,
        $CategoriesTable> {
        $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnFilters<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get name => $composableBuilder(
      column: $table.name,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get emoji => $composableBuilder(
      column: $table.emoji,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<int> get order => $composableBuilder(
      column: $table.order,
      builder: (column) => 
      ColumnFilters(column));
      
        }
      class $$CategoriesTableOrderingComposer extends Composer<
        _$AppDatabase,
        $CategoriesTable> {
        $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get emoji => $composableBuilder(
      column: $table.emoji,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get order => $composableBuilder(
      column: $table.order,
      builder: (column) => 
      ColumnOrderings(column));
      
        }
      class $$CategoriesTableAnnotationComposer extends Composer<
        _$AppDatabase,
        $CategoriesTable> {
        $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          GeneratedColumn<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => column);
      
GeneratedColumn<String> get name => $composableBuilder(
      column: $table.name,
      builder: (column) => column);
      
GeneratedColumn<String> get emoji => $composableBuilder(
      column: $table.emoji,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt,
      builder: (column) => column);
      
GeneratedColumn<int> get order => $composableBuilder(
      column: $table.order,
      builder: (column) => column);
      
        }
      class $$CategoriesTableTableManager extends RootTableManager    <_$AppDatabase,
    $CategoriesTable,
    Category,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (Category,BaseReferences<_$AppDatabase,$CategoriesTable,Category>),
    Category,
    PrefetchHooks Function()
    > {
    $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table) : super(
      TableManagerState(
        db: db,
        table: table,
        createFilteringComposer: () => $$CategoriesTableFilterComposer($db: db,$table:table),
        createOrderingComposer: () => $$CategoriesTableOrderingComposer($db: db,$table:table),
        createComputedFieldComposer: () => $$CategoriesTableAnnotationComposer($db: db,$table:table),
        updateCompanionCallback: ({Value<int> id = const Value.absent(),Value<String> name = const Value.absent(),Value<String> emoji = const Value.absent(),Value<DateTime> createdAt = const Value.absent(),Value<DateTime> updatedAt = const Value.absent(),Value<int> order = const Value.absent(),})=> CategoriesCompanion(id: id,name: name,emoji: emoji,createdAt: createdAt,updatedAt: updatedAt,order: order,),
        createCompanionCallback: ({Value<int> id = const Value.absent(),required String name,required String emoji,Value<DateTime> createdAt = const Value.absent(),Value<DateTime> updatedAt = const Value.absent(),Value<int> order = const Value.absent(),})=> CategoriesCompanion.insert(id: id,name: name,emoji: emoji,createdAt: createdAt,updatedAt: updatedAt,order: order,),
        withReferenceMapper: (p0) => p0
              .map(
                  (e) =>
                     (e.readTable(table), BaseReferences(db, table, e))
                  )
              .toList(),
        prefetchHooksCallback: null,
        ));
        }
    typedef $$CategoriesTableProcessedTableManager = ProcessedTableManager    <_$AppDatabase,
    $CategoriesTable,
    Category,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (Category,BaseReferences<_$AppDatabase,$CategoriesTable,Category>),
    Category,
    PrefetchHooks Function()
    >;typedef $$HobbyObjectsTableCreateCompanionBuilder = HobbyObjectsCompanion Function({Value<int> id,required int categoryId,Value<HobbyObjectStatus> status,required String name,required String emoji,Value<DateTime?> startDate,Value<DateTime?> endDate,Value<String?> reviewText,Value<int?> rating,Value<String?> activePeriods,Value<DateTime> createdAt,Value<DateTime> updatedAt,});
typedef $$HobbyObjectsTableUpdateCompanionBuilder = HobbyObjectsCompanion Function({Value<int> id,Value<int> categoryId,Value<HobbyObjectStatus> status,Value<String> name,Value<String> emoji,Value<DateTime?> startDate,Value<DateTime?> endDate,Value<String?> reviewText,Value<int?> rating,Value<String?> activePeriods,Value<DateTime> createdAt,Value<DateTime> updatedAt,});
class $$HobbyObjectsTableFilterComposer extends Composer<
        _$AppDatabase,
        $HobbyObjectsTable> {
        $$HobbyObjectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnFilters<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<int> get categoryId => $composableBuilder(
      column: $table.categoryId,
      builder: (column) => 
      ColumnFilters(column));
      
          ColumnWithTypeConverterFilters<HobbyObjectStatus,HobbyObjectStatus,int> get status => $composableBuilder(
      column: $table.status,
      builder: (column) => 
      ColumnWithTypeConverterFilters(column));
      
ColumnFilters<String> get name => $composableBuilder(
      column: $table.name,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get emoji => $composableBuilder(
      column: $table.emoji,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get startDate => $composableBuilder(
      column: $table.startDate,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get endDate => $composableBuilder(
      column: $table.endDate,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get reviewText => $composableBuilder(
      column: $table.reviewText,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<int> get rating => $composableBuilder(
      column: $table.rating,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get activePeriods => $composableBuilder(
      column: $table.activePeriods,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt,
      builder: (column) => 
      ColumnFilters(column));
      
        }
      class $$HobbyObjectsTableOrderingComposer extends Composer<
        _$AppDatabase,
        $HobbyObjectsTable> {
        $$HobbyObjectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get categoryId => $composableBuilder(
      column: $table.categoryId,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get status => $composableBuilder(
      column: $table.status,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get emoji => $composableBuilder(
      column: $table.emoji,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get startDate => $composableBuilder(
      column: $table.startDate,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get endDate => $composableBuilder(
      column: $table.endDate,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get reviewText => $composableBuilder(
      column: $table.reviewText,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get rating => $composableBuilder(
      column: $table.rating,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get activePeriods => $composableBuilder(
      column: $table.activePeriods,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt,
      builder: (column) => 
      ColumnOrderings(column));
      
        }
      class $$HobbyObjectsTableAnnotationComposer extends Composer<
        _$AppDatabase,
        $HobbyObjectsTable> {
        $$HobbyObjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          GeneratedColumn<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => column);
      
GeneratedColumn<int> get categoryId => $composableBuilder(
      column: $table.categoryId,
      builder: (column) => column);
      
          GeneratedColumnWithTypeConverter<HobbyObjectStatus,int> get status => $composableBuilder(
      column: $table.status,
      builder: (column) => column);
      
GeneratedColumn<String> get name => $composableBuilder(
      column: $table.name,
      builder: (column) => column);
      
GeneratedColumn<String> get emoji => $composableBuilder(
      column: $table.emoji,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get startDate => $composableBuilder(
      column: $table.startDate,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get endDate => $composableBuilder(
      column: $table.endDate,
      builder: (column) => column);
      
GeneratedColumn<String> get reviewText => $composableBuilder(
      column: $table.reviewText,
      builder: (column) => column);
      
GeneratedColumn<int> get rating => $composableBuilder(
      column: $table.rating,
      builder: (column) => column);
      
GeneratedColumn<String> get activePeriods => $composableBuilder(
      column: $table.activePeriods,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt,
      builder: (column) => column);
      
        }
      class $$HobbyObjectsTableTableManager extends RootTableManager    <_$AppDatabase,
    $HobbyObjectsTable,
    HobbyObject,
    $$HobbyObjectsTableFilterComposer,
    $$HobbyObjectsTableOrderingComposer,
    $$HobbyObjectsTableAnnotationComposer,
    $$HobbyObjectsTableCreateCompanionBuilder,
    $$HobbyObjectsTableUpdateCompanionBuilder,
    (HobbyObject,BaseReferences<_$AppDatabase,$HobbyObjectsTable,HobbyObject>),
    HobbyObject,
    PrefetchHooks Function()
    > {
    $$HobbyObjectsTableTableManager(_$AppDatabase db, $HobbyObjectsTable table) : super(
      TableManagerState(
        db: db,
        table: table,
        createFilteringComposer: () => $$HobbyObjectsTableFilterComposer($db: db,$table:table),
        createOrderingComposer: () => $$HobbyObjectsTableOrderingComposer($db: db,$table:table),
        createComputedFieldComposer: () => $$HobbyObjectsTableAnnotationComposer($db: db,$table:table),
        updateCompanionCallback: ({Value<int> id = const Value.absent(),Value<int> categoryId = const Value.absent(),Value<HobbyObjectStatus> status = const Value.absent(),Value<String> name = const Value.absent(),Value<String> emoji = const Value.absent(),Value<DateTime?> startDate = const Value.absent(),Value<DateTime?> endDate = const Value.absent(),Value<String?> reviewText = const Value.absent(),Value<int?> rating = const Value.absent(),Value<String?> activePeriods = const Value.absent(),Value<DateTime> createdAt = const Value.absent(),Value<DateTime> updatedAt = const Value.absent(),})=> HobbyObjectsCompanion(id: id,categoryId: categoryId,status: status,name: name,emoji: emoji,startDate: startDate,endDate: endDate,reviewText: reviewText,rating: rating,activePeriods: activePeriods,createdAt: createdAt,updatedAt: updatedAt,),
        createCompanionCallback: ({Value<int> id = const Value.absent(),required int categoryId,Value<HobbyObjectStatus> status = const Value.absent(),required String name,required String emoji,Value<DateTime?> startDate = const Value.absent(),Value<DateTime?> endDate = const Value.absent(),Value<String?> reviewText = const Value.absent(),Value<int?> rating = const Value.absent(),Value<String?> activePeriods = const Value.absent(),Value<DateTime> createdAt = const Value.absent(),Value<DateTime> updatedAt = const Value.absent(),})=> HobbyObjectsCompanion.insert(id: id,categoryId: categoryId,status: status,name: name,emoji: emoji,startDate: startDate,endDate: endDate,reviewText: reviewText,rating: rating,activePeriods: activePeriods,createdAt: createdAt,updatedAt: updatedAt,),
        withReferenceMapper: (p0) => p0
              .map(
                  (e) =>
                     (e.readTable(table), BaseReferences(db, table, e))
                  )
              .toList(),
        prefetchHooksCallback: null,
        ));
        }
    typedef $$HobbyObjectsTableProcessedTableManager = ProcessedTableManager    <_$AppDatabase,
    $HobbyObjectsTable,
    HobbyObject,
    $$HobbyObjectsTableFilterComposer,
    $$HobbyObjectsTableOrderingComposer,
    $$HobbyObjectsTableAnnotationComposer,
    $$HobbyObjectsTableCreateCompanionBuilder,
    $$HobbyObjectsTableUpdateCompanionBuilder,
    (HobbyObject,BaseReferences<_$AppDatabase,$HobbyObjectsTable,HobbyObject>),
    HobbyObject,
    PrefetchHooks Function()
    >;typedef $$NotesTableCreateCompanionBuilder = NotesCompanion Function({Value<int> id,required int objectId,required String content,Value<DateTime> createdAt,Value<DateTime> updatedAt,});
typedef $$NotesTableUpdateCompanionBuilder = NotesCompanion Function({Value<int> id,Value<int> objectId,Value<String> content,Value<DateTime> createdAt,Value<DateTime> updatedAt,});
class $$NotesTableFilterComposer extends Composer<
        _$AppDatabase,
        $NotesTable> {
        $$NotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnFilters<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<int> get objectId => $composableBuilder(
      column: $table.objectId,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get content => $composableBuilder(
      column: $table.content,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt,
      builder: (column) => 
      ColumnFilters(column));
      
        }
      class $$NotesTableOrderingComposer extends Composer<
        _$AppDatabase,
        $NotesTable> {
        $$NotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get objectId => $composableBuilder(
      column: $table.objectId,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt,
      builder: (column) => 
      ColumnOrderings(column));
      
        }
      class $$NotesTableAnnotationComposer extends Composer<
        _$AppDatabase,
        $NotesTable> {
        $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          GeneratedColumn<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => column);
      
GeneratedColumn<int> get objectId => $composableBuilder(
      column: $table.objectId,
      builder: (column) => column);
      
GeneratedColumn<String> get content => $composableBuilder(
      column: $table.content,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt,
      builder: (column) => column);
      
        }
      class $$NotesTableTableManager extends RootTableManager    <_$AppDatabase,
    $NotesTable,
    Note,
    $$NotesTableFilterComposer,
    $$NotesTableOrderingComposer,
    $$NotesTableAnnotationComposer,
    $$NotesTableCreateCompanionBuilder,
    $$NotesTableUpdateCompanionBuilder,
    (Note,BaseReferences<_$AppDatabase,$NotesTable,Note>),
    Note,
    PrefetchHooks Function()
    > {
    $$NotesTableTableManager(_$AppDatabase db, $NotesTable table) : super(
      TableManagerState(
        db: db,
        table: table,
        createFilteringComposer: () => $$NotesTableFilterComposer($db: db,$table:table),
        createOrderingComposer: () => $$NotesTableOrderingComposer($db: db,$table:table),
        createComputedFieldComposer: () => $$NotesTableAnnotationComposer($db: db,$table:table),
        updateCompanionCallback: ({Value<int> id = const Value.absent(),Value<int> objectId = const Value.absent(),Value<String> content = const Value.absent(),Value<DateTime> createdAt = const Value.absent(),Value<DateTime> updatedAt = const Value.absent(),})=> NotesCompanion(id: id,objectId: objectId,content: content,createdAt: createdAt,updatedAt: updatedAt,),
        createCompanionCallback: ({Value<int> id = const Value.absent(),required int objectId,required String content,Value<DateTime> createdAt = const Value.absent(),Value<DateTime> updatedAt = const Value.absent(),})=> NotesCompanion.insert(id: id,objectId: objectId,content: content,createdAt: createdAt,updatedAt: updatedAt,),
        withReferenceMapper: (p0) => p0
              .map(
                  (e) =>
                     (e.readTable(table), BaseReferences(db, table, e))
                  )
              .toList(),
        prefetchHooksCallback: null,
        ));
        }
    typedef $$NotesTableProcessedTableManager = ProcessedTableManager    <_$AppDatabase,
    $NotesTable,
    Note,
    $$NotesTableFilterComposer,
    $$NotesTableOrderingComposer,
    $$NotesTableAnnotationComposer,
    $$NotesTableCreateCompanionBuilder,
    $$NotesTableUpdateCompanionBuilder,
    (Note,BaseReferences<_$AppDatabase,$NotesTable,Note>),
    Note,
    PrefetchHooks Function()
    >;typedef $$JournalSectionsTableCreateCompanionBuilder = JournalSectionsCompanion Function({Value<int> id,required int objectId,required String name,Value<String> emoji,Value<int> colorIndex,Value<int> order,Value<DateTime> createdAt,Value<DateTime> updatedAt,});
typedef $$JournalSectionsTableUpdateCompanionBuilder = JournalSectionsCompanion Function({Value<int> id,Value<int> objectId,Value<String> name,Value<String> emoji,Value<int> colorIndex,Value<int> order,Value<DateTime> createdAt,Value<DateTime> updatedAt,});
class $$JournalSectionsTableFilterComposer extends Composer<
        _$AppDatabase,
        $JournalSectionsTable> {
        $$JournalSectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnFilters<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<int> get objectId => $composableBuilder(
      column: $table.objectId,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get name => $composableBuilder(
      column: $table.name,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get emoji => $composableBuilder(
      column: $table.emoji,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<int> get colorIndex => $composableBuilder(
      column: $table.colorIndex,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<int> get order => $composableBuilder(
      column: $table.order,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt,
      builder: (column) => 
      ColumnFilters(column));
      
        }
      class $$JournalSectionsTableOrderingComposer extends Composer<
        _$AppDatabase,
        $JournalSectionsTable> {
        $$JournalSectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get objectId => $composableBuilder(
      column: $table.objectId,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get emoji => $composableBuilder(
      column: $table.emoji,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get colorIndex => $composableBuilder(
      column: $table.colorIndex,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get order => $composableBuilder(
      column: $table.order,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt,
      builder: (column) => 
      ColumnOrderings(column));
      
        }
      class $$JournalSectionsTableAnnotationComposer extends Composer<
        _$AppDatabase,
        $JournalSectionsTable> {
        $$JournalSectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          GeneratedColumn<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => column);
      
GeneratedColumn<int> get objectId => $composableBuilder(
      column: $table.objectId,
      builder: (column) => column);
      
GeneratedColumn<String> get name => $composableBuilder(
      column: $table.name,
      builder: (column) => column);
      
GeneratedColumn<String> get emoji => $composableBuilder(
      column: $table.emoji,
      builder: (column) => column);
      
GeneratedColumn<int> get colorIndex => $composableBuilder(
      column: $table.colorIndex,
      builder: (column) => column);
      
GeneratedColumn<int> get order => $composableBuilder(
      column: $table.order,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt,
      builder: (column) => column);
      
        }
      class $$JournalSectionsTableTableManager extends RootTableManager    <_$AppDatabase,
    $JournalSectionsTable,
    JournalSection,
    $$JournalSectionsTableFilterComposer,
    $$JournalSectionsTableOrderingComposer,
    $$JournalSectionsTableAnnotationComposer,
    $$JournalSectionsTableCreateCompanionBuilder,
    $$JournalSectionsTableUpdateCompanionBuilder,
    (JournalSection,BaseReferences<_$AppDatabase,$JournalSectionsTable,JournalSection>),
    JournalSection,
    PrefetchHooks Function()
    > {
    $$JournalSectionsTableTableManager(_$AppDatabase db, $JournalSectionsTable table) : super(
      TableManagerState(
        db: db,
        table: table,
        createFilteringComposer: () => $$JournalSectionsTableFilterComposer($db: db,$table:table),
        createOrderingComposer: () => $$JournalSectionsTableOrderingComposer($db: db,$table:table),
        createComputedFieldComposer: () => $$JournalSectionsTableAnnotationComposer($db: db,$table:table),
        updateCompanionCallback: ({Value<int> id = const Value.absent(),Value<int> objectId = const Value.absent(),Value<String> name = const Value.absent(),Value<String> emoji = const Value.absent(),Value<int> colorIndex = const Value.absent(),Value<int> order = const Value.absent(),Value<DateTime> createdAt = const Value.absent(),Value<DateTime> updatedAt = const Value.absent(),})=> JournalSectionsCompanion(id: id,objectId: objectId,name: name,emoji: emoji,colorIndex: colorIndex,order: order,createdAt: createdAt,updatedAt: updatedAt,),
        createCompanionCallback: ({Value<int> id = const Value.absent(),required int objectId,required String name,Value<String> emoji = const Value.absent(),Value<int> colorIndex = const Value.absent(),Value<int> order = const Value.absent(),Value<DateTime> createdAt = const Value.absent(),Value<DateTime> updatedAt = const Value.absent(),})=> JournalSectionsCompanion.insert(id: id,objectId: objectId,name: name,emoji: emoji,colorIndex: colorIndex,order: order,createdAt: createdAt,updatedAt: updatedAt,),
        withReferenceMapper: (p0) => p0
              .map(
                  (e) =>
                     (e.readTable(table), BaseReferences(db, table, e))
                  )
              .toList(),
        prefetchHooksCallback: null,
        ));
        }
    typedef $$JournalSectionsTableProcessedTableManager = ProcessedTableManager    <_$AppDatabase,
    $JournalSectionsTable,
    JournalSection,
    $$JournalSectionsTableFilterComposer,
    $$JournalSectionsTableOrderingComposer,
    $$JournalSectionsTableAnnotationComposer,
    $$JournalSectionsTableCreateCompanionBuilder,
    $$JournalSectionsTableUpdateCompanionBuilder,
    (JournalSection,BaseReferences<_$AppDatabase,$JournalSectionsTable,JournalSection>),
    JournalSection,
    PrefetchHooks Function()
    >;typedef $$JournalNotesTableCreateCompanionBuilder = JournalNotesCompanion Function({Value<int> id,required int objectId,required int sectionId,Value<JournalNoteType> type,Value<String?> title,required String body,Value<String?> tags,Value<bool> isPinned,Value<bool> isReminder,Value<bool> isSpoiler,Value<bool> isCompleted,Value<int> order,Value<DateTime> createdAt,Value<DateTime> updatedAt,});
typedef $$JournalNotesTableUpdateCompanionBuilder = JournalNotesCompanion Function({Value<int> id,Value<int> objectId,Value<int> sectionId,Value<JournalNoteType> type,Value<String?> title,Value<String> body,Value<String?> tags,Value<bool> isPinned,Value<bool> isReminder,Value<bool> isSpoiler,Value<bool> isCompleted,Value<int> order,Value<DateTime> createdAt,Value<DateTime> updatedAt,});
class $$JournalNotesTableFilterComposer extends Composer<
        _$AppDatabase,
        $JournalNotesTable> {
        $$JournalNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnFilters<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<int> get objectId => $composableBuilder(
      column: $table.objectId,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<int> get sectionId => $composableBuilder(
      column: $table.sectionId,
      builder: (column) => 
      ColumnFilters(column));
      
          ColumnWithTypeConverterFilters<JournalNoteType,JournalNoteType,int> get type => $composableBuilder(
      column: $table.type,
      builder: (column) => 
      ColumnWithTypeConverterFilters(column));
      
ColumnFilters<String> get title => $composableBuilder(
      column: $table.title,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get body => $composableBuilder(
      column: $table.body,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get tags => $composableBuilder(
      column: $table.tags,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<bool> get isPinned => $composableBuilder(
      column: $table.isPinned,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<bool> get isReminder => $composableBuilder(
      column: $table.isReminder,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<bool> get isSpoiler => $composableBuilder(
      column: $table.isSpoiler,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<bool> get isCompleted => $composableBuilder(
      column: $table.isCompleted,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<int> get order => $composableBuilder(
      column: $table.order,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt,
      builder: (column) => 
      ColumnFilters(column));
      
        }
      class $$JournalNotesTableOrderingComposer extends Composer<
        _$AppDatabase,
        $JournalNotesTable> {
        $$JournalNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get objectId => $composableBuilder(
      column: $table.objectId,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get sectionId => $composableBuilder(
      column: $table.sectionId,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get type => $composableBuilder(
      column: $table.type,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get body => $composableBuilder(
      column: $table.body,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get tags => $composableBuilder(
      column: $table.tags,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<bool> get isPinned => $composableBuilder(
      column: $table.isPinned,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<bool> get isReminder => $composableBuilder(
      column: $table.isReminder,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<bool> get isSpoiler => $composableBuilder(
      column: $table.isSpoiler,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<bool> get isCompleted => $composableBuilder(
      column: $table.isCompleted,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get order => $composableBuilder(
      column: $table.order,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt,
      builder: (column) => 
      ColumnOrderings(column));
      
        }
      class $$JournalNotesTableAnnotationComposer extends Composer<
        _$AppDatabase,
        $JournalNotesTable> {
        $$JournalNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          GeneratedColumn<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => column);
      
GeneratedColumn<int> get objectId => $composableBuilder(
      column: $table.objectId,
      builder: (column) => column);
      
GeneratedColumn<int> get sectionId => $composableBuilder(
      column: $table.sectionId,
      builder: (column) => column);
      
          GeneratedColumnWithTypeConverter<JournalNoteType,int> get type => $composableBuilder(
      column: $table.type,
      builder: (column) => column);
      
GeneratedColumn<String> get title => $composableBuilder(
      column: $table.title,
      builder: (column) => column);
      
GeneratedColumn<String> get body => $composableBuilder(
      column: $table.body,
      builder: (column) => column);
      
GeneratedColumn<String> get tags => $composableBuilder(
      column: $table.tags,
      builder: (column) => column);
      
GeneratedColumn<bool> get isPinned => $composableBuilder(
      column: $table.isPinned,
      builder: (column) => column);
      
GeneratedColumn<bool> get isReminder => $composableBuilder(
      column: $table.isReminder,
      builder: (column) => column);
      
GeneratedColumn<bool> get isSpoiler => $composableBuilder(
      column: $table.isSpoiler,
      builder: (column) => column);
      
GeneratedColumn<bool> get isCompleted => $composableBuilder(
      column: $table.isCompleted,
      builder: (column) => column);
      
GeneratedColumn<int> get order => $composableBuilder(
      column: $table.order,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt,
      builder: (column) => column);
      
        }
      class $$JournalNotesTableTableManager extends RootTableManager    <_$AppDatabase,
    $JournalNotesTable,
    JournalNote,
    $$JournalNotesTableFilterComposer,
    $$JournalNotesTableOrderingComposer,
    $$JournalNotesTableAnnotationComposer,
    $$JournalNotesTableCreateCompanionBuilder,
    $$JournalNotesTableUpdateCompanionBuilder,
    (JournalNote,BaseReferences<_$AppDatabase,$JournalNotesTable,JournalNote>),
    JournalNote,
    PrefetchHooks Function()
    > {
    $$JournalNotesTableTableManager(_$AppDatabase db, $JournalNotesTable table) : super(
      TableManagerState(
        db: db,
        table: table,
        createFilteringComposer: () => $$JournalNotesTableFilterComposer($db: db,$table:table),
        createOrderingComposer: () => $$JournalNotesTableOrderingComposer($db: db,$table:table),
        createComputedFieldComposer: () => $$JournalNotesTableAnnotationComposer($db: db,$table:table),
        updateCompanionCallback: ({Value<int> id = const Value.absent(),Value<int> objectId = const Value.absent(),Value<int> sectionId = const Value.absent(),Value<JournalNoteType> type = const Value.absent(),Value<String?> title = const Value.absent(),Value<String> body = const Value.absent(),Value<String?> tags = const Value.absent(),Value<bool> isPinned = const Value.absent(),Value<bool> isReminder = const Value.absent(),Value<bool> isSpoiler = const Value.absent(),Value<bool> isCompleted = const Value.absent(),Value<int> order = const Value.absent(),Value<DateTime> createdAt = const Value.absent(),Value<DateTime> updatedAt = const Value.absent(),})=> JournalNotesCompanion(id: id,objectId: objectId,sectionId: sectionId,type: type,title: title,body: body,tags: tags,isPinned: isPinned,isReminder: isReminder,isSpoiler: isSpoiler,isCompleted: isCompleted,order: order,createdAt: createdAt,updatedAt: updatedAt,),
        createCompanionCallback: ({Value<int> id = const Value.absent(),required int objectId,required int sectionId,Value<JournalNoteType> type = const Value.absent(),Value<String?> title = const Value.absent(),required String body,Value<String?> tags = const Value.absent(),Value<bool> isPinned = const Value.absent(),Value<bool> isReminder = const Value.absent(),Value<bool> isSpoiler = const Value.absent(),Value<bool> isCompleted = const Value.absent(),Value<int> order = const Value.absent(),Value<DateTime> createdAt = const Value.absent(),Value<DateTime> updatedAt = const Value.absent(),})=> JournalNotesCompanion.insert(id: id,objectId: objectId,sectionId: sectionId,type: type,title: title,body: body,tags: tags,isPinned: isPinned,isReminder: isReminder,isSpoiler: isSpoiler,isCompleted: isCompleted,order: order,createdAt: createdAt,updatedAt: updatedAt,),
        withReferenceMapper: (p0) => p0
              .map(
                  (e) =>
                     (e.readTable(table), BaseReferences(db, table, e))
                  )
              .toList(),
        prefetchHooksCallback: null,
        ));
        }
    typedef $$JournalNotesTableProcessedTableManager = ProcessedTableManager    <_$AppDatabase,
    $JournalNotesTable,
    JournalNote,
    $$JournalNotesTableFilterComposer,
    $$JournalNotesTableOrderingComposer,
    $$JournalNotesTableAnnotationComposer,
    $$JournalNotesTableCreateCompanionBuilder,
    $$JournalNotesTableUpdateCompanionBuilder,
    (JournalNote,BaseReferences<_$AppDatabase,$JournalNotesTable,JournalNote>),
    JournalNote,
    PrefetchHooks Function()
    >;class $AppDatabaseManager {
final _$AppDatabase _db;
$AppDatabaseManager(this._db);
$$CategoriesTableTableManager get categories => $$CategoriesTableTableManager(_db, _db.categories);
$$HobbyObjectsTableTableManager get hobbyObjects => $$HobbyObjectsTableTableManager(_db, _db.hobbyObjects);
$$NotesTableTableManager get notes => $$NotesTableTableManager(_db, _db.notes);
$$JournalSectionsTableTableManager get journalSections => $$JournalSectionsTableTableManager(_db, _db.journalSections);
$$JournalNotesTableTableManager get journalNotes => $$JournalNotesTableTableManager(_db, _db.journalNotes);
}
