class Wallet {
  final double balance;

  Wallet({required this.balance});

  // Cette factory transforme le JSON reçu de l'API en objet Dart
  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      // On s'assure que la valeur est bien convertie en double
      balance: (json['balance'] as num).toDouble(),
    );
  }
}