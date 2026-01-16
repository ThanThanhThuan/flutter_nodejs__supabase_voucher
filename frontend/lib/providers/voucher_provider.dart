import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../models/voucher.dart';

const String baseUrl = 'http://localhost:3000/vouchers';

final voucherProvider = StateNotifierProvider<VoucherNotifier, List<Voucher>>((
  ref,
) {
  return VoucherNotifier();
});

class VoucherNotifier extends StateNotifier<List<Voucher>> {
  VoucherNotifier() : super([]) {
    fetchVouchers();
  }

  Future<void> fetchVouchers() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        state = data.map((e) => Voucher.fromJson(e)).toList();
      }
    } catch (e) {
      print("Error fetching vouchers: $e");
    }
  }

  // Create Voucher with Details
  // details arg is a List of Maps: [{'contactId': 1, 'creditToAdd': 100}, ...]
  Future<void> addVoucher(
    String code,
    String desc,
    DateTime date,
    List<Map<String, dynamic>> details,
  ) async {
    try {
      final body = json.encode({
        'voucherCode': code,
        'description': desc,
        'dateOfIssue': date.toIso8601String().split('T')[0],
        'details': details,
      });

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 200) {
        final newVoucher = Voucher.fromJson(json.decode(response.body));
        state = [newVoucher, ...state];
      }
    } catch (e) {
      print("Error adding voucher: $e");
    }
  }

  Future<void> deleteVoucher(int id) async {
    try {
      await http.delete(Uri.parse('$baseUrl/$id'));
      state = state.where((v) => v.id != id).toList();
    } catch (e) {
      print(e);
    }
  }
}
