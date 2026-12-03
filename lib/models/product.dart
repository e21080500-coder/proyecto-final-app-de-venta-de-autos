class Product {
  final String id;
  final String title;
  final String description;
  final int km;
  final String price;

  final String imageUrl01;
  final String imageUrl02;
  final String imageUrl03;

  final String phone;
  final String whatsapp;

  // UID del usuario que publicó el automóvil.
  final String sellerId;

  // Estado del favorito para el usuario actual.
  bool isFavorite;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.km,
    required this.price,
    required this.imageUrl01,
    required this.imageUrl02,
    required this.imageUrl03,
    required this.phone,
    required this.whatsapp,
    this.sellerId = '',
    this.isFavorite = false,
  });
}
