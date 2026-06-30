# BadWallet - Application de Mobile Money (Flutter)

BadWallet est une application mobile de gestion de portefeuille numérique développée avec Flutter. Elle consomme les APIs de BadWallet pour permettre aux utilisateurs de gérer leur solde, effectuer des transferts, payer des factures et consulter leur historique de transactions.

## 🚀 Fonctionnalités

### 1. Authentification
- Connexion simple via numéro de téléphone.
- Stockage sécurisé du numéro de téléphone en local.

### 2. Tableau de Bord (Home)
- Affichage du solde en temps réel.
- Possibilité de masquer/afficher le solde pour plus de confidentialité.
- Accès rapide aux actions principales (Transférer, Payer, Historique).
- Liste des 5 dernières transactions.
- Rafraîchissement par "Pull-to-refresh".

### 3. Transfert d'argent
- Envoi d'argent vers un autre numéro.
- Validation automatique du format du numéro (+22177XXXXXXX).
- Montant minimum de transfert : 100 XOF.
- Boîte de dialogue de confirmation avant exécution.

### 4. Paiement de Factures (Bills)
- Liste des fournisseurs disponibles (ISM, WOYAFAL, RAPIDO, SENELEC).
- Récupération et affichage des factures impayées.
- Sélection multiple de factures et paiement groupé.
- Option "Paiement rapide" pour les factures du mois en cours.

### 5. Historique
- Historique complet de toutes les transactions.
- Distinction visuelle claire (Couleurs/Icônes) :
    - 🔴 **Rouge** : Retraits, transferts envoyés, paiements.
    - 🟢 **Vert** : Dépôts, transferts reçus.

## 🛠️ Stack Technique
- **Framework** : Flutter
- **Gestion d'état** : Provider
- **Localisation** : intl (Français)
- **Stockage local** : flutter_secure_storage
- **Réseau** : http

## 📂 Structure du projet (Feature-first)
```text
lib/
├── core/             # Configuration, thèmes, endpoints API
├── features/         # Fonctionnalités par modules
│   ├── auth/         # Module d'authentification
│   ├── dashboard/    # Module Tableau de bord & Provider global
│   ├── transfer/     # Module de transfert d'argent
│   ├── bills/        # Module de paiement de factures
│   └── history/      # Module d'historique
├── models/           # Modèles de données (Wallet, Transaction, Bill)
└── main.dart         # Point d'entrée de l'application
```

## ⚙️ Installation & Configuration

1. **Prérequis** :
    - Flutter SDK installé.
    - Backend BadWallet fonctionnel et accessible sur le réseau.

2. **Configuration de l'API** :
    - Ouvrez `lib/core/api_endpoints.dart`.
    - Remplacez l'adresse IP par celle de votre serveur local (ex: `192.168.1.9`).

3. **Lancement** :
    ```bash
    flutter pub get
    flutter run
    ```

4. **Générer l'APK** :
    ```bash
    flutter build apk --release
    ```

## 📝 Auteur
- Développé par **manuv-dev**
