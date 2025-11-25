import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/note.dart';
import '../services/note_api_service.dart';

class NoteFormScreen extends StatefulWidget {
  final Map etudiant;
  final VoidCallback onNoteAdded;

  const NoteFormScreen({
    super.key,
    required this.etudiant,
    required this.onNoteAdded,
  });

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final NoteApiService service = NoteApiService();
  final Color primaryColor = const Color.fromARGB(255, 58, 183, 106);
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  List matieres = [];
  Map<String, dynamic>? selectedMatiere;

  // Historique des notes
  List<Note> notesEtudiant = [];
  bool isNotesLoading = true;

  // Filtre par matière (Null = Toutes les matières)
  Map<String, dynamic>? selectedFilterMatiere;

  final String baseUrl = "http://10.0.2.2:8088";

  // Champ de formulaire
  double? valeurNote;

  @override
  void initState() {
    super.initState();
    _fetchMatieres();
    _loadNotesEtudiant();
  }

  void _showSnack(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _fetchMatieres() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/matieres"));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          matieres = data;
        });
      }
    } catch (e) {
      _showSnack("Erreur chargement matières : $e");
    }
  }

  Future<void> _loadNotesEtudiant() async {
    setState(() => isNotesLoading = true);
    try {
      final nce = widget.etudiant["id"] as int;
      final list = await service.getNotesByNce(nce);
      setState(() {
        notesEtudiant = list;
      });
    } catch (e) {
      _showSnack("Erreur de chargement des notes : $e");
    } finally {
      setState(() => isNotesLoading = false);
    }
  }

  List<Note> get filteredNotes {
    if (selectedFilterMatiere == null ||
        selectedFilterMatiere!['codMat'] == -1) {
      return notesEtudiant;
    }

    final int filterCodMat = selectedFilterMatiere!["codMat"];
    return notesEtudiant.where((note) => note.codMat == filterCodMat).toList();
  }

  Future<void> _insertNote() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedMatiere == null) {
      _showSnack("Veuillez sélectionner une matière.");
      return;
    }

    try {
      final nce = widget.etudiant["id"];
      final codMat = selectedMatiere!["codMat"];

      // DEBUG: Vérifiez les valeurs
      print("=== DEBUG ===");
      print("NCE: $nce (type: ${nce.runtimeType})");
      print("codMat: $codMat (type: ${codMat.runtimeType})");
      print("valeurNote: $valeurNote");
      print("=============");

      // Validation côté client
      if (nce == null) {
        _showSnack("Erreur: ID étudiant manquant");
        return;
      }
      if (codMat == null) {
        _showSnack("Erreur: ID matière manquant");
        return;
      }
      if (valeurNote == null) {
        _showSnack("Erreur: Valeur de note manquante");
        return;
      }

      final note = Note(
        nce: nce,
        codMat: codMat,
        valeurNote: valeurNote!,
      );

      await service.insert(note);
      _loadNotesEtudiant();
      widget.onNoteAdded();
      _showSnack("Note ajoutée pour ${widget.etudiant['nom']} !");
    } catch (e) {
      _showSnack("Erreur d'ajout : $e");
      print("Erreur détaillée: $e");
    }
  }

  Future<void> _deleteNote(Note note) async {
    try {
      await service.delete(note);
      _loadNotesEtudiant();
      _showSnack("Note supprimée");
    } catch (e) {
      _showSnack("Erreur de suppression : $e");
    }
  }

  Future<void> _editNoteDialog(Note note) async {
    double? newValue = note.valeurNote;
    final TextEditingController controller =
        TextEditingController(text: newValue.toString());

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Modifier la Note"),
        content: TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          onChanged: (v) => newValue = double.tryParse(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (newValue != null && newValue != note.valeurNote) {
                try {
                  await service.update(Note(
                    nce: note.nce,
                    codMat: note.codMat,
                    valeurNote: newValue!,
                  ));
                  Navigator.pop(ctx);
                  _loadNotesEtudiant();
                  _showSnack("Note modifiée avec succès");
                } catch (e) {
                  _showSnack("Erreur lors de la modification: $e");
                }
              } else {
                Navigator.pop(ctx);
              }
            },
            child: const Text("Enregistrer"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final etudiant = widget.etudiant;

    return Scaffold(
      appBar: AppBar(
        title: Text('Notes de ${etudiant['nom']}'),
        backgroundColor: primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildNoteForm(etudiant),
            const SizedBox(height: 20),
            const Divider(),
            _buildNotesList(),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteForm(Map etudiant) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text("Ajouter une nouvelle note",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: primaryColor)),
              ListTile(
                leading: Icon(Icons.person, color: primaryColor, size: 40),
                title: Text("${etudiant['prenom']} ${etudiant['nom']}",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                    "NCE: ${etudiant['id']} | Classe: ${etudiant['classe']?['nomClass'] ?? 'N/A'}"),
              ),
              const Divider(),
              const SizedBox(height: 10),
              DropdownButtonFormField<Map<String, dynamic>>(
                decoration: InputDecoration(
                  labelText: "Sélectionner matière *",
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(Icons.book, color: primaryColor),
                ),
                value: selectedMatiere,
                items:
                    matieres.map<DropdownMenuItem<Map<String, dynamic>>>((m) {
                  return DropdownMenuItem(
                    value: m,
                    child: Text(m['intMat'] ?? 'Matière inconnue'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedMatiere = value;
                  });
                },
                validator: (value) =>
                    value == null ? "Sélection obligatoire" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Valeur de la note *',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(Icons.score, color: primaryColor),
                ),
                keyboardType: TextInputType.number,
                onChanged: (v) => valeurNote = double.tryParse(v),
                validator: (value) =>
                    value == null || double.tryParse(value) == null
                        ? "Entrez un nombre"
                        : null,
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: _insertNote,
                icon: const Icon(Icons.add, size: 24),
                label: const Text('Enregistrer la note',
                    style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotesList() {
    // Calcul du total
    double totalGlobal = notesEtudiant.fold(0, (sum, n) => sum + n.valeurNote);

    double totalMatiere = 0;
    if (selectedFilterMatiere != null) {
      totalMatiere = notesEtudiant
          .where((n) => n.codMat == selectedFilterMatiere!['codMat'])
          .fold(0, (sum, n) => sum + n.valeurNote);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Historique des notes (${filteredNotes.length})',
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor),
        ),
        const SizedBox(height: 10),
        _buildMatiereFilter(),
        const SizedBox(height: 10),
        Text(
          selectedFilterMatiere == null
              ? 'Total notes : $totalGlobal'
              : 'Total pour ${selectedFilterMatiere!['intMat']} : $totalMatiere',
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
        ),
        const SizedBox(height: 10),
        isNotesLoading
            ? Center(child: CircularProgressIndicator(color: primaryColor))
            : filteredNotes.isEmpty
                ? Center(
                    child: Text(selectedFilterMatiere == null
                        ? 'Aucune note enregistrée pour cet étudiant.'
                        : 'Aucune note trouvée pour cette matière.'),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredNotes.length,
                    itemBuilder: (context, index) {
                      final n = filteredNotes[index];

                      final matiereNom = matieres.firstWhere(
                          (m) => m['codMat'] == n.codMat,
                          orElse: () =>
                              {'intMat': 'Code: ${n.codMat}'})['intMat'];

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: primaryColor.withOpacity(0.1),
                            child: Text('${n.valeurNote}',
                                style: TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.bold)),
                          ),
                          title: Text(
                            '$matiereNom',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Colors.orange),
                                onPressed: () => _editNoteDialog(n),
                              ),
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteNote(n),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ],
    );
  }

  Widget _buildMatiereFilter() {
    final List<Map<String, dynamic>?> filterOptions = [
      {'codMat': -1, 'intMat': 'Toutes les matières'}
    ];
    filterOptions.addAll(matieres.cast<Map<String, dynamic>>());

    final currentValue = selectedFilterMatiere ??
        filterOptions.firstWhere((m) => m!['codMat'] == -1,
            orElse: () => filterOptions.first);

    return DropdownButtonFormField<Map<String, dynamic>?>(
      decoration: const InputDecoration(
        labelText: "Filtrer par matière",
        border: OutlineInputBorder(),
      ),
      value: currentValue,
      items: filterOptions.map<DropdownMenuItem<Map<String, dynamic>?>>((m) {
        return DropdownMenuItem(
          value: m,
          child: Text(m!['intMat'] ?? 'Matière inconnue'),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedFilterMatiere =
              (value != null && value['codMat'] == -1) ? null : value;
        });
      },
    );
  }
}
