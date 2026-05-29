import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/app_theme.dart';
import '../../models/app_state.dart';
import '../../models/works_model.dart';
import '../../models/user_model.dart';

enum _WorksTab { asset, allowance, budget, move, books }

class WorksView extends StatefulWidget {
  const WorksView({super.key});

  @override
  State<WorksView> createState() => _WorksViewState();
}

class _WorksViewState extends State<WorksView> {
  _WorksTab _tab = _WorksTab.asset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 탭 버튼
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _TabBtn(
                  label: '자산 현황',
                  active: _tab == _WorksTab.asset,
                  onTap: () => setState(() => _tab = _WorksTab.asset),
                ),
                const SizedBox(width: 4),
                _TabBtn(
                  label: '용돈 차입',
                  active: _tab == _WorksTab.allowance,
                  onTap: () => setState(() => _tab = _WorksTab.allowance),
                ),
                const SizedBox(width: 4),
                _TabBtn(
                  label: '수입 / 지출',
                  active: _tab == _WorksTab.budget,
                  onTap: () => setState(() => _tab = _WorksTab.budget),
                ),
                const SizedBox(width: 4),
                _TabBtn(
                  label: '거주지 이전',
                  active: _tab == _WorksTab.move,
                  onTap: () => setState(() => _tab = _WorksTab.move),
                ),
                const SizedBox(width: 4),
                _TabBtn(
                  label: '📚 책',
                  active: _tab == _WorksTab.books,
                  onTap: () => setState(() => _tab = _WorksTab.books),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          // 탭 콘텐츠
          Expanded(
            child: switch (_tab) {
              _WorksTab.asset => const _AssetPanel(),
              _WorksTab.allowance => const _AllowancePanel(),
              _WorksTab.budget => const _BudgetPanel(),
              _WorksTab.move => const _MovePanel(),
              _WorksTab.books => const _BooksPanel(),
            },
          ),
        ],
      ),
    );
  }
}

