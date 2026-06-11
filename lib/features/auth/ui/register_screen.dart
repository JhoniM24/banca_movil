import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/bank_theme.dart';
import '../../../core/utils/validators.dart';
import '../providers/auth_provider.dart';
import '../../home/ui/navigation_wrapper.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Crear Cuenta', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Únete a SmartBank EC y comienza tu experiencia bancaria segura', style: TextStyle(color: SmartBankTheme.textGray)),
                const SizedBox(height: 24),

                if (authProvider.errorMessage != null) ...[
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
                ],

                const Text('NOMBRES', style: TextStyle(color: SmartBankTheme.textGray, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _firstNameController,
                  validator: (v) => BankValidators.validateRequired(v, 'Los nombres'),
                  style: const TextStyle(color: SmartBankTheme.textWhite),
                  decoration: InputDecoration(
                    filled: true, fillColor: SmartBankTheme.cardBlue,
                    hintText: 'Introduce tus nombres',
                    hintStyle: const TextStyle(color: SmartBankTheme.textGray),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 16),

                const Text('APELLIDOS', style: TextStyle(color: SmartBankTheme.textGray, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _lastNameController,
                  validator: (v) => BankValidators.validateRequired(v, 'Los apellidos'),
                  style: const TextStyle(color: SmartBankTheme.textWhite),
                  decoration: InputDecoration(
                    filled: true, fillColor: SmartBankTheme.cardBlue,
                    hintText: 'Introduce tus apellidos',
                    hintStyle: const TextStyle(color: SmartBankTheme.textGray),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 16),
                
                const Text('CORREO ELECTRÓNICO', style: TextStyle(color: SmartBankTheme.textGray, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  validator: BankValidators.validateEmail,
                  style: const TextStyle(color: SmartBankTheme.textWhite),
                  decoration: InputDecoration(
                    filled: true, fillColor: SmartBankTheme.cardBlue,
                    hintText: 'correo@ejemplo.com',
                    hintStyle: const TextStyle(color: SmartBankTheme.textGray),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 16),
                
                const Text('NÚMERO DE TELÉFONO', style: TextStyle(color: SmartBankTheme.textGray, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _phoneController,
                  validator: (v) => BankValidators.validateRequired(v, 'El teléfono'),
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(color: SmartBankTheme.textWhite),
                  decoration: InputDecoration(
                    filled: true, fillColor: SmartBankTheme.cardBlue,
                    hintText: '+593 999 000 000',
                    hintStyle: const TextStyle(color: SmartBankTheme.textGray),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 16),
                
                const Text('CONTRASEÑA', style: TextStyle(color: SmartBankTheme.textGray, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  validator: BankValidators.validatePassword,
                  style: const TextStyle(color: SmartBankTheme.textWhite),
                  decoration: InputDecoration(
                    filled: true, fillColor: SmartBankTheme.cardBlue,
                    hintText: 'Crea una contraseña segura',
                    hintStyle: const TextStyle(color: SmartBankTheme.textGray),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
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
                            bool success = await authProvider.register(
                              fullName: "${_firstNameController.text.trim()} ${_lastNameController.text.trim()}",
                              email: _emailController.text.trim(),
                              phone: _phoneController.text.trim(),
                              password: _passwordController.text,
                            );
                            if (success) {
                              if (mounted) {
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(builder: (context) => const NavigationWrapper()),
                                  (route) => false,
                                );
                              }
                            }
                          }
                        },
                        child: const Text('Registrarse', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                      ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}