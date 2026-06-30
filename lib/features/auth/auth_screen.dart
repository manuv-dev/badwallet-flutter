import 'package:flutter/material.dart';
import '../../core/auth_storage.dart';
import '../dashboard/dashboard_screen.dart';

class AuthScreen extends StatelessWidget {
  final TextEditingController _phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF430C05), // Couleur sombre
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("BadWallet", style: TextStyle(color: Color(0xFFE1A624), fontSize: 40, fontWeight: FontWeight.bold)),
            SizedBox(height: 40),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone, // <--- C'est ici que tu forces le clavier numérique
          style: TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Entrez votre numéro",
            filled: true,
            fillColor: Colors.white12,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
            SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE1A624)),
              onPressed: () async {
                String phone = _phoneController.text.trim();
                if (phone.isNotEmpty) {
                  // 1. Sauvegarde
                  await AuthStorage.savePhone(phone);

                  // 2. Navigation vers le Dashboard (en remplaçant l'écran actuel)
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => DashboardScreen()),
                  );
                } else {
                  // Optionnel : afficher une erreur si le champ est vide
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Veuillez entrer un numéro valide")),
                  );
                }
              },
              child: Text("Se connecter", style: TextStyle(color: Color(0xFF430C05))),
            )
          ],
        ),
      ),
    );
  }
}