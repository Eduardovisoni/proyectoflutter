import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/product_service.dart';
import '../services/stock_service.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../widgets/empty_state.dart';

class VendedorPedidoScreen extends StatefulWidget {
  const VendedorPedidoScreen({super.key});

  @override
  State<VendedorPedidoScreen> createState() => _VendedorPedidoScreenState();
}

class _VendedorPedidoScreenState extends State<VendedorPedidoScreen> {
  final ProductService _productService = ProductService();
  final StockService _stockService = StockService();
  final _quantityController = TextEditingController();
  final _notaController = TextEditingController();
  ProductModel? _selectedProduct;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showHorarioNotice());
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _notaController.dispose();
    super.dispose();
  }

  void _showHorarioNotice() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.access_time_outlined),
            SizedBox(width: 10),
            Text('Horarios de Pedidos'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Por favor, recuerda los horarios límite:', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 15),
            Text('• 7:30 AM: Límite para pedidos de medio día.'),
            Text('• 3:30 PM: Límite para pedidos del día siguiente.'),
          ],
        ),
        actions: [
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('ENTENDIDO')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserModel?>(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hacer Pedido'),
      ),
      body: StreamBuilder<List<ProductModel>>(
        stream: _productService.products,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar productos: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final products = snapshot.data ?? [];

          if (products.isEmpty) {
            return const EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'Catálogo vacío',
              message: 'No hay productos disponibles actualmente.',
            );
          }

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '1. Selecciona el pan:', 
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.colorScheme.onSurface)
                ),
                const SizedBox(height: 15),
                Expanded(
                  child: ListView.builder(
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      bool isSelected = _selectedProduct?.id == product.id;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        color: isSelected ? theme.colorScheme.primary.withValues(alpha: 0.1) : theme.cardTheme.color,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected ? theme.colorScheme.primary : Colors.grey.shade900,
                            width: 1
                          ),
                        ),
                        child: ListTile(
                          selected: isSelected,
                          leading: CircleAvatar(
                            backgroundColor: isSelected ? theme.colorScheme.primary : Colors.grey.shade900,
                            child: Icon(
                              Icons.bakery_dining_outlined, 
                              color: isSelected ? Colors.white : Colors.grey
                            ),
                          ),
                          title: Text(
                            product.name,
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface
                            ),
                          ),
                          subtitle: Text(
                            'Unidad: ${product.unit.toUpperCase()}',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          onTap: () => setState(() => _selectedProduct = product),
                        ),
                      );
                    },
                  ),
                ),
                if (_selectedProduct != null) ...[
                  const Divider(height: 40),
                  Text(
                    '2. Detalles del pedido:', 
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.colorScheme.onSurface)
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Cantidad (${_selectedProduct!.unit})',
                      prefixIcon: const Icon(Icons.add_shopping_cart_outlined),
                    ),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_quantityController.text.isNotEmpty && user != null) {
                          await _stockService.registrarPedido(
                            productId: _selectedProduct!.id,
                            productName: _selectedProduct!.name,
                            quantity: int.parse(_quantityController.text),
                            unit: _selectedProduct!.unit,
                            userEmail: user.email,
                            userId: user.uid,
                            nota: _notaController.text,
                          );
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Pedido enviado correctamente')),
                          );
                        }
                      },
                      child: const Text('ENVIAR PEDIDO'),
                    ),
                  ),
                ] else
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text(
                        'Toca un producto de la lista para continuar', 
                        style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)
                      ),
                    )
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
