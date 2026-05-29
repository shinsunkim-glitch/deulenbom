import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'user_model.dart';
import 'chat_model.dart';
import 'event_model.dart';
import 'works_model.dart';
import '../utils/sender_device_id_bridge.dart';

enum MainTab { chat, calendar, works }

class AppState extends ChangeNotifier {
  static const String _sendNotificationEndpoint =
      'https://us-central1-deulenbom.cloudfunctions.net/sendNotification';
  static const _legacyNames = {
    'mom': UserId.mom,
    'dad': UserId.dad,
    'son': UserId.son,
    'dau': UserId.dau,
    '엄마': UserId.mom,
    '김신선': UserId.mom,
    '아빠': UserId.dad,
    '노우선': UserId.dad,
    '노들': UserId.son,
    '뚜리': UserId.son,
    '노봄': UserId.dau,
    '뽀미': UserId.dau,
  };

  final _db = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final _imagePicker = ImagePicker();
  UserId _currentUser = UserId.mom;
  UserId get currentUser => _currentUser;

  void setUser(UserId user) {
    _currentUser = user;
    _markCurrentRoomRead();
    listenToMessages();
    notifyListeners();
  }

  MainTab _currentTab = MainTab.chat;
  MainTab get currentTab => _currentTab;

  void setTab(MainTab tab) {
    _currentTab = tab;
    notifyListeners();
  }

  late List<ChatRoom> _rooms;
  List<ChatRoom> get rooms => _rooms;

  int _currentRoomIndex = 0;
  int get currentRoomIndex => _currentRoomIndex;
  ChatRoom get currentRoom => _rooms[_currentRoomIndex];

  int _nextMsgId = 10;

  void selectRoom(int index) {
    _currentRoomIndex = index;
    _markCurrentRoomRead();
    listenToMessages();
    notifyListeners();
  }

  StreamSubscription? _messageSubscription;

  void listenToMessages() {
    _messageSubscription?.cancel();
    final room = _rooms[_currentRoomIndex];
    _messageSubscription = _db
        .collection('rooms')
        .doc(room.config.key)
        .collection('messages')
        .orderBy('createdAt')
        .snapshots()
        .listen((snapshot) {
          final firestoreMessages = snapshot.docs.map((doc) {
            final data = doc.data();
            final senderName = data['sender'] as String;
            final senderId =
                _legacyNames[senderName] ??
                UserId.values.firstWhere(
                  (id) => UserModel.get(id).name == senderName,
                  orElse: () => UserId.mom,
                );
            return ChatMessage(
              id: doc.hashCode,
              sender: senderId,
              text: data['text'] as String? ?? '',
              timestamp: data['timestamp'] as String,
              readBy: [senderId],
              imageUrl: data['imageUrl'] as String?,
            );
          }).toList();

          if (firestoreMessages.isNotEmpty) {
            _rooms[_currentRoomIndex] = _rooms[_currentRoomIndex].copyWith(
              messages: firestoreMessages,
            );
            notifyListeners();
          }
        });
  }

  void _markCurrentRoomRead() {
    final room = _rooms[_currentRoomIndex];
    final updatedMessages = room.messages.map((msg) {
      if (!msg.readBy.contains(_currentUser)) {
        return msg.copyWith(readBy: [...msg.readBy, _currentUser]);
      }
      return msg;
    }).toList();
    _rooms[_currentRoomIndex] = room.copyWith(messages: updatedMessages);
  }

  void sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    final now = DateTime.now();
    final ts =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final msg = ChatMessage(
      id: _nextMsgId++,
      sender: _currentUser,
      text: text.trim(),
      timestamp: ts,
      readBy: [_currentUser],
    );
    // 로컬 상태 업데이트
    final room = _rooms[_currentRoomIndex];
    _rooms[_currentRoomIndex] = room.copyWith(
      messages: [...room.messages, msg],
    );
    notifyListeners();
    // Firestore 저장
    final senderName = _currentUser.name;
    print('현재 사용자: $senderName');
    await _db
        .collection('rooms')
        .doc(room.config.key)
        .collection('messages')
        .add({
          'sender': senderName,
          'text': text.trim(),
          'timestamp': ts,
          'createdAt': FieldValue.serverTimestamp(),
        });

