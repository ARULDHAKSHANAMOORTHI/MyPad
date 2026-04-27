import 'package:flutter/material.dart';
import '../services/wallet_service.dart';

class WalletProvider extends ChangeNotifier {
  final WalletService _service = WalletService();
  double? _initialAmount;
  bool _loading = false;

  double? get initialAmount => _initialAmount;
  bool get loading => _loading;

  Future<void> fetchWallet() async {
    _loading = true;
    notifyListeners();
    try {
      final data = await _service.getWallet();
      _initialAmount = data['initialAmount'] != null
          ? (data['initialAmount']).toDouble()
          : null;
    } catch (_) {}
    _loading = false;
    notifyListeners();
  }

  Future<void> saveWallet(double? amount) async {
    await _service.saveWallet(amount);
    _initialAmount = amount;
    notifyListeners();
  }
}
