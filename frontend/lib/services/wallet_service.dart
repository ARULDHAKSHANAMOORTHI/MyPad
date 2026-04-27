import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';

class WalletService {
  Future<Map<String, dynamic>> getWallet() async {
    final response = await http.get(Uri.parse(ApiConstants.wallet));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load wallet');
  }

  Future<void> saveWallet(double? initialAmount) async {
    final response = await http.post(
      Uri.parse(ApiConstants.wallet),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'initialAmount': initialAmount}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to save wallet');
    }
  }
}
