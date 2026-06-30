import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class AppDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primary),
            child: Text("BadWallet", style: TextStyle(color: AppColors.accent, fontSize: 24)),
          ),
          ListTile(title: Text("Tableau de bord"), onTap: () => Navigator.pushNamed(context, '/dashboard')),
          ListTile(title: Text("Transférer"), onTap: () => Navigator.pushNamed(context, '/transfer')),
          ListTile(title: Text("Paiement Factures"), onTap: () => Navigator.pushNamed(context, '/bills')),
          ListTile(title: Text("Historique"), onTap: () => Navigator.pushNamed(context, '/history')),
        ],
      ),
    );
  }
}