import 'user_model.dart';

enum EventStatus { pending, approved, cancelled }

enum EventAttr { personal, family, work }

enum EventType { event, todo, anniversary }

class CalendarEvent {
  final int id;
  final String title;
  final String date;
  final String time;
  final EventStatus status;
  final UserId by;
  final EventAttr attr;
  final EventType type;
  final String place;

  CalendarEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.status,
    required this.by,
    required this.attr,
    required this.type,
    this.place = '',
  });

  CalendarEvent copyWith({EventStatus? status}) => CalendarEvent(
        id: id,
        title: title,
        date: date,
        time: time,
        status: status ?? this.status,
        by: by,
        attr: attr,
        type: type,
        place: place,
      );

  String get statusLabel {
    switch (status) {
      case EventStatus.pending:
        return '승인대기';
      case EventStatus.approved:
        return '승인됨';
      case EventStatus.cancelled:
        return '취소됨';
    }
  }
}

List<CalendarEvent> buildInitialEvents() => [
      CalendarEvent(
        id: 1,
        title: '병원 예약',
        date: '2026-05-12',
        time: '10:00',
        status: EventStatus.approved,
        by: UserId.mom,
        attr: EventAttr.personal,
        type: EventType.event,
      ),
      CalendarEvent(
        id: 2,
        title: '가족 외식',
        date: '2026-05-15',
        time: '18:00',
        status: EventStatus.pending,
        by: UserId.dad,
        attr: EventAttr.family,
        type: EventType.event,
        place: '강남역 근처',
      ),
      CalendarEvent(
        id: 3,
        title: '이사 계약',
        date: '2026-05-23',
        time: '14:00',
        status: EventStatus.pending,
        by: UserId.mom,
        attr: EventAttr.family,
        type: EventType.event,
        place: '부동산',
      ),
      CalendarEvent(
        id: 4,
        title: '적금 만기',
        date: '2026-05-28',
        time: '09:00',
        status: EventStatus.approved,
        by: UserId.mom,
        attr: EventAttr.personal,
        type: EventType.anniversary,
      ),
    ];
