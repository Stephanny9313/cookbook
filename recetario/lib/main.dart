import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive/hive.dart';

import 'package:recetario/Screen/eliminar_recetas.dart';

import 'package:recetario/Screen/recipebook.dart';
import 'package:recetario/Screen/favoritos.dart';
import 'package:recetario/Screen/recipe_detail.dart';

import 'package:recetario/pages/login.dart';
import 'package:recetario/pages/register.dart';
import 'package:recetario/provider/recipes_provider.dart';
import 'package:recetario/models/recipe_models.dart';



/// Importa Firebase y Firestore
/// Importa el paquete de Firebase para la inicialización y Firestore para la base de datos
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await Hive.initFlutter();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => RecipesProvider())],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Recetario',
        initialRoute: '/',
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/':
              return MaterialPageRoute(builder: (_) => const HomeScreen());
            case '/register':
              return MaterialPageRoute(builder: (_) => RegisterScreen());
            case '/login':
              return MaterialPageRoute(builder: (_) => const Login());
            case '/recipebook':
              return MaterialPageRoute(builder: (_) => RecipeBook());
            case '/favoritos':
              return MaterialPageRoute(
                builder: (_) => const FavoritosRecipes(),
              );
            case '/recipeDetail':
              final recipe = settings.arguments as Recipe;
              return MaterialPageRoute(
                builder: (_) => RecipeDetail(recipesDate: recipe),
              );
            case '/editarReceta':
              final recipe = settings.arguments as Recipe;
              return MaterialPageRoute(builder: (_) => EliminarRecetas());

            default:
              return MaterialPageRoute(
                builder: (_) => Scaffold(
                  body: Center(
                    child: Text('Ruta no encontrada: ${settings.name}'),
                  ),
                ),
              );
          }
        },
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text('Bienvenido al Recetario'),
        centerTitle: true,
      ),
      body: Container(
        color: const Color(0xFF665144), // Fondo café
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            // 👋 Texto de bienvenida
            const Text(
              'Bienvenido al Recetario',
              style: TextStyle(
                fontSize: 26,
                color: Colors.amber,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            // 📷 Logo
            Image.asset(
              'assets/logo.jpg',
              width: 300,
              height: 300,
              fit: BoxFit.contain,
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/register');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber, // Fondo blanco
                foregroundColor: Color(0xFF665144), // Texto café oscuro
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Registrarse'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/login');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Color(0xFF665144),
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Iniciar sesión'),
            ),
          ],
        ),
      ),
    );
  }
}