    // Cloud Functions 알림 엔드포인트 한 번 호출
    final senderDeviceId = getSenderDeviceIdForNotification();
    try {
      await http.post(
        Uri.parse(_sendNotificationEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'senderDeviceId': senderDeviceId,
          'title': '들엔봄 💬',
          'body': text.trim(),
        }),
      );
    } catch (e) {
      print('알림 전송 실패: $e');
    }
  }

  Future<void> sendImage() async {
    final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final room = _rooms[_currentRoomIndex];

    // Firebase Storage에 업로드
    final ref = _storage.ref().child('chat/${room.config.key}/$fileName');
    await ref.putData(bytes);
    final url = await ref.getDownloadURL();

    // 메시지로 전송
    final now = DateTime.now();
    final ts =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    await _db
        .collection('rooms')
        .doc(room.config.key)
        .collection('messages')
        .add({
          'sender': _currentUser.name,
          'text': '',
          'imageUrl': url,
          'timestamp': ts,
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  void createRoom(RoomConfig config) {
    final existingIndex = _rooms.indexWhere((r) => r.config.key == config.key);
    if (existingIndex >= 0) {
      selectRoom(existingIndex);
      return;
    }
    _rooms.add(ChatRoom(id: _rooms.length, config: config, messages: []));
    selectRoom(_rooms.length - 1);
    notifyListeners();
  }

  void deleteRoom(int id) {
    _rooms.removeWhere((r) => r.id == id);
    if (_currentRoomIndex >= _rooms.length) {
      _currentRoomIndex = _rooms.length - 1;
    }
    notifyListeners();
  }

  late List<CalendarEvent> _events;
  List<CalendarEvent> get events => _events;

  DateTime _currentMonth = DateTime(2026, 5, 1);
  DateTime get currentMonth => _currentMonth;
  int _nextEventId = 5;
  Map<DateTime, String> _holidays = {};
  Map<DateTime, String> get holidays => _holidays;

  void changeMonth(int direction) {
    _currentMonth = DateTime(
      _currentMonth.year,
      _currentMonth.month + direction,
    );
    notifyListeners();
  }

  Future<void> fetchHolidays(int year) async {
    try {
      final url =
          'https://www.googleapis.com/calendar/v3/calendars/'
          'ko.south_korea%23holiday%40group.v.calendar.google.com/events'
          '?key=AIzaSyBEVaRj_eMxbH9tunQdby8ytJfz0iHg4_w'
          '&timeMin=${year}-01-01T00:00:00Z'
          '&timeMax=${year}-12-31T23:59:59Z'
          '&singleEvents=true'
          '&orderBy=startTime';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final items = data['items'] as List<dynamic>? ?? [];
        _holidays = {};
        for (final item in items) {
          final dateStr = item['start']['date'] as String;
          final parts = dateStr.split('-');
          final date = DateTime(
            int.parse(parts[0]),
            int.parse(parts[1]),
            int.parse(parts[2]),
          );
          final name = item['summary'] as String? ?? '';
          _holidays[date] = name;
        }
        notifyListeners();
      }
    } catch (e) {
      print('공휴일 로드 실패: $e');
    }
  }

  bool isHoliday(DateTime date) {
    return _holidays.keys.any(
      (h) => h.year == date.year && h.month == date.month && h.day == date.day,
    );
  }

  String? holidayName(DateTime date) {
    for (final entry in _holidays.entries) {
      if (entry.key.year == date.year &&
          entry.key.month == date.month &&
          entry.key.day == date.day) {
        return entry.value;
      }
    }
    return null;
  }

  List<CalendarEvent> eventsForDate(String dateStr) =>
      _events.where((e) => e.date == dateStr).toList();
  List<CalendarEvent> get pendingEvents =>
      _events.where((e) => e.status == EventStatus.pending).toList();
  List<CalendarEvent> get upcomingEvents {
    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    return _events
        .where(
          (e) =>
              e.status == EventStatus.approved &&
              e.date.compareTo(todayStr) >= 0,
        )
        .take(4)
        .toList();
  }

  List<CalendarEvent> completedEventsForMonth(int year, int month) {
    final monthStr = '$year-${month.toString().padLeft(2, '0')}';
    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    return _events
        .where(
          (e) =>
              e.date.startsWith(monthStr) &&
              e.date.compareTo(todayStr) < 0 &&
              (e.status == EventStatus.approved ||
                  e.status == EventStatus.cancelled),
        )
        .toList();
  }

  // 캘린더 초기화 - Firestore에서 불러오기
  void listenToEvents() {
    _db.collection('events').snapshots().listen((snapshot) {
      if (snapshot.docs.isEmpty) return;
      _events = snapshot.docs.map((doc) {
        final d = doc.data();
        return CalendarEvent(
          id: int.tryParse(doc.id) ?? 0,
          title: d['title'] ?? '',
          date: d['date'] ?? '',
          time: d['time'] ?? '',
          status: EventStatus.values.firstWhere(
            (s) => s.name == d['status'],
            orElse: () => EventStatus.pending,
          ),
          by: UserId.values.firstWhere(
            (u) => u.name == d['by'],
            orElse: () => UserId.mom,
          ),
          attr: EventAttr.values.firstWhere(
            (a) => a.name == d['attr'],
            orElse: () => EventAttr.personal,
          ),
          type: EventType.values.firstWhere(
            (t) => t.name == d['type'],
            orElse: () => EventType.event,
          ),
          place: d['place'] ?? '',
        );
      }).toList();
      notifyListeners();
    });
  }

  void addEvent(CalendarEvent event) async {
    // 로컬
    _events.add(event);
    _nextEventId++;
    notifyListeners();
    // Firestore
    await _db.collection('events').doc('${event.id}').set({
      'title': event.title,
      'date': event.date,
      'time': event.time,
      'status': event.status.name,
      'by': event.by.name,
      'attr': event.attr.name,
      'type': event.type.name,
      'place': event.place,
    });
  }

  void approveEvent(int id) async {
    final idx = _events.indexWhere((e) => e.id == id);
    if (idx >= 0) {
      _events[idx] = _events[idx].copyWith(status: EventStatus.approved);
      notifyListeners();
      await _db.collection('events').doc('$id').update({'status': 'approved'});
    }
  }

  void cancelEvent(int id) async {
    final idx = _events.indexWhere((e) => e.id == id);
    if (idx >= 0) {
      _events[idx] = _events[idx].copyWith(status: EventStatus.cancelled);
      notifyListeners();
      await _db.collection('events').doc('$id').update({'status': 'cancelled'});
    }
  }

  int get nextEventId => _nextEventId;

  late AssetData _assetData;
  AssetData get assetData => _assetData;
  late List<BorrowItem> _borrows;
  List<BorrowItem> get borrows => _borrows;
  int _nextBorrowId = 4;
  late BudgetData _budgetData;
  BudgetData get budgetData => _budgetData;
  late List<Property> _properties;
  List<Property> get properties => _properties;
  late List<BookItem> _books;
  List<BookItem> get books => _books;
  int _nextBookId = 4;

  void listenToWorks() {
    _db.collection('assets').snapshots().listen((snapshot) {
      if (snapshot.docs.isEmpty) {
        for (final item in AssetData.initial.items) {
          _db.collection('assets').add({
            'label': item.label,
            'category': item.category,
            'amount': item.amount,
          });
        }
      } else {
        _assetData = AssetData(
          items: snapshot.docs.map((doc) {
            final d = doc.data();
            return AssetItem(
              label: d['label'] ?? '',
              category: d['category'] ?? '',
              amount: d['amount'] ?? 0,
              docId: doc.id,
            );
          }).toList(),
        );
        notifyListeners();
      }
    });

    _db.collection('borrows').snapshots().listen((snapshot) {
      if (snapshot.docs.isEmpty) {
        for (final item in buildInitialBorrows()) {
          _db.collection('borrows').add({
            'who': item.who.name,
            'amount': item.amount,
            'date': item.date,
            'from': item.from,
            'reason': item.reason,
          });
        }
      } else {
        _borrows = snapshot.docs.map((doc) {
          final d = doc.data();
          return BorrowItem(
            id: doc.hashCode,
            who: UserId.values.firstWhere(
              (u) => u.name == d['who'],
              orElse: () => UserId.son,
            ),
            amount: d['amount'] ?? 0,
            date: d['date'] ?? '',
            from: d['from'] ?? '',
            reason: d['reason'] ?? '',
            docId: doc.id,
          );
        }).toList();
        notifyListeners();
      }
    });

    _db.collection('properties').snapshots().listen((snapshot) {
      if (snapshot.docs.isEmpty) {
        for (final property in buildInitialProperties()) {
          _db.collection('properties').add({
            'name': property.name,
            'fields': property.fields
                .map((f) => {'key': f.key, 'value': f.value})
                .toList(),
          });
        }
      } else {
        _properties = snapshot.docs.map((doc) {
          final d = doc.data();
          final fields = (d['fields'] as List<dynamic>? ?? [])
              .map(
                (f) =>
                    PropertyField(key: f['key'] ?? '', value: f['value'] ?? ''),
              )
              .toList();
          return Property(name: d['name'] ?? '', fields: fields, docId: doc.id);
        }).toList();
        notifyListeners();
      }
    });

    _db.collection('books').snapshots().listen((snapshot) {
      if (snapshot.docs.isEmpty) {
        for (final book in buildInitialBooks()) {
          _db.collection('books').add({
            'title': book.title,
            'author': book.author,
            'category': book.category,
            'owned': book.owned.name,
            'rating': book.rating,
            'summary': book.summary,
          });
        }
      } else {
        _books = snapshot.docs.map((doc) {
          final d = doc.data();
          return BookItem(
            id: doc.hashCode,
            title: d['title'] ?? '',
            author: d['author'] ?? '',
            category: d['category'] ?? '',
            owned: BookOwned.values.firstWhere(
              (o) => o.name == d['owned'],
              orElse: () => BookOwned.unowned,
            ),
            rating: d['rating'] ?? 1,
            summary: d['summary'] ?? '',
            docId: doc.id,
          );
        }).toList();
        notifyListeners();
      }
    });

    _db.collection('income').snapshots().listen((snapshot) {
      if (snapshot.docs.isEmpty) {
        for (final item in BudgetData.initial.income) {
          _db.collection('income').add({
            'label': item.label,
            'amount': item.amount,
          });
        }
      } else {
        final income = snapshot.docs.map((doc) {
          final d = doc.data();
          return BudgetItem(label: d['label'] ?? '', amount: d['amount'] ?? 0);
        }).toList();
        _budgetData = BudgetData(income: income, expense: _budgetData.expense);
        notifyListeners();
      }
    });

    _db.collection('expense').snapshots().listen((snapshot) {
      if (snapshot.docs.isEmpty) {
        for (final item in BudgetData.initial.expense) {
          _db.collection('expense').add({
            'label': item.label,
            'amount': item.amount,
          });
        }
      } else {
        final expense = snapshot.docs.map((doc) {
          final d = doc.data();
          return BudgetItem(label: d['label'] ?? '', amount: d['amount'] ?? 0);
        }).toList();
        _budgetData = BudgetData(income: _budgetData.income, expense: expense);
        notifyListeners();
      }
    });
  }

  // ── 자산 추가/삭제 ──
  void addAssetItem(AssetItem item) async {
    await _db.collection('assets').add({
      'label': item.label,
      'category': item.category,
      'amount': item.amount,
    });
    // 리스너가 자동으로 로컬 업데이트
  }

  void deleteAssetItem(int index) async {
    final item = _assetData.items[index];
    if (item.docId != null) {
      await _db.collection('assets').doc(item.docId).delete();
    }
  }

  // ── 차입 추가/삭제 ──
  void addBorrow(BorrowItem item) async {
    await _db.collection('borrows').add({
      'who': item.who.name,
      'amount': item.amount,
      'date': item.date,
      'from': item.from,
      'reason': item.reason,
    });
  }

  void deleteBorrow(int id) async {
    final borrow = _borrows.firstWhere((b) => b.id == id);
    if (borrow.docId != null) {
      await _db.collection('borrows').doc(borrow.docId).delete();
    }
  }

  // ── 수입/지출 추가/삭제 ──
  void addIncome(BudgetItem item) async {
    await _db.collection('income').add({
      'label': item.label,
      'amount': item.amount,
    });
  }

  void deleteIncome(int index) async {
    final snapshot = await _db.collection('income').get();
    if (index < snapshot.docs.length) {
      await snapshot.docs[index].reference.delete();
    }
  }

  void addExpense(BudgetItem item) async {
    await _db.collection('expense').add({
      'label': item.label,
      'amount': item.amount,
    });
  }

  void deleteExpense(int index) async {
    final snapshot = await _db.collection('expense').get();
    if (index < snapshot.docs.length) {
      await snapshot.docs[index].reference.delete();
    }
  }

  // ── 매물 추가/삭제 ──
  void addProperty(Property property) async {
    _properties = [..._properties, property];
    notifyListeners();
    await _db.collection('properties').add({
      'name': property.name,
      'fields': property.fields
          .map((f) => {'key': f.key, 'value': f.value})
          .toList(),
    });
  }

  void deleteProperty(int index) async {
    final property = _properties[index];
    final properties = [..._properties];
    properties.removeAt(index);
    _properties = properties;
    notifyListeners();
    if (property.docId != null) {
      await _db.collection('properties').doc(property.docId).delete();
    } else {
      final snapshot = await _db
          .collection('properties')
          .where('name', isEqualTo: property.name)
          .get();
      for (final doc in snapshot.docs) {
        await doc.reference.delete();
      }
    }
  }

  // ── 책 추가/삭제/상태변경 ──
  void addBook(BookItem book) async {
    _books = [..._books, book];
    _nextBookId++;
    notifyListeners();
    await _db.collection('books').doc('${book.id}').set({
      'title': book.title,
      'author': book.author,
      'category': book.category,
      'owned': book.owned.name,
      'rating': book.rating,
      'summary': book.summary,
    });
  }

  void deleteBook(int id) async {
    final book = _books.firstWhere((b) => b.id == id);
    _books = _books.where((b) => b.id != id).toList();
    notifyListeners();
    if (book.docId != null) {
      await _db.collection('books').doc(book.docId).delete();
    } else {
      await _db.collection('books').doc('$id').delete();
    }
  }

  void updateBookOwned(int id, BookOwned owned) async {
    _books = _books
        .map(
          (b) => b.id == id
              ? BookItem(
                  id: b.id,
                  title: b.title,
                  author: b.author,
                  category: b.category,
                  owned: owned,
                  rating: b.rating,
                  summary: b.summary,
                  docId: b.docId,
                )
              : b,
        )
        .toList();
    notifyListeners();
    await _db.collection('books').doc('$id').update({'owned': owned.name});
  }

  int get nextBorrowId => _nextBorrowId++;
  int get nextBookId => _nextBookId;

  AppState() {
    _rooms = buildInitialRooms();
    _events = buildInitialEvents();
    _assetData = AssetData.initial;
    _borrows = buildInitialBorrows();
    _budgetData = BudgetData.initial;
    _properties = buildInitialProperties();
    _books = buildInitialBooks();
    listenToEvents();
    listenToWorks();
    fetchHolidays(DateTime.now().year);
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    super.dispose();
  }
}
