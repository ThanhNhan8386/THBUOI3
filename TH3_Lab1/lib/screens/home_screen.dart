import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../services/transaction_service.dart';
import '../models/app_transaction.dart';
import '../widgets/transaction_chart.dart';
import '../widgets/transaction_form.dart';
import '../widgets/transaction_list_item.dart';

class HomeScreen extends StatelessWidget {
  final User user;

  const HomeScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final transactionService = context.read<TransactionService>();
    final authService = context.read<AuthService>();

    return Scaffold(
      body: StreamBuilder<List<AppTransaction>>(
        stream: transactionService.streamTransactions(user),
        builder: (context, snapshot) {
          final transactions = snapshot.data ?? [];
          final isLoading =
              snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                floating: true,
                expandedHeight: 120,
                flexibleSpace: FlexibleSpaceBar(
                  title: const Text('Quản lý chi tiêu'),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.teal, Colors.tealAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.logout),
                    onPressed: () async {
                      await authService.signOut();
                    },
                  ),
                ],
              ),

              // Chart (CustomPainter)
              SliverToBoxAdapter(
                child: TransactionChart(transactions: transactions),
              ),

              // Form nhập giao dịch
              SliverToBoxAdapter(
                child: TransactionForm(
                  onSubmit:
                      ({
                        required double amount,
                        required String category,
                        required String description,
                        required DateTime date,
                      }) async {
                        await transactionService.addTransaction(
                          user: user,
                          amount: amount,
                          category: category,
                          description: description,
                          date: date,
                        );
                      },
                ),
              ),

              if (isLoading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                )
              else if (transactions.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: Text('Chưa có giao dịch nào')),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final tx = transactions[index];
                    return TransactionListItem(
                      transaction: tx,
                      onDelete: () async {
                        await transactionService.deleteTransaction(
                          user: user,
                          id: tx.id,
                        );
                      },
                    );
                  }, childCount: transactions.length),
                ),
            ],
          );
        },
      ),
    );
  }
}
