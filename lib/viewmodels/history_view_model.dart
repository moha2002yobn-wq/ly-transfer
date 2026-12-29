import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/transaction.dart';
import '../repositories/transfer_repository.dart';

final transactionsProvider = FutureProvider<List<Transaction>>((ref) {
  return ref.watch(transferRepositoryProvider).getTransactions();
});
