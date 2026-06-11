import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Escuchar cambios en la sesión de Firebase al iniciar la app
  AuthProvider() {
    _auth.authStateChanges().listen((User? user) async {
      if (user != null) {
        try {
          await fetchUserData(user.uid);
        } catch (_) {
          // Capturar y silenciar aquí para evitar excepciones no controladas en primer plano
        }
      } else {
        _currentUser = null;
        notifyListeners();
      }
    });
  }

  Future<void> fetchUserData(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        _currentUser = UserModel.fromMap(doc.data()!, uid);
        notifyListeners();
      } else {
        _currentUser = null;
        notifyListeners();
      }
    } catch (e) {
      _currentUser = null;
      _errorMessage = "Error de Firestore (Permisos/Conexión): $e";
      notifyListeners();
      rethrow; // Re-lanzar para que register/login sepan que falló Firestore
    }
  }

  // REQUERIMIENTO 1: Registro de Usuarios
  Future<bool> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _errorMessage = null;
    _setLoading(true);
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Generar la data inicial ($1000 saldo y cuenta única)
      final initialData = UserModel.generateInitialData(fullName, email, phone);
      await _db.collection('users').doc(credential.user!.uid).set(initialData);

      // Registrar la transacción inicial en el historial
      await _db.collection('transactions').add({
        'senderId': 'SYSTEM',
        'senderAccount': '0000000000',
        'receiverId': credential.user!.uid,
        'receiverAccount': initialData['accountNumber'],
        'amount': 1000.0,
        'type': 'Depósito Inicial',
        'timestamp': FieldValue.serverTimestamp(),
      });

      await fetchUserData(credential.user!.uid);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    } catch (e) {
      try {
        // Si falla la base de datos (por ejemplo, reglas de Firestore no aplicadas),
        // eliminamos el usuario de Auth para evitar estados inconsistentes al reintentar.
        await _auth.currentUser?.delete();
      } catch (_) {}
      _errorMessage =
          "Error al guardar en Base de Datos (por favor verifica tus reglas de Firestore en la consola de Firebase): $e";
      _setLoading(false);
      return false;
    }
  }

  // REQUERIMIENTO 2: Inicio de Sesión
  Future<bool> login(String email, String password) async {
    _errorMessage = null;
    _setLoading(true);
    try {
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await fetchUserData(credential.user!.uid);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = "Credenciales incorrectas. Verifique correo y clave.";
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = "Error inesperado: $e";
      _setLoading(false);
      return false;
    }
  }

  // REQUERIMIENTO 2: Recuperación de Contraseña
  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // REQUERIMIENTO 2: Cierre de sesión
  Future<void> logout() async {
    await _auth.signOut();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
