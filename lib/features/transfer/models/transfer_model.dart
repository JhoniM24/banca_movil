class TransferModel {
  final String targetAccount;
  final double amount;
  final String? note; // Una nota opcional para la transferencia (ej. "Pago de almuerzo")

  TransferModel({
    required this.targetAccount,
    required this.amount,
    this.note,
  });

  // Validación interna del modelo para asegurar que cumple con las reglas del negocio
  bool isValid(double senderBalance, String senderAccount) {
    if (targetAccount.isEmpty) return false;
    if (targetAccount == senderAccount) return false; // No transferirse a uno mismo
    if (amount <= 0) return false; // Montos no negativos ni cero
    if (amount > senderBalance) return false; // No sobregirar la cuenta
    return true;
  }

  // Permite mapear los datos si vinieran estructurados desde un JSON o un servicio externo
  factory TransferModel.fromMap(Map<String, dynamic> map) {
    return TransferModel(
      targetAccount: map['targetAccount'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      note: map['note'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'targetAccount': targetAccount,
      'amount': amount,
      'note': note,
    };
  }
}