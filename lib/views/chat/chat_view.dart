import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_theme.dart';
import '../../models/app_state.dart';
import '../../models/chat_model.dart';
import '../../models/user_model.dart';

class ChatView extends StatelessWidget {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = AppLayout.isDesktop(context);
    return isDesktop ? const _DesktopChatLayout() : const _MobileChatLayout();
  }
}

class _DesktopChatLayout extends StatelessWidget {
  const _DesktopChatLayout();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: AppDecorations.cardMd(),
          child: const Row(
            children: [
              SizedBox(width: 210, child: _RoomList()),
              VerticalDivider(width: 1, color: AppColors.border),
              Expanded(child: _ChatMain()),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileChatLayout extends StatelessWidget {
  const _MobileChatLayout();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Column(
      children: [
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            itemCount: state.rooms.length + 1,
            itemBuilder: (context, i) {
              if (i == state.rooms.length) {
                return _MobileRoomChip(
                  label: '+ 새 방',
                  isActive: false,
                  onTap: () {},
                );
              }
              final room = state.rooms[i];
              final uc = room.unreadCount();
              return _MobileRoomChip(
                label: room.config.name,
                badge: uc > 0 ? '$uc' : null,
                isActive: state.currentRoomIndex == i,
                onTap: () => state.selectRoom(i),
              );
            },
          ),
        ),
        const Expanded(child: _ChatMain()),
      ],
    );
  }
}

class _MobileRoomChip extends StatelessWidget {
  final String label;
  final String? badge;
  final bool isActive;
  final VoidCallback onTap;

