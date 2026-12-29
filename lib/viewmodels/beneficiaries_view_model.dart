
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/recipient.dart';
import '../repositories/transfer_repository.dart';

final beneficiariesProvider = FutureProvider<List<Recipient>>((ref) {
  return ref.watch(transferRepositoryProvider).getBeneficiaries();
});

List<Recipient> filterRecipients(List<Recipient> recipients, String query) {
  final search = query.trim().toLowerCase();
  if (search.isEmpty) return recipients;
  return recipients
      .where(
        (r) =>
    r.name.toLowerCase().contains(search) ||
        r.iban.toLowerCase().contains(search),
  )
      .toList();
}