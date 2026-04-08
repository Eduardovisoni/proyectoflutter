import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/product_service.dart';
import '../services/stock_service.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../widgets/empty_state.dart';

class PanaderoReporteScreen extends StatefulWidget {
  const PanaderoReporteScreen({super.key});

  @override
  State<PanaderoReporteScreen> createState() => _PanaderoReporteScreenState();
}

class _PanaderoReporteScreenState extends State<PanaderoReporteScreen> {
  final ProductService _productService = ProductService();
  final StockService _stockService = StockService();
  final _quantityController = TextEditingController();
  ProductModel? _selectedProduct;

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserModel?>(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportar Producción'),
      ),
      body: StreamBuilder<List<ProductModel>>(
        stream: _productService.products,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'Catálogo sin productos',
              message: 'El Master debe crear productos primero en la sección de Gestión de Productos.',
            );
          }

          final products = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '1. Selecciona el tipo de pan:', 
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
                            )
                          ),
                          subtitle: Text(
                            'Se mide en: ${product.unit.toUpperCase()}',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          onTap: () => setState(() => _selectedProduct = product),
                        ),
                      );
                    },
                  ),
                ),
                const Divider(height: 40),
                if (_selectedProduct != null) ...[
                  Text(
                    '2. ¿Cuánto se horneó?', 
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.colorScheme.onSurface)
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: theme.colorScheme.onSurface),
                    decoration: InputDecoration(
                      labelText: 'Cantidad en ${_selectedProduct!.unit}',
                      hintText: 'Ej: 100',
                      prefixIcon: const Icon(Icons.add_task),
                    ),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_quantityController.text.isNotEmpty) {
                          await _stockService.reportarProduccionManual(
                            productId: _selectedProduct!.id,
                            productName: _selectedProduct!.name,
                            quantity: int.parse(_quantityController.text),
                            unit: _selectedProduct!.unit,
                            panaderoEmail: user?.email ?? 'Empleado',
                          );
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Producción enviada correctamente.')),
                          );
                        }
                      },
                      child: const Text('ENVIAR REPORTE AL MASTER'),
                    ),
                  ),
                ] else
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text(
                        'Toca un producto de la lista de arriba', 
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
