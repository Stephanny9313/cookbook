import 'package:flutter/material.dart';
import 'package:recetario/models/recipe_models.dart';
import 'package:provider/provider.dart'; 
import 'package:recetario/provider/recipes_provider.dart';
import 'package:recetario/Screen/recipe_detail.dart';
import 'package:recetario/Screen/recipebook.dart';
import 'package:recetario/Screen/home_recetas.dart';
import 'package:recetario/Screen/favoritos.dart';
import 'package:recetario/Screen/editar_recetas.dart';

   

class EliminarRecetas extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final recipesProvider = Provider.of<RecipesProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text("Eliminar Recetas")),
      body: ListView.builder(
        itemCount: recipesProvider.recipes.length,
        itemBuilder: (context, index) {
          final recipe = recipesProvider.recipes[index];
          return ListTile(
            title: Text(recipe.nombre),
            trailing: IconButton(
              icon: Icon(Icons.delete),
              onPressed: () async {
                try {
                  // Llamar al método delete con la receta que se quiere eliminar
                  await recipesProvider.deleteRecipe(recipe.id!);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text("Receta eliminada temporalmente."),
                  ));
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text("Error al eliminar receta: $e"),
                  ));
                }
              },
            ),
          );
        },
      ),
    );
  }
}