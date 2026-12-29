import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ly_transfer/models/recipient.dart';
import 'package:ly_transfer/viewmodels/auth_view_model.dart';
import 'package:ly_transfer/viewmodels/history_view_model.dart';
import 'package:ly_transfer/viewmodels/send_view_model.dart';
import 'package:ly_transfer/viewmodels/transfer_view_model.dart';

const _personIban = 'LY10002048000020100120401';

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  Future<void> signIn() {
    return container
        .read(authViewModelProvider.notifier)
        .login(username: 'mohamed', password: '123456');
  }

  group('login', () {
    test('signs in with valid details', () async {
      await signIn();

      expect(container.read(authViewModelProvider).value?.username, 'mohamed');
    });

    test('fails with a wrong password', () async {
      await container
          .read(authViewModelProvider.notifier)
          .login(username: 'mohamed', password: 'wrong-password');

      final state = container.read(authViewModelProvider);
      expect(state.hasError, isTrue);
      expect(state.error.toString(), 'Invalid username or password');
    });
  });

  group('IBAN', () {
    test('accepts a Libyan IBAN with spaces and lower case', () {
      final viewModel = container.read(transferViewModelProvider.notifier);

      expect(viewModel.validateIban('ly10 0020 4800 0020 1001 2040 1'), isNull);
    });

    test('rejects a wrong country, length or character', () {
      final viewModel = container.read(transferViewModelProvider.notifier);

      expect(viewModel.validateIban('TN10002048000020100120401'), isNotNull);
      expect(viewModel.validateIban('LY1000204800002010012040'), isNotNull);
      expect(viewModel.validateIban('LY1000204800002010012040A'), isNotNull);
    });

    test('rejects a personal account when company is selected', () async {
      await container
          .read(transferViewModelProvider.notifier)
          .verifyIban(_personIban, RecipientType.company);

      expect(container.read(transferViewModelProvider).hasError, isTrue);
    });
  });

  group('send', () {
    test('checks the amount against the balance and the limit', () {
      final viewModel = container.read(sendViewModelProvider.notifier);

      expect(viewModel.validateAmount('100', 500), isNull);
      expect(viewModel.validateAmount('0', 500), isNotNull);
      expect(viewModel.validateAmount('600', 500), 'Insufficient balance');
      expect(viewModel.validateAmount('5001', 10000), isNotNull);
    });

    test('lowers the balance and adds the transfer to the history', () async {
      await signIn();
      final before = container.read(authViewModelProvider).value!.balance;

      await container
          .read(sendViewModelProvider.notifier)
          .send(
            recipient: const Recipient(
              name: 'Ahmed Ali',
              iban: _personIban,
              type: RecipientType.person,
            ),
            amountText: '100',
            note: 'Test transfer',
          );

      expect(container.read(sendViewModelProvider).hasError, isFalse);
      expect(
        container.read(authViewModelProvider).value!.balance,
        before - 100,
      );

      final history = await container.read(transactionsProvider.future);
      expect(history.first.note, 'Test transfer');
      expect(history.first.amount, 100);
    });
  });
}
