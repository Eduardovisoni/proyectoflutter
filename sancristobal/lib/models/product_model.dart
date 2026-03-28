class ProductModel {
  final String id;
  final String name;
  final double price;
  final String unit; // 'unidades' o 'latas'
  final int piecesPerTray; // Cuántas piezas caben en una lata
  final String category; // 'ruta', 'tienda', 'ambos'

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.unit,
    required this.piecesPerTray,
    required this.category,
  });

  factory ProductModel.fromMap(Map<String, dynamic> data, String id) {
    return ProductModel(
      id: id,
      name: data['name'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      unit: data['unit'] ?? 'unidades',
      piecesPerTray: data['piecesPerTray'] ?? 0,
      category: data['category'] ?? 'ambos',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'unit': unit,
      'piecesPerTray': piecesPerTray,
      'category': category,
    };
  }
}
