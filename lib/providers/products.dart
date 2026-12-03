import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

import '../models/product.dart';

class Products extends ChangeNotifier {
  static const String databaseUrl =
      'https://carslot-3eb64-default-rtdb.firebaseio.com/';

  final List<Product> _items = [];

  bool isLoading = false;
  String? lastError;

  String get _currentUid {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      throw StateError('Debes iniciar sesión.');
    }

    return uid;
  }

  FirebaseDatabase get _database {
    return FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: databaseUrl,
    );
  }

  DatabaseReference get _productsRef {
    return _database.ref('products');
  }

  DatabaseReference get _favoritesRef {
    return _database.ref('userFavorites/$_currentUid');
  }

  // Catálogo completo, visible para los compradores.
  List<Product> get items {
    return List.unmodifiable(_items);
  }

  // Publicaciones pertenecientes al usuario actual.
  List<Product> get myProducts {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) return [];

    return List.unmodifiable(
      _items.where((product) => product.sellerId == uid),
    );
  }

  // Favoritos personales del usuario actual.
  List<Product> get favoriteItems {
    return List.unmodifiable(_items.where((product) => product.isFavorite));
  }

  Product? findById(String id) {
    for (final product in _items) {
      if (product.id == id) return product;
    }

    return null;
  }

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
      'sellerId': product.sellerId,
    };
  }

  Product _decode(
    String id,
    Map<Object?, Object?> data,
    Set<String> favoriteIds,
  ) {
    String readString(String key) {
      return (data[key] ?? '').toString();
    }

    final rawKm = data['km'];

    final km = rawKm is num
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
      sellerId: readString('sellerId'),
      isFavorite: favoriteIds.contains(id),
    );
  }

  Future<void> loadProducts() async {
    isLoading = true;
    lastError = null;
    notifyListeners();

    try {
      // Consultar todos los automóviles.
      final productsSnapshot = await _productsRef.get();

      // Consultar los favoritos de la cuenta actual.
      final favoritesSnapshot = await _favoritesRef.get();

      final favoriteIds = <String>{};
      final favoritesData = favoritesSnapshot.value;

      if (favoritesData is Map) {
        for (final entry in favoritesData.entries) {
          if (entry.value == true) {
            favoriteIds.add(entry.key.toString());
          }
        }
      }

      final loaded = <Product>[];
      final rawData = productsSnapshot.value;

      if (rawData is Map) {
        for (final entry in rawData.entries) {
          if (entry.value is! Map) continue;

          final data = Map<Object?, Object?>.from(entry.value as Map);

          loaded.add(_decode(entry.key.toString(), data, favoriteIds));
        }
      }

      _items
        ..clear()
        ..addAll(loaded);
    } catch (error) {
      lastError = 'No se pudieron cargar los automóviles: $error';
      debugPrint(lastError);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addProduct(Product product) async {
    final uid = _currentUid;

    if (findById(product.id) != null) {
      throw StateError('Ya existe un automóvil con ese ID.');
    }

    // El propietario siempre se obtiene de Firebase Auth.
    final newProduct = Product(
      id: product.id,
      title: product.title,
      description: product.description,
      km: product.km,
      price: product.price,
      imageUrl01: product.imageUrl01,
      imageUrl02: product.imageUrl02,
      imageUrl03: product.imageUrl03,
      phone: product.phone,
      whatsapp: product.whatsapp,
      sellerId: uid,
    );

    await _productsRef.child(newProduct.id).set(_encode(newProduct));

    _items.add(newProduct);
    notifyListeners();
  }

  Future<void> updateProduct(String id, Product updatedProduct) async {
    final uid = _currentUid;

    final index = _items.indexWhere((product) => product.id == id);

    if (index == -1) {
      throw StateError('No se encontró el automóvil.');
    }

    final original = _items[index];

    if (original.sellerId != uid) {
      throw StateError('No tienes permiso para editar este automóvil.');
    }

    final productToSave = Product(
      id: id,
      title: updatedProduct.title,
      description: updatedProduct.description,
      km: updatedProduct.km,
      price: updatedProduct.price,
      imageUrl01: updatedProduct.imageUrl01,
      imageUrl02: updatedProduct.imageUrl02,
      imageUrl03: updatedProduct.imageUrl03,
      phone: updatedProduct.phone,
      whatsapp: updatedProduct.whatsapp,
      sellerId: original.sellerId,
      isFavorite: original.isFavorite,
    );

    await _productsRef.child(id).set(_encode(productToSave));

    _items[index] = productToSave;
    notifyListeners();
  }

  Future<void> deleteProduct(String id) async {
    final uid = _currentUid;
    final product = findById(id);

    if (product == null) {
      throw StateError('No se encontró el automóvil.');
    }

    if (product.sellerId != uid) {
      throw StateError('No tienes permiso para eliminar este automóvil.');
    }

    await _productsRef.child(id).remove();

    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    _currentUid;

    final product = findById(id);
    if (product == null) return;

    final nextValue = !product.isFavorite;
    final reference = _favoritesRef.child(id);

    if (nextValue) {
      await reference.set(true);
    } else {
      await reference.remove();
    }

    product.isFavorite = nextValue;
    notifyListeners();
  }
}
