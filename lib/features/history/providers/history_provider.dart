import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction_model.dart';

class HistoryProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<TransactionModel> _allTransactions = [];
  bool _isLoading = false;

  List<TransactionModel> get allTransactions => _allTransactions;
  bool get isLoading => _isLoading;

  Future<void> fetchFullHistory(String uid) async {
    _isLoading = true;
    notifyListeners();

    try {
      final senderQuery = await _db.collection('transactions')
          .where('senderId', isEqualTo: uid)
          .get();

      final receiverQuery = await _db.collection('transactions')
          .where('receiverId', isEqualTo: uid)
          .get();

      List<TransactionModel> tempTransactions = [];

      // Mapear transacciones enviadas
      for (var doc in senderQuery.docs) {
        tempTransactions.add(
          TransactionModel.fromMap(doc.data(), doc.id, uid)
        );
      }

      // Mapear transacciones recibidas
      for (var doc in receiverQuery.docs) {
        tempTransactions.add(
          TransactionModel.fromMap(doc.data(), doc.id, uid)
        );
      }

      // Ordenar por fecha (de la más reciente a la más antigua)
      tempTransactions.sort((a, b) {
        if (a.timestamp == null || b.timestamp == null) return 0;
        return b.timestamp!.compareTo(a.timestamp!);
      });

      _allTransactions = tempTransactions;
    } catch (_) {
      // Manejo de errores de red
    }

    _isLoading = false;
    notifyListeners();
  }
}