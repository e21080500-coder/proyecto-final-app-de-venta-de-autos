
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/products.dart';
import '../widgets/product_item.dart';
import '../widgets/app_drawer.dart';

enum FilterOptions {
  favorites,
  all,
}

class ProductsOverviewScreen extends StatefulWidget {
  const ProductsOverviewScreen({super.key});

  static const String routeName = '/products-overview';

  @override
  State<ProductsOverviewScreen> createState() =>
      _ProductsOverviewScreenState();
}

class _ProductsOverviewScreenState
    extends State<ProductsOverviewScreen> {
  bool _showOnlyFavorites = false;

  void changeFilter(FilterOptions selectedValue) {
    setState(() {
      _showOnlyFavorites =
          selectedValue == FilterOptions.favorites;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Escucha los cambios del administrador.
    final productsData = context.watch<Products>();

    final products = _showOnlyFavorites
        ? productsData.favoriteItems
        : productsData.items;

    return Scaffold(
      drawer: const AppDrawer(),

      appBar: AppBar(
        title: const Text('Catálogo de autos'),
        centerTitle: true,
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,

        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded),
            tooltip: 'Abrir menú',
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),

        actions: [
          PopupMenuButton<FilterOptions>(
            tooltip: 'Filtrar automóviles',
            icon: const Icon(Icons.more_vert),

            onSelected: changeFilter,

            itemBuilder: (context) => [
              PopupMenuItem<FilterOptions>(
                value: FilterOptions.all,
                child: Row(
                  children: [
                    Icon(
                      _showOnlyFavorites
                          ? Icons.directions_car_outlined
                          : Icons.check_circle,
                      color: _showOnlyFavorites
                          ? Colors.grey
                          : Colors.red,
                    ),
                    const SizedBox(width: 10),
                    const Text('Mostrar todos'),
                  ],
                ),
              ),

              PopupMenuItem<FilterOptions>(
                value: FilterOptions.favorites,
                child: Row(
                  children: [
                    Icon(
                      _showOnlyFavorites
                          ? Icons.check_circle
                          : Icons.favorite,
                      color: _showOnlyFavorites
                          ? Colors.red
                          : Colors.grey,
                    ),
                    const SizedBox(width: 10),
                    const Text('Solo favoritos'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      body: products.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _showOnlyFavorites
                          ? Icons.favorite_border
                          : Icons.directions_car_outlined,
                      size: 85,
                      color: Colors.grey,
                    ),

                    const SizedBox(height: 18),

                    Text(
                      _showOnlyFavorites
                          ? 'No tienes autos favoritos'
                          : 'No hay automóviles publicados',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      _showOnlyFavorites
                          ? 'Marca un automóvil con el corazón '
                            'para que aparezca en esta sección.'
                          : 'Los automóviles publicados '
                            'aparecerán aquí.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15),
                    ),

                    if (_showOnlyFavorites) ...[
                      const SizedBox(height: 20),

                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _showOnlyFavorites = false;
                          });
                        },
                        icon: const Icon(Icons.directions_car),
                        label: const Text('Mostrar todos'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final int columns =
                    constraints.maxWidth >= 800 ? 2 : 1;

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: products.length,

                  gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    childAspectRatio:
                        columns == 1 ? 16 / 9 : 16 / 10,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),

                  itemBuilder: (context, index) {
                    final product = products[index];

                    return ProductItem(
                      product: product,

                      onFavoriteToggle: () {
                        context
                            .read<Products>()
                            .toggleFavorite(product.id);
                      },
                    );
                  },
                );
              },
            ),
    );
  }
}
