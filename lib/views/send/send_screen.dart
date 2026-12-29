import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/recipient.dart';
import '../../models/transaction.dart';
import '../../viewmodels/auth_view_model.dart';
import '../../viewmodels/send_view_model.dart';
import '../widgets/primary_button.dart';
import '../widgets/recipient_avatar.dart';

class SendScreen extends ConsumerStatefulWidget {
  final Recipient recipient;

  const SendScreen({super.key, required this.recipient});

  @override
  ConsumerState<SendScreen> createState() => _SendScreenState();
}

class _SendScreenState extends ConsumerState<SendScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onSendPressed() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    ref
        .read(sendViewModelProvider.notifier)
        .send(
          recipient: widget.recipient,
          amountText: _amountController.text,
          note: _noteController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<Transaction?>>(sendViewModelProvider, (
      previous,
      next,
    ) {
      if (next is AsyncError) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(next.error.toString())));
      }
      if (next is AsyncData<Transaction?> && next.value != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transfer sent successfully')),
        );
        ref.read(sendViewModelProvider.notifier).reset();
        Navigator.of(context).pop();
      }
    });

    final user = ref.watch(authViewModelProvider).value;
    final balance = user?.balance ?? 0;
    final isLoading = ref.watch(sendViewModelProvider).isLoading;
    final viewModel = ref.read(sendViewModelProvider.notifier);
    final recipient = widget.recipient;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F4F1),
      appBar: AppBar(backgroundColor: const Color(0xFFF7F4F1)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipient.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          recipient.iban,
                          style: const TextStyle(
                            color: Color(0xFFF26B3A),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  RecipientAvatar(name: recipient.name, radius: 26),
                ],
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text('LYD', style: TextStyle(color: Colors.black54)),
              ),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
                validator: (value) => viewModel.validateAmount(value, balance),
                decoration: const InputDecoration(
                  hintText: '0',
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  for (final amount in SendViewModel.quickAmounts)
                    ActionChip(
                      label: Text('$amount LYD'),
                      onPressed: () => _amountController.text = '$amount',
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _InfoRow(
                      label: 'Balance',
                      value: '${balance.toStringAsFixed(2)} LYD',
                    ),
                    const Divider(),
                    _InfoRow(
                      label: 'Max sendable',
                      value:
                          '${viewModel.maxSendable(balance).toStringAsFixed(2)} LYD',
                    ),
                    const Divider(),
                    _InfoRow(
                      label: 'Transfer from',
                      value: user?.accountNumber ?? '-',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _noteController,
                maxLength: 100,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Add note',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Send',
                isLoading: isLoading,
                onPressed: _onSendPressed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