  const _MobileRoomChip({
    required this.label,
    this.badge,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? AppColors.sage : AppColors.warmWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive ? AppColors.sage : AppColors.borderMid,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isActive ? Colors.white : AppColors.textMid,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.sage,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    fontSize: 9,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RoomList extends StatelessWidget {
  const _RoomList();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    // rooms 목록 필터링
    final visibleRooms = state.rooms
        .where((r) => r.config.members.contains(state.currentUser))
        .toList();
    return Container(
      color: const Color(0xFFF8F6F2),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
            child: Row(
              children: [
                const Text(
                  '채팅방',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMid,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => _NewRoomDialog(state: state),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.sage,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      '+ 새 채팅방',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(6),
              itemCount: visibleRooms.length,
              itemBuilder: (context, i) {
                final room = visibleRooms[i];
                final originalIndex = state.rooms.indexWhere(
                  (r) => r.id == room.id,
                );
                final isActive = state.currentRoomIndex == originalIndex;
                final uc = room.unreadCount();
                return GestureDetector(
                  onTap: () => state.selectRoom(originalIndex),
                  child: Stack(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: isActive
                              ? Colors.white
                              : Colors.white.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isActive
                                ? AppColors.sageLight
                                : AppColors.border,
                            width: isActive ? 1.5 : 1,
                          ),
                          boxShadow: isActive
                              ? [
                                  const BoxShadow(
                                    color: Color(0x12503C28),
                                    blurRadius: 12,
                                    offset: Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                // 아바타들
                                ...room.config.members.map((id) {
                                  final u = UserModel.get(id);
                                  return Container(
                                    width: 20,
                                    height: 20,
                                    margin: const EdgeInsets.only(right: 2),
                                    decoration: BoxDecoration(
                                      color: u.color,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      u.initial,
                                      style: const TextStyle(
                                        fontSize: 8,
                                        color: Colors.white,
                                      ),
                                    ),
                                  );
                                }),
                                const Spacer(),
                                // 삭제 버튼
                                GestureDetector(
                                  onTap: () => showDialog(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text('채팅방 삭제'),
                                      content: Text(
                                        '${room.config.name} 채팅방을 삭제할까요?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text('취소'),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            state.deleteRoom(room.id);
                                            Navigator.pop(context);
                                          },
                                          child: const Text(
                                            '삭제',
                                            style: TextStyle(
                                              color: AppColors.negative,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFCE4EC),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(0xFFEF9A9A),
                                        width: 1,
                                      ),
                                    ),
                                    child: const Text(
                                      '삭제',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: AppColors.negative,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              room.config.name,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    room.lastMessagePreview,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textHint,
                                    ),
                                  ),
                                ),
                                if (uc > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.sage,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '$uc',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NewRoomDialog extends StatefulWidget {
  final AppState state;
  const _NewRoomDialog({required this.state});

  @override
  State<_NewRoomDialog> createState() => _NewRoomDialogState();
}

class _NewRoomDialogState extends State<_NewRoomDialog> {
  RoomConfig? _selected;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.warmWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('새 채팅방 만들기', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            ...RoomConfig.presets.map((config) {
              final isSelected = _selected?.key == config.key;
              return GestureDetector(
                onTap: () => setState(() => _selected = config),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.sagePale : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? AppColors.sage : AppColors.borderMid,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      ...config.members.map((id) {
                        final u = UserModel.get(id);
                        return Container(
                          width: 20,
                          height: 20,
                          margin: const EdgeInsets.only(right: 2),
                          decoration: BoxDecoration(
                            color: u.color,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            u.initial,
                            style: const TextStyle(
                              fontSize: 8,
                              color: Colors.white,
                            ),
                          ),
                        );
                      }),
                      const SizedBox(width: 8),
                      Text(
                        config.name,
                        style: TextStyle(
                          fontSize: 13,
                          color: isSelected
                              ? AppColors.sage
                              : AppColors.textMid,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('취소'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _selected == null
                      ? null
                      : () {
                          widget.state.createRoom(_selected!);
                          Navigator.of(context).pop();
                        },
                  child: const Text('만들기'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMain extends StatefulWidget {
  const _ChatMain();

  @override
  State<_ChatMain> createState() => _ChatMainState();
}

class _ChatMainState extends State<_ChatMain> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage(AppState state) {
    state.sendMessage(_controller.text);
    _controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final room = state.currentRoom;
    // 현재 방 멤버가 아니면 입력창 숨기기
    final isMember = room.config.members.contains(state.currentUser);
    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                room.config.name,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  ...room.config.members.map((id) {
                    final u = UserModel.get(id);
                    return Container(
                      width: 18,
                      height: 18,
                      margin: const EdgeInsets.only(right: 3),
                      decoration: BoxDecoration(
                        color: u.color,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        u.initial,
                        style: const TextStyle(
                          fontSize: 8,
                          color: Colors.white,
                        ),
                      ),
                    );
                  }),
                  const SizedBox(width: 6),
                  Text(
                    room.config.members
                        .map((id) => UserModel.get(id).name)
                        .join(', '),
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSoft,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: room.messages.length,
            itemBuilder: (context, i) {
              final msg = room.messages[i];
              final isMe = msg.sender == state.currentUser;
              final user = UserModel.get(msg.sender);
              final unreadCount = room.config.members
                  .where((uid) => !msg.readBy.contains(uid))
                  .length;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: isMe
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (!isMe) ...[
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: user.color,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          user.initial,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (isMe && unreadCount > 0) ...[
                      Text(
                        '$unreadCount',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.son,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    Column(
                      crossAxisAlignment: isMe
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        if (!isMe)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text(
                              '${user.emoji} ${user.name}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSoft,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.55,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: isMe ? AppColors.sage : Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(18),
                              topRight: const Radius.circular(18),
                              bottomLeft: Radius.circular(isMe ? 18 : 4),
                              bottomRight: Radius.circular(isMe ? 4 : 18),
                            ),
                            border: isMe
                                ? null
                                : Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (msg.imageUrl != null)
                                GestureDetector(
                                  onTap: () =>
                                      launchUrl(Uri.parse(msg.imageUrl!)),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      msg.imageUrl!,
                                      width: 200,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (
                                            context,
                                            error,
                                            stackTrace,
                                          ) => GestureDetector(
                                            onTap: () async {
                                              final uri = Uri.parse(
                                                msg.imageUrl!,
                                              );
                                              if (await canLaunchUrl(uri)) {
                                                await launchUrl(uri);
                                              }
                                            },
                                            child: Container(
                                              width: 200,
                                              height: 150,
                                              decoration: BoxDecoration(
                                                color: AppColors.sagePale,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              alignment: Alignment.center,
                                              child: const Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.image,
                                                    color: AppColors.sage,
                                                    size: 32,
                                                  ),
                                                  SizedBox(height: 8),
                                                  Text(
                                                    '사진 보기',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: AppColors.sage,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                    ),
                                  ),
                                ),
                              if (msg.imageUrl != null && msg.text.isNotEmpty)
                                const SizedBox(height: 6),
                              if (msg.text.isNotEmpty)
                                Text(
                                  msg.text,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: isMe
                                        ? Colors.white
                                        : AppColors.textDark,
                                    height: 1.55,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          msg.timestamp,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        if (isMember)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => context.read<AppState>().sendImage(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.sagePale,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.photo,
                      size: 18,
                      color: AppColors.sage,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: '메시지를 입력하세요...',
                    ),
                    onSubmitted: (_) => _sendMessage(state),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _sendMessage(state),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.sage,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      '➤',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            color: AppColors.warmWhite,
            padding: const EdgeInsets.all(16),
            child: const Center(
              child: Text(
                '이 채팅방의 멤버가 아니에요',
                style: TextStyle(color: AppColors.textHint, fontSize: 13),
              ),
            ),
          ),
      ],
    );
  }
}
