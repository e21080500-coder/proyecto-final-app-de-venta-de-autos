import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/products.dart';
import 'screens/welcome_screen.dart';
import 'screens/home_screen.dart';
import 'screens/products_overview_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/nosotros_screen.dart';
import 'screens/user_products_screen.dart';
import 'screens/edit_products_screen.dart';

import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const VentaAutosApp());
}

class VentaAutosApp extends StatelessWidget {
  const VentaAutosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<Products>(
      create: (context) => Products()..loadProducts(),

      child: MaterialApp(
        debugShowCheckedModeBanner: false,

        title: 'CarsLot - Venta de Autos',

        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        ),

        home: const WelcomeScreen(),

        routes: {
          HomeScreen.routeName: (context) => const HomeScreen(),

          ProductsOverviewScreen.routeName: (context) =>
              const ProductsOverviewScreen(),

          ProductDetailScreen.routeName: (context) =>
              const ProductDetailScreen(),

          NosotrosScreen.routeName: (context) => const NosotrosScreen(),

          UserProductsScreen.routeName: (context) => const UserProductsScreen(),

          EditProductsScreen.routeName: (context) => const EditProductsScreen(),
        },
      ),
    );
  }
}
