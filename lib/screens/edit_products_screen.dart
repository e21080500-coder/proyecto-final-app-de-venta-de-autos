
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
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
  static const Color darkColor = Color(0xFF14213D);

  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _kmController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();

  final _imageUrl01Controller = TextEditingController();
  final _imageUrl02Controller = TextEditingController();
  final _imageUrl03Controller = TextEditingController();

  bool _initialized = false;
  String? _editingId;
  bool _productNotFound = false;

  bool get _isEditing => _editingId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;
    _initialized = true;

    final arguments = ModalRoute.of(context)?.settings.arguments;

    if (arguments is! String) {
      return;
    }

    _editingId = arguments;

    final product = context.read<Products>().findById(arguments);

    if (product == null) {
      _productNotFound = true;
      return;
    }

    _titleController.text = product.title;
    _priceController.text = product.price;
    _descriptionController.text = product.description;
    _kmController.text = product.km.toString();
    _phoneController.text = product.phone;
    _whatsappController.text = product.whatsapp;

    _imageUrl01Controller.text = product.imageUrl01;
    _imageUrl02Controller.text = product.imageUrl02;
    _imageUrl03Controller.text = product.imageUrl03;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _kmController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();

    _imageUrl01Controller.dispose();
    _imageUrl02Controller.dispose();
    _imageUrl03Controller.dispose();

    super.dispose();
  }

  // Convierte precios como 98000, 98,000 y $98,000
  // en un número para poder validarlos.
  double? _parsePrice(String input) {
    final cleaned = input.trim().replaceAll(
      RegExp(r'[$,\s]'),
      '',
    );

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(cleaned)) {
      return null;
    }

    final value = double.tryParse(cleaned);

    if (value == null || !value.isFinite || value <= 0) {
      return null;
    }

    return value;
  }

  // Da formato al precio, por ejemplo $98,000.
  String _formatPrice(double amount) {
    final parts = amount.toStringAsFixed(2).split('.');

    final whole = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );

    if (parts[1] == '00') {
      return '\$$whole';
    }

    return '\$$whole.${parts[1]}';
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es obligatorio';
    }

    return null;
  }

  String? _validatePrice(String? value) {
    if (_parsePrice(value ?? '') == null) {
      return 'Introduce un precio mayor que cero';
    }

    return null;
  }

  String? _validateKm(String? value) {
    final km = int.tryParse((value ?? '').trim());

    if (km == null || km < 0) {
      return 'Introduce un kilometraje válido';
    }

    return null;
  }

  String? _validatePhone(String? value) {
    final input = (value ?? '').trim();

    if (input.isEmpty) return null;

    final digits = input.replaceAll(RegExp(r'\D'), '');

    if (digits.length < 10 || digits.length > 15) {
      return 'Introduce entre 10 y 15 dígitos';
    }

    return null;
  }

  bool _isValidImageUrl(String value) {
    final uri = Uri.tryParse(value.trim());

    if (uri == null) return false;

    return (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  // Guardar un automóvil nuevo o actualizar uno existente.
  void _saveForm() {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Revisa los campos marcados antes de guardar.',
          ),
        ),
      );
      return;
    }

    final price = _parsePrice(_priceController.text)!;
    final km = int.parse(_kmController.text.trim());

    final id = _editingId ??
        'car_${DateTime.now().microsecondsSinceEpoch}';

    final product = Product(
      id: id,
      title: _titleController.text.trim(),
      price: _formatPrice(price),
      description: _descriptionController.text.trim(),
      km: km,
      phone: _phoneController.text.trim(),
      whatsapp: _whatsappController.text.trim(),
      imageUrl01: _imageUrl01Controller.text.trim(),
      imageUrl02: _imageUrl02Controller.text.trim(),
      imageUrl03: _imageUrl03Controller.text.trim(),
    );

    try {
      final products = context.read<Products>();

      if (_isEditing) {
        products.updateProduct(id, product);
      } else {
        products.addProduct(product);
      }

      final message = _isEditing
          ? 'Automóvil actualizado correctamente'
          : 'Automóvil registrado correctamente';

      final messenger = ScaffoldMessenger.of(context);

      // Regresar a Products Manager.
      Navigator.of(context).pop();

      messenger.showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green.shade700,
        ),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo guardar el automóvil: $error'),
        ),
      );
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    int maxLines = 1,
    String? hintText,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        maxLines: maxLines,
        style: const TextStyle(color: darkColor),
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hintText,
          alignLabelWithHint: maxLines > 1,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: primaryColor,
              width: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageField({
    required String label,
    required TextEditingController controller,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vista previa independiente del campo de texto.
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, child) {
              final url = value.text.trim();

              return Container(
                width: 85,
                height: 85,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey.shade300,
                  ),
                ),
                child: _isValidImageUrl(url)
                    ? Image.network(
                        url,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.broken_image_outlined,
                            color: Colors.grey,
                            size: 35,
                          );
                        },
                      )
                    : const Icon(
                        Icons.add_photo_alternate_outlined,
                        color: Colors.grey,
                        size: 35,
                      ),
              );
            },
          ),

          const SizedBox(width: 12),

          Expanded(
            child: TextFormField(
              controller: controller,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: label,
                hintText: 'https://ejemplo.com/auto.jpg',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: primaryColor,
                    width: 2,
                  ),
                ),
              ),
              validator: (value) {
                final url = (value ?? '').trim();

                if (url.isEmpty) {
                  return required
                      ? 'Esta imagen es obligatoria'
                      : null;
                }

                if (!_isValidImageUrl(url)) {
                  return 'Introduce una URL válida';
                }

                return null;
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Editar automóvil' : 'Agregar automóvil',
        ),
        centerTitle: true,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Guardar automóvil',
            icon: const Icon(Icons.save_outlined),
            onPressed: _productNotFound ? null : _saveForm,
          ),
        ],
      ),
      body: _productNotFound
          ? const Center(
              child: Text(
                'No se encontró el automóvil seleccionado.',
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 650),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),

                        Text(
                          _isEditing
                              ? 'Modificar información del automóvil'
                              : 'Publicar un nuevo automóvil',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: darkColor,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Completa la información del vehículo.',
                          style: TextStyle(color: Colors.black54),
                        ),

                        const SizedBox(height: 24),

                        _buildTextField(
                          label: 'Título',
                          controller: _titleController,
                          hintText: 'Ej. Nissan Versa 2018',
                          validator: _validateRequired,
                        ),

                        _buildTextField(
                          label: 'Precio (MXN)',
                          controller: _priceController,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          hintText: 'Ej. 145000',
                          validator: _validatePrice,
                        ),

                        _buildTextField(
                          label: 'Descripción',
                          controller: _descriptionController,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          maxLines: 4,
                          hintText: 'Describe el automóvil...',
                          validator: _validateRequired,
                        ),

                        _buildTextField(
                          label: 'Kilometraje',
                          controller: _kmController,
                          keyboardType: TextInputType.number,
                          hintText: 'Ej. 85000',
                          validator: _validateKm,
                        ),

                        _buildTextField(
                          label: 'Teléfono',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          validator: _validatePhone,
                        ),

                        _buildTextField(
                          label: 'WhatsApp',
                          controller: _whatsappController,
                          keyboardType: TextInputType.phone,
                          validator: _validatePhone,
                        ),

                        const SizedBox(height: 14),

                        const Text(
                          'Fotografías del automóvil',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: darkColor,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'La primera imagen es obligatoria. '
                          'Las otras dos son opcionales.',
                          style: TextStyle(color: Colors.black54),
                        ),

                        const SizedBox(height: 18),

                        _buildImageField(
                          label: 'Imagen 01 URL',
                          controller: _imageUrl01Controller,
                          required: true,
                        ),

                        _buildImageField(
                          label: 'Imagen 02 URL',
                          controller: _imageUrl02Controller,
                        ),

                        _buildImageField(
                          label: 'Imagen 03 URL',
                          controller: _imageUrl03Controller,
                        ),

                        const SizedBox(height: 15),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: _saveForm,
                            icon: const Icon(Icons.save_outlined),
                            label: Text(
                              _isEditing
                                  ? 'Guardar cambios'
                                  : 'Publicar automóvil',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
