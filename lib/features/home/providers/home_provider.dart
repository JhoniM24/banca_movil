import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  List<Map<String, dynamic>> _recentTransactions = [];
  DateTime _lastUpdate = DateTime.now();

  List<Map<String, dynamic>> get recentTransactions => _recentTransactions;
  DateTime get lastUpdate => _lastUpdate;

  // Escuchar las últimas transacciones en tiempo real para el resumen rápido
  void listenToRecentActivity(String uid) {
    _db.collection('transactions')
        .where('senderId', isEqualTo: uid)
        .snapshots()
        .listen((senderSnapshot) {
          
      _db.collection('transactions')
          .where('receiverId', isEqualTo: uid)
          .snapshots()
          .listen((receiverSnapshot) {
            
        List<Map<String, dynamic>> allTrans = [];
        
        for (var doc in senderSnapshot.docs) {
          var data = doc.data();
          data['isIncoming'] = false;
          allTrans.add(data);
        }
        
        for (var doc in receiverSnapshot.docs) {
          var data = doc.data();
          data['isIncoming'] = true;
          allTrans.add(data);
        }

        // Ordenar combinadas por fecha de la más reciente a la más antigua
        allTrans.sort((a, b) {
          Timestamp? tA = a['timestamp'] as Timestamp?;
          Timestamp? tB = b['timestamp'] as Timestamp?;
          if (tA == null || tB == null) return 0;
          return tB.compareTo(tA);
        });

        _recentTransactions = allTrans.take(3).toList();
        _lastUpdate = DateTime.now();
        notifyListeners();
      });
    });
  }
}