class _TabBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _TabBtn({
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppColors.sage : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? AppColors.sage : AppColors.borderMid,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            color: active ? Colors.white : AppColors.textMid,
            fontWeight: active ? FontWeight.w500 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════
// 자산 현황
// ══════════════════════════════════════
class _AssetPanel extends StatelessWidget {
  const _AssetPanel();

  @override
  Widget build(BuildContext context) {
    final asset = context.watch<AppState>().assetData;
    return SingleChildScrollView(
      child: Column(
        children: [
          // KPI
          Row(
            children: [
              _KpiCard(
                label: '총 자산',
                value: '${(asset.total / 10000).toStringAsFixed(0)}억',
                positive: true,
              ),
              const SizedBox(width: 10),
              _KpiCard(
                label: '대출',
                value: '-${(-asset.debt / 10000).toStringAsFixed(0)}억',
                positive: false,
              ),
              const SizedBox(width: 10),
              _KpiCard(
                label: '순 자산',
                value: '${(asset.net / 10000).toStringAsFixed(0)}억',
                positive: true,
              ),
            ],
          ),
          const SizedBox(height: 18),
          // 차트
          _ChartCard(
            title: '자산 현황',
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 150000,
                barGroups: [
                  _bar(0, asset.total.toDouble(), AppColors.sage),
                  _bar(1, (-asset.debt).toDouble(), AppColors.negative),
                  _bar(2, asset.net.toDouble(), AppColors.sageLight),
                ],
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) {
                        const labels = ['총 자산', '대출', '순 자산'];
                        return Text(
                          labels[v.toInt()],
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSoft,
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (v, _) => Text(
                        '${(v / 10000).toInt()}억',
                        style: const TextStyle(
                          fontSize: 9,
                          color: AppColors.textHint,
                        ),
                      ),
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: Color(0x0D000000), strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
          const SizedBox(height: 18),
          // 자산 목록
          Container(
            decoration: AppDecorations.card(),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 13, 12, 13),
                  child: Row(
                    children: [
                      const Text(
                        '자산 목록',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMid,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => showDialog(
                          context: context,
                          builder: (_) =>
                              _AddAssetDialog(state: context.read<AppState>()),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.borderMid,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            '+ 추가',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMid,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ...asset.items.asMap().entries.map((entry) {
                  final i = entry.key;
                  final item = entry.value;
                  return GestureDetector(
                    onLongPress: () => showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('자산 삭제'),
                        content: Text('${item.label}을 삭제할까요?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('취소'),
                          ),
                          TextButton(
                            onPressed: () {
                              context.read<AppState>().deleteAssetItem(i);
                              Navigator.pop(context);
                            },
                            child: const Text(
                              '삭제',
                              style: TextStyle(color: AppColors.negative),
                            ),
                          ),
                        ],
                      ),
                    ),
                    child: _DataRow(
                      label: item.label,
                      sub: item.category,
                      value: item.amount > 0
                          ? '+${_manwon(item.amount)}'
                          : '-${_manwon(-item.amount)}',
                      positive: item.amount > 0,
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.close,
                          size: 14,
                          color: AppColors.textHint,
                        ),
                        onPressed: () => showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('삭제'),
                            content: const Text('이 항목을 삭제할까요?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('취소'),
                              ),
                              TextButton(
                                onPressed: () {
                                  context.read<AppState>().deleteAssetItem(i);
                                  Navigator.pop(context);
                                },
                                child: const Text(
                                  '삭제',
                                  style: TextStyle(color: AppColors.negative),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _bar(int x, double y, Color color) => BarChartGroupData(
    x: x,
    barRods: [
      BarChartRodData(
        toY: y,
        color: color,
        width: 32,
        borderRadius: BorderRadius.circular(6),
      ),
    ],
  );
}

// ══════════════════════════════════════
// 용돈 차입
// ══════════════════════════════════════
class _AllowancePanel extends StatelessWidget {
  const _AllowancePanel();

  @override
  Widget build(BuildContext context) {
    final borrows = context.watch<AppState>().borrows;
    final sonTotal = borrows
        .where((b) => b.who == UserId.son)
        .fold(0, (s, b) => s + b.amount);
    final dauTotal = borrows
        .where((b) => b.who == UserId.dau)
        .fold(0, (s, b) => s + b.amount);

    return SingleChildScrollView(
      child: Column(
        children: [
          Row(
            children: [
              _KpiCard(
                label: '노들 차입',
                value: '-${_won(sonTotal)}',
                positive: false,
              ),
              const SizedBox(width: 10),
              _KpiCard(
                label: '노봄 차입',
                value: '-${_won(dauTotal)}',
                positive: false,
              ),
              const SizedBox(width: 10),
              _KpiCard(
                label: '총 차입',
                value: '-${_won(sonTotal + dauTotal)}',
                positive: false,
              ),
            ],
          ),
          const SizedBox(height: 18),
          _ChartCard(
            title: '차주별 차입금',
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: (sonTotal + dauTotal) * 1.3,
                barGroups: [
                  _bar(0, sonTotal.toDouble(), AppColors.son),
                  _bar(1, dauTotal.toDouble(), AppColors.dau),
                ],
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) {
                        const labels = ['노들 🌾', '노봄 🌸'];
                        return Text(
                          labels[v.toInt()],
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSoft,
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50,
                      getTitlesWidget: (v, _) => Text(
                        _won(v.toInt()),
                        style: const TextStyle(
                          fontSize: 9,
                          color: AppColors.textHint,
                        ),
                      ),
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: Color(0x0D000000), strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            decoration: AppDecorations.card(),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 13, 12, 13),
                  child: Row(
                    children: [
                      const Text(
                        '차입 내역',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMid,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => showDialog(
                          context: context,
                          builder: (_) =>
                              _AddBorrowDialog(state: context.read<AppState>()),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.borderMid,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            '+ 추가',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMid,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ...borrows.map((b) {
                  final user = UserModel.get(b.who);
                  return GestureDetector(
                    onLongPress: () => showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('차입 삭제'),
                        content: Text('${user.name} 차입 내역을 삭제할까요?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('취소'),
                          ),
                          TextButton(
                            onPressed: () {
                              context.read<AppState>().deleteBorrow(b.id);
                              Navigator.pop(context);
                            },
                            child: const Text(
                              '삭제',
                              style: TextStyle(color: AppColors.negative),
                            ),
                          ),
                        ],
                      ),
                    ),
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      padding: const EdgeInsets.all(14),
                      decoration: AppDecorations.card(radius: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 26,
                                height: 26,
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
                              Text(
                                '${user.emoji} ${user.name}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '-${_won(b.amount)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.negative,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  size: 16,
                                  color: AppColors.textHint,
                                ),
                                onPressed: () => showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: const Text('차입 내역 삭제'),
                                    content: Text(
                                      '${_won(b.amount)} 차입 내역을 삭제할까요?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('취소'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          context.read<AppState>().deleteBorrow(
                                            b.id,
                                          );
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
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _BorrowField(k: '발생일', v: b.date),
                          _BorrowField(k: '입금처', v: b.from),
                          _BorrowField(k: '사유', v: b.reason),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _bar(int x, double y, Color color) => BarChartGroupData(
    x: x,
    barRods: [
      BarChartRodData(
        toY: y,
        color: color,
        width: 32,
        borderRadius: BorderRadius.circular(6),
      ),
    ],
  );
}

class _BorrowField extends StatelessWidget {
  final String k, v;
  const _BorrowField({required this.k, required this.v});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: Text(
              k,
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSoft),
            ),
          ),
          Text(
            v,
            style: const TextStyle(fontSize: 12.5, color: AppColors.textDark),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════
// 수입 / 지출
// ══════════════════════════════════════
class _BudgetPanel extends StatelessWidget {
  const _BudgetPanel();

  @override
  Widget build(BuildContext context) {
    final budget = context.watch<AppState>().budgetData;
    final sections = budget.expense.map((e) {
      final colors = [
        AppColors.dad,
        const Color(0xFF4A9990),
        AppColors.sage,
        AppColors.son,
        AppColors.dau,
      ];
      final idx = budget.expense.indexOf(e);
      return PieChartSectionData(
        value: (-e.amount).toDouble(),
        color: colors[idx % colors.length],
        title: e.label,
        titleStyle: const TextStyle(fontSize: 9, color: Colors.white),
        radius: 80,
      );
    }).toList();

    return SingleChildScrollView(
      child: Column(
        children: [
          Row(
            children: [
              _KpiCard(
                label: '월 수입',
                value: '+${budget.totalIncome}만',
                positive: true,
              ),
              const SizedBox(width: 10),
              _KpiCard(
                label: '월 지출',
                value: '${budget.totalExpense}만',
                positive: false,
              ),
              const SizedBox(width: 10),
              _KpiCard(
                label: '잔여',
                value: '${budget.balance}만',
                positive: budget.balance >= 0,
              ),
            ],
          ),
          const SizedBox(height: 18),
          _ChartCard(
            title: '분류별 고정지출',
            child: PieChart(
              PieChartData(
                sections: sections,
                centerSpaceRadius: 30,
                sectionsSpace: 2,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  decoration: AppDecorations.card(),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 13, 12, 13),
                        child: Row(
                          children: [
                            const Text(
                              '고정 수입',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textMid,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => showDialog(
                                context: context,
                                builder: (_) => _AddBudgetDialog(
                                  state: context.read<AppState>(),
                                  isIncome: true,
                                ),
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.borderMid,
                                    width: 1.5,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  '+ 추가',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMid,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      ...budget.income.asMap().entries.map(
                        (entry) => GestureDetector(
                          onLongPress: () => showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('수입 삭제'),
                              content: Text('${entry.value.label}을 삭제할까요?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('취소'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    context.read<AppState>().deleteIncome(
                                      entry.key,
                                    );
                                    Navigator.pop(context);
                                  },
                                  child: const Text(
                                    '삭제',
                                    style: TextStyle(color: AppColors.negative),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          child: _DataRow(
                            label: entry.value.label,
                            value: '+${entry.value.amount}만',
                            positive: true,
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.close,
                                size: 14,
                                color: AppColors.textHint,
                              ),
                              onPressed: () => showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text('삭제'),
                                  content: const Text('이 항목을 삭제할까요?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('취소'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        context.read<AppState>().deleteIncome(
                                          entry.key,
                                        );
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
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Container(
                  decoration: AppDecorations.card(),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 13, 12, 13),
                        child: Row(
                          children: [
                            const Text(
                              '고정 지출',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textMid,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => showDialog(
                                context: context,
                                builder: (_) => _AddBudgetDialog(
                                  state: context.read<AppState>(),
                                  isIncome: false,
                                ),
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.borderMid,
                                    width: 1.5,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  '+ 추가',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMid,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      ...budget.expense.asMap().entries.map(
                        (entry) => GestureDetector(
                          onLongPress: () => showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('지출 삭제'),
                              content: Text('${entry.value.label}을 삭제할까요?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('취소'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    context.read<AppState>().deleteExpense(
                                      entry.key,
                                    );
                                    Navigator.pop(context);
                                  },
                                  child: const Text(
                                    '삭제',
                                    style: TextStyle(color: AppColors.negative),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          child: _DataRow(
                            label: entry.value.label,
                            value: '${entry.value.amount}만',
                            positive: false,
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.close,
                                size: 14,
                                color: AppColors.textHint,
                              ),
                              onPressed: () => showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text('삭제'),
                                  content: const Text('이 항목을 삭제할까요?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('취소'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        context.read<AppState>().deleteExpense(
                                          entry.key,
                                        );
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
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════
// 거주지 이전
// ══════════════════════════════════════
class _MovePanel extends StatelessWidget {
  const _MovePanel();

  @override
  Widget build(BuildContext context) {
    final properties = context.watch<AppState>().properties;
    return SingleChildScrollView(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: () => showDialog(
                  context: context,
                  builder: (_) =>
                      _AddPropertyDialog(state: context.read<AppState>()),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.borderMid, width: 1.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    '+ 추가',
                    style: TextStyle(fontSize: 12, color: AppColors.textMid),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...properties.asMap().entries.map((entry) {
            final i = entry.key;
            final p = entry.value;
            return GestureDetector(
              onLongPress: () => showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('매물 삭제'),
                  content: Text('${p.name}을 삭제할까요?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('취소'),
                    ),
                    TextButton(
                      onPressed: () {
                        context.read<AppState>().deleteProperty(i);
                        Navigator.pop(context);
                      },
                      child: const Text(
                        '삭제',
                        style: TextStyle(color: AppColors.negative),
                      ),
                    ),
                  ],
                ),
              ),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: AppDecorations.card(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              p.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              size: 16,
                              color: AppColors.textHint,
                            ),
                            onPressed: () => showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('매물 삭제'),
                                content: Text('${p.name}을 삭제할까요?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('취소'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      context.read<AppState>().deleteProperty(
                                        properties.indexOf(p),
                                      );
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
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: p.fields
                            .map(
                              (f) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 100,
                                      child: Text(
                                        '- ${f.key}',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.textSoft,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      f.value,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════
// 책
// ══════════════════════════════════════
class _BooksPanel extends StatefulWidget {
  const _BooksPanel();

  @override
  State<_BooksPanel> createState() => _BooksPanelState();
}

class _BooksPanelState extends State<_BooksPanel> {
  BookOwned? _filter;

  Color _statusColor(BookOwned o) {
    switch (o) {
      case BookOwned.unowned:
        return const Color(0xFFF3F4F6);
      case BookOwned.notOwned:
        return const Color(0xFFE0F2FE);
      case BookOwned.owned:
        return const Color(0xFFE0F2FE);
      case BookOwned.reading:
        return const Color(0xFFFEF3C7);
      case BookOwned.done:
        return const Color(0xFFDCFCE7);
    }
  }

  Color _statusTextColor(BookOwned o) {
    switch (o) {
      case BookOwned.unowned:
        return const Color(0xFF6B7280);
      case BookOwned.notOwned:
        return const Color(0xFF0369A1);
      case BookOwned.owned:
        return const Color(0xFF0369A1);
      case BookOwned.reading:
        return const Color(0xFFB45309);
      case BookOwned.done:
        return const Color(0xFF15803D);
    }
  }

  @override
  Widget build(BuildContext context) {
    final books = context.watch<AppState>().books;
    final filtered = _filter == null
        ? books
        : books.where((b) => b.owned == _filter).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 필터 칩
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChip(
                label: '전체',
                active: _filter == null,
                onTap: () => setState(() => _filter = null),
              ),
              const SizedBox(width: 6),
              ...BookOwned.values.map(
                (o) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _FilterChip(
                    label: BookItem(id: 0, title: '', owned: o).ownedLabel,
                    active: _filter == o,
                    onTap: () => setState(() => _filter = o),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => showDialog(
                  context: context,
                  builder: (_) =>
                      _AddBookDialog(state: context.read<AppState>()),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.borderMid, width: 1.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    '+ 추가',
                    style: TextStyle(fontSize: 12, color: AppColors.textMid),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Text(
                    '해당하는 책이 없어요',
                    style: TextStyle(color: AppColors.textHint, fontSize: 13),
                  ),
                )
              : ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final book = filtered[i];
                    return GestureDetector(
                      onLongPress: () => showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('책 삭제'),
                          content: Text('${book.title}을 삭제할까요?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('취소'),
                            ),
                            TextButton(
                              onPressed: () {
                                context.read<AppState>().deleteBook(book.id);
                                Navigator.pop(context);
                              },
                              child: const Text(
                                '삭제',
                                style: TextStyle(color: AppColors.negative),
                              ),
                            ),
                          ],
                        ),
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: AppDecorations.card(),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    book.title,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _statusColor(book.owned),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    book.ownedLabel,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: _statusTextColor(book.owned),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    size: 16,
                                    color: AppColors.textHint,
                                  ),
                                  onPressed: () => showDialog(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text('책 삭제'),
                                      content: Text('${book.title}을 삭제할까요?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text('취소'),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            context.read<AppState>().deleteBook(
                                              book.id,
                                            );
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
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            if (book.category.isNotEmpty)
                              _BookField(k: '카테고리', v: book.category),
                            if (book.author.isNotEmpty)
                              _BookField(k: '저자', v: book.author),
                            _BookField(k: '상태', v: book.ownedLabel),
                            if (book.summary.isNotEmpty)
                              _BookField(k: '요약', v: book.summary),
                            const SizedBox(height: 6),
                            Row(
                              children: List.generate(
                                5,
                                (i) => Icon(
                                  Icons.star,
                                  size: 14,
                                  color: i < book.rating
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFFD1D5DB),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _BookField extends StatelessWidget {
  final String k, v;
  const _BookField({required this.k, required this.v});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(
              k,
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSoft),
            ),
          ),
          Expanded(
            child: Text(
              v,
              style: const TextStyle(fontSize: 12.5, color: AppColors.textDark),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _FilterChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: active ? AppColors.sagePale : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? AppColors.sageLight : AppColors.borderMid,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: active ? AppColors.sage : AppColors.textMid,
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════
// 공통 위젯
// ══════════════════════════════════════
class _KpiCard extends StatelessWidget {
  final String label, value;
  final bool positive;
  const _KpiCard({
    required this.label,
    required this.value,
    required this.positive,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: AppDecorations.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11.5, color: AppColors.textSoft),
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w300,
                color: positive ? AppColors.positive : AppColors.negative,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _ChartCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.card(),
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textMid,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(height: 200, child: child),
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  final String label, value;
  final String? sub;
  final bool positive;
  final Widget? trailing;
  const _DataRow({
    required this.label,
    required this.value,
    this.sub,
    required this.positive,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textDark,
                  ),
                ),
                if (sub != null)
                  Text(
                    sub!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textHint,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              color: positive ? AppColors.positive : AppColors.negative,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

String _won(int amount) =>
    '${amount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}원';
String _manwon(int amount) => '${(amount / 10000).toStringAsFixed(0)}억';

// ══════════════════════════════════════
// 자산 추가 다이얼로그
// ══════════════════════════════════════
class _AddAssetDialog extends StatefulWidget {
  final AppState state;
  const _AddAssetDialog({required this.state});

  @override
  State<_AddAssetDialog> createState() => _AddAssetDialogState();
}

class _AddAssetDialogState extends State<_AddAssetDialog> {
  final _labelController = TextEditingController();
  final _amountController = TextEditingController();
  String _category = '부동산';
  bool _isDebt = false;

  @override
  void dispose() {
    _labelController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.warmWhite,
      title: const Text('자산 추가', style: TextStyle(fontSize: 15)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _labelController,
            decoration: const InputDecoration(hintText: '항목명 (예: 적금)'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _category,
            items: [
              '부동산',
              '주식',
              '예금',
              '대출',
              '기타',
            ].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) {
              if (v != null) setState(() => _category = v);
            },
            decoration: const InputDecoration(hintText: '카테고리'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: '금액 (만원 단위)'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Checkbox(
                value: _isDebt,
                activeColor: AppColors.sage,
                onChanged: (v) => setState(() => _isDebt = v ?? false),
              ),
              const Text('부채 항목', style: TextStyle(fontSize: 13)),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        ElevatedButton(
          onPressed: () {
            final label = _labelController.text.trim();
            final amount = int.tryParse(_amountController.text.trim()) ?? 0;
            if (label.isEmpty || amount == 0) return;
            widget.state.addAssetItem(
              AssetItem(
                label: label,
                category: _category,
                amount: _isDebt ? -amount : amount,
              ),
            );
            Navigator.pop(context);
          },
          child: const Text('추가'),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════
// 차입 추가 다이얼로그
// ══════════════════════════════════════
class _AddBorrowDialog extends StatefulWidget {
  final AppState state;
  const _AddBorrowDialog({required this.state});

  @override
  State<_AddBorrowDialog> createState() => _AddBorrowDialogState();
}

class _AddBorrowDialogState extends State<_AddBorrowDialog> {
  final _amountController = TextEditingController();
  final _fromController = TextEditingController();
  final _reasonController = TextEditingController();
  UserId _who = UserId.son;
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _amountController.dispose();
    _fromController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  String get _dateStr =>
      '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.warmWhite,
      title: const Text('차입 추가', style: TextStyle(fontSize: 15)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<UserId>(
              value: _who,
              items: [UserId.son, UserId.dau].map((id) {
                final u = UserModel.get(id);
                return DropdownMenuItem(
                  value: id,
                  child: Text('${u.emoji} ${u.name}'),
                );
              }).toList(),
              onChanged: (v) {
                if (v != null) setState(() => _who = v);
              },
              decoration: const InputDecoration(hintText: '차주'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: '금액 (원 단위)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _fromController,
              decoration: const InputDecoration(hintText: '입금처 (예: 어머니)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _reasonController,
              decoration: const InputDecoration(hintText: '사유'),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (picked != null) setState(() => _date = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.borderMid, width: 1.5),
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.cream,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: AppColors.textSoft,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _dateStr,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        ElevatedButton(
          onPressed: () {
            final amount = int.tryParse(_amountController.text.trim()) ?? 0;
            if (amount == 0) return;
            widget.state.addBorrow(
              BorrowItem(
                id: widget.state.nextBorrowId,
                who: _who,
                amount: amount,
                date: _dateStr,
                from: _fromController.text.trim(),
                reason: _reasonController.text.trim(),
              ),
            );
            Navigator.pop(context);
          },
          child: const Text('추가'),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════
// 책 추가 다이얼로그
// ══════════════════════════════════════
class _AddBookDialog extends StatefulWidget {
  final AppState state;
  const _AddBookDialog({required this.state});

  @override
  State<_AddBookDialog> createState() => _AddBookDialogState();
}

class _AddBookDialogState extends State<_AddBookDialog> {
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _categoryController = TextEditingController();
  BookOwned _owned = BookOwned.unowned;
  int _rating = 1;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.warmWhite,
      title: const Text('책 추가', style: TextStyle(fontSize: 15)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: '책 제목'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _authorController,
              decoration: const InputDecoration(hintText: '저자'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _categoryController,
              decoration: const InputDecoration(hintText: '카테고리'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<BookOwned>(
              value: _owned,
              items: BookOwned.values
                  .map(
                    (o) => DropdownMenuItem(
                      value: o,
                      child: Text(
                        BookItem(id: 0, title: '', owned: o).ownedLabel,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _owned = v);
              },
              decoration: const InputDecoration(hintText: '상태'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  '별점',
                  style: TextStyle(fontSize: 13, color: AppColors.textSoft),
                ),
                const SizedBox(width: 12),
                ...List.generate(
                  5,
                  (i) => GestureDetector(
                    onTap: () => setState(() => _rating = i + 1),
                    child: Icon(
                      Icons.star,
                      size: 24,
                      color: i < _rating
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFFD1D5DB),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        ElevatedButton(
          onPressed: () {
            final title = _titleController.text.trim();
            if (title.isEmpty) return;
            widget.state.addBook(
              BookItem(
                id: widget.state.nextBookId,
                title: title,
                author: _authorController.text.trim(),
                category: _categoryController.text.trim(),
                owned: _owned,
                rating: _rating,
              ),
            );
            Navigator.pop(context);
          },
          child: const Text('추가'),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════
// 수입/지출 추가 다이얼로그
// ══════════════════════════════════════
class _AddBudgetDialog extends StatefulWidget {
  final AppState state;
  final bool isIncome;
  const _AddBudgetDialog({required this.state, required this.isIncome});

  @override
  State<_AddBudgetDialog> createState() => _AddBudgetDialogState();
}

class _AddBudgetDialogState extends State<_AddBudgetDialog> {
  final _labelController = TextEditingController();
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _labelController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.warmWhite,
      title: Text(
        widget.isIncome ? '수입 추가' : '지출 추가',
        style: const TextStyle(fontSize: 15),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _labelController,
            decoration: const InputDecoration(hintText: '항목명'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText:
                  '금액 (만원 단위, ${widget.isIncome ? '양수' : '양수 입력시 자동 음수 처리'})',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        ElevatedButton(
          onPressed: () {
            final label = _labelController.text.trim();
            final amount = int.tryParse(_amountController.text.trim()) ?? 0;
            if (label.isEmpty || amount == 0) return;
            if (widget.isIncome) {
              widget.state.addIncome(
                BudgetItem(label: label, amount: amount.abs()),
              );
            } else {
              widget.state.addExpense(
                BudgetItem(label: label, amount: -amount.abs()),
              );
            }
            Navigator.pop(context);
          },
          child: const Text('추가'),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════
// 매물 추가 다이얼로그
// ══════════════════════════════════════
class _AddPropertyDialog extends StatefulWidget {
  final AppState state;
  const _AddPropertyDialog({required this.state});

  @override
  State<_AddPropertyDialog> createState() => _AddPropertyDialogState();
}

class _AddPropertyDialogState extends State<_AddPropertyDialog> {
  final _nameController = TextEditingController();
  final _supplyAreaController = TextEditingController();
  final _landShareController = TextEditingController();
  final _askingPriceController = TextEditingController();
  final _actualPriceController = TextEditingController();
  final _floorAreaRatioController = TextEditingController();
  final _expectedFARController = TextEditingController();
  final _reconstructionController = TextEditingController();
  final _characterController = TextEditingController();
  final _regionController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _supplyAreaController.dispose();
    _landShareController.dispose();
    _askingPriceController.dispose();
    _actualPriceController.dispose();
    _floorAreaRatioController.dispose();
    _expectedFARController.dispose();
    _reconstructionController.dispose();
    _characterController.dispose();
    _regionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.warmWhite,
      title: const Text('매물 추가', style: TextStyle(fontSize: 15)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _field(_nameController, '매물명 (예: 과천 주공8단지)'),
            const SizedBox(height: 12),
            _fieldWithSuffix(_supplyAreaController, '공급면적', '㎡'),
            _fieldWithSuffix(_landShareController, '대지지분', '㎡'),
            _fieldWithSuffix(_askingPriceController, '호가', '만원'),
            _fieldWithSuffix(_actualPriceController, '실거래가', '만원'),
            _fieldWithSuffix(_floorAreaRatioController, '용적률', '%'),
            _fieldWithSuffix(_expectedFARController, '기대용적률', '%'),
            _field(_reconstructionController, '재건축 현황 (예: 조합설립인가)'),
            const SizedBox(height: 10),
            _field(_characterController, '특성 (예: 거주적합)'),
            const SizedBox(height: 10),
            _field(_regionController, '지역 (예: 과천)'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        ElevatedButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) return;
            final fields = <PropertyField>[
              if (_supplyAreaController.text.isNotEmpty)
                PropertyField(
                  key: '공급면적',
                  value: '${_supplyAreaController.text.trim()}㎡',
                ),
              if (_landShareController.text.isNotEmpty)
                PropertyField(
                  key: '대지지분',
                  value: '${_landShareController.text.trim()}㎡',
                ),
              if (_askingPriceController.text.isNotEmpty)
                PropertyField(
                  key: '호가',
                  value: '${_askingPriceController.text.trim()}만원',
                ),
              if (_actualPriceController.text.isNotEmpty)
                PropertyField(
                  key: '실거래가',
                  value: '${_actualPriceController.text.trim()}만원',
                ),
              if (_floorAreaRatioController.text.isNotEmpty)
                PropertyField(
                  key: '용적률',
                  value: '${_floorAreaRatioController.text.trim()}%',
                ),
              if (_expectedFARController.text.isNotEmpty)
                PropertyField(
                  key: '기대용적률',
                  value: '${_expectedFARController.text.trim()}%',
                ),
              if (_reconstructionController.text.isNotEmpty)
                PropertyField(
                  key: '재건축 현황',
                  value: _reconstructionController.text.trim(),
                ),
              if (_characterController.text.isNotEmpty)
                PropertyField(
                  key: '특성',
                  value: _characterController.text.trim(),
                ),
              if (_regionController.text.isNotEmpty)
                PropertyField(key: '지역', value: _regionController.text.trim()),
            ];
            widget.state.addProperty(Property(name: name, fields: fields));
            Navigator.pop(context);
          },
          child: const Text('추가'),
        ),
      ],
    );
  }

  Widget _field(TextEditingController c, String hint) => TextField(
    controller: c,
    decoration: InputDecoration(hintText: hint),
  );

  Widget _fieldWithSuffix(
    TextEditingController c,
    String label,
    String suffix,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: AppColors.textSoft),
          ),
        ),
        Expanded(
          child: TextField(
            controller: c,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: '숫자만 입력'),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          suffix,
          style: const TextStyle(fontSize: 12.5, color: AppColors.textSoft),
        ),
      ],
    ),
  );
}
