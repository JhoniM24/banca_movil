import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/bank_theme.dart';
import '../../../core/utils/validators.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _showForgotPasswordDialog() {
    final emailController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: SmartBankTheme.cardBlue,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Recuperar Contraseña',
            style: TextStyle(color: SmartBankTheme.textWhite, fontWeight: FontWeight.bold),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Introduce tu correo electrónico registrado y te enviaremos un enlace para restablecer tu contraseña.',
                  style: TextStyle(color: SmartBankTheme.textGray, fontSize: 13),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: emailController,
                  validator: BankValidators.validateEmail,
                  style: const TextStyle(color: SmartBankTheme.textWhite),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: SmartBankTheme.darkBlueBg,
                    hintText: 'your@email.com',
                    hintStyle: const TextStyle(color: SmartBankTheme.textGray),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: SmartBankTheme.textGray)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: SmartBankTheme.amberGold,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final email = emailController.text.trim();
                  try {
                    await Provider.of<AuthProvider>(context, listen: false).sendPasswordReset(email);
                    if (mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Se ha enviado el correo de recuperación exitosamente.'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error al enviar el correo: $e'),
                          backgroundColor: SmartBankTheme.errorRed,
                        ),
                      );
                    }
                  }
                }
              },
              child: const Text('Enviar', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                const Icon(Icons.account_balance, size: 64, color: SmartBankTheme.amberGold),
                const SizedBox(height: 16),
                const Text(
                  'Te damos la bienvenida',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: SmartBankTheme.textWhite),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Inicia sesión en tu cuenta de SmartBank EC para continuar',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: SmartBankTheme.textGray, fontSize: 14),
                ),
                const SizedBox(height: 24),
                
                // Alerta de credenciales inválidas del PDF
                if (authProvider.errorMessage != null)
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
                            authProvider.errorMessage!,
                            style: const TextStyle(color: SmartBankTheme.errorRed, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 20),
                const Text('CORREO ELECTRÓNICO', style: TextStyle(color: SmartBankTheme.textGray, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  validator: BankValidators.validateEmail,
                  style: const TextStyle(color: SmartBankTheme.textWhite),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: SmartBankTheme.cardBlue,
                    hintText: 'correo@ejemplo.com',
                    hintStyle: const TextStyle(color: SmartBankTheme.textGray),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    prefixIcon: const Icon(Icons.email_outlined, color: SmartBankTheme.textGray),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('CONTRASEÑA', style: TextStyle(color: SmartBankTheme.textGray, fontSize: 12, fontWeight: FontWeight.bold)),
                    GestureDetector(
                      onTap: _showForgotPasswordDialog,
                      child: const Text('¿Olvidaste tu contraseña?', style: TextStyle(color: SmartBankTheme.amberGold, fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  validator: (v) => BankValidators.validateRequired(v, 'La contraseña'),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: SmartBankTheme.cardBlue,
                    hintText: 'Introduce tu contraseña',
                    hintStyle: const TextStyle(color: SmartBankTheme.textGray),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    prefixIcon: const Icon(Icons.lock_outline, color: SmartBankTheme.textGray),
                  ),
                ),
                const SizedBox(height: 30),
                
                authProvider.isLoading
                    ? const Center(child: CircularProgressIndicator(color: SmartBankTheme.amberGold))
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SmartBankTheme.amberGold,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            bool success = await authProvider.login(_emailController.text, _passwordController.text);
                            if (success) {
                              // El listener de main.dart redirigirá automáticamente al Home
                            }
                          }
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Iniciar Sesión Seguro', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward, color: Colors.black),
                          ],
                        ),
                      ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("¿No tienes una cuenta? ", style: TextStyle(color: SmartBankTheme.textGray)),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/register');
                      },
                      child: const Text("Regístrate aquí", style: TextStyle(color: SmartBankTheme.amberGold, fontWeight: FontWeight.bold)),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}