import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/products.dart';
import '../services/photo_upload_service.dart';

class EditProductsScreen extends StatefulWidget {
  const EditProductsScreen({super.key});

  static const String routeName = '/edit-products';

  @override
  State<EditProductsScreen> createState() => _EditProductsScreenState();
}

class _EditProductsScreenState extends State<EditProductsScreen> {
  static const Color primaryColor = Color(0xFFEF4444);
  static const Color darkColor = Color(0xFF14213D);
  static const int maxImageSize = 8 * 1024 * 1024; // 8 MB por foto.

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _kmController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();

  // URLs de imágenes ya guardadas. El usuario no tiene que escribirlas.
  final List<String> _existingUrls = ['', '', ''];

  // Fotos elegidas en este formulario (pendientes de subir a la nube).
  final List<XFile?> _pendingPhotos = List<XFile?>.filled(3, null);
  final List<Uint8List?> _previewBytes = List<Uint8List?>.filled(3, null);

  bool _initialized = false;
  bool _pickingPhoto = false;
  bool _saving = false;
  bool _productNotFound = false;
  String? _editingId;

  bool get _isEditing => _editingId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final arguments = ModalRoute.of(context)?.settings.arguments;
    if (arguments is! String) return;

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
    _existingUrls[0] = product.imageUrl01;
    _existingUrls[1] = product.imageUrl02;
    _existingUrls[2] = product.imageUrl03;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _kmController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _selectPhoto(int index) async {
    ImageSource? source;

    if (kIsWeb) {
      source = ImageSource.gallery;
    } else {
      source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (sheetContext) => SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Elegir de la galería'),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Tomar una fotografía'),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
            ],
          ),
        ),
      );
    }

    if (source == null || !mounted) return;

    setState(() => _pickingPhoto = true);
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (file == null) return; // El usuario canceló.

      final fileSize = await file.length();
      if (fileSize > maxImageSize) {
        if (mounted) _showMessage('La imagen supera el límite de 8 MB.');
        return;
      }

      final bytes = await file.readAsBytes();
      if (!mounted) return;

      setState(() {
        _pendingPhotos[index] = file;
        _previewBytes[index] = bytes;
      });
    } catch (error) {
      if (mounted) _showMessage('No se pudo abrir la fotografía: $error');
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  void _removePhoto(int index) {
    setState(() {
      if (_pendingPhotos[index] != null) {
        // Si había una foto guardada, vuelve a mostrarse.
        _pendingPhotos[index] = null;
        _previewBytes[index] = null;
      } else {
        // Quitar la imagen guardada de este automóvil.
        _existingUrls[index] = '';
      }
    });
  }

  double? _parsePrice(String input) {
    final cleaned = input.trim().replaceAll(RegExp(r'[$,\s]'), '');
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(cleaned)) return null;
    final value = double.tryParse(cleaned);
    return value != null && value.isFinite && value > 0 ? value : null;
  }

  String _formatPrice(double amount) {
    final parts = amount.toStringAsFixed(2).split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return parts[1] == '00' ? '\$$whole' : '\$$whole.${parts[1]}';
  }

  String? _required(String? text) =>
      text == null || text.trim().isEmpty ? 'Campo obligatorio' : null;

  String? _validPrice(String? text) =>
      _parsePrice(text ?? '') == null ? 'Introduce un precio válido' : null;

  String? _validKm(String? text) {
    final number = int.tryParse((text ?? '').trim());
    return number == null || number < 0
        ? 'Introduce un kilometraje válido'
        : null;
  }

  String? _validPhone(String? text) {
    final value = (text ?? '').trim();
    if (value.isEmpty) return null;
    final digits = value.replaceAll(RegExp(r'\D'), '');
    return digits.length < 10 || digits.length > 15
        ? 'Introduce entre 10 y 15 dígitos'
        : null;
  }

  bool _validNetworkUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Future<void> _saveForm() async {
    if (_saving || _pickingPhoto) return;
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      _showMessage('Corrige los campos marcados.');
      return;
    }

    // Debe existir una foto principal: subida anteriormente o seleccionada.
    if (_pendingPhotos[0] == null && _existingUrls[0].isEmpty) {
      _showMessage('Selecciona por lo menos la primera fotografía.');
      return;
    }

    if (_pendingPhotos.any((photo) => photo != null) &&
        !PhotoUploadService.isConfigured) {
      _showMessage(
        'Antes de publicar, configura Cloudinary en '
        'lib/services/photo_upload_service.dart.',
      );
      return;
    }

    final products = context.read<Products>();
    final price = _parsePrice(_priceController.text)!;
    final km = int.parse(_kmController.text.trim());
    final id = _editingId ?? 'car_${DateTime.now().microsecondsSinceEpoch}';

    setState(() => _saving = true);

    try {
      // Primero subir las fotos seleccionadas. Las URLs antiguas se conservan
      // cuando el usuario no cambia una fotografía del automóvil.
      final imageUrls = List<String>.from(_existingUrls);
      for (var index = 0; index < 3; index++) {
        final photo = _pendingPhotos[index];
        if (photo == null) continue;
        imageUrls[index] = await PhotoUploadService.uploadPhoto(photo);
      }

      final product = Product(
        id: id,
        title: _titleController.text.trim(),
        price: _formatPrice(price),
        description: _descriptionController.text.trim(),
        km: km,
        phone: _phoneController.text.trim(),
        whatsapp: _whatsappController.text.trim(),
        imageUrl01: imageUrls[0],
        imageUrl02: imageUrls[1],
        imageUrl03: imageUrls[2],
      );

      // Solo registrar el auto cuando hayan terminado TODAS las subidas.
      if (_isEditing) {
        await products.updateProduct(id, product);
      } else {
        await products.addProduct(product);
      }

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Automóvil actualizado en Firebase'
                : 'Automóvil registrado en Firebase',
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        _showMessage('No se pudo publicar el automóvil: $error');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _textField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    int maxLines = 1,
    String? hint,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryColor, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _photoField(int index) {
    final bytes = _previewBytes[index];
    final savedUrl = _existingUrls[index];
    final hasPhoto = bytes != null || savedUrl.isNotEmpty;

    Widget preview;
    if (bytes != null) {
      preview = Image.memory(bytes, fit: BoxFit.cover);
    } else if (_validNetworkUrl(savedUrl)) {
      preview = Image.network(
        savedUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.broken_image_outlined,
          color: Colors.grey,
          size: 35,
        ),
      );
    } else {
      preview = const Icon(
        Icons.add_photo_alternate_outlined,
        color: Colors.grey,
        size: 35,
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 96,
                height: 96,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: ColoredBox(
                    color: const Color(0xFFF1F5F9),
                    child: Center(child: preview),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Foto ${index + 1}${index == 0 ? ' (obligatoria)' : ''}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (_pendingPhotos[index] != null)
                      const Text(
                        'Seleccionada · se subirá al guardar',
                        style: TextStyle(
                          color: Colors.deepOrange,
                          fontSize: 12,
                        ),
                      ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _pickingPhoto
                              ? null
                              : () => _selectPhoto(index),
                          icon: const Icon(Icons.add_photo_alternate_outlined),
                          label: Text(hasPhoto ? 'Cambiar' : 'Elegir foto'),
                        ),
                        if (hasPhoto)
                          TextButton.icon(
                            onPressed: _pickingPhoto
                                ? null
                                : () => _removePhoto(index),
                            icon: const Icon(Icons.close),
                            label: const Text('Quitar'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar automóvil' : 'Agregar automóvil'),
        centerTitle: true,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Guardar automóvil',
            icon: const Icon(Icons.save_outlined),
            onPressed: _productNotFound || _pickingPhoto || _saving
                ? null
                : _saveForm,
          ),
        ],
      ),
      body: _productNotFound
          ? const Center(child: Text('No se encontró el automóvil.'))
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
                              ? 'Modificar información'
                              : 'Publicar automóvil',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: darkColor,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _textField(
                          label: 'Título',
                          controller: _titleController,
                          hint: 'Ej. Nissan Versa 2018',
                          validator: _required,
                        ),
                        _textField(
                          label: 'Precio (MXN)',
                          controller: _priceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          hint: 'Ej. 145000',
                          validator: _validPrice,
                        ),
                        _textField(
                          label: 'Descripción',
                          controller: _descriptionController,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          maxLines: 4,
                          validator: _required,
                        ),
                        _textField(
                          label: 'Kilometraje',
                          controller: _kmController,
                          keyboardType: TextInputType.number,
                          validator: _validKm,
                        ),
                        _textField(
                          label: 'Teléfono',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          validator: _validPhone,
                        ),
                        _textField(
                          label: 'WhatsApp',
                          controller: _whatsappController,
                          keyboardType: TextInputType.phone,
                          validator: _validPhone,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Fotografías del automóvil',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...List.generate(3, _photoField),
                        const Text(
                          'Al guardar, las fotos se subirán automáticamente a Cloudinary '
                          'y los datos del vehículo se guardarán en Firebase.',
                          style: TextStyle(color: Colors.black54, fontSize: 13),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: _pickingPhoto || _saving
                                ? null
                                : _saveForm,
                            icon: const Icon(Icons.save_outlined),
                            label: Text(
                              _saving
                                  ? 'Guardando...'
                                  : (_isEditing
                                        ? 'Guardar cambios'
                                        : 'Publicar automóvil'),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
