import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recetario/Screen/recipe_detail.dart';
import 'package:recetario/models/recipe_models.dart';
import 'package:recetario/provider/recipes_provider.dart';

class FavoritosRecipes extends StatelessWidget {
  const FavoritosRecipes({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF665144), // Fondo elegante en tonos marrones
      body: Consumer<RecipesProvider>(
        builder: (context, recipesProvider, child) {
          final favoritosRecipes = recipesProvider.favoritoRecipe;

          return favoritosRecipes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.favorite_border,
                        size: 80.0,
                        color: Colors.white,
                      ),
                      SizedBox(height: 16.0),
                      Text(
                        'No hay recetas favoritas',
                        style: TextStyle(fontSize: 18.0, color: Colors.white),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: favoritosRecipes.length,
                  itemBuilder: (context, index) {
                    final recipe = favoritosRecipes[index];
                    // Aquí puedes personalizar el diseño de la tarjeta
                    // Cambia ListTile por _RecipesCard.
                    return favoritosRecipesCard(recipe: recipe);
                    // Aquí puedes personalizar el diseño de la tarjeta
                    // Cambia ListTile por _RecipesCard.
                    // Puedes personalizar el diseño de la tarjeta aquí
                  },
                );
        },
      ),
    );
  }
}

class favoritosRecipesCard extends StatelessWidget {
  final Recipe recipe;
  const favoritosRecipesCard({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RecipeDetail(recipesDate: recipe),
          ),
        );
      },
      child: Card(
        child: Container(
          color: Color(0xFF665144),
          width: MediaQuery.of(context).size.width,
          height: 125,
          child: Card(
            child: Row(
              children: <Widget>[
                SizedBox(
                  height: 125,
                  width: 125,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      recipe.imagenURL,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.error, color: Colors.red);
                      },
                    ),
                  ),
                ),
                SizedBox(width: 26),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      recipe.nombre,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontFamily: 'Quicksand',
                      ),
                    ),
                    SizedBox(height: 4),
                    Container(height: 2, width: 75, color: Colors.amber),
                    Text(
                      'By ${recipe.autor}',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 12,
                        fontFamily: 'Quicksand',
                      ),
                    ),
                    SizedBox(height: 4),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
