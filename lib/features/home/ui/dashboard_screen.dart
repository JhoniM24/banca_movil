import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/bank_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../../transfer/ui/transfer_form_screen.dart';
import '../../profile/ui/profile_screen.dart';
import '../../transfer/ui/qr_scan_screen.dart';
import '../providers/home_provider.dart';
import 'widgets/activity_chart.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Empezar a escuchar las transacciones en tiempo real del usuario actual
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(
        context,
        listen: false,
      ).currentUser;
      if (user != null) {
        Provider.of<HomeProvider>(
          context,
          listen: false,
        ).listenToRecentActivity(user.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final homeProvider = Provider.of<HomeProvider>(context);
    final user = authProvider.currentUser;

    if (user == null)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final String formattedUpdate = DateFormat(
      'HH:mm:ss',
    ).format(homeProvider.lastUpdate);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header con Nombre del usuario y botón de salir
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hola, bienvenido',
                        style: TextStyle(
                          color: SmartBankTheme.textGray,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        user.fullName,
                        style: const TextStyle(
                          color: SmartBankTheme.textWhite,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.logout,
                      color: SmartBankTheme.errorRed,
                    ),
                    onPressed: () => authProvider.logout(),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Tarjeta de Saldo Disponible (Diseño de Tarjeta de Crédito Premium Metálica)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF0F1A36), // Azul profundo metálico
                      Color(0xFF1E2F5E), // Azul medio con brillo
                      Color(0xFF0D1426), // Sombra en la esquina
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                  border: Border.all(
                    color: SmartBankTheme.amberGold.withOpacity(0.2),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header de la Tarjeta con nombre del Banco y Chip
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: SmartBankTheme.amberGold.withOpacity(0.1),
                              ),
                              child: const Icon(
                                Icons.account_balance_outlined,
                                color: SmartBankTheme.amberGold,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'SmartBank EC',
                              style: TextStyle(
                                color: SmartBankTheme.textWhite,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ],
                        ),
                        // Chip de la tarjeta simulado con diseño dorado
                        Container(
                          width: 38,
                          height: 28,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFDEBB7), Color(0xFFF4B942)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: CustomPaint(
                            painter: CardChipPainter(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    // Saldo Disponible
                    const Text(
                      'SALDO TOTAL',
                      style: TextStyle(
                        color: SmartBankTheme.textGray,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '\$${user.balance.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: SmartBankTheme.textWhite,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Detalles de la cuenta e información al fondo
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'NÚMERO DE CUENTA',
                              style: TextStyle(
                                color: SmartBankTheme.textGray,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user.accountNumber,
                              style: const TextStyle(
                                color: SmartBankTheme.amberGold,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Act: $formattedUpdate',
                          style: const TextStyle(
                            color: SmartBankTheme.textGray,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Quick Actions (Navegación rápida)
              const Text(
                'ACCIONES RÁPIDAS',
                style: TextStyle(
                  color: SmartBankTheme.textGray,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildActionButton(Icons.send, "Transferir", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TransferFormScreen(),
                      ),
                    );
                  }),
                  _buildActionButton(
                    Icons.qr_code_scanner,
                    "Escanear QR",
                    () async {
                      final scannedAccount = await Navigator.push<String>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const QrScanScreen(),
                        ),
                      );
                      if (scannedAccount != null && context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TransferFormScreen(
                              initialAccount: scannedAccount,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  _buildActionButton(Icons.person, "Mi Perfil", () {
                    // Te lleva a la pestaña de perfil (Índice 2 del Wrapper) de forma limpia
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfileScreen(),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 28),

              // Sección Gráfica Puntos Extra
              const Text(
                'RESUMEN DE ACTIVIDAD',
                style: TextStyle(
                  color: SmartBankTheme.textGray,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const ActivityChart(),
              const SizedBox(height: 28),

              // Resumen Rápido de Movimientos Recientes
              const Text(
                'MOVIMIENTOS RECIENTES',
                style: TextStyle(
                  color: SmartBankTheme.textGray,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              homeProvider.recentTransactions.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'Aún no registras movimientos.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: SmartBankTheme.textGray),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: homeProvider.recentTransactions.length,
                      itemBuilder: (context, index) {
                        final tx = homeProvider.recentTransactions[index];
                        final bool isIncoming = tx['isIncoming'] ?? false;
                        return Card(
                          color: SmartBankTheme.cardBlue,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isIncoming
                                  ? Colors.green.withOpacity(0.2)
                                  : SmartBankTheme.amberGold.withOpacity(0.2),
                              child: Icon(
                                isIncoming
                                    ? Icons.arrow_downward
                                    : Icons.arrow_upward,
                                color: isIncoming
                                    ? Colors.green
                                    : SmartBankTheme.amberGold,
                              ),
                            ),
                            title: Text(
                              tx['type'] ?? 'Transferencia',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(tx['receiverAccount'] ?? ''),
                            trailing: Text(
                              "${isIncoming ? '+' : '-'}\$${(tx['amount'] as num).toStringAsFixed(2)}",
                              style: TextStyle(
                                color: isIncoming
                                    ? Colors.green
                                    : SmartBankTheme.errorRed,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SmartBankTheme.cardBlue,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: SmartBankTheme.amberGold, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: SmartBankTheme.textWhite,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class CardChipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.2)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Dibujar líneas del chip de tarjeta
    canvas.drawLine(Offset(size.width * 0.3, 0), Offset(size.width * 0.3, size.height), paint);
    canvas.drawLine(Offset(size.width * 0.7, 0), Offset(size.width * 0.7, size.height), paint);
    canvas.drawLine(Offset(0, size.height * 0.5), Offset(size.width, size.height * 0.5), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
