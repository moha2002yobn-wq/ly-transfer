import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/app_exception.dart';
import '../models/recipient.dart';
import '../repositories/transfer_repository.dart';

class TransferViewModel extends Notifier<AsyncValue<Recipient?>> {
  @override
  AsyncValue<Recipient?> build() {
    return const AsyncData(null);
  }

  String normalizeIban(String value) {
    return value.replaceAll(' ', '').toUpperCase();
  }

  String? validateIban(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the recipient IBAN';
    }
    final iban = normalizeIban(value);
    if (!iban.startsWith('LY')) {
      return 'Please enter a valid Libyan IBAN starting with LY';
    }
    if (iban.length != 25) {
      return 'IBAN must be 25 characters';
    }
    if (!RegExp(r'^\d+$').hasMatch(iban.substring(2))) {
      return 'IBAN must contain digits only after LY';
    }
    return null;
  }

  Future<void> verifyIban(String value, RecipientType selectedType) async {
    state = const AsyncLoading();
    try {
      final recipient = await ref
          .read(transferRepositoryProvider)
          .verifyIban(normalizeIban(value));

      if (recipient.type != selectedType) {
        throw AppException(
          selectedType == RecipientType.person
              ? 'This IBAN belongs to a company account'
              : 'This IBAN belongs to a personal account',
        );
      }

      state = AsyncData(recipient);
    } catch (e, stackTrace) {
      state = AsyncError(e, stackTrace);
    }
  }

  void reset() {
    state = const AsyncData(null);
  }
}

final transferViewModelProvider =
    NotifierProvider<TransferViewModel, AsyncValue<Recipient?>>(
      TransferViewModel.new,
    );
