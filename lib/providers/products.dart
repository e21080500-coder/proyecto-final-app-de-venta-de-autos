import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

import '../models/product.dart';

class Products extends ChangeNotifier {
  // Dirección de Firebase Realtime Database.
  // Si tu consola muestra otra URL, utiliza la dirección exacta.
  static const String databaseUrl =
      'https://carslot-3eb64-default-rtdb.firebaseio.com/';

  static const String redCarImage =
      'https://images.unsplash.com/photo-1494976388531-d1058494cdd8?w=1200';

  static const String blackCarImage =
      'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?w=1200';

  // Automóviles iniciales de ejemplo.
  final List<Product> _items = [
    Product(
      id: 'a1',
      title: 'Sentra 2005',
      description: 'Automóvil en buenas condiciones.',
      km: 160000,
      price: r'$98,000',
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
      price: r'$120,000',
      imageUrl01: blackCarImage,
      imageUrl02: blackCarImage,
      imageUrl03: blackCarImage,
      phone: '',
      whatsapp: '',
    ),
  ];

  bool isLoading = false;
  String? lastError;

  // Referencia a la colección de automóviles en Firebase.
  DatabaseReference get _productsRef => FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: databaseUrl,
  ).ref('products');

  // Obtener todos los automóviles.
  List<Product> get items => List.unmodifiable(_items);

  // Obtener únicamente los favoritos.
  List<Product> get favoriteItems =>
      List.unmodifiable(_items.where((product) => product.isFavorite));

  // Buscar un automóvil por su ID.
  Product? findById(String id) {
    for (final product in _items) {
      if (product.id == id) {
        return product;
      }
    }

    return null;
  }

  // Convertir un Product a datos que Firebase puede guardar.
  Map<String, Object?> _encode(Product product) {
    return {
      'title': product.title,
      'description': product.description,
      'km': product.km,
      'price': product.price,
      'imageUrl01': product.imageUrl01,
      'imageUrl02': product.imageUrl02,
      'imageUrl03': product.imageUrl03,
      'phone': product.phone,
      'whatsapp': product.whatsapp,
      'isFavorite': product.isFavorite,
    };
  }

  // Convertir los datos de Firebase en un Product.
  Product _decode(String id, Map<Object?, Object?> data) {
    String readString(String key) {
      return (data[key] ?? '').toString();
    }

    final rawKm = data['km'];

    final int km = rawKm is num
        ? rawKm.toInt()
        : int.tryParse(rawKm?.toString() ?? '') ?? 0;

    return Product(
      id: id,
      title: readString('title'),
      description: readString('description'),
      km: km,
      price: readString('price'),
      imageUrl01: readString('imageUrl01'),
      imageUrl02: readString('imageUrl02'),
      imageUrl03: readString('imageUrl03'),
      phone: readString('phone'),
      whatsapp: readString('whatsapp'),
      isFavorite: data['isFavorite'] == true,
    );
  }

  // Cargar los automóviles desde Firebase.
  Future<void> loadProducts() async {
    isLoading = true;
    lastError = null;
    notifyListeners();

    try {
      var snapshot = await _productsRef.get();

      // Si Firebase está completamente vacío,
      // registrar los dos automóviles de ejemplo.
      if (!snapshot.exists) {
        await _productsRef.set({
          '_initialized': true,
          for (final product in _items) product.id: _encode(product),
        });

        snapshot = await _productsRef.get();
      }

      final loadedProducts = <Product>[];
      final rawData = snapshot.value;

      if (rawData is Map) {
        for (final entry in rawData.entries) {
          // Ignorar el marcador de inicialización.
          if (entry.value is! Map) {
            continue;
          }

          final productData = Map<Object?, Object?>.from(entry.value as Map);

          loadedProducts.add(_decode(entry.key.toString(), productData));
        }
      }

      _items
        ..clear()
        ..addAll(loadedProducts);

      notifyListeners();
    } catch (error) {
      lastError = 'Error al consultar Firebase: $error';

      debugPrint(lastError);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Registrar un automóvil nuevo en Firebase.
  Future<void> addProduct(Product product) async {
    if (findById(product.id) != null) {
      throw ArgumentError('Ya existe un automóvil con ese ID.');
    }

    await _productsRef.child(product.id).set(_encode(product));

    _items.add(product);

    notifyListeners();
  }

  // Actualizar un automóvil existente.
  Future<void> updateProduct(String id, Product updatedProduct) async {
    final index = _items.indexWhere((product) => product.id == id);

    if (index == -1) {
      throw StateError('No se encontró el automóvil.');
    }

    // Mantener el estado de favoritos.
    updatedProduct.isFavorite = _items[index].isFavorite;

    await _productsRef.child(id).set(_encode(updatedProduct));

    _items[index] = updatedProduct;

    notifyListeners();
  }

  // Eliminar un automóvil de Firebase.
  Future<void> deleteProduct(String id) async {
    await _productsRef.child(id).remove();

    _items.removeWhere((product) => product.id == id);

    notifyListeners();
  }

  // Actualizar el estado de favorito en Firebase.
  Future<void> toggleFavorite(String id) async {
    final product = findById(id);

    if (product == null) {
      return;
    }

    final nextValue = !product.isFavorite;

    await _productsRef.child(id).update({'isFavorite': nextValue});

    product.isFavorite = nextValue;

    notifyListeners();
  }
}
