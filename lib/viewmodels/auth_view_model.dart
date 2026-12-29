import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends Notifier<AsyncValue<AppUser?>> {
  @override
  AsyncValue<AppUser?> build() {
    return const AsyncData(null);
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    final name = username.trim();
    final pass = password.trim();
    state = AsyncLoading();
    try {
      final repos = ref.read(authRepositoryProvider);
      final user = await repos.login(username: name, password: pass);
      state = AsyncData(user);
    } catch (e, stackTrace) {
      state = AsyncError(e, stackTrace);
    }
  }

  void deductBalance(double amount) {
    final user = state.value;
    if (user == null) return;
    state = AsyncData(user.copyWith(balance: user.balance - amount));
  }

  void logout() {
    state = const AsyncData(null);
  }

  String? validateUsername(String? name) {
    if (name == null || name.trim().isEmpty) {
      return 'Please enter your username';
    }
    return null;
  }

  String? validatePassword(String? pass) {
    if (pass == null || pass.trim().isEmpty) {
      return 'Please enter password';
    }
    if (pass.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }
}

final authViewModelProvider =
    NotifierProvider<AuthViewModel, AsyncValue<AppUser?>>(AuthViewModel.new);
