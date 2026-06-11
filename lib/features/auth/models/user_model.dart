import 'dart:math';

class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String accountNumber;
  final double balance;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.accountNumber,
    required this.balance,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      uid: id,
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      accountNumber: map['accountNumber'] ?? '',
      balance: (map['balance'] as num?)?.toDouble() ?? 1000.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'accountNumber': accountNumber,
      'balance': balance,
    };
  }

  // Método auxiliar estático para inicializar datos requeridos por la rúbrica
  static Map<String, dynamic> generateInitialData(String fullName, String email, String phone) {
    final random = Random();
    String generatedAcc = List.generate(10, (_) => random.nextInt(10).toString()).join();
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'accountNumber': generatedAcc,
      'balance': 1000.0, // Saldo inicial reglamentario
    };
  }
}