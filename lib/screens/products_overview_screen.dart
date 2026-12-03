import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/products.dart';
import '../widgets/app_drawer.dart';
import '../widgets/product_item.dart';

enum SortOptions { original, priceLow, priceHigh, lessKm }

class ProductsOverviewScreen extends StatefulWidget {
  const ProductsOverviewScreen({super.key});

  static const String routeName = '/products-overview';

  @override
  State<ProductsOverviewScreen> createState() => _ProductsOverviewScreenState();
}

class _ProductsOverviewScreenState extends State<ProductsOverviewScreen> {
  static const Color navy = Color(0xFF14213D);
  static const Color coral = Color(0xFFEF4444);
  static const Color background = Color(0xFFF5F7FB);

  final TextEditingController _searchController = TextEditingController();

  bool _onlyFavorites = false;
  SortOptions _sortOption = SortOptions.original;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  double _priceAsNumber(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^\d.]'), '');

    return double.tryParse(cleaned) ?? 0;
  }

  List<Product> _filterAndSort(List<Product> allProducts) {
    final search = _searchController.text.trim().toLowerCase();

    final results = allProducts.where((product) {
      final matchesName = product.title.toLowerCase().contains(search);

      final matchesFavorites = !_onlyFavorites || product.isFavorite;

      return matchesName && matchesFavorites;
    }).toList();

    switch (_sortOption) {
      case SortOptions.original:
        break;

      case SortOptions.priceLow:
        results.sort(
          (a, b) => _priceAsNumber(a.price).compareTo(_priceAsNumber(b.price)),
        );

      case SortOptions.priceHigh:
        results.sort(
          (a, b) => _priceAsNumber(b.price).compareTo(_priceAsNumber(a.price)),
        );

      case SortOptions.lessKm:
        results.sort((a, b) => a.km.compareTo(b.km));
    }

    return results;
  }

  String _sortLabel() {
    switch (_sortOption) {
      case SortOptions.original:
        return 'Orden original';
      case SortOptions.priceLow:
        return 'Menor precio';
      case SortOptions.priceHigh:
        return 'Mayor precio';
      case SortOptions.lessKm:
        return 'Menor kilometraje';
    }
  }

  Future<void> _toggleFavorite(BuildContext context, String productId) async {
    try {
      await context.read<Products>().toggleFavorite(productId);
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo actualizar el favorito: $error')),
      );
    }
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _onlyFavorites = false;
      _sortOption = SortOptions.original;
    });
  }

  Widget _buildHeader(int visibleCount, int totalCount, String? error) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'EXPLORA CARSLOT',
                  style: TextStyle(
                    color: Color(0xFFFFA7A7),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Encuentra tu\npróximo auto.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 31,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                    letterSpacing: -0.8,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Descubre vehículos publicados '
                  'por nuestra comunidad.',
                  style: TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Buscador.
          TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {});
            },
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Buscar marca o modelo...',
              prefixIcon: const Icon(Icons.search_rounded, color: navy),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      tooltip: 'Limpiar búsqueda',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 17),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: const BorderSide(color: coral, width: 1.7),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Filtros.
          Wrap(
            spacing: 9,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ChoiceChip(
                label: const Text('Todos'),
                selected: !_onlyFavorites,
                onSelected: (selected) {
                  setState(() {
                    _onlyFavorites = false;
                  });
                },
                selectedColor: const Color(0xFFFFE7E7),
                labelStyle: TextStyle(
                  color: !_onlyFavorites ? coral : navy,
                  fontWeight: FontWeight.w700,
                ),
                side: BorderSide(
                  color: !_onlyFavorites ? coral : const Color(0xFFE2E8F0),
                ),
              ),

              ChoiceChip(
                avatar: Icon(
                  _onlyFavorites ? Icons.favorite : Icons.favorite_border,
                  size: 17,
                  color: _onlyFavorites ? coral : navy,
                ),
                label: const Text('Mis favoritos'),
                selected: _onlyFavorites,
                onSelected: (selected) {
                  setState(() {
                    _onlyFavorites = selected;
                  });
                },
                selectedColor: const Color(0xFFFFE7E7),
                labelStyle: TextStyle(
                  color: _onlyFavorites ? coral : navy,
                  fontWeight: FontWeight.w700,
                ),
                side: BorderSide(
                  color: _onlyFavorites ? coral : const Color(0xFFE2E8F0),
                ),
              ),

              PopupMenuButton<SortOptions>(
                tooltip: 'Ordenar automóviles',
                onSelected: (value) {
                  setState(() {
                    _sortOption = value;
                  });
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: SortOptions.original,
                    child: Text('Orden original'),
                  ),
                  PopupMenuItem(
                    value: SortOptions.priceLow,
                    child: Text('Menor precio'),
                  ),
                  PopupMenuItem(
                    value: SortOptions.priceHigh,
                    child: Text('Mayor precio'),
                  ),
                  PopupMenuItem(
                    value: SortOptions.lessKm,
                    child: Text('Menor kilometraje'),
                  ),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.tune_rounded, color: navy, size: 19),
                      const SizedBox(width: 7),
                      Text(
                        _sortLabel(),
                        style: const TextStyle(
                          color: navy,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: navy,
                        size: 19,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Vehículos disponibles',
                  style: TextStyle(
                    color: navy,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '$visibleCount de $totalCount',
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          if (error != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: coral),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'No se pudo actualizar el catálogo. '
                      'Desliza hacia abajo para reintentar.',
                      style: TextStyle(color: navy, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool loadingFailed) {
    final hasSearch = _searchController.text.trim().isNotEmpty;

    final String title;
    final String description;
    final IconData icon;

    if (loadingFailed) {
      title = 'No se pudo cargar el catálogo';
      description =
          'Comprueba tu conexión a internet '
          'y vuelve a intentarlo.';
      icon = Icons.cloud_off_outlined;
    } else if (_onlyFavorites && !hasSearch) {
      title = 'Todavía no tienes favoritos';
      description =
          'Toca el corazón de un automóvil '
          'para guardarlo en esta sección.';
      icon = Icons.favorite_border_rounded;
    } else if (hasSearch || _onlyFavorites) {
      title = 'No encontramos resultados';
      description =
          'Prueba con otra búsqueda '
          'o cambia los filtros.';
      icon = Icons.search_off_rounded;
    } else {
      title = 'Aún no hay vehículos';
      description =
          'Los automóviles publicados '
          'aparecerán aquí.';
      icon = Icons.directions_car_outlined;
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 66, color: const Color(0xFF94A3B8)),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: navy,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 19),
          FilledButton.icon(
            onPressed: loadingFailed
                ? () => context.read<Products>().loadProducts()
                : _clearFilters,
            style: FilledButton.styleFrom(
              backgroundColor: coral,
              foregroundColor: Colors.white,
            ),
            icon: Icon(
              loadingFailed
                  ? Icons.refresh_rounded
                  : Icons.filter_alt_off_rounded,
            ),
            label: Text(loadingFailed ? 'Reintentar' : 'Mostrar todos'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsData = context.watch<Products>();
    final allProducts = productsData.items;
    final products = _filterAndSort(allProducts);

    return Scaffold(
      backgroundColor: background,
      drawer: const AppDrawer(),

      appBar: AppBar(
        title: const Text(
          'Explorar vehículos',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        backgroundColor: navy,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Actualizar catálogo',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: productsData.isLoading
                ? null
                : () => context.read<Products>().loadProducts(),
          ),
        ],
      ),

      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;

          final columns = width >= 1050
              ? 3
              : width >= 650
              ? 2
              : 1;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: RefreshIndicator(
                color: coral,
                onRefresh: () => context.read<Products>().loadProducts(),

                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: _buildHeader(
                        products.length,
                        allProducts.length,
                        productsData.lastError,
                      ),
                    ),

                    if (productsData.isLoading && allProducts.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: CircularProgressIndicator(color: coral),
                        ),
                      )
                    else if (products.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _buildEmptyState(
                          productsData.lastError != null && allProducts.isEmpty,
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                        sliver: SliverGrid(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final product = products[index];

                            return ProductItem(
                              key: ValueKey(product.id),
                              product: product,
                              onFavoriteToggle: () {
                                _toggleFavorite(context, product.id);
                              },
                            );
                          }, childCount: products.length),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                mainAxisExtent: 345,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                              ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
