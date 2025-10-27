import 'package:flutter/material.dart';
import '../db_helper.dart';

class LivresScreen extends StatefulWidget {
  final int categorieId;
  final String categorieNom;

  LivresScreen({required this.categorieId, required this.categorieNom});

  @override
  _LivresScreenState createState() => _LivresScreenState();
}

class _LivresScreenState extends State<LivresScreen> {
  final DBHelper dbHelper = DBHelper();
  final TextEditingController titreCtrl = TextEditingController();
  final TextEditingController auteurCtrl = TextEditingController();
  List<Map<String, dynamic>> livres = [];

  @override
  void initState() {
    super.initState();
    _loadLivres();
  }

  void _loadLivres() async {
    final data = await dbHelper.getLivres(widget.categorieId);
    setState(() => livres = data);
  }

  void _addOrUpdateLivre({int? id}) async {
    if (titreCtrl.text.isEmpty || auteurCtrl.text.isEmpty) return;

    if (id == null) {
      await dbHelper.insertLivre(titreCtrl.text, auteurCtrl.text, widget.categorieId);
    } else {
      await dbHelper.updateLivre(id, titreCtrl.text, auteurCtrl.text);
    }

    titreCtrl.clear();
    auteurCtrl.clear();
    _loadLivres();
  }

  void _deleteLivre(int id) async {
    await dbHelper.deleteLivre(id);
    _loadLivres();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Livres : ${widget.categorieNom}')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8),
            child: Column(
              children: [
                TextField(controller: titreCtrl, decoration: InputDecoration(labelText: 'Titre')),
                TextField(controller: auteurCtrl, decoration: InputDecoration(labelText: 'Auteur')),
                ElevatedButton(onPressed: () => _addOrUpdateLivre(), child: Text('Ajouter / Modifier')),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: livres.length,
              itemBuilder: (context, index) {
                final livre = livres[index];
                return ListTile(
                  title: Text('${livre['titre']}'),
                  subtitle: Text('Auteur : ${livre['auteur']}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                          icon: Icon(Icons.edit),
                          onPressed: () {
                            titreCtrl.text = livre['titre'];
                            auteurCtrl.text = livre['auteur'];
                            _addOrUpdateLivre(id: livre['id']);
                          }),
                      IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteLivre(livre['id'])),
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
