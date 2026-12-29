import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../viewmodels/auth_view_model.dart';
import '../beneficiaries/beneficiaries_tab.dart';
import '../history/history_tab.dart';
import '../login/login_screen.dart';
import 'transfer_tab.dart';

class TransferScreen extends ConsumerWidget {
  const TransferScreen({super.key});

  void _logout(BuildContext context, WidgetRef ref) {
    ref.read(authViewModelProvider.notifier).logout();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.read(authViewModelProvider).value;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F4F1),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF7F4F1),
          centerTitle: true,
          title: Column(
            children: [
              const Text(
                'Local Transfer',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
              ),
              if (user != null)
                Text(
                  user.name,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () => _logout(context, ref),
            ),
          ],
          bottom: const TabBar(
            labelColor: Color(0xFFF26B3A),
            indicatorColor: Color(0xFFF26B3A),
            unselectedLabelColor: Colors.black54,
            tabs: [
              Tab(icon: Icon(Icons.send_outlined), text: 'Transfer'),
              Tab(icon: Icon(Icons.person_outline), text: 'Beneficiary'),
              Tab(icon: Icon(Icons.history), text: 'History'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            TransferTab(),
            BeneficiariesTab(),
            HistoryTab(),
          ],
        ),
      ),
    );
  }
}