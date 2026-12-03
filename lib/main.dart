import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/products.dart';
import 'screens/auth_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/home_screen.dart';
import 'screens/products_overview_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/nosotros_screen.dart';
import 'screens/user_products_screen.dart';
import 'screens/edit_products_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const VentaAutosApp());
}

class VentaAutosApp extends StatelessWidget {
  const VentaAutosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        if (snapshot.hasError) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: Text(
                  'No se pudo comprobar la sesión: ${snapshot.error}',
                ),
              ),
            ),
          );
        }

        final user = snapshot.data;
        final app = MaterialApp(
          key: ValueKey(user?.uid ?? 'sin-sesion'),
          debugShowCheckedModeBanner: false,
          title: 'CarsLot - Venta de Autos',
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
          ),
          home: user == null ? const AuthScreen() : const WelcomeScreen(),
          routes: user == null
              ? <String, WidgetBuilder>{}
              : {
                  HomeScreen.routeName: (context) => const HomeScreen(),
                  ProductsOverviewScreen.routeName: (context) =>
                      const ProductsOverviewScreen(),
                  ProductDetailScreen.routeName: (context) =>
                      const ProductDetailScreen(),
                  NosotrosScreen.routeName: (context) => const NosotrosScreen(),
                  UserProductsScreen.routeName: (context) =>
                      const UserProductsScreen(),
                  EditProductsScreen.routeName: (context) =>
                      const EditProductsScreen(),
                },
        );

        if (user == null) return app;

        // Solo cargamos los vehículos después del inicio de sesión.
        // Cada usuario obtiene una nueva instancia de Products.
        return ChangeNotifierProvider<Products>(
          key: ValueKey('products-${user.uid}'),
          create: (_) => Products()..loadProducts(),
          lazy: false,
          child: app,
        );
      },
    );
  }
}
