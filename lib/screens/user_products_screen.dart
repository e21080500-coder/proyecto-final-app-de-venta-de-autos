import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/products.dart';
import '../widgets/app_drawer.dart';
import '../widgets/user_product_item.dart';
import 'edit_products_screen.dart';

class UserProductsScreen extends StatelessWidget {
  const UserProductsScreen({super.key});

  static const String routeName = '/user-products';

  static const Color primaryColor = Color(0xFF14213D);
  static const Color accentColor = Color(0xFFEF4444);
  static const Color backgroundColor = Color(0xFFF5F7FB);

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _addProduct(BuildContext context) {
    Navigator.of(context).pushNamed(EditProductsScreen.routeName);
  }

  void _editProduct(BuildContext context, String id) {
    Navigator.of(context)
        .pushNamed(EditProductsScreen.routeName, arguments: id);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    String id,
    String title,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          icon: const Icon(
            Icons.delete_outline_rounded,
            size: 38,
            color: accentColor,
          ),
          title: const Text(
            'Eliminar publicación',
            textAlign: TextAlign.center,
            style: TextStyle(color: primaryColor, fontWeight: FontWeight.w800),
          ),
          content: Text(
            '¿Estás seguro de que deseas eliminar '
            '"$title" de tus publicaciones?',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            OutlinedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              style: FilledButton.styleFrom(backgroundColor: accentColor),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    try {
      await context.read<Products>().deleteProduct(id);

      if (!context.mounted) return;

      _showMessage(
        context,
        'El automóvil "$title" fue eliminado correctamente.',
      );
    } catch (error) {
      if (!context.mounted) return;

      _showMessage(context, 'No se pudo eliminar el automóvil: $error');
    }
  }

  Widget _buildLoading() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: accentColor),
            SizedBox(height: 20),
            Text(
              'Cargando tus publicaciones...',
              textAlign: TextAlign.center,
              style: TextStyle(color: primaryColor, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 68, color: accentColor),
            const SizedBox(height: 16),
            const Text(
              'No se pudieron cargar tus publicaciones',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: primaryColor,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: () {
                context.read<Products>().loadProducts();
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
              style: FilledButton.styleFrom(backgroundColor: accentColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int totalProducts) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado principal.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CARSLOT · VENDEDOR',
                  style: TextStyle(
                    color: Color(0xFFFFA7A7),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Gestiona tus\nvehículos.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                    letterSpacing: -0.7,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Administra tus publicaciones '
                  'y encuentra compradores para tus autos.',
                  style: TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Contador de publicaciones.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE7E7),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.directions_car_filled_rounded,
                    color: accentColor,
                    size: 28,
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MIS PUBLICACIONES',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        '$totalProducts '
                        '${totalProducts == 1 ? 'vehículo' : 'vehículos'}',
                        style: const TextStyle(
                          color: primaryColor,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Acción principal.
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _addProduct(context),
              style: FilledButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 17),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              icon: const Icon(Icons.add_circle_outline_rounded),
              label: const Text(
                'Publicar nuevo vehículo',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ),

          const SizedBox(height: 25),

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tus automóviles',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              Text(
                '$totalProducts publicados',
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 35),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: const BoxDecoration(
              color: Color(0xFFFFE7E7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.directions_car_outlined,
              size: 48,
              color: accentColor,
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Todavía no has publicado vehículos',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: primaryColor,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Publica tu primer automóvil para que '
            'aparezca en el catálogo de CarsLot.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF64748B), height: 1.5),
          ),

          const SizedBox(height: 20),

          OutlinedButton.icon(
            onPressed: () => _addProduct(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Agregar mi primer vehículo'),
            style: OutlinedButton.styleFrom(
              foregroundColor: accentColor,
              side: const BorderSide(color: accentColor),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsData = context.watch<Products>();
    final products = productsData.myProducts;

    return Scaffold(
      backgroundColor: backgroundColor,
      drawer: const AppDrawer(),

      appBar: AppBar(
        title: const Text(
          'Mis publicaciones',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Actualizar publicaciones',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: productsData.isLoading
                ? null
                : () {
                    context.read<Products>().loadProducts();
                  },
          ),
        ],
      ),

      body: productsData.isLoading
          ? _buildLoading()
          : productsData.lastError != null && products.isEmpty
          ? _buildError(context, productsData.lastError!)
          : LayoutBuilder(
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
                      color: accentColor,
                      onRefresh: () {
                        return context.read<Products>().loadProducts();
                      },
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          if (productsData.lastError != null)
                            SliverToBoxAdapter(
                              child: MaterialBanner(
                                content: const Text(
                                  'No se pudo actualizar '
                                  'el catálogo desde Firebase.',
                                ),
                                leading: const Icon(
                                  Icons.warning_amber_rounded,
                                  color: accentColor,
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      context.read<Products>().loadProducts();
                                    },
                                    child: const Text('Reintentar'),
                                  ),
                                ],
                              ),
                            ),

                          SliverToBoxAdapter(
                            child: _buildHeader(context, products.length),
                          ),

                          if (products.isEmpty)
                            SliverToBoxAdapter(child: _buildEmpty(context))
                          else
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                              sliver: SliverGrid(
                                delegate: SliverChildBuilderDelegate((
                                  context,
                                  index,
                                ) {
                                  final product = products[index];

                                  return UserProductItem(
                                    key: ValueKey(product.id),
                                    product: product,
                                    onEdit: () {
                                      _editProduct(context, product.id);
                                    },
                                    onDelete: () {
                                      _confirmDelete(
                                        context,
                                        product.id,
                                        product.title,
                                      );
                                    },
                                  );
                                }, childCount: products.length),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: columns,
                                      mainAxisExtent: 350,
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
