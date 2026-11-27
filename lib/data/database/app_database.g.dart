// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class Books extends Table with TableInfo<Books, Book> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Books(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY');
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _abbreviationMeta =
      const VerificationMeta('abbreviation');
  late final GeneratedColumn<String> abbreviation = GeneratedColumn<String>(
      'abbreviation', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  late final GeneratedColumnWithTypeConverter<Testament, String> testament =
      GeneratedColumn<String>('testament', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<Testament>(Books.$convertertestament);
  static const VerificationMeta _chapterCountMeta =
      const VerificationMeta('chapterCount');
  late final GeneratedColumn<int> chapterCount = GeneratedColumn<int>(
      'chapter_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, abbreviation, testament, chapterCount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'books';
  @override
  VerificationContext validateIntegrity(Insertable<Book> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('abbreviation')) {
      context.handle(
          _abbreviationMeta,
          abbreviation.isAcceptableOrUnknown(
              data['abbreviation']!, _abbreviationMeta));
    } else if (isInserting) {
      context.missing(_abbreviationMeta);
    }
    if (data.containsKey('chapter_count')) {
      context.handle(
          _chapterCountMeta,
          chapterCount.isAcceptableOrUnknown(
              data['chapter_count']!, _chapterCountMeta));
    } else if (isInserting) {
      context.missing(_chapterCountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Book map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Book(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      abbreviation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}abbreviation'])!,
      testament: Books.$convertertestament.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}testament'])!),
      chapterCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_count'])!,
    );
  }

  @override
  Books createAlias(String alias) {
    return Books(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Testament, String, String> $convertertestament =
      const EnumNameConverter<Testament>(Testament.values);
  @override
  bool get dontWriteConstraints => true;
}

class Book extends DataClass implements Insertable<Book> {
  final int id;
  final String name;
  final String abbreviation;
  final Testament testament;
  final int chapterCount;
  const Book(
      {required this.id,
      required this.name,
      required this.abbreviation,
      required this.testament,
      required this.chapterCount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['abbreviation'] = Variable<String>(abbreviation);
    {
      map['testament'] =
          Variable<String>(Books.$convertertestament.toSql(testament));
    }
    map['chapter_count'] = Variable<int>(chapterCount);
    return map;
  }

  BooksCompanion toCompanion(bool nullToAbsent) {
    return BooksCompanion(
      id: Value(id),
      name: Value(name),
      abbreviation: Value(abbreviation),
      testament: Value(testament),
      chapterCount: Value(chapterCount),
    );
  }

  factory Book.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Book(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      abbreviation: serializer.fromJson<String>(json['abbreviation']),
      testament: Books.$convertertestament
          .fromJson(serializer.fromJson<String>(json['testament'])),
      chapterCount: serializer.fromJson<int>(json['chapter_count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'abbreviation': serializer.toJson<String>(abbreviation),
      'testament': serializer
          .toJson<String>(Books.$convertertestament.toJson(testament)),
      'chapter_count': serializer.toJson<int>(chapterCount),
    };
  }

  Book copyWith(
          {int? id,
          String? name,
          String? abbreviation,
          Testament? testament,
          int? chapterCount}) =>
      Book(
        id: id ?? this.id,
        name: name ?? this.name,
        abbreviation: abbreviation ?? this.abbreviation,
        testament: testament ?? this.testament,
        chapterCount: chapterCount ?? this.chapterCount,
      );
  Book copyWithCompanion(BooksCompanion data) {
    return Book(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      abbreviation: data.abbreviation.present
          ? data.abbreviation.value
          : this.abbreviation,
      testament: data.testament.present ? data.testament.value : this.testament,
      chapterCount: data.chapterCount.present
          ? data.chapterCount.value
          : this.chapterCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Book(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('abbreviation: $abbreviation, ')
          ..write('testament: $testament, ')
          ..write('chapterCount: $chapterCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, abbreviation, testament, chapterCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Book &&
          other.id == this.id &&
          other.name == this.name &&
          other.abbreviation == this.abbreviation &&
          other.testament == this.testament &&
          other.chapterCount == this.chapterCount);
}

class BooksCompanion extends UpdateCompanion<Book> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> abbreviation;
  final Value<Testament> testament;
  final Value<int> chapterCount;
  const BooksCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.abbreviation = const Value.absent(),
    this.testament = const Value.absent(),
    this.chapterCount = const Value.absent(),
  });
  BooksCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String abbreviation,
    required Testament testament,
    required int chapterCount,
  })  : name = Value(name),
        abbreviation = Value(abbreviation),
        testament = Value(testament),
        chapterCount = Value(chapterCount);
  static Insertable<Book> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? abbreviation,
    Expression<String>? testament,
    Expression<int>? chapterCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (abbreviation != null) 'abbreviation': abbreviation,
      if (testament != null) 'testament': testament,
      if (chapterCount != null) 'chapter_count': chapterCount,
    });
  }

  BooksCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? abbreviation,
      Value<Testament>? testament,
      Value<int>? chapterCount}) {
    return BooksCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      abbreviation: abbreviation ?? this.abbreviation,
      testament: testament ?? this.testament,
      chapterCount: chapterCount ?? this.chapterCount,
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
    if (abbreviation.present) {
      map['abbreviation'] = Variable<String>(abbreviation.value);
    }
    if (testament.present) {
      map['testament'] =
          Variable<String>(Books.$convertertestament.toSql(testament.value));
    }
    if (chapterCount.present) {
      map['chapter_count'] = Variable<int>(chapterCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BooksCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('abbreviation: $abbreviation, ')
          ..write('testament: $testament, ')
          ..write('chapterCount: $chapterCount')
          ..write(')'))
        .toString();
  }
}

