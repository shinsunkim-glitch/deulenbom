import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/app_state.dart';
import '../../models/chat_model.dart';
import '../../models/user_model.dart';
import '../chat/chat_view.dart';
import '../calendar/calendar_view.dart';
import '../works/works_view.dart';

class MainLayout extends StatelessWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = AppLayout.isDesktop(context);
    return isDesktop ? const _DesktopLayout() : const _MobileLayout();
  }
}

class _DesktopLayout extends StatelessWidget {
  const _DesktopLayout();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.cream,
      body: Row(
        children: [
          SizedBox(width: AppLayout.sidebarWidth, child: _Sidebar()),
          VerticalDivider(width: 1, color: AppColors.border),
          Expanded(child: _MainContent()),
        ],
      ),
    );
  }
}

class _MobileLayout extends StatelessWidget {
  const _MobileLayout();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: _MobileTopBar(),
      body: const _MainContent(),
      bottomNavigationBar: _MobileTabBar(
        currentTab: state.currentTab,
        onTabChanged: (tab) => state.setTab(tab),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Container(
      color: AppColors.warmWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SidebarBrand(),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                _NavItem(
                  icon: '💬',
                  label: '채팅',
                  active: state.currentTab == MainTab.chat,
                  onTap: () => state.setTab(MainTab.chat),
                ),
                _NavItem(
                  icon: '📅',
                  label: '캘린더',
                  active: state.currentTab == MainTab.calendar,
                  onTap: () => state.setTab(MainTab.calendar),
                ),
                _NavItem(
                  icon: '🗂',
                  label: 'Works',
                  active: state.currentTab == MainTab.works,
                  onTap: () => state.setTab(MainTab.works),
                ),
              ],
            ),
          ),
          const Spacer(),
          const Divider(height: 1),
          const _UserSection(),
        ],
      ),
    );
  }
}

class _SidebarBrand extends StatelessWidget {
  const _SidebarBrand();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '들엔봄',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
              color: AppColors.sage,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            '우리 가족 공간',
            style: TextStyle(fontSize: 11, color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.sagePale : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              child: Text(icon, style: const TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                color: active ? AppColors.sage : AppColors.textMid,
                fontWeight: active ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserSection extends StatelessWidget {
  const _UserSection();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '계정 전환',
            style: TextStyle(fontSize: 11, color: AppColors.textHint),
          ),
          const SizedBox(height: 8),
          ...UserId.values.map((id) {
            final user = UserModel.get(id);
            final isActive = state.currentUser == id;
            return _UserChip(
              user: user,
              isActive: isActive,
              onTap: () => state.setUser(id),
            );
          }),
        ],
      ),
    );
  }
}

class _UserChip extends StatelessWidget {
  final UserModel user;
  final bool isActive;
  final VoidCallback onTap;

  const _UserChip({
    required this.user,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? AppColors.sagePale : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppColors.sageLight : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: user.color,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                user.initial,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${user.emoji} ${user.name}',
              style: TextStyle(
                fontSize: 12.5,
                color: isActive ? AppColors.sage : AppColors.textMid,
                fontWeight: isActive ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MainContent extends StatelessWidget {
  const _MainContent();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDesktop = AppLayout.isDesktop(context);
    return Column(
      children: [
        if (isDesktop) _DesktopTopBar(tab: state.currentTab),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: switch (state.currentTab) {
              MainTab.chat => const ChatView(),
              MainTab.calendar => const CalendarView(),
              MainTab.works => const WorksView(),
            },
          ),
        ),
      ],
    );
  }
}

class _DesktopTopBar extends StatelessWidget {
  final MainTab tab;
  const _DesktopTopBar({required this.tab});

  String get _title => switch (tab) {
    MainTab.chat => '채팅',
    MainTab.calendar => '캘린더',
    MainTab.works => 'Works',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.warmWhite,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      child: Row(
        children: [
          Text(_title, style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          switch (tab) {
            MainTab.chat => const SizedBox(),
            MainTab.calendar => const SizedBox(),
            MainTab.works => OutlinedButton(
              onPressed: () {},
              child: const Text('📥 내보내기'),
            ),
          },
        ],
      ),
    );
  }
}

class _MobileTopBar extends StatelessWidget implements PreferredSizeWidget {
  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final tabTitle = switch (state.currentTab) {
      MainTab.chat => '채팅',
      MainTab.calendar => '캘린더',
      MainTab.works => 'Works',
    };
    return AppBar(
      backgroundColor: AppColors.warmWhite,
      elevation: 0,
      centerTitle: false,
      title: Text(tabTitle, style: Theme.of(context).textTheme.titleLarge),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: UserId.values.map((id) {
              final user = UserModel.get(id);
              final isActive = state.currentUser == id;
              return GestureDetector(
                onTap: () => state.setUser(id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 32,
                  height: 32,
                  margin: const EdgeInsets.only(left: 5),
                  decoration: BoxDecoration(
                    color: user.color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isActive ? Colors.white : Colors.transparent,
                      width: 2.5,
                    ),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: user.color.withOpacity(0.5),
                              blurRadius: 6,
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    user.initial,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withOpacity(isActive ? 1.0 : 0.75),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _MobileTabBar extends StatelessWidget {
  final MainTab currentTab;
  final ValueChanged<MainTab> onTabChanged;

  const _MobileTabBar({required this.currentTab, required this.onTabChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.warmWhite,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _MobileTab(
              icon: '💬',
              label: '채팅',
              active: currentTab == MainTab.chat,
              onTap: () => onTabChanged(MainTab.chat),
            ),
            _MobileTab(
              icon: '📅',
              label: '캘린더',
              active: currentTab == MainTab.calendar,
              onTap: () => onTabChanged(MainTab.calendar),
            ),
            _MobileTab(
              icon: '🗂',
              label: 'Works',
              active: currentTab == MainTab.works,
              onTap: () => onTabChanged(MainTab.works),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileTab extends StatelessWidget {
  final String icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _MobileTab({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(icon, style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  color: active ? AppColors.sage : AppColors.textHint,
                  fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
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
