import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../widgets/empty_state.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> with TickerProviderStateMixin {
  final AuthService _auth = AuthService();
  
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'panadero'; 
  String _viewRole = 'panadero';     

  late AnimationController _panaderoController;
  late AnimationController _rutaController;
  late AnimationController _tiendaController;

  @override
  void initState() {
    super.initState();
    _panaderoController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300), lowerBound: 1.0, upperBound: 1.1);
    _rutaController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300), lowerBound: 1.0, upperBound: 1.1);
    _tiendaController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300), lowerBound: 1.0, upperBound: 1.1);
  }

  @override
  void dispose() {
    _panaderoController.dispose();
    _rutaController.dispose();
    _tiendaController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _triggerPulse(String role) {
    AnimationController controller;
    if (role == 'panadero') { controller = _panaderoController; }
    else if (role == 'vendedor') { controller = _rutaController; }
    else { controller = _tiendaController; }

    controller.forward().then((_) => controller.reverse());
  }

  void _showAddEmployeeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Registrar Nuevo Usuario'),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de Usuario',
                      hintText: 'Ej: josue',
                    ),
                  ),
                  TextField(
                    controller: _passwordController,
                    decoration: const InputDecoration(labelText: 'Contraseña'),
                    obscureText: true,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedRole,
                    items: const [
                      DropdownMenuItem(value: 'panadero', child: Text('Panadero')),
                      DropdownMenuItem(value: 'vendedor', child: Text('Vendedor de Ruta')),
                      DropdownMenuItem(value: 'vendedor_tienda', child: Text('Vendedor de Tienda')),
                    ],
                    onChanged: (val) => setDialogState(() => _selectedRole = val!),
                    decoration: const InputDecoration(labelText: 'Rol de acceso'),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Nota: El sistema le asignará automáticamente el acceso corporativo.',
                    style: TextStyle(fontSize: 10, color: Colors.grey, fontStyle: FontStyle.italic),
                  )
                ],
              ),
            );
          }
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              String savedRole = _selectedRole;
              String? error = await _auth.registerNewEmployee(
                _usernameController.text.trim(),
                _passwordController.text.trim(),
                savedRole,
              );

              if (!context.mounted) return;
              if (error == null) {
                Navigator.pop(context);
                _usernameController.clear();
                _passwordController.clear();
                
                setState(() => _viewRole = savedRole);
                _triggerPulse(savedRole);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Usuario "$_viewRole" registrado con éxito')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $error')),
                );
              }
            },
            child: const Text('Registrar'),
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
        title: const Text('Organización de Personal'),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildCategoryItem('panadero', Icons.bakery_dining_outlined, 'Panaderos', theme.colorScheme.primary, _panaderoController),
                _buildCategoryItem('vendedor', Icons.local_shipping_outlined, 'Ruta', theme.colorScheme.primary, _rutaController),
                _buildCategoryItem('vendedor_tienda', Icons.storefront_outlined, 'Tienda', theme.colorScheme.primary, _tiendaController),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: _auth.allUsers,
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final filteredUsers = snapshot.data!
                    .where((u) => u.role == _viewRole)
                    .toList();

                if (filteredUsers.isEmpty) {
                  return EmptyState(
                    icon: _getRoleIcon(_viewRole),
                    title: 'Sección vacía',
                    message: 'No hay personal registrado en ${_formatRoleTitle(_viewRole)}.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemCount: filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = filteredUsers[index];
                    String displayName = user.email.split('@')[0];
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                          child: Text(
                            displayName[0].toUpperCase(), 
                            style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)
                          ),
                        ),
                        title: Text(displayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(user.email, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        trailing: IconButton(
                          icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
                          onPressed: () => _confirmDelete(user, displayName),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddEmployeeDialog,
        backgroundColor: theme.colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildCategoryItem(String role, IconData icon, String label, Color color, AnimationController controller) {
    bool isSelected = _viewRole == role;

    return ScaleTransition(
      scale: controller,
      child: GestureDetector(
        onTap: () => setState(() => _viewRole = role),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: isSelected ? color : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: isSelected ? color : Colors.grey.shade800, width: 2),
                boxShadow: isSelected ? [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 10)] : [],
              ),
              child: Icon(icon, color: isSelected ? Colors.white : Colors.grey, size: 35),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? color : Colors.grey,
                fontSize: 12,
              ),
            )
          ],
        ),
      ),
    );
  }

  String _formatRoleTitle(String role) {
    if (role == 'vendedor') return 'Vendedores de Ruta';
    if (role == 'vendedor_tienda') return 'Personal de Tienda';
    return 'Panaderos';
  }

  IconData _getRoleIcon(String role) {
    if (role == 'vendedor') return Icons.local_shipping_outlined;
    if (role == 'vendedor_tienda') return Icons.storefront_outlined;
    return Icons.bakery_dining_outlined;
  }

  void _confirmDelete(UserModel user, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Usuario'),
        content: Text('¿Borrar el acceso de "$name"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('No')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await _auth.deleteUser(user.uid);
              if (!context.mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Sí, eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
