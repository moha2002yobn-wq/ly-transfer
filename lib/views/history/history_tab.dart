
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../viewmodels/history_view_model.dart';
import '../widgets/recipient_avatar.dart';

class HistoryTab extends ConsumerWidget {
  const HistoryTab({super.key});

  String _formatDate(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year}  '
        '${two(date.hour)}:${two(date.minute)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsProvider);

    return transactionsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(child: Text(error.toString())),
      data: (transactions) {
        if (transactions.isEmpty) {
          return const Center(child: Text('No transfers yet'));
        }
        return RefreshIndicator(
          onRefresh: () => ref.refresh(transactionsProvider.future),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: transactions.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final transaction = transactions[index];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: RecipientAvatar(name: transaction.recipientName),
                  title: Text(
                    transaction.recipientName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${transaction.note ?? 'No note'}\n'
                        '${_formatDate(transaction.date)}',
                  ),
                  isThreeLine: true,
                  trailing: Text(
                    '-${transaction.amount.toStringAsFixed(2)} LYD',
                    style: const TextStyle(
                      color: Color(0xFFD9534F),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}