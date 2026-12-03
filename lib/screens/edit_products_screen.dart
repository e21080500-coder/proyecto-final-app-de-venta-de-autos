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
  static const Color navy = Color(0xFF14213D);
  static const Color coral = Color(0xFFEF4444);
  static const Color background = Color(0xFFF5F7FB);
  static const Color muted = Color(0xFF64748B);
  static const Color borderColor = Color(0xFFE2E8F0);

  static const int maxImageSize = 8 * 1024 * 1024;

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _kmController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();

  // URLs de fotografías ya guardadas en Cloudinary.
  final List<String> _existingUrls = ['', '', ''];

  // Fotografías nuevas seleccionadas por el usuario.
  final List<XFile?> _pendingPhotos = List<XFile?>.filled(3, null);

  final List<Uint8List?> _previewBytes = List<Uint8List?>.filled(3, null);

  bool _initialized = false;
  bool _pickingPhoto = false;
  bool _saving = false;
  bool _productNotFound = false;

  String? _editingId;
  String _savingMessage = 'Preparando publicación...';

  bool get _isEditing => _editingId != null;

  bool get _busy => _saving || _pickingPhoto;

  int get _photoCount {
    var count = 0;

    for (var index = 0; index < 3; index++) {
      if (_pendingPhotos[index] != null || _existingUrls[index].isNotEmpty) {
        count++;
      }
    }

    return count;
  }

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
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  // Elegir fotografías desde galería o cámara.
  Future<void> _selectPhoto(int index) async {
    if (_busy) return;

    ImageSource? source;

    if (kIsWeb) {
      source = ImageSource.gallery;
    } else {
      source = await showModalBottomSheet<ImageSource>(
        context: context,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (sheetContext) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Wrap(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
                    child: Text(
                      'Agregar fotografía',
                      style: TextStyle(
                        color: navy,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.photo_library_outlined,
                      color: coral,
                    ),
                    title: const Text('Elegir de la galería'),
                    onTap: () {
                      Navigator.pop(sheetContext, ImageSource.gallery);
                    },
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.camera_alt_outlined,
                      color: coral,
                    ),
                    title: const Text('Tomar una fotografía'),
                    onTap: () {
                      Navigator.pop(sheetContext, ImageSource.camera);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    if (source == null || !mounted) return;

    setState(() {
      _pickingPhoto = true;
    });

    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 80,
      );

      if (file == null) return;

      final fileSize = await file.length();

      if (fileSize > maxImageSize) {
        _showMessage('La fotografía supera el límite de 8 MB.');
        return;
      }

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      setState(() {
        _pendingPhotos[index] = file;
        _previewBytes[index] = bytes;
      });
    } catch (error) {
      _showMessage('No se pudo seleccionar la fotografía: $error');
    } finally {
      if (mounted) {
        setState(() {
          _pickingPhoto = false;
        });
      }
    }
  }

  // Quitar una fotografía nueva o guardada.
  void _removePhoto(int index) {
    if (_busy) return;

    setState(() {
      if (_pendingPhotos[index] != null) {
        // Si había una foto anterior, vuelve a aparecer.
        _pendingPhotos[index] = null;
        _previewBytes[index] = null;
      } else {
        // Quitar la referencia guardada en esta posición.
        _existingUrls[index] = '';
      }
    });
  }

  // Validaciones originales.
  double? _parsePrice(String input) {
    final cleaned = input.trim().replaceAll(RegExp(r'[$,\s]'), '');

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(cleaned)) {
      return null;
    }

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

  String? _required(String? text) {
    return text == null || text.trim().isEmpty
        ? 'Este campo es obligatorio'
        : null;
  }

  String? _validPrice(String? text) {
    return _parsePrice(text ?? '') == null
        ? 'Introduce un precio válido'
        : null;
  }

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

  // Guardar en Cloudinary y Firebase.
  Future<void> _saveForm() async {
    if (_busy || _productNotFound) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      _showMessage('Revisa los campos marcados en rojo.');
      return;
    }

    if (_pendingPhotos[0] == null && _existingUrls[0].isEmpty) {
      _showMessage('Debes seleccionar la fotografía principal.');
      return;
    }

    if (_pendingPhotos.any((photo) => photo != null) &&
        !PhotoUploadService.isConfigured) {
      _showMessage(
        'Cloudinary no está configurado. '
        'Revisa photo_upload_service.dart.',
      );
      return;
    }

    final products = context.read<Products>();

    final price = _parsePrice(_priceController.text)!;

    final km = int.parse(_kmController.text.trim());

    final id = _editingId ?? 'car_${DateTime.now().microsecondsSinceEpoch}';

    setState(() {
      _saving = true;
      _savingMessage = 'Preparando publicación...';
    });

    try {
      // Conservamos las fotos existentes si no se cambian.
      final imageUrls = List<String>.from(_existingUrls);

      for (var index = 0; index < 3; index++) {
        final photo = _pendingPhotos[index];

        if (photo == null) continue;

        if (mounted) {
          setState(() {
            _savingMessage = 'Subiendo fotografía ${index + 1} de 3...';
          });
        }

        imageUrls[index] = await PhotoUploadService.uploadPhoto(photo);
      }

      if (mounted) {
        setState(() {
          _savingMessage = _isEditing
              ? 'Actualizando información en Firebase...'
              : 'Publicando automóvil en Firebase...';
        });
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
          behavior: SnackBarBehavior.floating,
          content: Text(
            _isEditing
                ? '¡Automóvil actualizado correctamente!'
                : '¡Automóvil publicado correctamente!',
          ),
        ),
      );
    } catch (error) {
      _showMessage(
        _isEditing
            ? 'No se pudo actualizar el automóvil: $error'
            : 'No se pudo publicar el automóvil: $error',
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  // Estilo reutilizable de campos.
  Widget _textField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    int maxLines = 1,
    String? hint,
    String? helper,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLines: maxLines,
      enabled: !_busy,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helper,
        helperMaxLines: 2,
        prefixIcon: Padding(
          padding: EdgeInsets.only(bottom: maxLines > 1 ? 70 : 0),
          child: Icon(icon, color: navy),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 17,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: coral, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: coral),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: coral, width: 1.8),
        ),
      ),
    );
  }

  // Dos campos en fila cuando hay espacio suficiente.
  Widget _responsiveFields(Widget first, Widget second) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 500) {
          return Column(children: [first, const SizedBox(height: 16), second]);
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: 16),
            Expanded(child: second),
          ],
        );
      },
    );
  }

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required Widget child,
    String? subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE7E7),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: coral, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          if (subtitle != null) ...[
            const SizedBox(height: 11),
            Text(
              subtitle,
              style: const TextStyle(color: muted, fontSize: 13, height: 1.5),
            ),
          ],

          const SizedBox(height: 21),

          child,
        ],
      ),
    );
  }

  // Imagen de vista previa.
  Widget _photoPreview(int index) {
    final bytes = _previewBytes[index];
    final url = _existingUrls[index];

    if (bytes != null) {
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }

    if (_validNetworkUrl(url)) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.broken_image_outlined,
            size: 36,
            color: muted,
          );
        },
      );
    }

    return const Icon(
      Icons.add_photo_alternate_outlined,
      color: Color(0xFF94A3B8),
      size: 42,
    );
  }

  Widget _photoField(int index) {
    final hasPhoto =
        _pendingPhotos[index] != null || _existingUrls[index].isNotEmpty;

    final isPending = _pendingPhotos[index] != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Miniatura.
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: SizedBox(
              width: 100,
              height: 106,
              child: ColoredBox(
                color: const Color(0xFFE8EDF4),
                child: Center(child: _photoPreview(index)),
              ),
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  index == 0 ? 'Foto 1 · Principal' : 'Foto ${index + 1}',
                  style: const TextStyle(
                    color: navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  isPending
                      ? 'Lista para subir'
                      : hasPhoto
                      ? 'Fotografía guardada'
                      : index == 0
                      ? 'Obligatoria'
                      : 'Opcional',
                  style: TextStyle(
                    color: isPending ? coral : muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 10),

                Wrap(
                  spacing: 5,
                  runSpacing: 3,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _busy ? null : () => _selectPhoto(index),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: navy,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 9,
                        ),
                        visualDensity: VisualDensity.compact,
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      icon: const Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 16,
                      ),
                      label: Text(
                        hasPhoto ? 'Cambiar' : 'Elegir',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),

                    if (hasPhoto)
                      TextButton.icon(
                        onPressed: _busy ? null : () => _removePhoto(index),
                        style: TextButton.styleFrom(
                          foregroundColor: coral,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 9,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(Icons.close_rounded, size: 16),
                        label: const Text(
                          'Quitar',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isEditing ? 'CARSLOT · EDICIÓN' : 'CARSLOT · NUEVA PUBLICACIÓN',
            style: const TextStyle(
              color: Color(0xFFFFA7A7),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            _isEditing ? 'Actualiza tu\nvehículo.' : 'Publica tu\nvehículo.',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 31,
              fontWeight: FontWeight.w900,
              height: 1.15,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            _isEditing
                ? 'Modifica la información y las '
                      'fotografías de tu publicación.'
                : 'Completa los datos para que los '
                      'compradores conozcan tu automóvil.',
            style: const TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavingNotice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Row(
        children: [
          const SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(color: navy, strokeWidth: 2.5),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Guardando publicación',
                  style: TextStyle(color: navy, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  _savingMessage,
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        title: Text(
          _isEditing ? 'Editar vehículo' : 'Publicar vehículo',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),

      body: _productNotFound
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No se encontró el automóvil '
                  'que deseas editar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: navy,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),

                        const SizedBox(height: 20),

                        // 1. Información del automóvil.
                        _sectionCard(
                          icon: Icons.directions_car_rounded,
                          title: 'Información del vehículo',
                          subtitle:
                              'Introduce los datos principales '
                              'de tu automóvil.',
                          child: Column(
                            children: [
                              _textField(
                                label: 'Marca y modelo',
                                controller: _titleController,
                                icon: Icons.drive_eta_outlined,
                                hint: 'Ej. Nissan Versa 2018',
                                validator: _required,
                              ),

                              const SizedBox(height: 16),

                              _responsiveFields(
                                _textField(
                                  label: 'Precio (MXN)',
                                  controller: _priceController,
                                  icon: Icons.attach_money_rounded,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  hint: 'Ej. 145000',
                                  validator: _validPrice,
                                ),
                                _textField(
                                  label: 'Kilometraje',
                                  controller: _kmController,
                                  icon: Icons.speed_rounded,
                                  keyboardType: TextInputType.number,
                                  hint: 'Ej. 85000',
                                  validator: _validKm,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // 2. Descripción.
                        _sectionCard(
                          icon: Icons.description_outlined,
                          title: 'Descripción del automóvil',
                          subtitle:
                              'Describe el estado del vehículo '
                              'y sus características.',
                          child: _textField(
                            label: 'Descripción',
                            controller: _descriptionController,
                            icon: Icons.notes_rounded,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                            maxLines: 5,
                            hint:
                                'Ej. Excelente estado, '
                                'servicios al día...',
                            validator: _required,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // 3. Fotografías.
                        _sectionCard(
                          icon: Icons.photo_library_outlined,
                          title: 'Fotografías',
                          subtitle:
                              'Agrega hasta 3 fotografías. '
                              'La primera es obligatoria.',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.collections_outlined,
                                    size: 18,
                                    color: muted,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '$_photoCount de 3 fotografías',
                                    style: const TextStyle(
                                      color: navy,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 15),

                              ...List.generate(3, _photoField),

                              const SizedBox(height: 5),

                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(13),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0FDF4),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: const Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.cloud_upload_outlined,
                                      color: Color(0xFF16A34A),
                                      size: 20,
                                    ),
                                    SizedBox(width: 9),
                                    Expanded(
                                      child: Text(
                                        'Las fotografías nuevas '
                                        'se subirán a Cloudinary '
                                        'al guardar. Las fotos '
                                        'que no cambies '
                                        'se conservarán.',
                                        style: TextStyle(
                                          color: Color(0xFF166534),
                                          fontSize: 12,
                                          height: 1.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // 4. Información del vendedor.
                        _sectionCard(
                          icon: Icons.contact_phone_outlined,
                          title: 'Datos de contacto',
                          subtitle:
                              'Estos datos permitirán '
                              'que los compradores '
                              'se comuniquen contigo.',
                          child: _responsiveFields(
                            _textField(
                              label: 'Teléfono',
                              controller: _phoneController,
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              hint: 'Ej. 6141234567',
                              validator: _validPhone,
                            ),
                            _textField(
                              label: 'WhatsApp',
                              controller: _whatsappController,
                              icon: Icons.chat_outlined,
                              keyboardType: TextInputType.phone,
                              hint: 'Ej. 526141234567',
                              helper: 'Incluye código de país.',
                              validator: _validPhone,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        if (_saving) ...[
                          _buildSavingNotice(),
                          const SizedBox(height: 18),
                        ],

                        // Botón principal.
                        SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: FilledButton.icon(
                            onPressed: _busy ? null : _saveForm,
                            style: FilledButton.styleFrom(
                              backgroundColor: coral,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: const Color(0xFFFCA5A5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: _saving
                                ? const SizedBox(
                                    width: 19,
                                    height: 19,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(
                                    _isEditing
                                        ? Icons.save_outlined
                                        : Icons.add_circle_outline,
                                  ),
                            label: Text(
                              _saving
                                  ? 'Guardando...'
                                  : _isEditing
                                  ? 'Guardar cambios'
                                  : 'Publicar vehículo',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        const Center(
                          child: Text(
                            'Tu publicación se guardará '
                            'de forma segura en CarsLot.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: muted, fontSize: 12),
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
