import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class User2Screen extends StatelessWidget {
  final AuthService _auth = AuthService();

  User2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Usuario 2'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () => _auth.signOut(),
          )
        ],
      ),
      body: Center(
        child: Text(
          'Bienvenido, Usuario 2.\nEstás en tu rama específica.',
          textAlign: TextAlign.center,
          style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 16),
        ),
      ),
    );
  }
}
