class ApiEndpoints {
  // REMPLACEZ '10.0.2.2' par votre adresse IP locale (ex: 192.168.1.15)
  // car vous semblez tester sur un appareil physique ou via 4G.
  static const String baseUrl = 'http://192.168.1.9:8080/api';

  // Endpoints Wallets
  static String getBalance(String phone) => '$baseUrl/wallets/$phone/balance';
  static String transfer = '$baseUrl/wallets/transfer';
  static String payFacture = '$baseUrl/wallets/pay';
  static String payFactures = '$baseUrl/wallets/pay-factures';
  static String getTransactions(String phone) => '$baseUrl/wallets/$phone/transactions';
  
  // Endpoints Externes (Factures)
  static String getUnpaidBills(String phone) => '$baseUrl/external/factures/$phone';
}