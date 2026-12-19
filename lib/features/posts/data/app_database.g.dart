// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PostsTable extends Posts with TableInfo<$PostsTable, Post> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PostsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _protocolVersionMeta = const VerificationMeta(
    'protocolVersion',
  );
  @override
  late final GeneratedColumn<int> protocolVersion = GeneratedColumn<int>(
    'protocol_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _authorKeyMeta = const VerificationMeta(
    'authorKey',
  );
  @override
  late final GeneratedColumn<String> authorKey = GeneratedColumn<String>(
    'author_key',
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<int> category = GeneratedColumn<int>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _urgentMeta = const VerificationMeta('urgent');
  @override
  late final GeneratedColumn<bool> urgent = GeneratedColumn<bool>(
    'urgent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("urgent" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _signatureMeta = const VerificationMeta(
    'signature',
  );
  @override
  late final GeneratedColumn<Uint8List> signature = GeneratedColumn<Uint8List>(
    'signature',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<int> receivedAt = GeneratedColumn<int>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<int> source = GeneratedColumn<int>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _imageHashMeta = const VerificationMeta(
    'imageHash',
  );
  @override
  late final GeneratedColumn<Uint8List> imageHash = GeneratedColumn<Uint8List>(
    'image_hash',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageThumbMeta = const VerificationMeta(
    'imageThumb',
  );
  @override
  late final GeneratedColumn<Uint8List> imageThumb = GeneratedColumn<Uint8List>(
    'image_thumb',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageWMeta = const VerificationMeta('imageW');
  @override
  late final GeneratedColumn<int> imageW = GeneratedColumn<int>(
    'image_w',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageHMeta = const VerificationMeta('imageH');
  @override
  late final GeneratedColumn<int> imageH = GeneratedColumn<int>(
    'image_h',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageMimeMeta = const VerificationMeta(
    'imageMime',
  );
  @override
  late final GeneratedColumn<String> imageMime = GeneratedColumn<String>(
    'image_mime',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    protocolVersion,
    authorKey,
    authorName,
    category,
    title,
    body,
    urgent,
    createdAt,
    expiresAt,
    signature,
    receivedAt,
    source,
    hidden,
    deleted,
    imageHash,
    imageThumb,
    imageW,
    imageH,
    imageMime,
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
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('protocol_version')) {
      context.handle(
        _protocolVersionMeta,
        protocolVersion.isAcceptableOrUnknown(
          data['protocol_version']!,
          _protocolVersionMeta,
        ),
      );
    }
    if (data.containsKey('author_key')) {
      context.handle(
        _authorKeyMeta,
        authorKey.isAcceptableOrUnknown(data['author_key']!, _authorKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_authorKeyMeta);
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
      );
    } else if (isInserting) {
      context.missing(_authorNameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('urgent')) {
      context.handle(
        _urgentMeta,
        urgent.isAcceptableOrUnknown(data['urgent']!, _urgentMeta),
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
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('signature')) {
      context.handle(
        _signatureMeta,
        signature.isAcceptableOrUnknown(data['signature']!, _signatureMeta),
      );
    } else if (isInserting) {
      context.missing(_signatureMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('image_hash')) {
      context.handle(
        _imageHashMeta,
        imageHash.isAcceptableOrUnknown(data['image_hash']!, _imageHashMeta),
      );
    }
    if (data.containsKey('image_thumb')) {
      context.handle(
        _imageThumbMeta,
        imageThumb.isAcceptableOrUnknown(data['image_thumb']!, _imageThumbMeta),
      );
    }
    if (data.containsKey('image_w')) {
      context.handle(
        _imageWMeta,
        imageW.isAcceptableOrUnknown(data['image_w']!, _imageWMeta),
      );
    }
    if (data.containsKey('image_h')) {
      context.handle(
        _imageHMeta,
        imageH.isAcceptableOrUnknown(data['image_h']!, _imageHMeta),
      );
    }
    if (data.containsKey('image_mime')) {
      context.handle(
        _imageMimeMeta,
        imageMime.isAcceptableOrUnknown(data['image_mime']!, _imageMimeMeta),
      );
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
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      protocolVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}protocol_version'],
      )!,
      authorKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_key'],
      )!,
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      urgent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}urgent'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expires_at'],
      )!,
      signature: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}signature'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received_at'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source'],
      )!,
      hidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidden'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      imageHash: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}image_hash'],
      ),
      imageThumb: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}image_thumb'],
      ),
      imageW: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}image_w'],
      ),
      imageH: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}image_h'],
      ),
      imageMime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_mime'],
      ),
    );
  }

  @override
  $PostsTable createAlias(String alias) {
    return $PostsTable(attachedDatabase, alias);
  }
}

