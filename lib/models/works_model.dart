import 'user_model.dart';

class AssetItem {
  final String label;
  final String category;
  final int amount;
  final String? docId;
  const AssetItem({
    required this.label,
    required this.category,
    required this.amount,
    this.docId,
  });
}

class AssetData {
  final List<AssetItem> items;
  const AssetData({required this.items});
  int get total =>
      items.where((i) => i.amount > 0).fold(0, (s, i) => s + i.amount);
  int get debt =>
      items.where((i) => i.amount < 0).fold(0, (s, i) => s + i.amount);
  int get net => total + debt;
  static AssetData get initial => const AssetData(
    items: [
      AssetItem(label: '집', category: '부동산', amount: 130000),
      AssetItem(label: '퇴직연금 DC', category: '주식', amount: 14000),
      AssetItem(label: '적금', category: '예금', amount: 3000),
      AssetItem(label: '주택담보대출', category: '대출', amount: -20000),
    ],
  );
}

class BorrowItem {
  final int id;
  final UserId who;
  final int amount;
  final String date;
  final String from;
  final String reason;
  final String? docId;
  const BorrowItem({
    required this.id,
    required this.who,
    required this.amount,
    required this.date,
    required this.from,
    required this.reason,
    this.docId,
  });
}

List<BorrowItem> buildInitialBorrows() => const [
  BorrowItem(
    id: 1,
    who: UserId.son,
    amount: 100000,
    date: '2024-04-15',
    from: '어머니',
    reason: '생활비',
  ),
  BorrowItem(
    id: 2,
    who: UserId.son,
    amount: 200000,
    date: '2024-05-01',
    from: '어머니',
    reason: '학원비 선불',
  ),
  BorrowItem(
    id: 3,
    who: UserId.dau,
    amount: 100000,
    date: '2024-04-15',
    from: '어머니',
    reason: '어린이날 미리',
  ),
];

class BudgetItem {
  final String label;
  final int amount;
  const BudgetItem({required this.label, required this.amount});
}

class BudgetData {
  final List<BudgetItem> income;
  final List<BudgetItem> expense;
  const BudgetData({required this.income, required this.expense});
  int get totalIncome => income.fold(0, (s, i) => s + i.amount);
  int get totalExpense => expense.fold(0, (s, i) => s + i.amount);
  int get balance => totalIncome + totalExpense;
  static BudgetData get initial => const BudgetData(
    income: [
      BudgetItem(label: '아빠 실수령액', amount: 500),
      BudgetItem(label: '엄마 실수령액', amount: 180),
    ],
    expense: [
      BudgetItem(label: '대출상환', amount: -176),
      BudgetItem(label: '교육비', amount: -60),
      BudgetItem(label: '집 관련', amount: -52),
      BudgetItem(label: '자동차', amount: -40),
      BudgetItem(label: '기타', amount: -15),
    ],
  );
}

class PropertyField {
  final String key;
  final String value;
  const PropertyField({required this.key, required this.value});
}

class Property {
  final String name;
  final List<PropertyField> fields;
  final String? docId;
  const Property({required this.name, required this.fields, this.docId});
}

List<Property> buildInitialProperties() => const [
  Property(
    name: '과천 주공8단지',
    fields: [
      PropertyField(key: '공급면적', value: '101.93㎡'),
      PropertyField(key: '대지지분', value: '76.85㎡'),
      PropertyField(key: '호가', value: '16억 4,000만원'),
      PropertyField(key: '실거래가', value: '16억 7,000만원'),
      PropertyField(key: '낙폭호가', value: '-34%'),
      PropertyField(key: '용적률', value: '128%'),
      PropertyField(key: '기대용적률', value: '286.5%'),
      PropertyField(key: '재건축 현황', value: '조합설립인가'),
      PropertyField(key: '특성', value: '거주적합'),
      PropertyField(key: '지역', value: '과천'),
    ],
  ),
  Property(
    name: '일원 한솔마을',
    fields: [
      PropertyField(key: '공급면적', value: '84.72㎡'),
      PropertyField(key: '대지지분', value: '64.09㎡'),
      PropertyField(key: '호가', value: '16억 2,000만원'),
      PropertyField(key: '지역', value: '일원'),
    ],
  ),
];

enum BookOwned { unowned, notOwned, owned, reading, done }

class BookItem {
  final int id;
  final String title;
  final String author;
  final String category;
  final BookOwned owned;
  final int rating;
  final String summary;
  final String? docId;
  const BookItem({
    required this.id,
    required this.title,
    this.author = '',
    this.category = '',
    required this.owned,
    this.rating = 1,
    this.summary = '',
    this.docId,
  });
  String get ownedLabel {
    switch (owned) {
      case BookOwned.unowned:
        return '미구매';
      case BookOwned.notOwned:
        return '미보유';
      case BookOwned.owned:
        return '보유';
      case BookOwned.reading:
        return '읽는중';
      case BookOwned.done:
        return '완독';
    }
  }
}

List<BookItem> buildInitialBooks() => const [
  BookItem(
    id: 1,
    title: 'Good to Great 위대한 기업으로',
    category: '경제경영',
    owned: BookOwned.unowned,
  ),
  BookItem(
    id: 2,
    title: '아이디어불패의 법칙',
    category: '경제경영',
    owned: BookOwned.unowned,
  ),
  BookItem(
    id: 3,
    title: '증여 상속 최고의 수업',
    category: '세테크',
    author: '유찬영',
    owned: BookOwned.unowned,
  ),
];
