import 'package:mime/mime.dart';
import 'package:nerimobile/models/user.dart';

enum MessageType {
  content(0),
  joinServer(1),
  leaveServer(2),
  kickUser(3),
  banUser(4),
  callStarted(5),
  bumpServer(6),
  pinnedMessage(7);

  final int value;
  const MessageType(this.value);

  static final _byValue = {for (final t in MessageType.values) t.value: t};
  static MessageType fromValue(int? value) =>
      _byValue[value ?? 0] ?? MessageType.content;
}

class Message {
  final String id;
  final MessageType type;
  final String content;
  final String channelId;
  final User createdBy;
  final List<User> mentions;
  final List<Attachment> attachments;
  final int createdAt;
  final int? editedAt;
  final Embed? embed;
  final Object? htmlEmbed;
  final List<ReplyMessage> replyMessages;
  final List<PartialMessage> quotedMessages;

  Message({
    required this.id,
    required this.content,
    this.type = MessageType.content,
    required this.channelId,
    required this.createdBy,
    required this.attachments,
    required this.createdAt,
    this.editedAt,
    this.embed,
    this.htmlEmbed,
    this.mentions = const [],
    this.replyMessages = const [],
    this.quotedMessages = const [],
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
    id: json['id'],
    type: MessageType.fromValue(json['type'] as int?),
    content: json['content'] ?? '',
    channelId: json['channelId'],
    createdAt: json['createdAt'] as int,
    editedAt: json['editedAt'] as int?,
    createdBy: User.fromJson(json['createdBy']),
    mentions: (json['mentions'] as List).map((m) => User.fromJson(m)).toList(),
    embed: json['embed'] != null ? Embed.fromJson(json['embed']) : null,
    htmlEmbed: json['htmlEmbed'],
    attachments: (json['attachments'] as List)
        .map((a) => Attachment.fromJson(a))
        .toList(),
    replyMessages: (json['replyMessages'] as List? ?? [])
        .map((r) => ReplyMessage.fromJson(r))
        .toList(),
    quotedMessages: (json['quotedMessages'] as List? ?? [])
        .map((q) => PartialMessage.fromJson(q))
        .toList(),
  );

  Message copyWith(Map<String, dynamic> partial) {
    return Message(
      id: id,
      type: type,
      content: partial["content"] ?? content,
      channelId: channelId,
      createdBy: createdBy,
      mentions: mentions,
      attachments: attachments,
      createdAt: createdAt,
      editedAt: partial["editedAt"] ?? editedAt,
      embed: partial.containsKey("embed")
          ? (partial["embed"] != null ? Embed.fromJson(partial["embed"]) : null)
          : embed,
      htmlEmbed: partial.containsKey("htmlEmbed")
          ? partial["htmlEmbed"]
          : htmlEmbed,
      replyMessages: replyMessages,
      quotedMessages: quotedMessages,
    );
  }
}

class Attachment {
  final String id;
  final String provider;
  final String? fileId;
  final String? path;

  final String? mime;
  final int? width;
  final int? height;
  final int? filesize;
  final int? duration;
  final int? expireAt;

  final bool onDevice;

  Attachment({
    required this.id,
    this.onDevice = false,
    this.provider = 'local',
    this.fileId,
    this.path,
    this.mime,
    this.width,
    this.height,
    this.filesize,
    this.duration,
    this.expireAt,
  });

  bool get isExpired =>
      expireAt != null && expireAt! <= DateTime.now().millisecondsSinceEpoch;

  bool get isImage => _isKind('image');
  bool get isVideo => _isKind('video');
  bool get isAudio => _isKind('audio');
  bool get isAnimated =>
      _mime == 'image/gif' || (path?.endsWith('#a') ?? false);

  bool _isKind(String kind) => _mime?.startsWith('$kind/') ?? false;