class Post extends DataClass implements Insertable<Post> {
  final String id;
  final int protocolVersion;
  final String authorKey;
  final String authorName;
  final int category;
  final String? title;
  final String body;
  final bool urgent;
  final int createdAt;
  final int expiresAt;
  final Uint8List signature;
  final int receivedAt;
  final int source;
  final bool hidden;
  final bool deleted;
  final Uint8List? imageHash;
  final Uint8List? imageThumb;
  final int? imageW;
  final int? imageH;
  final String? imageMime;
  const Post({
    required this.id,
    required this.protocolVersion,
    required this.authorKey,
    required this.authorName,
    required this.category,
    this.title,
    required this.body,
    required this.urgent,
    required this.createdAt,
    required this.expiresAt,
    required this.signature,
    required this.receivedAt,
    required this.source,
    required this.hidden,
    required this.deleted,
    this.imageHash,
    this.imageThumb,
    this.imageW,
    this.imageH,
    this.imageMime,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['protocol_version'] = Variable<int>(protocolVersion);
    map['author_key'] = Variable<String>(authorKey);
    map['author_name'] = Variable<String>(authorName);
    map['category'] = Variable<int>(category);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['body'] = Variable<String>(body);
    map['urgent'] = Variable<bool>(urgent);
    map['created_at'] = Variable<int>(createdAt);
    map['expires_at'] = Variable<int>(expiresAt);
    map['signature'] = Variable<Uint8List>(signature);
    map['received_at'] = Variable<int>(receivedAt);
    map['source'] = Variable<int>(source);
    map['hidden'] = Variable<bool>(hidden);
    map['deleted'] = Variable<bool>(deleted);
    if (!nullToAbsent || imageHash != null) {
      map['image_hash'] = Variable<Uint8List>(imageHash);
    }
    if (!nullToAbsent || imageThumb != null) {
      map['image_thumb'] = Variable<Uint8List>(imageThumb);
    }
    if (!nullToAbsent || imageW != null) {
      map['image_w'] = Variable<int>(imageW);
    }
    if (!nullToAbsent || imageH != null) {
      map['image_h'] = Variable<int>(imageH);
    }
    if (!nullToAbsent || imageMime != null) {
      map['image_mime'] = Variable<String>(imageMime);
    }
    return map;
  }

  PostsCompanion toCompanion(bool nullToAbsent) {
    return PostsCompanion(
      id: Value(id),
      protocolVersion: Value(protocolVersion),
      authorKey: Value(authorKey),
      authorName: Value(authorName),
      category: Value(category),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      body: Value(body),
      urgent: Value(urgent),
      createdAt: Value(createdAt),
      expiresAt: Value(expiresAt),
      signature: Value(signature),
      receivedAt: Value(receivedAt),
      source: Value(source),
      hidden: Value(hidden),
      deleted: Value(deleted),
      imageHash: imageHash == null && nullToAbsent
          ? const Value.absent()
          : Value(imageHash),
      imageThumb: imageThumb == null && nullToAbsent
          ? const Value.absent()
          : Value(imageThumb),
      imageW: imageW == null && nullToAbsent
          ? const Value.absent()
          : Value(imageW),
      imageH: imageH == null && nullToAbsent
          ? const Value.absent()
          : Value(imageH),
      imageMime: imageMime == null && nullToAbsent
          ? const Value.absent()
          : Value(imageMime),
    );
  }

  factory Post.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Post(
      id: serializer.fromJson<String>(json['id']),
      protocolVersion: serializer.fromJson<int>(json['protocolVersion']),
      authorKey: serializer.fromJson<String>(json['authorKey']),
      authorName: serializer.fromJson<String>(json['authorName']),
      category: serializer.fromJson<int>(json['category']),
      title: serializer.fromJson<String?>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      urgent: serializer.fromJson<bool>(json['urgent']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      expiresAt: serializer.fromJson<int>(json['expiresAt']),
      signature: serializer.fromJson<Uint8List>(json['signature']),
      receivedAt: serializer.fromJson<int>(json['receivedAt']),
      source: serializer.fromJson<int>(json['source']),
      hidden: serializer.fromJson<bool>(json['hidden']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      imageHash: serializer.fromJson<Uint8List?>(json['imageHash']),
      imageThumb: serializer.fromJson<Uint8List?>(json['imageThumb']),
      imageW: serializer.fromJson<int?>(json['imageW']),
      imageH: serializer.fromJson<int?>(json['imageH']),
      imageMime: serializer.fromJson<String?>(json['imageMime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'protocolVersion': serializer.toJson<int>(protocolVersion),
      'authorKey': serializer.toJson<String>(authorKey),
      'authorName': serializer.toJson<String>(authorName),
      'category': serializer.toJson<int>(category),
      'title': serializer.toJson<String?>(title),
      'body': serializer.toJson<String>(body),
      'urgent': serializer.toJson<bool>(urgent),
      'createdAt': serializer.toJson<int>(createdAt),
      'expiresAt': serializer.toJson<int>(expiresAt),
      'signature': serializer.toJson<Uint8List>(signature),
      'receivedAt': serializer.toJson<int>(receivedAt),
      'source': serializer.toJson<int>(source),
      'hidden': serializer.toJson<bool>(hidden),
      'deleted': serializer.toJson<bool>(deleted),
      'imageHash': serializer.toJson<Uint8List?>(imageHash),
      'imageThumb': serializer.toJson<Uint8List?>(imageThumb),
      'imageW': serializer.toJson<int?>(imageW),
      'imageH': serializer.toJson<int?>(imageH),
      'imageMime': serializer.toJson<String?>(imageMime),
    };
  }

  Post copyWith({
    String? id,
    int? protocolVersion,
    String? authorKey,
    String? authorName,
    int? category,
    Value<String?> title = const Value.absent(),
    String? body,
    bool? urgent,
    int? createdAt,
    int? expiresAt,
    Uint8List? signature,
    int? receivedAt,
    int? source,
    bool? hidden,
    bool? deleted,
    Value<Uint8List?> imageHash = const Value.absent(),
    Value<Uint8List?> imageThumb = const Value.absent(),
    Value<int?> imageW = const Value.absent(),
    Value<int?> imageH = const Value.absent(),
    Value<String?> imageMime = const Value.absent(),
  }) => Post(
    id: id ?? this.id,
    protocolVersion: protocolVersion ?? this.protocolVersion,
    authorKey: authorKey ?? this.authorKey,
    authorName: authorName ?? this.authorName,
    category: category ?? this.category,
    title: title.present ? title.value : this.title,
    body: body ?? this.body,
    urgent: urgent ?? this.urgent,
    createdAt: createdAt ?? this.createdAt,
    expiresAt: expiresAt ?? this.expiresAt,
    signature: signature ?? this.signature,
    receivedAt: receivedAt ?? this.receivedAt,
    source: source ?? this.source,
    hidden: hidden ?? this.hidden,
    deleted: deleted ?? this.deleted,
    imageHash: imageHash.present ? imageHash.value : this.imageHash,
    imageThumb: imageThumb.present ? imageThumb.value : this.imageThumb,
    imageW: imageW.present ? imageW.value : this.imageW,
    imageH: imageH.present ? imageH.value : this.imageH,
    imageMime: imageMime.present ? imageMime.value : this.imageMime,
  );
  Post copyWithCompanion(PostsCompanion data) {
    return Post(
      id: data.id.present ? data.id.value : this.id,
      protocolVersion: data.protocolVersion.present
          ? data.protocolVersion.value
          : this.protocolVersion,
      authorKey: data.authorKey.present ? data.authorKey.value : this.authorKey,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      category: data.category.present ? data.category.value : this.category,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      urgent: data.urgent.present ? data.urgent.value : this.urgent,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      signature: data.signature.present ? data.signature.value : this.signature,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      source: data.source.present ? data.source.value : this.source,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      imageHash: data.imageHash.present ? data.imageHash.value : this.imageHash,
      imageThumb: data.imageThumb.present
          ? data.imageThumb.value
          : this.imageThumb,
      imageW: data.imageW.present ? data.imageW.value : this.imageW,
      imageH: data.imageH.present ? data.imageH.value : this.imageH,
      imageMime: data.imageMime.present ? data.imageMime.value : this.imageMime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Post(')
          ..write('id: $id, ')
          ..write('protocolVersion: $protocolVersion, ')
          ..write('authorKey: $authorKey, ')
          ..write('authorName: $authorName, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('urgent: $urgent, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('signature: $signature, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('source: $source, ')
          ..write('hidden: $hidden, ')
          ..write('deleted: $deleted, ')
          ..write('imageHash: $imageHash, ')
          ..write('imageThumb: $imageThumb, ')
          ..write('imageW: $imageW, ')
          ..write('imageH: $imageH, ')
          ..write('imageMime: $imageMime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    protocolVersion,
    authorKey,
    authorName,
    category,
    title,
    body,
    urgent,
    createdAt,
    expiresAt,
    $driftBlobEquality.hash(signature),
    receivedAt,
    source,
    hidden,
    deleted,
    $driftBlobEquality.hash(imageHash),
    $driftBlobEquality.hash(imageThumb),
    imageW,
    imageH,
    imageMime,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Post &&
          other.id == this.id &&
          other.protocolVersion == this.protocolVersion &&
          other.authorKey == this.authorKey &&
          other.authorName == this.authorName &&
          other.category == this.category &&
          other.title == this.title &&
          other.body == this.body &&
          other.urgent == this.urgent &&
          other.createdAt == this.createdAt &&
          other.expiresAt == this.expiresAt &&
          $driftBlobEquality.equals(other.signature, this.signature) &&
          other.receivedAt == this.receivedAt &&
          other.source == this.source &&
          other.hidden == this.hidden &&
          other.deleted == this.deleted &&
          $driftBlobEquality.equals(other.imageHash, this.imageHash) &&
          $driftBlobEquality.equals(other.imageThumb, this.imageThumb) &&
          other.imageW == this.imageW &&
          other.imageH == this.imageH &&
          other.imageMime == this.imageMime);
}

class PostsCompanion extends UpdateCompanion<Post> {
  final Value<String> id;
  final Value<int> protocolVersion;
  final Value<String> authorKey;
  final Value<String> authorName;
  final Value<int> category;
  final Value<String?> title;
  final Value<String> body;
  final Value<bool> urgent;
  final Value<int> createdAt;
  final Value<int> expiresAt;
  final Value<Uint8List> signature;
  final Value<int> receivedAt;
  final Value<int> source;
  final Value<bool> hidden;
  final Value<bool> deleted;
  final Value<Uint8List?> imageHash;
  final Value<Uint8List?> imageThumb;
  final Value<int?> imageW;
  final Value<int?> imageH;
  final Value<String?> imageMime;
  final Value<int> rowid;
  const PostsCompanion({
    this.id = const Value.absent(),
    this.protocolVersion = const Value.absent(),
    this.authorKey = const Value.absent(),
    this.authorName = const Value.absent(),
    this.category = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.urgent = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.signature = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.source = const Value.absent(),
    this.hidden = const Value.absent(),
    this.deleted = const Value.absent(),
    this.imageHash = const Value.absent(),
    this.imageThumb = const Value.absent(),
    this.imageW = const Value.absent(),
    this.imageH = const Value.absent(),
    this.imageMime = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PostsCompanion.insert({
    required String id,
    this.protocolVersion = const Value.absent(),
    required String authorKey,
    required String authorName,
    required int category,
    this.title = const Value.absent(),
    required String body,
    this.urgent = const Value.absent(),
    required int createdAt,
    required int expiresAt,
    required Uint8List signature,
    required int receivedAt,
    required int source,
    this.hidden = const Value.absent(),
    this.deleted = const Value.absent(),
    this.imageHash = const Value.absent(),
    this.imageThumb = const Value.absent(),
    this.imageW = const Value.absent(),
    this.imageH = const Value.absent(),
    this.imageMime = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       authorKey = Value(authorKey),
       authorName = Value(authorName),
       category = Value(category),
       body = Value(body),
       createdAt = Value(createdAt),
       expiresAt = Value(expiresAt),
       signature = Value(signature),
       receivedAt = Value(receivedAt),
       source = Value(source);
  static Insertable<Post> custom({
    Expression<String>? id,
    Expression<int>? protocolVersion,
    Expression<String>? authorKey,
    Expression<String>? authorName,
    Expression<int>? category,
    Expression<String>? title,
    Expression<String>? body,
    Expression<bool>? urgent,
    Expression<int>? createdAt,
    Expression<int>? expiresAt,
    Expression<Uint8List>? signature,
    Expression<int>? receivedAt,
    Expression<int>? source,
    Expression<bool>? hidden,
    Expression<bool>? deleted,
    Expression<Uint8List>? imageHash,
    Expression<Uint8List>? imageThumb,
    Expression<int>? imageW,
    Expression<int>? imageH,
    Expression<String>? imageMime,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (protocolVersion != null) 'protocol_version': protocolVersion,
      if (authorKey != null) 'author_key': authorKey,
      if (authorName != null) 'author_name': authorName,
      if (category != null) 'category': category,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (urgent != null) 'urgent': urgent,
      if (createdAt != null) 'created_at': createdAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (signature != null) 'signature': signature,
      if (receivedAt != null) 'received_at': receivedAt,
      if (source != null) 'source': source,
      if (hidden != null) 'hidden': hidden,
      if (deleted != null) 'deleted': deleted,
      if (imageHash != null) 'image_hash': imageHash,
      if (imageThumb != null) 'image_thumb': imageThumb,
      if (imageW != null) 'image_w': imageW,
      if (imageH != null) 'image_h': imageH,
      if (imageMime != null) 'image_mime': imageMime,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PostsCompanion copyWith({
    Value<String>? id,
    Value<int>? protocolVersion,
    Value<String>? authorKey,
    Value<String>? authorName,
    Value<int>? category,
    Value<String?>? title,
    Value<String>? body,
    Value<bool>? urgent,
    Value<int>? createdAt,
    Value<int>? expiresAt,
    Value<Uint8List>? signature,
    Value<int>? receivedAt,
    Value<int>? source,
    Value<bool>? hidden,
    Value<bool>? deleted,
    Value<Uint8List?>? imageHash,
    Value<Uint8List?>? imageThumb,
    Value<int?>? imageW,
    Value<int?>? imageH,
    Value<String?>? imageMime,
    Value<int>? rowid,
  }) {
    return PostsCompanion(
      id: id ?? this.id,
      protocolVersion: protocolVersion ?? this.protocolVersion,
      authorKey: authorKey ?? this.authorKey,
      authorName: authorName ?? this.authorName,
      category: category ?? this.category,
      title: title ?? this.title,
      body: body ?? this.body,
      urgent: urgent ?? this.urgent,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      signature: signature ?? this.signature,
      receivedAt: receivedAt ?? this.receivedAt,
      source: source ?? this.source,
      hidden: hidden ?? this.hidden,
      deleted: deleted ?? this.deleted,
      imageHash: imageHash ?? this.imageHash,
      imageThumb: imageThumb ?? this.imageThumb,
      imageW: imageW ?? this.imageW,
      imageH: imageH ?? this.imageH,
      imageMime: imageMime ?? this.imageMime,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (protocolVersion.present) {
      map['protocol_version'] = Variable<int>(protocolVersion.value);
    }
    if (authorKey.present) {
      map['author_key'] = Variable<String>(authorKey.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (category.present) {
      map['category'] = Variable<int>(category.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (urgent.present) {
      map['urgent'] = Variable<bool>(urgent.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (signature.present) {
      map['signature'] = Variable<Uint8List>(signature.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<int>(receivedAt.value);
    }
    if (source.present) {
      map['source'] = Variable<int>(source.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (imageHash.present) {
      map['image_hash'] = Variable<Uint8List>(imageHash.value);
    }
    if (imageThumb.present) {
      map['image_thumb'] = Variable<Uint8List>(imageThumb.value);
    }
    if (imageW.present) {
      map['image_w'] = Variable<int>(imageW.value);
    }
    if (imageH.present) {
      map['image_h'] = Variable<int>(imageH.value);
    }
    if (imageMime.present) {
      map['image_mime'] = Variable<String>(imageMime.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PostsCompanion(')
          ..write('id: $id, ')
          ..write('protocolVersion: $protocolVersion, ')
          ..write('authorKey: $authorKey, ')
          ..write('authorName: $authorName, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('urgent: $urgent, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('signature: $signature, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('source: $source, ')
          ..write('hidden: $hidden, ')
          ..write('deleted: $deleted, ')
          ..write('imageHash: $imageHash, ')
          ..write('imageThumb: $imageThumb, ')
          ..write('imageW: $imageW, ')
          ..write('imageH: $imageH, ')
          ..write('imageMime: $imageMime, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TombstonesTable extends Tombstones
    with TableInfo<$TombstonesTable, Tombstone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TombstonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _postIdMeta = const VerificationMeta('postId');
  @override
  late final GeneratedColumn<String> postId = GeneratedColumn<String>(
    'post_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _protocolVersionMeta = const VerificationMeta(
    'protocolVersion',
  );
  @override
  late final GeneratedColumn<int> protocolVersion = GeneratedColumn<int>(
    'protocol_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _authorKeyMeta = const VerificationMeta(
    'authorKey',
  );
  @override
  late final GeneratedColumn<String> authorKey = GeneratedColumn<String>(
    'author_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _signatureMeta = const VerificationMeta(
    'signature',
  );
  @override
  late final GeneratedColumn<Uint8List> signature = GeneratedColumn<Uint8List>(
    'signature',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    postId,
    protocolVersion,
    authorKey,
    deletedAt,
    expiresAt,
    signature,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tombstones';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tombstone> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('post_id')) {
      context.handle(
        _postIdMeta,
        postId.isAcceptableOrUnknown(data['post_id']!, _postIdMeta),
      );
    } else if (isInserting) {
      context.missing(_postIdMeta);
    }
    if (data.containsKey('protocol_version')) {
      context.handle(
        _protocolVersionMeta,
        protocolVersion.isAcceptableOrUnknown(
          data['protocol_version']!,
          _protocolVersionMeta,
        ),
      );
    }
    if (data.containsKey('author_key')) {
      context.handle(
        _authorKeyMeta,
        authorKey.isAcceptableOrUnknown(data['author_key']!, _authorKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_authorKeyMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_deletedAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('signature')) {
      context.handle(
        _signatureMeta,
        signature.isAcceptableOrUnknown(data['signature']!, _signatureMeta),
      );
    } else if (isInserting) {
      context.missing(_signatureMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {postId};
  @override
  Tombstone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tombstone(
      postId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}post_id'],
      )!,
      protocolVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}protocol_version'],
      )!,
      authorKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_key'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expires_at'],
      )!,
      signature: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}signature'],
      )!,
    );
  }

  @override
  $TombstonesTable createAlias(String alias) {
    return $TombstonesTable(attachedDatabase, alias);
  }
}

class Tombstone extends DataClass implements Insertable<Tombstone> {
  final String postId;
  final int protocolVersion;
  final String authorKey;
  final int deletedAt;
  final int expiresAt;
  final Uint8List signature;
  const Tombstone({
    required this.postId,
    required this.protocolVersion,
    required this.authorKey,
    required this.deletedAt,
    required this.expiresAt,
    required this.signature,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['post_id'] = Variable<String>(postId);
    map['protocol_version'] = Variable<int>(protocolVersion);
    map['author_key'] = Variable<String>(authorKey);
    map['deleted_at'] = Variable<int>(deletedAt);
    map['expires_at'] = Variable<int>(expiresAt);
    map['signature'] = Variable<Uint8List>(signature);
    return map;
  }

  TombstonesCompanion toCompanion(bool nullToAbsent) {
    return TombstonesCompanion(
      postId: Value(postId),
      protocolVersion: Value(protocolVersion),
      authorKey: Value(authorKey),
      deletedAt: Value(deletedAt),
      expiresAt: Value(expiresAt),
      signature: Value(signature),
    );
  }

  factory Tombstone.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tombstone(
      postId: serializer.fromJson<String>(json['postId']),
      protocolVersion: serializer.fromJson<int>(json['protocolVersion']),
      authorKey: serializer.fromJson<String>(json['authorKey']),
      deletedAt: serializer.fromJson<int>(json['deletedAt']),
      expiresAt: serializer.fromJson<int>(json['expiresAt']),
      signature: serializer.fromJson<Uint8List>(json['signature']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'postId': serializer.toJson<String>(postId),
      'protocolVersion': serializer.toJson<int>(protocolVersion),
      'authorKey': serializer.toJson<String>(authorKey),
      'deletedAt': serializer.toJson<int>(deletedAt),
      'expiresAt': serializer.toJson<int>(expiresAt),
      'signature': serializer.toJson<Uint8List>(signature),
    };
  }

  Tombstone copyWith({
    String? postId,
    int? protocolVersion,
    String? authorKey,
    int? deletedAt,
    int? expiresAt,
    Uint8List? signature,
  }) => Tombstone(
    postId: postId ?? this.postId,
    protocolVersion: protocolVersion ?? this.protocolVersion,
    authorKey: authorKey ?? this.authorKey,
    deletedAt: deletedAt ?? this.deletedAt,
    expiresAt: expiresAt ?? this.expiresAt,
    signature: signature ?? this.signature,
  );
  Tombstone copyWithCompanion(TombstonesCompanion data) {
    return Tombstone(
      postId: data.postId.present ? data.postId.value : this.postId,
      protocolVersion: data.protocolVersion.present
          ? data.protocolVersion.value
          : this.protocolVersion,
      authorKey: data.authorKey.present ? data.authorKey.value : this.authorKey,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      signature: data.signature.present ? data.signature.value : this.signature,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tombstone(')
          ..write('postId: $postId, ')
          ..write('protocolVersion: $protocolVersion, ')
          ..write('authorKey: $authorKey, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('signature: $signature')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    postId,
    protocolVersion,
    authorKey,
    deletedAt,
    expiresAt,
    $driftBlobEquality.hash(signature),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tombstone &&
          other.postId == this.postId &&
          other.protocolVersion == this.protocolVersion &&
          other.authorKey == this.authorKey &&
          other.deletedAt == this.deletedAt &&
          other.expiresAt == this.expiresAt &&
          $driftBlobEquality.equals(other.signature, this.signature));
}

class TombstonesCompanion extends UpdateCompanion<Tombstone> {
  final Value<String> postId;
  final Value<int> protocolVersion;
  final Value<String> authorKey;
  final Value<int> deletedAt;
  final Value<int> expiresAt;
  final Value<Uint8List> signature;
  final Value<int> rowid;
  const TombstonesCompanion({
    this.postId = const Value.absent(),
    this.protocolVersion = const Value.absent(),
    this.authorKey = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.signature = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TombstonesCompanion.insert({
    required String postId,
    this.protocolVersion = const Value.absent(),
    required String authorKey,
    required int deletedAt,
    required int expiresAt,
    required Uint8List signature,
    this.rowid = const Value.absent(),
  }) : postId = Value(postId),
       authorKey = Value(authorKey),
       deletedAt = Value(deletedAt),
       expiresAt = Value(expiresAt),
       signature = Value(signature);
  static Insertable<Tombstone> custom({
    Expression<String>? postId,
    Expression<int>? protocolVersion,
    Expression<String>? authorKey,
    Expression<int>? deletedAt,
    Expression<int>? expiresAt,
    Expression<Uint8List>? signature,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (postId != null) 'post_id': postId,
      if (protocolVersion != null) 'protocol_version': protocolVersion,
      if (authorKey != null) 'author_key': authorKey,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (signature != null) 'signature': signature,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TombstonesCompanion copyWith({
    Value<String>? postId,
    Value<int>? protocolVersion,
    Value<String>? authorKey,
    Value<int>? deletedAt,
    Value<int>? expiresAt,
    Value<Uint8List>? signature,
    Value<int>? rowid,
  }) {
    return TombstonesCompanion(
      postId: postId ?? this.postId,
      protocolVersion: protocolVersion ?? this.protocolVersion,
      authorKey: authorKey ?? this.authorKey,
      deletedAt: deletedAt ?? this.deletedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      signature: signature ?? this.signature,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (postId.present) {
      map['post_id'] = Variable<String>(postId.value);
    }
    if (protocolVersion.present) {
      map['protocol_version'] = Variable<int>(protocolVersion.value);
    }
    if (authorKey.present) {
      map['author_key'] = Variable<String>(authorKey.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (signature.present) {
      map['signature'] = Variable<Uint8List>(signature.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TombstonesCompanion(')
          ..write('postId: $postId, ')
          ..write('protocolVersion: $protocolVersion, ')
          ..write('authorKey: $authorKey, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('signature: $signature, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AuthorsTable extends Authors with TableInfo<$AuthorsTable, Author> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuthorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _authorKeyMeta = const VerificationMeta(
    'authorKey',
  );
  @override
  late final GeneratedColumn<String> authorKey = GeneratedColumn<String>(
    'author_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastKnownNameMeta = const VerificationMeta(
    'lastKnownName',
  );
  @override
  late final GeneratedColumn<String> lastKnownName = GeneratedColumn<String>(
    'last_known_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blockedMeta = const VerificationMeta(
    'blocked',
  );
  @override
  late final GeneratedColumn<bool> blocked = GeneratedColumn<bool>(
    'blocked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("blocked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _trustedMeta = const VerificationMeta(
    'trusted',
  );
  @override
  late final GeneratedColumn<bool> trusted = GeneratedColumn<bool>(
    'trusted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("trusted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hiddenPostCountMeta = const VerificationMeta(
    'hiddenPostCount',
  );
  @override
  late final GeneratedColumn<int> hiddenPostCount = GeneratedColumn<int>(
    'hidden_post_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    authorKey,
    lastKnownName,
    blocked,
    trusted,
    hiddenPostCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'authors';
  @override
  VerificationContext validateIntegrity(
    Insertable<Author> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('author_key')) {
      context.handle(
        _authorKeyMeta,
        authorKey.isAcceptableOrUnknown(data['author_key']!, _authorKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_authorKeyMeta);
    }
    if (data.containsKey('last_known_name')) {
      context.handle(
        _lastKnownNameMeta,
        lastKnownName.isAcceptableOrUnknown(
          data['last_known_name']!,
          _lastKnownNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastKnownNameMeta);
    }
    if (data.containsKey('blocked')) {
      context.handle(
        _blockedMeta,
        blocked.isAcceptableOrUnknown(data['blocked']!, _blockedMeta),
      );
    }
    if (data.containsKey('trusted')) {
      context.handle(
        _trustedMeta,
        trusted.isAcceptableOrUnknown(data['trusted']!, _trustedMeta),
      );
    }
    if (data.containsKey('hidden_post_count')) {
      context.handle(
        _hiddenPostCountMeta,
        hiddenPostCount.isAcceptableOrUnknown(
          data['hidden_post_count']!,
          _hiddenPostCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {authorKey};
  @override
  Author map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Author(
      authorKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_key'],
      )!,
      lastKnownName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_known_name'],
      )!,
      blocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}blocked'],
      )!,
      trusted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}trusted'],
      )!,
      hiddenPostCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hidden_post_count'],
      )!,
    );
  }

  @override
  $AuthorsTable createAlias(String alias) {
    return $AuthorsTable(attachedDatabase, alias);
  }
}

class Author extends DataClass implements Insertable<Author> {
  final String authorKey;
  final String lastKnownName;
  final bool blocked;
  final bool trusted;
  final int hiddenPostCount;
  const Author({
    required this.authorKey,
    required this.lastKnownName,
    required this.blocked,
    required this.trusted,
    required this.hiddenPostCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['author_key'] = Variable<String>(authorKey);
    map['last_known_name'] = Variable<String>(lastKnownName);
    map['blocked'] = Variable<bool>(blocked);
    map['trusted'] = Variable<bool>(trusted);
    map['hidden_post_count'] = Variable<int>(hiddenPostCount);
    return map;
  }

  AuthorsCompanion toCompanion(bool nullToAbsent) {
    return AuthorsCompanion(
      authorKey: Value(authorKey),
      lastKnownName: Value(lastKnownName),
      blocked: Value(blocked),
      trusted: Value(trusted),
      hiddenPostCount: Value(hiddenPostCount),
    );
  }

  factory Author.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Author(
      authorKey: serializer.fromJson<String>(json['authorKey']),
      lastKnownName: serializer.fromJson<String>(json['lastKnownName']),
      blocked: serializer.fromJson<bool>(json['blocked']),
      trusted: serializer.fromJson<bool>(json['trusted']),
      hiddenPostCount: serializer.fromJson<int>(json['hiddenPostCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'authorKey': serializer.toJson<String>(authorKey),
      'lastKnownName': serializer.toJson<String>(lastKnownName),
      'blocked': serializer.toJson<bool>(blocked),
      'trusted': serializer.toJson<bool>(trusted),
      'hiddenPostCount': serializer.toJson<int>(hiddenPostCount),
    };
  }

  Author copyWith({
    String? authorKey,
    String? lastKnownName,
    bool? blocked,
    bool? trusted,
    int? hiddenPostCount,
  }) => Author(
    authorKey: authorKey ?? this.authorKey,
    lastKnownName: lastKnownName ?? this.lastKnownName,
    blocked: blocked ?? this.blocked,
    trusted: trusted ?? this.trusted,
    hiddenPostCount: hiddenPostCount ?? this.hiddenPostCount,
  );
  Author copyWithCompanion(AuthorsCompanion data) {
    return Author(
      authorKey: data.authorKey.present ? data.authorKey.value : this.authorKey,
      lastKnownName: data.lastKnownName.present
          ? data.lastKnownName.value
          : this.lastKnownName,
      blocked: data.blocked.present ? data.blocked.value : this.blocked,
      trusted: data.trusted.present ? data.trusted.value : this.trusted,
      hiddenPostCount: data.hiddenPostCount.present
          ? data.hiddenPostCount.value
          : this.hiddenPostCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Author(')
          ..write('authorKey: $authorKey, ')
          ..write('lastKnownName: $lastKnownName, ')
          ..write('blocked: $blocked, ')
          ..write('trusted: $trusted, ')
          ..write('hiddenPostCount: $hiddenPostCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(authorKey, lastKnownName, blocked, trusted, hiddenPostCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Author &&
          other.authorKey == this.authorKey &&
          other.lastKnownName == this.lastKnownName &&
          other.blocked == this.blocked &&
          other.trusted == this.trusted &&
          other.hiddenPostCount == this.hiddenPostCount);
}

class AuthorsCompanion extends UpdateCompanion<Author> {
  final Value<String> authorKey;
  final Value<String> lastKnownName;
  final Value<bool> blocked;
  final Value<bool> trusted;
  final Value<int> hiddenPostCount;
  final Value<int> rowid;
  const AuthorsCompanion({
    this.authorKey = const Value.absent(),
    this.lastKnownName = const Value.absent(),
    this.blocked = const Value.absent(),
    this.trusted = const Value.absent(),
    this.hiddenPostCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AuthorsCompanion.insert({
    required String authorKey,
    required String lastKnownName,
    this.blocked = const Value.absent(),
    this.trusted = const Value.absent(),
    this.hiddenPostCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : authorKey = Value(authorKey),
       lastKnownName = Value(lastKnownName);
  static Insertable<Author> custom({
    Expression<String>? authorKey,
    Expression<String>? lastKnownName,
    Expression<bool>? blocked,
    Expression<bool>? trusted,
    Expression<int>? hiddenPostCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (authorKey != null) 'author_key': authorKey,
      if (lastKnownName != null) 'last_known_name': lastKnownName,
      if (blocked != null) 'blocked': blocked,
      if (trusted != null) 'trusted': trusted,
      if (hiddenPostCount != null) 'hidden_post_count': hiddenPostCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AuthorsCompanion copyWith({
    Value<String>? authorKey,
    Value<String>? lastKnownName,
    Value<bool>? blocked,
    Value<bool>? trusted,
    Value<int>? hiddenPostCount,
    Value<int>? rowid,
  }) {
    return AuthorsCompanion(
      authorKey: authorKey ?? this.authorKey,
      lastKnownName: lastKnownName ?? this.lastKnownName,
      blocked: blocked ?? this.blocked,
      trusted: trusted ?? this.trusted,
      hiddenPostCount: hiddenPostCount ?? this.hiddenPostCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (authorKey.present) {
      map['author_key'] = Variable<String>(authorKey.value);
    }
    if (lastKnownName.present) {
      map['last_known_name'] = Variable<String>(lastKnownName.value);
    }
    if (blocked.present) {
      map['blocked'] = Variable<bool>(blocked.value);
    }
    if (trusted.present) {
      map['trusted'] = Variable<bool>(trusted.value);
    }
    if (hiddenPostCount.present) {
      map['hidden_post_count'] = Variable<int>(hiddenPostCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuthorsCompanion(')
          ..write('authorKey: $authorKey, ')
          ..write('lastKnownName: $lastKnownName, ')
          ..write('blocked: $blocked, ')
          ..write('trusted: $trusted, ')
          ..write('hiddenPostCount: $hiddenPostCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReactionsTable extends Reactions
    with TableInfo<$ReactionsTable, Reaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _postIdMeta = const VerificationMeta('postId');
  @override
  late final GeneratedColumn<String> postId = GeneratedColumn<String>(
    'post_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reactorKeyMeta = const VerificationMeta(
    'reactorKey',
  );
  @override
  late final GeneratedColumn<String> reactorKey = GeneratedColumn<String>(
    'reactor_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _protocolVersionMeta = const VerificationMeta(
    'protocolVersion',
  );
  @override
  late final GeneratedColumn<int> protocolVersion = GeneratedColumn<int>(
    'protocol_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _signatureMeta = const VerificationMeta(
    'signature',
  );
  @override
  late final GeneratedColumn<Uint8List> signature = GeneratedColumn<Uint8List>(
    'signature',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    postId,
    reactorKey,
    protocolVersion,
    type,
    createdAt,
    signature,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('post_id')) {
      context.handle(
        _postIdMeta,
        postId.isAcceptableOrUnknown(data['post_id']!, _postIdMeta),
      );
    } else if (isInserting) {
      context.missing(_postIdMeta);
    }
    if (data.containsKey('reactor_key')) {
      context.handle(
        _reactorKeyMeta,
        reactorKey.isAcceptableOrUnknown(data['reactor_key']!, _reactorKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_reactorKeyMeta);
    }
    if (data.containsKey('protocol_version')) {
      context.handle(
        _protocolVersionMeta,
        protocolVersion.isAcceptableOrUnknown(
          data['protocol_version']!,
          _protocolVersionMeta,
        ),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('signature')) {
      context.handle(
        _signatureMeta,
        signature.isAcceptableOrUnknown(data['signature']!, _signatureMeta),
      );
    } else if (isInserting) {
      context.missing(_signatureMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {postId, reactorKey};
  @override
  Reaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reaction(
      postId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}post_id'],
      )!,
      reactorKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reactor_key'],
      )!,
      protocolVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}protocol_version'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      signature: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}signature'],
      )!,
    );
  }

  @override
  $ReactionsTable createAlias(String alias) {
    return $ReactionsTable(attachedDatabase, alias);
  }
}

class Reaction extends DataClass implements Insertable<Reaction> {
  final String postId;
  final String reactorKey;
  final int protocolVersion;
  final String type;
  final int createdAt;
  final Uint8List signature;
  const Reaction({
    required this.postId,
    required this.reactorKey,
    required this.protocolVersion,
    required this.type,
    required this.createdAt,
    required this.signature,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['post_id'] = Variable<String>(postId);
    map['reactor_key'] = Variable<String>(reactorKey);
    map['protocol_version'] = Variable<int>(protocolVersion);
    map['type'] = Variable<String>(type);
    map['created_at'] = Variable<int>(createdAt);
    map['signature'] = Variable<Uint8List>(signature);
    return map;
  }

  ReactionsCompanion toCompanion(bool nullToAbsent) {
    return ReactionsCompanion(
      postId: Value(postId),
      reactorKey: Value(reactorKey),
      protocolVersion: Value(protocolVersion),
      type: Value(type),
      createdAt: Value(createdAt),
      signature: Value(signature),
    );
  }

  factory Reaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reaction(
      postId: serializer.fromJson<String>(json['postId']),
      reactorKey: serializer.fromJson<String>(json['reactorKey']),
      protocolVersion: serializer.fromJson<int>(json['protocolVersion']),
      type: serializer.fromJson<String>(json['type']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      signature: serializer.fromJson<Uint8List>(json['signature']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'postId': serializer.toJson<String>(postId),
      'reactorKey': serializer.toJson<String>(reactorKey),
      'protocolVersion': serializer.toJson<int>(protocolVersion),
      'type': serializer.toJson<String>(type),
      'createdAt': serializer.toJson<int>(createdAt),
      'signature': serializer.toJson<Uint8List>(signature),
    };
  }

  Reaction copyWith({
    String? postId,
    String? reactorKey,
    int? protocolVersion,
    String? type,
    int? createdAt,
    Uint8List? signature,
  }) => Reaction(
    postId: postId ?? this.postId,
    reactorKey: reactorKey ?? this.reactorKey,
    protocolVersion: protocolVersion ?? this.protocolVersion,
    type: type ?? this.type,
    createdAt: createdAt ?? this.createdAt,
    signature: signature ?? this.signature,
  );
  Reaction copyWithCompanion(ReactionsCompanion data) {
    return Reaction(
      postId: data.postId.present ? data.postId.value : this.postId,
      reactorKey: data.reactorKey.present
          ? data.reactorKey.value
          : this.reactorKey,
      protocolVersion: data.protocolVersion.present
          ? data.protocolVersion.value
          : this.protocolVersion,
      type: data.type.present ? data.type.value : this.type,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      signature: data.signature.present ? data.signature.value : this.signature,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reaction(')
          ..write('postId: $postId, ')
          ..write('reactorKey: $reactorKey, ')
          ..write('protocolVersion: $protocolVersion, ')
          ..write('type: $type, ')
          ..write('createdAt: $createdAt, ')
          ..write('signature: $signature')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    postId,
    reactorKey,
    protocolVersion,
    type,
    createdAt,
    $driftBlobEquality.hash(signature),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reaction &&
          other.postId == this.postId &&
          other.reactorKey == this.reactorKey &&
          other.protocolVersion == this.protocolVersion &&
          other.type == this.type &&
          other.createdAt == this.createdAt &&
          $driftBlobEquality.equals(other.signature, this.signature));
}

class ReactionsCompanion extends UpdateCompanion<Reaction> {
  final Value<String> postId;
  final Value<String> reactorKey;
  final Value<int> protocolVersion;
  final Value<String> type;
  final Value<int> createdAt;
  final Value<Uint8List> signature;
  final Value<int> rowid;
  const ReactionsCompanion({
    this.postId = const Value.absent(),
    this.reactorKey = const Value.absent(),
    this.protocolVersion = const Value.absent(),
    this.type = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.signature = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReactionsCompanion.insert({
    required String postId,
    required String reactorKey,
    this.protocolVersion = const Value.absent(),
    required String type,
    required int createdAt,
    required Uint8List signature,
    this.rowid = const Value.absent(),
  }) : postId = Value(postId),
       reactorKey = Value(reactorKey),
       type = Value(type),
       createdAt = Value(createdAt),
       signature = Value(signature);
  static Insertable<Reaction> custom({
    Expression<String>? postId,
    Expression<String>? reactorKey,
    Expression<int>? protocolVersion,
    Expression<String>? type,
    Expression<int>? createdAt,
    Expression<Uint8List>? signature,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (postId != null) 'post_id': postId,
      if (reactorKey != null) 'reactor_key': reactorKey,
      if (protocolVersion != null) 'protocol_version': protocolVersion,
      if (type != null) 'type': type,
      if (createdAt != null) 'created_at': createdAt,
      if (signature != null) 'signature': signature,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReactionsCompanion copyWith({
    Value<String>? postId,
    Value<String>? reactorKey,
    Value<int>? protocolVersion,
    Value<String>? type,
    Value<int>? createdAt,
    Value<Uint8List>? signature,
    Value<int>? rowid,
  }) {
    return ReactionsCompanion(
      postId: postId ?? this.postId,
      reactorKey: reactorKey ?? this.reactorKey,
      protocolVersion: protocolVersion ?? this.protocolVersion,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      signature: signature ?? this.signature,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (postId.present) {
      map['post_id'] = Variable<String>(postId.value);
    }
    if (reactorKey.present) {
      map['reactor_key'] = Variable<String>(reactorKey.value);
    }
    if (protocolVersion.present) {
      map['protocol_version'] = Variable<int>(protocolVersion.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (signature.present) {
      map['signature'] = Variable<Uint8List>(signature.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReactionsCompanion(')
          ..write('postId: $postId, ')
          ..write('reactorKey: $reactorKey, ')
          ..write('protocolVersion: $protocolVersion, ')
          ..write('type: $type, ')
          ..write('createdAt: $createdAt, ')
          ..write('signature: $signature, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImagesTable extends Images with TableInfo<$ImagesTable, Image> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hashHexMeta = const VerificationMeta(
    'hashHex',
  );
  @override
  late final GeneratedColumn<String> hashHex = GeneratedColumn<String>(
    'hash_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<int> lastUsedAt = GeneratedColumn<int>(
    'last_used_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    hashHex,
    path,
    size,
    lastUsedAt,
    state,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'images';
  @override
  VerificationContext validateIntegrity(
    Insertable<Image> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hash_hex')) {
      context.handle(
        _hashHexMeta,
        hashHex.isAcceptableOrUnknown(data['hash_hex']!, _hashHexMeta),
      );
    } else if (isInserting) {
      context.missing(_hashHexMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastUsedAtMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {hashHex};
  @override
  Image map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Image(
      hashHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hash_hex'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_used_at'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
    );
  }

  @override
  $ImagesTable createAlias(String alias) {
    return $ImagesTable(attachedDatabase, alias);
  }
}

class Image extends DataClass implements Insertable<Image> {
  final String hashHex;
  final String path;
  final int size;
  final int lastUsedAt;
  final String state;
  const Image({
    required this.hashHex,
    required this.path,
    required this.size,
    required this.lastUsedAt,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hash_hex'] = Variable<String>(hashHex);
    map['path'] = Variable<String>(path);
    map['size'] = Variable<int>(size);
    map['last_used_at'] = Variable<int>(lastUsedAt);
    map['state'] = Variable<String>(state);
    return map;
  }

  ImagesCompanion toCompanion(bool nullToAbsent) {
    return ImagesCompanion(
      hashHex: Value(hashHex),
      path: Value(path),
      size: Value(size),
      lastUsedAt: Value(lastUsedAt),
      state: Value(state),
    );
  }

  factory Image.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Image(
      hashHex: serializer.fromJson<String>(json['hashHex']),
      path: serializer.fromJson<String>(json['path']),
      size: serializer.fromJson<int>(json['size']),
      lastUsedAt: serializer.fromJson<int>(json['lastUsedAt']),
      state: serializer.fromJson<String>(json['state']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hashHex': serializer.toJson<String>(hashHex),
      'path': serializer.toJson<String>(path),
      'size': serializer.toJson<int>(size),
      'lastUsedAt': serializer.toJson<int>(lastUsedAt),
      'state': serializer.toJson<String>(state),
    };
  }

  Image copyWith({
    String? hashHex,
    String? path,
    int? size,
    int? lastUsedAt,
    String? state,
  }) => Image(
    hashHex: hashHex ?? this.hashHex,
    path: path ?? this.path,
    size: size ?? this.size,
    lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    state: state ?? this.state,
  );
  Image copyWithCompanion(ImagesCompanion data) {
    return Image(
      hashHex: data.hashHex.present ? data.hashHex.value : this.hashHex,
      path: data.path.present ? data.path.value : this.path,
      size: data.size.present ? data.size.value : this.size,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Image(')
          ..write('hashHex: $hashHex, ')
          ..write('path: $path, ')
          ..write('size: $size, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hashHex, path, size, lastUsedAt, state);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Image &&
          other.hashHex == this.hashHex &&
          other.path == this.path &&
          other.size == this.size &&
          other.lastUsedAt == this.lastUsedAt &&
          other.state == this.state);
}

class ImagesCompanion extends UpdateCompanion<Image> {
  final Value<String> hashHex;
  final Value<String> path;
  final Value<int> size;
  final Value<int> lastUsedAt;
  final Value<String> state;
  final Value<int> rowid;
  const ImagesCompanion({
    this.hashHex = const Value.absent(),
    this.path = const Value.absent(),
    this.size = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.state = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImagesCompanion.insert({
    required String hashHex,
    required String path,
    required int size,
    required int lastUsedAt,
    required String state,
    this.rowid = const Value.absent(),
  }) : hashHex = Value(hashHex),
       path = Value(path),
       size = Value(size),
       lastUsedAt = Value(lastUsedAt),
       state = Value(state);
  static Insertable<Image> custom({
    Expression<String>? hashHex,
    Expression<String>? path,
    Expression<int>? size,
    Expression<int>? lastUsedAt,
    Expression<String>? state,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hashHex != null) 'hash_hex': hashHex,
      if (path != null) 'path': path,
      if (size != null) 'size': size,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (state != null) 'state': state,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImagesCompanion copyWith({
    Value<String>? hashHex,
    Value<String>? path,
    Value<int>? size,
    Value<int>? lastUsedAt,
    Value<String>? state,
    Value<int>? rowid,
  }) {
    return ImagesCompanion(
      hashHex: hashHex ?? this.hashHex,
      path: path ?? this.path,
      size: size ?? this.size,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      state: state ?? this.state,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hashHex.present) {
      map['hash_hex'] = Variable<String>(hashHex.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<int>(lastUsedAt.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImagesCompanion(')
          ..write('hashHex: $hashHex, ')
          ..write('path: $path, ')
          ..write('size: $size, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('state: $state, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncLogsTable extends SyncLogs with TableInfo<$SyncLogsTable, SyncLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _peerTokenMeta = const VerificationMeta(
    'peerToken',
  );
  @override
  late final GeneratedColumn<String> peerToken = GeneratedColumn<String>(
    'peer_token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _postsSentMeta = const VerificationMeta(
    'postsSent',
  );
  @override
  late final GeneratedColumn<int> postsSent = GeneratedColumn<int>(
    'posts_sent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _postsReceivedMeta = const VerificationMeta(
    'postsReceived',
  );
  @override
  late final GeneratedColumn<int> postsReceived = GeneratedColumn<int>(
    'posts_received',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _droppedMeta = const VerificationMeta(
    'dropped',
  );
  @override
  late final GeneratedColumn<int> dropped = GeneratedColumn<int>(
    'dropped',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    startedAt,
    peerToken,
    postsSent,
    postsReceived,
    dropped,
    outcome,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('peer_token')) {
      context.handle(
        _peerTokenMeta,
        peerToken.isAcceptableOrUnknown(data['peer_token']!, _peerTokenMeta),
      );
    } else if (isInserting) {
      context.missing(_peerTokenMeta);
    }
    if (data.containsKey('posts_sent')) {
      context.handle(
        _postsSentMeta,
        postsSent.isAcceptableOrUnknown(data['posts_sent']!, _postsSentMeta),
      );
    }
    if (data.containsKey('posts_received')) {
      context.handle(
        _postsReceivedMeta,
        postsReceived.isAcceptableOrUnknown(
          data['posts_received']!,
          _postsReceivedMeta,
        ),
      );
    }
    if (data.containsKey('dropped')) {
      context.handle(
        _droppedMeta,
        dropped.isAcceptableOrUnknown(data['dropped']!, _droppedMeta),
      );
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    } else if (isInserting) {
      context.missing(_outcomeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
      peerToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}peer_token'],
      )!,
      postsSent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}posts_sent'],
      )!,
      postsReceived: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}posts_received'],
      )!,
      dropped: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dropped'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      )!,
    );
  }

  @override
  $SyncLogsTable createAlias(String alias) {
    return $SyncLogsTable(attachedDatabase, alias);
  }
}

class SyncLog extends DataClass implements Insertable<SyncLog> {
  final int id;
  final String sessionId;
  final int startedAt;
  final String peerToken;
  final int postsSent;
  final int postsReceived;
  final int dropped;
  final String outcome;
  const SyncLog({
    required this.id,
    required this.sessionId,
    required this.startedAt,
    required this.peerToken,
    required this.postsSent,
    required this.postsReceived,
    required this.dropped,
    required this.outcome,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['started_at'] = Variable<int>(startedAt);
    map['peer_token'] = Variable<String>(peerToken);
    map['posts_sent'] = Variable<int>(postsSent);
    map['posts_received'] = Variable<int>(postsReceived);
    map['dropped'] = Variable<int>(dropped);
    map['outcome'] = Variable<String>(outcome);
    return map;
  }

  SyncLogsCompanion toCompanion(bool nullToAbsent) {
    return SyncLogsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      startedAt: Value(startedAt),
      peerToken: Value(peerToken),
      postsSent: Value(postsSent),
      postsReceived: Value(postsReceived),
      dropped: Value(dropped),
      outcome: Value(outcome),
    );
  }

  factory SyncLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncLog(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      startedAt: serializer.fromJson<int>(json['startedAt']),
      peerToken: serializer.fromJson<String>(json['peerToken']),
      postsSent: serializer.fromJson<int>(json['postsSent']),
      postsReceived: serializer.fromJson<int>(json['postsReceived']),
      dropped: serializer.fromJson<int>(json['dropped']),
      outcome: serializer.fromJson<String>(json['outcome']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'startedAt': serializer.toJson<int>(startedAt),
      'peerToken': serializer.toJson<String>(peerToken),
      'postsSent': serializer.toJson<int>(postsSent),
      'postsReceived': serializer.toJson<int>(postsReceived),
      'dropped': serializer.toJson<int>(dropped),
      'outcome': serializer.toJson<String>(outcome),
    };
  }

  SyncLog copyWith({
    int? id,
    String? sessionId,
    int? startedAt,
    String? peerToken,
    int? postsSent,
    int? postsReceived,
    int? dropped,
    String? outcome,
  }) => SyncLog(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    startedAt: startedAt ?? this.startedAt,
    peerToken: peerToken ?? this.peerToken,
    postsSent: postsSent ?? this.postsSent,
    postsReceived: postsReceived ?? this.postsReceived,
    dropped: dropped ?? this.dropped,
    outcome: outcome ?? this.outcome,
  );
  SyncLog copyWithCompanion(SyncLogsCompanion data) {
    return SyncLog(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      peerToken: data.peerToken.present ? data.peerToken.value : this.peerToken,
      postsSent: data.postsSent.present ? data.postsSent.value : this.postsSent,
      postsReceived: data.postsReceived.present
          ? data.postsReceived.value
          : this.postsReceived,
      dropped: data.dropped.present ? data.dropped.value : this.dropped,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncLog(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('startedAt: $startedAt, ')
          ..write('peerToken: $peerToken, ')
          ..write('postsSent: $postsSent, ')
          ..write('postsReceived: $postsReceived, ')
          ..write('dropped: $dropped, ')
          ..write('outcome: $outcome')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    startedAt,
    peerToken,
    postsSent,
    postsReceived,
    dropped,
    outcome,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncLog &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.startedAt == this.startedAt &&
          other.peerToken == this.peerToken &&
          other.postsSent == this.postsSent &&
          other.postsReceived == this.postsReceived &&
          other.dropped == this.dropped &&
          other.outcome == this.outcome);
}

class SyncLogsCompanion extends UpdateCompanion<SyncLog> {
  final Value<int> id;
  final Value<String> sessionId;
  final Value<int> startedAt;
  final Value<String> peerToken;
  final Value<int> postsSent;
  final Value<int> postsReceived;
  final Value<int> dropped;
  final Value<String> outcome;
  const SyncLogsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.peerToken = const Value.absent(),
    this.postsSent = const Value.absent(),
    this.postsReceived = const Value.absent(),
    this.dropped = const Value.absent(),
    this.outcome = const Value.absent(),
  });
  SyncLogsCompanion.insert({
    this.id = const Value.absent(),
    required String sessionId,
    required int startedAt,
    required String peerToken,
    this.postsSent = const Value.absent(),
    this.postsReceived = const Value.absent(),
    this.dropped = const Value.absent(),
    required String outcome,
  }) : sessionId = Value(sessionId),
       startedAt = Value(startedAt),
       peerToken = Value(peerToken),
       outcome = Value(outcome);
  static Insertable<SyncLog> custom({
    Expression<int>? id,
    Expression<String>? sessionId,
    Expression<int>? startedAt,
    Expression<String>? peerToken,
    Expression<int>? postsSent,
    Expression<int>? postsReceived,
    Expression<int>? dropped,
    Expression<String>? outcome,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (startedAt != null) 'started_at': startedAt,
      if (peerToken != null) 'peer_token': peerToken,
      if (postsSent != null) 'posts_sent': postsSent,
      if (postsReceived != null) 'posts_received': postsReceived,
      if (dropped != null) 'dropped': dropped,
      if (outcome != null) 'outcome': outcome,
    });
  }

  SyncLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? sessionId,
    Value<int>? startedAt,
    Value<String>? peerToken,
    Value<int>? postsSent,
    Value<int>? postsReceived,
    Value<int>? dropped,
    Value<String>? outcome,
  }) {
    return SyncLogsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      startedAt: startedAt ?? this.startedAt,
      peerToken: peerToken ?? this.peerToken,
      postsSent: postsSent ?? this.postsSent,
      postsReceived: postsReceived ?? this.postsReceived,
      dropped: dropped ?? this.dropped,
      outcome: outcome ?? this.outcome,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (peerToken.present) {
      map['peer_token'] = Variable<String>(peerToken.value);
    }
    if (postsSent.present) {
      map['posts_sent'] = Variable<int>(postsSent.value);
    }
    if (postsReceived.present) {
      map['posts_received'] = Variable<int>(postsReceived.value);
    }
    if (dropped.present) {
      map['dropped'] = Variable<int>(dropped.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('startedAt: $startedAt, ')
          ..write('peerToken: $peerToken, ')
          ..write('postsSent: $postsSent, ')
          ..write('postsReceived: $postsReceived, ')
          ..write('dropped: $dropped, ')
          ..write('outcome: $outcome')
          ..write(')'))
        .toString();
  }
}

class $NotifiedPostsTable extends NotifiedPosts
    with TableInfo<$NotifiedPostsTable, NotifiedPost> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotifiedPostsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _postIdMeta = const VerificationMeta('postId');
  @override
  late final GeneratedColumn<String> postId = GeneratedColumn<String>(
    'post_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notifiedAtMeta = const VerificationMeta(
    'notifiedAt',
  );
  @override
  late final GeneratedColumn<int> notifiedAt = GeneratedColumn<int>(
    'notified_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [postId, notifiedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notified_posts';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotifiedPost> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('post_id')) {
      context.handle(
        _postIdMeta,
        postId.isAcceptableOrUnknown(data['post_id']!, _postIdMeta),
      );
    } else if (isInserting) {
      context.missing(_postIdMeta);
    }
    if (data.containsKey('notified_at')) {
      context.handle(
        _notifiedAtMeta,
        notifiedAt.isAcceptableOrUnknown(data['notified_at']!, _notifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_notifiedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {postId};
  @override
  NotifiedPost map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotifiedPost(
      postId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}post_id'],
      )!,
      notifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notified_at'],
      )!,
    );
  }

  @override
  $NotifiedPostsTable createAlias(String alias) {
    return $NotifiedPostsTable(attachedDatabase, alias);
  }
}

class NotifiedPost extends DataClass implements Insertable<NotifiedPost> {
  final String postId;
  final int notifiedAt;
  const NotifiedPost({required this.postId, required this.notifiedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['post_id'] = Variable<String>(postId);
    map['notified_at'] = Variable<int>(notifiedAt);
    return map;
  }

  NotifiedPostsCompanion toCompanion(bool nullToAbsent) {
    return NotifiedPostsCompanion(
      postId: Value(postId),
      notifiedAt: Value(notifiedAt),
    );
  }

  factory NotifiedPost.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotifiedPost(
      postId: serializer.fromJson<String>(json['postId']),
      notifiedAt: serializer.fromJson<int>(json['notifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'postId': serializer.toJson<String>(postId),
      'notifiedAt': serializer.toJson<int>(notifiedAt),
    };
  }

  NotifiedPost copyWith({String? postId, int? notifiedAt}) => NotifiedPost(
    postId: postId ?? this.postId,
    notifiedAt: notifiedAt ?? this.notifiedAt,
  );
  NotifiedPost copyWithCompanion(NotifiedPostsCompanion data) {
    return NotifiedPost(
      postId: data.postId.present ? data.postId.value : this.postId,
      notifiedAt: data.notifiedAt.present
          ? data.notifiedAt.value
          : this.notifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotifiedPost(')
          ..write('postId: $postId, ')
          ..write('notifiedAt: $notifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(postId, notifiedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotifiedPost &&
          other.postId == this.postId &&
          other.notifiedAt == this.notifiedAt);
}

class NotifiedPostsCompanion extends UpdateCompanion<NotifiedPost> {
  final Value<String> postId;
  final Value<int> notifiedAt;
  final Value<int> rowid;
  const NotifiedPostsCompanion({
    this.postId = const Value.absent(),
    this.notifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotifiedPostsCompanion.insert({
    required String postId,
    required int notifiedAt,
    this.rowid = const Value.absent(),
  }) : postId = Value(postId),
       notifiedAt = Value(notifiedAt);
  static Insertable<NotifiedPost> custom({
    Expression<String>? postId,
    Expression<int>? notifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (postId != null) 'post_id': postId,
      if (notifiedAt != null) 'notified_at': notifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotifiedPostsCompanion copyWith({
    Value<String>? postId,
    Value<int>? notifiedAt,
    Value<int>? rowid,
  }) {
    return NotifiedPostsCompanion(
      postId: postId ?? this.postId,
      notifiedAt: notifiedAt ?? this.notifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (postId.present) {
      map['post_id'] = Variable<String>(postId.value);
    }
    if (notifiedAt.present) {
      map['notified_at'] = Variable<int>(notifiedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotifiedPostsCompanion(')
          ..write('postId: $postId, ')
          ..write('notifiedAt: $notifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HelpNotifyThrottlesTable extends HelpNotifyThrottles
    with TableInfo<$HelpNotifyThrottlesTable, HelpNotifyThrottle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HelpNotifyThrottlesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _postIdMeta = const VerificationMeta('postId');
  @override
  late final GeneratedColumn<String> postId = GeneratedColumn<String>(
    'post_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastNotifiedAtMeta = const VerificationMeta(
    'lastNotifiedAt',
  );
  @override
  late final GeneratedColumn<int> lastNotifiedAt = GeneratedColumn<int>(
    'last_notified_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [postId, lastNotifiedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'help_notify_throttles';
  @override
  VerificationContext validateIntegrity(
    Insertable<HelpNotifyThrottle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('post_id')) {
      context.handle(
        _postIdMeta,
        postId.isAcceptableOrUnknown(data['post_id']!, _postIdMeta),
      );
    } else if (isInserting) {
      context.missing(_postIdMeta);
    }
    if (data.containsKey('last_notified_at')) {
      context.handle(
        _lastNotifiedAtMeta,
        lastNotifiedAt.isAcceptableOrUnknown(
          data['last_notified_at']!,
          _lastNotifiedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastNotifiedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {postId};
  @override
  HelpNotifyThrottle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HelpNotifyThrottle(
      postId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}post_id'],
      )!,
      lastNotifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_notified_at'],
      )!,
    );
  }

  @override
  $HelpNotifyThrottlesTable createAlias(String alias) {
    return $HelpNotifyThrottlesTable(attachedDatabase, alias);
  }
}

class HelpNotifyThrottle extends DataClass
    implements Insertable<HelpNotifyThrottle> {
  final String postId;
  final int lastNotifiedAt;
  const HelpNotifyThrottle({
    required this.postId,
    required this.lastNotifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['post_id'] = Variable<String>(postId);
    map['last_notified_at'] = Variable<int>(lastNotifiedAt);
    return map;
  }

  HelpNotifyThrottlesCompanion toCompanion(bool nullToAbsent) {
    return HelpNotifyThrottlesCompanion(
      postId: Value(postId),
      lastNotifiedAt: Value(lastNotifiedAt),
    );
  }

  factory HelpNotifyThrottle.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HelpNotifyThrottle(
      postId: serializer.fromJson<String>(json['postId']),
      lastNotifiedAt: serializer.fromJson<int>(json['lastNotifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'postId': serializer.toJson<String>(postId),
      'lastNotifiedAt': serializer.toJson<int>(lastNotifiedAt),
    };
  }

  HelpNotifyThrottle copyWith({String? postId, int? lastNotifiedAt}) =>
      HelpNotifyThrottle(
        postId: postId ?? this.postId,
        lastNotifiedAt: lastNotifiedAt ?? this.lastNotifiedAt,
      );
  HelpNotifyThrottle copyWithCompanion(HelpNotifyThrottlesCompanion data) {
    return HelpNotifyThrottle(
      postId: data.postId.present ? data.postId.value : this.postId,
      lastNotifiedAt: data.lastNotifiedAt.present
          ? data.lastNotifiedAt.value
          : this.lastNotifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HelpNotifyThrottle(')
          ..write('postId: $postId, ')
          ..write('lastNotifiedAt: $lastNotifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(postId, lastNotifiedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HelpNotifyThrottle &&
          other.postId == this.postId &&
          other.lastNotifiedAt == this.lastNotifiedAt);
}

class HelpNotifyThrottlesCompanion extends UpdateCompanion<HelpNotifyThrottle> {
  final Value<String> postId;
  final Value<int> lastNotifiedAt;
  final Value<int> rowid;
  const HelpNotifyThrottlesCompanion({
    this.postId = const Value.absent(),
    this.lastNotifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HelpNotifyThrottlesCompanion.insert({
    required String postId,
    required int lastNotifiedAt,
    this.rowid = const Value.absent(),
  }) : postId = Value(postId),
       lastNotifiedAt = Value(lastNotifiedAt);
  static Insertable<HelpNotifyThrottle> custom({
    Expression<String>? postId,
    Expression<int>? lastNotifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (postId != null) 'post_id': postId,
      if (lastNotifiedAt != null) 'last_notified_at': lastNotifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HelpNotifyThrottlesCompanion copyWith({
    Value<String>? postId,
    Value<int>? lastNotifiedAt,
    Value<int>? rowid,
  }) {
    return HelpNotifyThrottlesCompanion(
      postId: postId ?? this.postId,
      lastNotifiedAt: lastNotifiedAt ?? this.lastNotifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (postId.present) {
      map['post_id'] = Variable<String>(postId.value);
    }
    if (lastNotifiedAt.present) {
      map['last_notified_at'] = Variable<int>(lastNotifiedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HelpNotifyThrottlesCompanion(')
          ..write('postId: $postId, ')
          ..write('lastNotifiedAt: $lastNotifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsKvTable extends SettingsKv
    with TableInfo<$SettingsKvTable, SettingsKvData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsKvTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'settings_kv';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsKvData> instance, {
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
  SettingsKvData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsKvData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsKvTable createAlias(String alias) {
    return $SettingsKvTable(attachedDatabase, alias);
  }
}

class SettingsKvData extends DataClass implements Insertable<SettingsKvData> {
  final String key;
  final String value;
  const SettingsKvData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsKvCompanion toCompanion(bool nullToAbsent) {
    return SettingsKvCompanion(key: Value(key), value: Value(value));
  }

  factory SettingsKvData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsKvData(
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

  SettingsKvData copyWith({String? key, String? value}) =>
      SettingsKvData(key: key ?? this.key, value: value ?? this.value);
  SettingsKvData copyWithCompanion(SettingsKvCompanion data) {
    return SettingsKvData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsKvData(')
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
      (other is SettingsKvData &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsKvCompanion extends UpdateCompanion<SettingsKvData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsKvCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsKvCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingsKvData> custom({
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

  SettingsKvCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsKvCompanion(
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
    return (StringBuffer('SettingsKvCompanion(')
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
  late final $PostsTable posts = $PostsTable(this);
  late final $TombstonesTable tombstones = $TombstonesTable(this);
  late final $AuthorsTable authors = $AuthorsTable(this);
  late final $ReactionsTable reactions = $ReactionsTable(this);
  late final $ImagesTable images = $ImagesTable(this);
  late final $SyncLogsTable syncLogs = $SyncLogsTable(this);
  late final $NotifiedPostsTable notifiedPosts = $NotifiedPostsTable(this);
  late final $HelpNotifyThrottlesTable helpNotifyThrottles =
      $HelpNotifyThrottlesTable(this);
  late final $SettingsKvTable settingsKv = $SettingsKvTable(this);
  late final Index idxPostsExpiresAt = Index(
    'idx_posts_expires_at',
    'CREATE INDEX idx_posts_expires_at ON posts (expires_at)',
  );
  late final Index idxPostsUrgentCreated = Index(
    'idx_posts_urgent_created',
    'CREATE INDEX idx_posts_urgent_created ON posts (urgent, created_at)',
  );
  late final Index idxPostsAuthorKey = Index(
    'idx_posts_author_key',
    'CREATE INDEX idx_posts_author_key ON posts (author_key)',
  );
  late final Index idxTombstonesExpiresAt = Index(
    'idx_tombstones_expires_at',
    'CREATE INDEX idx_tombstones_expires_at ON tombstones (expires_at)',
  );
  late final Index idxReactionsPostId = Index(
    'idx_reactions_post_id',
    'CREATE INDEX idx_reactions_post_id ON reactions (post_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    posts,
    tombstones,
    authors,
    reactions,
    images,
    syncLogs,
    notifiedPosts,
    helpNotifyThrottles,
    settingsKv,
    idxPostsExpiresAt,
    idxPostsUrgentCreated,
    idxPostsAuthorKey,
    idxTombstonesExpiresAt,
    idxReactionsPostId,
  ];
}

typedef $$PostsTableCreateCompanionBuilder =
    PostsCompanion Function({
      required String id,
      Value<int> protocolVersion,
      required String authorKey,
      required String authorName,
      required int category,
      Value<String?> title,
      required String body,
      Value<bool> urgent,
      required int createdAt,
      required int expiresAt,
      required Uint8List signature,
      required int receivedAt,
      required int source,
      Value<bool> hidden,
      Value<bool> deleted,
      Value<Uint8List?> imageHash,
      Value<Uint8List?> imageThumb,
      Value<int?> imageW,
      Value<int?> imageH,
      Value<String?> imageMime,
      Value<int> rowid,
    });
typedef $$PostsTableUpdateCompanionBuilder =
    PostsCompanion Function({
      Value<String> id,
      Value<int> protocolVersion,
      Value<String> authorKey,
      Value<String> authorName,
      Value<int> category,
      Value<String?> title,
      Value<String> body,
      Value<bool> urgent,
      Value<int> createdAt,
      Value<int> expiresAt,
      Value<Uint8List> signature,
      Value<int> receivedAt,
      Value<int> source,
      Value<bool> hidden,
      Value<bool> deleted,
      Value<Uint8List?> imageHash,
      Value<Uint8List?> imageThumb,
      Value<int?> imageW,
      Value<int?> imageH,
      Value<String?> imageMime,
      Value<int> rowid,
    });

class $$PostsTableFilterComposer extends Composer<_$AppDatabase, $PostsTable> {
  $$PostsTableFilterComposer({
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

  ColumnFilters<int> get protocolVersion => $composableBuilder(
    column: $table.protocolVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorKey => $composableBuilder(
    column: $table.authorKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get urgent => $composableBuilder(
    column: $table.urgent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get signature => $composableBuilder(
    column: $table.signature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get imageHash => $composableBuilder(
    column: $table.imageHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get imageThumb => $composableBuilder(
    column: $table.imageThumb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get imageW => $composableBuilder(
    column: $table.imageW,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get imageH => $composableBuilder(
    column: $table.imageH,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageMime => $composableBuilder(
    column: $table.imageMime,
    builder: (column) => ColumnFilters(column),
  );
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
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get protocolVersion => $composableBuilder(
    column: $table.protocolVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorKey => $composableBuilder(
    column: $table.authorKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get urgent => $composableBuilder(
    column: $table.urgent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get signature => $composableBuilder(
    column: $table.signature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get imageHash => $composableBuilder(
    column: $table.imageHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get imageThumb => $composableBuilder(
    column: $table.imageThumb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get imageW => $composableBuilder(
    column: $table.imageW,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get imageH => $composableBuilder(
    column: $table.imageH,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageMime => $composableBuilder(
    column: $table.imageMime,
    builder: (column) => ColumnOrderings(column),
  );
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
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get protocolVersion => $composableBuilder(
    column: $table.protocolVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorKey =>
      $composableBuilder(column: $table.authorKey, builder: (column) => column);

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<bool> get urgent =>
      $composableBuilder(column: $table.urgent, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<Uint8List> get signature =>
      $composableBuilder(column: $table.signature, builder: (column) => column);

  GeneratedColumn<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<Uint8List> get imageHash =>
      $composableBuilder(column: $table.imageHash, builder: (column) => column);

  GeneratedColumn<Uint8List> get imageThumb => $composableBuilder(
    column: $table.imageThumb,
    builder: (column) => column,
  );

  GeneratedColumn<int> get imageW =>
      $composableBuilder(column: $table.imageW, builder: (column) => column);

  GeneratedColumn<int> get imageH =>
      $composableBuilder(column: $table.imageH, builder: (column) => column);

  GeneratedColumn<String> get imageMime =>
      $composableBuilder(column: $table.imageMime, builder: (column) => column);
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
          (Post, BaseReferences<_$AppDatabase, $PostsTable, Post>),
          Post,
          PrefetchHooks Function()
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
                Value<String> id = const Value.absent(),
                Value<int> protocolVersion = const Value.absent(),
                Value<String> authorKey = const Value.absent(),
                Value<String> authorName = const Value.absent(),
                Value<int> category = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<bool> urgent = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
                Value<Uint8List> signature = const Value.absent(),
                Value<int> receivedAt = const Value.absent(),
                Value<int> source = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<Uint8List?> imageHash = const Value.absent(),
                Value<Uint8List?> imageThumb = const Value.absent(),
                Value<int?> imageW = const Value.absent(),
                Value<int?> imageH = const Value.absent(),
                Value<String?> imageMime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PostsCompanion(
                id: id,
                protocolVersion: protocolVersion,
                authorKey: authorKey,
                authorName: authorName,
                category: category,
                title: title,
                body: body,
                urgent: urgent,
                createdAt: createdAt,
                expiresAt: expiresAt,
                signature: signature,
                receivedAt: receivedAt,
                source: source,
                hidden: hidden,
                deleted: deleted,
                imageHash: imageHash,
                imageThumb: imageThumb,
                imageW: imageW,
                imageH: imageH,
                imageMime: imageMime,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int> protocolVersion = const Value.absent(),
                required String authorKey,
                required String authorName,
                required int category,
                Value<String?> title = const Value.absent(),
                required String body,
                Value<bool> urgent = const Value.absent(),
                required int createdAt,
                required int expiresAt,
                required Uint8List signature,
                required int receivedAt,
                required int source,
                Value<bool> hidden = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<Uint8List?> imageHash = const Value.absent(),
                Value<Uint8List?> imageThumb = const Value.absent(),
                Value<int?> imageW = const Value.absent(),
                Value<int?> imageH = const Value.absent(),
                Value<String?> imageMime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PostsCompanion.insert(
                id: id,
                protocolVersion: protocolVersion,
                authorKey: authorKey,
                authorName: authorName,
                category: category,
                title: title,
                body: body,
                urgent: urgent,
                createdAt: createdAt,
                expiresAt: expiresAt,
                signature: signature,
                receivedAt: receivedAt,
                source: source,
                hidden: hidden,
                deleted: deleted,
                imageHash: imageHash,
                imageThumb: imageThumb,
                imageW: imageW,
                imageH: imageH,
                imageMime: imageMime,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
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
      (Post, BaseReferences<_$AppDatabase, $PostsTable, Post>),
      Post,
      PrefetchHooks Function()
    >;
typedef $$TombstonesTableCreateCompanionBuilder =
    TombstonesCompanion Function({
      required String postId,
      Value<int> protocolVersion,
      required String authorKey,
      required int deletedAt,
      required int expiresAt,
      required Uint8List signature,
      Value<int> rowid,
    });
typedef $$TombstonesTableUpdateCompanionBuilder =
    TombstonesCompanion Function({
      Value<String> postId,
      Value<int> protocolVersion,
      Value<String> authorKey,
      Value<int> deletedAt,
      Value<int> expiresAt,
      Value<Uint8List> signature,
      Value<int> rowid,
    });

class $$TombstonesTableFilterComposer
    extends Composer<_$AppDatabase, $TombstonesTable> {
  $$TombstonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get protocolVersion => $composableBuilder(
    column: $table.protocolVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorKey => $composableBuilder(
    column: $table.authorKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get signature => $composableBuilder(
    column: $table.signature,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TombstonesTableOrderingComposer
    extends Composer<_$AppDatabase, $TombstonesTable> {
  $$TombstonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get protocolVersion => $composableBuilder(
    column: $table.protocolVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorKey => $composableBuilder(
    column: $table.authorKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get signature => $composableBuilder(
    column: $table.signature,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TombstonesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TombstonesTable> {
  $$TombstonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get postId =>
      $composableBuilder(column: $table.postId, builder: (column) => column);

  GeneratedColumn<int> get protocolVersion => $composableBuilder(
    column: $table.protocolVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorKey =>
      $composableBuilder(column: $table.authorKey, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<Uint8List> get signature =>
      $composableBuilder(column: $table.signature, builder: (column) => column);
}

class $$TombstonesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TombstonesTable,
          Tombstone,
          $$TombstonesTableFilterComposer,
          $$TombstonesTableOrderingComposer,
          $$TombstonesTableAnnotationComposer,
          $$TombstonesTableCreateCompanionBuilder,
          $$TombstonesTableUpdateCompanionBuilder,
          (
            Tombstone,
            BaseReferences<_$AppDatabase, $TombstonesTable, Tombstone>,
          ),
          Tombstone,
          PrefetchHooks Function()
        > {
  $$TombstonesTableTableManager(_$AppDatabase db, $TombstonesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TombstonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TombstonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TombstonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> postId = const Value.absent(),
                Value<int> protocolVersion = const Value.absent(),
                Value<String> authorKey = const Value.absent(),
                Value<int> deletedAt = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
                Value<Uint8List> signature = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TombstonesCompanion(
                postId: postId,
                protocolVersion: protocolVersion,
                authorKey: authorKey,
                deletedAt: deletedAt,
                expiresAt: expiresAt,
                signature: signature,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String postId,
                Value<int> protocolVersion = const Value.absent(),
                required String authorKey,
                required int deletedAt,
                required int expiresAt,
                required Uint8List signature,
                Value<int> rowid = const Value.absent(),
              }) => TombstonesCompanion.insert(
                postId: postId,
                protocolVersion: protocolVersion,
                authorKey: authorKey,
                deletedAt: deletedAt,
                expiresAt: expiresAt,
                signature: signature,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TombstonesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TombstonesTable,
      Tombstone,
      $$TombstonesTableFilterComposer,
      $$TombstonesTableOrderingComposer,
      $$TombstonesTableAnnotationComposer,
      $$TombstonesTableCreateCompanionBuilder,
      $$TombstonesTableUpdateCompanionBuilder,
      (Tombstone, BaseReferences<_$AppDatabase, $TombstonesTable, Tombstone>),
      Tombstone,
      PrefetchHooks Function()
    >;
typedef $$AuthorsTableCreateCompanionBuilder =
    AuthorsCompanion Function({
      required String authorKey,
      required String lastKnownName,
      Value<bool> blocked,
      Value<bool> trusted,
      Value<int> hiddenPostCount,
      Value<int> rowid,
    });
typedef $$AuthorsTableUpdateCompanionBuilder =
    AuthorsCompanion Function({
      Value<String> authorKey,
      Value<String> lastKnownName,
      Value<bool> blocked,
      Value<bool> trusted,
      Value<int> hiddenPostCount,
      Value<int> rowid,
    });

class $$AuthorsTableFilterComposer
    extends Composer<_$AppDatabase, $AuthorsTable> {
  $$AuthorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get authorKey => $composableBuilder(
    column: $table.authorKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastKnownName => $composableBuilder(
    column: $table.lastKnownName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get blocked => $composableBuilder(
    column: $table.blocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get trusted => $composableBuilder(
    column: $table.trusted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hiddenPostCount => $composableBuilder(
    column: $table.hiddenPostCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuthorsTableOrderingComposer
    extends Composer<_$AppDatabase, $AuthorsTable> {
  $$AuthorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get authorKey => $composableBuilder(
    column: $table.authorKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastKnownName => $composableBuilder(
    column: $table.lastKnownName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get blocked => $composableBuilder(
    column: $table.blocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get trusted => $composableBuilder(
    column: $table.trusted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hiddenPostCount => $composableBuilder(
    column: $table.hiddenPostCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuthorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AuthorsTable> {
  $$AuthorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get authorKey =>
      $composableBuilder(column: $table.authorKey, builder: (column) => column);

  GeneratedColumn<String> get lastKnownName => $composableBuilder(
    column: $table.lastKnownName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get blocked =>
      $composableBuilder(column: $table.blocked, builder: (column) => column);

  GeneratedColumn<bool> get trusted =>
      $composableBuilder(column: $table.trusted, builder: (column) => column);

  GeneratedColumn<int> get hiddenPostCount => $composableBuilder(
    column: $table.hiddenPostCount,
    builder: (column) => column,
  );
}

class $$AuthorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AuthorsTable,
          Author,
          $$AuthorsTableFilterComposer,
          $$AuthorsTableOrderingComposer,
          $$AuthorsTableAnnotationComposer,
          $$AuthorsTableCreateCompanionBuilder,
          $$AuthorsTableUpdateCompanionBuilder,
          (Author, BaseReferences<_$AppDatabase, $AuthorsTable, Author>),
          Author,
          PrefetchHooks Function()
        > {
  $$AuthorsTableTableManager(_$AppDatabase db, $AuthorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuthorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuthorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuthorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> authorKey = const Value.absent(),
                Value<String> lastKnownName = const Value.absent(),
                Value<bool> blocked = const Value.absent(),
                Value<bool> trusted = const Value.absent(),
                Value<int> hiddenPostCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuthorsCompanion(
                authorKey: authorKey,
                lastKnownName: lastKnownName,
                blocked: blocked,
                trusted: trusted,
                hiddenPostCount: hiddenPostCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String authorKey,
                required String lastKnownName,
                Value<bool> blocked = const Value.absent(),
                Value<bool> trusted = const Value.absent(),
                Value<int> hiddenPostCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuthorsCompanion.insert(
                authorKey: authorKey,
                lastKnownName: lastKnownName,
                blocked: blocked,
                trusted: trusted,
                hiddenPostCount: hiddenPostCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuthorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AuthorsTable,
      Author,
      $$AuthorsTableFilterComposer,
      $$AuthorsTableOrderingComposer,
      $$AuthorsTableAnnotationComposer,
      $$AuthorsTableCreateCompanionBuilder,
      $$AuthorsTableUpdateCompanionBuilder,
      (Author, BaseReferences<_$AppDatabase, $AuthorsTable, Author>),
      Author,
      PrefetchHooks Function()
    >;
typedef $$ReactionsTableCreateCompanionBuilder =
    ReactionsCompanion Function({
      required String postId,
      required String reactorKey,
      Value<int> protocolVersion,
      required String type,
      required int createdAt,
      required Uint8List signature,
      Value<int> rowid,
    });
typedef $$ReactionsTableUpdateCompanionBuilder =
    ReactionsCompanion Function({
      Value<String> postId,
      Value<String> reactorKey,
      Value<int> protocolVersion,
      Value<String> type,
      Value<int> createdAt,
      Value<Uint8List> signature,
      Value<int> rowid,
    });

class $$ReactionsTableFilterComposer
    extends Composer<_$AppDatabase, $ReactionsTable> {
  $$ReactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reactorKey => $composableBuilder(
    column: $table.reactorKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get protocolVersion => $composableBuilder(
    column: $table.protocolVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get signature => $composableBuilder(
    column: $table.signature,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReactionsTable> {
  $$ReactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reactorKey => $composableBuilder(
    column: $table.reactorKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get protocolVersion => $composableBuilder(
    column: $table.protocolVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get signature => $composableBuilder(
    column: $table.signature,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReactionsTable> {
  $$ReactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get postId =>
      $composableBuilder(column: $table.postId, builder: (column) => column);

  GeneratedColumn<String> get reactorKey => $composableBuilder(
    column: $table.reactorKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get protocolVersion => $composableBuilder(
    column: $table.protocolVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<Uint8List> get signature =>
      $composableBuilder(column: $table.signature, builder: (column) => column);
}

class $$ReactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReactionsTable,
          Reaction,
          $$ReactionsTableFilterComposer,
          $$ReactionsTableOrderingComposer,
          $$ReactionsTableAnnotationComposer,
          $$ReactionsTableCreateCompanionBuilder,
          $$ReactionsTableUpdateCompanionBuilder,
          (Reaction, BaseReferences<_$AppDatabase, $ReactionsTable, Reaction>),
          Reaction,
          PrefetchHooks Function()
        > {
  $$ReactionsTableTableManager(_$AppDatabase db, $ReactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> postId = const Value.absent(),
                Value<String> reactorKey = const Value.absent(),
                Value<int> protocolVersion = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<Uint8List> signature = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReactionsCompanion(
                postId: postId,
                reactorKey: reactorKey,
                protocolVersion: protocolVersion,
                type: type,
                createdAt: createdAt,
                signature: signature,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String postId,
                required String reactorKey,
                Value<int> protocolVersion = const Value.absent(),
                required String type,
                required int createdAt,
                required Uint8List signature,
                Value<int> rowid = const Value.absent(),
              }) => ReactionsCompanion.insert(
                postId: postId,
                reactorKey: reactorKey,
                protocolVersion: protocolVersion,
                type: type,
                createdAt: createdAt,
                signature: signature,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReactionsTable,
      Reaction,
      $$ReactionsTableFilterComposer,
      $$ReactionsTableOrderingComposer,
      $$ReactionsTableAnnotationComposer,
      $$ReactionsTableCreateCompanionBuilder,
      $$ReactionsTableUpdateCompanionBuilder,
      (Reaction, BaseReferences<_$AppDatabase, $ReactionsTable, Reaction>),
      Reaction,
      PrefetchHooks Function()
    >;
typedef $$ImagesTableCreateCompanionBuilder =
    ImagesCompanion Function({
      required String hashHex,
      required String path,
      required int size,
      required int lastUsedAt,
      required String state,
      Value<int> rowid,
    });
typedef $$ImagesTableUpdateCompanionBuilder =
    ImagesCompanion Function({
      Value<String> hashHex,
      Value<String> path,
      Value<int> size,
      Value<int> lastUsedAt,
      Value<String> state,
      Value<int> rowid,
    });

class $$ImagesTableFilterComposer
    extends Composer<_$AppDatabase, $ImagesTable> {
  $$ImagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get hashHex => $composableBuilder(
    column: $table.hashHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImagesTableOrderingComposer
    extends Composer<_$AppDatabase, $ImagesTable> {
  $$ImagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get hashHex => $composableBuilder(
    column: $table.hashHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImagesTable> {
  $$ImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get hashHex =>
      $composableBuilder(column: $table.hashHex, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);
}

class $$ImagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImagesTable,
          Image,
          $$ImagesTableFilterComposer,
          $$ImagesTableOrderingComposer,
          $$ImagesTableAnnotationComposer,
          $$ImagesTableCreateCompanionBuilder,
          $$ImagesTableUpdateCompanionBuilder,
          (Image, BaseReferences<_$AppDatabase, $ImagesTable, Image>),
          Image,
          PrefetchHooks Function()
        > {
  $$ImagesTableTableManager(_$AppDatabase db, $ImagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> hashHex = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<int> lastUsedAt = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImagesCompanion(
                hashHex: hashHex,
                path: path,
                size: size,
                lastUsedAt: lastUsedAt,
                state: state,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String hashHex,
                required String path,
                required int size,
                required int lastUsedAt,
                required String state,
                Value<int> rowid = const Value.absent(),
              }) => ImagesCompanion.insert(
                hashHex: hashHex,
                path: path,
                size: size,
                lastUsedAt: lastUsedAt,
                state: state,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImagesTable,
      Image,
      $$ImagesTableFilterComposer,
      $$ImagesTableOrderingComposer,
      $$ImagesTableAnnotationComposer,
      $$ImagesTableCreateCompanionBuilder,
      $$ImagesTableUpdateCompanionBuilder,
      (Image, BaseReferences<_$AppDatabase, $ImagesTable, Image>),
      Image,
      PrefetchHooks Function()
    >;
typedef $$SyncLogsTableCreateCompanionBuilder =
    SyncLogsCompanion Function({
      Value<int> id,
      required String sessionId,
      required int startedAt,
      required String peerToken,
      Value<int> postsSent,
      Value<int> postsReceived,
      Value<int> dropped,
      required String outcome,
    });
typedef $$SyncLogsTableUpdateCompanionBuilder =
    SyncLogsCompanion Function({
      Value<int> id,
      Value<String> sessionId,
      Value<int> startedAt,
      Value<String> peerToken,
      Value<int> postsSent,
      Value<int> postsReceived,
      Value<int> dropped,
      Value<String> outcome,
    });

class $$SyncLogsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncLogsTable> {
  $$SyncLogsTableFilterComposer({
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

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get peerToken => $composableBuilder(
    column: $table.peerToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get postsSent => $composableBuilder(
    column: $table.postsSent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get postsReceived => $composableBuilder(
    column: $table.postsReceived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dropped => $composableBuilder(
    column: $table.dropped,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncLogsTable> {
  $$SyncLogsTableOrderingComposer({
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

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get peerToken => $composableBuilder(
    column: $table.peerToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get postsSent => $composableBuilder(
    column: $table.postsSent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get postsReceived => $composableBuilder(
    column: $table.postsReceived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dropped => $composableBuilder(
    column: $table.dropped,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncLogsTable> {
  $$SyncLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get peerToken =>
      $composableBuilder(column: $table.peerToken, builder: (column) => column);

  GeneratedColumn<int> get postsSent =>
      $composableBuilder(column: $table.postsSent, builder: (column) => column);

  GeneratedColumn<int> get postsReceived => $composableBuilder(
    column: $table.postsReceived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dropped =>
      $composableBuilder(column: $table.dropped, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);
}

class $$SyncLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncLogsTable,
          SyncLog,
          $$SyncLogsTableFilterComposer,
          $$SyncLogsTableOrderingComposer,
          $$SyncLogsTableAnnotationComposer,
          $$SyncLogsTableCreateCompanionBuilder,
          $$SyncLogsTableUpdateCompanionBuilder,
          (SyncLog, BaseReferences<_$AppDatabase, $SyncLogsTable, SyncLog>),
          SyncLog,
          PrefetchHooks Function()
        > {
  $$SyncLogsTableTableManager(_$AppDatabase db, $SyncLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<String> peerToken = const Value.absent(),
                Value<int> postsSent = const Value.absent(),
                Value<int> postsReceived = const Value.absent(),
                Value<int> dropped = const Value.absent(),
                Value<String> outcome = const Value.absent(),
              }) => SyncLogsCompanion(
                id: id,
                sessionId: sessionId,
                startedAt: startedAt,
                peerToken: peerToken,
                postsSent: postsSent,
                postsReceived: postsReceived,
                dropped: dropped,
                outcome: outcome,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sessionId,
                required int startedAt,
                required String peerToken,
                Value<int> postsSent = const Value.absent(),
                Value<int> postsReceived = const Value.absent(),
                Value<int> dropped = const Value.absent(),
                required String outcome,
              }) => SyncLogsCompanion.insert(
                id: id,
                sessionId: sessionId,
                startedAt: startedAt,
                peerToken: peerToken,
                postsSent: postsSent,
                postsReceived: postsReceived,
                dropped: dropped,
                outcome: outcome,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncLogsTable,
      SyncLog,
      $$SyncLogsTableFilterComposer,
      $$SyncLogsTableOrderingComposer,
      $$SyncLogsTableAnnotationComposer,
      $$SyncLogsTableCreateCompanionBuilder,
      $$SyncLogsTableUpdateCompanionBuilder,
      (SyncLog, BaseReferences<_$AppDatabase, $SyncLogsTable, SyncLog>),
      SyncLog,
      PrefetchHooks Function()
    >;
typedef $$NotifiedPostsTableCreateCompanionBuilder =
    NotifiedPostsCompanion Function({
      required String postId,
      required int notifiedAt,
      Value<int> rowid,
    });
typedef $$NotifiedPostsTableUpdateCompanionBuilder =
    NotifiedPostsCompanion Function({
      Value<String> postId,
      Value<int> notifiedAt,
      Value<int> rowid,
    });

class $$NotifiedPostsTableFilterComposer
    extends Composer<_$AppDatabase, $NotifiedPostsTable> {
  $$NotifiedPostsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notifiedAt => $composableBuilder(
    column: $table.notifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotifiedPostsTableOrderingComposer
    extends Composer<_$AppDatabase, $NotifiedPostsTable> {
  $$NotifiedPostsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notifiedAt => $composableBuilder(
    column: $table.notifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotifiedPostsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotifiedPostsTable> {
  $$NotifiedPostsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get postId =>
      $composableBuilder(column: $table.postId, builder: (column) => column);

  GeneratedColumn<int> get notifiedAt => $composableBuilder(
    column: $table.notifiedAt,
    builder: (column) => column,
  );
}

class $$NotifiedPostsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotifiedPostsTable,
          NotifiedPost,
          $$NotifiedPostsTableFilterComposer,
          $$NotifiedPostsTableOrderingComposer,
          $$NotifiedPostsTableAnnotationComposer,
          $$NotifiedPostsTableCreateCompanionBuilder,
          $$NotifiedPostsTableUpdateCompanionBuilder,
          (
            NotifiedPost,
            BaseReferences<_$AppDatabase, $NotifiedPostsTable, NotifiedPost>,
          ),
          NotifiedPost,
          PrefetchHooks Function()
        > {
  $$NotifiedPostsTableTableManager(_$AppDatabase db, $NotifiedPostsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotifiedPostsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotifiedPostsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotifiedPostsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> postId = const Value.absent(),
                Value<int> notifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotifiedPostsCompanion(
                postId: postId,
                notifiedAt: notifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String postId,
                required int notifiedAt,
                Value<int> rowid = const Value.absent(),
              }) => NotifiedPostsCompanion.insert(
                postId: postId,
                notifiedAt: notifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotifiedPostsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotifiedPostsTable,
      NotifiedPost,
      $$NotifiedPostsTableFilterComposer,
      $$NotifiedPostsTableOrderingComposer,
      $$NotifiedPostsTableAnnotationComposer,
      $$NotifiedPostsTableCreateCompanionBuilder,
      $$NotifiedPostsTableUpdateCompanionBuilder,
      (
        NotifiedPost,
        BaseReferences<_$AppDatabase, $NotifiedPostsTable, NotifiedPost>,
      ),
      NotifiedPost,
      PrefetchHooks Function()
    >;
typedef $$HelpNotifyThrottlesTableCreateCompanionBuilder =
    HelpNotifyThrottlesCompanion Function({
      required String postId,
      required int lastNotifiedAt,
      Value<int> rowid,
    });
typedef $$HelpNotifyThrottlesTableUpdateCompanionBuilder =
    HelpNotifyThrottlesCompanion Function({
      Value<String> postId,
      Value<int> lastNotifiedAt,
      Value<int> rowid,
    });

class $$HelpNotifyThrottlesTableFilterComposer
    extends Composer<_$AppDatabase, $HelpNotifyThrottlesTable> {
  $$HelpNotifyThrottlesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastNotifiedAt => $composableBuilder(
    column: $table.lastNotifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HelpNotifyThrottlesTableOrderingComposer
    extends Composer<_$AppDatabase, $HelpNotifyThrottlesTable> {
  $$HelpNotifyThrottlesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastNotifiedAt => $composableBuilder(
    column: $table.lastNotifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HelpNotifyThrottlesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HelpNotifyThrottlesTable> {
  $$HelpNotifyThrottlesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get postId =>
      $composableBuilder(column: $table.postId, builder: (column) => column);

  GeneratedColumn<int> get lastNotifiedAt => $composableBuilder(
    column: $table.lastNotifiedAt,
    builder: (column) => column,
  );
}

class $$HelpNotifyThrottlesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HelpNotifyThrottlesTable,
          HelpNotifyThrottle,
          $$HelpNotifyThrottlesTableFilterComposer,
          $$HelpNotifyThrottlesTableOrderingComposer,
          $$HelpNotifyThrottlesTableAnnotationComposer,
          $$HelpNotifyThrottlesTableCreateCompanionBuilder,
          $$HelpNotifyThrottlesTableUpdateCompanionBuilder,
          (
            HelpNotifyThrottle,
            BaseReferences<
              _$AppDatabase,
              $HelpNotifyThrottlesTable,
              HelpNotifyThrottle
            >,
          ),
          HelpNotifyThrottle,
          PrefetchHooks Function()
        > {
  $$HelpNotifyThrottlesTableTableManager(
    _$AppDatabase db,
    $HelpNotifyThrottlesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HelpNotifyThrottlesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HelpNotifyThrottlesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$HelpNotifyThrottlesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> postId = const Value.absent(),
                Value<int> lastNotifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HelpNotifyThrottlesCompanion(
                postId: postId,
                lastNotifiedAt: lastNotifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String postId,
                required int lastNotifiedAt,
                Value<int> rowid = const Value.absent(),
              }) => HelpNotifyThrottlesCompanion.insert(
                postId: postId,
                lastNotifiedAt: lastNotifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HelpNotifyThrottlesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HelpNotifyThrottlesTable,
      HelpNotifyThrottle,
      $$HelpNotifyThrottlesTableFilterComposer,
      $$HelpNotifyThrottlesTableOrderingComposer,
      $$HelpNotifyThrottlesTableAnnotationComposer,
      $$HelpNotifyThrottlesTableCreateCompanionBuilder,
      $$HelpNotifyThrottlesTableUpdateCompanionBuilder,
      (
        HelpNotifyThrottle,
        BaseReferences<
          _$AppDatabase,
          $HelpNotifyThrottlesTable,
          HelpNotifyThrottle
        >,
      ),
      HelpNotifyThrottle,
      PrefetchHooks Function()
    >;
typedef $$SettingsKvTableCreateCompanionBuilder =
    SettingsKvCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsKvTableUpdateCompanionBuilder =
    SettingsKvCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsKvTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsKvTable> {
  $$SettingsKvTableFilterComposer({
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

class $$SettingsKvTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsKvTable> {
  $$SettingsKvTableOrderingComposer({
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

class $$SettingsKvTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsKvTable> {
  $$SettingsKvTableAnnotationComposer({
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

class $$SettingsKvTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsKvTable,
          SettingsKvData,
          $$SettingsKvTableFilterComposer,
          $$SettingsKvTableOrderingComposer,
          $$SettingsKvTableAnnotationComposer,
          $$SettingsKvTableCreateCompanionBuilder,
          $$SettingsKvTableUpdateCompanionBuilder,
          (
            SettingsKvData,
            BaseReferences<_$AppDatabase, $SettingsKvTable, SettingsKvData>,
          ),
          SettingsKvData,
          PrefetchHooks Function()
        > {
  $$SettingsKvTableTableManager(_$AppDatabase db, $SettingsKvTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsKvTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsKvTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsKvTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsKvCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsKvCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsKvTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsKvTable,
      SettingsKvData,
      $$SettingsKvTableFilterComposer,
      $$SettingsKvTableOrderingComposer,
      $$SettingsKvTableAnnotationComposer,
      $$SettingsKvTableCreateCompanionBuilder,
      $$SettingsKvTableUpdateCompanionBuilder,
      (
        SettingsKvData,
        BaseReferences<_$AppDatabase, $SettingsKvTable, SettingsKvData>,
      ),
      SettingsKvData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PostsTableTableManager get posts =>
      $$PostsTableTableManager(_db, _db.posts);
  $$TombstonesTableTableManager get tombstones =>
      $$TombstonesTableTableManager(_db, _db.tombstones);
  $$AuthorsTableTableManager get authors =>
      $$AuthorsTableTableManager(_db, _db.authors);
  $$ReactionsTableTableManager get reactions =>
      $$ReactionsTableTableManager(_db, _db.reactions);
  $$ImagesTableTableManager get images =>
      $$ImagesTableTableManager(_db, _db.images);
  $$SyncLogsTableTableManager get syncLogs =>
      $$SyncLogsTableTableManager(_db, _db.syncLogs);
  $$NotifiedPostsTableTableManager get notifiedPosts =>
      $$NotifiedPostsTableTableManager(_db, _db.notifiedPosts);
  $$HelpNotifyThrottlesTableTableManager get helpNotifyThrottles =>
      $$HelpNotifyThrottlesTableTableManager(_db, _db.helpNotifyThrottles);
  $$SettingsKvTableTableManager get settingsKv =>
      $$SettingsKvTableTableManager(_db, _db.settingsKv);
}
