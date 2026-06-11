import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/theme/bank_theme.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // El QR contiene la información estructurada que leerá la cámara de la otra app
    final String qrData = "${user.accountNumber}|${user.uid}";

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil Bancario', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Avatar y Nombre de la sección de perfil (Página 9 del PDF)
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: SmartBankTheme.amberGold.withOpacity(0.2),
                      child: const Icon(Icons.person, size: 50, color: SmartBankTheme.amberGold),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.fullName,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: SmartBankTheme.textWhite),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Cliente SmartBank Verificado',
                      style: TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Contenedor de Información del Usuario
              const Text('INFORMACIÓN DE LA CUENTA', style: TextStyle(color: SmartBankTheme.textGray, fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: SmartBankTheme.cardBlue, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    _buildInfoRow(Icons.account_balance, 'Número de Cuenta', user.accountNumber),
                    const Divider(color: SmartBankTheme.darkBlueBg, height: 24),
                    _buildInfoRow(Icons.monetization_on, 'Saldo Disponible', '\$${user.balance.toStringAsFixed(2)}'),
                    const Divider(color: SmartBankTheme.darkBlueBg, height: 24),
                    _buildInfoRow(Icons.email, 'Correo Electrónico', user.email),
                    const Divider(color: SmartBankTheme.darkBlueBg, height: 24),
                    _buildInfoRow(Icons.phone, 'Teléfono Celular', user.phone),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Generador de Código QR Único Obligatorio (Requisito 4)
              const Text('TU CÓDIGO QR PARA TRANSFERENCIAS', style: TextStyle(color: SmartBankTheme.textGray, fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'Muestra este código para recibir dinero al instante',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 20),
                    // Widget encargado de generar la imagen QR basado en los datos del usuario
                    QrImageView(
                      data: qrData,
                      version: QrVersions.auto,
                      size: 200.0,
                      backgroundColor: Colors.white,
                      eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.black),
                      dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Colors.black),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Cuenta destino: ${user.accountNumber}',
                      style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: SmartBankTheme.amberGold, size: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: SmartBankTheme.textGray, fontSize: 11)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(color: SmartBankTheme.textWhite, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
        )
      ],
    );
  }
}