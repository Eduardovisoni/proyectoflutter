import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/stock_service.dart';

class AssignVendedoresScreen extends StatefulWidget {
  final ProductModel product;

  const AssignVendedoresScreen({super.key, required this.product});

  @override
  State<AssignVendedoresScreen> createState() => _AssignVendedoresScreenState();
}

class _AssignVendedoresScreenState extends State<AssignVendedoresScreen> {
  final AuthService _auth = AuthService();
  final StockService _stockService = StockService();
  
  final Map<String, int> _assignments = {};
  int _reserveStock = 0; 

  int get _totalSum {
    int sumAssignments = _assignments.values.fold(0, (acc, val) => acc + val);
    return sumAssignments + _reserveStock;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Repartir ${widget.product.name}'),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _stockService.getProduccionReportadaDeProducto(widget.product.id),
        builder: (context, reportSnapshot) {
          int reportedQuantity = 0;
          if (reportSnapshot.hasData && reportSnapshot.data!.exists) {
            reportedQuantity = reportSnapshot.data!['quantity'] ?? 0;
          }

          int available = reportedQuantity - _totalSum;
          bool hasError = available < 0;

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                decoration: BoxDecoration(
                  color: hasError ? Colors.red.withValues(alpha: 0.1) : theme.colorScheme.primary.withValues(alpha: 0.1),
                  border: Border(bottom: BorderSide(color: theme.dividerColor)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total producido:', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                        Text('$reportedQuantity ${widget.product.unit}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(hasError ? 'Exceso detectado:' : 'Disponible ahora:', 
                          style: TextStyle(color: hasError ? Colors.redAccent : theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                        Text('$available', 
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: hasError ? Colors.redAccent : theme.colorScheme.primary)),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: StreamBuilder<List<UserModel>>(
                  stream: _auth.allUsers,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                    
                    List<UserModel> personal = snapshot.data!
                        .where((u) => u.role == 'vendedor' || u.role == 'vendedor_tienda')
                        .toList();

                    return ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: personal.length + 1,
                      separatorBuilder: (context, index) => const Divider(height: 30, color: Colors.transparent),
                      itemBuilder: (context, index) {
                        if (index == personal.length) {
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(backgroundColor: Colors.grey.shade900, child: const Icon(Icons.warehouse_outlined, color: Colors.grey)),
                            title: const Text('Reserva de Emergencia', style: TextStyle(fontWeight: FontWeight.bold)),
                            trailing: _buildInputField(
                              onChanged: (val) => setState(() => _reserveStock = val),
                            ),
                          );
                        }

                        final empleado = personal[index];
                        final String name = empleado.email.split('@')[0].toUpperCase();
                        
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                            child: Icon(
                              empleado.role == 'vendedor' ? Icons.local_shipping_outlined : Icons.store_outlined,
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                          ),
                          title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          subtitle: Text(empleado.role == 'vendedor' ? 'Ruta' : 'Tienda', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          trailing: _buildInputField(
                            onChanged: (val) => setState(() => _assignments[empleado.uid] = val),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.all(25.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (hasError || _totalSum == 0) ? null : () async {
                      await _stockService.assignStockToVendedores(
                        productId: widget.product.id,
                        productName: widget.product.name,
                        price: widget.product.price,
                        assignments: _assignments,
                        totalSumToAssign: _totalSum,
                        unit: widget.product.unit,
                      );
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Reparto enviado correctamente')),
                      );
                    },
                    child: const Text('ENVIAR REPARTO'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInputField({required Function(int) onChanged}) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 80,
      child: TextField(
        keyboardType: TextInputType.number,
        textAlign: TextAlign.right,
        style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
        decoration: const InputDecoration(
          hintText: '0',
          contentPadding: EdgeInsets.symmetric(horizontal: 10),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
        onChanged: (val) => onChanged(int.tryParse(val) ?? 0),
      ),
    );
  }
}
