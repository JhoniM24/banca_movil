import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String? id;
  final String senderId;
  final String senderAccount;
  final String receiverId;
  final String receiverAccount;
  final String? receiverName;
  final double amount;
  final String type;
  final String? referenceNumber;
  final DateTime? timestamp;
  final bool isIncoming; // Define si es un ingreso (+) o un egreso (-) para este usuario

  TransactionModel({
    this.id,
    required this.senderId,
    required this.senderAccount,
    required this.receiverId,
    required this.receiverAccount,
    this.receiverName,
    required this.amount,
    required this.type,
    this.referenceNumber,
    this.timestamp,
    required this.isIncoming,
  });

  // Convierte un documento de Firestore a un Objeto de Dart de forma segura
  factory TransactionModel.fromMap(Map<String, dynamic> map, String docId, String currentUid) {
    final Timestamp? ts = map['timestamp'] as Timestamp?;
    final String sId = map['senderId'] ?? '';
    
    return TransactionModel(
      id: docId,
      senderId: sId,
      senderAccount: map['senderAccount'] ?? 'N/A',
      receiverId: map['receiverId'] ?? '',
      receiverAccount: map['receiverAccount'] ?? 'N/A',
      receiverName: map['receiverName'],
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      type: map['type'] ?? 'Transferencia',
      referenceNumber: map['referenceNumber'],
      timestamp: ts?.toDate(),
      // Si el usuario actual es el que recibe, entonces es una transacción entrante (Incoming)
      isIncoming: sId != currentUid, 
    );
  }

  // Convierte el objeto a un Mapa para guardarlo en la base de datos si fuera necesario
  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderAccount': senderAccount,
      'receiverId': receiverId,
      'receiverAccount': receiverAccount,
      'receiverName': receiverName,
      'amount': amount,
      'type': type,
      'referenceNumber': referenceNumber,
      'timestamp': timestamp != null ? Timestamp.fromDate(timestamp!) : FieldValue.serverTimestamp(),
    };
  }
}