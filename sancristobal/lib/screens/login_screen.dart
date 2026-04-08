import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _auth = AuthService();
  final _formKey = GlobalKey<FormState>();
  String username = '';
  String password = '';
  String error = '';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor, // Usa el negro del tema
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 50),
              Icon(Icons.bakery_dining, size: 50, color: theme.colorScheme.primary),
              const SizedBox(height: 30),
              
              Text(
                'Hola,\ninicia sesión',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 40),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      style: TextStyle(color: theme.colorScheme.onSurface),
                      decoration: const InputDecoration(
                        labelText: 'Nombre de usuario',
                        hintText: 'Ej: josue',
                      ),
                      onChanged: (val) => setState(() => username = val),
                      validator: (val) => val!.isEmpty ? 'Ingresa tu usuario' : null,
                    ),
                    const SizedBox(height: 25),
                    TextFormField(
                      style: TextStyle(color: theme.colorScheme.onSurface),
                      decoration: const InputDecoration(
                        labelText: 'Contraseña',
                      ),
                      obscureText: true,
                      onChanged: (val) => setState(() => password = val),
                      validator: (val) => val!.length < 6 ? 'Mínimo 6 caracteres' : null,
                    ),
                  ],
                ),
              ),

              if (error.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text(
                    error, 
                    style: const TextStyle(color: Colors.red, fontSize: 13, fontWeight: FontWeight.w500)
                  ),
                ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : () async {
                    if (_formKey.currentState!.validate()) {
                      setState(() {
                        _isLoading = true;
                        error = '';
                      });
                      try {
                        await _auth.signIn(username, password);
                      } catch (e) {
                        setState(() {
                          error = e.toString().replaceFirst('Exception: ', '');
                          _isLoading = false;
                        });
                      }
                    }
                  },
                  child: _isLoading 
                    ? const SizedBox(
                        height: 20, 
                        width: 20, 
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                      )
                    : const Text('CONTINUAR'),
                ),
              ),
              const SizedBox(height: 20),
              
              Center(
                child: TextButton(
                  onPressed: () {}, 
                  child: Text(
                    '¿Olvidaste tus datos?',
                    style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
