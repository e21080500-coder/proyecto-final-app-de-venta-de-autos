import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../screens/home_screen.dart';
import '../screens/nosotros_screen.dart';
import '../screens/products_overview_screen.dart';
import '../screens/user_products_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  static const Color navy = Color(0xFF14213D);
  static const Color red = Color(0xFFEF4444);
  static const Color background = Color(0xFFF5F7FB);

  void _navigate(BuildContext context, String route) {
    final navigator = Navigator.of(context);
    final currentRoute = ModalRoute.of(context)?.settings.name;

    // Cerrar primero el menú lateral.
    navigator.pop();

    if (currentRoute != route) {
      navigator.pushNamed(route);
    }
  }

  void _goHome(BuildContext context) {
    final navigator = Navigator.of(context);

    // Cerrar el Drawer.
    navigator.pop();

    // Ir a HomeScreen y limpiar las pantallas anteriores.
    // No cierra la sesión de Firebase.
    navigator.pushNamedAndRemoveUntil(HomeScreen.routeName, (route) => false);
  }

  Future<void> _logout(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);

    Navigator.of(context).pop();

    try {
      await FirebaseAuth.instance.signOut();
    } catch (error) {
      if (messenger.mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('No se pudo cerrar sesión: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? 'Usuario';

    return Drawer(
      backgroundColor: background,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 25),
              decoration: const BoxDecoration(
                color: navy,
                borderRadius: BorderRadius.only(
                  bottomRight: Radius.circular(26),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Icon(
                      Icons.directions_car_filled_rounded,
                      color: Color(0xFFFF7777),
                      size: 32,
                    ),
                  ),

                  const SizedBox(height: 19),

                  const Text(
                    'CarsLot',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 25,
                      letterSpacing: -0.5,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'Tu espacio para comprar y vender',
                    style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
                  ),

                  const SizedBox(height: 19),

                  Row(
                    children: [
                      const Icon(
                        Icons.account_circle_outlined,
                        size: 18,
                        color: Color(0xFFFFB4B4),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // NUEVA OPCIÓN: regresar a HomeScreen.
            _drawerItem(
              context: context,
              icon: Icons.home_rounded,
              title: 'Ir al inicio',
              subtitle: 'Elegir comprar o vender',
              onTap: () => _goHome(context),
              highlighted: true,
            ),

            const SizedBox(height: 8),

            _drawerItem(
              context: context,
              icon: Icons.search_rounded,
              title: 'Explorar vehículos',
              subtitle: 'Catálogo de automóviles',
              onTap: () => _navigate(context, ProductsOverviewScreen.routeName),
            ),

            _drawerItem(
              context: context,
              icon: Icons.sell_outlined,
              title: 'Mis publicaciones',
              subtitle: 'Administrar mis vehículos',
              onTap: () => _navigate(context, UserProductsScreen.routeName),
            ),

            _drawerItem(
              context: context,
              icon: Icons.info_outline_rounded,
              title: 'Nosotros',
              onTap: () => _navigate(context, NosotrosScreen.routeName),
            ),

            const Spacer(),

            const Divider(indent: 18, endIndent: 18),

            _drawerItem(
              context: context,
              icon: Icons.logout_rounded,
              title: 'Cerrar sesión',
              onTap: () => _logout(context),
              isLogout: true,
            ),

            const Padding(
              padding: EdgeInsets.only(bottom: 17, top: 7),
              child: Text(
                'CarsLot · Flutter',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    String? subtitle,
    bool highlighted = false,
    bool isLogout = false,
  }) {
    final color = isLogout ? red : navy;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: highlighted ? const Color(0xFFFFE7E7) : Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
            child: Row(
              children: [
                Icon(icon, size: 24, color: highlighted ? red : color),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: highlighted ? red : color,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                if (!isLogout)
                  Icon(
                    Icons.chevron_right_rounded,
                    color: highlighted ? red : const Color(0xFF94A3B8),
                    size: 19,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
