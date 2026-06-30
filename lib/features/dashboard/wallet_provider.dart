import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../core/api_endpoints.dart';
import '../../core/auth_storage.dart';
import '../../models/wallet_model.dart';
import '../../models/transaction_model.dart';
import '../../models/bill_model.dart';

enum WalletState { initial, loading, loaded, error }

class WalletProvider with ChangeNotifier {
  WalletState _state = WalletState.initial;
  Wallet? _wallet;
  List<TransactionModel> _transactions = [];
  List<Bill> _bills = [];
  String? _errorMessage;

  WalletState get state => _state;
  Wallet? get wallet => _wallet;
  List<TransactionModel> get transactions => _transactions;
  List<Bill> get bills => _bills;
  String? get errorMessage => _errorMessage;

  Future<void> fetchData() async {
    _state = WalletState.loading;
    notifyListeners();

    try {
      final phone = await AuthStorage.getPhone();
      if (phone == null) throw Exception("Numéro de téléphone non trouvé");

      await fetchBalance();
      await fetchTransactions();

      _state = WalletState.loaded;
    } catch (e) {
      _state = WalletState.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> fetchBalance() async {
    final phone = await AuthStorage.getPhone();
    final encodedPhone = Uri.encodeComponent(phone!);
    final url = ApiEndpoints.getBalance(encodedPhone);

    final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      _wallet = Wallet.fromJson(json.decode(response.body));
    } else {
      throw Exception("Erreur ${response.statusCode}: Impossible de récupérer le solde");
    }
  }

  Future<void> fetchTransactions() async {
    try {
      final phone = await AuthStorage.getPhone();
      final encodedPhone = Uri.encodeComponent(phone!);
      final url = ApiEndpoints.getTransactions(encodedPhone);

      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _transactions = data.map((item) => TransactionModel.fromJson(item)).toList();
      } else {
        _transactions = [];
      }
    } catch (e) {
      debugPrint("Error fetching transactions: $e");
      _transactions = [];
    }
  }

  Future<void> fetchBills() async {
    _state = WalletState.loading;
    notifyListeners();
    try {
      final phone = await AuthStorage.getPhone();
      final encodedPhone = Uri.encodeComponent(phone!);
      final url = ApiEndpoints.getUnpaidBills(encodedPhone);

      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _bills = data.map((item) => Bill.fromJson(item)).toList();
        _state = WalletState.loaded;
      } else {
        _bills = [];
        _state = WalletState.loaded;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _state = WalletState.error;
    }
    notifyListeners();
  }

  Future<void> paySelectedBills(String serviceName, List<String> references) async {
    final phone = await AuthStorage.getPhone();
    final response = await http.post(
      Uri.parse(ApiEndpoints.payFactures),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "phoneNumber": phone,
        "serviceName": serviceName,
        "factureReferences": references
      }),
    );

    if (response.statusCode == 200) {
      await fetchData();
    } else {
      throw Exception('Échec du paiement des factures');
    }
  }

  Future<void> payCurrentMonthBill(String serviceName, double amount) async {
    final phone = await AuthStorage.getPhone();
    final response = await http.post(
      Uri.parse(ApiEndpoints.payFacture),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "phoneNumber": phone,
        "serviceName": serviceName,
        "amount": amount
      }),
    );

    if (response.statusCode == 200) {
      await fetchData();
    } else {
      throw Exception('Échec du paiement de la facture');
    }
  }

  Future<void> performTransfer(String sender, String receiver, double amount) async {
    final response = await http.post(
      Uri.parse(ApiEndpoints.transfer),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "senderPhone": sender,
        "receiverPhone": receiver,
        "amount": amount
      }),
    );

    if (response.statusCode == 200) {
      await fetchData();
    } else {
      throw Exception('Échec du transfert');
    }
  }
}