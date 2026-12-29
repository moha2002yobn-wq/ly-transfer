import 'package:dio/dio.dart';

import '../../data/mock_data.dart';

class MockInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final method = options.method;
    final path = options.path;

    if (method == 'POST' && path == '/auth/login') {
      _login(options, handler);
      return;
    }

    if (method == 'GET' && path == '/recipients/verify') {
      _verify(options, handler);
      return;
    }

    if (method == 'GET' && path == '/beneficiaries') {
      _ok(options, handler, mockBeneficiaries);
      return;
    }

    if (method == 'GET' && path == '/transfers') {
      _ok(options, handler, mockTransactions);
      return;
    }

    if (method == 'POST' && path == '/transfers') {
      _createTransfer(options, handler);
      return;
    }

    _error(options, handler, 404, 'Not found');
  }

  void _login(RequestOptions options, RequestInterceptorHandler handler) {
    final body = options.data as Map<String, dynamic>;
    final username = body['username'];
    final password = body['password'];

    final user = mockUsers
        .where((u) => u['username'] == username && u['password'] == password)
        .firstOrNull;

    if (user == null) {
      _error(options, handler, 401, 'Invalid username or password');
      return;
    }

    final result = Map<String, dynamic>.from(user)..remove('password');
    _ok(options, handler, result);
  }

  void _ok(
    RequestOptions options,
    RequestInterceptorHandler handler,
    dynamic data, {
    int statusCode = 200,
  }) {
    handler.resolve(
      Response(requestOptions: options, statusCode: statusCode, data: data),
    );
  }

  void _verify(RequestOptions options, RequestInterceptorHandler handler) {
    final iban = options.queryParameters['iban'] as String?;

    final recipient = mockRecipients
        .where((r) => r['iban'] == iban)
        .firstOrNull;

    if (recipient == null) {
      _error(options, handler, 404, 'Account not found');
      return;
    }

    _ok(options, handler, recipient);
  }

  void _createTransfer(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    final body = options.data as Map<String, dynamic>;
    final amount = body['amount'] as num?;

    if (amount == null || amount <= 0) {
      _error(options, handler, 400, 'Invalid amount');
      return;
    }

    final sender = mockUsers
        .where((u) => u['accountNumber'] == body['fromAccount'])
        .firstOrNull;

    if (sender == null) {
      _error(options, handler, 404, 'Sender account not found');
      return;
    }

    final balance = sender['balance'] as num;
    if (amount > balance) {
      _error(options, handler, 400, 'Insufficient balance');
      return;
    }
    sender['balance'] = balance - amount;

    final transaction = {
      ...body,
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'date': DateTime.now().toIso8601String(),
    };

    mockTransactions.insert(0, transaction);
    _ok(options, handler, transaction, statusCode: 201);
  }

  void _error(
    RequestOptions options,
    RequestInterceptorHandler handler,
    int statusCode,
    String message,
  ) {
    handler.reject(
      DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: options,
          statusCode: statusCode,
          data: {'message': message},
        ),
      ),
    );
  }
}
