import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/app_exception.dart';
import '../core/network/dio_client.dart';
import '../models/recipient.dart';
import '../models/transaction.dart';

class TransferRepository {
  final Dio _dio;

  TransferRepository(this._dio);

  Future<Recipient> verifyIban(String iban) async {
    try {
      final response = await _dio.get(
        '/recipients/verify',
        queryParameters: {'iban': iban},
      );
      return Recipient.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<List<Recipient>> getBeneficiaries() async {
    try {
      final response = await _dio.get('/beneficiaries');
      final list = response.data as List;
      return list
          .map((item) => Recipient.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<List<Transaction>> getTransactions() async {
    try {
      final response = await _dio.get('/transfers');
      final list = response.data as List;
      return list
          .map((item) => Transaction.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Transaction> sendTransfer({
    required String fromAccount,
    required Recipient recipient,
    required double amount,
    String? note,
  }) async {
    try {
      final response = await _dio.post(
        '/transfers',
        data: {
          'fromAccount': fromAccount,
          'recipientName': recipient.name,
          'recipientIban': recipient.iban,
          'amount': amount,
          'note': note,
        },
      );
      return Transaction.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
}

final transferRepositoryProvider = Provider<TransferRepository>((ref) {
  return TransferRepository(ref.read(dioProvider));
});
