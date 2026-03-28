import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_model.dart';
import 'dart:async';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Dominio predeterminado de la empresa
  final String _domain = "@sc.com";

  Stream<UserModel?> get userStream {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      try {
        final doc = await _db.collection('users').doc(firebaseUser.uid).get();
        if (doc.exists && doc.data() != null) {
          return UserModel.fromMap(doc.data()!, firebaseUser.uid);
        }
      } catch (e) {
        print("Error en userStream: $e");
      }
      return null;
    });
  }

  Future<UserCredential?> signIn(String userInput, String password) async {
    try {
      // Si el usuario no escribió un correo completo, le añadimos el dominio
      String email = userInput.trim();
      if (!email.contains('@')) {
        email = "$email$_domain";
      }

      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password.trim()
      );
      
      final userDoc = await _db.collection('users').doc(credential.user!.uid).get();
      if (!userDoc.exists) {
        await _auth.signOut();
        throw Exception("Cuenta sin perfil configurado.");
      }
      return credential;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-email') {
        throw Exception("Usuario no reconocido.");
      }
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw Exception("Contraseña incorrecta.");
      }
      throw Exception("Error: ${e.message}");
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Stream<List<UserModel>> get allUsers => _db.collection('users').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) => UserModel.fromMap(doc.data(), doc.id)).toList();
  });

  Future<String?> registerNewEmployee(String username, String password, String role) async {
    FirebaseApp secondaryApp = await Firebase.initializeApp(
      name: 'SecondaryApp',
      options: Firebase.app().options,
    );
    try {
      // Al registrar, también aseguramos que sea con el dominio
      String email = username.trim();
      if (!email.contains('@')) {
        email = "$email$_domain";
      }

      UserCredential result = await FirebaseAuth.instanceFor(app: secondaryApp)
          .createUserWithEmailAndPassword(email: email, password: password);

      if (result.user != null) {
        await _db.collection('users').doc(result.user!.uid).set({
          'email': email,
          'role': role,
        });
      }
      await secondaryApp.delete();
      return null;
    } catch (e) {
      await secondaryApp.delete();
      return e.toString();
    }
  }

  Future<void> deleteUser(String uid) async => await _db.collection('users').doc(uid).delete();
}
