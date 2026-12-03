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
          title: const Text('Eliminar automóvil'),
          content: Text('¿Estás seguro de que deseas eliminar "$title"?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: accentColor),
          SizedBox(height: 20),
          Text(
            'Cargando automóviles desde Firebase...',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: primaryColor),
          ),
        ],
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
            const Icon(Icons.cloud_off_rounded, size: 72, color: accentColor),
            const SizedBox(height: 16),
            const Text(
              'No se pudieron cargar los automóviles',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: () {
                context.read<Products>().loadProducts();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.directions_car_outlined, size: 85, color: Colors.grey),
            SizedBox(height: 18),
            Text(
              'No hay automóviles registrados',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Los automóviles que registres '
              'aparecerán en esta sección.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsData = context.watch<Products>();
    final products = productsData.myProducts;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Products Manager'),
        centerTitle: true,
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Agregar automóvil',
            icon: const Icon(Icons.add),
            onPressed: productsData.isLoading
                ? null
                : () => _addProduct(context),
          ),
        ],
      ),

      body: productsData.isLoading
          ? _buildLoading()
          : productsData.lastError != null && products.isEmpty
          ? _buildError(context, productsData.lastError!)
          : Column(
              children: [
                // Si existen datos anteriores pero hubo
                // un error al actualizar, mostramos aviso.
                if (productsData.lastError != null)
                  MaterialBanner(
                    content: const Text(
                      'No se pudo actualizar el catálogo '
                      'desde Firebase.',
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

                Expanded(
                  child: products.isEmpty
                      ? _buildEmpty()
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final product = products[index];

                            return UserProductItem(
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
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
