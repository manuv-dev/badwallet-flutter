import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/auth_storage.dart';
import '../dashboard/wallet_provider.dart';

class TransferScreen extends StatefulWidget {
  @override
  _TransferScreenState createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _phoneController = TextEditingController(text: "+22177");
  final _amountController = TextEditingController();
  bool _isSubmitting = false;

  Future<void> _handleTransfer() async {
    final receiverPhone = _phoneController.text.trim();
    final amountDouble = double.tryParse(_amountController.text) ?? 0.0;

    // Validation
    final phoneRegex = RegExp(r'^\+22177\d{7}$');
    if (!phoneRegex.hasMatch(receiverPhone)) {
      _showError("Le numéro doit être au format +22177XXXXXXX");
      return;
    }

    if (amountDouble < 100) {
      _showError("Le montant minimum est de 100 XOF");
      return;
    }

    // Affichage de la confirmation
    _showConfirmationDialog(receiverPhone, amountDouble);
  }

  void _showConfirmationDialog(String receiver, double amount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Confirmer le transfert", 
          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Divider(),
            SizedBox(height: 10),
            Text("Vous allez envoyer"),
            Text("$amount XOF", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
            SizedBox(height: 10),
            Text("à"),
            Text(receiver, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 10),
            Divider(),
          ],
        ),
        actionsPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        actions: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text("Annuler"),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    _executeTransfer(receiver, amount);
                  },
                  child: Text("Confirmer"),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Future<void> _executeTransfer(String receiverPhone, double amountDouble) async {
    setState(() => _isSubmitting = true);

    try {
      final senderPhone = await AuthStorage.getPhone();
      await context.read<WalletProvider>().performTransfer(
        senderPhone!,
        receiverPhone,
        amountDouble,
      );
      
      _showSuccess(amountDouble.toString());
    } catch (e) {
      _showError("Échec du transfert: ${e.toString()}");
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String amount) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Icon(Icons.check_circle, color: Colors.green, size: 60),
        content: Text("Transfert réussi de $amount XOF vers ${_phoneController.text}", textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Ferme le dialog
              Navigator.of(context).pop(); // Retour au dashboard
            },
            child: Text("OK"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Transférer de l'argent", style: TextStyle(color: AppColors.accent)),
        backgroundColor: AppColors.primary,
        iconTheme: IconThemeData(color: AppColors.accent),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Destinataire", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 10),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: "+22177XXXXXXX",
                prefixIcon: Icon(Icons.phone, color: AppColors.primary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            SizedBox(height: 30),
            Text("Montant à envoyer (min. 100 XOF)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 10),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
              decoration: InputDecoration(
                hintText: "0",
                suffixText: "XOF",
                prefixIcon: Icon(Icons.money, color: AppColors.primary),
                filled: true,
                fillColor: Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _isSubmitting ? null : _handleTransfer,
                child: _isSubmitting 
                  ? CircularProgressIndicator(color: AppColors.accent)
                  : Text("Confirmer le transfert", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
