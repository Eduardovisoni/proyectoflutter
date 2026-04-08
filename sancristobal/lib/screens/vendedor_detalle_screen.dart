import 'package:flutter/material.dart';
import '../services/stock_service.dart';

class VendedorDetalleScreen extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> data;

  const VendedorDetalleScreen({super.key, required this.docId, required this.data});

  @override
  State<VendedorDetalleScreen> createState() => _VendedorDetalleScreenState();
}

class _VendedorDetalleScreenState extends State<VendedorDetalleScreen> {
  final StockService _stockService = StockService();
  bool _isPacked = false;
  final _notaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _isPacked = widget.data['status'] == 'empacado';
    _notaController.text = widget.data['nota'] ?? '';
  }

  @override
  void dispose() {
    _notaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmar Producto'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.data['productName'],
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                'Cantidad a llevar: ${widget.data['quantity']} ${widget.data['unit'] ?? "unidades"}',
                style: const TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(height: 35),
              const Divider(),
              const SizedBox(height: 15),
              Container(
                decoration: BoxDecoration(
                  color: theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.shade900),
                ),
                child: CheckboxListTile(
                  title: const Text(
                    "¿Mercancía empacada y correcta?", 
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)
                  ),
                  value: _isPacked,
                  onChanged: (val) {
                    setState(() {
                      _isPacked = val!;
                    });
                  },
                  activeColor: theme.colorScheme.primary,
                  checkColor: Colors.white,
                  controlAffinity: ListTileControlAffinity.leading,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
              const SizedBox(height: 25),
              Text(
                'Observaciones',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _notaController,
                maxLines: 3,
                style: TextStyle(color: theme.colorScheme.onSurface),
                decoration: const InputDecoration(
                  hintText: 'Ej: Faltaron 2 piezas, pan muy caliente, etc.',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    await _stockService.confirmarEmpaque(
                      widget.docId,
                      _isPacked,
                      _notaController.text.trim()
                    );
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Confirmación guardada')),
                    );
                  },
                  child: const Text('CONFIRMAR Y VOLVER'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
