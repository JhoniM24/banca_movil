import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/bank_theme.dart';
import '../providers/transfer_provider.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final txProvider = Provider.of<TransferProvider>(context, listen: false);
    final receipt = txProvider.lastTransferReceipt;

    if (receipt == null) return const Scaffold(body: Center(child: Text("No se encontró el recibo.")));

    final String formattedDate = DateFormat('dd/MM/yyyy - hh:mm a').format(receipt['date'] as DateTime);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Icon(Icons.check_circle, color: Colors.green, size: 90),
              const SizedBox(height: 24),
              const Text(
                'TRANSFERENCIA EXITOSA',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, letterSpacing: 1.2),
              ),
              const SizedBox(height: 8),
              const Text(
                '¡Dinero Enviado!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: SmartBankTheme.textWhite),
              ),
              const SizedBox(height: 4),
              const Text(
                'Tu transferencia fue procesada con éxito',
                textAlign: TextAlign.center,
                style: TextStyle(color: SmartBankTheme.textGray, fontSize: 14),
              ),
              const SizedBox(height: 40),

              // Detalles del recibo
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: SmartBankTheme.cardBlue,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text('MONTO TRANSFERIDO', style: TextStyle(color: SmartBankTheme.textGray, fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('\$${(receipt['amount'] as double).toStringAsFixed(2)}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: SmartBankTheme.amberGold)),
                    Text(formattedDate, style: const TextStyle(color: SmartBankTheme.textGray, fontSize: 12)),
                    const Divider(height: 30, color: SmartBankTheme.darkBlueBg),
                    _buildReceiptRow('Destinatario:', receipt['receiverName']),
                    _buildReceiptRow('Cuenta Destino:', receipt['receiverAccount']),
                    _buildReceiptRow('Nro. Referencia:', receipt['referenceNumber']),
                    _buildReceiptRow('Saldo Restante:', '\$${(receipt['updatedBalance'] as double).toStringAsFixed(2)}'),
                  ],
                ),
              ),

              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: SmartBankTheme.cardBlue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: SmartBankTheme.amberGold)),
                ),
                onPressed: () {
                  Navigator.pop(context); // Regresa al Dashboard principal
                },
                child: const Text('Volver al Inicio', style: TextStyle(color: SmartBankTheme.amberGold, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: SmartBankTheme.textGray, fontSize: 13)),
          Text(value, style: const TextStyle(color: SmartBankTheme.textWhite, fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}