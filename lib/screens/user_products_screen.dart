
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/products.dart';
import '../widgets/app_drawer.dart';
import '../widgets/user_product_item.dart';

class UserProductsScreen extends StatelessWidget {
  const UserProductsScreen({super.key});

  static const String routeName = '/user-products';

  static const Color primaryColor = Color(0xFF14213D);
  static const Color accentColor = Color(0xFFEF4444);

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Solicita confirmación antes de eliminar un vehículo.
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
          content: Text(
            '¿Estás seguro de que deseas eliminar "$title"?',
          ),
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
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    context.read<Products>().deleteProduct(id);

    _showMessage(
      context,
      'El automóvil "$title" fue eliminado.',
    );
  }

  @override
  Widget build(BuildContext context) {
    // Escucha los cambios realizados en el Provider.
    final products = context.watch<Products>().items;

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
            onPressed: () {
              // Conectaremos el formulario en la clase 603.
              _showMessage(
                context,
                'Próximamente: agregar automóvil',
              );
            },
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
                      Icons.directions_car_outlined,
                      size: 85,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'No hay automóviles registrados',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Los automóviles que registres '
                      'aparecerán en esta sección.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(
                vertical: 12,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];

                return UserProductItem(
                  product: product,

                  // Conectaremos la edición en la clase 603.
                  onEdit: () {
                    _showMessage(
                      context,
                      'Próximamente: editar ${product.title}',
                    );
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
    );
  }
}
