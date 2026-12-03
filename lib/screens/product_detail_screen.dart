import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/product.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key});

  static const String routeName = '/product-detail';

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  static const Color navy = Color(0xFF14213D);
  static const Color coral = Color(0xFFEF4444);
  static const Color background = Color(0xFFF5F7FB);
  static const Color muted = Color(0xFF64748B);

  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String _formatPrice(String price) {
    final value = price.trim();

    if (value.isEmpty) {
      return 'Precio no disponible';
    }

    final withSymbol = value.startsWith(r'$') ? value : '\$$value';

    if (withSymbol.toUpperCase().contains('MXN')) {
      return withSymbol;
    }

    return '$withSymbol MXN';
  }

  String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _openExternalLink(Uri uri, String errorMessage) async {
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

      if (!opened) {
        _showMessage(errorMessage);
      }
    } catch (_) {
      _showMessage(errorMessage);
    }
  }

  Future<void> _callSeller(Product product) async {
    final phone = product.phone.replaceAll(RegExp(r'[^\d+]'), '');

    if (phone.isEmpty) {
      _showMessage('Este vehículo no tiene teléfono registrado.');
      return;
    }

    final uri = Uri(scheme: 'tel', path: phone);

    await _openExternalLink(uri, 'No se pudo abrir la aplicación de llamadas.');
  }

  Future<void> _openWhatsApp(Product product) async {
    final number = product.whatsapp.replaceAll(RegExp(r'[^0-9]'), '');

    if (number.isEmpty) {
      _showMessage('Este vehículo no tiene WhatsApp registrado.');
      return;
    }

    final message =
        'Hola, vi el automóvil ${product.title} '
        'en CarsLot Chihuahua y quisiera más información.';

    final uri = Uri.https('wa.me', '/$number', {'text': message});

    await _openExternalLink(uri, 'No se pudo abrir WhatsApp.');
  }

  Widget _imageFallback({double iconSize = 70}) {
    return ColoredBox(
      color: const Color(0xFFE8EDF4),
      child: Center(
        child: Icon(
          Icons.directions_car_filled_outlined,
          color: const Color(0xFF94A3B8),
          size: iconSize,
        ),
      ),
    );
  }

  Widget _buildImage(String imageUrl, {BoxFit fit = BoxFit.cover}) {
    if (imageUrl.trim().isEmpty) {
      return _imageFallback();
    }

    return Image.network(
      imageUrl,
      width: double.infinity,
      height: double.infinity,
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }

        return const ColoredBox(
          color: Color(0xFFE8EDF4),
          child: Center(
            child: CircularProgressIndicator(color: coral, strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return _imageFallback();
      },
    );
  }

  // Abrir la fotografía en pantalla completa.
  void _showFullscreenImage(List<String> images, int initialIndex) {
    if (images.isEmpty) return;

    showDialog<void>(
      context: context,
      barrierColor: Colors.black,
      builder: (dialogContext) {
        int selectedIndex = initialIndex;

        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return Dialog(
              backgroundColor: Colors.black,
              insetPadding: EdgeInsets.zero,
              child: Scaffold(
                backgroundColor: Colors.black,
                appBar: AppBar(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  leading: IconButton(
                    tooltip: 'Cerrar fotografía',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                    },
                  ),
                  title: Text(
                    'Foto ${selectedIndex + 1} de ${images.length}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  centerTitle: true,
                ),
                body: SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: InteractiveViewer(
                          key: ValueKey(images[selectedIndex]),
                          minScale: 0.8,
                          maxScale: 4,
                          child: Center(
                            child: _buildImage(
                              images[selectedIndex],
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                      if (images.length > 1)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton.filledTonal(
                                tooltip: 'Foto anterior',
                                onPressed: selectedIndex > 0
                                    ? () {
                                        setDialogState(() {
                                          selectedIndex--;
                                        });
                                      }
                                    : null,
                                icon: const Icon(Icons.chevron_left_rounded),
                              ),
                              Text(
                                '${selectedIndex + 1} / ${images.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              IconButton.filledTonal(
                                tooltip: 'Foto siguiente',
                                onPressed: selectedIndex < images.length - 1
                                    ? () {
                                        setDialogState(() {
                                          selectedIndex++;
                                        });
                                      }
                                    : null,
                                icon: const Icon(Icons.chevron_right_rounded),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _changePage(int page) {
    if (!_pageController.hasClients) return;

    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Widget _galleryButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Material(
      color: Colors.black.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(50),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white),
      ),
    );
  }

  Widget _buildGallery(List<String> images) {
    if (images.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AspectRatio(
          aspectRatio: 16 / 10,
          child: _imageFallback(iconSize: 90),
        ),
      );
    }

    final safePage = _currentPage.clamp(0, images.length - 1);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: images.length,
              onPageChanged: (page) {
                setState(() {
                  _currentPage = page;
                });
              },
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    _showFullscreenImage(images, index);
                  },
                  child: _buildImage(images[index]),
                );
              },
            ),

            // Cantidad de fotografías.
            Positioned(
              top: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: navy.withValues(alpha: 0.90),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.photo_library_outlined,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      '${safePage + 1} / ${images.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Instrucción para ampliar.
            Positioned(
              left: 14,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: navy.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.zoom_in_rounded, color: Colors.white, size: 16),
                    SizedBox(width: 5),
                    Text(
                      'Ampliar',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Flechas de navegación.
            if (images.length > 1) ...[
              if (safePage > 0)
                Positioned(
                  left: 12,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _galleryButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: 'Fotografía anterior',
                      onPressed: () {
                        _changePage(safePage - 1);
                      },
                    ),
                  ),
                ),

              if (safePage < images.length - 1)
                Positioned(
                  right: 12,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _galleryButton(
                      icon: Icons.chevron_right_rounded,
                      tooltip: 'Fotografía siguiente',
                      onPressed: () {
                        _changePage(safePage + 1);
                      },
                    ),
                  ),
                ),

              // Indicadores inferiores.
              Positioned(
                bottom: 14,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(images.length, (index) {
                    final selected = index == safePage;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 7,
                      width: selected ? 24 : 7,
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5EAF1)),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: const Color(0xFFFFE7E7),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 20, color: coral),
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
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: navy),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: navy,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactBar(Product product) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _callSeller(product),
                    icon: const Icon(Icons.call_rounded, size: 20),
                    label: const Text('Llamar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: navy,
                      side: const BorderSide(color: navy),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _openWhatsApp(product),
                    icon: const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 20,
                    ),
                    label: const Text('WhatsApp'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments;

    final Product? product = arguments is Product ? arguments : null;

    if (product == null) {
      return Scaffold(
        backgroundColor: background,
        appBar: AppBar(title: const Text('Detalles del vehículo')),
        body: const Center(child: Text('No se encontró el automóvil.')),
      );
    }

    final images = [
      product.imageUrl01,
      product.imageUrl02,
      product.imageUrl03,
    ].where((url) => url.trim().isNotEmpty).toList();

    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: navy,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        elevation: 0,
        title: const Text(
          'Detalles del vehículo',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
            children: [
              // Galería de fotografías.
              _buildGallery(images),

              const SizedBox(height: 18),

              // Información principal.
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE7E7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'VEHÍCULO EN VENTA',
                        style: TextStyle(
                          color: coral,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    Text(
                      product.title,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'PRECIO DEL VEHÍCULO',
                      style: TextStyle(
                        color: muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      _formatPrice(product.price),
                      style: const TextStyle(
                        color: coral,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Divider(color: Color(0xFFE2E8F0)),

                    const SizedBox(height: 13),

                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _buildInfoChip(
                          Icons.speed_rounded,
                          '${_formatNumber(product.km)} km',
                        ),
                        _buildInfoChip(
                          Icons.photo_library_outlined,
                          '${images.length} '
                          '${images.length == 1 ? 'foto' : 'fotos'}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Descripción.
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle(
                      Icons.description_outlined,
                      'Descripción del vehículo',
                    ),

                    const SizedBox(height: 17),

                    Text(
                      product.description.trim().isEmpty
                          ? 'El vendedor no agregó una descripción.'
                          : product.description,
                      style: const TextStyle(
                        color: Color(0xFF475569),
                        fontSize: 15,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Contacto del vendedor.
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle(
                      Icons.support_agent_rounded,
                      'Contacto del vendedor',
                    ),

                    const SizedBox(height: 19),

                    Row(
                      children: [
                        Container(
                          width: 49,
                          height: 49,
                          decoration: BoxDecoration(
                            color: background,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(Icons.phone_outlined, color: navy),
                        ),

                        const SizedBox(width: 13),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Teléfono de contacto',
                                style: TextStyle(color: muted, fontSize: 12),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                product.phone.trim().isEmpty
                                    ? 'No disponible'
                                    : product.phone,
                                style: const TextStyle(
                                  color: navy,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: muted,
                            size: 19,
                          ),
                          SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              '¿Te interesa este vehículo? '
                              'Comunícate directamente con '
                              'el vendedor para solicitar '
                              'más información.',
                              style: TextStyle(
                                color: muted,
                                fontSize: 13,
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

              const SizedBox(height: 20),

              // Aviso actualizado: Firebase y Cloudinary
              // ya están integrados.
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'CarsLot facilita el contacto entre '
                  'compradores y vendedores. Verifica '
                  'la información y el estado del '
                  'vehículo antes de realizar una compra.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // Botones de contacto siempre visibles.
      bottomNavigationBar: _buildContactBar(product),
    );
  }
}
