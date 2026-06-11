import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
import '../models/transfer_model.dart';

class TransferProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _lastTransferReceipt;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get lastTransferReceipt => _lastTransferReceipt;

  Future<bool> executeTransfer({
    required String senderId,
    required String senderAccount,
    required double senderBalance,
    required TransferModel transferData, 
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // 1. Usar las validaciones del propio modelo
    if (!transferData.isValid(senderBalance, senderAccount)) {
      if (transferData.amount <= 0) {
        _errorMessage = "El monto debe ser mayor a cero.";
      } else if (transferData.amount > senderBalance) {
        _errorMessage = "Saldo insuficiente para completar la transferencia.";
      } else if (transferData.targetAccount == senderAccount) {
        _errorMessage = "No puedes transferir dinero a tu propia cuenta.";
      } else {
        _errorMessage = "Datos de transferencia inválidos.";
      }
      _isLoading = false;
      notifyListeners();
      return false;
    }

    try {
      // Buscar la cuenta de destino en Firestore
      final receiverQuery = await _db
          .collection('users')
          .where('accountNumber', isEqualTo: transferData.targetAccount)
          .limit(1)
          .get();

      if (receiverQuery.docs.isEmpty) {
        throw Exception("La cuenta destino no existe.");
      }

      final receiverDoc = receiverQuery.docs.first;
      final String receiverId = receiverDoc.id;
      final String receiverName = receiverDoc.data()['fullName'] ?? 'Usuario';

      final senderDocRef = _db.collection('users').doc(senderId);
      final receiverDocRef = _db.collection('users').doc(receiverId);

      // Generar número de referencia adaptado al formato de la rúbrica (TXN-2026-XXXXXX)
      final randomRef = "TXN-2026-${100000 + Random().nextInt(900000)}";

      // 2. Transacción ATÓMICA
      await _db.runTransaction((transaction) async {
        final senderSnapshot = await transaction.get(senderDocRef);
        final receiverSnapshot = await transaction.get(receiverDocRef);

        final double currentSenderBalance = (senderSnapshot.data()?['balance'] as num).toDouble();
        final double currentReceiverBalance = (receiverSnapshot.data()?['balance'] as num).toDouble();

        if (currentSenderBalance < transferData.amount) {
          throw Exception("Saldo insuficiente detectado en el proceso.");
        }

        // Actualizar saldos de forma segura en la base de datos
        transaction.update(senderDocRef, {'balance': currentSenderBalance - transferData.amount});
        transaction.update(receiverDocRef, {'balance': currentReceiverBalance + transferData.amount});

        // Registrar en la colección global de transacciones
        final txRef = _db.collection('transactions').doc();
        transaction.set(txRef, {
          'senderId': senderId,
          'senderAccount': senderAccount,
          'receiverId': receiverId,
          'receiverAccount': transferData.targetAccount,
          'receiverName': receiverName,
          'amount': transferData.amount,
          'type': 'Transferencia',
          'referenceNumber': randomRef,
          'timestamp': FieldValue.serverTimestamp(),
        });

        _lastTransferReceipt = {
          'amount': transferData.amount,
          'receiverName': receiverName,
          'receiverAccount': transferData.targetAccount,
          'referenceNumber': randomRef,
          'updatedBalance': currentSenderBalance - transferData.amount,
          'date': DateTime.now(),
        };
      });

      _isLoading = false;
      notifyListeners();
      return true;

    } catch (e) {
      _errorMessage = e.toString().replaceAll("Exception: ", "");
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}