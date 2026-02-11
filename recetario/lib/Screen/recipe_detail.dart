import 'package:flutter/material.dart';
import 'package:recetario/models/recipe_models.dart';
import 'package:recetario/provider/recipes_provider.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:recetario/Screen/recipebook.dart';
import 'package:recetario/Screen/favoritos.dart';
import 'package:recetario/Screen/editar_recetas.dart';

/// Esta pantalla muestra los detalles de una receta específica
class RecipeDetail extends StatefulWidget {
  final Recipe recipesDate;
  const RecipeDetail({super.key, required this.recipesDate});

  @override
  _RecipeDetailState createState() => _RecipeDetailState();
}

class _RecipeDetailState extends State<RecipeDetail>
    with SingleTickerProviderStateMixin {
  bool isFavorito = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  late Recipe receta;

  @override
  void initState() {
    super.initState();
    receta = widget.recipesDate;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _controller.reverse();
          }
        }),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    isFavorito = Provider.of<RecipesProvider>(
      context,
      listen: false,
    ).favoritoRecipe.contains(widget.recipesDate);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _deleteRecipe(String recipeId) async {
    final provider = Provider.of<RecipesProvider>(context, listen: false);
    await provider.deleteRecipe(recipeId);

    // Guardar los cambios después de eliminar
    await provider.toggleFavoritosStatus(widget.recipesDate);
  }

  void _confirmDelete(String recipeId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar receta'),
        content: const Text(
          '¿Estás seguro de que quieres eliminar esta receta?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              _deleteRecipe(recipeId)
                  .then((_) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Receta eliminada.")),
                    );
                    Navigator.of(ctx).pop();
                  })
                  .catchError((e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Error al eliminar receta: $e")),
                    );
                  });
            },
            child: const Text('Eliminar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
            },
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: Text(receta.nombre),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF665144)),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Color(0xFF665144)),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditRecipeScreen(recipe: receta),
                ),
              );

              if (result == true) {
                final provider = Provider.of<RecipesProvider>(
                  context,
                  listen: false,
                );
                final recetaActualizada = await provider.fetchRecipeById(
                  receta.id!,
                );

                if (recetaActualizada != null) {
                  setState(() {
                    receta = recetaActualizada;
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Receta actualizada desde Firebase'),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No se pudo recargar la receta'),
                    ),
                  );
                }
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Color(0xFF665144)),
            onPressed: () => _confirmDelete(receta.id!),
          ),
          IconButton(
            onPressed: () async {
              await Provider.of<RecipesProvider>(
                context,
                listen: false,
              ).toggleFavoritosStatus(widget.recipesDate);

              setState(() {
                isFavorito = !isFavorito;
              });
            },
            icon: Icon(
              isFavorito ? Icons.favorite : Icons.favorite_border,
              color: isFavorito ? Colors.red : const Color(0xFF665144),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Imagen
              ClipRRect(
                borderRadius: BorderRadius.circular(15.0),
                child: Image.network(
                  receta.imagenURL,
                  fit: BoxFit.cover,
                  height: 200.0,
                  width: double.infinity,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      return child;
                    } else {
                      return Center(child: CircularProgressIndicator());
                    }
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.error, size: 200);
                  },
                ),
              ),
              const SizedBox(height: 16.0),
              Text(
                receta.nombre,
                style: const TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8.0),
              Text(
                "by ${receta.autor}",
                style: const TextStyle(
                  fontSize: 16.0,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 16.0),
              const Text(
                'Ingredientes:',
                style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.w600),
              ),
              ...receta.ingredientes.map(
                (ingredient) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.circle,
                        color: Colors.orange,
                        size: 12.0,
                      ),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: Text(
                          ingredient,
                          style: const TextStyle(fontSize: 16.0),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8.0),
              const Text(
                'Preparación:',
                style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.w600),
              ),
              ...receta.preparacion.map(
                (step) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Colors.teal,
                        size: 20.0,
                      ),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: Text(
                          step,
                          style: const TextStyle(fontSize: 16.0),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
