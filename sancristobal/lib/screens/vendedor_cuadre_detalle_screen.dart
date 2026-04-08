import 'package:flutter/material.dart';
import '../services/stock_service.dart';

class VendedorCuadreDetalleScreen extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> data;

  const VendedorCuadreDetalleScreen({super.key, required this.docId, required this.data});

  @override
  State<VendedorCuadreDetalleScreen> createState() => _VendedorCuadreDetalleScreenState();
}

class _VendedorCuadreDetalleScreenState extends State<VendedorCuadreDetalleScreen> {
  final StockService _stockService = StockService();
  final _soldController = TextEditingController();
  final _returnedController = TextEditingController();
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _soldController.text = (widget.data['soldQuantity'] ?? '').toString();
    _returnedController.text = (widget.data['returnedQuantity'] ?? '').toString();
  }

  @override
  void dispose() {
    _soldController.dispose();
    _returnedController.dispose();
    super.dispose();
  }

  void _validarYGuardar() async {
    final int asignado = widget.data['quantity'] ?? 0;
    final int vendida = int.tryParse(_soldController.text) ?? 0;
    final int devuelta = int.tryParse(_returnedController.text) ?? 0;
    final int totalReportado = vendida + devuelta;

    setState(() {
      _errorMessage = '';
    });

    if (totalReportado > asignado) {
      setState(() {
        _errorMessage = '⚠️ ERROR: El total reportado ($totalReportado) supera la cantidad asignada ($asignado). Por favor, revisa tus números.';
      });
      return;
    }

    if (totalReportado < asignado) {
      int faltante = asignado - totalReportado;
      setState(() {
        _errorMessage = '⚠️ AVISO: Te faltan reportar $faltante unidades para cuadrar con lo asignado ($asignado).';
      });
      return;
    }

    try {
      await _stockService.registrarCuadre(
        docId: widget.docId,
        sold: vendida,
        returned: devuelta,
      );
      if (!mounted) return;
      // ignore: use_build_context_synchronously
      Navigator.pop(context);
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cuadre de producto guardado con éxito.')),
      );
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al guardar: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final int asignado = widget.data['quantity'] ?? 0;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Cuadre'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.data['productName'],
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Cantidad Asignada:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    '$asignado ${widget.data['unit']}', 
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)
                  ),
                ],
              ),
            ),
            const SizedBox(height: 35),
            
            Text(
              'Ingresa las cantidades para cuadrar:', 
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _soldController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Cantidad Vendida',
                prefixIcon: Icon(Icons.attach_money),
              ),
            ),
            const SizedBox(height: 20),
            
            TextField(
              controller: _returnedController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Cantidad Devuelta (Físico)',
                prefixIcon: Icon(Icons.keyboard_return),
              ),
            ),

            if (_errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 25),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: _errorMessage.contains('ERROR') 
                        ? Colors.red.withValues(alpha: 0.1) 
                        : Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _errorMessage.contains('ERROR') ? Colors.red : Colors.orange,
                      width: 0.5
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _errorMessage.contains('ERROR') ? Icons.error_outline : Icons.warning_amber_rounded,
                        color: _errorMessage.contains('ERROR') ? Colors.red : Colors.orange,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _errorMessage,
                          style: TextStyle(
                            color: _errorMessage.contains('ERROR') ? Colors.red : Colors.orange,
                            fontWeight: FontWeight.bold,
                            fontSize: 13
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _validarYGuardar,
                child: const Text('GUARDAR CUADRE'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
