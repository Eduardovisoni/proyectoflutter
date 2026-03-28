import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'models/user_model.dart';
import 'screens/login_screen.dart';
import 'screens/master_screen.dart';
import 'screens/panaderos_screen.dart';
import 'screens/vendedores_screen.dart';
import 'screens/tienda_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color nubankPurple = Color(0xFF8A05BE);
    const Color darkBackground = Color(0xFF000000);
    const Color darkSurface = Color(0xFF121212);

    return StreamProvider<UserModel?>(
      create: (_) => AuthService().userStream,
      initialData: null,
      catchError: (_, error) => null,
      child: MaterialApp(
        title: 'San Cristobal App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: ColorScheme.dark(
            primary: nubankPurple,
            surface: darkSurface,
            onSurface: Colors.white,
            secondary: nubankPurple,
          ),
          scaffoldBackgroundColor: darkBackground,
          appBarTheme: const AppBarTheme(
            backgroundColor: darkBackground,
            foregroundColor: Colors.white,
            elevation: 0,
            titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          cardTheme: CardThemeData(
            color: darkSurface,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.grey.shade900),
            ),
          ),
          listTileTheme: const ListTileThemeData(
            textColor: Colors.white,
            iconColor: nubankPurple,
          ),
          textTheme: const TextTheme(
            bodyLarge: TextStyle(color: Colors.white),
            bodyMedium: TextStyle(color: Colors.white),
            titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        home: const Wrapper(),
      ),
    );
  }
}

class Wrapper extends StatelessWidget {
  const Wrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserModel?>(context);
    if (user == null) return LoginScreen();

    switch (user.role) {
      case 'master': return MasterScreen();
      case 'panadero': return PanaderosScreen();
      case 'vendedor': return VendedoresScreen();
      case 'vendedor_tienda': return TiendaScreen();
      default: return const Scaffold(body: Center(child: Text("Rol no autorizado")));
    }
  }
}
