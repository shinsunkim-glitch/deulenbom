import 'user_model.dart';

class RoomConfig {
  final String key;
  final String name;
  final List<UserId> members;

  const RoomConfig({
    required this.key,
    required this.name,
    required this.members,
  });

  static const List<RoomConfig> presets = [
    RoomConfig(
      key: 'all',
      name: '가족 전체',
      members: [UserId.mom, UserId.dad, UserId.son, UserId.dau],
    ),
    RoomConfig(key: 'ms', name: '김신선 + 노들', members: [UserId.mom, UserId.son]),
    RoomConfig(key: 'md2', name: '김신선 + 노봄', members: [UserId.mom, UserId.dau]),
    RoomConfig(key: 'ds', name: '노우선 + 노들', members: [UserId.dad, UserId.son]),
    RoomConfig(key: 'dd2', name: '노우선 + 노봄', members: [UserId.dad, UserId.dau]),
    RoomConfig(key: 'par', name: '김신선 + 노우선', members: [UserId.mom, UserId.dad]),
    RoomConfig(key: 'kids', name: '노들 + 노봄', members: [UserId.son, UserId.dau]),
  ];
}

class ChatMessage {
  final int id;
  final UserId sender;
  final String text;
  final String timestamp;
  final List<UserId> readBy;
  final String? imageUrl;

  ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    required this.readBy,
    this.imageUrl,
  });

  ChatMessage copyWith({List<UserId>? readBy}) => ChatMessage(
    id: id,
    sender: sender,
    text: text,
    timestamp: timestamp,
    readBy: readBy ?? this.readBy,
    imageUrl: imageUrl,
      );
}

class ChatRoom {
  final int id;
  final RoomConfig config;
  final List<ChatMessage> messages;

  ChatRoom({required this.id, required this.config, required this.messages});

  int unreadCount() {
    int count = 0;
    for (final msg in messages) {
      final unread = config.members.where((m) => !msg.readBy.contains(m)).length;
      if (unread > 0) count++;
    }
    return count;
  }

  String get lastMessagePreview => messages.isEmpty ? '' : messages.last.text;

  ChatRoom copyWith({List<ChatMessage>? messages}) =>
      ChatRoom(id: id, config: config, messages: messages ?? this.messages);
}

List<ChatRoom> buildInitialRooms() => [
      ChatRoom(id: 0, config: RoomConfig.presets[0], messages: [
        ChatMessage(
          id: 1,
          sender: UserId.dad,
          text: '오늘 저녁 뭐 먹어요?',
          timestamp: '09:12',
          readBy: [UserId.dad, UserId.mom, UserId.son, UserId.dau],
        ),
        ChatMessage(
          id: 2,
          sender: UserId.mom,
          text: '된장찌개 어때요?',
          timestamp: '09:15',
          readBy: [UserId.dad, UserId.mom],
        ),
        ChatMessage(
          id: 3,
          sender: UserId.son,
          text: '저 오늘 늦어요 ㅠ',
          timestamp: '09:20',
          readBy: [UserId.son],
        ),
        ChatMessage(
          id: 4,
          sender: UserId.dau,
          text: '저도요 🙋‍♀️',
          timestamp: '09:22',
          readBy: [UserId.dau],
        ),
      ]),
      ChatRoom(id: 1, config: RoomConfig.presets[1], messages: [
        ChatMessage(
          id: 5,
          sender: UserId.mom,
          text: '학원 잘 다녀왔어?',
          timestamp: '17:30',
          readBy: [UserId.mom, UserId.son],
        ),
        ChatMessage(
          id: 6,
          sender: UserId.son,
          text: '네! 시험 잘 봤어요 😊',
          timestamp: '17:35',
          readBy: [UserId.son],
        ),
      ]),
    ];
