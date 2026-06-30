import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/app_theme.dart';
import '../dashboard/wallet_provider.dart';
import '../../models/transaction_model.dart';

class HistoryScreen extends StatefulWidget {
  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'XOF', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    // Rafraîchir les transactions à l'ouverture de l'écran
    Future.microtask(() => context.read<WalletProvider>().fetchTransactions());
  }

  @override
  Widget build(BuildContext context) {
    final walletProvider = context.watch<WalletProvider>();
    final transactions = walletProvider.transactions;

    return Scaffold(
      appBar: AppBar(
        title: Text("Historique des transactions", style: TextStyle(color: AppColors.accent)),
        backgroundColor: AppColors.primary,
        iconTheme: IconThemeData(color: AppColors.accent),
      ),
      body: walletProvider.state == WalletState.loading && transactions.isEmpty
          ? Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: () => walletProvider.fetchTransactions(),
              child: transactions.isEmpty
                  ? _buildEmptyState()
                  : _buildTransactionList(transactions),
            ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      children: [
        SizedBox(height: 100),
        Center(
          child: Column(
            children: [
              Icon(Icons.history, size: 80, color: Colors.grey[300]),
              SizedBox(height: 20),
              Text("Aucune transaction trouvée", style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionList(List<TransactionModel> transactions) {
    // Trier par date décroissante (la plus récente en haut)
    final sortedTransactions = List<TransactionModel>.from(transactions)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return ListView.separated(
      padding: EdgeInsets.all(16),
      itemCount: sortedTransactions.length,
      separatorBuilder: (context, index) => Divider(height: 1),
      itemBuilder: (context, index) {
        final tx = sortedTransactions[index];
        final isNegative = _isNegativeTransaction(tx.type);
        
        return ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          leading: CircleAvatar(
            backgroundColor: isNegative ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
            child: Icon(
              isNegative ? Icons.arrow_outward : Icons.south_west,
              color: isNegative ? Colors.red : Colors.green,
            ),
          ),
          title: Text(
            _getTransactionLabel(tx),
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            DateFormat('dd MMMM yyyy à HH:mm', 'fr_FR').format(tx.timestamp),
            style: TextStyle(fontSize: 12),
          ),
          trailing: Text(
            "${isNegative ? '-' : '+'} ${currencyFormat.format(tx.amount.abs())}",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isNegative ? Colors.red : Colors.green,
            ),
          ),
        );
      },
    );
  }

  bool _isNegativeTransaction(String type) {
    final t = type.toUpperCase();
    return t.contains('WITHDRAW') || t.contains('SENT') || t.contains('PAY') || t.contains('OUT');
  }

  String _getTransactionLabel(TransactionModel tx) {
    if (tx.description != null && tx.description!.isNotEmpty) {
      return tx.description!;
    }
    
    switch (tx.type.toUpperCase()) {
      case 'TRANSFER_SENT': return 'Transfert envoyé';
      case 'TRANSFER_RECEIVED': return 'Transfert reçu';
      case 'DEPOSIT': return 'Dépôt';
      case 'WITHDRAWAL': return 'Retrait';
      case 'BILL_PAYMENT': return 'Paiement de facture';
      default: return tx.type;
    }
  }
}