  String? get _mime {
    final ownMime = mime;
    final ownPath = path;
    return (ownMime != null && ownMime.isNotEmpty)
        ? ownMime
        : (ownPath != null ? lookupMimeType(ownPath) : null);
  }

  factory Attachment.fromJson(Map<String, dynamic> json) => Attachment(
    id: json['id'],
    provider: json['provider'] ?? 'local',
    fileId: json['fileId'] as String?,
    path: json['path'] as String?,
    mime: json['mime'] as String?,
    width: json['width'] as int?,
    height: json['height'] as int?,
    filesize: json['filesize'] as int?,
    duration: json['duration'] as int?,
    expireAt: json['expireAt'] as int?,
  );
}

enum EmbedType { image }

class Embed {
  final String? type;
  final String? title;
  final String? description;
  final String? url;
  final String? origUrl;
  final String? siteName;
  final bool? animated;
  final String? imageMime;
  final int? imageWidth;
  final int? imageHeight;
  final String? imageUrl;
  final String? domain;
  final String? channelName;
  final String? uploadDate;
  final String? viewCount;

  bool get isImage => type == 'image';
  bool get hasDetails =>
      title != null || description != null || siteName != null;

  String? get imageSource => switch (imageUrl) {
    null => null,
    final url when url.startsWith('https://') || url.startsWith('http://') =>
      url,
    final url => 'https://$domain/$url',
  };

  Embed({
    this.type,
    this.domain,
    this.title,
    this.description,
    this.url,
    this.origUrl,
    this.siteName,
    this.animated,
    this.imageWidth,
    this.imageHeight,
    this.imageMime,
    this.imageUrl,
    this.channelName,
    this.uploadDate,
    this.viewCount,
  });

  factory Embed.fromJson(Map<String, dynamic> json) => Embed(
    type: json['type'] as String?,
    title: json['title'] as String?,
    description: json['description'] as String?,
    url: json['url'] as String?,
    origUrl: json['origUrl'] as String?,
    siteName: json['siteName'] as String?,
    animated: json['animated'] as bool?,
    imageWidth: json['imageWidth'] == null
        ? null
        : int.tryParse(json['imageWidth'].toString()),
    imageHeight: json['imageHeight'] == null
        ? null
        : int.tryParse(json['imageHeight'].toString()),
    imageMime: json['imageMime'] as String?,
    imageUrl: json['imageUrl'] as String?,
    domain: json['domain'] as String?,
    channelName: json['channelName'] as String?,
    uploadDate: json['uploadDate'] as String?,
    viewCount: json['viewCount']?.toString(),
  );
}

class ReplyMessage {
  final PartialMessage? replyToMessage;

  ReplyMessage({this.replyToMessage});

  factory ReplyMessage.fromJson(Map<String, dynamic> json) => ReplyMessage(
    replyToMessage: json['replyToMessage'] != null
        ? PartialMessage.fromJson(json['replyToMessage'])
        : null,
  );
}

// used for replies
class PartialMessage {
  final String id;
  final String content;
  final int createdAt;
  final User createdBy;
  final List<Attachment> attachments;
  final List<User> mentions;

  PartialMessage({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.createdBy,
    required this.attachments,
    this.mentions = const [],
  });

  factory PartialMessage.of(Message message) => PartialMessage(
    id: message.id,
    content: message.content,
    createdAt: message.createdAt,
    createdBy: message.createdBy,
    attachments: message.attachments,
    mentions: message.mentions,
  );

  factory PartialMessage.fromJson(Map<String, dynamic> json) => PartialMessage(
    id: json['id'],
    content: json['content'],
    createdAt: json['createdAt'] as int,
    createdBy: User.fromJson(json['createdBy']),
    attachments: (json['attachments'] as List? ?? [])
        .map((a) => Attachment.fromJson(a))
        .toList(),
    mentions: (json['mentions'] as List? ?? [])
        .map((m) => User.fromJson(m))
        .toList(),
  );
}
