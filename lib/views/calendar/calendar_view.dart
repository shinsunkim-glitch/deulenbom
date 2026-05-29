import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/app_state.dart';
import '../../models/event_model.dart';
import '../../models/user_model.dart';

class CalendarView extends StatelessWidget {
  const CalendarView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = AppLayout.isDesktop(context);
    return isDesktop
        ? const _DesktopCalendarLayout()
        : const _MobileCalendarLayout();
  }
}

class _DesktopCalendarLayout extends StatelessWidget {
  const _DesktopCalendarLayout();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: const _CalendarCard()),
          const SizedBox(width: 18),
          SizedBox(width: 300, child: _CalendarSidebar()),
        ],
      ),
    );
  }
}

class _MobileCalendarLayout extends StatelessWidget {
  const _MobileCalendarLayout();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const _CalendarCard(),
          const SizedBox(height: 16),
          _CalendarSidebar(),
        ],
      ),
    );
  }
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final year = state.currentMonth.year;
    final month = state.currentMonth.month;

    return Container(
      decoration: AppDecorations.card(),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
            child: Row(
              children: [
                Text(
                  '$year년 $month월',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textDark,
                  ),
                ),
                const Spacer(),
                _NavBtn(icon: '‹', onTap: () => state.changeMonth(-1)),
                const SizedBox(width: 4),
                _NavBtn(icon: '›', onTap: () => state.changeMonth(1)),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _showAddEventSheet(context, state),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                  child: const Text('+ 일정 추가'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
            child: Row(
              children: ['일', '월', '화', '수', '목', '금', '토']
                  .map(
                    (d) => Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textHint,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 2, 10, 12),
            child: _CalGrid(year: year, month: month),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                _LegendItem(color: const Color(0xFFFFF3E0), label: '승인대기'),
                const SizedBox(width: 10),
                _LegendItem(color: const Color(0xFFE8F5E9), label: '승인됨'),
                const SizedBox(width: 10),
                _LegendItem(color: const Color(0xFFFCE4EC), label: '취소됨'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _showAddEventSheet(BuildContext context, AppState state) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AddEventSheet(state: state),
  );
}

// ── 일정 추가 바텀시트 ──
class _AddEventSheet extends StatefulWidget {
  final AppState state;
  const _AddEventSheet({required this.state});

  @override
  State<_AddEventSheet> createState() => _AddEventSheetState();
}

class _AddEventSheetState extends State<_AddEventSheet> {
  final _titleController = TextEditingController();
  final _placeController = TextEditingController();
  EventAttr _attr = EventAttr.personal;
  EventType _type = EventType.event;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 12, minute: 0);

  @override
  void dispose() {
    _titleController.dispose();
    _placeController.dispose();
    super.dispose();
  }

  String get _dateStr =>
      '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';

  String get _timeStr =>
      '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';

  EventStatus get _initialStatus => EventStatus.pending;

  void _save() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('일정명을 입력해주세요')));
      return;
    }
    final event = CalendarEvent(
      id: widget.state.nextEventId,
      title: _titleController.text.trim(),
      date: _dateStr,
      time: _timeStr,
      status: _initialStatus,
      by: widget.state.currentUser,
      attr: _attr,
      type: _type,
      place: _placeController.text.trim(),
    );
    widget.state.addEvent(event);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: EdgeInsets.fromLTRB(
        22,
        22,
        22,
        MediaQuery.of(context).viewInsets.bottom + 36,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 헤더
            Row(
              children: [
                const Text(
                  '일정 등록',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDark,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textSoft),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 일정명
            _FormLabel(text: '일정명', required: true),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: '일정 이름을 입력하세요'),
            ),
            const SizedBox(height: 16),

            // 일정 속성
            const _FormLabel(text: '일정 속성'),
            const SizedBox(height: 8),
            _RadioGroup<EventAttr>(
              value: _attr,
              items: const [
                (EventAttr.personal, '개인'),
                (EventAttr.family, '가족'),
                (EventAttr.work, '회사'),
              ],
              onChanged: (v) => setState(() => _attr = v),
            ),
            const SizedBox(height: 16),

            // 일정 분류
            const _FormLabel(text: '일정 분류'),
            const SizedBox(height: 8),
            _RadioGroup<EventType>(
              value: _type,
              items: const [
                (EventType.event, '일정'),
                (EventType.todo, '할일'),
                (EventType.anniversary, '기념일'),
              ],
              onChanged: (v) => setState(() => _type = v),
            ),
            const SizedBox(height: 16),

            // 날짜/시간
            const _FormLabel(text: '날짜 및 시간', required: true),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null)
                        setState(() => _selectedDate = picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.borderMid,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        color: AppColors.cream,
                      ),
                      child: Text(
                        _dateStr,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _selectedTime,
                      );
                      if (picked != null)
                        setState(() => _selectedTime = picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.borderMid,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        color: AppColors.cream,
                      ),
                      child: Text(
                        _timeStr,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 장소/메모
            const _FormLabel(text: '참석자 및 장소'),
            const SizedBox(height: 8),
            TextField(
              controller: _placeController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: '참석자, 장소 등 메모',
                alignLabelWithHint: true,
              ),
            ),

            // 승인대기 안내 (아이들일 때)
            if (widget.state.currentUser == UserId.son ||
                widget.state.currentUser == UserId.dau) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 14,
                      color: Color(0xFFE65100),
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '부모님 승인 후 일정이 확정돼요',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFFE65100),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),
            // 버튼
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('취소'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _save, child: const Text('저장')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  final String text;
  final bool required;
  const _FormLabel({required this.text, this.required = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textDark,
          ),
        ),
        if (required)
          const Text(
            ' *',
            style: TextStyle(color: AppColors.negative, fontSize: 13),
          ),
      ],
    );
  }
}

