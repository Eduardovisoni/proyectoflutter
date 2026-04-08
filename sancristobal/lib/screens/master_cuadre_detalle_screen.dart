import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../services/stock_service.dart';

class MasterCuadreDetalleScreen extends StatelessWidget {
  final UserModel user;
  final Map<String, dynamic>? cuadreData;
  final StockService _stockService = StockService();

  MasterCuadreDetalleScreen({super.key, required this.user, this.cuadreData});

  @override
  Widget build(BuildContext context) {
    final String displayName = user.email.split('@')[0].toUpperCase();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Auditoría: $displayName'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(cuadreData != null, theme),
            const SizedBox(height: 30),

            const Text('DESGLOSE DE VENTAS', 
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 15),
            _buildVentasList(theme),

            const SizedBox(height: 35),

            const Text('GASTOS REPORTADOS', 
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 15),
            _buildGastosList(theme),

            const SizedBox(height: 40),

            if (cuadreData != null) _buildBalanceFinal(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool enviado, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: enviado ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: enviado ? Colors.green.withValues(alpha: 0.3) : Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            enviado ? Icons.check_circle_outline : Icons.pending_outlined, 
            color: enviado ? Colors.green : Colors.orange, 
            size: 40
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  enviado ? 'CUADRE RECIBIDO' : 'CUADRE PENDIENTE',
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    fontSize: 18, 
                    color: enviado ? Colors.green : Colors.orange
                  ),
                ),
                Text(
                  enviado ? 'El vendedor ya envió su reporte final.' : 'Esperando a que el vendedor cierre su caja.',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVentasList(ThemeData theme) {
    return StreamBuilder<QuerySnapshot>(
      stream: _stockService.getVendedorStock(user.uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final items = snapshot.data!.docs;

        if (items.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: Text('No hubo carga asignada hoy.', style: TextStyle(color: Colors.grey))),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade900),
          ),
          child: Column(
            children: items.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              int vendidos = data['soldQuantity'] ?? 0;
              double precio = (data['price'] ?? 0.0).toDouble();
              double subtotal = vendidos * precio;

              return ListTile(
                title: Text(data['productName'], style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                  'Vendió: $vendidos | Regresó: ${data['returnedQuantity'] ?? 0}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                trailing: Text(
                  '\$${subtotal.toStringAsFixed(2)}', 
                  style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildGastosList(ThemeData theme) {
    final List gastos = cuadreData?['gastos'] ?? [];

    if (gastos.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(30),
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade900),
        ),
        child: const Text('No se reportaron gastos.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade900),
      ),
      child: Column(
        children: gastos.map((g) {
          return ListTile(
            leading: const Icon(Icons.money_off_outlined, color: Colors.redAccent, size: 20),
            title: Text(g['nombre']),
            trailing: Text(
              '-\$${g['monto'].toStringAsFixed(2)}', 
              style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBalanceFinal(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary, 
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5)
          )
        ]
      ),
      child: Column(
        children: [
          _balanceRow('Ventas Totales:', cuadreData!['totalVentas']),
          _balanceRow('Gastos Totales:', -cuadreData!['totalGastos']),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: Colors.white24),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('EFECTIVO A RECIBIR:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              Text(
                '\$${cuadreData!['efectivoEntregar'].toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 26),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _balanceRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          Text(
            '\$${value.toStringAsFixed(2)}', 
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)
          ),
        ],
      ),
    );
  }
}