class Sections extends Table with TableInfo<Sections, Section> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Sections(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT');
  late final GeneratedColumnWithTypeConverter<SectionType, String> type =
      GeneratedColumn<String>('type', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<SectionType>(Sections.$convertertype);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
      'book_id', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'UNIQUE REFERENCES books(id)');
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns => [id, type, name, bookId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sections';
  @override
  VerificationContext validateIntegrity(Insertable<Section> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Section map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Section(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      type: Sections.$convertertype.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!),
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name']),
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}book_id']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  Sections createAlias(String alias) {
    return Sections(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SectionType, String, String> $convertertype =
      const EnumNameConverter<SectionType>(SectionType.values);
  @override
  List<String> get customConstraints => const [
        'CHECK((type = \'book\' AND book_id IS NOT NULL AND name IS NULL)OR(type = \'custom\' AND book_id IS NULL AND name IS NOT NULL))'
      ];
  @override
  bool get dontWriteConstraints => true;
}

class Section extends DataClass implements Insertable<Section> {
  final int id;
  final SectionType type;
  final String? name;
  final int? bookId;
  final DateTime createdAt;
  const Section(
      {required this.id,
      required this.type,
      this.name,
      this.bookId,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['type'] = Variable<String>(Sections.$convertertype.toSql(type));
    }
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || bookId != null) {
      map['book_id'] = Variable<int>(bookId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SectionsCompanion toCompanion(bool nullToAbsent) {
    return SectionsCompanion(
      id: Value(id),
      type: Value(type),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      bookId:
          bookId == null && nullToAbsent ? const Value.absent() : Value(bookId),
      createdAt: Value(createdAt),
    );
  }

  factory Section.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Section(
      id: serializer.fromJson<int>(json['id']),
      type: Sections.$convertertype
          .fromJson(serializer.fromJson<String>(json['type'])),
      name: serializer.fromJson<String?>(json['name']),
      bookId: serializer.fromJson<int?>(json['book_id']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(Sections.$convertertype.toJson(type)),
      'name': serializer.toJson<String?>(name),
      'book_id': serializer.toJson<int?>(bookId),
      'created_at': serializer.toJson<DateTime>(createdAt),
    };
  }

  Section copyWith(
          {int? id,
          SectionType? type,
          Value<String?> name = const Value.absent(),
          Value<int?> bookId = const Value.absent(),
          DateTime? createdAt}) =>
      Section(
        id: id ?? this.id,
        type: type ?? this.type,
        name: name.present ? name.value : this.name,
        bookId: bookId.present ? bookId.value : this.bookId,
        createdAt: createdAt ?? this.createdAt,
      );
  Section copyWithCompanion(SectionsCompanion data) {
    return Section(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      name: data.name.present ? data.name.value : this.name,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Section(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('bookId: $bookId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, type, name, bookId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Section &&
          other.id == this.id &&
          other.type == this.type &&
          other.name == this.name &&
          other.bookId == this.bookId &&
          other.createdAt == this.createdAt);
}

class SectionsCompanion extends UpdateCompanion<Section> {
  final Value<int> id;
  final Value<SectionType> type;
  final Value<String?> name;
  final Value<int?> bookId;
  final Value<DateTime> createdAt;
  const SectionsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.name = const Value.absent(),
    this.bookId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SectionsCompanion.insert({
    this.id = const Value.absent(),
    required SectionType type,
    this.name = const Value.absent(),
    this.bookId = const Value.absent(),
    required DateTime createdAt,
  })  : type = Value(type),
        createdAt = Value(createdAt);
  static Insertable<Section> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? name,
    Expression<int>? bookId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (name != null) 'name': name,
      if (bookId != null) 'book_id': bookId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SectionsCompanion copyWith(
      {Value<int>? id,
      Value<SectionType>? type,
      Value<String?>? name,
      Value<int?>? bookId,
      Value<DateTime>? createdAt}) {
    return SectionsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      bookId: bookId ?? this.bookId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(Sections.$convertertype.toSql(type.value));
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SectionsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('bookId: $bookId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class Notes extends Table with TableInfo<Notes, Note> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Notes(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT');
  static const VerificationMeta _sectionIdMeta =
      const VerificationMeta('sectionId');
  late final GeneratedColumn<int> sectionId = GeneratedColumn<int>(
      'section_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL REFERENCES sections(id)ON DELETE CASCADE');
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
      'author', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'\'',
      defaultValue: const CustomExpression('\'\''));
  static const VerificationMeta _contentMarkdownMeta =
      const VerificationMeta('contentMarkdown');
  late final GeneratedColumn<String> contentMarkdown = GeneratedColumn<String>(
      'content_markdown', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'\'',
      defaultValue: const CustomExpression('\'\''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns =>
      [id, sectionId, title, author, contentMarkdown, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(Insertable<Note> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('section_id')) {
      context.handle(_sectionIdMeta,
          sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta));
    } else if (isInserting) {
      context.missing(_sectionIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(_authorMeta,
          author.isAcceptableOrUnknown(data['author']!, _authorMeta));
    }
    if (data.containsKey('content_markdown')) {
      context.handle(
          _contentMarkdownMeta,
          contentMarkdown.isAcceptableOrUnknown(
              data['content_markdown']!, _contentMarkdownMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Note map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Note(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      sectionId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}section_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      author: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}author'])!,
      contentMarkdown: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}content_markdown'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  Notes createAlias(String alias) {
    return Notes(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Note extends DataClass implements Insertable<Note> {
  final int id;
  final int sectionId;
  final String title;

  /// Autor del mensaje (solo notas personales; vacío = sin autor).
  final String author;
  final String contentMarkdown;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Note(
      {required this.id,
      required this.sectionId,
      required this.title,
      required this.author,
      required this.contentMarkdown,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['section_id'] = Variable<int>(sectionId);
    map['title'] = Variable<String>(title);
    map['author'] = Variable<String>(author);
    map['content_markdown'] = Variable<String>(contentMarkdown);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      sectionId: Value(sectionId),
      title: Value(title),
      author: Value(author),
      contentMarkdown: Value(contentMarkdown),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Note.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Note(
      id: serializer.fromJson<int>(json['id']),
      sectionId: serializer.fromJson<int>(json['section_id']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String>(json['author']),
      contentMarkdown: serializer.fromJson<String>(json['content_markdown']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'section_id': serializer.toJson<int>(sectionId),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String>(author),
      'content_markdown': serializer.toJson<String>(contentMarkdown),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Note copyWith(
          {int? id,
          int? sectionId,
          String? title,
          String? author,
          String? contentMarkdown,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      Note(
        id: id ?? this.id,
        sectionId: sectionId ?? this.sectionId,
        title: title ?? this.title,
        author: author ?? this.author,
        contentMarkdown: contentMarkdown ?? this.contentMarkdown,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Note copyWithCompanion(NotesCompanion data) {
    return Note(
      id: data.id.present ? data.id.value : this.id,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      contentMarkdown: data.contentMarkdown.present
          ? data.contentMarkdown.value
          : this.contentMarkdown,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Note(')
          ..write('id: $id, ')
          ..write('sectionId: $sectionId, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('contentMarkdown: $contentMarkdown, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, sectionId, title, author, contentMarkdown, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Note &&
          other.id == this.id &&
          other.sectionId == this.sectionId &&
          other.title == this.title &&
          other.author == this.author &&
          other.contentMarkdown == this.contentMarkdown &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class NotesCompanion extends UpdateCompanion<Note> {
  final Value<int> id;
  final Value<int> sectionId;
  final Value<String> title;
  final Value<String> author;
  final Value<String> contentMarkdown;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.contentMarkdown = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  NotesCompanion.insert({
    this.id = const Value.absent(),
    required int sectionId,
    required String title,
    this.author = const Value.absent(),
    this.contentMarkdown = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  })  : sectionId = Value(sectionId),
        title = Value(title),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<Note> custom({
    Expression<int>? id,
    Expression<int>? sectionId,
    Expression<String>? title,
    Expression<String>? author,
    Expression<String>? contentMarkdown,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sectionId != null) 'section_id': sectionId,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (contentMarkdown != null) 'content_markdown': contentMarkdown,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  NotesCompanion copyWith(
      {Value<int>? id,
      Value<int>? sectionId,
      Value<String>? title,
      Value<String>? author,
      Value<String>? contentMarkdown,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return NotesCompanion(
      id: id ?? this.id,
      sectionId: sectionId ?? this.sectionId,
      title: title ?? this.title,
      author: author ?? this.author,
      contentMarkdown: contentMarkdown ?? this.contentMarkdown,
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
    if (sectionId.present) {
      map['section_id'] = Variable<int>(sectionId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (contentMarkdown.present) {
      map['content_markdown'] = Variable<String>(contentMarkdown.value);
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
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('sectionId: $sectionId, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('contentMarkdown: $contentMarkdown, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class NoteReferences extends Table
    with TableInfo<NoteReferences, NoteReference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  NoteReferences(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT');
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
      'note_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL REFERENCES notes(id)ON DELETE CASCADE');
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
      'book_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL REFERENCES books(id)');
  static const VerificationMeta _chapterMeta =
      const VerificationMeta('chapter');
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
      'chapter', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _verseStartMeta =
      const VerificationMeta('verseStart');
  late final GeneratedColumn<int> verseStart = GeneratedColumn<int>(
      'verse_start', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _verseEndMeta =
      const VerificationMeta('verseEnd');
  late final GeneratedColumn<int> verseEnd = GeneratedColumn<int>(
      'verse_end', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: '');
  @override
  List<GeneratedColumn> get $columns =>
      [id, noteId, bookId, chapter, verseStart, verseEnd];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_references';
  @override
  VerificationContext validateIntegrity(Insertable<NoteReference> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('note_id')) {
      context.handle(_noteIdMeta,
          noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta));
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(_chapterMeta,
          chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta));
    }
    if (data.containsKey('verse_start')) {
      context.handle(
          _verseStartMeta,
          verseStart.isAcceptableOrUnknown(
              data['verse_start']!, _verseStartMeta));
    }
    if (data.containsKey('verse_end')) {
      context.handle(_verseEndMeta,
          verseEnd.isAcceptableOrUnknown(data['verse_end']!, _verseEndMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteReference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteReference(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      noteId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}note_id'])!,
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}book_id'])!,
      chapter: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter']),
      verseStart: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}verse_start']),
      verseEnd: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}verse_end']),
    );
  }

  @override
  NoteReferences createAlias(String alias) {
    return NoteReferences(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
        'CHECK(verse_start IS NULL OR chapter IS NOT NULL)',
        'CHECK(verse_end IS NULL OR(verse_start IS NOT NULL AND verse_end >= verse_start))'
      ];
  @override
  bool get dontWriteConstraints => true;
}

class NoteReference extends DataClass implements Insertable<NoteReference> {
  final int id;
  final int noteId;
  final int bookId;
  final int? chapter;
  final int? verseStart;
  final int? verseEnd;
  const NoteReference(
      {required this.id,
      required this.noteId,
      required this.bookId,
      this.chapter,
      this.verseStart,
      this.verseEnd});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['note_id'] = Variable<int>(noteId);
    map['book_id'] = Variable<int>(bookId);
    if (!nullToAbsent || chapter != null) {
      map['chapter'] = Variable<int>(chapter);
    }
    if (!nullToAbsent || verseStart != null) {
      map['verse_start'] = Variable<int>(verseStart);
    }
    if (!nullToAbsent || verseEnd != null) {
      map['verse_end'] = Variable<int>(verseEnd);
    }
    return map;
  }

  NoteReferencesCompanion toCompanion(bool nullToAbsent) {
    return NoteReferencesCompanion(
      id: Value(id),
      noteId: Value(noteId),
      bookId: Value(bookId),
      chapter: chapter == null && nullToAbsent
          ? const Value.absent()
          : Value(chapter),
      verseStart: verseStart == null && nullToAbsent
          ? const Value.absent()
          : Value(verseStart),
      verseEnd: verseEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(verseEnd),
    );
  }

  factory NoteReference.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteReference(
      id: serializer.fromJson<int>(json['id']),
      noteId: serializer.fromJson<int>(json['note_id']),
      bookId: serializer.fromJson<int>(json['book_id']),
      chapter: serializer.fromJson<int?>(json['chapter']),
      verseStart: serializer.fromJson<int?>(json['verse_start']),
      verseEnd: serializer.fromJson<int?>(json['verse_end']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'note_id': serializer.toJson<int>(noteId),
      'book_id': serializer.toJson<int>(bookId),
      'chapter': serializer.toJson<int?>(chapter),
      'verse_start': serializer.toJson<int?>(verseStart),
      'verse_end': serializer.toJson<int?>(verseEnd),
    };
  }

  NoteReference copyWith(
          {int? id,
          int? noteId,
          int? bookId,
          Value<int?> chapter = const Value.absent(),
          Value<int?> verseStart = const Value.absent(),
          Value<int?> verseEnd = const Value.absent()}) =>
      NoteReference(
        id: id ?? this.id,
        noteId: noteId ?? this.noteId,
        bookId: bookId ?? this.bookId,
        chapter: chapter.present ? chapter.value : this.chapter,
        verseStart: verseStart.present ? verseStart.value : this.verseStart,
        verseEnd: verseEnd.present ? verseEnd.value : this.verseEnd,
      );
  NoteReference copyWithCompanion(NoteReferencesCompanion data) {
    return NoteReference(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      verseStart:
          data.verseStart.present ? data.verseStart.value : this.verseStart,
      verseEnd: data.verseEnd.present ? data.verseEnd.value : this.verseEnd,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteReference(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('bookId: $bookId, ')
          ..write('chapter: $chapter, ')
          ..write('verseStart: $verseStart, ')
          ..write('verseEnd: $verseEnd')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, noteId, bookId, chapter, verseStart, verseEnd);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteReference &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          other.bookId == this.bookId &&
          other.chapter == this.chapter &&
          other.verseStart == this.verseStart &&
          other.verseEnd == this.verseEnd);
}

class NoteReferencesCompanion extends UpdateCompanion<NoteReference> {
  final Value<int> id;
  final Value<int> noteId;
  final Value<int> bookId;
  final Value<int?> chapter;
  final Value<int?> verseStart;
  final Value<int?> verseEnd;
  const NoteReferencesCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.bookId = const Value.absent(),
    this.chapter = const Value.absent(),
    this.verseStart = const Value.absent(),
    this.verseEnd = const Value.absent(),
  });
  NoteReferencesCompanion.insert({
    this.id = const Value.absent(),
    required int noteId,
    required int bookId,
    this.chapter = const Value.absent(),
    this.verseStart = const Value.absent(),
    this.verseEnd = const Value.absent(),
  })  : noteId = Value(noteId),
        bookId = Value(bookId);
  static Insertable<NoteReference> custom({
    Expression<int>? id,
    Expression<int>? noteId,
    Expression<int>? bookId,
    Expression<int>? chapter,
    Expression<int>? verseStart,
    Expression<int>? verseEnd,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'note_id': noteId,
      if (bookId != null) 'book_id': bookId,
      if (chapter != null) 'chapter': chapter,
      if (verseStart != null) 'verse_start': verseStart,
      if (verseEnd != null) 'verse_end': verseEnd,
    });
  }

  NoteReferencesCompanion copyWith(
      {Value<int>? id,
      Value<int>? noteId,
      Value<int>? bookId,
      Value<int?>? chapter,
      Value<int?>? verseStart,
      Value<int?>? verseEnd}) {
    return NoteReferencesCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      bookId: bookId ?? this.bookId,
      chapter: chapter ?? this.chapter,
      verseStart: verseStart ?? this.verseStart,
      verseEnd: verseEnd ?? this.verseEnd,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<int>(noteId.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (verseStart.present) {
      map['verse_start'] = Variable<int>(verseStart.value);
    }
    if (verseEnd.present) {
      map['verse_end'] = Variable<int>(verseEnd.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteReferencesCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('bookId: $bookId, ')
          ..write('chapter: $chapter, ')
          ..write('verseStart: $verseStart, ')
          ..write('verseEnd: $verseEnd')
          ..write(')'))
        .toString();
  }
}

class Verses extends Table with TableInfo<Verses, Verse> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Verses(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY');
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
      'book_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL REFERENCES books(id)');
  static const VerificationMeta _chapterMeta =
      const VerificationMeta('chapter');
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
      'chapter', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _verseMeta = const VerificationMeta('verse');
  late final GeneratedColumn<int> verse = GeneratedColumn<int>(
      'verse', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns => [id, bookId, chapter, verse, content];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'verses';
  @override
  VerificationContext validateIntegrity(Insertable<Verse> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(_chapterMeta,
          chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta));
    } else if (isInserting) {
      context.missing(_chapterMeta);
    }
    if (data.containsKey('verse')) {
      context.handle(
          _verseMeta, verse.isAcceptableOrUnknown(data['verse']!, _verseMeta));
    } else if (isInserting) {
      context.missing(_verseMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Verse map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Verse(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}book_id'])!,
      chapter: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter'])!,
      verse: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}verse'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
    );
  }

  @override
  Verses createAlias(String alias) {
    return Verses(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints =>
      const ['CHECK(id = book_id * 1000000 + chapter * 1000 + verse)'];
  @override
  bool get dontWriteConstraints => true;
}

class Verse extends DataClass implements Insertable<Verse> {
  final int id;
  final int bookId;
  final int chapter;
  final int verse;
  final String content;
  const Verse(
      {required this.id,
      required this.bookId,
      required this.chapter,
      required this.verse,
      required this.content});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book_id'] = Variable<int>(bookId);
    map['chapter'] = Variable<int>(chapter);
    map['verse'] = Variable<int>(verse);
    map['content'] = Variable<String>(content);
    return map;
  }

  VersesCompanion toCompanion(bool nullToAbsent) {
    return VersesCompanion(
      id: Value(id),
      bookId: Value(bookId),
      chapter: Value(chapter),
      verse: Value(verse),
      content: Value(content),
    );
  }

  factory Verse.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Verse(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int>(json['book_id']),
      chapter: serializer.fromJson<int>(json['chapter']),
      verse: serializer.fromJson<int>(json['verse']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'book_id': serializer.toJson<int>(bookId),
      'chapter': serializer.toJson<int>(chapter),
      'verse': serializer.toJson<int>(verse),
      'content': serializer.toJson<String>(content),
    };
  }

  Verse copyWith(
          {int? id, int? bookId, int? chapter, int? verse, String? content}) =>
      Verse(
        id: id ?? this.id,
        bookId: bookId ?? this.bookId,
        chapter: chapter ?? this.chapter,
        verse: verse ?? this.verse,
        content: content ?? this.content,
      );
  Verse copyWithCompanion(VersesCompanion data) {
    return Verse(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      verse: data.verse.present ? data.verse.value : this.verse,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Verse(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('chapter: $chapter, ')
          ..write('verse: $verse, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, bookId, chapter, verse, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Verse &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.chapter == this.chapter &&
          other.verse == this.verse &&
          other.content == this.content);
}

class VersesCompanion extends UpdateCompanion<Verse> {
  final Value<int> id;
  final Value<int> bookId;
  final Value<int> chapter;
  final Value<int> verse;
  final Value<String> content;
  const VersesCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.chapter = const Value.absent(),
    this.verse = const Value.absent(),
    this.content = const Value.absent(),
  });
  VersesCompanion.insert({
    this.id = const Value.absent(),
    required int bookId,
    required int chapter,
    required int verse,
    required String content,
  })  : bookId = Value(bookId),
        chapter = Value(chapter),
        verse = Value(verse),
        content = Value(content);
  static Insertable<Verse> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<int>? chapter,
    Expression<int>? verse,
    Expression<String>? content,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (chapter != null) 'chapter': chapter,
      if (verse != null) 'verse': verse,
      if (content != null) 'content': content,
    });
  }

  VersesCompanion copyWith(
      {Value<int>? id,
      Value<int>? bookId,
      Value<int>? chapter,
      Value<int>? verse,
      Value<String>? content}) {
    return VersesCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      chapter: chapter ?? this.chapter,
      verse: verse ?? this.verse,
      content: content ?? this.content,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (verse.present) {
      map['verse'] = Variable<int>(verse.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VersesCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('chapter: $chapter, ')
          ..write('verse: $verse, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }
}

class Highlights extends Table with TableInfo<Highlights, Highlight> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Highlights(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _verseIdMeta =
      const VerificationMeta('verseId');
  late final GeneratedColumn<int> verseId = GeneratedColumn<int>(
      'verse_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY REFERENCES verses(id)');
  late final GeneratedColumnWithTypeConverter<HighlightColor, String> color =
      GeneratedColumn<String>('color', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<HighlightColor>(Highlights.$convertercolor);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns => [verseId, color, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'highlights';
  @override
  VerificationContext validateIntegrity(Insertable<Highlight> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('verse_id')) {
      context.handle(_verseIdMeta,
          verseId.isAcceptableOrUnknown(data['verse_id']!, _verseIdMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {verseId};
  @override
  Highlight map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Highlight(
      verseId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}verse_id'])!,
      color: Highlights.$convertercolor.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}color'])!),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  Highlights createAlias(String alias) {
    return Highlights(attachedDatabase, alias);
  }

  static JsonTypeConverter2<HighlightColor, String, String> $convertercolor =
      const EnumNameConverter<HighlightColor>(HighlightColor.values);
  @override
  bool get dontWriteConstraints => true;
}

class Highlight extends DataClass implements Insertable<Highlight> {
  final int verseId;
  final HighlightColor color;
  final DateTime createdAt;
  const Highlight(
      {required this.verseId, required this.color, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['verse_id'] = Variable<int>(verseId);
    {
      map['color'] = Variable<String>(Highlights.$convertercolor.toSql(color));
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HighlightsCompanion toCompanion(bool nullToAbsent) {
    return HighlightsCompanion(
      verseId: Value(verseId),
      color: Value(color),
      createdAt: Value(createdAt),
    );
  }

  factory Highlight.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Highlight(
      verseId: serializer.fromJson<int>(json['verse_id']),
      color: Highlights.$convertercolor
          .fromJson(serializer.fromJson<String>(json['color'])),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'verse_id': serializer.toJson<int>(verseId),
      'color':
          serializer.toJson<String>(Highlights.$convertercolor.toJson(color)),
      'created_at': serializer.toJson<DateTime>(createdAt),
    };
  }

  Highlight copyWith(
          {int? verseId, HighlightColor? color, DateTime? createdAt}) =>
      Highlight(
        verseId: verseId ?? this.verseId,
        color: color ?? this.color,
        createdAt: createdAt ?? this.createdAt,
      );
  Highlight copyWithCompanion(HighlightsCompanion data) {
    return Highlight(
      verseId: data.verseId.present ? data.verseId.value : this.verseId,
      color: data.color.present ? data.color.value : this.color,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Highlight(')
          ..write('verseId: $verseId, ')
          ..write('color: $color, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(verseId, color, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Highlight &&
          other.verseId == this.verseId &&
          other.color == this.color &&
          other.createdAt == this.createdAt);
}

class HighlightsCompanion extends UpdateCompanion<Highlight> {
  final Value<int> verseId;
  final Value<HighlightColor> color;
  final Value<DateTime> createdAt;
  const HighlightsCompanion({
    this.verseId = const Value.absent(),
    this.color = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  HighlightsCompanion.insert({
    this.verseId = const Value.absent(),
    required HighlightColor color,
    required DateTime createdAt,
  })  : color = Value(color),
        createdAt = Value(createdAt);
  static Insertable<Highlight> custom({
    Expression<int>? verseId,
    Expression<String>? color,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (verseId != null) 'verse_id': verseId,
      if (color != null) 'color': color,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  HighlightsCompanion copyWith(
      {Value<int>? verseId,
      Value<HighlightColor>? color,
      Value<DateTime>? createdAt}) {
    return HighlightsCompanion(
      verseId: verseId ?? this.verseId,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (verseId.present) {
      map['verse_id'] = Variable<int>(verseId.value);
    }
    if (color.present) {
      map['color'] =
          Variable<String>(Highlights.$convertercolor.toSql(color.value));
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HighlightsCompanion(')
          ..write('verseId: $verseId, ')
          ..write('color: $color, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class Favorites extends Table with TableInfo<Favorites, Favorite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Favorites(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _verseIdMeta =
      const VerificationMeta('verseId');
  late final GeneratedColumn<int> verseId = GeneratedColumn<int>(
      'verse_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY REFERENCES verses(id)');
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns => [verseId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorites';
  @override
  VerificationContext validateIntegrity(Insertable<Favorite> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('verse_id')) {
      context.handle(_verseIdMeta,
          verseId.isAcceptableOrUnknown(data['verse_id']!, _verseIdMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {verseId};
  @override
  Favorite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Favorite(
      verseId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}verse_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  Favorites createAlias(String alias) {
    return Favorites(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Favorite extends DataClass implements Insertable<Favorite> {
  final int verseId;
  final DateTime createdAt;
  const Favorite({required this.verseId, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['verse_id'] = Variable<int>(verseId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(
      verseId: Value(verseId),
      createdAt: Value(createdAt),
    );
  }

  factory Favorite.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Favorite(
      verseId: serializer.fromJson<int>(json['verse_id']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'verse_id': serializer.toJson<int>(verseId),
      'created_at': serializer.toJson<DateTime>(createdAt),
    };
  }

  Favorite copyWith({int? verseId, DateTime? createdAt}) => Favorite(
        verseId: verseId ?? this.verseId,
        createdAt: createdAt ?? this.createdAt,
      );
  Favorite copyWithCompanion(FavoritesCompanion data) {
    return Favorite(
      verseId: data.verseId.present ? data.verseId.value : this.verseId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Favorite(')
          ..write('verseId: $verseId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(verseId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Favorite &&
          other.verseId == this.verseId &&
          other.createdAt == this.createdAt);
}

class FavoritesCompanion extends UpdateCompanion<Favorite> {
  final Value<int> verseId;
  final Value<DateTime> createdAt;
  const FavoritesCompanion({
    this.verseId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  FavoritesCompanion.insert({
    this.verseId = const Value.absent(),
    required DateTime createdAt,
  }) : createdAt = Value(createdAt);
  static Insertable<Favorite> custom({
    Expression<int>? verseId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (verseId != null) 'verse_id': verseId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  FavoritesCompanion copyWith(
      {Value<int>? verseId, Value<DateTime>? createdAt}) {
    return FavoritesCompanion(
      verseId: verseId ?? this.verseId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (verseId.present) {
      map['verse_id'] = Variable<int>(verseId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('verseId: $verseId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class PrayerRequests extends Table
    with TableInfo<PrayerRequests, PrayerRequest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PrayerRequests(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT');
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _descriptionMarkdownMeta =
      const VerificationMeta('descriptionMarkdown');
  late final GeneratedColumn<String> descriptionMarkdown =
      GeneratedColumn<String>('description_markdown', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          $customConstraints: 'NOT NULL DEFAULT \'\'',
          defaultValue: const CustomExpression('\'\''));
  late final GeneratedColumnWithTypeConverter<PrayerStatus, String> status =
      GeneratedColumn<String>('status', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<PrayerStatus>(PrayerRequests.$converterstatus);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _answeredAtMeta =
      const VerificationMeta('answeredAt');
  late final GeneratedColumn<DateTime> answeredAt = GeneratedColumn<DateTime>(
      'answered_at', aliasedName, true,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _answerNoteMeta =
      const VerificationMeta('answerNote');
  late final GeneratedColumn<String> answerNote = GeneratedColumn<String>(
      'answer_note', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        descriptionMarkdown,
        status,
        createdAt,
        updatedAt,
        answeredAt,
        answerNote
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prayer_requests';
  @override
  VerificationContext validateIntegrity(Insertable<PrayerRequest> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description_markdown')) {
      context.handle(
          _descriptionMarkdownMeta,
          descriptionMarkdown.isAcceptableOrUnknown(
              data['description_markdown']!, _descriptionMarkdownMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('answered_at')) {
      context.handle(
          _answeredAtMeta,
          answeredAt.isAcceptableOrUnknown(
              data['answered_at']!, _answeredAtMeta));
    }
    if (data.containsKey('answer_note')) {
      context.handle(
          _answerNoteMeta,
          answerNote.isAcceptableOrUnknown(
              data['answer_note']!, _answerNoteMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrayerRequest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrayerRequest(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      descriptionMarkdown: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}description_markdown'])!,
      status: PrayerRequests.$converterstatus.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      answeredAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}answered_at']),
      answerNote: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}answer_note']),
    );
  }

  @override
  PrayerRequests createAlias(String alias) {
    return PrayerRequests(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PrayerStatus, String, String> $converterstatus =
      const EnumNameConverter<PrayerStatus>(PrayerStatus.values);
  @override
  List<String> get customConstraints => const [
        'CHECK((status = \'pending\' AND answered_at IS NULL)OR(status = \'answered\' AND answered_at IS NOT NULL))'
      ];
  @override
  bool get dontWriteConstraints => true;
}

class PrayerRequest extends DataClass implements Insertable<PrayerRequest> {
  final int id;
  final String title;
  final String descriptionMarkdown;
  final PrayerStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? answeredAt;
  final String? answerNote;
  const PrayerRequest(
      {required this.id,
      required this.title,
      required this.descriptionMarkdown,
      required this.status,
      required this.createdAt,
      required this.updatedAt,
      this.answeredAt,
      this.answerNote});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['description_markdown'] = Variable<String>(descriptionMarkdown);
    {
      map['status'] =
          Variable<String>(PrayerRequests.$converterstatus.toSql(status));
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || answeredAt != null) {
      map['answered_at'] = Variable<DateTime>(answeredAt);
    }
    if (!nullToAbsent || answerNote != null) {
      map['answer_note'] = Variable<String>(answerNote);
    }
    return map;
  }

  PrayerRequestsCompanion toCompanion(bool nullToAbsent) {
    return PrayerRequestsCompanion(
      id: Value(id),
      title: Value(title),
      descriptionMarkdown: Value(descriptionMarkdown),
      status: Value(status),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      answeredAt: answeredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(answeredAt),
      answerNote: answerNote == null && nullToAbsent
          ? const Value.absent()
          : Value(answerNote),
    );
  }

  factory PrayerRequest.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrayerRequest(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      descriptionMarkdown:
          serializer.fromJson<String>(json['description_markdown']),
      status: PrayerRequests.$converterstatus
          .fromJson(serializer.fromJson<String>(json['status'])),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
      answeredAt: serializer.fromJson<DateTime?>(json['answered_at']),
      answerNote: serializer.fromJson<String?>(json['answer_note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'description_markdown': serializer.toJson<String>(descriptionMarkdown),
      'status': serializer
          .toJson<String>(PrayerRequests.$converterstatus.toJson(status)),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
      'answered_at': serializer.toJson<DateTime?>(answeredAt),
      'answer_note': serializer.toJson<String?>(answerNote),
    };
  }

  PrayerRequest copyWith(
          {int? id,
          String? title,
          String? descriptionMarkdown,
          PrayerStatus? status,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> answeredAt = const Value.absent(),
          Value<String?> answerNote = const Value.absent()}) =>
      PrayerRequest(
        id: id ?? this.id,
        title: title ?? this.title,
        descriptionMarkdown: descriptionMarkdown ?? this.descriptionMarkdown,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        answeredAt: answeredAt.present ? answeredAt.value : this.answeredAt,
        answerNote: answerNote.present ? answerNote.value : this.answerNote,
      );
  PrayerRequest copyWithCompanion(PrayerRequestsCompanion data) {
    return PrayerRequest(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      descriptionMarkdown: data.descriptionMarkdown.present
          ? data.descriptionMarkdown.value
          : this.descriptionMarkdown,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      answeredAt:
          data.answeredAt.present ? data.answeredAt.value : this.answeredAt,
      answerNote:
          data.answerNote.present ? data.answerNote.value : this.answerNote,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrayerRequest(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('descriptionMarkdown: $descriptionMarkdown, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('answerNote: $answerNote')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, descriptionMarkdown, status,
      createdAt, updatedAt, answeredAt, answerNote);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrayerRequest &&
          other.id == this.id &&
          other.title == this.title &&
          other.descriptionMarkdown == this.descriptionMarkdown &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.answeredAt == this.answeredAt &&
          other.answerNote == this.answerNote);
}

class PrayerRequestsCompanion extends UpdateCompanion<PrayerRequest> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> descriptionMarkdown;
  final Value<PrayerStatus> status;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> answeredAt;
  final Value<String?> answerNote;
  const PrayerRequestsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.descriptionMarkdown = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.answerNote = const Value.absent(),
  });
  PrayerRequestsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.descriptionMarkdown = const Value.absent(),
    required PrayerStatus status,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.answeredAt = const Value.absent(),
    this.answerNote = const Value.absent(),
  })  : title = Value(title),
        status = Value(status),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<PrayerRequest> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? descriptionMarkdown,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? answeredAt,
    Expression<String>? answerNote,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (descriptionMarkdown != null)
        'description_markdown': descriptionMarkdown,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (answeredAt != null) 'answered_at': answeredAt,
      if (answerNote != null) 'answer_note': answerNote,
    });
  }

  PrayerRequestsCompanion copyWith(
      {Value<int>? id,
      Value<String>? title,
      Value<String>? descriptionMarkdown,
      Value<PrayerStatus>? status,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? answeredAt,
      Value<String?>? answerNote}) {
    return PrayerRequestsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      descriptionMarkdown: descriptionMarkdown ?? this.descriptionMarkdown,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      answeredAt: answeredAt ?? this.answeredAt,
      answerNote: answerNote ?? this.answerNote,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (descriptionMarkdown.present) {
      map['description_markdown'] = Variable<String>(descriptionMarkdown.value);
    }
    if (status.present) {
      map['status'] =
          Variable<String>(PrayerRequests.$converterstatus.toSql(status.value));
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<DateTime>(answeredAt.value);
    }
    if (answerNote.present) {
      map['answer_note'] = Variable<String>(answerNote.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrayerRequestsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('descriptionMarkdown: $descriptionMarkdown, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('answerNote: $answerNote')
          ..write(')'))
        .toString();
  }
}

class PrayerReferences extends Table
    with TableInfo<PrayerReferences, PrayerReference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PrayerReferences(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT');
  static const VerificationMeta _prayerIdMeta =
      const VerificationMeta('prayerId');
  late final GeneratedColumn<int> prayerId = GeneratedColumn<int>(
      'prayer_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL REFERENCES prayer_requests(id)ON DELETE CASCADE');
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
      'book_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL REFERENCES books(id)');
  static const VerificationMeta _chapterMeta =
      const VerificationMeta('chapter');
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
      'chapter', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _verseStartMeta =
      const VerificationMeta('verseStart');
  late final GeneratedColumn<int> verseStart = GeneratedColumn<int>(
      'verse_start', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _verseEndMeta =
      const VerificationMeta('verseEnd');
  late final GeneratedColumn<int> verseEnd = GeneratedColumn<int>(
      'verse_end', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: '');
  @override
  List<GeneratedColumn> get $columns =>
      [id, prayerId, bookId, chapter, verseStart, verseEnd];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prayer_references';
  @override
  VerificationContext validateIntegrity(Insertable<PrayerReference> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('prayer_id')) {
      context.handle(_prayerIdMeta,
          prayerId.isAcceptableOrUnknown(data['prayer_id']!, _prayerIdMeta));
    } else if (isInserting) {
      context.missing(_prayerIdMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(_chapterMeta,
          chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta));
    }
    if (data.containsKey('verse_start')) {
      context.handle(
          _verseStartMeta,
          verseStart.isAcceptableOrUnknown(
              data['verse_start']!, _verseStartMeta));
    }
    if (data.containsKey('verse_end')) {
      context.handle(_verseEndMeta,
          verseEnd.isAcceptableOrUnknown(data['verse_end']!, _verseEndMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrayerReference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrayerReference(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      prayerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}prayer_id'])!,
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}book_id'])!,
      chapter: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter']),
      verseStart: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}verse_start']),
      verseEnd: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}verse_end']),
    );
  }

  @override
  PrayerReferences createAlias(String alias) {
    return PrayerReferences(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
        'CHECK(verse_start IS NULL OR chapter IS NOT NULL)',
        'CHECK(verse_end IS NULL OR(verse_start IS NOT NULL AND verse_end >= verse_start))'
      ];
  @override
  bool get dontWriteConstraints => true;
}

class PrayerReference extends DataClass implements Insertable<PrayerReference> {
  final int id;
  final int prayerId;
  final int bookId;
  final int? chapter;
  final int? verseStart;
  final int? verseEnd;
  const PrayerReference(
      {required this.id,
      required this.prayerId,
      required this.bookId,
      this.chapter,
      this.verseStart,
      this.verseEnd});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['prayer_id'] = Variable<int>(prayerId);
    map['book_id'] = Variable<int>(bookId);
    if (!nullToAbsent || chapter != null) {
      map['chapter'] = Variable<int>(chapter);
    }
    if (!nullToAbsent || verseStart != null) {
      map['verse_start'] = Variable<int>(verseStart);
    }
    if (!nullToAbsent || verseEnd != null) {
      map['verse_end'] = Variable<int>(verseEnd);
    }
    return map;
  }

  PrayerReferencesCompanion toCompanion(bool nullToAbsent) {
    return PrayerReferencesCompanion(
      id: Value(id),
      prayerId: Value(prayerId),
      bookId: Value(bookId),
      chapter: chapter == null && nullToAbsent
          ? const Value.absent()
          : Value(chapter),
      verseStart: verseStart == null && nullToAbsent
          ? const Value.absent()
          : Value(verseStart),
      verseEnd: verseEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(verseEnd),
    );
  }

  factory PrayerReference.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrayerReference(
      id: serializer.fromJson<int>(json['id']),
      prayerId: serializer.fromJson<int>(json['prayer_id']),
      bookId: serializer.fromJson<int>(json['book_id']),
      chapter: serializer.fromJson<int?>(json['chapter']),
      verseStart: serializer.fromJson<int?>(json['verse_start']),
      verseEnd: serializer.fromJson<int?>(json['verse_end']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'prayer_id': serializer.toJson<int>(prayerId),
      'book_id': serializer.toJson<int>(bookId),
      'chapter': serializer.toJson<int?>(chapter),
      'verse_start': serializer.toJson<int?>(verseStart),
      'verse_end': serializer.toJson<int?>(verseEnd),
    };
  }

  PrayerReference copyWith(
          {int? id,
          int? prayerId,
          int? bookId,
          Value<int?> chapter = const Value.absent(),
          Value<int?> verseStart = const Value.absent(),
          Value<int?> verseEnd = const Value.absent()}) =>
      PrayerReference(
        id: id ?? this.id,
        prayerId: prayerId ?? this.prayerId,
        bookId: bookId ?? this.bookId,
        chapter: chapter.present ? chapter.value : this.chapter,
        verseStart: verseStart.present ? verseStart.value : this.verseStart,
        verseEnd: verseEnd.present ? verseEnd.value : this.verseEnd,
      );
  PrayerReference copyWithCompanion(PrayerReferencesCompanion data) {
    return PrayerReference(
      id: data.id.present ? data.id.value : this.id,
      prayerId: data.prayerId.present ? data.prayerId.value : this.prayerId,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      verseStart:
          data.verseStart.present ? data.verseStart.value : this.verseStart,
      verseEnd: data.verseEnd.present ? data.verseEnd.value : this.verseEnd,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrayerReference(')
          ..write('id: $id, ')
          ..write('prayerId: $prayerId, ')
          ..write('bookId: $bookId, ')
          ..write('chapter: $chapter, ')
          ..write('verseStart: $verseStart, ')
          ..write('verseEnd: $verseEnd')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, prayerId, bookId, chapter, verseStart, verseEnd);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrayerReference &&
          other.id == this.id &&
          other.prayerId == this.prayerId &&
          other.bookId == this.bookId &&
          other.chapter == this.chapter &&
          other.verseStart == this.verseStart &&
          other.verseEnd == this.verseEnd);
}

class PrayerReferencesCompanion extends UpdateCompanion<PrayerReference> {
  final Value<int> id;
  final Value<int> prayerId;
  final Value<int> bookId;
  final Value<int?> chapter;
  final Value<int?> verseStart;
  final Value<int?> verseEnd;
  const PrayerReferencesCompanion({
    this.id = const Value.absent(),
    this.prayerId = const Value.absent(),
    this.bookId = const Value.absent(),
    this.chapter = const Value.absent(),
    this.verseStart = const Value.absent(),
    this.verseEnd = const Value.absent(),
  });
  PrayerReferencesCompanion.insert({
    this.id = const Value.absent(),
    required int prayerId,
    required int bookId,
    this.chapter = const Value.absent(),
    this.verseStart = const Value.absent(),
    this.verseEnd = const Value.absent(),
  })  : prayerId = Value(prayerId),
        bookId = Value(bookId);
  static Insertable<PrayerReference> custom({
    Expression<int>? id,
    Expression<int>? prayerId,
    Expression<int>? bookId,
    Expression<int>? chapter,
    Expression<int>? verseStart,
    Expression<int>? verseEnd,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (prayerId != null) 'prayer_id': prayerId,
      if (bookId != null) 'book_id': bookId,
      if (chapter != null) 'chapter': chapter,
      if (verseStart != null) 'verse_start': verseStart,
      if (verseEnd != null) 'verse_end': verseEnd,
    });
  }

  PrayerReferencesCompanion copyWith(
      {Value<int>? id,
      Value<int>? prayerId,
      Value<int>? bookId,
      Value<int?>? chapter,
      Value<int?>? verseStart,
      Value<int?>? verseEnd}) {
    return PrayerReferencesCompanion(
      id: id ?? this.id,
      prayerId: prayerId ?? this.prayerId,
      bookId: bookId ?? this.bookId,
      chapter: chapter ?? this.chapter,
      verseStart: verseStart ?? this.verseStart,
      verseEnd: verseEnd ?? this.verseEnd,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (prayerId.present) {
      map['prayer_id'] = Variable<int>(prayerId.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (verseStart.present) {
      map['verse_start'] = Variable<int>(verseStart.value);
    }
    if (verseEnd.present) {
      map['verse_end'] = Variable<int>(verseEnd.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrayerReferencesCompanion(')
          ..write('id: $id, ')
          ..write('prayerId: $prayerId, ')
          ..write('bookId: $bookId, ')
          ..write('chapter: $chapter, ')
          ..write('verseStart: $verseStart, ')
          ..write('verseEnd: $verseEnd')
          ..write(')'))
        .toString();
  }
}

class Fasts extends Table with TableInfo<Fasts, Fast> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Fasts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT');
  static const VerificationMeta _purposeMeta =
      const VerificationMeta('purpose');
  late final GeneratedColumn<String> purpose = GeneratedColumn<String>(
      'purpose', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
      'start_date', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _plannedDaysMeta =
      const VerificationMeta('plannedDays');
  late final GeneratedColumn<int> plannedDays = GeneratedColumn<int>(
      'planned_days', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
      'end_date', aliasedName, true,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _notesMarkdownMeta =
      const VerificationMeta('notesMarkdown');
  late final GeneratedColumn<String> notesMarkdown = GeneratedColumn<String>(
      'notes_markdown', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'\'',
      defaultValue: const CustomExpression('\'\''));
  static const VerificationMeta _cancelledAtMeta =
      const VerificationMeta('cancelledAt');
  late final GeneratedColumn<DateTime> cancelledAt = GeneratedColumn<DateTime>(
      'cancelled_at', aliasedName, true,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns => [
        id,
        purpose,
        startDate,
        plannedDays,
        endDate,
        notesMarkdown,
        cancelledAt,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fasts';
  @override
  VerificationContext validateIntegrity(Insertable<Fast> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('purpose')) {
      context.handle(_purposeMeta,
          purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta));
    } else if (isInserting) {
      context.missing(_purposeMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('planned_days')) {
      context.handle(
          _plannedDaysMeta,
          plannedDays.isAcceptableOrUnknown(
              data['planned_days']!, _plannedDaysMeta));
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    }
    if (data.containsKey('notes_markdown')) {
      context.handle(
          _notesMarkdownMeta,
          notesMarkdown.isAcceptableOrUnknown(
              data['notes_markdown']!, _notesMarkdownMeta));
    }
    if (data.containsKey('cancelled_at')) {
      context.handle(
          _cancelledAtMeta,
          cancelledAt.isAcceptableOrUnknown(
              data['cancelled_at']!, _cancelledAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Fast map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Fast(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      purpose: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}purpose'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}start_date'])!,
      plannedDays: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}planned_days']),
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}end_date']),
      notesMarkdown: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes_markdown'])!,
      cancelledAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}cancelled_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  Fasts createAlias(String alias) {
    return Fasts(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
        'CHECK(planned_days IS NULL OR planned_days >= 1)',
        'CHECK(end_date IS NULL OR end_date >= start_date)'
      ];
  @override
  bool get dontWriteConstraints => true;
}

class Fast extends DataClass implements Insertable<Fast> {
  final int id;
  final String purpose;
  final DateTime startDate;
  final int? plannedDays;
  final DateTime? endDate;
  final String notesMarkdown;

  /// Día en que se interrumpió (NULL = no se interrumpió).
  final DateTime? cancelledAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Fast(
      {required this.id,
      required this.purpose,
      required this.startDate,
      this.plannedDays,
      this.endDate,
      required this.notesMarkdown,
      this.cancelledAt,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['purpose'] = Variable<String>(purpose);
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || plannedDays != null) {
      map['planned_days'] = Variable<int>(plannedDays);
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    map['notes_markdown'] = Variable<String>(notesMarkdown);
    if (!nullToAbsent || cancelledAt != null) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  FastsCompanion toCompanion(bool nullToAbsent) {
    return FastsCompanion(
      id: Value(id),
      purpose: Value(purpose),
      startDate: Value(startDate),
      plannedDays: plannedDays == null && nullToAbsent
          ? const Value.absent()
          : Value(plannedDays),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      notesMarkdown: Value(notesMarkdown),
      cancelledAt: cancelledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(cancelledAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Fast.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Fast(
      id: serializer.fromJson<int>(json['id']),
      purpose: serializer.fromJson<String>(json['purpose']),
      startDate: serializer.fromJson<DateTime>(json['start_date']),
      plannedDays: serializer.fromJson<int?>(json['planned_days']),
      endDate: serializer.fromJson<DateTime?>(json['end_date']),
      notesMarkdown: serializer.fromJson<String>(json['notes_markdown']),
      cancelledAt: serializer.fromJson<DateTime?>(json['cancelled_at']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'purpose': serializer.toJson<String>(purpose),
      'start_date': serializer.toJson<DateTime>(startDate),
      'planned_days': serializer.toJson<int?>(plannedDays),
      'end_date': serializer.toJson<DateTime?>(endDate),
      'notes_markdown': serializer.toJson<String>(notesMarkdown),
      'cancelled_at': serializer.toJson<DateTime?>(cancelledAt),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Fast copyWith(
          {int? id,
          String? purpose,
          DateTime? startDate,
          Value<int?> plannedDays = const Value.absent(),
          Value<DateTime?> endDate = const Value.absent(),
          String? notesMarkdown,
          Value<DateTime?> cancelledAt = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      Fast(
        id: id ?? this.id,
        purpose: purpose ?? this.purpose,
        startDate: startDate ?? this.startDate,
        plannedDays: plannedDays.present ? plannedDays.value : this.plannedDays,
        endDate: endDate.present ? endDate.value : this.endDate,
        notesMarkdown: notesMarkdown ?? this.notesMarkdown,
        cancelledAt: cancelledAt.present ? cancelledAt.value : this.cancelledAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Fast copyWithCompanion(FastsCompanion data) {
    return Fast(
      id: data.id.present ? data.id.value : this.id,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      plannedDays:
          data.plannedDays.present ? data.plannedDays.value : this.plannedDays,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      notesMarkdown: data.notesMarkdown.present
          ? data.notesMarkdown.value
          : this.notesMarkdown,
      cancelledAt:
          data.cancelledAt.present ? data.cancelledAt.value : this.cancelledAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Fast(')
          ..write('id: $id, ')
          ..write('purpose: $purpose, ')
          ..write('startDate: $startDate, ')
          ..write('plannedDays: $plannedDays, ')
          ..write('endDate: $endDate, ')
          ..write('notesMarkdown: $notesMarkdown, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, purpose, startDate, plannedDays, endDate,
      notesMarkdown, cancelledAt, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Fast &&
          other.id == this.id &&
          other.purpose == this.purpose &&
          other.startDate == this.startDate &&
          other.plannedDays == this.plannedDays &&
          other.endDate == this.endDate &&
          other.notesMarkdown == this.notesMarkdown &&
          other.cancelledAt == this.cancelledAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class FastsCompanion extends UpdateCompanion<Fast> {
  final Value<int> id;
  final Value<String> purpose;
  final Value<DateTime> startDate;
  final Value<int?> plannedDays;
  final Value<DateTime?> endDate;
  final Value<String> notesMarkdown;
  final Value<DateTime?> cancelledAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const FastsCompanion({
    this.id = const Value.absent(),
    this.purpose = const Value.absent(),
    this.startDate = const Value.absent(),
    this.plannedDays = const Value.absent(),
    this.endDate = const Value.absent(),
    this.notesMarkdown = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  FastsCompanion.insert({
    this.id = const Value.absent(),
    required String purpose,
    required DateTime startDate,
    this.plannedDays = const Value.absent(),
    this.endDate = const Value.absent(),
    this.notesMarkdown = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  })  : purpose = Value(purpose),
        startDate = Value(startDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<Fast> custom({
    Expression<int>? id,
    Expression<String>? purpose,
    Expression<DateTime>? startDate,
    Expression<int>? plannedDays,
    Expression<DateTime>? endDate,
    Expression<String>? notesMarkdown,
    Expression<DateTime>? cancelledAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (purpose != null) 'purpose': purpose,
      if (startDate != null) 'start_date': startDate,
      if (plannedDays != null) 'planned_days': plannedDays,
      if (endDate != null) 'end_date': endDate,
      if (notesMarkdown != null) 'notes_markdown': notesMarkdown,
      if (cancelledAt != null) 'cancelled_at': cancelledAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  FastsCompanion copyWith(
      {Value<int>? id,
      Value<String>? purpose,
      Value<DateTime>? startDate,
      Value<int?>? plannedDays,
      Value<DateTime?>? endDate,
      Value<String>? notesMarkdown,
      Value<DateTime?>? cancelledAt,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return FastsCompanion(
      id: id ?? this.id,
      purpose: purpose ?? this.purpose,
      startDate: startDate ?? this.startDate,
      plannedDays: plannedDays ?? this.plannedDays,
      endDate: endDate ?? this.endDate,
      notesMarkdown: notesMarkdown ?? this.notesMarkdown,
      cancelledAt: cancelledAt ?? this.cancelledAt,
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
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (plannedDays.present) {
      map['planned_days'] = Variable<int>(plannedDays.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (notesMarkdown.present) {
      map['notes_markdown'] = Variable<String>(notesMarkdown.value);
    }
    if (cancelledAt.present) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt.value);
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
    return (StringBuffer('FastsCompanion(')
          ..write('id: $id, ')
          ..write('purpose: $purpose, ')
          ..write('startDate: $startDate, ')
          ..write('plannedDays: $plannedDays, ')
          ..write('endDate: $endDate, ')
          ..write('notesMarkdown: $notesMarkdown, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class Commitments extends Table with TableInfo<Commitments, Commitment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Commitments(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT');
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'\'',
      defaultValue: const CustomExpression('\'\''));
  static const VerificationMeta _startsAtMeta =
      const VerificationMeta('startsAt');
  late final GeneratedColumn<DateTime> startsAt = GeneratedColumn<DateTime>(
      'starts_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _hasTimeMeta =
      const VerificationMeta('hasTime');
  late final GeneratedColumn<bool> hasTime = GeneratedColumn<bool>(
      'has_time', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT 0',
      defaultValue: const CustomExpression('0'));
  static const VerificationMeta _reminderMinutesMeta =
      const VerificationMeta('reminderMinutes');
  late final GeneratedColumn<int> reminderMinutes = GeneratedColumn<int>(
      'reminder_minutes', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _isDoneMeta = const VerificationMeta('isDone');
  late final GeneratedColumn<bool> isDone = GeneratedColumn<bool>(
      'is_done', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT 0',
      defaultValue: const CustomExpression('0'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        notes,
        startsAt,
        hasTime,
        reminderMinutes,
        isDone,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'commitments';
  @override
  VerificationContext validateIntegrity(Insertable<Commitment> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('starts_at')) {
      context.handle(_startsAtMeta,
          startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta));
    } else if (isInserting) {
      context.missing(_startsAtMeta);
    }
    if (data.containsKey('has_time')) {
      context.handle(_hasTimeMeta,
          hasTime.isAcceptableOrUnknown(data['has_time']!, _hasTimeMeta));
    }
    if (data.containsKey('reminder_minutes')) {
      context.handle(
          _reminderMinutesMeta,
          reminderMinutes.isAcceptableOrUnknown(
              data['reminder_minutes']!, _reminderMinutesMeta));
    }
    if (data.containsKey('is_done')) {
      context.handle(_isDoneMeta,
          isDone.isAcceptableOrUnknown(data['is_done']!, _isDoneMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Commitment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Commitment(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      startsAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}starts_at'])!,
      hasTime: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}has_time'])!,
      reminderMinutes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reminder_minutes']),
      isDone: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_done'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  Commitments createAlias(String alias) {
    return Commitments(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Commitment extends DataClass implements Insertable<Commitment> {
  final int id;
  final String title;
  final String notes;
  final DateTime startsAt;
  final bool hasTime;
  final int? reminderMinutes;
  final bool isDone;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Commitment(
      {required this.id,
      required this.title,
      required this.notes,
      required this.startsAt,
      required this.hasTime,
      this.reminderMinutes,
      required this.isDone,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['notes'] = Variable<String>(notes);
    map['starts_at'] = Variable<DateTime>(startsAt);
    map['has_time'] = Variable<bool>(hasTime);
    if (!nullToAbsent || reminderMinutes != null) {
      map['reminder_minutes'] = Variable<int>(reminderMinutes);
    }
    map['is_done'] = Variable<bool>(isDone);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CommitmentsCompanion toCompanion(bool nullToAbsent) {
    return CommitmentsCompanion(
      id: Value(id),
      title: Value(title),
      notes: Value(notes),
      startsAt: Value(startsAt),
      hasTime: Value(hasTime),
      reminderMinutes: reminderMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderMinutes),
      isDone: Value(isDone),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Commitment.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Commitment(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      notes: serializer.fromJson<String>(json['notes']),
      startsAt: serializer.fromJson<DateTime>(json['starts_at']),
      hasTime: serializer.fromJson<bool>(json['has_time']),
      reminderMinutes: serializer.fromJson<int?>(json['reminder_minutes']),
      isDone: serializer.fromJson<bool>(json['is_done']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'notes': serializer.toJson<String>(notes),
      'starts_at': serializer.toJson<DateTime>(startsAt),
      'has_time': serializer.toJson<bool>(hasTime),
      'reminder_minutes': serializer.toJson<int?>(reminderMinutes),
      'is_done': serializer.toJson<bool>(isDone),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Commitment copyWith(
          {int? id,
          String? title,
          String? notes,
          DateTime? startsAt,
          bool? hasTime,
          Value<int?> reminderMinutes = const Value.absent(),
          bool? isDone,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      Commitment(
        id: id ?? this.id,
        title: title ?? this.title,
        notes: notes ?? this.notes,
        startsAt: startsAt ?? this.startsAt,
        hasTime: hasTime ?? this.hasTime,
        reminderMinutes: reminderMinutes.present
            ? reminderMinutes.value
            : this.reminderMinutes,
        isDone: isDone ?? this.isDone,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Commitment copyWithCompanion(CommitmentsCompanion data) {
    return Commitment(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      notes: data.notes.present ? data.notes.value : this.notes,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      hasTime: data.hasTime.present ? data.hasTime.value : this.hasTime,
      reminderMinutes: data.reminderMinutes.present
          ? data.reminderMinutes.value
          : this.reminderMinutes,
      isDone: data.isDone.present ? data.isDone.value : this.isDone,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Commitment(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('startsAt: $startsAt, ')
          ..write('hasTime: $hasTime, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('isDone: $isDone, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, notes, startsAt, hasTime,
      reminderMinutes, isDone, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Commitment &&
          other.id == this.id &&
          other.title == this.title &&
          other.notes == this.notes &&
          other.startsAt == this.startsAt &&
          other.hasTime == this.hasTime &&
          other.reminderMinutes == this.reminderMinutes &&
          other.isDone == this.isDone &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CommitmentsCompanion extends UpdateCompanion<Commitment> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> notes;
  final Value<DateTime> startsAt;
  final Value<bool> hasTime;
  final Value<int?> reminderMinutes;
  final Value<bool> isDone;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const CommitmentsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.hasTime = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.isDone = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CommitmentsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.notes = const Value.absent(),
    required DateTime startsAt,
    this.hasTime = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.isDone = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  })  : title = Value(title),
        startsAt = Value(startsAt),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<Commitment> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? notes,
    Expression<DateTime>? startsAt,
    Expression<bool>? hasTime,
    Expression<int>? reminderMinutes,
    Expression<bool>? isDone,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (notes != null) 'notes': notes,
      if (startsAt != null) 'starts_at': startsAt,
      if (hasTime != null) 'has_time': hasTime,
      if (reminderMinutes != null) 'reminder_minutes': reminderMinutes,
      if (isDone != null) 'is_done': isDone,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CommitmentsCompanion copyWith(
      {Value<int>? id,
      Value<String>? title,
      Value<String>? notes,
      Value<DateTime>? startsAt,
      Value<bool>? hasTime,
      Value<int?>? reminderMinutes,
      Value<bool>? isDone,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return CommitmentsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      startsAt: startsAt ?? this.startsAt,
      hasTime: hasTime ?? this.hasTime,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      isDone: isDone ?? this.isDone,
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
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<DateTime>(startsAt.value);
    }
    if (hasTime.present) {
      map['has_time'] = Variable<bool>(hasTime.value);
    }
    if (reminderMinutes.present) {
      map['reminder_minutes'] = Variable<int>(reminderMinutes.value);
    }
    if (isDone.present) {
      map['is_done'] = Variable<bool>(isDone.value);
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
    return (StringBuffer('CommitmentsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('startsAt: $startsAt, ')
          ..write('hasTime: $hasTime, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('isDone: $isDone, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class Learnings extends Table with TableInfo<Learnings, Learning> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Learnings(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT');
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  late final GeneratedColumn<DateTime> day = GeneratedColumn<DateTime>(
      'day', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL UNIQUE');
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns =>
      [id, day, content, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'learnings';
  @override
  VerificationContext validateIntegrity(Insertable<Learning> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('day')) {
      context.handle(
          _dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Learning map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Learning(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      day: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}day'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  Learnings createAlias(String alias) {
    return Learnings(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Learning extends DataClass implements Insertable<Learning> {
  final int id;
  final DateTime day;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Learning(
      {required this.id,
      required this.day,
      required this.content,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['day'] = Variable<DateTime>(day);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LearningsCompanion toCompanion(bool nullToAbsent) {
    return LearningsCompanion(
      id: Value(id),
      day: Value(day),
      content: Value(content),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Learning.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Learning(
      id: serializer.fromJson<int>(json['id']),
      day: serializer.fromJson<DateTime>(json['day']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'day': serializer.toJson<DateTime>(day),
      'content': serializer.toJson<String>(content),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Learning copyWith(
          {int? id,
          DateTime? day,
          String? content,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      Learning(
        id: id ?? this.id,
        day: day ?? this.day,
        content: content ?? this.content,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Learning copyWithCompanion(LearningsCompanion data) {
    return Learning(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Learning(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, day, content, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Learning &&
          other.id == this.id &&
          other.day == this.day &&
          other.content == this.content &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LearningsCompanion extends UpdateCompanion<Learning> {
  final Value<int> id;
  final Value<DateTime> day;
  final Value<String> content;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const LearningsCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LearningsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime day,
    required String content,
    required DateTime createdAt,
    required DateTime updatedAt,
  })  : day = Value(day),
        content = Value(content),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<Learning> custom({
    Expression<int>? id,
    Expression<DateTime>? day,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LearningsCompanion copyWith(
      {Value<int>? id,
      Value<DateTime>? day,
      Value<String>? content,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return LearningsCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      content: content ?? this.content,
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
    if (day.present) {
      map['day'] = Variable<DateTime>(day.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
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
    return (StringBuffer('LearningsCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class ReadingBooks extends Table with TableInfo<ReadingBooks, ReadingBook> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ReadingBooks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT');
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
      'author', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'\'',
      defaultValue: const CustomExpression('\'\''));
  static const VerificationMeta _chapterCountMeta =
      const VerificationMeta('chapterCount');
  late final GeneratedColumn<int> chapterCount = GeneratedColumn<int>(
      'chapter_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _lastChapterMeta =
      const VerificationMeta('lastChapter');
  late final GeneratedColumn<int> lastChapter = GeneratedColumn<int>(
      'last_chapter', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT 0',
      defaultValue: const CustomExpression('0'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns =>
      [id, title, author, chapterCount, lastChapter, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_books';
  @override
  VerificationContext validateIntegrity(Insertable<ReadingBook> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(_authorMeta,
          author.isAcceptableOrUnknown(data['author']!, _authorMeta));
    }
    if (data.containsKey('chapter_count')) {
      context.handle(
          _chapterCountMeta,
          chapterCount.isAcceptableOrUnknown(
              data['chapter_count']!, _chapterCountMeta));
    } else if (isInserting) {
      context.missing(_chapterCountMeta);
    }
    if (data.containsKey('last_chapter')) {
      context.handle(
          _lastChapterMeta,
          lastChapter.isAcceptableOrUnknown(
              data['last_chapter']!, _lastChapterMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingBook map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingBook(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      author: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}author'])!,
      chapterCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_count'])!,
      lastChapter: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_chapter'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  ReadingBooks createAlias(String alias) {
    return ReadingBooks(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class ReadingBook extends DataClass implements Insertable<ReadingBook> {
  final int id;
  final String title;
  final String author;
  final int chapterCount;
  final int lastChapter;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ReadingBook(
      {required this.id,
      required this.title,
      required this.author,
      required this.chapterCount,
      required this.lastChapter,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['author'] = Variable<String>(author);
    map['chapter_count'] = Variable<int>(chapterCount);
    map['last_chapter'] = Variable<int>(lastChapter);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReadingBooksCompanion toCompanion(bool nullToAbsent) {
    return ReadingBooksCompanion(
      id: Value(id),
      title: Value(title),
      author: Value(author),
      chapterCount: Value(chapterCount),
      lastChapter: Value(lastChapter),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReadingBook.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingBook(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String>(json['author']),
      chapterCount: serializer.fromJson<int>(json['chapter_count']),
      lastChapter: serializer.fromJson<int>(json['last_chapter']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String>(author),
      'chapter_count': serializer.toJson<int>(chapterCount),
      'last_chapter': serializer.toJson<int>(lastChapter),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReadingBook copyWith(
          {int? id,
          String? title,
          String? author,
          int? chapterCount,
          int? lastChapter,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      ReadingBook(
        id: id ?? this.id,
        title: title ?? this.title,
        author: author ?? this.author,
        chapterCount: chapterCount ?? this.chapterCount,
        lastChapter: lastChapter ?? this.lastChapter,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ReadingBook copyWithCompanion(ReadingBooksCompanion data) {
    return ReadingBook(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      chapterCount: data.chapterCount.present
          ? data.chapterCount.value
          : this.chapterCount,
      lastChapter:
          data.lastChapter.present ? data.lastChapter.value : this.lastChapter,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingBook(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('chapterCount: $chapterCount, ')
          ..write('lastChapter: $lastChapter, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, title, author, chapterCount, lastChapter, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingBook &&
          other.id == this.id &&
          other.title == this.title &&
          other.author == this.author &&
          other.chapterCount == this.chapterCount &&
          other.lastChapter == this.lastChapter &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ReadingBooksCompanion extends UpdateCompanion<ReadingBook> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> author;
  final Value<int> chapterCount;
  final Value<int> lastChapter;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ReadingBooksCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.chapterCount = const Value.absent(),
    this.lastChapter = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ReadingBooksCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.author = const Value.absent(),
    required int chapterCount,
    this.lastChapter = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  })  : title = Value(title),
        chapterCount = Value(chapterCount),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<ReadingBook> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? author,
    Expression<int>? chapterCount,
    Expression<int>? lastChapter,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (chapterCount != null) 'chapter_count': chapterCount,
      if (lastChapter != null) 'last_chapter': lastChapter,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ReadingBooksCompanion copyWith(
      {Value<int>? id,
      Value<String>? title,
      Value<String>? author,
      Value<int>? chapterCount,
      Value<int>? lastChapter,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return ReadingBooksCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      chapterCount: chapterCount ?? this.chapterCount,
      lastChapter: lastChapter ?? this.lastChapter,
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
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (chapterCount.present) {
      map['chapter_count'] = Variable<int>(chapterCount.value);
    }
    if (lastChapter.present) {
      map['last_chapter'] = Variable<int>(lastChapter.value);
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
    return (StringBuffer('ReadingBooksCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('chapterCount: $chapterCount, ')
          ..write('lastChapter: $lastChapter, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class ReadingChapters extends Table
    with TableInfo<ReadingChapters, ReadingChapter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ReadingChapters(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT');
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
      'book_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL REFERENCES reading_books(id)ON DELETE CASCADE');
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  late final GeneratedColumn<DateTime> readAt = GeneratedColumn<DateTime>(
      'read_at', aliasedName, true,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _learnedMeta =
      const VerificationMeta('learned');
  late final GeneratedColumn<String> learned = GeneratedColumn<String>(
      'learned', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'\'',
      defaultValue: const CustomExpression('\'\''));
  static const VerificationMeta _learnedAtMeta =
      const VerificationMeta('learnedAt');
  late final GeneratedColumn<DateTime> learnedAt = GeneratedColumn<DateTime>(
      'learned_at', aliasedName, true,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      $customConstraints: '');
  @override
  List<GeneratedColumn> get $columns =>
      [id, bookId, position, title, content, readAt, learned, learnedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_chapters';
  @override
  VerificationContext validateIntegrity(Insertable<ReadingChapter> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('read_at')) {
      context.handle(_readAtMeta,
          readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta));
    }
    if (data.containsKey('learned')) {
      context.handle(_learnedMeta,
          learned.isAcceptableOrUnknown(data['learned']!, _learnedMeta));
    }
    if (data.containsKey('learned_at')) {
      context.handle(_learnedAtMeta,
          learnedAt.isAcceptableOrUnknown(data['learned_at']!, _learnedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {bookId, position},
      ];
  @override
  ReadingChapter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingChapter(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}book_id'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      readAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}read_at']),
      learned: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}learned'])!,
      learnedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}learned_at']),
    );
  }

  @override
  ReadingChapters createAlias(String alias) {
    return ReadingChapters(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['UNIQUE(book_id, position)'];
  @override
  bool get dontWriteConstraints => true;
}

class ReadingChapter extends DataClass implements Insertable<ReadingChapter> {
  final int id;
  final int bookId;
  final int position;
  final String title;
  final String content;
  final DateTime? readAt;
  final String learned;
  final DateTime? learnedAt;
  const ReadingChapter(
      {required this.id,
      required this.bookId,
      required this.position,
      required this.title,
      required this.content,
      this.readAt,
      required this.learned,
      this.learnedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book_id'] = Variable<int>(bookId);
    map['position'] = Variable<int>(position);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<DateTime>(readAt);
    }
    map['learned'] = Variable<String>(learned);
    if (!nullToAbsent || learnedAt != null) {
      map['learned_at'] = Variable<DateTime>(learnedAt);
    }
    return map;
  }

  ReadingChaptersCompanion toCompanion(bool nullToAbsent) {
    return ReadingChaptersCompanion(
      id: Value(id),
      bookId: Value(bookId),
      position: Value(position),
      title: Value(title),
      content: Value(content),
      readAt:
          readAt == null && nullToAbsent ? const Value.absent() : Value(readAt),
      learned: Value(learned),
      learnedAt: learnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(learnedAt),
    );
  }

  factory ReadingChapter.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingChapter(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int>(json['book_id']),
      position: serializer.fromJson<int>(json['position']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      readAt: serializer.fromJson<DateTime?>(json['read_at']),
      learned: serializer.fromJson<String>(json['learned']),
      learnedAt: serializer.fromJson<DateTime?>(json['learned_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'book_id': serializer.toJson<int>(bookId),
      'position': serializer.toJson<int>(position),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'read_at': serializer.toJson<DateTime?>(readAt),
      'learned': serializer.toJson<String>(learned),
      'learned_at': serializer.toJson<DateTime?>(learnedAt),
    };
  }

  ReadingChapter copyWith(
          {int? id,
          int? bookId,
          int? position,
          String? title,
          String? content,
          Value<DateTime?> readAt = const Value.absent(),
          String? learned,
          Value<DateTime?> learnedAt = const Value.absent()}) =>
      ReadingChapter(
        id: id ?? this.id,
        bookId: bookId ?? this.bookId,
        position: position ?? this.position,
        title: title ?? this.title,
        content: content ?? this.content,
        readAt: readAt.present ? readAt.value : this.readAt,
        learned: learned ?? this.learned,
        learnedAt: learnedAt.present ? learnedAt.value : this.learnedAt,
      );
  ReadingChapter copyWithCompanion(ReadingChaptersCompanion data) {
    return ReadingChapter(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      position: data.position.present ? data.position.value : this.position,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
      learned: data.learned.present ? data.learned.value : this.learned,
      learnedAt: data.learnedAt.present ? data.learnedAt.value : this.learnedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingChapter(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('position: $position, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('readAt: $readAt, ')
          ..write('learned: $learned, ')
          ..write('learnedAt: $learnedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, bookId, position, title, content, readAt, learned, learnedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingChapter &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.position == this.position &&
          other.title == this.title &&
          other.content == this.content &&
          other.readAt == this.readAt &&
          other.learned == this.learned &&
          other.learnedAt == this.learnedAt);
}

class ReadingChaptersCompanion extends UpdateCompanion<ReadingChapter> {
  final Value<int> id;
  final Value<int> bookId;
  final Value<int> position;
  final Value<String> title;
  final Value<String> content;
  final Value<DateTime?> readAt;
  final Value<String> learned;
  final Value<DateTime?> learnedAt;
  const ReadingChaptersCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.position = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.readAt = const Value.absent(),
    this.learned = const Value.absent(),
    this.learnedAt = const Value.absent(),
  });
  ReadingChaptersCompanion.insert({
    this.id = const Value.absent(),
    required int bookId,
    required int position,
    required String title,
    required String content,
    this.readAt = const Value.absent(),
    this.learned = const Value.absent(),
    this.learnedAt = const Value.absent(),
  })  : bookId = Value(bookId),
        position = Value(position),
        title = Value(title),
        content = Value(content);
  static Insertable<ReadingChapter> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<int>? position,
    Expression<String>? title,
    Expression<String>? content,
    Expression<DateTime>? readAt,
    Expression<String>? learned,
    Expression<DateTime>? learnedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (position != null) 'position': position,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (readAt != null) 'read_at': readAt,
      if (learned != null) 'learned': learned,
      if (learnedAt != null) 'learned_at': learnedAt,
    });
  }

  ReadingChaptersCompanion copyWith(
      {Value<int>? id,
      Value<int>? bookId,
      Value<int>? position,
      Value<String>? title,
      Value<String>? content,
      Value<DateTime?>? readAt,
      Value<String>? learned,
      Value<DateTime?>? learnedAt}) {
    return ReadingChaptersCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      position: position ?? this.position,
      title: title ?? this.title,
      content: content ?? this.content,
      readAt: readAt ?? this.readAt,
      learned: learned ?? this.learned,
      learnedAt: learnedAt ?? this.learnedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<DateTime>(readAt.value);
    }
    if (learned.present) {
      map['learned'] = Variable<String>(learned.value);
    }
    if (learnedAt.present) {
      map['learned_at'] = Variable<DateTime>(learnedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingChaptersCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('position: $position, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('readAt: $readAt, ')
          ..write('learned: $learned, ')
          ..write('learnedAt: $learnedAt')
          ..write(')'))
        .toString();
  }
}

class DictionaryEntries extends Table
    with TableInfo<DictionaryEntries, DictionaryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DictionaryEntries(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY');
  static const VerificationMeta _spanishWordMeta =
      const VerificationMeta('spanishWord');
  late final GeneratedColumn<String> spanishWord = GeneratedColumn<String>(
      'spanish_word', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _spanishWordSearchMeta =
      const VerificationMeta('spanishWordSearch');
  late final GeneratedColumn<String> spanishWordSearch =
      GeneratedColumn<String>('spanish_word_search', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: true,
          $customConstraints: 'NOT NULL COLLATE NOCASE');
  static const VerificationMeta _originalWordMeta =
      const VerificationMeta('originalWord');
  late final GeneratedColumn<String> originalWord = GeneratedColumn<String>(
      'original_word', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  late final GeneratedColumnWithTypeConverter<OriginalLanguage, String>
      language = GeneratedColumn<String>('language', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<OriginalLanguage>(
              DictionaryEntries.$converterlanguage);
  static const VerificationMeta _transliterationMeta =
      const VerificationMeta('transliteration');
  late final GeneratedColumn<String> transliteration = GeneratedColumn<String>(
      'transliteration', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _pronunciationMeta =
      const VerificationMeta('pronunciation');
  late final GeneratedColumn<String> pronunciation = GeneratedColumn<String>(
      'pronunciation', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _strongNumberMeta =
      const VerificationMeta('strongNumber');
  late final GeneratedColumn<String> strongNumber = GeneratedColumn<String>(
      'strong_number', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _meaningMeta =
      const VerificationMeta('meaning');
  late final GeneratedColumn<String> meaning = GeneratedColumn<String>(
      'meaning', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _definitionMeta =
      const VerificationMeta('definition');
  late final GeneratedColumn<String> definition = GeneratedColumn<String>(
      'definition', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  @override
  List<GeneratedColumn> get $columns => [
        id,
        spanishWord,
        spanishWordSearch,
        originalWord,
        language,
        transliteration,
        pronunciation,
        strongNumber,
        meaning,
        definition
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dictionary_entries';
  @override
  VerificationContext validateIntegrity(Insertable<DictionaryEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('spanish_word')) {
      context.handle(
          _spanishWordMeta,
          spanishWord.isAcceptableOrUnknown(
              data['spanish_word']!, _spanishWordMeta));
    } else if (isInserting) {
      context.missing(_spanishWordMeta);
    }
    if (data.containsKey('spanish_word_search')) {
      context.handle(
          _spanishWordSearchMeta,
          spanishWordSearch.isAcceptableOrUnknown(
              data['spanish_word_search']!, _spanishWordSearchMeta));
    } else if (isInserting) {
      context.missing(_spanishWordSearchMeta);
    }
    if (data.containsKey('original_word')) {
      context.handle(
          _originalWordMeta,
          originalWord.isAcceptableOrUnknown(
              data['original_word']!, _originalWordMeta));
    } else if (isInserting) {
      context.missing(_originalWordMeta);
    }
    if (data.containsKey('transliteration')) {
      context.handle(
          _transliterationMeta,
          transliteration.isAcceptableOrUnknown(
              data['transliteration']!, _transliterationMeta));
    }
    if (data.containsKey('pronunciation')) {
      context.handle(
          _pronunciationMeta,
          pronunciation.isAcceptableOrUnknown(
              data['pronunciation']!, _pronunciationMeta));
    }
    if (data.containsKey('strong_number')) {
      context.handle(
          _strongNumberMeta,
          strongNumber.isAcceptableOrUnknown(
              data['strong_number']!, _strongNumberMeta));
    }
    if (data.containsKey('meaning')) {
      context.handle(_meaningMeta,
          meaning.isAcceptableOrUnknown(data['meaning']!, _meaningMeta));
    } else if (isInserting) {
      context.missing(_meaningMeta);
    }
    if (data.containsKey('definition')) {
      context.handle(
          _definitionMeta,
          definition.isAcceptableOrUnknown(
              data['definition']!, _definitionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DictionaryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DictionaryEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      spanishWord: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}spanish_word'])!,
      spanishWordSearch: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}spanish_word_search'])!,
      originalWord: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}original_word'])!,
      language: DictionaryEntries.$converterlanguage.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}language'])!),
      transliteration: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}transliteration']),
      pronunciation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pronunciation']),
      strongNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}strong_number']),
      meaning: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}meaning'])!,
      definition: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}definition']),
    );
  }

  @override
  DictionaryEntries createAlias(String alias) {
    return DictionaryEntries(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OriginalLanguage, String, String>
      $converterlanguage =
      const EnumNameConverter<OriginalLanguage>(OriginalLanguage.values);
  @override
  bool get dontWriteConstraints => true;
}

class DictionaryEntry extends DataClass implements Insertable<DictionaryEntry> {
  final int id;
  final String spanishWord;

  /// Versión normalizada (minúsculas, sin tildes) SOLO para buscar.
  /// COLLATE NOCASE permite que LIKE 'abc%' use el índice.
  final String spanishWordSearch;
  final String originalWord;
  final OriginalLanguage language;
  final String? transliteration;
  final String? pronunciation;
  final String? strongNumber;

  /// Ej.: 'H430' (hebreo/arameo), 'G25' (griego)
  final String meaning;

  /// Significado original, breve
  final String? definition;
  const DictionaryEntry(
      {required this.id,
      required this.spanishWord,
      required this.spanishWordSearch,
      required this.originalWord,
      required this.language,
      this.transliteration,
      this.pronunciation,
      this.strongNumber,
      required this.meaning,
      this.definition});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['spanish_word'] = Variable<String>(spanishWord);
    map['spanish_word_search'] = Variable<String>(spanishWordSearch);
    map['original_word'] = Variable<String>(originalWord);
    {
      map['language'] = Variable<String>(
          DictionaryEntries.$converterlanguage.toSql(language));
    }
    if (!nullToAbsent || transliteration != null) {
      map['transliteration'] = Variable<String>(transliteration);
    }
    if (!nullToAbsent || pronunciation != null) {
      map['pronunciation'] = Variable<String>(pronunciation);
    }
    if (!nullToAbsent || strongNumber != null) {
      map['strong_number'] = Variable<String>(strongNumber);
    }
    map['meaning'] = Variable<String>(meaning);
    if (!nullToAbsent || definition != null) {
      map['definition'] = Variable<String>(definition);
    }
    return map;
  }

  DictionaryEntriesCompanion toCompanion(bool nullToAbsent) {
    return DictionaryEntriesCompanion(
      id: Value(id),
      spanishWord: Value(spanishWord),
      spanishWordSearch: Value(spanishWordSearch),
      originalWord: Value(originalWord),
      language: Value(language),
      transliteration: transliteration == null && nullToAbsent
          ? const Value.absent()
          : Value(transliteration),
      pronunciation: pronunciation == null && nullToAbsent
          ? const Value.absent()
          : Value(pronunciation),
      strongNumber: strongNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(strongNumber),
      meaning: Value(meaning),
      definition: definition == null && nullToAbsent
          ? const Value.absent()
          : Value(definition),
    );
  }

  factory DictionaryEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DictionaryEntry(
      id: serializer.fromJson<int>(json['id']),
      spanishWord: serializer.fromJson<String>(json['spanish_word']),
      spanishWordSearch:
          serializer.fromJson<String>(json['spanish_word_search']),
      originalWord: serializer.fromJson<String>(json['original_word']),
      language: DictionaryEntries.$converterlanguage
          .fromJson(serializer.fromJson<String>(json['language'])),
      transliteration: serializer.fromJson<String?>(json['transliteration']),
      pronunciation: serializer.fromJson<String?>(json['pronunciation']),
      strongNumber: serializer.fromJson<String?>(json['strong_number']),
      meaning: serializer.fromJson<String>(json['meaning']),
      definition: serializer.fromJson<String?>(json['definition']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'spanish_word': serializer.toJson<String>(spanishWord),
      'spanish_word_search': serializer.toJson<String>(spanishWordSearch),
      'original_word': serializer.toJson<String>(originalWord),
      'language': serializer.toJson<String>(
          DictionaryEntries.$converterlanguage.toJson(language)),
      'transliteration': serializer.toJson<String?>(transliteration),
      'pronunciation': serializer.toJson<String?>(pronunciation),
      'strong_number': serializer.toJson<String?>(strongNumber),
      'meaning': serializer.toJson<String>(meaning),
      'definition': serializer.toJson<String?>(definition),
    };
  }

  DictionaryEntry copyWith(
          {int? id,
          String? spanishWord,
          String? spanishWordSearch,
          String? originalWord,
          OriginalLanguage? language,
          Value<String?> transliteration = const Value.absent(),
          Value<String?> pronunciation = const Value.absent(),
          Value<String?> strongNumber = const Value.absent(),
          String? meaning,
          Value<String?> definition = const Value.absent()}) =>
      DictionaryEntry(
        id: id ?? this.id,
        spanishWord: spanishWord ?? this.spanishWord,
        spanishWordSearch: spanishWordSearch ?? this.spanishWordSearch,
        originalWord: originalWord ?? this.originalWord,
        language: language ?? this.language,
        transliteration: transliteration.present
            ? transliteration.value
            : this.transliteration,
        pronunciation:
            pronunciation.present ? pronunciation.value : this.pronunciation,
        strongNumber:
            strongNumber.present ? strongNumber.value : this.strongNumber,
        meaning: meaning ?? this.meaning,
        definition: definition.present ? definition.value : this.definition,
      );
  DictionaryEntry copyWithCompanion(DictionaryEntriesCompanion data) {
    return DictionaryEntry(
      id: data.id.present ? data.id.value : this.id,
      spanishWord:
          data.spanishWord.present ? data.spanishWord.value : this.spanishWord,
      spanishWordSearch: data.spanishWordSearch.present
          ? data.spanishWordSearch.value
          : this.spanishWordSearch,
      originalWord: data.originalWord.present
          ? data.originalWord.value
          : this.originalWord,
      language: data.language.present ? data.language.value : this.language,
      transliteration: data.transliteration.present
          ? data.transliteration.value
          : this.transliteration,
      pronunciation: data.pronunciation.present
          ? data.pronunciation.value
          : this.pronunciation,
      strongNumber: data.strongNumber.present
          ? data.strongNumber.value
          : this.strongNumber,
      meaning: data.meaning.present ? data.meaning.value : this.meaning,
      definition:
          data.definition.present ? data.definition.value : this.definition,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DictionaryEntry(')
          ..write('id: $id, ')
          ..write('spanishWord: $spanishWord, ')
          ..write('spanishWordSearch: $spanishWordSearch, ')
          ..write('originalWord: $originalWord, ')
          ..write('language: $language, ')
          ..write('transliteration: $transliteration, ')
          ..write('pronunciation: $pronunciation, ')
          ..write('strongNumber: $strongNumber, ')
          ..write('meaning: $meaning, ')
          ..write('definition: $definition')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      spanishWord,
      spanishWordSearch,
      originalWord,
      language,
      transliteration,
      pronunciation,
      strongNumber,
      meaning,
      definition);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DictionaryEntry &&
          other.id == this.id &&
          other.spanishWord == this.spanishWord &&
          other.spanishWordSearch == this.spanishWordSearch &&
          other.originalWord == this.originalWord &&
          other.language == this.language &&
          other.transliteration == this.transliteration &&
          other.pronunciation == this.pronunciation &&
          other.strongNumber == this.strongNumber &&
          other.meaning == this.meaning &&
          other.definition == this.definition);
}

class DictionaryEntriesCompanion extends UpdateCompanion<DictionaryEntry> {
  final Value<int> id;
  final Value<String> spanishWord;
  final Value<String> spanishWordSearch;
  final Value<String> originalWord;
  final Value<OriginalLanguage> language;
  final Value<String?> transliteration;
  final Value<String?> pronunciation;
  final Value<String?> strongNumber;
  final Value<String> meaning;
  final Value<String?> definition;
  const DictionaryEntriesCompanion({
    this.id = const Value.absent(),
    this.spanishWord = const Value.absent(),
    this.spanishWordSearch = const Value.absent(),
    this.originalWord = const Value.absent(),
    this.language = const Value.absent(),
    this.transliteration = const Value.absent(),
    this.pronunciation = const Value.absent(),
    this.strongNumber = const Value.absent(),
    this.meaning = const Value.absent(),
    this.definition = const Value.absent(),
  });
  DictionaryEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String spanishWord,
    required String spanishWordSearch,
    required String originalWord,
    required OriginalLanguage language,
    this.transliteration = const Value.absent(),
    this.pronunciation = const Value.absent(),
    this.strongNumber = const Value.absent(),
    required String meaning,
    this.definition = const Value.absent(),
  })  : spanishWord = Value(spanishWord),
        spanishWordSearch = Value(spanishWordSearch),
        originalWord = Value(originalWord),
        language = Value(language),
        meaning = Value(meaning);
  static Insertable<DictionaryEntry> custom({
    Expression<int>? id,
    Expression<String>? spanishWord,
    Expression<String>? spanishWordSearch,
    Expression<String>? originalWord,
    Expression<String>? language,
    Expression<String>? transliteration,
    Expression<String>? pronunciation,
    Expression<String>? strongNumber,
    Expression<String>? meaning,
    Expression<String>? definition,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (spanishWord != null) 'spanish_word': spanishWord,
      if (spanishWordSearch != null) 'spanish_word_search': spanishWordSearch,
      if (originalWord != null) 'original_word': originalWord,
      if (language != null) 'language': language,
      if (transliteration != null) 'transliteration': transliteration,
      if (pronunciation != null) 'pronunciation': pronunciation,
      if (strongNumber != null) 'strong_number': strongNumber,
      if (meaning != null) 'meaning': meaning,
      if (definition != null) 'definition': definition,
    });
  }

  DictionaryEntriesCompanion copyWith(
      {Value<int>? id,
      Value<String>? spanishWord,
      Value<String>? spanishWordSearch,
      Value<String>? originalWord,
      Value<OriginalLanguage>? language,
      Value<String?>? transliteration,
      Value<String?>? pronunciation,
      Value<String?>? strongNumber,
      Value<String>? meaning,
      Value<String?>? definition}) {
    return DictionaryEntriesCompanion(
      id: id ?? this.id,
      spanishWord: spanishWord ?? this.spanishWord,
      spanishWordSearch: spanishWordSearch ?? this.spanishWordSearch,
      originalWord: originalWord ?? this.originalWord,
      language: language ?? this.language,
      transliteration: transliteration ?? this.transliteration,
      pronunciation: pronunciation ?? this.pronunciation,
      strongNumber: strongNumber ?? this.strongNumber,
      meaning: meaning ?? this.meaning,
      definition: definition ?? this.definition,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (spanishWord.present) {
      map['spanish_word'] = Variable<String>(spanishWord.value);
    }
    if (spanishWordSearch.present) {
      map['spanish_word_search'] = Variable<String>(spanishWordSearch.value);
    }
    if (originalWord.present) {
      map['original_word'] = Variable<String>(originalWord.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(
          DictionaryEntries.$converterlanguage.toSql(language.value));
    }
    if (transliteration.present) {
      map['transliteration'] = Variable<String>(transliteration.value);
    }
    if (pronunciation.present) {
      map['pronunciation'] = Variable<String>(pronunciation.value);
    }
    if (strongNumber.present) {
      map['strong_number'] = Variable<String>(strongNumber.value);
    }
    if (meaning.present) {
      map['meaning'] = Variable<String>(meaning.value);
    }
    if (definition.present) {
      map['definition'] = Variable<String>(definition.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DictionaryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('spanishWord: $spanishWord, ')
          ..write('spanishWordSearch: $spanishWordSearch, ')
          ..write('originalWord: $originalWord, ')
          ..write('language: $language, ')
          ..write('transliteration: $transliteration, ')
          ..write('pronunciation: $pronunciation, ')
          ..write('strongNumber: $strongNumber, ')
          ..write('meaning: $meaning, ')
          ..write('definition: $definition')
          ..write(')'))
        .toString();
  }
}

class DictionaryVerseLinks extends Table
    with TableInfo<DictionaryVerseLinks, DictionaryVerseLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DictionaryVerseLinks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entryIdMeta =
      const VerificationMeta('entryId');
  late final GeneratedColumn<int> entryId = GeneratedColumn<int>(
      'entry_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL REFERENCES dictionary_entries(id)ON DELETE CASCADE');
  static const VerificationMeta _verseIdMeta =
      const VerificationMeta('verseId');
  late final GeneratedColumn<int> verseId = GeneratedColumn<int>(
      'verse_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL REFERENCES verses(id)');
  @override
  List<GeneratedColumn> get $columns => [entryId, verseId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dictionary_verse_links';
  @override
  VerificationContext validateIntegrity(
      Insertable<DictionaryVerseLink> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entry_id')) {
      context.handle(_entryIdMeta,
          entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta));
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('verse_id')) {
      context.handle(_verseIdMeta,
          verseId.isAcceptableOrUnknown(data['verse_id']!, _verseIdMeta));
    } else if (isInserting) {
      context.missing(_verseIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryId, verseId};
  @override
  DictionaryVerseLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DictionaryVerseLink(
      entryId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}entry_id'])!,
      verseId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}verse_id'])!,
    );
  }

  @override
  DictionaryVerseLinks createAlias(String alias) {
    return DictionaryVerseLinks(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints =>
      const ['PRIMARY KEY(entry_id, verse_id)'];
  @override
  bool get dontWriteConstraints => true;
}

class DictionaryVerseLink extends DataClass
    implements Insertable<DictionaryVerseLink> {
  final int entryId;
  final int verseId;
  const DictionaryVerseLink({required this.entryId, required this.verseId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<int>(entryId);
    map['verse_id'] = Variable<int>(verseId);
    return map;
  }

  DictionaryVerseLinksCompanion toCompanion(bool nullToAbsent) {
    return DictionaryVerseLinksCompanion(
      entryId: Value(entryId),
      verseId: Value(verseId),
    );
  }

  factory DictionaryVerseLink.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DictionaryVerseLink(
      entryId: serializer.fromJson<int>(json['entry_id']),
      verseId: serializer.fromJson<int>(json['verse_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entry_id': serializer.toJson<int>(entryId),
      'verse_id': serializer.toJson<int>(verseId),
    };
  }

  DictionaryVerseLink copyWith({int? entryId, int? verseId}) =>
      DictionaryVerseLink(
        entryId: entryId ?? this.entryId,
        verseId: verseId ?? this.verseId,
      );
  DictionaryVerseLink copyWithCompanion(DictionaryVerseLinksCompanion data) {
    return DictionaryVerseLink(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      verseId: data.verseId.present ? data.verseId.value : this.verseId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DictionaryVerseLink(')
          ..write('entryId: $entryId, ')
          ..write('verseId: $verseId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entryId, verseId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DictionaryVerseLink &&
          other.entryId == this.entryId &&
          other.verseId == this.verseId);
}

class DictionaryVerseLinksCompanion
    extends UpdateCompanion<DictionaryVerseLink> {
  final Value<int> entryId;
  final Value<int> verseId;
  final Value<int> rowid;
  const DictionaryVerseLinksCompanion({
    this.entryId = const Value.absent(),
    this.verseId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DictionaryVerseLinksCompanion.insert({
    required int entryId,
    required int verseId,
    this.rowid = const Value.absent(),
  })  : entryId = Value(entryId),
        verseId = Value(verseId);
  static Insertable<DictionaryVerseLink> custom({
    Expression<int>? entryId,
    Expression<int>? verseId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (verseId != null) 'verse_id': verseId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DictionaryVerseLinksCompanion copyWith(
      {Value<int>? entryId, Value<int>? verseId, Value<int>? rowid}) {
    return DictionaryVerseLinksCompanion(
      entryId: entryId ?? this.entryId,
      verseId: verseId ?? this.verseId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<int>(entryId.value);
    }
    if (verseId.present) {
      map['verse_id'] = Variable<int>(verseId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DictionaryVerseLinksCompanion(')
          ..write('entryId: $entryId, ')
          ..write('verseId: $verseId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CommentaryBookIntros extends Table
    with TableInfo<CommentaryBookIntros, CommentaryBookIntro> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CommentaryBookIntros(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
      'book_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY REFERENCES books(id)');
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns => [bookId, content];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'commentary_book_intros';
  @override
  VerificationContext validateIntegrity(
      Insertable<CommentaryBookIntro> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId};
  @override
  CommentaryBookIntro map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommentaryBookIntro(
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}book_id'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
    );
  }

  @override
  CommentaryBookIntros createAlias(String alias) {
    return CommentaryBookIntros(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class CommentaryBookIntro extends DataClass
    implements Insertable<CommentaryBookIntro> {
  final int bookId;
  final String content;
  const CommentaryBookIntro({required this.bookId, required this.content});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<int>(bookId);
    map['content'] = Variable<String>(content);
    return map;
  }

  CommentaryBookIntrosCompanion toCompanion(bool nullToAbsent) {
    return CommentaryBookIntrosCompanion(
      bookId: Value(bookId),
      content: Value(content),
    );
  }

  factory CommentaryBookIntro.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommentaryBookIntro(
      bookId: serializer.fromJson<int>(json['book_id']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<int>(bookId),
      'content': serializer.toJson<String>(content),
    };
  }

  CommentaryBookIntro copyWith({int? bookId, String? content}) =>
      CommentaryBookIntro(
        bookId: bookId ?? this.bookId,
        content: content ?? this.content,
      );
  CommentaryBookIntro copyWithCompanion(CommentaryBookIntrosCompanion data) {
    return CommentaryBookIntro(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommentaryBookIntro(')
          ..write('bookId: $bookId, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bookId, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommentaryBookIntro &&
          other.bookId == this.bookId &&
          other.content == this.content);
}

class CommentaryBookIntrosCompanion
    extends UpdateCompanion<CommentaryBookIntro> {
  final Value<int> bookId;
  final Value<String> content;
  const CommentaryBookIntrosCompanion({
    this.bookId = const Value.absent(),
    this.content = const Value.absent(),
  });
  CommentaryBookIntrosCompanion.insert({
    this.bookId = const Value.absent(),
    required String content,
  }) : content = Value(content);
  static Insertable<CommentaryBookIntro> custom({
    Expression<int>? bookId,
    Expression<String>? content,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (content != null) 'content': content,
    });
  }

  CommentaryBookIntrosCompanion copyWith(
      {Value<int>? bookId, Value<String>? content}) {
    return CommentaryBookIntrosCompanion(
      bookId: bookId ?? this.bookId,
      content: content ?? this.content,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommentaryBookIntrosCompanion(')
          ..write('bookId: $bookId, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }
}

class CommentaryChapters extends Table
    with TableInfo<CommentaryChapters, CommentaryChapter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CommentaryChapters(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
      'book_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL REFERENCES books(id)');
  static const VerificationMeta _chapterMeta =
      const VerificationMeta('chapter');
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
      'chapter', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _outlineMeta =
      const VerificationMeta('outline');
  late final GeneratedColumn<String> outline = GeneratedColumn<String>(
      'outline', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns => [bookId, chapter, outline];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'commentary_chapters';
  @override
  VerificationContext validateIntegrity(Insertable<CommentaryChapter> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(_chapterMeta,
          chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta));
    } else if (isInserting) {
      context.missing(_chapterMeta);
    }
    if (data.containsKey('outline')) {
      context.handle(_outlineMeta,
          outline.isAcceptableOrUnknown(data['outline']!, _outlineMeta));
    } else if (isInserting) {
      context.missing(_outlineMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, chapter};
  @override
  CommentaryChapter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommentaryChapter(
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}book_id'])!,
      chapter: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter'])!,
      outline: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}outline'])!,
    );
  }

  @override
  CommentaryChapters createAlias(String alias) {
    return CommentaryChapters(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['PRIMARY KEY(book_id, chapter)'];
  @override
  bool get dontWriteConstraints => true;
}

class CommentaryChapter extends DataClass
    implements Insertable<CommentaryChapter> {
  final int bookId;
  final int chapter;
  final String outline;
  const CommentaryChapter(
      {required this.bookId, required this.chapter, required this.outline});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<int>(bookId);
    map['chapter'] = Variable<int>(chapter);
    map['outline'] = Variable<String>(outline);
    return map;
  }

  CommentaryChaptersCompanion toCompanion(bool nullToAbsent) {
    return CommentaryChaptersCompanion(
      bookId: Value(bookId),
      chapter: Value(chapter),
      outline: Value(outline),
    );
  }

  factory CommentaryChapter.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommentaryChapter(
      bookId: serializer.fromJson<int>(json['book_id']),
      chapter: serializer.fromJson<int>(json['chapter']),
      outline: serializer.fromJson<String>(json['outline']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<int>(bookId),
      'chapter': serializer.toJson<int>(chapter),
      'outline': serializer.toJson<String>(outline),
    };
  }

  CommentaryChapter copyWith({int? bookId, int? chapter, String? outline}) =>
      CommentaryChapter(
        bookId: bookId ?? this.bookId,
        chapter: chapter ?? this.chapter,
        outline: outline ?? this.outline,
      );
  CommentaryChapter copyWithCompanion(CommentaryChaptersCompanion data) {
    return CommentaryChapter(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      outline: data.outline.present ? data.outline.value : this.outline,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommentaryChapter(')
          ..write('bookId: $bookId, ')
          ..write('chapter: $chapter, ')
          ..write('outline: $outline')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bookId, chapter, outline);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommentaryChapter &&
          other.bookId == this.bookId &&
          other.chapter == this.chapter &&
          other.outline == this.outline);
}

class CommentaryChaptersCompanion extends UpdateCompanion<CommentaryChapter> {
  final Value<int> bookId;
  final Value<int> chapter;
  final Value<String> outline;
  final Value<int> rowid;
  const CommentaryChaptersCompanion({
    this.bookId = const Value.absent(),
    this.chapter = const Value.absent(),
    this.outline = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommentaryChaptersCompanion.insert({
    required int bookId,
    required int chapter,
    required String outline,
    this.rowid = const Value.absent(),
  })  : bookId = Value(bookId),
        chapter = Value(chapter),
        outline = Value(outline);
  static Insertable<CommentaryChapter> custom({
    Expression<int>? bookId,
    Expression<int>? chapter,
    Expression<String>? outline,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (chapter != null) 'chapter': chapter,
      if (outline != null) 'outline': outline,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommentaryChaptersCompanion copyWith(
      {Value<int>? bookId,
      Value<int>? chapter,
      Value<String>? outline,
      Value<int>? rowid}) {
    return CommentaryChaptersCompanion(
      bookId: bookId ?? this.bookId,
      chapter: chapter ?? this.chapter,
      outline: outline ?? this.outline,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (outline.present) {
      map['outline'] = Variable<String>(outline.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommentaryChaptersCompanion(')
          ..write('bookId: $bookId, ')
          ..write('chapter: $chapter, ')
          ..write('outline: $outline, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CommentarySections extends Table
    with TableInfo<CommentarySections, CommentarySection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CommentarySections(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY');
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
      'book_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL REFERENCES books(id)');
  static const VerificationMeta _chapterMeta =
      const VerificationMeta('chapter');
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
      'chapter', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _verseStartMeta =
      const VerificationMeta('verseStart');
  late final GeneratedColumn<int> verseStart = GeneratedColumn<int>(
      'verse_start', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _verseEndMeta =
      const VerificationMeta('verseEnd');
  late final GeneratedColumn<int> verseEnd = GeneratedColumn<int>(
      'verse_end', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns =>
      [id, bookId, chapter, verseStart, verseEnd, content];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'commentary_sections';
  @override
  VerificationContext validateIntegrity(Insertable<CommentarySection> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(_chapterMeta,
          chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta));
    } else if (isInserting) {
      context.missing(_chapterMeta);
    }
    if (data.containsKey('verse_start')) {
      context.handle(
          _verseStartMeta,
          verseStart.isAcceptableOrUnknown(
              data['verse_start']!, _verseStartMeta));
    } else if (isInserting) {
      context.missing(_verseStartMeta);
    }
    if (data.containsKey('verse_end')) {
      context.handle(_verseEndMeta,
          verseEnd.isAcceptableOrUnknown(data['verse_end']!, _verseEndMeta));
    } else if (isInserting) {
      context.missing(_verseEndMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CommentarySection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommentarySection(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}book_id'])!,
      chapter: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter'])!,
      verseStart: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}verse_start'])!,
      verseEnd: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}verse_end'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
    );
  }

  @override
  CommentarySections createAlias(String alias) {
    return CommentarySections(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class CommentarySection extends DataClass
    implements Insertable<CommentarySection> {
  final int id;
  final int bookId;
  final int chapter;
  final int verseStart;
  final int verseEnd;
  final String content;
  const CommentarySection(
      {required this.id,
      required this.bookId,
      required this.chapter,
      required this.verseStart,
      required this.verseEnd,
      required this.content});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book_id'] = Variable<int>(bookId);
    map['chapter'] = Variable<int>(chapter);
    map['verse_start'] = Variable<int>(verseStart);
    map['verse_end'] = Variable<int>(verseEnd);
    map['content'] = Variable<String>(content);
    return map;
  }

  CommentarySectionsCompanion toCompanion(bool nullToAbsent) {
    return CommentarySectionsCompanion(
      id: Value(id),
      bookId: Value(bookId),
      chapter: Value(chapter),
      verseStart: Value(verseStart),
      verseEnd: Value(verseEnd),
      content: Value(content),
    );
  }

  factory CommentarySection.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommentarySection(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int>(json['book_id']),
      chapter: serializer.fromJson<int>(json['chapter']),
      verseStart: serializer.fromJson<int>(json['verse_start']),
      verseEnd: serializer.fromJson<int>(json['verse_end']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'book_id': serializer.toJson<int>(bookId),
      'chapter': serializer.toJson<int>(chapter),
      'verse_start': serializer.toJson<int>(verseStart),
      'verse_end': serializer.toJson<int>(verseEnd),
      'content': serializer.toJson<String>(content),
    };
  }

  CommentarySection copyWith(
          {int? id,
          int? bookId,
          int? chapter,
          int? verseStart,
          int? verseEnd,
          String? content}) =>
      CommentarySection(
        id: id ?? this.id,
        bookId: bookId ?? this.bookId,
        chapter: chapter ?? this.chapter,
        verseStart: verseStart ?? this.verseStart,
        verseEnd: verseEnd ?? this.verseEnd,
        content: content ?? this.content,
      );
  CommentarySection copyWithCompanion(CommentarySectionsCompanion data) {
    return CommentarySection(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      verseStart:
          data.verseStart.present ? data.verseStart.value : this.verseStart,
      verseEnd: data.verseEnd.present ? data.verseEnd.value : this.verseEnd,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommentarySection(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('chapter: $chapter, ')
          ..write('verseStart: $verseStart, ')
          ..write('verseEnd: $verseEnd, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, bookId, chapter, verseStart, verseEnd, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommentarySection &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.chapter == this.chapter &&
          other.verseStart == this.verseStart &&
          other.verseEnd == this.verseEnd &&
          other.content == this.content);
}

class CommentarySectionsCompanion extends UpdateCompanion<CommentarySection> {
  final Value<int> id;
  final Value<int> bookId;
  final Value<int> chapter;
  final Value<int> verseStart;
  final Value<int> verseEnd;
  final Value<String> content;
  const CommentarySectionsCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.chapter = const Value.absent(),
    this.verseStart = const Value.absent(),
    this.verseEnd = const Value.absent(),
    this.content = const Value.absent(),
  });
  CommentarySectionsCompanion.insert({
    this.id = const Value.absent(),
    required int bookId,
    required int chapter,
    required int verseStart,
    required int verseEnd,
    required String content,
  })  : bookId = Value(bookId),
        chapter = Value(chapter),
        verseStart = Value(verseStart),
        verseEnd = Value(verseEnd),
        content = Value(content);
  static Insertable<CommentarySection> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<int>? chapter,
    Expression<int>? verseStart,
    Expression<int>? verseEnd,
    Expression<String>? content,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (chapter != null) 'chapter': chapter,
      if (verseStart != null) 'verse_start': verseStart,
      if (verseEnd != null) 'verse_end': verseEnd,
      if (content != null) 'content': content,
    });
  }

  CommentarySectionsCompanion copyWith(
      {Value<int>? id,
      Value<int>? bookId,
      Value<int>? chapter,
      Value<int>? verseStart,
      Value<int>? verseEnd,
      Value<String>? content}) {
    return CommentarySectionsCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      chapter: chapter ?? this.chapter,
      verseStart: verseStart ?? this.verseStart,
      verseEnd: verseEnd ?? this.verseEnd,
      content: content ?? this.content,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (verseStart.present) {
      map['verse_start'] = Variable<int>(verseStart.value);
    }
    if (verseEnd.present) {
      map['verse_end'] = Variable<int>(verseEnd.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommentarySectionsCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('chapter: $chapter, ')
          ..write('verseStart: $verseStart, ')
          ..write('verseEnd: $verseEnd, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }
}

class AppMeta extends Table with TableInfo<AppMeta, AppMetaEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AppMeta(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL PRIMARY KEY');
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_meta';
  @override
  VerificationContext validateIntegrity(Insertable<AppMetaEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppMetaEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetaEntry(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  AppMeta createAlias(String alias) {
    return AppMeta(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class AppMetaEntry extends DataClass implements Insertable<AppMetaEntry> {
  final String key;
  final String value;
  const AppMetaEntry({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppMetaCompanion toCompanion(bool nullToAbsent) {
    return AppMetaCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory AppMetaEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetaEntry(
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

  AppMetaEntry copyWith({String? key, String? value}) => AppMetaEntry(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  AppMetaEntry copyWithCompanion(AppMetaCompanion data) {
    return AppMetaEntry(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaEntry(')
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
      (other is AppMetaEntry &&
          other.key == this.key &&
          other.value == this.value);
}

class AppMetaCompanion extends UpdateCompanion<AppMetaEntry> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<AppMetaEntry> custom({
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

  AppMetaCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return AppMetaCompanion(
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
    return (StringBuffer('AppMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final Books books = Books(this);
  late final Sections sections = Sections(this);
  late final Trigger trgSectionsProtectBooks = Trigger(
      'CREATE TRIGGER trg_sections_protect_books BEFORE DELETE ON sections WHEN OLD.type = \'book\' BEGIN SELECT RAISE (ABORT, \'Las secciones de libros no se pueden eliminar\');END',
      'trg_sections_protect_books');
  late final Notes notes = Notes(this);
  late final Index idxNotesSectionCreated = Index('idx_notes_section_created',
      'CREATE INDEX idx_notes_section_created ON notes (section_id, created_at)');
  late final Index idxNotesSectionUpdated = Index('idx_notes_section_updated',
      'CREATE INDEX idx_notes_section_updated ON notes (section_id, updated_at)');
  late final NoteReferences noteReferences = NoteReferences(this);
  late final Index idxNoteRefsNote = Index('idx_note_refs_note',
      'CREATE INDEX idx_note_refs_note ON note_references (note_id)');
  late final Index idxNoteRefsLocation = Index('idx_note_refs_location',
      'CREATE INDEX idx_note_refs_location ON note_references (book_id, chapter, verse_start)');
  late final Verses verses = Verses(this);
  late final Highlights highlights = Highlights(this);
  late final Index idxHighlightsColor = Index('idx_highlights_color',
      'CREATE INDEX idx_highlights_color ON highlights (color, created_at)');
  late final Favorites favorites = Favorites(this);
  late final Index idxFavoritesCreated = Index('idx_favorites_created',
      'CREATE INDEX idx_favorites_created ON favorites (created_at)');
  late final PrayerRequests prayerRequests = PrayerRequests(this);
  late final Index idxPrayersStatus = Index('idx_prayers_status',
      'CREATE INDEX idx_prayers_status ON prayer_requests (status, created_at)');
  late final PrayerReferences prayerReferences = PrayerReferences(this);
  late final Index idxPrayerRefsPrayer = Index('idx_prayer_refs_prayer',
      'CREATE INDEX idx_prayer_refs_prayer ON prayer_references (prayer_id)');
  late final Index idxPrayerRefsLocation = Index('idx_prayer_refs_location',
      'CREATE INDEX idx_prayer_refs_location ON prayer_references (book_id, chapter, verse_start)');
  late final Fasts fasts = Fasts(this);
  late final Index idxFastsStart = Index('idx_fasts_start',
      'CREATE INDEX IF NOT EXISTS idx_fasts_start ON fasts (start_date)');
  late final Commitments commitments = Commitments(this);
  late final Index idxCommitmentsStart = Index('idx_commitments_start',
      'CREATE INDEX IF NOT EXISTS idx_commitments_start ON commitments (starts_at)');
  late final Learnings learnings = Learnings(this);
  late final ReadingBooks readingBooks = ReadingBooks(this);
  late final ReadingChapters readingChapters = ReadingChapters(this);
  late final Index idxReadingChaptersRead = Index('idx_reading_chapters_read',
      'CREATE INDEX IF NOT EXISTS idx_reading_chapters_read ON reading_chapters (book_id, read_at)');
  late final Index idxVersesLocation = Index('idx_verses_location',
      'CREATE UNIQUE INDEX idx_verses_location ON verses (book_id, chapter, verse)');
  late final DictionaryEntries dictionaryEntries = DictionaryEntries(this);
  late final Index idxDictionarySearch = Index('idx_dictionary_search',
      'CREATE INDEX idx_dictionary_search ON dictionary_entries (spanish_word_search)');
  late final Index idxDictionaryStrong = Index('idx_dictionary_strong',
      'CREATE INDEX idx_dictionary_strong ON dictionary_entries (strong_number)');
  late final DictionaryVerseLinks dictionaryVerseLinks =
      DictionaryVerseLinks(this);
  late final Index idxDictionaryLinksVerse = Index('idx_dictionary_links_verse',
      'CREATE INDEX idx_dictionary_links_verse ON dictionary_verse_links (verse_id)');
  late final CommentaryBookIntros commentaryBookIntros =
      CommentaryBookIntros(this);
  late final CommentaryChapters commentaryChapters = CommentaryChapters(this);
  late final CommentarySections commentarySections = CommentarySections(this);
  late final Index idxCommentaryLocation = Index('idx_commentary_location',
      'CREATE INDEX IF NOT EXISTS idx_commentary_location ON commentary_sections (book_id, chapter, verse_start)');
  late final AppMeta appMeta = AppMeta(this);
  Selectable<BookSectionsWithNoteCountResult> bookSectionsWithNoteCount() {
    return customSelect(
        'SELECT s.id AS section_id, b.id AS book_id, b.name AS book_name, b.testament AS testament, COUNT(n.id) AS note_count FROM books AS b INNER JOIN sections AS s ON s.book_id = b.id LEFT JOIN notes AS n ON n.section_id = s.id GROUP BY s.id ORDER BY b.id',
        variables: [],
        readsFrom: {
          this.sections,
          this.books,
          this.notes,
        }).map((QueryRow row) => BookSectionsWithNoteCountResult(
          sectionId: row.read<int>('section_id'),
          bookId: row.read<int>('book_id'),
          bookName: row.read<String>('book_name'),
          testament:
              Books.$convertertestament.fromSql(row.read<String>('testament')),
          noteCount: row.read<int>('note_count'),
        ));
  }

  Selectable<CustomSectionsWithNoteCountResult> customSectionsWithNoteCount() {
    return customSelect(
        'SELECT s.id AS section_id, s.name AS name, s.created_at AS created_at, COUNT(n.id) AS note_count FROM sections AS s LEFT JOIN notes AS n ON n.section_id = s.id WHERE s.type = \'custom\' GROUP BY s.id ORDER BY s.name COLLATE NOCASE',
        variables: [],
        readsFrom: {
          this.sections,
          this.notes,
        }).map((QueryRow row) => CustomSectionsWithNoteCountResult(
          sectionId: row.read<int>('section_id'),
          name: row.readNullable<String>('name'),
          createdAt: row.read<DateTime>('created_at'),
          noteCount: row.read<int>('note_count'),
        ));
  }

  Selectable<Note> notesForVerse(int bookId, int? chapter, int? verse) {
    return customSelect(
        'SELECT DISTINCT n.* FROM notes AS n INNER JOIN note_references AS r ON r.note_id = n.id WHERE r.book_id = ?1 AND r.chapter = ?2 AND r.verse_start <= ?3 AND COALESCE(r.verse_end, r.verse_start) >= ?3 ORDER BY n.created_at DESC',
        variables: [
          Variable<int>(bookId),
          Variable<int>(chapter),
          Variable<int>(verse)
        ],
        readsFrom: {
          this.notes,
          this.noteReferences,
        }).asyncMap(this.notes.mapFromRow);
  }

  Selectable<int> annotatedVersesInChapter(int bookId, int chapter) {
    return customSelect(
        'SELECT DISTINCT v.verse FROM verses AS v INNER JOIN note_references AS r ON r.book_id = v.book_id AND r.chapter = v.chapter AND v.verse BETWEEN r.verse_start AND COALESCE(r.verse_end, r.verse_start) WHERE v.book_id = ?1 AND v.chapter = ?2',
        variables: [
          Variable<int>(bookId),
          Variable<int>(chapter)
        ],
        readsFrom: {
          this.verses,
          this.noteReferences,
        }).map((QueryRow row) => row.read<int>('verse'));
  }

  Selectable<Verse> chapterVerses(int bookId, int chapter) {
    return customSelect(
        'SELECT * FROM verses WHERE book_id = ?1 AND chapter = ?2 ORDER BY verse',
        variables: [
          Variable<int>(bookId),
          Variable<int>(chapter)
        ],
        readsFrom: {
          this.verses,
        }).asyncMap(this.verses.mapFromRow);
  }

  Selectable<DictionaryEntry> searchDictionaryByWord(String pattern) {
    return customSelect(
        'SELECT * FROM dictionary_entries WHERE spanish_word_search LIKE ?1 ORDER BY spanish_word_search LIMIT 50',
        variables: [
          Variable<String>(pattern)
        ],
        readsFrom: {
          this.dictionaryEntries,
        }).asyncMap(this.dictionaryEntries.mapFromRow);
  }

  Selectable<DictionaryEntry> dictionaryByStrong(String? strongNumber) {
    return customSelect(
        'SELECT * FROM dictionary_entries WHERE strong_number = ?1',
        variables: [
          Variable<String>(strongNumber)
        ],
        readsFrom: {
          this.dictionaryEntries,
        }).asyncMap(this.dictionaryEntries.mapFromRow);
  }

  Selectable<DictionaryEntry> dictionaryForVerse(int verseId) {
    return customSelect(
        'SELECT e.* FROM dictionary_entries AS e INNER JOIN dictionary_verse_links AS l ON l.entry_id = e.id WHERE l.verse_id = ?1 ORDER BY e.spanish_word_search',
        variables: [
          Variable<int>(verseId)
        ],
        readsFrom: {
          this.dictionaryEntries,
          this.dictionaryVerseLinks,
        }).asyncMap(this.dictionaryEntries.mapFromRow);
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        books,
        sections,
        trgSectionsProtectBooks,
        notes,
        idxNotesSectionCreated,
        idxNotesSectionUpdated,
        noteReferences,
        idxNoteRefsNote,
        idxNoteRefsLocation,
        verses,
        highlights,
        idxHighlightsColor,
        favorites,
        idxFavoritesCreated,
        prayerRequests,
        idxPrayersStatus,
        prayerReferences,
        idxPrayerRefsPrayer,
        idxPrayerRefsLocation,
        fasts,
        idxFastsStart,
        commitments,
        idxCommitmentsStart,
        learnings,
        readingBooks,
        readingChapters,
        idxReadingChaptersRead,
        idxVersesLocation,
        dictionaryEntries,
        idxDictionarySearch,
        idxDictionaryStrong,
        dictionaryVerseLinks,
        idxDictionaryLinksVerse,
        commentaryBookIntros,
        commentaryChapters,
        commentarySections,
        idxCommentaryLocation,
        appMeta
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('sections',
                limitUpdateKind: UpdateKind.delete),
            result: [],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('sections',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('notes', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('notes',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('note_references', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('prayer_requests',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('prayer_references', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('reading_books',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('reading_chapters', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('dictionary_entries',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('dictionary_verse_links', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $BooksCreateCompanionBuilder = BooksCompanion Function({
  Value<int> id,
  required String name,
  required String abbreviation,
  required Testament testament,
  required int chapterCount,
});
typedef $BooksUpdateCompanionBuilder = BooksCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> abbreviation,
  Value<Testament> testament,
  Value<int> chapterCount,
});

final class $BooksReferences
    extends BaseReferences<_$AppDatabase, Books, Book> {
  $BooksReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Sections, List<Section>> _sectionsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.sections,
          aliasName: 'books__id__sections__book_id');

  $SectionsProcessedTableManager get sectionsRefs {
    final manager = $SectionsTableManager($_db, $_db.sections)
        .filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sectionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<NoteReferences, List<NoteReference>>
      _noteReferencesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.noteReferences,
              aliasName: 'books__id__note_references__book_id');

  $NoteReferencesProcessedTableManager get noteReferencesRefs {
    final manager = $NoteReferencesTableManager($_db, $_db.noteReferences)
        .filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_noteReferencesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<Verses, List<Verse>> _versesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.verses,
          aliasName: 'books__id__verses__book_id');

  $VersesProcessedTableManager get versesRefs {
    final manager = $VersesTableManager($_db, $_db.verses)
        .filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_versesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<PrayerReferences, List<PrayerReference>>
      _prayerReferencesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.prayerReferences,
              aliasName: 'books__id__prayer_references__book_id');

  $PrayerReferencesProcessedTableManager get prayerReferencesRefs {
    final manager = $PrayerReferencesTableManager($_db, $_db.prayerReferences)
        .filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_prayerReferencesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<CommentaryBookIntros, List<CommentaryBookIntro>>
      _commentaryBookIntrosRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.commentaryBookIntros,
              aliasName: 'books__id__commentary_book_intros__book_id');

  $CommentaryBookIntrosProcessedTableManager get commentaryBookIntrosRefs {
    final manager =
        $CommentaryBookIntrosTableManager($_db, $_db.commentaryBookIntros)
            .filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_commentaryBookIntrosRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<CommentaryChapters, List<CommentaryChapter>>
      _commentaryChaptersRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.commentaryChapters,
              aliasName: 'books__id__commentary_chapters__book_id');

  $CommentaryChaptersProcessedTableManager get commentaryChaptersRefs {
    final manager =
        $CommentaryChaptersTableManager($_db, $_db.commentaryChapters)
            .filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_commentaryChaptersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<CommentarySections, List<CommentarySection>>
      _commentarySectionsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.commentarySections,
              aliasName: 'books__id__commentary_sections__book_id');

  $CommentarySectionsProcessedTableManager get commentarySectionsRefs {
    final manager =
        $CommentarySectionsTableManager($_db, $_db.commentarySections)
            .filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_commentarySectionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $BooksFilterComposer extends Composer<_$AppDatabase, Books> {
  $BooksFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get abbreviation => $composableBuilder(
      column: $table.abbreviation, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Testament, Testament, String> get testament =>
      $composableBuilder(
          column: $table.testament,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get chapterCount => $composableBuilder(
      column: $table.chapterCount, builder: (column) => ColumnFilters(column));

  Expression<bool> sectionsRefs(
      Expression<bool> Function($SectionsFilterComposer f) f) {
    final $SectionsFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sections,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $SectionsFilterComposer(
              $db: $db,
              $table: $db.sections,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> noteReferencesRefs(
      Expression<bool> Function($NoteReferencesFilterComposer f) f) {
    final $NoteReferencesFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.noteReferences,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $NoteReferencesFilterComposer(
              $db: $db,
              $table: $db.noteReferences,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> versesRefs(
      Expression<bool> Function($VersesFilterComposer f) f) {
    final $VersesFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.verses,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $VersesFilterComposer(
              $db: $db,
              $table: $db.verses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> prayerReferencesRefs(
      Expression<bool> Function($PrayerReferencesFilterComposer f) f) {
    final $PrayerReferencesFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.prayerReferences,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $PrayerReferencesFilterComposer(
              $db: $db,
              $table: $db.prayerReferences,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> commentaryBookIntrosRefs(
      Expression<bool> Function($CommentaryBookIntrosFilterComposer f) f) {
    final $CommentaryBookIntrosFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.commentaryBookIntros,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $CommentaryBookIntrosFilterComposer(
              $db: $db,
              $table: $db.commentaryBookIntros,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> commentaryChaptersRefs(
      Expression<bool> Function($CommentaryChaptersFilterComposer f) f) {
    final $CommentaryChaptersFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.commentaryChapters,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $CommentaryChaptersFilterComposer(
              $db: $db,
              $table: $db.commentaryChapters,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> commentarySectionsRefs(
      Expression<bool> Function($CommentarySectionsFilterComposer f) f) {
    final $CommentarySectionsFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.commentarySections,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $CommentarySectionsFilterComposer(
              $db: $db,
              $table: $db.commentarySections,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $BooksOrderingComposer extends Composer<_$AppDatabase, Books> {
  $BooksOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get abbreviation => $composableBuilder(
      column: $table.abbreviation,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get testament => $composableBuilder(
      column: $table.testament, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapterCount => $composableBuilder(
      column: $table.chapterCount,
      builder: (column) => ColumnOrderings(column));
}

class $BooksAnnotationComposer extends Composer<_$AppDatabase, Books> {
  $BooksAnnotationComposer({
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

  GeneratedColumn<String> get abbreviation => $composableBuilder(
      column: $table.abbreviation, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Testament, String> get testament =>
      $composableBuilder(column: $table.testament, builder: (column) => column);

  GeneratedColumn<int> get chapterCount => $composableBuilder(
      column: $table.chapterCount, builder: (column) => column);

  Expression<T> sectionsRefs<T extends Object>(
      Expression<T> Function($SectionsAnnotationComposer a) f) {
    final $SectionsAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sections,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $SectionsAnnotationComposer(
              $db: $db,
              $table: $db.sections,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> noteReferencesRefs<T extends Object>(
      Expression<T> Function($NoteReferencesAnnotationComposer a) f) {
    final $NoteReferencesAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.noteReferences,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $NoteReferencesAnnotationComposer(
              $db: $db,
              $table: $db.noteReferences,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> versesRefs<T extends Object>(
      Expression<T> Function($VersesAnnotationComposer a) f) {
    final $VersesAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.verses,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $VersesAnnotationComposer(
              $db: $db,
              $table: $db.verses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> prayerReferencesRefs<T extends Object>(
      Expression<T> Function($PrayerReferencesAnnotationComposer a) f) {
    final $PrayerReferencesAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.prayerReferences,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $PrayerReferencesAnnotationComposer(
              $db: $db,
              $table: $db.prayerReferences,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> commentaryBookIntrosRefs<T extends Object>(
      Expression<T> Function($CommentaryBookIntrosAnnotationComposer a) f) {
    final $CommentaryBookIntrosAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.commentaryBookIntros,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $CommentaryBookIntrosAnnotationComposer(
              $db: $db,
              $table: $db.commentaryBookIntros,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> commentaryChaptersRefs<T extends Object>(
      Expression<T> Function($CommentaryChaptersAnnotationComposer a) f) {
    final $CommentaryChaptersAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.commentaryChapters,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $CommentaryChaptersAnnotationComposer(
              $db: $db,
              $table: $db.commentaryChapters,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> commentarySectionsRefs<T extends Object>(
      Expression<T> Function($CommentarySectionsAnnotationComposer a) f) {
    final $CommentarySectionsAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.commentarySections,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $CommentarySectionsAnnotationComposer(
              $db: $db,
              $table: $db.commentarySections,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $BooksTableManager extends RootTableManager<
    _$AppDatabase,
    Books,
    Book,
    $BooksFilterComposer,
    $BooksOrderingComposer,
    $BooksAnnotationComposer,
    $BooksCreateCompanionBuilder,
    $BooksUpdateCompanionBuilder,
    (Book, $BooksReferences),
    Book,
    PrefetchHooks Function(
        {bool sectionsRefs,
        bool noteReferencesRefs,
        bool versesRefs,
        bool prayerReferencesRefs,
        bool commentaryBookIntrosRefs,
        bool commentaryChaptersRefs,
        bool commentarySectionsRefs})> {
  $BooksTableManager(_$AppDatabase db, Books table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BooksFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BooksOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BooksAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> abbreviation = const Value.absent(),
            Value<Testament> testament = const Value.absent(),
            Value<int> chapterCount = const Value.absent(),
          }) =>
              BooksCompanion(
            id: id,
            name: name,
            abbreviation: abbreviation,
            testament: testament,
            chapterCount: chapterCount,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required String abbreviation,
            required Testament testament,
            required int chapterCount,
          }) =>
              BooksCompanion.insert(
            id: id,
            name: name,
            abbreviation: abbreviation,
            testament: testament,
            chapterCount: chapterCount,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Books, Book>(table),
                    $BooksReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {sectionsRefs = false,
              noteReferencesRefs = false,
              versesRefs = false,
              prayerReferencesRefs = false,
              commentaryBookIntrosRefs = false,
              commentaryChaptersRefs = false,
              commentarySectionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (sectionsRefs) db.sections,
                if (noteReferencesRefs) db.noteReferences,
                if (versesRefs) db.verses,
                if (prayerReferencesRefs) db.prayerReferences,
                if (commentaryBookIntrosRefs) db.commentaryBookIntros,
                if (commentaryChaptersRefs) db.commentaryChapters,
                if (commentarySectionsRefs) db.commentarySections
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sectionsRefs)
                    await $_getPrefetchedData<Book, Books, Section>(
                        currentTable: table,
                        referencedTable:
                            $BooksReferences._sectionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $BooksReferences(db, table, p0).sectionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bookId == item.id),
                        typedResults: items),
                  if (noteReferencesRefs)
                    await $_getPrefetchedData<Book, Books, NoteReference>(
                        currentTable: table,
                        referencedTable:
                            $BooksReferences._noteReferencesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $BooksReferences(db, table, p0).noteReferencesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bookId == item.id),
                        typedResults: items),
                  if (versesRefs)
                    await $_getPrefetchedData<Book, Books, Verse>(
                        currentTable: table,
                        referencedTable: $BooksReferences._versesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $BooksReferences(db, table, p0).versesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bookId == item.id),
                        typedResults: items),
                  if (prayerReferencesRefs)
                    await $_getPrefetchedData<Book, Books, PrayerReference>(
                        currentTable: table,
                        referencedTable:
                            $BooksReferences._prayerReferencesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $BooksReferences(db, table, p0)
                                .prayerReferencesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bookId == item.id),
                        typedResults: items),
                  if (commentaryBookIntrosRefs)
                    await $_getPrefetchedData<Book, Books, CommentaryBookIntro>(
                        currentTable: table,
                        referencedTable:
                            $BooksReferences._commentaryBookIntrosRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $BooksReferences(db, table, p0)
                                .commentaryBookIntrosRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bookId == item.id),
                        typedResults: items),
                  if (commentaryChaptersRefs)
                    await $_getPrefetchedData<Book, Books, CommentaryChapter>(
                        currentTable: table,
                        referencedTable:
                            $BooksReferences._commentaryChaptersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $BooksReferences(db, table, p0)
                                .commentaryChaptersRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bookId == item.id),
                        typedResults: items),
                  if (commentarySectionsRefs)
                    await $_getPrefetchedData<Book, Books, CommentarySection>(
                        currentTable: table,
                        referencedTable:
                            $BooksReferences._commentarySectionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $BooksReferences(db, table, p0)
                                .commentarySectionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bookId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $BooksProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Books,
    Book,
    $BooksFilterComposer,
    $BooksOrderingComposer,
    $BooksAnnotationComposer,
    $BooksCreateCompanionBuilder,
    $BooksUpdateCompanionBuilder,
    (Book, $BooksReferences),
    Book,
    PrefetchHooks Function(
        {bool sectionsRefs,
        bool noteReferencesRefs,
        bool versesRefs,
        bool prayerReferencesRefs,
        bool commentaryBookIntrosRefs,
        bool commentaryChaptersRefs,
        bool commentarySectionsRefs})>;
typedef $SectionsCreateCompanionBuilder = SectionsCompanion Function({
  Value<int> id,
  required SectionType type,
  Value<String?> name,
  Value<int?> bookId,
  required DateTime createdAt,
});
typedef $SectionsUpdateCompanionBuilder = SectionsCompanion Function({
  Value<int> id,
  Value<SectionType> type,
  Value<String?> name,
  Value<int?> bookId,
  Value<DateTime> createdAt,
});

final class $SectionsReferences
    extends BaseReferences<_$AppDatabase, Sections, Section> {
  $SectionsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Books _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('sections__book_id__books__id');

  $BooksProcessedTableManager? get bookId {
    final $_column = $_itemColumn<int>('book_id');
    if ($_column == null) return null;
    final manager = $BooksTableManager($_db, $_db.books)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<Notes, List<Note>> _notesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.notes,
          aliasName: 'sections__id__notes__section_id');

  $NotesProcessedTableManager get notesRefs {
    final manager = $NotesTableManager($_db, $_db.notes)
        .filter((f) => f.sectionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $SectionsFilterComposer extends Composer<_$AppDatabase, Sections> {
  $SectionsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SectionType, SectionType, String> get type =>
      $composableBuilder(
          column: $table.type,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $BooksFilterComposer get bookId {
    final $BooksFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> notesRefs(
      Expression<bool> Function($NotesFilterComposer f) f) {
    final $NotesFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.notes,
        getReferencedColumn: (t) => t.sectionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $NotesFilterComposer(
              $db: $db,
              $table: $db.notes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $SectionsOrderingComposer extends Composer<_$AppDatabase, Sections> {
  $SectionsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $BooksOrderingComposer get bookId {
    final $BooksOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $SectionsAnnotationComposer extends Composer<_$AppDatabase, Sections> {
  $SectionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SectionType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $BooksAnnotationComposer get bookId {
    final $BooksAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> notesRefs<T extends Object>(
      Expression<T> Function($NotesAnnotationComposer a) f) {
    final $NotesAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.notes,
        getReferencedColumn: (t) => t.sectionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $NotesAnnotationComposer(
              $db: $db,
              $table: $db.notes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $SectionsTableManager extends RootTableManager<
    _$AppDatabase,
    Sections,
    Section,
    $SectionsFilterComposer,
    $SectionsOrderingComposer,
    $SectionsAnnotationComposer,
    $SectionsCreateCompanionBuilder,
    $SectionsUpdateCompanionBuilder,
    (Section, $SectionsReferences),
    Section,
    PrefetchHooks Function({bool bookId, bool notesRefs})> {
  $SectionsTableManager(_$AppDatabase db, Sections table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SectionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SectionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SectionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<SectionType> type = const Value.absent(),
            Value<String?> name = const Value.absent(),
            Value<int?> bookId = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              SectionsCompanion(
            id: id,
            type: type,
            name: name,
            bookId: bookId,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required SectionType type,
            Value<String?> name = const Value.absent(),
            Value<int?> bookId = const Value.absent(),
            required DateTime createdAt,
          }) =>
              SectionsCompanion.insert(
            id: id,
            type: type,
            name: name,
            bookId: bookId,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Sections, Section>(table),
                    $SectionsReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false, notesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (notesRefs) db.notes],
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
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable: $SectionsReferences._bookIdTable(db),
                    referencedColumn: $SectionsReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (notesRefs)
                    await $_getPrefetchedData<Section, Sections, Note>(
                        currentTable: table,
                        referencedTable:
                            $SectionsReferences._notesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $SectionsReferences(db, table, p0).notesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.sectionId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $SectionsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Sections,
    Section,
    $SectionsFilterComposer,
    $SectionsOrderingComposer,
    $SectionsAnnotationComposer,
    $SectionsCreateCompanionBuilder,
    $SectionsUpdateCompanionBuilder,
    (Section, $SectionsReferences),
    Section,
    PrefetchHooks Function({bool bookId, bool notesRefs})>;
typedef $NotesCreateCompanionBuilder = NotesCompanion Function({
  Value<int> id,
  required int sectionId,
  required String title,
  Value<String> author,
  Value<String> contentMarkdown,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $NotesUpdateCompanionBuilder = NotesCompanion Function({
  Value<int> id,
  Value<int> sectionId,
  Value<String> title,
  Value<String> author,
  Value<String> contentMarkdown,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $NotesReferences
    extends BaseReferences<_$AppDatabase, Notes, Note> {
  $NotesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Sections _sectionIdTable(_$AppDatabase db) =>
      db.sections.createAlias('notes__section_id__sections__id');

  $SectionsProcessedTableManager get sectionId {
    final $_column = $_itemColumn<int>('section_id')!;

    final manager = $SectionsTableManager($_db, $_db.sections)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<NoteReferences, List<NoteReference>>
      _noteReferencesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.noteReferences,
              aliasName: 'notes__id__note_references__note_id');

  $NoteReferencesProcessedTableManager get noteReferencesRefs {
    final manager = $NoteReferencesTableManager($_db, $_db.noteReferences)
        .filter((f) => f.noteId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_noteReferencesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $NotesFilterComposer extends Composer<_$AppDatabase, Notes> {
  $NotesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get author => $composableBuilder(
      column: $table.author, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contentMarkdown => $composableBuilder(
      column: $table.contentMarkdown,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $SectionsFilterComposer get sectionId {
    final $SectionsFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sectionId,
        referencedTable: $db.sections,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $SectionsFilterComposer(
              $db: $db,
              $table: $db.sections,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> noteReferencesRefs(
      Expression<bool> Function($NoteReferencesFilterComposer f) f) {
    final $NoteReferencesFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.noteReferences,
        getReferencedColumn: (t) => t.noteId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $NoteReferencesFilterComposer(
              $db: $db,
              $table: $db.noteReferences,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $NotesOrderingComposer extends Composer<_$AppDatabase, Notes> {
  $NotesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get author => $composableBuilder(
      column: $table.author, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contentMarkdown => $composableBuilder(
      column: $table.contentMarkdown,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $SectionsOrderingComposer get sectionId {
    final $SectionsOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sectionId,
        referencedTable: $db.sections,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $SectionsOrderingComposer(
              $db: $db,
              $table: $db.sections,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $NotesAnnotationComposer extends Composer<_$AppDatabase, Notes> {
  $NotesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get contentMarkdown => $composableBuilder(
      column: $table.contentMarkdown, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $SectionsAnnotationComposer get sectionId {
    final $SectionsAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sectionId,
        referencedTable: $db.sections,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $SectionsAnnotationComposer(
              $db: $db,
              $table: $db.sections,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> noteReferencesRefs<T extends Object>(
      Expression<T> Function($NoteReferencesAnnotationComposer a) f) {
    final $NoteReferencesAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.noteReferences,
        getReferencedColumn: (t) => t.noteId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $NoteReferencesAnnotationComposer(
              $db: $db,
              $table: $db.noteReferences,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $NotesTableManager extends RootTableManager<
    _$AppDatabase,
    Notes,
    Note,
    $NotesFilterComposer,
    $NotesOrderingComposer,
    $NotesAnnotationComposer,
    $NotesCreateCompanionBuilder,
    $NotesUpdateCompanionBuilder,
    (Note, $NotesReferences),
    Note,
    PrefetchHooks Function({bool sectionId, bool noteReferencesRefs})> {
  $NotesTableManager(_$AppDatabase db, Notes table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $NotesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $NotesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $NotesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> sectionId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> author = const Value.absent(),
            Value<String> contentMarkdown = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              NotesCompanion(
            id: id,
            sectionId: sectionId,
            title: title,
            author: author,
            contentMarkdown: contentMarkdown,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int sectionId,
            required String title,
            Value<String> author = const Value.absent(),
            Value<String> contentMarkdown = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
          }) =>
              NotesCompanion.insert(
            id: id,
            sectionId: sectionId,
            title: title,
            author: author,
            contentMarkdown: contentMarkdown,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Notes, Note>(table),
                    $NotesReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {sectionId = false, noteReferencesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (noteReferencesRefs) db.noteReferences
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
                      dynamic>>(state) {
                if (sectionId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.sectionId,
                    referencedTable: $NotesReferences._sectionIdTable(db),
                    referencedColumn: $NotesReferences._sectionIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (noteReferencesRefs)
                    await $_getPrefetchedData<Note, Notes, NoteReference>(
                        currentTable: table,
                        referencedTable:
                            $NotesReferences._noteReferencesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $NotesReferences(db, table, p0).noteReferencesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.noteId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $NotesProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Notes,
    Note,
    $NotesFilterComposer,
    $NotesOrderingComposer,
    $NotesAnnotationComposer,
    $NotesCreateCompanionBuilder,
    $NotesUpdateCompanionBuilder,
    (Note, $NotesReferences),
    Note,
    PrefetchHooks Function({bool sectionId, bool noteReferencesRefs})>;
typedef $NoteReferencesCreateCompanionBuilder = NoteReferencesCompanion
    Function({
  Value<int> id,
  required int noteId,
  required int bookId,
  Value<int?> chapter,
  Value<int?> verseStart,
  Value<int?> verseEnd,
});
typedef $NoteReferencesUpdateCompanionBuilder = NoteReferencesCompanion
    Function({
  Value<int> id,
  Value<int> noteId,
  Value<int> bookId,
  Value<int?> chapter,
  Value<int?> verseStart,
  Value<int?> verseEnd,
});

final class $NoteReferencesReferences
    extends BaseReferences<_$AppDatabase, NoteReferences, NoteReference> {
  $NoteReferencesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Notes _noteIdTable(_$AppDatabase db) =>
      db.notes.createAlias('note_references__note_id__notes__id');

  $NotesProcessedTableManager get noteId {
    final $_column = $_itemColumn<int>('note_id')!;

    final manager = $NotesTableManager($_db, $_db.notes)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_noteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static Books _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('note_references__book_id__books__id');

  $BooksProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $BooksTableManager($_db, $_db.books)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $NoteReferencesFilterComposer
    extends Composer<_$AppDatabase, NoteReferences> {
  $NoteReferencesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chapter => $composableBuilder(
      column: $table.chapter, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get verseStart => $composableBuilder(
      column: $table.verseStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get verseEnd => $composableBuilder(
      column: $table.verseEnd, builder: (column) => ColumnFilters(column));

  $NotesFilterComposer get noteId {
    final $NotesFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.noteId,
        referencedTable: $db.notes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $NotesFilterComposer(
              $db: $db,
              $table: $db.notes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $BooksFilterComposer get bookId {
    final $BooksFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $NoteReferencesOrderingComposer
    extends Composer<_$AppDatabase, NoteReferences> {
  $NoteReferencesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapter => $composableBuilder(
      column: $table.chapter, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get verseStart => $composableBuilder(
      column: $table.verseStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get verseEnd => $composableBuilder(
      column: $table.verseEnd, builder: (column) => ColumnOrderings(column));

  $NotesOrderingComposer get noteId {
    final $NotesOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.noteId,
        referencedTable: $db.notes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $NotesOrderingComposer(
              $db: $db,
              $table: $db.notes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $BooksOrderingComposer get bookId {
    final $BooksOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $NoteReferencesAnnotationComposer
    extends Composer<_$AppDatabase, NoteReferences> {
  $NoteReferencesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<int> get verseStart => $composableBuilder(
      column: $table.verseStart, builder: (column) => column);

  GeneratedColumn<int> get verseEnd =>
      $composableBuilder(column: $table.verseEnd, builder: (column) => column);

  $NotesAnnotationComposer get noteId {
    final $NotesAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.noteId,
        referencedTable: $db.notes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $NotesAnnotationComposer(
              $db: $db,
              $table: $db.notes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $BooksAnnotationComposer get bookId {
    final $BooksAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $NoteReferencesTableManager extends RootTableManager<
    _$AppDatabase,
    NoteReferences,
    NoteReference,
    $NoteReferencesFilterComposer,
    $NoteReferencesOrderingComposer,
    $NoteReferencesAnnotationComposer,
    $NoteReferencesCreateCompanionBuilder,
    $NoteReferencesUpdateCompanionBuilder,
    (NoteReference, $NoteReferencesReferences),
    NoteReference,
    PrefetchHooks Function({bool noteId, bool bookId})> {
  $NoteReferencesTableManager(_$AppDatabase db, NoteReferences table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $NoteReferencesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $NoteReferencesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $NoteReferencesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> noteId = const Value.absent(),
            Value<int> bookId = const Value.absent(),
            Value<int?> chapter = const Value.absent(),
            Value<int?> verseStart = const Value.absent(),
            Value<int?> verseEnd = const Value.absent(),
          }) =>
              NoteReferencesCompanion(
            id: id,
            noteId: noteId,
            bookId: bookId,
            chapter: chapter,
            verseStart: verseStart,
            verseEnd: verseEnd,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int noteId,
            required int bookId,
            Value<int?> chapter = const Value.absent(),
            Value<int?> verseStart = const Value.absent(),
            Value<int?> verseEnd = const Value.absent(),
          }) =>
              NoteReferencesCompanion.insert(
            id: id,
            noteId: noteId,
            bookId: bookId,
            chapter: chapter,
            verseStart: verseStart,
            verseEnd: verseEnd,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<NoteReferences, NoteReference>(table),
                    $NoteReferencesReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({noteId = false, bookId = false}) {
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
                      dynamic>>(state) {
                if (noteId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.noteId,
                    referencedTable: $NoteReferencesReferences._noteIdTable(db),
                    referencedColumn:
                        $NoteReferencesReferences._noteIdTable(db).id,
                  ) as T;
                }
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable: $NoteReferencesReferences._bookIdTable(db),
                    referencedColumn:
                        $NoteReferencesReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $NoteReferencesProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    NoteReferences,
    NoteReference,
    $NoteReferencesFilterComposer,
    $NoteReferencesOrderingComposer,
    $NoteReferencesAnnotationComposer,
    $NoteReferencesCreateCompanionBuilder,
    $NoteReferencesUpdateCompanionBuilder,
    (NoteReference, $NoteReferencesReferences),
    NoteReference,
    PrefetchHooks Function({bool noteId, bool bookId})>;
typedef $VersesCreateCompanionBuilder = VersesCompanion Function({
  Value<int> id,
  required int bookId,
  required int chapter,
  required int verse,
  required String content,
});
typedef $VersesUpdateCompanionBuilder = VersesCompanion Function({
  Value<int> id,
  Value<int> bookId,
  Value<int> chapter,
  Value<int> verse,
  Value<String> content,
});

final class $VersesReferences
    extends BaseReferences<_$AppDatabase, Verses, Verse> {
  $VersesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Books _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('verses__book_id__books__id');

  $BooksProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $BooksTableManager($_db, $_db.books)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<Highlights, List<Highlight>> _highlightsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.highlights,
          aliasName: 'verses__id__highlights__verse_id');

  $HighlightsProcessedTableManager get highlightsRefs {
    final manager = $HighlightsTableManager($_db, $_db.highlights)
        .filter((f) => f.verseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_highlightsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<Favorites, List<Favorite>> _favoritesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.favorites,
          aliasName: 'verses__id__favorites__verse_id');

  $FavoritesProcessedTableManager get favoritesRefs {
    final manager = $FavoritesTableManager($_db, $_db.favorites)
        .filter((f) => f.verseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_favoritesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<DictionaryVerseLinks, List<DictionaryVerseLink>>
      _dictionaryVerseLinksRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.dictionaryVerseLinks,
              aliasName: 'verses__id__dictionary_verse_links__verse_id');

  $DictionaryVerseLinksProcessedTableManager get dictionaryVerseLinksRefs {
    final manager =
        $DictionaryVerseLinksTableManager($_db, $_db.dictionaryVerseLinks)
            .filter((f) => f.verseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_dictionaryVerseLinksRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $VersesFilterComposer extends Composer<_$AppDatabase, Verses> {
  $VersesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chapter => $composableBuilder(
      column: $table.chapter, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get verse => $composableBuilder(
      column: $table.verse, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  $BooksFilterComposer get bookId {
    final $BooksFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> highlightsRefs(
      Expression<bool> Function($HighlightsFilterComposer f) f) {
    final $HighlightsFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.highlights,
        getReferencedColumn: (t) => t.verseId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $HighlightsFilterComposer(
              $db: $db,
              $table: $db.highlights,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> favoritesRefs(
      Expression<bool> Function($FavoritesFilterComposer f) f) {
    final $FavoritesFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.favorites,
        getReferencedColumn: (t) => t.verseId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $FavoritesFilterComposer(
              $db: $db,
              $table: $db.favorites,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> dictionaryVerseLinksRefs(
      Expression<bool> Function($DictionaryVerseLinksFilterComposer f) f) {
    final $DictionaryVerseLinksFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.dictionaryVerseLinks,
        getReferencedColumn: (t) => t.verseId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $DictionaryVerseLinksFilterComposer(
              $db: $db,
              $table: $db.dictionaryVerseLinks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $VersesOrderingComposer extends Composer<_$AppDatabase, Verses> {
  $VersesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapter => $composableBuilder(
      column: $table.chapter, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get verse => $composableBuilder(
      column: $table.verse, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  $BooksOrderingComposer get bookId {
    final $BooksOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $VersesAnnotationComposer extends Composer<_$AppDatabase, Verses> {
  $VersesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<int> get verse =>
      $composableBuilder(column: $table.verse, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  $BooksAnnotationComposer get bookId {
    final $BooksAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> highlightsRefs<T extends Object>(
      Expression<T> Function($HighlightsAnnotationComposer a) f) {
    final $HighlightsAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.highlights,
        getReferencedColumn: (t) => t.verseId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $HighlightsAnnotationComposer(
              $db: $db,
              $table: $db.highlights,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> favoritesRefs<T extends Object>(
      Expression<T> Function($FavoritesAnnotationComposer a) f) {
    final $FavoritesAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.favorites,
        getReferencedColumn: (t) => t.verseId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $FavoritesAnnotationComposer(
              $db: $db,
              $table: $db.favorites,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> dictionaryVerseLinksRefs<T extends Object>(
      Expression<T> Function($DictionaryVerseLinksAnnotationComposer a) f) {
    final $DictionaryVerseLinksAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.dictionaryVerseLinks,
        getReferencedColumn: (t) => t.verseId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $DictionaryVerseLinksAnnotationComposer(
              $db: $db,
              $table: $db.dictionaryVerseLinks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $VersesTableManager extends RootTableManager<
    _$AppDatabase,
    Verses,
    Verse,
    $VersesFilterComposer,
    $VersesOrderingComposer,
    $VersesAnnotationComposer,
    $VersesCreateCompanionBuilder,
    $VersesUpdateCompanionBuilder,
    (Verse, $VersesReferences),
    Verse,
    PrefetchHooks Function(
        {bool bookId,
        bool highlightsRefs,
        bool favoritesRefs,
        bool dictionaryVerseLinksRefs})> {
  $VersesTableManager(_$AppDatabase db, Verses table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $VersesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $VersesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $VersesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> bookId = const Value.absent(),
            Value<int> chapter = const Value.absent(),
            Value<int> verse = const Value.absent(),
            Value<String> content = const Value.absent(),
          }) =>
              VersesCompanion(
            id: id,
            bookId: bookId,
            chapter: chapter,
            verse: verse,
            content: content,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int bookId,
            required int chapter,
            required int verse,
            required String content,
          }) =>
              VersesCompanion.insert(
            id: id,
            bookId: bookId,
            chapter: chapter,
            verse: verse,
            content: content,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Verses, Verse>(table),
                    $VersesReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {bookId = false,
              highlightsRefs = false,
              favoritesRefs = false,
              dictionaryVerseLinksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (highlightsRefs) db.highlights,
                if (favoritesRefs) db.favorites,
                if (dictionaryVerseLinksRefs) db.dictionaryVerseLinks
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
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable: $VersesReferences._bookIdTable(db),
                    referencedColumn: $VersesReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (highlightsRefs)
                    await $_getPrefetchedData<Verse, Verses, Highlight>(
                        currentTable: table,
                        referencedTable:
                            $VersesReferences._highlightsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $VersesReferences(db, table, p0).highlightsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.verseId == item.id),
                        typedResults: items),
                  if (favoritesRefs)
                    await $_getPrefetchedData<Verse, Verses, Favorite>(
                        currentTable: table,
                        referencedTable:
                            $VersesReferences._favoritesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $VersesReferences(db, table, p0).favoritesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.verseId == item.id),
                        typedResults: items),
                  if (dictionaryVerseLinksRefs)
                    await $_getPrefetchedData<Verse, Verses,
                            DictionaryVerseLink>(
                        currentTable: table,
                        referencedTable: $VersesReferences
                            ._dictionaryVerseLinksRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $VersesReferences(db, table, p0)
                                .dictionaryVerseLinksRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.verseId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $VersesProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Verses,
    Verse,
    $VersesFilterComposer,
    $VersesOrderingComposer,
    $VersesAnnotationComposer,
    $VersesCreateCompanionBuilder,
    $VersesUpdateCompanionBuilder,
    (Verse, $VersesReferences),
    Verse,
    PrefetchHooks Function(
        {bool bookId,
        bool highlightsRefs,
        bool favoritesRefs,
        bool dictionaryVerseLinksRefs})>;
typedef $HighlightsCreateCompanionBuilder = HighlightsCompanion Function({
  Value<int> verseId,
  required HighlightColor color,
  required DateTime createdAt,
});
typedef $HighlightsUpdateCompanionBuilder = HighlightsCompanion Function({
  Value<int> verseId,
  Value<HighlightColor> color,
  Value<DateTime> createdAt,
});

final class $HighlightsReferences
    extends BaseReferences<_$AppDatabase, Highlights, Highlight> {
  $HighlightsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Verses _verseIdTable(_$AppDatabase db) =>
      db.verses.createAlias('highlights__verse_id__verses__id');

  $VersesProcessedTableManager get verseId {
    final $_column = $_itemColumn<int>('verse_id')!;

    final manager = $VersesTableManager($_db, $_db.verses)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_verseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $HighlightsFilterComposer extends Composer<_$AppDatabase, Highlights> {
  $HighlightsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<HighlightColor, HighlightColor, String>
      get color => $composableBuilder(
          column: $table.color,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $VersesFilterComposer get verseId {
    final $VersesFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.verseId,
        referencedTable: $db.verses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $VersesFilterComposer(
              $db: $db,
              $table: $db.verses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $HighlightsOrderingComposer extends Composer<_$AppDatabase, Highlights> {
  $HighlightsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $VersesOrderingComposer get verseId {
    final $VersesOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.verseId,
        referencedTable: $db.verses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $VersesOrderingComposer(
              $db: $db,
              $table: $db.verses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $HighlightsAnnotationComposer
    extends Composer<_$AppDatabase, Highlights> {
  $HighlightsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<HighlightColor, String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $VersesAnnotationComposer get verseId {
    final $VersesAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.verseId,
        referencedTable: $db.verses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $VersesAnnotationComposer(
              $db: $db,
              $table: $db.verses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $HighlightsTableManager extends RootTableManager<
    _$AppDatabase,
    Highlights,
    Highlight,
    $HighlightsFilterComposer,
    $HighlightsOrderingComposer,
    $HighlightsAnnotationComposer,
    $HighlightsCreateCompanionBuilder,
    $HighlightsUpdateCompanionBuilder,
    (Highlight, $HighlightsReferences),
    Highlight,
    PrefetchHooks Function({bool verseId})> {
  $HighlightsTableManager(_$AppDatabase db, Highlights table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $HighlightsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $HighlightsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $HighlightsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> verseId = const Value.absent(),
            Value<HighlightColor> color = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              HighlightsCompanion(
            verseId: verseId,
            color: color,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> verseId = const Value.absent(),
            required HighlightColor color,
            required DateTime createdAt,
          }) =>
              HighlightsCompanion.insert(
            verseId: verseId,
            color: color,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Highlights, Highlight>(table),
                    $HighlightsReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({verseId = false}) {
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
                      dynamic>>(state) {
                if (verseId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.verseId,
                    referencedTable: $HighlightsReferences._verseIdTable(db),
                    referencedColumn:
                        $HighlightsReferences._verseIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $HighlightsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Highlights,
    Highlight,
    $HighlightsFilterComposer,
    $HighlightsOrderingComposer,
    $HighlightsAnnotationComposer,
    $HighlightsCreateCompanionBuilder,
    $HighlightsUpdateCompanionBuilder,
    (Highlight, $HighlightsReferences),
    Highlight,
    PrefetchHooks Function({bool verseId})>;
typedef $FavoritesCreateCompanionBuilder = FavoritesCompanion Function({
  Value<int> verseId,
  required DateTime createdAt,
});
typedef $FavoritesUpdateCompanionBuilder = FavoritesCompanion Function({
  Value<int> verseId,
  Value<DateTime> createdAt,
});

final class $FavoritesReferences
    extends BaseReferences<_$AppDatabase, Favorites, Favorite> {
  $FavoritesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Verses _verseIdTable(_$AppDatabase db) =>
      db.verses.createAlias('favorites__verse_id__verses__id');

  $VersesProcessedTableManager get verseId {
    final $_column = $_itemColumn<int>('verse_id')!;

    final manager = $VersesTableManager($_db, $_db.verses)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_verseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $FavoritesFilterComposer extends Composer<_$AppDatabase, Favorites> {
  $FavoritesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $VersesFilterComposer get verseId {
    final $VersesFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.verseId,
        referencedTable: $db.verses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $VersesFilterComposer(
              $db: $db,
              $table: $db.verses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $FavoritesOrderingComposer extends Composer<_$AppDatabase, Favorites> {
  $FavoritesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $VersesOrderingComposer get verseId {
    final $VersesOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.verseId,
        referencedTable: $db.verses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $VersesOrderingComposer(
              $db: $db,
              $table: $db.verses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $FavoritesAnnotationComposer extends Composer<_$AppDatabase, Favorites> {
  $FavoritesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $VersesAnnotationComposer get verseId {
    final $VersesAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.verseId,
        referencedTable: $db.verses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $VersesAnnotationComposer(
              $db: $db,
              $table: $db.verses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $FavoritesTableManager extends RootTableManager<
    _$AppDatabase,
    Favorites,
    Favorite,
    $FavoritesFilterComposer,
    $FavoritesOrderingComposer,
    $FavoritesAnnotationComposer,
    $FavoritesCreateCompanionBuilder,
    $FavoritesUpdateCompanionBuilder,
    (Favorite, $FavoritesReferences),
    Favorite,
    PrefetchHooks Function({bool verseId})> {
  $FavoritesTableManager(_$AppDatabase db, Favorites table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $FavoritesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $FavoritesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $FavoritesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> verseId = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              FavoritesCompanion(
            verseId: verseId,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> verseId = const Value.absent(),
            required DateTime createdAt,
          }) =>
              FavoritesCompanion.insert(
            verseId: verseId,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Favorites, Favorite>(table),
                    $FavoritesReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({verseId = false}) {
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
                      dynamic>>(state) {
                if (verseId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.verseId,
                    referencedTable: $FavoritesReferences._verseIdTable(db),
                    referencedColumn: $FavoritesReferences._verseIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $FavoritesProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Favorites,
    Favorite,
    $FavoritesFilterComposer,
    $FavoritesOrderingComposer,
    $FavoritesAnnotationComposer,
    $FavoritesCreateCompanionBuilder,
    $FavoritesUpdateCompanionBuilder,
    (Favorite, $FavoritesReferences),
    Favorite,
    PrefetchHooks Function({bool verseId})>;
typedef $PrayerRequestsCreateCompanionBuilder = PrayerRequestsCompanion
    Function({
  Value<int> id,
  required String title,
  Value<String> descriptionMarkdown,
  required PrayerStatus status,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> answeredAt,
  Value<String?> answerNote,
});
typedef $PrayerRequestsUpdateCompanionBuilder = PrayerRequestsCompanion
    Function({
  Value<int> id,
  Value<String> title,
  Value<String> descriptionMarkdown,
  Value<PrayerStatus> status,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> answeredAt,
  Value<String?> answerNote,
});

final class $PrayerRequestsReferences
    extends BaseReferences<_$AppDatabase, PrayerRequests, PrayerRequest> {
  $PrayerRequestsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<PrayerReferences, List<PrayerReference>>
      _prayerReferencesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.prayerReferences,
              aliasName: 'prayer_requests__id__prayer_references__prayer_id');

  $PrayerReferencesProcessedTableManager get prayerReferencesRefs {
    final manager = $PrayerReferencesTableManager($_db, $_db.prayerReferences)
        .filter((f) => f.prayerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_prayerReferencesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $PrayerRequestsFilterComposer
    extends Composer<_$AppDatabase, PrayerRequests> {
  $PrayerRequestsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get descriptionMarkdown => $composableBuilder(
      column: $table.descriptionMarkdown,
      builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<PrayerStatus, PrayerStatus, String>
      get status => $composableBuilder(
          column: $table.status,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get answeredAt => $composableBuilder(
      column: $table.answeredAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get answerNote => $composableBuilder(
      column: $table.answerNote, builder: (column) => ColumnFilters(column));

  Expression<bool> prayerReferencesRefs(
      Expression<bool> Function($PrayerReferencesFilterComposer f) f) {
    final $PrayerReferencesFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.prayerReferences,
        getReferencedColumn: (t) => t.prayerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $PrayerReferencesFilterComposer(
              $db: $db,
              $table: $db.prayerReferences,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $PrayerRequestsOrderingComposer
    extends Composer<_$AppDatabase, PrayerRequests> {
  $PrayerRequestsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get descriptionMarkdown => $composableBuilder(
      column: $table.descriptionMarkdown,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get answeredAt => $composableBuilder(
      column: $table.answeredAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get answerNote => $composableBuilder(
      column: $table.answerNote, builder: (column) => ColumnOrderings(column));
}

class $PrayerRequestsAnnotationComposer
    extends Composer<_$AppDatabase, PrayerRequests> {
  $PrayerRequestsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get descriptionMarkdown => $composableBuilder(
      column: $table.descriptionMarkdown, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PrayerStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get answeredAt => $composableBuilder(
      column: $table.answeredAt, builder: (column) => column);

  GeneratedColumn<String> get answerNote => $composableBuilder(
      column: $table.answerNote, builder: (column) => column);

  Expression<T> prayerReferencesRefs<T extends Object>(
      Expression<T> Function($PrayerReferencesAnnotationComposer a) f) {
    final $PrayerReferencesAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.prayerReferences,
        getReferencedColumn: (t) => t.prayerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $PrayerReferencesAnnotationComposer(
              $db: $db,
              $table: $db.prayerReferences,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $PrayerRequestsTableManager extends RootTableManager<
    _$AppDatabase,
    PrayerRequests,
    PrayerRequest,
    $PrayerRequestsFilterComposer,
    $PrayerRequestsOrderingComposer,
    $PrayerRequestsAnnotationComposer,
    $PrayerRequestsCreateCompanionBuilder,
    $PrayerRequestsUpdateCompanionBuilder,
    (PrayerRequest, $PrayerRequestsReferences),
    PrayerRequest,
    PrefetchHooks Function({bool prayerReferencesRefs})> {
  $PrayerRequestsTableManager(_$AppDatabase db, PrayerRequests table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PrayerRequestsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PrayerRequestsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PrayerRequestsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> descriptionMarkdown = const Value.absent(),
            Value<PrayerStatus> status = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> answeredAt = const Value.absent(),
            Value<String?> answerNote = const Value.absent(),
          }) =>
              PrayerRequestsCompanion(
            id: id,
            title: title,
            descriptionMarkdown: descriptionMarkdown,
            status: status,
            createdAt: createdAt,
            updatedAt: updatedAt,
            answeredAt: answeredAt,
            answerNote: answerNote,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String title,
            Value<String> descriptionMarkdown = const Value.absent(),
            required PrayerStatus status,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> answeredAt = const Value.absent(),
            Value<String?> answerNote = const Value.absent(),
          }) =>
              PrayerRequestsCompanion.insert(
            id: id,
            title: title,
            descriptionMarkdown: descriptionMarkdown,
            status: status,
            createdAt: createdAt,
            updatedAt: updatedAt,
            answeredAt: answeredAt,
            answerNote: answerNote,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<PrayerRequests, PrayerRequest>(table),
                    $PrayerRequestsReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({prayerReferencesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (prayerReferencesRefs) db.prayerReferences
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (prayerReferencesRefs)
                    await $_getPrefetchedData<PrayerRequest, PrayerRequests,
                            PrayerReference>(
                        currentTable: table,
                        referencedTable: $PrayerRequestsReferences
                            ._prayerReferencesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $PrayerRequestsReferences(db, table, p0)
                                .prayerReferencesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.prayerId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $PrayerRequestsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    PrayerRequests,
    PrayerRequest,
    $PrayerRequestsFilterComposer,
    $PrayerRequestsOrderingComposer,
    $PrayerRequestsAnnotationComposer,
    $PrayerRequestsCreateCompanionBuilder,
    $PrayerRequestsUpdateCompanionBuilder,
    (PrayerRequest, $PrayerRequestsReferences),
    PrayerRequest,
    PrefetchHooks Function({bool prayerReferencesRefs})>;
typedef $PrayerReferencesCreateCompanionBuilder = PrayerReferencesCompanion
    Function({
  Value<int> id,
  required int prayerId,
  required int bookId,
  Value<int?> chapter,
  Value<int?> verseStart,
  Value<int?> verseEnd,
});
typedef $PrayerReferencesUpdateCompanionBuilder = PrayerReferencesCompanion
    Function({
  Value<int> id,
  Value<int> prayerId,
  Value<int> bookId,
  Value<int?> chapter,
  Value<int?> verseStart,
  Value<int?> verseEnd,
});

final class $PrayerReferencesReferences
    extends BaseReferences<_$AppDatabase, PrayerReferences, PrayerReference> {
  $PrayerReferencesReferences(super.$_db, super.$_table, super.$_typedResult);

  static PrayerRequests _prayerIdTable(_$AppDatabase db) => db.prayerRequests
      .createAlias('prayer_references__prayer_id__prayer_requests__id');

  $PrayerRequestsProcessedTableManager get prayerId {
    final $_column = $_itemColumn<int>('prayer_id')!;

    final manager = $PrayerRequestsTableManager($_db, $_db.prayerRequests)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_prayerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static Books _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('prayer_references__book_id__books__id');

  $BooksProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $BooksTableManager($_db, $_db.books)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $PrayerReferencesFilterComposer
    extends Composer<_$AppDatabase, PrayerReferences> {
  $PrayerReferencesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chapter => $composableBuilder(
      column: $table.chapter, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get verseStart => $composableBuilder(
      column: $table.verseStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get verseEnd => $composableBuilder(
      column: $table.verseEnd, builder: (column) => ColumnFilters(column));

  $PrayerRequestsFilterComposer get prayerId {
    final $PrayerRequestsFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.prayerId,
        referencedTable: $db.prayerRequests,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $PrayerRequestsFilterComposer(
              $db: $db,
              $table: $db.prayerRequests,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $BooksFilterComposer get bookId {
    final $BooksFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $PrayerReferencesOrderingComposer
    extends Composer<_$AppDatabase, PrayerReferences> {
  $PrayerReferencesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapter => $composableBuilder(
      column: $table.chapter, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get verseStart => $composableBuilder(
      column: $table.verseStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get verseEnd => $composableBuilder(
      column: $table.verseEnd, builder: (column) => ColumnOrderings(column));

  $PrayerRequestsOrderingComposer get prayerId {
    final $PrayerRequestsOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.prayerId,
        referencedTable: $db.prayerRequests,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $PrayerRequestsOrderingComposer(
              $db: $db,
              $table: $db.prayerRequests,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $BooksOrderingComposer get bookId {
    final $BooksOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $PrayerReferencesAnnotationComposer
    extends Composer<_$AppDatabase, PrayerReferences> {
  $PrayerReferencesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<int> get verseStart => $composableBuilder(
      column: $table.verseStart, builder: (column) => column);

  GeneratedColumn<int> get verseEnd =>
      $composableBuilder(column: $table.verseEnd, builder: (column) => column);

  $PrayerRequestsAnnotationComposer get prayerId {
    final $PrayerRequestsAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.prayerId,
        referencedTable: $db.prayerRequests,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $PrayerRequestsAnnotationComposer(
              $db: $db,
              $table: $db.prayerRequests,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $BooksAnnotationComposer get bookId {
    final $BooksAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $PrayerReferencesTableManager extends RootTableManager<
    _$AppDatabase,
    PrayerReferences,
    PrayerReference,
    $PrayerReferencesFilterComposer,
    $PrayerReferencesOrderingComposer,
    $PrayerReferencesAnnotationComposer,
    $PrayerReferencesCreateCompanionBuilder,
    $PrayerReferencesUpdateCompanionBuilder,
    (PrayerReference, $PrayerReferencesReferences),
    PrayerReference,
    PrefetchHooks Function({bool prayerId, bool bookId})> {
  $PrayerReferencesTableManager(_$AppDatabase db, PrayerReferences table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PrayerReferencesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PrayerReferencesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PrayerReferencesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> prayerId = const Value.absent(),
            Value<int> bookId = const Value.absent(),
            Value<int?> chapter = const Value.absent(),
            Value<int?> verseStart = const Value.absent(),
            Value<int?> verseEnd = const Value.absent(),
          }) =>
              PrayerReferencesCompanion(
            id: id,
            prayerId: prayerId,
            bookId: bookId,
            chapter: chapter,
            verseStart: verseStart,
            verseEnd: verseEnd,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int prayerId,
            required int bookId,
            Value<int?> chapter = const Value.absent(),
            Value<int?> verseStart = const Value.absent(),
            Value<int?> verseEnd = const Value.absent(),
          }) =>
              PrayerReferencesCompanion.insert(
            id: id,
            prayerId: prayerId,
            bookId: bookId,
            chapter: chapter,
            verseStart: verseStart,
            verseEnd: verseEnd,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<PrayerReferences, PrayerReference>(table),
                    $PrayerReferencesReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({prayerId = false, bookId = false}) {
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
                      dynamic>>(state) {
                if (prayerId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.prayerId,
                    referencedTable:
                        $PrayerReferencesReferences._prayerIdTable(db),
                    referencedColumn:
                        $PrayerReferencesReferences._prayerIdTable(db).id,
                  ) as T;
                }
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable:
                        $PrayerReferencesReferences._bookIdTable(db),
                    referencedColumn:
                        $PrayerReferencesReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $PrayerReferencesProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    PrayerReferences,
    PrayerReference,
    $PrayerReferencesFilterComposer,
    $PrayerReferencesOrderingComposer,
    $PrayerReferencesAnnotationComposer,
    $PrayerReferencesCreateCompanionBuilder,
    $PrayerReferencesUpdateCompanionBuilder,
    (PrayerReference, $PrayerReferencesReferences),
    PrayerReference,
    PrefetchHooks Function({bool prayerId, bool bookId})>;
typedef $FastsCreateCompanionBuilder = FastsCompanion Function({
  Value<int> id,
  required String purpose,
  required DateTime startDate,
  Value<int?> plannedDays,
  Value<DateTime?> endDate,
  Value<String> notesMarkdown,
  Value<DateTime?> cancelledAt,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $FastsUpdateCompanionBuilder = FastsCompanion Function({
  Value<int> id,
  Value<String> purpose,
  Value<DateTime> startDate,
  Value<int?> plannedDays,
  Value<DateTime?> endDate,
  Value<String> notesMarkdown,
  Value<DateTime?> cancelledAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $FastsFilterComposer extends Composer<_$AppDatabase, Fasts> {
  $FastsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get purpose => $composableBuilder(
      column: $table.purpose, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get plannedDays => $composableBuilder(
      column: $table.plannedDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notesMarkdown => $composableBuilder(
      column: $table.notesMarkdown, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get cancelledAt => $composableBuilder(
      column: $table.cancelledAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $FastsOrderingComposer extends Composer<_$AppDatabase, Fasts> {
  $FastsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get purpose => $composableBuilder(
      column: $table.purpose, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get plannedDays => $composableBuilder(
      column: $table.plannedDays, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notesMarkdown => $composableBuilder(
      column: $table.notesMarkdown,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get cancelledAt => $composableBuilder(
      column: $table.cancelledAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $FastsAnnotationComposer extends Composer<_$AppDatabase, Fasts> {
  $FastsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<int> get plannedDays => $composableBuilder(
      column: $table.plannedDays, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get notesMarkdown => $composableBuilder(
      column: $table.notesMarkdown, builder: (column) => column);

  GeneratedColumn<DateTime> get cancelledAt => $composableBuilder(
      column: $table.cancelledAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $FastsTableManager extends RootTableManager<
    _$AppDatabase,
    Fasts,
    Fast,
    $FastsFilterComposer,
    $FastsOrderingComposer,
    $FastsAnnotationComposer,
    $FastsCreateCompanionBuilder,
    $FastsUpdateCompanionBuilder,
    (Fast, BaseReferences<_$AppDatabase, Fasts, Fast>),
    Fast,
    PrefetchHooks Function()> {
  $FastsTableManager(_$AppDatabase db, Fasts table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $FastsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $FastsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $FastsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> purpose = const Value.absent(),
            Value<DateTime> startDate = const Value.absent(),
            Value<int?> plannedDays = const Value.absent(),
            Value<DateTime?> endDate = const Value.absent(),
            Value<String> notesMarkdown = const Value.absent(),
            Value<DateTime?> cancelledAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              FastsCompanion(
            id: id,
            purpose: purpose,
            startDate: startDate,
            plannedDays: plannedDays,
            endDate: endDate,
            notesMarkdown: notesMarkdown,
            cancelledAt: cancelledAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String purpose,
            required DateTime startDate,
            Value<int?> plannedDays = const Value.absent(),
            Value<DateTime?> endDate = const Value.absent(),
            Value<String> notesMarkdown = const Value.absent(),
            Value<DateTime?> cancelledAt = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
          }) =>
              FastsCompanion.insert(
            id: id,
            purpose: purpose,
            startDate: startDate,
            plannedDays: plannedDays,
            endDate: endDate,
            notesMarkdown: notesMarkdown,
            cancelledAt: cancelledAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Fasts, Fast>(table),
                    BaseReferences<_$AppDatabase, Fasts, Fast>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $FastsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Fasts,
    Fast,
    $FastsFilterComposer,
    $FastsOrderingComposer,
    $FastsAnnotationComposer,
    $FastsCreateCompanionBuilder,
    $FastsUpdateCompanionBuilder,
    (Fast, BaseReferences<_$AppDatabase, Fasts, Fast>),
    Fast,
    PrefetchHooks Function()>;
typedef $CommitmentsCreateCompanionBuilder = CommitmentsCompanion Function({
  Value<int> id,
  required String title,
  Value<String> notes,
  required DateTime startsAt,
  Value<bool> hasTime,
  Value<int?> reminderMinutes,
  Value<bool> isDone,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $CommitmentsUpdateCompanionBuilder = CommitmentsCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String> notes,
  Value<DateTime> startsAt,
  Value<bool> hasTime,
  Value<int?> reminderMinutes,
  Value<bool> isDone,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $CommitmentsFilterComposer extends Composer<_$AppDatabase, Commitments> {
  $CommitmentsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startsAt => $composableBuilder(
      column: $table.startsAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hasTime => $composableBuilder(
      column: $table.hasTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderMinutes => $composableBuilder(
      column: $table.reminderMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDone => $composableBuilder(
      column: $table.isDone, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $CommitmentsOrderingComposer
    extends Composer<_$AppDatabase, Commitments> {
  $CommitmentsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startsAt => $composableBuilder(
      column: $table.startsAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hasTime => $composableBuilder(
      column: $table.hasTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderMinutes => $composableBuilder(
      column: $table.reminderMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDone => $composableBuilder(
      column: $table.isDone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $CommitmentsAnnotationComposer
    extends Composer<_$AppDatabase, Commitments> {
  $CommitmentsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<bool> get hasTime =>
      $composableBuilder(column: $table.hasTime, builder: (column) => column);

  GeneratedColumn<int> get reminderMinutes => $composableBuilder(
      column: $table.reminderMinutes, builder: (column) => column);

  GeneratedColumn<bool> get isDone =>
      $composableBuilder(column: $table.isDone, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $CommitmentsTableManager extends RootTableManager<
    _$AppDatabase,
    Commitments,
    Commitment,
    $CommitmentsFilterComposer,
    $CommitmentsOrderingComposer,
    $CommitmentsAnnotationComposer,
    $CommitmentsCreateCompanionBuilder,
    $CommitmentsUpdateCompanionBuilder,
    (Commitment, BaseReferences<_$AppDatabase, Commitments, Commitment>),
    Commitment,
    PrefetchHooks Function()> {
  $CommitmentsTableManager(_$AppDatabase db, Commitments table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CommitmentsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CommitmentsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CommitmentsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<DateTime> startsAt = const Value.absent(),
            Value<bool> hasTime = const Value.absent(),
            Value<int?> reminderMinutes = const Value.absent(),
            Value<bool> isDone = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              CommitmentsCompanion(
            id: id,
            title: title,
            notes: notes,
            startsAt: startsAt,
            hasTime: hasTime,
            reminderMinutes: reminderMinutes,
            isDone: isDone,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String title,
            Value<String> notes = const Value.absent(),
            required DateTime startsAt,
            Value<bool> hasTime = const Value.absent(),
            Value<int?> reminderMinutes = const Value.absent(),
            Value<bool> isDone = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
          }) =>
              CommitmentsCompanion.insert(
            id: id,
            title: title,
            notes: notes,
            startsAt: startsAt,
            hasTime: hasTime,
            reminderMinutes: reminderMinutes,
            isDone: isDone,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Commitments, Commitment>(table),
                    BaseReferences<_$AppDatabase, Commitments, Commitment>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $CommitmentsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Commitments,
    Commitment,
    $CommitmentsFilterComposer,
    $CommitmentsOrderingComposer,
    $CommitmentsAnnotationComposer,
    $CommitmentsCreateCompanionBuilder,
    $CommitmentsUpdateCompanionBuilder,
    (Commitment, BaseReferences<_$AppDatabase, Commitments, Commitment>),
    Commitment,
    PrefetchHooks Function()>;
typedef $LearningsCreateCompanionBuilder = LearningsCompanion Function({
  Value<int> id,
  required DateTime day,
  required String content,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $LearningsUpdateCompanionBuilder = LearningsCompanion Function({
  Value<int> id,
  Value<DateTime> day,
  Value<String> content,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $LearningsFilterComposer extends Composer<_$AppDatabase, Learnings> {
  $LearningsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $LearningsOrderingComposer extends Composer<_$AppDatabase, Learnings> {
  $LearningsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $LearningsAnnotationComposer extends Composer<_$AppDatabase, Learnings> {
  $LearningsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $LearningsTableManager extends RootTableManager<
    _$AppDatabase,
    Learnings,
    Learning,
    $LearningsFilterComposer,
    $LearningsOrderingComposer,
    $LearningsAnnotationComposer,
    $LearningsCreateCompanionBuilder,
    $LearningsUpdateCompanionBuilder,
    (Learning, BaseReferences<_$AppDatabase, Learnings, Learning>),
    Learning,
    PrefetchHooks Function()> {
  $LearningsTableManager(_$AppDatabase db, Learnings table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $LearningsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $LearningsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $LearningsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> day = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              LearningsCompanion(
            id: id,
            day: day,
            content: content,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime day,
            required String content,
            required DateTime createdAt,
            required DateTime updatedAt,
          }) =>
              LearningsCompanion.insert(
            id: id,
            day: day,
            content: content,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Learnings, Learning>(table),
                    BaseReferences<_$AppDatabase, Learnings, Learning>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $LearningsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Learnings,
    Learning,
    $LearningsFilterComposer,
    $LearningsOrderingComposer,
    $LearningsAnnotationComposer,
    $LearningsCreateCompanionBuilder,
    $LearningsUpdateCompanionBuilder,
    (Learning, BaseReferences<_$AppDatabase, Learnings, Learning>),
    Learning,
    PrefetchHooks Function()>;
typedef $ReadingBooksCreateCompanionBuilder = ReadingBooksCompanion Function({
  Value<int> id,
  required String title,
  Value<String> author,
  required int chapterCount,
  Value<int> lastChapter,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $ReadingBooksUpdateCompanionBuilder = ReadingBooksCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String> author,
  Value<int> chapterCount,
  Value<int> lastChapter,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $ReadingBooksReferences
    extends BaseReferences<_$AppDatabase, ReadingBooks, ReadingBook> {
  $ReadingBooksReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<ReadingChapters, List<ReadingChapter>>
      _readingChaptersRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.readingChapters,
              aliasName: 'reading_books__id__reading_chapters__book_id');

  $ReadingChaptersProcessedTableManager get readingChaptersRefs {
    final manager = $ReadingChaptersTableManager($_db, $_db.readingChapters)
        .filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_readingChaptersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $ReadingBooksFilterComposer
    extends Composer<_$AppDatabase, ReadingBooks> {
  $ReadingBooksFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get author => $composableBuilder(
      column: $table.author, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chapterCount => $composableBuilder(
      column: $table.chapterCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastChapter => $composableBuilder(
      column: $table.lastChapter, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> readingChaptersRefs(
      Expression<bool> Function($ReadingChaptersFilterComposer f) f) {
    final $ReadingChaptersFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.readingChapters,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $ReadingChaptersFilterComposer(
              $db: $db,
              $table: $db.readingChapters,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $ReadingBooksOrderingComposer
    extends Composer<_$AppDatabase, ReadingBooks> {
  $ReadingBooksOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get author => $composableBuilder(
      column: $table.author, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapterCount => $composableBuilder(
      column: $table.chapterCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastChapter => $composableBuilder(
      column: $table.lastChapter, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $ReadingBooksAnnotationComposer
    extends Composer<_$AppDatabase, ReadingBooks> {
  $ReadingBooksAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<int> get chapterCount => $composableBuilder(
      column: $table.chapterCount, builder: (column) => column);

  GeneratedColumn<int> get lastChapter => $composableBuilder(
      column: $table.lastChapter, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> readingChaptersRefs<T extends Object>(
      Expression<T> Function($ReadingChaptersAnnotationComposer a) f) {
    final $ReadingChaptersAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.readingChapters,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $ReadingChaptersAnnotationComposer(
              $db: $db,
              $table: $db.readingChapters,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $ReadingBooksTableManager extends RootTableManager<
    _$AppDatabase,
    ReadingBooks,
    ReadingBook,
    $ReadingBooksFilterComposer,
    $ReadingBooksOrderingComposer,
    $ReadingBooksAnnotationComposer,
    $ReadingBooksCreateCompanionBuilder,
    $ReadingBooksUpdateCompanionBuilder,
    (ReadingBook, $ReadingBooksReferences),
    ReadingBook,
    PrefetchHooks Function({bool readingChaptersRefs})> {
  $ReadingBooksTableManager(_$AppDatabase db, ReadingBooks table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ReadingBooksFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ReadingBooksOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ReadingBooksAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> author = const Value.absent(),
            Value<int> chapterCount = const Value.absent(),
            Value<int> lastChapter = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ReadingBooksCompanion(
            id: id,
            title: title,
            author: author,
            chapterCount: chapterCount,
            lastChapter: lastChapter,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String title,
            Value<String> author = const Value.absent(),
            required int chapterCount,
            Value<int> lastChapter = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
          }) =>
              ReadingBooksCompanion.insert(
            id: id,
            title: title,
            author: author,
            chapterCount: chapterCount,
            lastChapter: lastChapter,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<ReadingBooks, ReadingBook>(table),
                    $ReadingBooksReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({readingChaptersRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (readingChaptersRefs) db.readingChapters
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (readingChaptersRefs)
                    await $_getPrefetchedData<ReadingBook, ReadingBooks,
                            ReadingChapter>(
                        currentTable: table,
                        referencedTable: $ReadingBooksReferences
                            ._readingChaptersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $ReadingBooksReferences(db, table, p0)
                                .readingChaptersRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bookId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $ReadingBooksProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    ReadingBooks,
    ReadingBook,
    $ReadingBooksFilterComposer,
    $ReadingBooksOrderingComposer,
    $ReadingBooksAnnotationComposer,
    $ReadingBooksCreateCompanionBuilder,
    $ReadingBooksUpdateCompanionBuilder,
    (ReadingBook, $ReadingBooksReferences),
    ReadingBook,
    PrefetchHooks Function({bool readingChaptersRefs})>;
typedef $ReadingChaptersCreateCompanionBuilder = ReadingChaptersCompanion
    Function({
  Value<int> id,
  required int bookId,
  required int position,
  required String title,
  required String content,
  Value<DateTime?> readAt,
  Value<String> learned,
  Value<DateTime?> learnedAt,
});
typedef $ReadingChaptersUpdateCompanionBuilder = ReadingChaptersCompanion
    Function({
  Value<int> id,
  Value<int> bookId,
  Value<int> position,
  Value<String> title,
  Value<String> content,
  Value<DateTime?> readAt,
  Value<String> learned,
  Value<DateTime?> learnedAt,
});

final class $ReadingChaptersReferences
    extends BaseReferences<_$AppDatabase, ReadingChapters, ReadingChapter> {
  $ReadingChaptersReferences(super.$_db, super.$_table, super.$_typedResult);

  static ReadingBooks _bookIdTable(_$AppDatabase db) => db.readingBooks
      .createAlias('reading_chapters__book_id__reading_books__id');

  $ReadingBooksProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $ReadingBooksTableManager($_db, $_db.readingBooks)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $ReadingChaptersFilterComposer
    extends Composer<_$AppDatabase, ReadingChapters> {
  $ReadingChaptersFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get readAt => $composableBuilder(
      column: $table.readAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get learned => $composableBuilder(
      column: $table.learned, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get learnedAt => $composableBuilder(
      column: $table.learnedAt, builder: (column) => ColumnFilters(column));

  $ReadingBooksFilterComposer get bookId {
    final $ReadingBooksFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.readingBooks,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $ReadingBooksFilterComposer(
              $db: $db,
              $table: $db.readingBooks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $ReadingChaptersOrderingComposer
    extends Composer<_$AppDatabase, ReadingChapters> {
  $ReadingChaptersOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get readAt => $composableBuilder(
      column: $table.readAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get learned => $composableBuilder(
      column: $table.learned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get learnedAt => $composableBuilder(
      column: $table.learnedAt, builder: (column) => ColumnOrderings(column));

  $ReadingBooksOrderingComposer get bookId {
    final $ReadingBooksOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.readingBooks,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $ReadingBooksOrderingComposer(
              $db: $db,
              $table: $db.readingBooks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $ReadingChaptersAnnotationComposer
    extends Composer<_$AppDatabase, ReadingChapters> {
  $ReadingChaptersAnnotationComposer({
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

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);

  GeneratedColumn<String> get learned =>
      $composableBuilder(column: $table.learned, builder: (column) => column);

  GeneratedColumn<DateTime> get learnedAt =>
      $composableBuilder(column: $table.learnedAt, builder: (column) => column);

  $ReadingBooksAnnotationComposer get bookId {
    final $ReadingBooksAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.readingBooks,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $ReadingBooksAnnotationComposer(
              $db: $db,
              $table: $db.readingBooks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $ReadingChaptersTableManager extends RootTableManager<
    _$AppDatabase,
    ReadingChapters,
    ReadingChapter,
    $ReadingChaptersFilterComposer,
    $ReadingChaptersOrderingComposer,
    $ReadingChaptersAnnotationComposer,
    $ReadingChaptersCreateCompanionBuilder,
    $ReadingChaptersUpdateCompanionBuilder,
    (ReadingChapter, $ReadingChaptersReferences),
    ReadingChapter,
    PrefetchHooks Function({bool bookId})> {
  $ReadingChaptersTableManager(_$AppDatabase db, ReadingChapters table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ReadingChaptersFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ReadingChaptersOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ReadingChaptersAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> bookId = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<DateTime?> readAt = const Value.absent(),
            Value<String> learned = const Value.absent(),
            Value<DateTime?> learnedAt = const Value.absent(),
          }) =>
              ReadingChaptersCompanion(
            id: id,
            bookId: bookId,
            position: position,
            title: title,
            content: content,
            readAt: readAt,
            learned: learned,
            learnedAt: learnedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int bookId,
            required int position,
            required String title,
            required String content,
            Value<DateTime?> readAt = const Value.absent(),
            Value<String> learned = const Value.absent(),
            Value<DateTime?> learnedAt = const Value.absent(),
          }) =>
              ReadingChaptersCompanion.insert(
            id: id,
            bookId: bookId,
            position: position,
            title: title,
            content: content,
            readAt: readAt,
            learned: learned,
            learnedAt: learnedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<ReadingChapters, ReadingChapter>(table),
                    $ReadingChaptersReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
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
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable:
                        $ReadingChaptersReferences._bookIdTable(db),
                    referencedColumn:
                        $ReadingChaptersReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $ReadingChaptersProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    ReadingChapters,
    ReadingChapter,
    $ReadingChaptersFilterComposer,
    $ReadingChaptersOrderingComposer,
    $ReadingChaptersAnnotationComposer,
    $ReadingChaptersCreateCompanionBuilder,
    $ReadingChaptersUpdateCompanionBuilder,
    (ReadingChapter, $ReadingChaptersReferences),
    ReadingChapter,
    PrefetchHooks Function({bool bookId})>;
typedef $DictionaryEntriesCreateCompanionBuilder = DictionaryEntriesCompanion
    Function({
  Value<int> id,
  required String spanishWord,
  required String spanishWordSearch,
  required String originalWord,
  required OriginalLanguage language,
  Value<String?> transliteration,
  Value<String?> pronunciation,
  Value<String?> strongNumber,
  required String meaning,
  Value<String?> definition,
});
typedef $DictionaryEntriesUpdateCompanionBuilder = DictionaryEntriesCompanion
    Function({
  Value<int> id,
  Value<String> spanishWord,
  Value<String> spanishWordSearch,
  Value<String> originalWord,
  Value<OriginalLanguage> language,
  Value<String?> transliteration,
  Value<String?> pronunciation,
  Value<String?> strongNumber,
  Value<String> meaning,
  Value<String?> definition,
});

final class $DictionaryEntriesReferences
    extends BaseReferences<_$AppDatabase, DictionaryEntries, DictionaryEntry> {
  $DictionaryEntriesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<DictionaryVerseLinks, List<DictionaryVerseLink>>
      _dictionaryVerseLinksRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.dictionaryVerseLinks,
              aliasName:
                  'dictionary_entries__id__dictionary_verse_links__entry_id');

  $DictionaryVerseLinksProcessedTableManager get dictionaryVerseLinksRefs {
    final manager =
        $DictionaryVerseLinksTableManager($_db, $_db.dictionaryVerseLinks)
            .filter((f) => f.entryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_dictionaryVerseLinksRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $DictionaryEntriesFilterComposer
    extends Composer<_$AppDatabase, DictionaryEntries> {
  $DictionaryEntriesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get spanishWord => $composableBuilder(
      column: $table.spanishWord, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get spanishWordSearch => $composableBuilder(
      column: $table.spanishWordSearch,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get originalWord => $composableBuilder(
      column: $table.originalWord, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<OriginalLanguage, OriginalLanguage, String>
      get language => $composableBuilder(
          column: $table.language,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get transliteration => $composableBuilder(
      column: $table.transliteration,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pronunciation => $composableBuilder(
      column: $table.pronunciation, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get strongNumber => $composableBuilder(
      column: $table.strongNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get meaning => $composableBuilder(
      column: $table.meaning, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get definition => $composableBuilder(
      column: $table.definition, builder: (column) => ColumnFilters(column));

  Expression<bool> dictionaryVerseLinksRefs(
      Expression<bool> Function($DictionaryVerseLinksFilterComposer f) f) {
    final $DictionaryVerseLinksFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.dictionaryVerseLinks,
        getReferencedColumn: (t) => t.entryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $DictionaryVerseLinksFilterComposer(
              $db: $db,
              $table: $db.dictionaryVerseLinks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $DictionaryEntriesOrderingComposer
    extends Composer<_$AppDatabase, DictionaryEntries> {
  $DictionaryEntriesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get spanishWord => $composableBuilder(
      column: $table.spanishWord, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get spanishWordSearch => $composableBuilder(
      column: $table.spanishWordSearch,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get originalWord => $composableBuilder(
      column: $table.originalWord,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get language => $composableBuilder(
      column: $table.language, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transliteration => $composableBuilder(
      column: $table.transliteration,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pronunciation => $composableBuilder(
      column: $table.pronunciation,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get strongNumber => $composableBuilder(
      column: $table.strongNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get meaning => $composableBuilder(
      column: $table.meaning, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get definition => $composableBuilder(
      column: $table.definition, builder: (column) => ColumnOrderings(column));
}

class $DictionaryEntriesAnnotationComposer
    extends Composer<_$AppDatabase, DictionaryEntries> {
  $DictionaryEntriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get spanishWord => $composableBuilder(
      column: $table.spanishWord, builder: (column) => column);

  GeneratedColumn<String> get spanishWordSearch => $composableBuilder(
      column: $table.spanishWordSearch, builder: (column) => column);

  GeneratedColumn<String> get originalWord => $composableBuilder(
      column: $table.originalWord, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OriginalLanguage, String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get transliteration => $composableBuilder(
      column: $table.transliteration, builder: (column) => column);

  GeneratedColumn<String> get pronunciation => $composableBuilder(
      column: $table.pronunciation, builder: (column) => column);

  GeneratedColumn<String> get strongNumber => $composableBuilder(
      column: $table.strongNumber, builder: (column) => column);

  GeneratedColumn<String> get meaning =>
      $composableBuilder(column: $table.meaning, builder: (column) => column);

  GeneratedColumn<String> get definition => $composableBuilder(
      column: $table.definition, builder: (column) => column);

  Expression<T> dictionaryVerseLinksRefs<T extends Object>(
      Expression<T> Function($DictionaryVerseLinksAnnotationComposer a) f) {
    final $DictionaryVerseLinksAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.dictionaryVerseLinks,
        getReferencedColumn: (t) => t.entryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $DictionaryVerseLinksAnnotationComposer(
              $db: $db,
              $table: $db.dictionaryVerseLinks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $DictionaryEntriesTableManager extends RootTableManager<
    _$AppDatabase,
    DictionaryEntries,
    DictionaryEntry,
    $DictionaryEntriesFilterComposer,
    $DictionaryEntriesOrderingComposer,
    $DictionaryEntriesAnnotationComposer,
    $DictionaryEntriesCreateCompanionBuilder,
    $DictionaryEntriesUpdateCompanionBuilder,
    (DictionaryEntry, $DictionaryEntriesReferences),
    DictionaryEntry,
    PrefetchHooks Function({bool dictionaryVerseLinksRefs})> {
  $DictionaryEntriesTableManager(_$AppDatabase db, DictionaryEntries table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DictionaryEntriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DictionaryEntriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DictionaryEntriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> spanishWord = const Value.absent(),
            Value<String> spanishWordSearch = const Value.absent(),
            Value<String> originalWord = const Value.absent(),
            Value<OriginalLanguage> language = const Value.absent(),
            Value<String?> transliteration = const Value.absent(),
            Value<String?> pronunciation = const Value.absent(),
            Value<String?> strongNumber = const Value.absent(),
            Value<String> meaning = const Value.absent(),
            Value<String?> definition = const Value.absent(),
          }) =>
              DictionaryEntriesCompanion(
            id: id,
            spanishWord: spanishWord,
            spanishWordSearch: spanishWordSearch,
            originalWord: originalWord,
            language: language,
            transliteration: transliteration,
            pronunciation: pronunciation,
            strongNumber: strongNumber,
            meaning: meaning,
            definition: definition,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String spanishWord,
            required String spanishWordSearch,
            required String originalWord,
            required OriginalLanguage language,
            Value<String?> transliteration = const Value.absent(),
            Value<String?> pronunciation = const Value.absent(),
            Value<String?> strongNumber = const Value.absent(),
            required String meaning,
            Value<String?> definition = const Value.absent(),
          }) =>
              DictionaryEntriesCompanion.insert(
            id: id,
            spanishWord: spanishWord,
            spanishWordSearch: spanishWordSearch,
            originalWord: originalWord,
            language: language,
            transliteration: transliteration,
            pronunciation: pronunciation,
            strongNumber: strongNumber,
            meaning: meaning,
            definition: definition,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<DictionaryEntries, DictionaryEntry>(table),
                    $DictionaryEntriesReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({dictionaryVerseLinksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (dictionaryVerseLinksRefs) db.dictionaryVerseLinks
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (dictionaryVerseLinksRefs)
                    await $_getPrefetchedData<DictionaryEntry,
                            DictionaryEntries, DictionaryVerseLink>(
                        currentTable: table,
                        referencedTable: $DictionaryEntriesReferences
                            ._dictionaryVerseLinksRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $DictionaryEntriesReferences(db, table, p0)
                                .dictionaryVerseLinksRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.entryId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $DictionaryEntriesProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    DictionaryEntries,
    DictionaryEntry,
    $DictionaryEntriesFilterComposer,
    $DictionaryEntriesOrderingComposer,
    $DictionaryEntriesAnnotationComposer,
    $DictionaryEntriesCreateCompanionBuilder,
    $DictionaryEntriesUpdateCompanionBuilder,
    (DictionaryEntry, $DictionaryEntriesReferences),
    DictionaryEntry,
    PrefetchHooks Function({bool dictionaryVerseLinksRefs})>;
typedef $DictionaryVerseLinksCreateCompanionBuilder
    = DictionaryVerseLinksCompanion Function({
  required int entryId,
  required int verseId,
  Value<int> rowid,
});
typedef $DictionaryVerseLinksUpdateCompanionBuilder
    = DictionaryVerseLinksCompanion Function({
  Value<int> entryId,
  Value<int> verseId,
  Value<int> rowid,
});

final class $DictionaryVerseLinksReferences extends BaseReferences<
    _$AppDatabase, DictionaryVerseLinks, DictionaryVerseLink> {
  $DictionaryVerseLinksReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static DictionaryEntries _entryIdTable(_$AppDatabase db) => db
      .dictionaryEntries
      .createAlias('dictionary_verse_links__entry_id__dictionary_entries__id');

  $DictionaryEntriesProcessedTableManager get entryId {
    final $_column = $_itemColumn<int>('entry_id')!;

    final manager = $DictionaryEntriesTableManager($_db, $_db.dictionaryEntries)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static Verses _verseIdTable(_$AppDatabase db) =>
      db.verses.createAlias('dictionary_verse_links__verse_id__verses__id');

  $VersesProcessedTableManager get verseId {
    final $_column = $_itemColumn<int>('verse_id')!;

    final manager = $VersesTableManager($_db, $_db.verses)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_verseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $DictionaryVerseLinksFilterComposer
    extends Composer<_$AppDatabase, DictionaryVerseLinks> {
  $DictionaryVerseLinksFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $DictionaryEntriesFilterComposer get entryId {
    final $DictionaryEntriesFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.entryId,
        referencedTable: $db.dictionaryEntries,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $DictionaryEntriesFilterComposer(
              $db: $db,
              $table: $db.dictionaryEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $VersesFilterComposer get verseId {
    final $VersesFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.verseId,
        referencedTable: $db.verses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $VersesFilterComposer(
              $db: $db,
              $table: $db.verses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $DictionaryVerseLinksOrderingComposer
    extends Composer<_$AppDatabase, DictionaryVerseLinks> {
  $DictionaryVerseLinksOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $DictionaryEntriesOrderingComposer get entryId {
    final $DictionaryEntriesOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.entryId,
        referencedTable: $db.dictionaryEntries,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $DictionaryEntriesOrderingComposer(
              $db: $db,
              $table: $db.dictionaryEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $VersesOrderingComposer get verseId {
    final $VersesOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.verseId,
        referencedTable: $db.verses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $VersesOrderingComposer(
              $db: $db,
              $table: $db.verses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $DictionaryVerseLinksAnnotationComposer
    extends Composer<_$AppDatabase, DictionaryVerseLinks> {
  $DictionaryVerseLinksAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $DictionaryEntriesAnnotationComposer get entryId {
    final $DictionaryEntriesAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.entryId,
        referencedTable: $db.dictionaryEntries,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $DictionaryEntriesAnnotationComposer(
              $db: $db,
              $table: $db.dictionaryEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $VersesAnnotationComposer get verseId {
    final $VersesAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.verseId,
        referencedTable: $db.verses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $VersesAnnotationComposer(
              $db: $db,
              $table: $db.verses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $DictionaryVerseLinksTableManager extends RootTableManager<
    _$AppDatabase,
    DictionaryVerseLinks,
    DictionaryVerseLink,
    $DictionaryVerseLinksFilterComposer,
    $DictionaryVerseLinksOrderingComposer,
    $DictionaryVerseLinksAnnotationComposer,
    $DictionaryVerseLinksCreateCompanionBuilder,
    $DictionaryVerseLinksUpdateCompanionBuilder,
    (DictionaryVerseLink, $DictionaryVerseLinksReferences),
    DictionaryVerseLink,
    PrefetchHooks Function({bool entryId, bool verseId})> {
  $DictionaryVerseLinksTableManager(
      _$AppDatabase db, DictionaryVerseLinks table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DictionaryVerseLinksFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DictionaryVerseLinksOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DictionaryVerseLinksAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> entryId = const Value.absent(),
            Value<int> verseId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DictionaryVerseLinksCompanion(
            entryId: entryId,
            verseId: verseId,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int entryId,
            required int verseId,
            Value<int> rowid = const Value.absent(),
          }) =>
              DictionaryVerseLinksCompanion.insert(
            entryId: entryId,
            verseId: verseId,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<DictionaryVerseLinks, DictionaryVerseLink>(
                        table),
                    $DictionaryVerseLinksReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({entryId = false, verseId = false}) {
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
                      dynamic>>(state) {
                if (entryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.entryId,
                    referencedTable:
                        $DictionaryVerseLinksReferences._entryIdTable(db),
                    referencedColumn:
                        $DictionaryVerseLinksReferences._entryIdTable(db).id,
                  ) as T;
                }
                if (verseId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.verseId,
                    referencedTable:
                        $DictionaryVerseLinksReferences._verseIdTable(db),
                    referencedColumn:
                        $DictionaryVerseLinksReferences._verseIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $DictionaryVerseLinksProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    DictionaryVerseLinks,
    DictionaryVerseLink,
    $DictionaryVerseLinksFilterComposer,
    $DictionaryVerseLinksOrderingComposer,
    $DictionaryVerseLinksAnnotationComposer,
    $DictionaryVerseLinksCreateCompanionBuilder,
    $DictionaryVerseLinksUpdateCompanionBuilder,
    (DictionaryVerseLink, $DictionaryVerseLinksReferences),
    DictionaryVerseLink,
    PrefetchHooks Function({bool entryId, bool verseId})>;
typedef $CommentaryBookIntrosCreateCompanionBuilder
    = CommentaryBookIntrosCompanion Function({
  Value<int> bookId,
  required String content,
});
typedef $CommentaryBookIntrosUpdateCompanionBuilder
    = CommentaryBookIntrosCompanion Function({
  Value<int> bookId,
  Value<String> content,
});

final class $CommentaryBookIntrosReferences extends BaseReferences<
    _$AppDatabase, CommentaryBookIntros, CommentaryBookIntro> {
  $CommentaryBookIntrosReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static Books _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('commentary_book_intros__book_id__books__id');

  $BooksProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $BooksTableManager($_db, $_db.books)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $CommentaryBookIntrosFilterComposer
    extends Composer<_$AppDatabase, CommentaryBookIntros> {
  $CommentaryBookIntrosFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  $BooksFilterComposer get bookId {
    final $BooksFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $CommentaryBookIntrosOrderingComposer
    extends Composer<_$AppDatabase, CommentaryBookIntros> {
  $CommentaryBookIntrosOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  $BooksOrderingComposer get bookId {
    final $BooksOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $CommentaryBookIntrosAnnotationComposer
    extends Composer<_$AppDatabase, CommentaryBookIntros> {
  $CommentaryBookIntrosAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  $BooksAnnotationComposer get bookId {
    final $BooksAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $CommentaryBookIntrosTableManager extends RootTableManager<
    _$AppDatabase,
    CommentaryBookIntros,
    CommentaryBookIntro,
    $CommentaryBookIntrosFilterComposer,
    $CommentaryBookIntrosOrderingComposer,
    $CommentaryBookIntrosAnnotationComposer,
    $CommentaryBookIntrosCreateCompanionBuilder,
    $CommentaryBookIntrosUpdateCompanionBuilder,
    (CommentaryBookIntro, $CommentaryBookIntrosReferences),
    CommentaryBookIntro,
    PrefetchHooks Function({bool bookId})> {
  $CommentaryBookIntrosTableManager(
      _$AppDatabase db, CommentaryBookIntros table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CommentaryBookIntrosFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CommentaryBookIntrosOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CommentaryBookIntrosAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> bookId = const Value.absent(),
            Value<String> content = const Value.absent(),
          }) =>
              CommentaryBookIntrosCompanion(
            bookId: bookId,
            content: content,
          ),
          createCompanionCallback: ({
            Value<int> bookId = const Value.absent(),
            required String content,
          }) =>
              CommentaryBookIntrosCompanion.insert(
            bookId: bookId,
            content: content,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<CommentaryBookIntros, CommentaryBookIntro>(
                        table),
                    $CommentaryBookIntrosReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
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
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable:
                        $CommentaryBookIntrosReferences._bookIdTable(db),
                    referencedColumn:
                        $CommentaryBookIntrosReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $CommentaryBookIntrosProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    CommentaryBookIntros,
    CommentaryBookIntro,
    $CommentaryBookIntrosFilterComposer,
    $CommentaryBookIntrosOrderingComposer,
    $CommentaryBookIntrosAnnotationComposer,
    $CommentaryBookIntrosCreateCompanionBuilder,
    $CommentaryBookIntrosUpdateCompanionBuilder,
    (CommentaryBookIntro, $CommentaryBookIntrosReferences),
    CommentaryBookIntro,
    PrefetchHooks Function({bool bookId})>;
typedef $CommentaryChaptersCreateCompanionBuilder = CommentaryChaptersCompanion
    Function({
  required int bookId,
  required int chapter,
  required String outline,
  Value<int> rowid,
});
typedef $CommentaryChaptersUpdateCompanionBuilder = CommentaryChaptersCompanion
    Function({
  Value<int> bookId,
  Value<int> chapter,
  Value<String> outline,
  Value<int> rowid,
});

final class $CommentaryChaptersReferences extends BaseReferences<_$AppDatabase,
    CommentaryChapters, CommentaryChapter> {
  $CommentaryChaptersReferences(super.$_db, super.$_table, super.$_typedResult);

  static Books _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('commentary_chapters__book_id__books__id');

  $BooksProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $BooksTableManager($_db, $_db.books)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $CommentaryChaptersFilterComposer
    extends Composer<_$AppDatabase, CommentaryChapters> {
  $CommentaryChaptersFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get chapter => $composableBuilder(
      column: $table.chapter, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get outline => $composableBuilder(
      column: $table.outline, builder: (column) => ColumnFilters(column));

  $BooksFilterComposer get bookId {
    final $BooksFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $CommentaryChaptersOrderingComposer
    extends Composer<_$AppDatabase, CommentaryChapters> {
  $CommentaryChaptersOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get chapter => $composableBuilder(
      column: $table.chapter, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get outline => $composableBuilder(
      column: $table.outline, builder: (column) => ColumnOrderings(column));

  $BooksOrderingComposer get bookId {
    final $BooksOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $CommentaryChaptersAnnotationComposer
    extends Composer<_$AppDatabase, CommentaryChapters> {
  $CommentaryChaptersAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<String> get outline =>
      $composableBuilder(column: $table.outline, builder: (column) => column);

  $BooksAnnotationComposer get bookId {
    final $BooksAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $CommentaryChaptersTableManager extends RootTableManager<
    _$AppDatabase,
    CommentaryChapters,
    CommentaryChapter,
    $CommentaryChaptersFilterComposer,
    $CommentaryChaptersOrderingComposer,
    $CommentaryChaptersAnnotationComposer,
    $CommentaryChaptersCreateCompanionBuilder,
    $CommentaryChaptersUpdateCompanionBuilder,
    (CommentaryChapter, $CommentaryChaptersReferences),
    CommentaryChapter,
    PrefetchHooks Function({bool bookId})> {
  $CommentaryChaptersTableManager(_$AppDatabase db, CommentaryChapters table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CommentaryChaptersFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CommentaryChaptersOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CommentaryChaptersAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> bookId = const Value.absent(),
            Value<int> chapter = const Value.absent(),
            Value<String> outline = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CommentaryChaptersCompanion(
            bookId: bookId,
            chapter: chapter,
            outline: outline,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int bookId,
            required int chapter,
            required String outline,
            Value<int> rowid = const Value.absent(),
          }) =>
              CommentaryChaptersCompanion.insert(
            bookId: bookId,
            chapter: chapter,
            outline: outline,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<CommentaryChapters, CommentaryChapter>(table),
                    $CommentaryChaptersReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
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
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable:
                        $CommentaryChaptersReferences._bookIdTable(db),
                    referencedColumn:
                        $CommentaryChaptersReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $CommentaryChaptersProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    CommentaryChapters,
    CommentaryChapter,
    $CommentaryChaptersFilterComposer,
    $CommentaryChaptersOrderingComposer,
    $CommentaryChaptersAnnotationComposer,
    $CommentaryChaptersCreateCompanionBuilder,
    $CommentaryChaptersUpdateCompanionBuilder,
    (CommentaryChapter, $CommentaryChaptersReferences),
    CommentaryChapter,
    PrefetchHooks Function({bool bookId})>;
typedef $CommentarySectionsCreateCompanionBuilder = CommentarySectionsCompanion
    Function({
  Value<int> id,
  required int bookId,
  required int chapter,
  required int verseStart,
  required int verseEnd,
  required String content,
});
typedef $CommentarySectionsUpdateCompanionBuilder = CommentarySectionsCompanion
    Function({
  Value<int> id,
  Value<int> bookId,
  Value<int> chapter,
  Value<int> verseStart,
  Value<int> verseEnd,
  Value<String> content,
});

final class $CommentarySectionsReferences extends BaseReferences<_$AppDatabase,
    CommentarySections, CommentarySection> {
  $CommentarySectionsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Books _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('commentary_sections__book_id__books__id');

  $BooksProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $BooksTableManager($_db, $_db.books)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $CommentarySectionsFilterComposer
    extends Composer<_$AppDatabase, CommentarySections> {
  $CommentarySectionsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chapter => $composableBuilder(
      column: $table.chapter, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get verseStart => $composableBuilder(
      column: $table.verseStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get verseEnd => $composableBuilder(
      column: $table.verseEnd, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  $BooksFilterComposer get bookId {
    final $BooksFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $CommentarySectionsOrderingComposer
    extends Composer<_$AppDatabase, CommentarySections> {
  $CommentarySectionsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapter => $composableBuilder(
      column: $table.chapter, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get verseStart => $composableBuilder(
      column: $table.verseStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get verseEnd => $composableBuilder(
      column: $table.verseEnd, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  $BooksOrderingComposer get bookId {
    final $BooksOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $CommentarySectionsAnnotationComposer
    extends Composer<_$AppDatabase, CommentarySections> {
  $CommentarySectionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<int> get verseStart => $composableBuilder(
      column: $table.verseStart, builder: (column) => column);

  GeneratedColumn<int> get verseEnd =>
      $composableBuilder(column: $table.verseEnd, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  $BooksAnnotationComposer get bookId {
    final $BooksAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $BooksAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $CommentarySectionsTableManager extends RootTableManager<
    _$AppDatabase,
    CommentarySections,
    CommentarySection,
    $CommentarySectionsFilterComposer,
    $CommentarySectionsOrderingComposer,
    $CommentarySectionsAnnotationComposer,
    $CommentarySectionsCreateCompanionBuilder,
    $CommentarySectionsUpdateCompanionBuilder,
    (CommentarySection, $CommentarySectionsReferences),
    CommentarySection,
    PrefetchHooks Function({bool bookId})> {
  $CommentarySectionsTableManager(_$AppDatabase db, CommentarySections table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CommentarySectionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CommentarySectionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CommentarySectionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> bookId = const Value.absent(),
            Value<int> chapter = const Value.absent(),
            Value<int> verseStart = const Value.absent(),
            Value<int> verseEnd = const Value.absent(),
            Value<String> content = const Value.absent(),
          }) =>
              CommentarySectionsCompanion(
            id: id,
            bookId: bookId,
            chapter: chapter,
            verseStart: verseStart,
            verseEnd: verseEnd,
            content: content,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int bookId,
            required int chapter,
            required int verseStart,
            required int verseEnd,
            required String content,
          }) =>
              CommentarySectionsCompanion.insert(
            id: id,
            bookId: bookId,
            chapter: chapter,
            verseStart: verseStart,
            verseEnd: verseEnd,
            content: content,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<CommentarySections, CommentarySection>(table),
                    $CommentarySectionsReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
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
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable:
                        $CommentarySectionsReferences._bookIdTable(db),
                    referencedColumn:
                        $CommentarySectionsReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $CommentarySectionsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    CommentarySections,
    CommentarySection,
    $CommentarySectionsFilterComposer,
    $CommentarySectionsOrderingComposer,
    $CommentarySectionsAnnotationComposer,
    $CommentarySectionsCreateCompanionBuilder,
    $CommentarySectionsUpdateCompanionBuilder,
    (CommentarySection, $CommentarySectionsReferences),
    CommentarySection,
    PrefetchHooks Function({bool bookId})>;
typedef $AppMetaCreateCompanionBuilder = AppMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $AppMetaUpdateCompanionBuilder = AppMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $AppMetaFilterComposer extends Composer<_$AppDatabase, AppMeta> {
  $AppMetaFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $AppMetaOrderingComposer extends Composer<_$AppDatabase, AppMeta> {
  $AppMetaOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $AppMetaAnnotationComposer extends Composer<_$AppDatabase, AppMeta> {
  $AppMetaAnnotationComposer({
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

class $AppMetaTableManager extends RootTableManager<
    _$AppDatabase,
    AppMeta,
    AppMetaEntry,
    $AppMetaFilterComposer,
    $AppMetaOrderingComposer,
    $AppMetaAnnotationComposer,
    $AppMetaCreateCompanionBuilder,
    $AppMetaUpdateCompanionBuilder,
    (AppMetaEntry, BaseReferences<_$AppDatabase, AppMeta, AppMetaEntry>),
    AppMetaEntry,
    PrefetchHooks Function()> {
  $AppMetaTableManager(_$AppDatabase db, AppMeta table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AppMetaFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AppMetaOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AppMetaAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AppMetaCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              AppMetaCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<AppMeta, AppMetaEntry>(table),
                    BaseReferences<_$AppDatabase, AppMeta, AppMetaEntry>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $AppMetaProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    AppMeta,
    AppMetaEntry,
    $AppMetaFilterComposer,
    $AppMetaOrderingComposer,
    $AppMetaAnnotationComposer,
    $AppMetaCreateCompanionBuilder,
    $AppMetaUpdateCompanionBuilder,
    (AppMetaEntry, BaseReferences<_$AppDatabase, AppMeta, AppMetaEntry>),
    AppMetaEntry,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $BooksTableManager get books => $BooksTableManager(_db, _db.books);
  $SectionsTableManager get sections =>
      $SectionsTableManager(_db, _db.sections);
  $NotesTableManager get notes => $NotesTableManager(_db, _db.notes);
  $NoteReferencesTableManager get noteReferences =>
      $NoteReferencesTableManager(_db, _db.noteReferences);
  $VersesTableManager get verses => $VersesTableManager(_db, _db.verses);
  $HighlightsTableManager get highlights =>
      $HighlightsTableManager(_db, _db.highlights);
  $FavoritesTableManager get favorites =>
      $FavoritesTableManager(_db, _db.favorites);
  $PrayerRequestsTableManager get prayerRequests =>
      $PrayerRequestsTableManager(_db, _db.prayerRequests);
  $PrayerReferencesTableManager get prayerReferences =>
      $PrayerReferencesTableManager(_db, _db.prayerReferences);
  $FastsTableManager get fasts => $FastsTableManager(_db, _db.fasts);
  $CommitmentsTableManager get commitments =>
      $CommitmentsTableManager(_db, _db.commitments);
  $LearningsTableManager get learnings =>
      $LearningsTableManager(_db, _db.learnings);
  $ReadingBooksTableManager get readingBooks =>
      $ReadingBooksTableManager(_db, _db.readingBooks);
  $ReadingChaptersTableManager get readingChapters =>
      $ReadingChaptersTableManager(_db, _db.readingChapters);
  $DictionaryEntriesTableManager get dictionaryEntries =>
      $DictionaryEntriesTableManager(_db, _db.dictionaryEntries);
  $DictionaryVerseLinksTableManager get dictionaryVerseLinks =>
      $DictionaryVerseLinksTableManager(_db, _db.dictionaryVerseLinks);
  $CommentaryBookIntrosTableManager get commentaryBookIntros =>
      $CommentaryBookIntrosTableManager(_db, _db.commentaryBookIntros);
  $CommentaryChaptersTableManager get commentaryChapters =>
      $CommentaryChaptersTableManager(_db, _db.commentaryChapters);
  $CommentarySectionsTableManager get commentarySections =>
      $CommentarySectionsTableManager(_db, _db.commentarySections);
  $AppMetaTableManager get appMeta => $AppMetaTableManager(_db, _db.appMeta);
}

class BookSectionsWithNoteCountResult {
  final int sectionId;
  final int bookId;
  final String bookName;
  final Testament testament;
  final int noteCount;
  BookSectionsWithNoteCountResult({
    required this.sectionId,
    required this.bookId,
    required this.bookName,
    required this.testament,
    required this.noteCount,
  });
}

class CustomSectionsWithNoteCountResult {
  final int sectionId;
  final String? name;
  final DateTime createdAt;
  final int noteCount;
  CustomSectionsWithNoteCountResult({
    required this.sectionId,
    this.name,
    required this.createdAt,
    required this.noteCount,
  });
}
