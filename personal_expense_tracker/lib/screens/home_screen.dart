import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../main.dart';
import '../models/expense.dart';
import '../repositories/expense_repo.dart';
import 'expense_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ExpenseRepo repo;
  late Future<List<Expense>> _future;

  @override
  void initState() {
    super.initState();
    repo = ExpenseRepo(supabase);
    _future = repo.listExpenses();
  }

  void _reload() {
    setState(() => _future = repo.listExpenses());
  }

  Future<void> _logout() async {
    await supabase.auth.signOut();
  }

  double _monthTotal(List<Expense> items) {
    final now = DateTime.now();
    return items
        .where((e) => e.occurredOn.year == now.year && e.occurredOn.month == now.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'en_US', symbol: '');

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Expenses'),
        actions: [
          IconButton(
            onPressed: _logout,
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final ok = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const ExpenseFormScreen()),
          );
          if (ok == true) _reload();
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Expense>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }

          final items = snap.data ?? [];

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    title: const Text('This month total'),
                    subtitle: const Text('Simple summary'),
                    trailing: Text(fmt.format(_monthTotal(items))),
                  ),
                ),
                const SizedBox(height: 12),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Center(child: Text('No expenses yet. Tap + to add one.')),
                  )
                else
                  ...items.map((e) {
                    return Card(
                      child: ListTile(
                        title: Text(e.title),
                        subtitle: Text('${e.category} • ${DateFormat('yyyy-MM-dd').format(e.occurredOn)}'),
                        trailing: Text(fmt.format(e.amount)),
                        onTap: () async {
                          final ok = await Navigator.of(context).push<bool>(
                            MaterialPageRoute(builder: (_) => ExpenseFormScreen(existing: e)),
                          );
                          if (ok == true) _reload();
                        },
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}
