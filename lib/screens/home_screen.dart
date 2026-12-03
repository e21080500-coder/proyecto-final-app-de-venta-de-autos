import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../widgets/app_drawer.dart';
import 'products_overview_screen.dart';
import 'user_products_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const String routeName = '/home';

  static const Color navy = Color(0xFF14213D);
  static const Color red = Color(0xFFEF4444);
  static const Color backgroundColor = Color(0xFFF5F7FB);

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email;
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: backgroundColor,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.directions_car_filled_rounded, color: Color(0xFFFF6B6B)),
            SizedBox(width: 10),
            Text(
              'CarsLot',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Tooltip(
              message: email ?? 'Mi cuenta',
              child: const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xFF263954),
                child: Icon(
                  Icons.person_outline_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth < 600 ? 18 : 32,
            vertical: 24,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHero(context, email),
                  const SizedBox(height: 30),

                  const Text(
                    '¿Qué deseas hacer hoy?',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                      color: navy,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    'Elige cómo quieres comenzar '
                    'tu experiencia en CarsLot.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.blueGrey.shade600,
                    ),
                  ),

                  const SizedBox(height: 22),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final horizontal = constraints.maxWidth >= 700;

                      final buyCard = _ChoiceCard(
                        title: 'Quiero comprar',
                        description:
                            'Explora automóviles, compara opciones '
                            'y encuentra tu próximo vehículo.',
                        icon: Icons.search_rounded,
                        accent: red,
                        iconBackground: const Color(0xFFFFE8E8),
                        buttonText: 'Explorar vehículos',
                        onTap: () {
                          Navigator.of(context)
                              .pushNamed(ProductsOverviewScreen.routeName);
                        },
                      );

                      final sellCard = _ChoiceCard(
                        title: 'Quiero vender',
                        description:
                            'Publica tus vehículos con fotografías '
                            'y administra tus anuncios.',
                        icon: Icons.sell_outlined,
                        accent: navy,
                        iconBackground: const Color(0xFFE8EEF7),
                        buttonText: 'Administrar publicaciones',
                        onTap: () {
                          Navigator.of(context)
                              .pushNamed(UserProductsScreen.routeName);
                        },
                      );

                      if (horizontal) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: buyCard),
                            const SizedBox(width: 18),
                            Expanded(child: sellCard),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          buyCard,
                          const SizedBox(height: 16),
                          sellCard,
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 30),

                  _buildBottomInfo(),

                  const SizedBox(height: 28),

                  const Center(
                    child: Text(
                      'CarsLot  •  Tu próximo auto comienza aquí',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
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

  Widget _buildHero(BuildContext context, String? email) {
    final compact = MediaQuery.sizeOf(context).width < 480;

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.16),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'images/back.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const ColoredBox(color: navy);
              },
            ),
          ),

          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    navy.withValues(alpha: 0.97),
                    navy.withValues(alpha: 0.89),
                    navy.withValues(alpha: 0.56),
                  ],
                ),
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.all(compact ? 24 : 38),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_outlined,
                        color: Color(0xFFFFB4B4),
                        size: 16,
                      ),
                      SizedBox(width: 7),
                      Text(
                        'BIENVENIDO A CARSLOT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                Text(
                  'El siguiente paso\n'
                  'lo eliges tú.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 32 : 42,
                    fontWeight: FontWeight.w900,
                    height: 1.14,
                    letterSpacing: -1.2,
                  ),
                ),

                const SizedBox(height: 15),

                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 470),
                  child: const Text(
                    'Compra el auto que siempre quisiste '
                    'o encuentra al próximo dueño del tuyo.',
                    style: TextStyle(
                      color: Color(0xFFDBE4F0),
                      fontSize: 15,
                      height: 1.55,
                    ),
                  ),
                ),

                if (email != null) ...[
                  const SizedBox(height: 23),
                  Row(
                    children: [
                      const Icon(
                        Icons.account_circle_outlined,
                        color: Color(0xFFFFB4B4),
                        size: 17,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          email,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFE2E8F0),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEBF0F7),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        children: [
          Icon(Icons.tips_and_updates_outlined, color: navy, size: 25),
          SizedBox(width: 13),
          Expanded(
            child: Text(
              'Puedes comprar y vender con la misma cuenta. '
              'Cambia de sección cuando lo necesites.',
              style: TextStyle(color: navy, fontSize: 13, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
    required this.iconBackground,
    required this.buttonText,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color accent;
  final Color iconBackground;
  final String buttonText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(23),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(23),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(23),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE6EBF2)),
            borderRadius: BorderRadius.circular(23),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Icon(icon, color: accent, size: 34),
              ),

              const SizedBox(height: 23),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: HomeScreen.navy,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 9),

              Text(
                description,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 14,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 26),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        buttonText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 19,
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
}
