
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/products.dart';

class EditProductsScreen extends StatefulWidget {
  const EditProductsScreen({super.key});

  static const String routeName = '/edit-products';

  @override
  State<EditProductsScreen> createState() =>
      _EditProductsScreenState();
}

class _EditProductsScreenState extends State<EditProductsScreen> {
  static const Color primaryColor = Color(0xFFEF4444);

  @override
  Widget build(BuildContext context) {
    // Si recibimos un ID, estamos editando un automóvil.
    // Si no recibimos un ID, estamos agregando uno nuevo.
    final arguments = ModalRoute.of(context)?.settings.arguments;

    final String? productId =
        arguments is String ? arguments : null;

    final product = productId == null
        ? null
        : context.read<Products>().findById(productId);

    final bool isEditing = productId != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        title: const Text('Edit Product'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,

        // Activaremos este botón cuando construyamos
        // el formulario y su función de guardar.
        actions: [
          IconButton(
            tooltip: 'Guardar (próximamente)',
            icon: const Icon(Icons.save_outlined),
            onPressed: null,
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(
                maxWidth: 550,
              ),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),

              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isEditing
                        ? Icons.edit_note_rounded
                        : Icons.add_circle_outline_rounded,
                    size: 72,
                    color: primaryColor,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    isEditing
                        ? 'Editar automóvil'
                        : 'Agregar automóvil',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14213D),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    isEditing
                        ? product == null
                            ? 'No se encontró el automóvil.'
                            : 'Automóvil seleccionado: ${product.title}'
                        : 'Aquí registraremos un nuevo automóvil.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Divider(),

                  const SizedBox(height: 15),

                  const Text(
                    'En las siguientes clases agregaremos '
                    'el formulario con título, precio, '
                    'descripción, kilometraje, teléfono, '
                    'WhatsApp y fotografías.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
