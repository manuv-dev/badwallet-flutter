import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/app_theme.dart';
import 'wallet_provider.dart';
import '../../models/transaction_model.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isBalanceVisible = true;
  final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'XOF', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<WalletProvider>().fetchData());
  }

  @override
  Widget build(BuildContext context) {
    final walletProvider = context.watch<WalletProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text("BadWallet", style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        iconTheme: IconThemeData(color: AppColors.accent),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () => walletProvider.fetchData(),
        child: _buildBody(walletProvider),
      ),
    );
  }

  Widget _buildBody(WalletProvider provider) {
    if (provider.state == WalletState.error) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 60),
            SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "Erreur: ${provider.errorMessage ?? 'Problème inconnu'}",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red),
              ),
            ),
            ElevatedButton(
              onPressed: () => provider.fetchData(),
              child: Text("Réessayer"),
            )
          ],
        ),
      );
    }

    if (provider.state == WalletState.loading && provider.wallet == null) {
      return Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBalanceCard(provider),
        _buildActionButtons(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Text(
            "Dernières transactions",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
        ),
        Expanded(
          child: _buildTransactionList(provider),
        ),
      ],
    );
  }

  Widget _buildBalanceCard(WalletProvider provider) {
    final balance = provider.wallet?.balance ?? 0.0;
    
    return Container(
      width: double.infinity,
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Solde actuel",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              IconButton(
                icon: Icon(
                  _isBalanceVisible ? Icons.visibility : Icons.visibility_off,
                  color: AppColors.accent,
                ),
                onPressed: () => setState(() => _isBalanceVisible = !_isBalanceVisible),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            _isBalanceVisible ? currencyFormat.format(balance) : "****** XOF",
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildQuickAction(Icons.send, "Transférer", () {
            Navigator.pushNamed(context, '/transfer');
          }),
          _buildQuickAction(Icons.receipt_long, "Payer", () {
            Navigator.pushNamed(context, '/bills');
          }),
          _buildQuickAction(Icons.history, "Historique", () {
            Navigator.pushNamed(context, '/history');
          }),
        ],
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 30),
          ),
          SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList(WalletProvider provider) {
    final transactions = provider.transactions;

    if (transactions.isEmpty) {
      return Center(
        child: Text("Aucune transaction récente"),
      );
    }

    // Trier par date décroissante pour le dashboard aussi
    final sortedTransactions = List<TransactionModel>.from(transactions)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 20),
      itemCount: sortedTransactions.length > 5 ? 5 : sortedTransactions.length,
      separatorBuilder: (context, index) => Divider(),
      itemBuilder: (context, index) {
        final tx = sortedTransactions[index];
        final isNegative = _isNegativeTransaction(tx.type);
        
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: isNegative ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
            child: Icon(
              isNegative ? Icons.arrow_outward : Icons.south_west,
              color: isNegative ? Colors.red : Colors.green,
              size: 20,
            ),
          ),
          title: Text(
            _getTransactionLabel(tx),
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(tx.timestamp)),
          trailing: Text(
            "${isNegative ? '-' : '+'} ${currencyFormat.format(tx.amount.abs())}",
            style: TextStyle(
              fontWeight: FontWeight.bold,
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
