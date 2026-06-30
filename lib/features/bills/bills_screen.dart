import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/app_theme.dart';
import '../dashboard/wallet_provider.dart';
import '../../models/bill_model.dart';

class BillsScreen extends StatefulWidget {
  @override
  _BillsScreenState createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  String? _selectedProvider;
  final List<Map<String, dynamic>> _providers = [
    {'name': 'ISM', 'icon': Icons.school},
    {'name': 'WOYAFAL', 'icon': Icons.electric_bolt},
    {'name': 'RAPIDO', 'icon': Icons.directions_car},
    {'name': 'SENELEC', 'icon': Icons.lightbulb},
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<WalletProvider>().fetchBills());
  }

  @override
  Widget build(BuildContext context) {
    final walletProvider = context.watch<WalletProvider>();
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'XOF', decimalDigits: 0);

    // Filtrer les factures par prestataire sélectionné
    final List<Bill> filteredBills = _selectedProvider == null 
        ? <Bill>[] 
        : walletProvider.bills.where((b) => b.serviceName == _selectedProvider).toList();

    final List<Bill> selectedBills = filteredBills.where((b) => b.isSelected).toList();
    final totalAmount = selectedBills.fold<double>(0, (sum, item) => sum + item.amount);

    return Scaffold(
      appBar: AppBar(
        title: Text("Paiement de Factures", style: TextStyle(color: AppColors.accent)),
        backgroundColor: AppColors.primary,
        iconTheme: IconThemeData(color: AppColors.accent),
      ),
      body: Column(
        children: [
          _buildProviderSelector(),
          if (_selectedProvider != null) _buildQuickPayButton(),
          Expanded(
            child: _selectedProvider == null 
              ? _buildEmptyState("Sélectionnez un fournisseur pour voir vos factures")
              : filteredBills.isEmpty 
                ? _buildEmptyState("Aucune facture impayée pour $_selectedProvider")
                : _buildBillsList(filteredBills, currencyFormat),
          ),
          if (selectedBills.isNotEmpty)
            _buildPaymentSummary(selectedBills, totalAmount, currencyFormat),
        ],
      ),
    );
  }

  Widget _buildQuickPayButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: OutlinedButton.icon(
        onPressed: () => _showQuickPayDialog(),
        icon: Icon(Icons.flash_on, color: AppColors.accent),
        label: Text("Payer le mois en cours ($_selectedProvider)", 
          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  void _showQuickPayDialog() {
    final amountController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Payer le mois en cours", textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Entrez le montant pour $_selectedProvider"),
            SizedBox(height: 15),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "Montant",
                suffixText: "XOF",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("ANNULER")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              final amount = double.tryParse(amountController.text) ?? 0;
              if (amount > 0) {
                Navigator.pop(context);
                _processQuickPayment(amount);
              }
            },
            child: Text("PAYER", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _processQuickPayment(double amount) async {
    try {
      await context.read<WalletProvider>().payCurrentMonthBill(_selectedProvider!, amount);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Paiement de $amount XOF réussi !"), backgroundColor: Colors.green),
      );
      setState(() => _selectedProvider = null);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
      );
    }
  }

  Widget _buildProviderSelector() {
    return Container(
      height: 120,
      padding: EdgeInsets.symmetric(vertical: 15),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 10),
        itemCount: _providers.length,
        itemBuilder: (context, index) {
          final provider = _providers[index];
          final isSelected = _selectedProvider == provider['name'];
          return GestureDetector(
            onTap: () => setState(() => _selectedProvider = provider['name']),
            child: Container(
              width: 100,
              margin: EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: AppColors.primary, width: 2),
                boxShadow: [if (isSelected) BoxShadow(color: Colors.black26, blurRadius: 5)],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(provider['icon'], color: isSelected ? AppColors.accent : AppColors.primary, size: 30),
                  SizedBox(height: 8),
                  Text(
                    provider['name'],
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 80, color: Colors.grey[300]),
            SizedBox(height: 20),
            Text(message, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildBillsList(List<Bill> bills, NumberFormat format) {
    return ListView.builder(
      padding: EdgeInsets.all(20),
      itemCount: bills.length,
      itemBuilder: (context, index) {
        final bill = bills[index];
        return Card(
          margin: EdgeInsets.only(bottom: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: CheckboxListTile(
            activeColor: AppColors.primary,
            title: Text(bill.reference, style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(DateFormat('MMMM yyyy', 'fr_FR').format(bill.date)),
            secondary: Text(format.format(bill.amount), 
              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
            value: bill.isSelected,
            onChanged: (val) {
              setState(() {
                bill.isSelected = val ?? false;
              });
            },
          ),
        );
      },
    );
  }

  Widget _buildPaymentSummary(List<Bill> selected, double total, NumberFormat format) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("${selected.length} facture(s) sélectionnée(s)", style: TextStyle(color: Colors.grey[600])),
              Text("Total: ${format.format(total)}", 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
            ],
          ),
          SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.accent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _showConfirmation(selected, total, format),
              child: Text("Payer maintenant", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  void _showConfirmation(List<Bill> selected, double total, NumberFormat format) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Confirmer le paiement", textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Souhaitez-vous payer ${selected.length} facture(s) pour un montant total de :"),
            SizedBox(height: 10),
            Text(format.format(total), 
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("ANNULER", style: TextStyle(color: AppColors.accent)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              Navigator.pop(context);
              _processPayment(selected);
            },
            child: Text("CONFIRMER", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _processPayment(List<Bill> selected) async {
    try {
      final refs = selected.map((b) => b.reference).toList();
      await context.read<WalletProvider>().paySelectedBills(_selectedProvider!, refs);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Paiement effectué avec succès !"), backgroundColor: Colors.green),
      );
      
      setState(() {
        _selectedProvider = null;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur lors du paiement : $e"), backgroundColor: Colors.red),
      );
    }
  }
}
