import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/expense.dart';

class ExpenseRepo {
  ExpenseRepo(this.client);
  final SupabaseClient client;

  Future<List<Expense>> listExpenses() async {
    final user = client.auth.currentUser;
    if (user == null) throw const AuthException('Not logged in');

    final data = await client
        .from('expenses')
        .select()
        .eq('user_id', user.id)
        .order('occurred_on', ascending: false)
        .order('created_at', ascending: false);

    return (data as List)
        .map((e) => Expense.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createExpense(Expense expense) async {
    await client.from('expenses').insert(expense.toInsertMap());
  }

  Future<void> updateExpense(String id, Expense expense) async {
    await client.from('expenses').update(expense.toUpdateMap()).eq('id', id);
  }

  Future<void> deleteExpense(String id) async {
    await client.from('expenses').delete().eq('id', id);
  }
}
