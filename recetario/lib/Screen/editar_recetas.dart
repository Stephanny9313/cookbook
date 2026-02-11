import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recetario/models/recipe_models.dart';
import 'package:recetario/provider/recipes_provider.dart';

//Esta pantalla permite editar una receta existente.
//Se utiliza un formulario para capturar los cambios y actualizarlos en la base de datos.
class EditRecipeScreen extends StatefulWidget {
  final Recipe recipe;

  const EditRecipeScreen({super.key, required this.recipe});

  @override
  State<EditRecipeScreen> createState() => _EditRecipeScreenState();
}
/// Esta clase representa el estado de la pantalla de edición de recetas
class _EditRecipeScreenState extends State<EditRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _autorController;
  late TextEditingController _imagenURLController;
  late TextEditingController _ingredientesController;
  late TextEditingController _preparacionController;

/// Inicializa los controladores de texto con los valores actuales de la receta
  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.recipe.nombre);
    _autorController = TextEditingController(text: widget.recipe.autor);
    _imagenURLController = TextEditingController(text: widget.recipe.imagenURL);
    _ingredientesController = TextEditingController(
      text: widget.recipe.ingredientes.join(', '),
    );
    _preparacionController = TextEditingController(
      text: widget.recipe.preparacion.join('. '),
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _autorController.dispose();
    _imagenURLController.dispose();
    _ingredientesController.dispose();
    _preparacionController.dispose();
    super.dispose();
  }

  Future<void> _guardarCambios() async {
    if (_formKey.currentState!.validate()) {
      final recetaActualizada = Recipe(
        id: widget.recipe.id,
        nombre: _nombreController.text,
        autor: _autorController.text,
        imagenURL: _imagenURLController.text,
        ingredientes: _ingredientesController.text
            .split(',')
            .map((e) => e.trim())
            .toList(),
        preparacion: _preparacionController.text
            .split('.')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        usuarioId: widget.recipe.usuarioId, // MUY IMPORTANTE
      );

      await Provider.of<RecipesProvider>(
        context,
        listen: false,
      ).updateRecipe(recetaActualizada);

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Receta actualizada')));

      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar receta'),
        backgroundColor: Colors.amber,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (value) =>
                    value!.isEmpty ? 'Este campo es obligatorio' : null,
              ),
              TextFormField(
                controller: _autorController,
                decoration: const InputDecoration(labelText: 'Autor'),
              ),
              TextFormField(
                controller: _imagenURLController,
                decoration: const InputDecoration(
                  labelText: 'URL de la imagen',
                ),
              ),
              TextFormField(
                controller: _ingredientesController,
                decoration: const InputDecoration(
                  labelText: 'Ingredientes (separados por coma)',
                ),
              ),
              TextFormField(
                controller: _preparacionController,
                decoration: const InputDecoration(
                  labelText: 'Preparación (separada por punto)',
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _guardarCambios,
                child: const Text('Guardar cambios'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
