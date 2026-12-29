import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/app_exception.dart';
import '../models/recipient.dart';
import '../models/transaction.dart';
import '../repositories/transfer_repository.dart';
import 'auth_view_model.dart';
import 'history_view_model.dart';

class SendViewModel extends Notifier<AsyncValue<Transaction?>> {
  static const double maxPerTransfer = 5000;
  static const List<int> quickAmounts = [10, 50, 100, 200];

  @override
  AsyncValue<Transaction?> build() {
    return const AsyncData(null);
  }

  double maxSendable(double balance) {
    return balance < maxPerTransfer ? balance : maxPerTransfer;
  }

  String? validateAmount(String? value, double balance) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter an amount';
    }
    final amount = double.tryParse(value);
    if (amount == null) {
      return 'Please enter a valid number';
    }
    if (amount <= 0) {
      return 'Amount must be greater than zero';
    }
    if (amount > balance) {
      return 'Insufficient balance';
    }
    if (amount > maxPerTransfer) {
      return 'Maximum per transfer is ${maxPerTransfer.toStringAsFixed(0)} LYD';
    }
    return null;
  }

  Future<void> send({
    required Recipient recipient,
    required String amountText,
    String? note,
  }) async {
    state = const AsyncLoading();
    try {
      final user = ref.read(authViewModelProvider).value;
      if (user == null) {
        throw const AppException('Please sign in again');
      }
      final cleanNote = (note == null || note.trim().isEmpty)
          ? null
          : note.trim();
      final transaction = await ref
          .read(transferRepositoryProvider)
          .sendTransfer(
            fromAccount: user.accountNumber,
            recipient: recipient,
            amount: double.parse(amountText),
            note: cleanNote,
          );
      ref
          .read(authViewModelProvider.notifier)
          .deductBalance(transaction.amount);
      ref.invalidate(transactionsProvider);
      state = AsyncData(transaction);
    } catch (e, stackTrace) {
      state = AsyncError(e, stackTrace);
    }
  }

  void reset() {
    state = const AsyncData(null);
  }
}

final sendViewModelProvider =
    NotifierProvider<SendViewModel, AsyncValue<Transaction?>>(
      SendViewModel.new,
    );
