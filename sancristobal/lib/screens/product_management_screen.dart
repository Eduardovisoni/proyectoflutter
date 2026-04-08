import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../models/product_model.dart';
import '../widgets/empty_state.dart';

class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({super.key});

  @override
  State<ProductManagementScreen> createState() => _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  final ProductService _productService = ProductService();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _piecesController = TextEditingController();
  String _selectedUnit = 'unidades';
  String _selectedCategory = 'ambos';

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _piecesController.dispose();
    super.dispose();
  }

  void _showProductDialog({ProductModel? product}) {
    if (product != null) {
      _nameController.text = product.name;
      _priceController.text = product.price.toString();
      _piecesController.text = product.piecesPerTray.toString();
      _selectedUnit = product.unit;
      _selectedCategory = product.category;
    } else {
      _nameController.clear();
      _priceController.clear();
      _piecesController.text = '1';
      _selectedUnit = 'unidades';
      _selectedCategory = 'ambos';
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(product == null ? 'Añadir Nuevo Producto' : 'Editar Producto'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Nombre del Producto'),
                  ),
                  TextField(
                    controller: _priceController,
                    decoration: const InputDecoration(labelText: 'Precio de Venta'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    items: const [
                      DropdownMenuItem(value: 'ruta', child: Text('Solo para RUTA')),
                      DropdownMenuItem(value: 'tienda', child: Text('Solo para TIENDA')),
                      DropdownMenuItem(value: 'ambos', child: Text('Para AMBOS')),
                    ],
                    onChanged: (val) => setDialogState(() => _selectedCategory = val!),
                    decoration: const InputDecoration(labelText: '¿Destino del producto?'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedUnit,
                    items: const [
                      DropdownMenuItem(value: 'unidades', child: Text('Se cuenta por Unidades')),
                      DropdownMenuItem(value: 'latas', child: Text('Se cuenta por Latas')),
                    ],
                    onChanged: (val) {
                      setDialogState(() {
                        _selectedUnit = val!;
                        if (_selectedUnit == 'unidades') _piecesController.text = '1';
                      });
                    },
                    decoration: const InputDecoration(labelText: '¿Cómo se cuenta?'),
                  ),
                  if (_selectedUnit == 'latas')
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: TextField(
                        controller: _piecesController,
                        decoration: const InputDecoration(
                          labelText: 'Piezas por cada Lata',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (_nameController.text.isNotEmpty && _priceController.text.isNotEmpty) {
                    double? price = double.tryParse(_priceController.text);
                    int pieces = int.tryParse(_piecesController.text) ?? 1;
                    
                    if (price != null) {
                      if (product == null) {
                        await _productService.addProduct(
                          _nameController.text.trim(),
                          price,
                          _selectedUnit,
                          pieces,
                          _selectedCategory
                        );
                      } else {
                        await _productService.updateProduct(
                          product.id,
                          _nameController.text.trim(),
                          price,
                          _selectedUnit,
                          pieces,
                          _selectedCategory
                        );
                      }
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(product == null ? 'Producto añadido' : 'Producto actualizado')),
                      );
                    }
                  }
                },
                child: Text(product == null ? 'Añadir' : 'Guardar'),
              ),
            ],
          );
        }
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Productos'),
      ),
      body: StreamBuilder<List<ProductModel>>(
        stream: _productService.products,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final products = snapshot.data!;

          if (products.isEmpty) {
            return const EmptyState(
              icon: Icons.shopping_basket_outlined,
              title: 'Catálogo vacío',
              message: 'No hay productos registrados. Pulsa el botón "+" para añadir tu primer pan.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 10),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                    child: Icon(
                      product.unit == 'latas' ? Icons.grid_on_outlined : Icons.bakery_dining_outlined, 
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    'Precio: \$${product.price} | Destino: ${product.category.toUpperCase()}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: () => _showProductDialog(product: product),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                        onPressed: () {
                          _confirmDelete(product);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProductDialog(),
        backgroundColor: theme.colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _confirmDelete(ProductModel product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Producto'),
        content: Text('¿Estás seguro de que quieres eliminar "${product.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('No')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await _productService.deleteProduct(product.id);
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
