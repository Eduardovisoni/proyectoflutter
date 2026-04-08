import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/stock_service.dart';
import '../models/user_model.dart';
import 'vendedor_cuadre_detalle_screen.dart';

class VendedorCuadreScreen extends StatefulWidget {
  const VendedorCuadreScreen({super.key});

  @override
  State<VendedorCuadreScreen> createState() => _VendedorCuadreScreenState();
}

class _VendedorCuadreScreenState extends State<VendedorCuadreScreen> {
  final StockService _stockService = StockService();
  final List<Map<String, dynamic>> _gastos = [];
  final _gastoNombreController = TextEditingController();
  final _gastoMontoController = TextEditingController();

  @override
  void dispose() {
    _gastoNombreController.dispose();
    _gastoMontoController.dispose();
    super.dispose();
  }

  void _agregarGasto() {
    if (_gastoNombreController.text.isNotEmpty && _gastoMontoController.text.isNotEmpty) {
      setState(() {
        _gastos.add({
          'nombre': _gastoNombreController.text.trim(),
          'monto': double.tryParse(_gastoMontoController.text) ?? 0.0,
        });
        _gastoNombreController.clear();
        _gastoMontoController.clear();
      });
    }
  }

  void _mostrarDialogoGasto() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar Gasto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _gastoNombreController,
              decoration: const InputDecoration(labelText: 'Concepto (Ej: Gasolina)'),
            ),
            TextField(
              controller: _gastoMontoController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Monto (\$)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
          ElevatedButton(
            onPressed: () {
              _agregarGasto();
              Navigator.pop(context);
            },
            child: const Text('AGREGAR'),
          ),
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
        title: const Text('Cuadre de Caja'),
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<QuerySnapshot>(
              stream: _stockService.getVendedorStock(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final items = snapshot.data?.docs ?? [];

                if (items.isEmpty) {
                  return const Center(
                    child: Text('No tienes carga asignada hoy.', style: TextStyle(color: Colors.grey)),
                  );
                }

                double totalVentas = 0;
                bool todosCuadrados = true;

                for (var doc in items) {
                  final data = doc.data() as Map<String, dynamic>;
                  if (data['status'] != 'cuadrado') todosCuadrados = false;
                  
                  double precio = (data['price'] ?? 0.0).toDouble();
                  int vendidos = data['soldQuantity'] ?? 0;
                  totalVentas += (vendidos * precio);
                }

                double totalGastos = _gastos.fold(0, (acc, item) => acc + item['monto']);
                double efectivoFinal = totalVentas - totalGastos;
                bool saldoNegativo = efectivoFinal < 0;

                return Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          Text('1. Cuadre de Productos', 
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.colorScheme.onSurface)),
                          const SizedBox(height: 15),
                          ...items.map((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            final bool isSettled = data['status'] == 'cuadrado';
                            double unitPrice = (data['price'] ?? 0.0).toDouble();

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => VendedorCuadreDetalleScreen(docId: doc.id, data: data))),
                                leading: CircleAvatar(
                                  backgroundColor: isSettled ? Colors.green.withValues(alpha: 0.1) : theme.colorScheme.primary.withValues(alpha: 0.1),
                                  child: Icon(
                                    isSettled ? Icons.check_circle_outline : Icons.pending_outlined,
                                    color: isSettled ? Colors.green : theme.colorScheme.primary,
                                    size: 20,
                                  ),
                                ),
                                title: Text("${data['productName']} (\$${unitPrice.toStringAsFixed(2)})",
                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('Vendió: ${data['soldQuantity'] ?? 0} | Devuelto: ${data['returnedQuantity'] ?? 0}',
                                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                trailing: Text('\$${((data['soldQuantity'] ?? 0) * unitPrice).toStringAsFixed(2)}',
                                  style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                              ),
                            );
                          }),

                          const Divider(height: 40),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('2. Gastos del Día', 
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.colorScheme.onSurface)),
                              IconButton(
                                icon: Icon(Icons.add_circle_outline, color: theme.colorScheme.primary),
                                onPressed: _mostrarDialogoGasto,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ..._gastos.map((g) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: const Icon(Icons.money_off_outlined, color: Colors.redAccent),
                              title: Text(g['nombre']),
                              trailing: Text('-\$${g['monto'].toStringAsFixed(2)}',
                                style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                              onLongPress: () => setState(() => _gastos.remove(g)),
                            ),
                          )),
                          if (_gastos.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20.0),
                                child: Text('No hay gastos registrados.', 
                                  style: TextStyle(color: Colors.grey, fontSize: 12, fontStyle: FontStyle.italic)),
                              )
                            ),
                        ],
                      ),
                    ),

                    // Panel de Resumen y Envío
                    Container(
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 15,
                            offset: const Offset(0, -5)
                          )
                        ],
                      ),
                      child: SafeArea(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _resumenRow('Total Ventas:', totalVentas, theme.colorScheme.onSurface),
                            _resumenRow('Total Gastos:', totalGastos, Colors.redAccent),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Divider(),
                            ),
                            _resumenRow('EFECTIVO A ENTREGAR:', efectivoFinal, saldoNegativo ? Colors.redAccent : Colors.green, bold: true),
                            
                            if (saldoNegativo)
                              const Padding(
                                padding: EdgeInsets.only(top: 15),
                                child: Text('⚠️ No puedes enviar un cuadre con saldo negativo.', 
                                  style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                              ),

                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: (todosCuadrados && !saldoNegativo) ? theme.colorScheme.primary : Colors.grey.shade800,
                                ),
                                onPressed: (!todosCuadrados || saldoNegativo) ? null : () async {
                                  await _stockService.enviarCuadreFinal(
                                    userId: user.uid,
                                    userEmail: user.email,
                                    gastos: _gastos,
                                    totalVentas: totalVentas,
                                    totalGastos: totalGastos,
                                    efectivoEntregar: efectivoFinal,
                                  );
                                  if (!context.mounted) return;
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cuadre final enviado con éxito.')));
                                },
                                child: Text(
                                  !todosCuadrados 
                                    ? 'CUADRA TODOS LOS PRODUCTOS' 
                                    : (saldoNegativo ? 'SALDO INVÁLIDO' : 'ENVIAR CUADRE FINAL'),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _resumenRow(String label, double value, Color color, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal, 
            fontSize: bold ? 15 : 14,
            color: bold ? null : Colors.grey
          )),
          Text('\$${value.toStringAsFixed(2)}', 
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: bold ? 22 : 16, color: color)),
        ],
      ),
    );
  }
}
