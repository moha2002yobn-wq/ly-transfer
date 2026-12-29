
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../models/recipient.dart';
import '../../viewmodels/transfer_view_model.dart';
import '../send/send_screen.dart';
import '../widgets/primary_button.dart';

class TransferTab extends ConsumerStatefulWidget {
  const TransferTab({super.key});

  @override
  ConsumerState<TransferTab> createState() => _TransferTabState();
}

class _TransferTabState extends ConsumerState<TransferTab> {
  final _formKey = GlobalKey<FormState>();
  final _ibanController = TextEditingController();
  RecipientType _selectedType = RecipientType.person;

  @override
  void dispose() {
    _ibanController.dispose();
    super.dispose();
  }

  void _onVerifyPressed() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    ref
        .read(transferViewModelProvider.notifier)
        .verifyIban(_ibanController.text, _selectedType);
  }

  Future<void> _openSendScreen(Recipient recipient) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SendScreen(recipient: recipient)),
    );
    if (!mounted) return;
    ref.read(transferViewModelProvider.notifier).reset();
    _ibanController.clear();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<Recipient?>>(transferViewModelProvider, (
        previous,
        next,
        ) {
      if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error.toString())),
        );
      }
      if (next is AsyncData<Recipient?>) {
        final recipient = next.value;
        if (recipient != null) {
          _openSendScreen(recipient);
        }
      }
    });

    final isLoading = ref.watch(transferViewModelProvider).isLoading;
    final viewModel = ref.read(transferViewModelProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _TypeCard(
                    icon: Icons.person_outline,
                    title: 'Person',
                    subtitle: 'Transfer to an individual account',
                    selected: _selectedType == RecipientType.person,
                    onTap: () {
                      setState(() => _selectedType = RecipientType.person);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TypeCard(
                    icon: Icons.apartment,
                    title: 'Company',
                    subtitle: 'Transfer to a business account',
                    selected: _selectedType == RecipientType.company,
                    onTap: () {
                      setState(() => _selectedType = RecipientType.company);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "Recipient's IBAN *",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ibanController,
                    validator: viewModel.validateIban,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: "Recipient's IBAN",
                      prefixIcon: const Icon(Icons.account_balance_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Verify',
                    isLoading: isLoading,
                    onPressed: _onVerifyPressed,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _TypeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0xFFF26B3A) : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFF1EEEA),
              child: Icon(icon, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}