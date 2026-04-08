import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'user_management_screen.dart';
import 'product_management_screen.dart';
import 'daily_stock_screen.dart';
import 'real_time_control_screen.dart';
import 'master_panaderos_report_screen.dart';
import 'master_pedidos_screen.dart';
import 'master_cuadres_diarios_screen.dart';

class MasterScreen extends StatelessWidget {
  MasterScreen({super.key});

  final AuthService _auth = AuthService();

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que quieres salir?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _auth.signOut();
            },
            child: const Text('SALIR', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('San Cristóbal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () => _confirmSignOut(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hola, Master',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
            ),
            const SizedBox(height: 25),
            
            _buildSectionHeader('Supervisión'),
            const SizedBox(height: 15),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              children: [
                _buildMenuCard(
                  context,
                  title: 'Cuadres',
                  icon: Icons.account_balance_wallet_outlined,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => MasterCuadresDiariosScreen())),
                ),
                _buildMenuCard(
                  context,
                  title: 'Pedidos',
                  icon: Icons.shopping_basket_outlined,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => MasterPedidosScreen())),
                ),
                _buildMenuCard(
                  context,
                  title: 'Producción',
                  icon: Icons.outdoor_grill_outlined,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => MasterPanaderosReportScreen())),
                ),
                _buildMenuCard(
                  context,
                  title: 'Control',
                  icon: Icons.monitor_heart_outlined,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => RealTimeControlScreen())),
                ),
              ],
            ),

            const SizedBox(height: 35),
            _buildSectionHeader('Configuración'),
            const SizedBox(height: 15),
            
            _buildListTile(
              context,
              title: 'Gestión de Usuarios',
              icon: Icons.group_outlined,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => UserManagementScreen())),
            ),
            _buildListTile(
              context,
              title: 'Gestión de Productos',
              icon: Icons.bakery_dining_outlined,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProductManagementScreen())),
            ),
            _buildListTile(
              context,
              title: 'Asignación de Stock',
              icon: Icons.inventory_2_outlined,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DailyStockScreen())),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
    );
  }

  Widget _buildMenuCard(BuildContext context, {required String title, required IconData icon, required VoidCallback onTap}) {
    final theme = Theme.of(context);
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: theme.cardTheme.color, // Usar el color del tema de la tarjeta
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade900),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 35),
            const SizedBox(height: 12),
            Text(
              title, 
              style: TextStyle(
                fontWeight: FontWeight.bold, 
                fontSize: 14,
                color: theme.colorScheme.onSurface
              )
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListTile(BuildContext context, {required String title, required IconData icon, required VoidCallback onTap}) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(
          title, 
          style: TextStyle(fontWeight: FontWeight.w600, color: theme.colorScheme.onSurface)
        ),
        trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
