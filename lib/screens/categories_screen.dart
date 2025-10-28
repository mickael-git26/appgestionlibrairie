import 'package:flutter/material.dart';
import '../db_helper.dart';
import 'livres_screen.dart';

class CategoriesScreen extends StatefulWidget {
  @override
  _CategoriesScreenState createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final DBHelper dbHelper = DBHelper();
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> categories = [];
  int? _editingId; // 🔹 ID de la catégorie en cours d'édition

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  void _loadCategories() async {
    final data = await dbHelper.getCategories();
    setState(() => categories = data);
  }

  void _addOrUpdateCategory() async {
    if (_controller.text.isEmpty) return;

    if (_editingId == null) {
      // 🔹 Ajout
      await dbHelper.insertCategorie(_controller.text);
    } else {
      // 🔹 Modification
      await dbHelper.updateCategorie(_editingId!, _controller.text);
      _editingId = null;
    }

    _controller.clear();
    _loadCategories();
  }

  void _deleteCategory(int id) async {
    await dbHelper.deleteCategorie(id);
    _loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Catégories de livres')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: _editingId == null
                    ? 'Nom de la catégorie'
                    : 'Modifier la catégorie',
                suffixIcon: IconButton(
                  icon: Icon(Icons.save),
                  onPressed: _addOrUpdateCategory,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                return ListTile(
                  title: Text(cat['nom']),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LivresScreen(
                        categorieId: cat['id'],
                        categorieNom: cat['nom'],
                      ),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () {
                          // 🔹 Pré-remplit le champ et prépare la modif
                          _controller.text = cat['nom'];
                          setState(() {
                            _editingId = cat['id'];
                          });
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteCategory(cat['id']),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
