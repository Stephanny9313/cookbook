import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recetario/models/recipe_models.dart';
import 'package:recetario/provider/recipes_provider.dart';
import 'package:recetario/Screen/recipe_detail.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:recetario/Screen/editar_recetas.dart';


/// Esta pantalla muestra una lista de recetas y permite agregar nuevas recetas
class HomeRecetas extends StatefulWidget {
  const HomeRecetas({super.key});

  @override
  _HomeRecetasState createState() => _HomeRecetasState();
}

class _HomeRecetasState extends State<HomeRecetas> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        Provider.of<RecipesProvider>(
          context,
          listen: false,
        ).fetchUserRecipes(user.uid);
      }
    });
  }

  Future<void> _showBottom(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: 500.0),
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  padding: EdgeInsets.all(8),
                  color: Colors.white,
                  child: const AgregarRecetaScreen(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildRecipesCard(BuildContext context, Recipe recipe) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RecipeDetail(recipesDate: recipe),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Container(
          color: Colors.white,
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
                const SizedBox(width: 26),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      recipe.nombre,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontFamily: 'Quicksand',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(height: 2, width: 75, color: Colors.amber),
                    Text(
                      'By ${recipe.autor}',
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 12,
                        fontFamily: 'Quicksand',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recipesProvider = Provider.of<RecipesProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF665144),
      body: recipesProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : recipesProvider.recipes.isEmpty
          ? const Center(child: Text('No hay recetas disponibles'))
          : ListView.builder(
              itemCount: recipesProvider.recipes.length,
              itemBuilder: (context, index) {
                final recipe = recipesProvider.recipes[index];
                return buildRecipesCard(context, recipe);
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        child: const Icon(Icons.add, color: Color(0xFF665144)),
        onPressed: () {
          _showBottom(context);
        },
      ),
    );
  }
} //étodo para mostrar el cuadro de diálogo de agregar receta.

// Función para mostrar el cuadro de dialogo.

class AgregarRecetaScreen extends StatefulWidget {
  const AgregarRecetaScreen({Key? key}) : super(key: key);

  @override
  AgregarRecetaScreenState createState() => AgregarRecetaScreenState();
}

class AgregarRecetaScreenState extends State<AgregarRecetaScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _autorController = TextEditingController();
  final TextEditingController _imagenURLController = TextEditingController();
  final TextEditingController _ingredientesController = TextEditingController();
  final TextEditingController _preparacionController = TextEditingController();

  void _limpiarFormulario() {
    _nombreController.clear();
    _autorController.clear();
    _imagenURLController.clear();
    _ingredientesController.clear();
    _preparacionController.clear();
  }

  Future<void> _guardarReceta() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('❌ Usuario no autenticado')));
      return;
    }

    final nuevaReceta = Recipe(
      id: '',
      nombre: _nombreController.text.trim(),
      autor: _autorController.text.trim(),
      imagenURL: _imagenURLController.text.trim(),
      ingredientes: _ingredientesController.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      preparacion: _preparacionController.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      usuarioId: user.uid,
    );

    try {
      await Provider.of<RecipesProvider>(
        context,
        listen: false,
      ).addRecipe(nuevaReceta);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Receta agregada exitosamente')),
      );
      Navigator.of(context).pop(); // Cierra el modal
      _limpiarFormulario();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Error al agregar la receta')),
      );
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: Colors.amber,
            fontSize: 16,
            fontFamily: 'Quicksand',
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.amber, width: 1),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agregar Receta')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildTextField(
                    label: 'Nombre de la receta',
                    controller: _nombreController,
                    validator: (value) =>
                        value!.isEmpty ? 'Campo requerido' : null,
                  ),
                  _buildTextField(
                    label: 'Autor',
                    controller: _autorController,
                    validator: (value) =>
                        value!.isEmpty ? 'Campo requerido' : null,
                  ),
                  _buildTextField(
                    label: 'URL de imagen (opcional)',
                    controller: _imagenURLController,
                    validator: (value) {
                      if (value != null &&
                          value.isNotEmpty &&
                          !Uri.tryParse(value)!.isAbsolute == true) {
                        return 'Ingresa una URL válida';
                      }
                      return null;
                    },
                  ),
                  _buildTextField(
                    label: 'Ingredientes (uno por línea)',
                    controller: _ingredientesController,
                    maxLines: 5,
                    validator: (value) =>
                        value!.isEmpty ? 'Campo requerido' : null,
                  ),
                  _buildTextField(
                    label: 'Preparación (uno por línea)',
                    controller: _preparacionController,
                    maxLines: 5,
                    validator: (value) =>
                        value!.isEmpty ? 'Campo requerido' : null,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _guardarReceta,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: const Color(0xFF665144),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Guardar Receta'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
