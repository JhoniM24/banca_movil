import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/bank_theme.dart';
import '../../../core/utils/validators.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/transfer_provider.dart';
import '../models/transfer_model.dart';
import 'qr_scan_screen.dart';
import 'success_screen.dart';

class TransferFormScreen extends StatefulWidget {
  final String? initialAccount;
  const TransferFormScreen({Key? key, this.initialAccount}) : super(key: key);

  @override
  State<TransferFormScreen> createState() => _TransferFormScreenState();
}

class _TransferFormScreenState extends State<TransferFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _accountController;
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _accountController = TextEditingController(text: widget.initialAccount);
  }

  @override
  void dispose() {
    _accountController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _scanQrCode() async {
    final scannedAccount = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const QrScanScreen()),
    );
    if (scannedAccount != null) {
      setState(() {
        _accountController.text = scannedAccount;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Código QR escaneado con éxito.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final txProvider = Provider.of<TransferProvider>(context);
    final user = authProvider.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Transferencia', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tarjeta de Balance del Emisor
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: SmartBankTheme.cardBlue,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: SmartBankTheme.amberGold.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('SALDO DISPONIBLE', style: TextStyle(color: SmartBankTheme.textGray, fontSize: 11, fontWeight: FontWeight.bold)),
                          SizedBox(height: 4),
                          Text('Tu cuenta corriente', style: TextStyle(color: SmartBankTheme.textWhite, fontSize: 13)),
                        ],
                      ),
                      Text(
                        '\$${user.balance.toStringAsFixed(2)}',
                        style: const TextStyle(color: SmartBankTheme.amberGold, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Formulario
                const Text('CUENTA DESTINO', style: TextStyle(color: SmartBankTheme.textGray, fontSize: 11, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _accountController,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final req = BankValidators.validateRequired(v, 'La cuenta destino');
                    if (req != null) return req;
                    if (v == user.accountNumber) return 'No puedes transferir dinero a ti mismo';
                    return null;
                  },
                  style: const TextStyle(color: SmartBankTheme.textWhite),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: SmartBankTheme.cardBlue,
                    hintText: 'Ej: 9876543210',
                    hintStyle: const TextStyle(color: SmartBankTheme.textGray),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    prefixIcon: const Icon(Icons.account_balance_wallet_outlined, color: SmartBankTheme.textGray),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.qr_code_scanner, color: SmartBankTheme.amberGold),
                      tooltip: 'Escanear código QR',
                      onPressed: _scanQrCode,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                const Text('MONTO (USD)', style: TextStyle(color: SmartBankTheme.textGray, fontSize: 11, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) {
                    final req = BankValidators.validateRequired(v, 'El monto');
                    if (req != null) return req;
                    final parsed = double.tryParse(v!);
                    if (parsed == null) return 'Introduce un número válido';
                    if (parsed <= 0) return 'El monto debe ser mayor a cero';
                    if (parsed > user.balance) return 'Saldo insuficiente';
                    return null;
                  },
                  style: const TextStyle(color: SmartBankTheme.textWhite, fontSize: 18, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: SmartBankTheme.cardBlue,
                    hintText: '0.00',
                    hintStyle: const TextStyle(color: SmartBankTheme.textGray),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    prefixIcon: const Icon(Icons.attach_money, color: SmartBankTheme.amberGold),
                  ),
                ),
                const SizedBox(height: 20),

                const Text('CONCEPTO / NOTA (OPCIONAL)', style: TextStyle(color: SmartBankTheme.textGray, fontSize: 11, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _noteController,
                  keyboardType: TextInputType.text,
                  style: const TextStyle(color: SmartBankTheme.textWhite),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: SmartBankTheme.cardBlue,
                    hintText: 'Ej: Pago de almuerzo',
                    hintStyle: const TextStyle(color: SmartBankTheme.textGray),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    prefixIcon: const Icon(Icons.notes, color: SmartBankTheme.textGray),
                  ),
                ),
                const SizedBox(height: 32),

                // Error del Provider si existe
                if (txProvider.errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: SmartBankTheme.errorRed.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: SmartBankTheme.errorRed),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: SmartBankTheme.errorRed),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            txProvider.errorMessage!,
                            style: const TextStyle(color: SmartBankTheme.errorRed, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                txProvider.isLoading
                    ? const Center(child: CircularProgressIndicator(color: SmartBankTheme.amberGold))
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SmartBankTheme.amberGold,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          if (_formKey.currentState!.validate() && user != null) {
                            final double parsedAmount = double.parse(_amountController.text);
                            
                            final transferRequest = TransferModel(
                              targetAccount: _accountController.text.trim(),
                              amount: parsedAmount,
                              note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
                            );
                            
                            bool success = await txProvider.executeTransfer(
                              senderId: user.uid,
                              senderAccount: user.accountNumber,
                              senderBalance: user.balance,
                              transferData: transferRequest,
                            );

                            if (success) {
                              await authProvider.fetchUserData(user.uid);
                              if (mounted) {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (context) => const SuccessScreen()),
                                );
                              }
                            }
                          }
                        },
                        child: const Text(
                          'Confirmar Transferencia',
                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}