class _RadioGroup<T> extends StatelessWidget {
  final T value;
  final List<(T, String)> items;
  final ValueChanged<T> onChanged;
  const _RadioGroup({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items.map((item) {
        final (v, label) = item;
        return GestureDetector(
          onTap: () => onChanged(v),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Row(
              children: [
                Radio<T>(
                  value: v,
                  groupValue: value,
                  onChanged: (val) {
                    if (val != null) onChanged(val);
                  },
                  activeColor: AppColors.sage,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _NavBtn extends StatelessWidget {
  final String icon;
  final VoidCallback onTap;
  const _NavBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.borderMid, width: 1.5),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: Text(
          icon,
          style: const TextStyle(fontSize: 16, color: AppColors.textSoft),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSoft),
        ),
      ],
    );
  }
}

class _CalGrid extends StatelessWidget {
  final int year;
  final int month;
  const _CalGrid({required this.year, required this.month});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final firstDay = DateTime(year, month, 1).weekday % 7;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final today = DateTime.now();
    List<Widget> cells = [];
    for (int i = 0; i < firstDay; i++) {
      cells.add(const SizedBox());
    }
    for (int d = 1; d <= daysInMonth; d++) {
      final dateStr =
          '$year-${month.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
      final isToday =
          today.year == year && today.month == month && today.day == d;
      final dayEvents = state.eventsForDate(dateStr);
      final isHolidayDate = state.isHoliday(DateTime(year, month, d));
      cells.add(
        _CalCell(
          day: d,
          isToday: isToday,
          events: dayEvents,
          isHoliday: isHolidayDate,
          holidayName: state.holidayName(DateTime(year, month, d)),
        ),
      );
    }
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 2,
      crossAxisSpacing: 2,
      childAspectRatio: 0.85,
      children: cells,
    );
  }
}

class _CalCell extends StatelessWidget {
  final int day;
  final bool isToday;
  final bool isHoliday;
  final String? holidayName;
  final List<CalendarEvent> events;
  const _CalCell({
    required this.day,
    required this.isToday,
    required this.events,
    this.isHoliday = false,
    this.holidayName,
  });

  Color _pillColor(EventStatus status) {
    switch (status) {
      case EventStatus.pending:
        return const Color(0xFFFFF3E0);
      case EventStatus.approved:
        return const Color(0xFFE8F5E9);
      case EventStatus.cancelled:
        return const Color(0xFFFCE4EC);
    }
  }

  Color _pillTextColor(EventStatus status) {
    switch (status) {
      case EventStatus.pending:
        return const Color(0xFFE65100);
      case EventStatus.approved:
        return const Color(0xFF2E7D32);
      case EventStatus.cancelled:
        return const Color(0xFF880E4F);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isToday ? AppColors.sagePale : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            '$day',
            style: TextStyle(
              fontSize: 11.5,
              color: isToday
                  ? AppColors.sage
                  : isHoliday
                  ? AppColors.negative
                  : AppColors.textDark,
              fontWeight: isToday ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          if (holidayName != null)
            Text(
              holidayName!,
              style: const TextStyle(fontSize: 7, color: AppColors.negative),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ...events.take(2).map((e) {
            final user = UserModel.get(e.by);
            return Container(
              margin: const EdgeInsets.only(top: 1),
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              decoration: BoxDecoration(
                color: _pillColor(e.status),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '${user.initial} ${e.title}',
                style: TextStyle(fontSize: 8, color: _pillTextColor(e.status)),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _CalendarSidebar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pending = state.pendingEvents;
    final upcoming = state.upcomingEvents;
    final completedEvents = state.completedEventsForMonth(
      state.currentMonth.year,
      state.currentMonth.month,
    );
    return Column(
      children: [
        _SidebarCard(
          title: '승인 대기 중',
          children: pending.isEmpty
              ? [const _EmptyHint(text: '대기 중인 일정 없음')]
              : pending
                    .map((e) => _EventItem(event: e, showActions: true))
                    .toList(),
        ),
        const SizedBox(height: 14),
        _SidebarCard(
          title: '다가오는 일정',
          children: upcoming.isEmpty
              ? [const _EmptyHint(text: '다가오는 일정 없음')]
              : upcoming
                    .map((e) => _EventItem(event: e, showActions: false))
                    .toList(),
        ),
        const SizedBox(height: 14),
        _SidebarCard(
          title: '완료된 일정',
          children: completedEvents.isEmpty
              ? [const _EmptyHint(text: '완료된 일정 없음')]
              : completedEvents
                    .map((e) => _EventItem(event: e, showActions: false))
                    .toList(),
        ),
      ],
    );
  }
}

class _SidebarCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SidebarCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textMid,
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(6),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _EventItem extends StatelessWidget {
  final CalendarEvent event;
  final bool showActions;
  const _EventItem({required this.event, required this.showActions});

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final user = UserModel.get(event.by);
    final isPending = event.status == EventStatus.pending;
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${user.emoji} ${event.title}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isPending
                      ? const Color(0xFFFFF3E0)
                      : const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isPending ? '승인대기' : '승인됨',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: isPending
                        ? const Color(0xFFE65100)
                        : const Color(0xFF2E7D32),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${event.date} ${event.time} · ${user.name} 등록',
            style: const TextStyle(fontSize: 11, color: AppColors.textSoft),
          ),
          if (showActions && isPending) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                _ActionBtn(
                  label: '승인',
                  color: const Color(0xFF2E7D32),
                  bg: const Color(0xFFE8F5E9),
                  border: const Color(0xFF81C784),
                  onTap: () => state.approveEvent(event.id),
                ),
                const SizedBox(width: 5),
                _ActionBtn(
                  label: '거절',
                  color: const Color(0xFFC62828),
                  bg: const Color(0xFFFCE4EC),
                  border: const Color(0xFFEF9A9A),
                  onTap: () => state.cancelEvent(event.id),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final Color color, bg, border;
  final VoidCallback onTap;
  const _ActionBtn({
    required this.label,
    required this.color,
    required this.bg,
    required this.border,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border, width: 1.5),
        ),
        child: Text(label, style: TextStyle(fontSize: 11, color: color)),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final String text;
  const _EmptyHint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(fontSize: 12, color: AppColors.textHint),
        ),
      ),
    );
  }
}
