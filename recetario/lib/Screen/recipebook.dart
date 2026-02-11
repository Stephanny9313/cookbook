import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recetario/provider/recipes_provider.dart';
import 'package:recetario/Screen/home_recetas.dart';
import 'package:recetario/Screen/favoritos.dart';
import 'package:recetario/Screen/recipe_detail.dart';
import 'package:recetario/Screen/editar_recetas.dart';
import 'package:firebase_auth/firebase_auth.dart';


void main() {
  runApp(const Recetas());
}
/// Esta clase representa la aplicación principal de recetas
/// y contiene la configuración de la barra de navegación y las pestañas.
class Recetas extends StatelessWidget {
  const Recetas({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => RecipesProvider())],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Recetas',
        home: const RecipeBook(),
      ),
    );
  }
}

class RecipeBook extends StatelessWidget {
  const RecipeBook({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.amber,
          title: const Text('Recetas', style: TextStyle(color: Colors.black)),
          centerTitle: true,
          bottom: const TabBar(
            indicatorColor: Colors.amber,
            labelColor: Color(0xFF665144),
            unselectedLabelColor: Color(0xFF665144),
            tabs: [
              Tab(icon: Icon(Icons.home), text: 'Home'),
              Tab(icon: Icon(Icons.favorite), text: 'Favoritos'),
            ],
          ),
        ),
        body: TabBarView(
          children: [HomeRecetas(), FavoritosRecipes()],

        ),
      ),
    );
  }
}
