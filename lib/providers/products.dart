
import 'package:flutter/foundation.dart';

import '../models/product.dart';

class Products extends ChangeNotifier {
  // Imágenes de los automóviles de ejemplo.
  static const String redCarImage =
      'https://images.unsplash.com/photo-1494976388531-d1058494cdd8?w=1200';

  static const String blackCarImage =
      'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?w=1200';

  // Lista compartida de automóviles.
  final List<Product> _items = [
    Product(
      id: 'a1',
      title: 'Sentra 2005',
      description: 'Automóvil en buenas condiciones.',
      km: 160000,
      price: '\$98,000',
      imageUrl01: redCarImage,
      imageUrl02: redCarImage,
      imageUrl03: redCarImage,
      phone: '',
      whatsapp: '',
    ),
    Product(
      id: 'a2',
      title: 'Altima 2011',
      description: 'Automóvil usado en buenas condiciones.',
      km: 270000,
      price: '\$120,000',
      imageUrl01: blackCarImage,
      imageUrl02: blackCarImage,
      imageUrl03: blackCarImage,
      phone: '',
      whatsapp: '',
    ),
  ];

  // Obtener todos los automóviles.
  List<Product> get items {
    return List.unmodifiable(_items);
  }

  // Obtener solamente los favoritos.
  List<Product> get favoriteItems {
    return List.unmodifiable(
      _items.where((product) => product.isFavorite),
    );
  }

  // Buscar un automóvil por su identificador.
  Product? findById(String id) {
    for (final product in _items) {
      if (product.id == id) {
        return product;
      }
    }

    return null;
  }

  // Agregar o quitar un automóvil de favoritos.
  void toggleFavorite(String id) {
    final product = findById(id);

    if (product == null) {
      return;
    }

    product.isFavorite = !product.isFavorite;
    notifyListeners();
  }

  // Agregar un nuevo automóvil.
  void addProduct(Product product) {
    if (_items.any((item) => item.id == product.id)) {
      throw ArgumentError(
        'Ya existe un automóvil con el ID ${product.id}',
      );
    }

    _items.add(product);
    notifyListeners();
  }

  // Actualizar un automóvil existente.
  void updateProduct(String id, Product updatedProduct) {
    final index = _items.indexWhere(
      (product) => product.id == id,
    );

    if (index == -1) {
      return;
    }

    // Conservamos su estado de favorito.
    updatedProduct.isFavorite = _items[index].isFavorite;

    _items[index] = updatedProduct;
    notifyListeners();
  }

  // Eliminar un automóvil.
  void deleteProduct(String id) {
    final originalLength = _items.length;

    _items.removeWhere(
      (product) => product.id == id,
    );

    if (_items.length != originalLength) {
      notifyListeners();
    }
  }
}
