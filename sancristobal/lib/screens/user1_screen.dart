import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class User1Screen extends StatelessWidget {
  final AuthService _auth = AuthService();

  User1Screen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Usuario 1'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () => _auth.signOut(),
          )
        ],
      ),
      body: Center(
        child: Text(
          'Bienvenido, Usuario 1.\nEstás en tu rama específica.',
          textAlign: TextAlign.center,
          style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 16),
        ),
      ),
    );
  }
}
