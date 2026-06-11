import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/bank_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/history_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (user != null) {
        Provider.of<HistoryProvider>(context, listen: false).fetchFullHistory(user.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final historyProvider = Provider.of<HistoryProvider>(context);
    final user = Provider.of<AuthProvider>(context).currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Movimientos', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: SmartBankTheme.amberGold),
            onPressed: () {
              if (user != null) historyProvider.fetchFullHistory(user.uid);
            },
          )
        ],
      ),
      body: SafeArea(
        child: historyProvider.isLoading
            ? const Center(child: CircularProgressIndicator(color: SmartBankTheme.amberGold))
            : historyProvider.allTransactions.isEmpty
                ? const Center(child: Text('No tienes transacciones registradas.', style: TextStyle(color: SmartBankTheme.textGray)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    itemCount: historyProvider.allTransactions.length,
                    itemBuilder: (context, index) {
                      final tx = historyProvider.allTransactions[index]; // Obtenemos el objeto estructurado
                      
                      final String formattedDateTime = tx.timestamp != null
                          ? DateFormat('dd/MM/yyyy - hh:mm a').format(tx.timestamp!)
                          : 'Reciente';

                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: SmartBankTheme.cardBlue,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      tx.isIncoming ? Icons.arrow_downward : Icons.arrow_upward,
                                      color: tx.isIncoming ? Colors.green : SmartBankTheme.amberGold,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      tx.type,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                    ),
                                  ],
                                ),
                                Text(
                                  "${tx.isIncoming ? '+' : '-'}\$${tx.amount.toStringAsFixed(2)}",
                                  style: TextStyle(
                                    color: tx.isIncoming ? Colors.green : SmartBankTheme.errorRed,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Origen: ${tx.senderAccount}', style: const TextStyle(color: SmartBankTheme.textGray, fontSize: 12)),
                                    const SizedBox(height: 2),
                                    Text('Destino: ${tx.receiverAccount}', style: const TextStyle(color: SmartBankTheme.textGray, fontSize: 12)),
                                  ],
                                ),
                                Text(
                                  formattedDateTime,
                                  style: const TextStyle(color: SmartBankTheme.textGray, fontSize: 11),
                                ),
                              ],
                            ),
                            if (tx.referenceNumber != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Ref: ${tx.referenceNumber}',
                                style: const TextStyle(color: SmartBankTheme.amberGold, fontSize: 11, fontStyle: FontStyle.italic),
                              )
                            ]
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}