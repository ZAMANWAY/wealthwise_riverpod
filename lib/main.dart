import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() => runApp(const ProviderScope(child: WealthWiseApp()));

class WealthWiseApp extends StatelessWidget {
  const WealthWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WealthWise',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff2563eb)),
        useMaterial3: true,
      ),
      home: const WealthWiseHome(),
    );
  }
}

class Transaction {
  const Transaction(this.label, this.category, this.amount, this.isIncome);

  final String label;
  final String category;
  final double amount;
  final bool isIncome;
}

final transactionsProvider = NotifierProvider<TransactionsNotifier, List<Transaction>>(
  TransactionsNotifier.new,
);

final balanceProvider = Provider<double>((ref) {
  return ref.watch(transactionsProvider).fold<double>(
        0,
        (sum, item) => sum + (item.isIncome ? item.amount : -item.amount),
      );
});

final spendingByCategoryProvider = Provider<Map<String, double>>((ref) {
  final spending = <String, double>{};
  for (final item in ref.watch(transactionsProvider).where((item) => !item.isIncome)) {
    spending[item.category] = (spending[item.category] ?? 0) + item.amount;
  }
  return spending;
});

class TransactionsNotifier extends Notifier<List<Transaction>> {
  @override
  List<Transaction> build() {
    return const [
          Transaction('Mobile contract payout', 'Income', 4200, true),
          Transaction('MacBook installment', 'Gear', 580, false),
          Transaction('Team lunch', 'Food', 76, false),
          Transaction('Firebase subscription', 'Tools', 29, false),
        ];
  }

  void addSampleExpense() {
    state = [
      ...state,
      Transaction('Design assets ${state.length}', 'Tools', 18.0 + state.length, false),
    ];
  }
}

class WealthWiseHome extends ConsumerWidget {
  const WealthWiseHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionsProvider);
    final balance = ref.watch(balanceProvider);
    final spending = ref.watch(spendingByCategoryProvider);

    return Scaffold(
      backgroundColor: const Color(0xfff8fafc),
      appBar: AppBar(
        title: const Text('WealthWise'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Add expense',
            onPressed: () => ref.read(transactionsProvider.notifier).addSampleExpense(),
            icon: const Icon(Icons.add_card_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _BalanceCard(balance: balance),
          const SizedBox(height: 20),
          Text('Spending mix', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final entry in spending.entries) _CategoryBar(label: entry.key, amount: entry.value),
          const SizedBox(height: 20),
          Text('Recent activity', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final item in transactions) _TransactionTile(item: item),
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});

  final double balance;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xff111827),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Available balance', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Text(
            '\$${balance.toStringAsFixed(0)}',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 12),
          const Text('Derived from Riverpod providers', style: TextStyle(color: Colors.white54)),
        ],
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.label, required this.amount});

  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) {
    final value = (amount / 650).clamp(0.05, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text(label), Text('\$${amount.toStringAsFixed(0)}')],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(value: value, minHeight: 8, borderRadius: BorderRadius.circular(8)),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.item});

  final Transaction item;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        leading: Icon(item.isIncome ? Icons.trending_up_rounded : Icons.payments_rounded),
        title: Text(item.label, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(item.category),
        trailing: Text(
          '${item.isIncome ? '+' : '-'}\$${item.amount.toStringAsFixed(0)}',
          style: TextStyle(color: item.isIncome ? Colors.green : Colors.red),
        ),
      ),
    );
  }
}
