import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// Assurez-vous que ces imports correspondent à vos fichiers
import 'package:tp7_front/models/absence.dart';
import 'package:tp7_front/services/absence_service.dart';
import 'package:intl/intl.dart';

class AbsenceFormScreen extends StatefulWidget {
  final Map etudiant;
  final VoidCallback onAbsenceAdded;

  const AbsenceFormScreen({
    super.key,
    required this.etudiant,
    required this.onAbsenceAdded,
  });

  @override
  State<AbsenceFormScreen> createState() => _AbsenceFormScreenState();
}

class _AbsenceFormScreenState extends State<AbsenceFormScreen> {
  final AbsenceService service = AbsenceService();
  final Color primaryColor = const Color.fromARGB(255, 58, 183, 106);
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  List matieres = [];
  Map<String, dynamic>? selectedMatiere;

  // Historique des absences
  List<Absence> absencesEtudiant = [];
  bool isAbsencesLoading = true;

  // Filtre par matière (Null = Toutes les matières)
  Map<String, dynamic>? selectedFilterMatiere;

  final String baseUrl = "http://10.0.2.2:8088";

  // Champs du formulaire
  final _dateController = TextEditingController();
  final _nhaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchMatieres();
    _loadAbsencesEtudiant();
  }

  @override
  void dispose() {
    _dateController.dispose();
    _nhaController.dispose();
    super.dispose();
  }

  // --- Helpers ---
  void _showSnack(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  // --- Fonctions de chargement et de filtrage ---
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

  Future<void> _loadAbsencesEtudiant() async {
    setState(() => isAbsencesLoading = true);
    try {
      final nce = widget.etudiant["id"] as int;
      // Nécessite l'implémentation du service.getAbsencesByNce dans absence_service.dart
      final list = await service.getAbsencesByNce(nce);
      setState(() {
        absencesEtudiant = list;
        // Tri par date pour une meilleure lisibilité
        absencesEtudiant.sort((a, b) => b.dateA.compareTo(a.dateA));
      });
    } catch (e) {
      _showSnack("Erreur de chargement des absences : $e");
    } finally {
      setState(() => isAbsencesLoading = false);
    }
  }

  // Propriété calculée pour la liste filtrée
  List<Absence> get filteredAbsences {
    if (selectedFilterMatiere == null ||
        selectedFilterMatiere!['codMat'] == -1) {
      // Si aucun filtre ou 'Toutes' est sélectionné
      return absencesEtudiant;
    }

    final int filterCodMat = selectedFilterMatiere!["codMat"];

    // Filtre la liste des absences par le code matière sélectionné
    return absencesEtudiant
        .where((absence) => absence.codMat == filterCodMat)
        .toList();
  }

  // --- Fonctions d'action (CRUD) ---
  Future<void> _insertAbsence() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedMatiere == null) {
      _showSnack("Veuillez sélectionner une matière.");
      return;
    }

    try {
      final nce = widget.etudiant["id"];
      final codMat = selectedMatiere!["codMat"];
      final nha = int.tryParse(_nhaController.text);

      final abs = Absence(
        codMat: codMat is int ? codMat : int.parse(codMat.toString()),
        nce: nce is int ? nce : int.parse(nce.toString()),
        dateA: _dateController.text,
        nha: nha!,
      );

      await service.insert(abs);
      _clearFields();
      _loadAbsencesEtudiant();
      widget.onAbsenceAdded();
      _showSnack("Absence ajoutée pour ${widget.etudiant['nom']} !");
    } catch (e) {
      _showSnack("Erreur d’ajout : $e");
    }
  }

  Future<void> _deleteAbsence(Absence abs) async {
    try {
      await service.delete(abs);
      _loadAbsencesEtudiant();
      _showSnack("Absence supprimée");
    } catch (e) {
      _showSnack("Erreur de suppression : $e");
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  void _clearFields() {
    setState(() {
      selectedMatiere = null;
    });
    _dateController.clear();
    _nhaController.clear();
  }

  // --- UI Widgets ---
  @override
  Widget build(BuildContext context) {
    final etudiant = widget.etudiant;
    return Scaffold(
      appBar: AppBar(
        title: Text('Absences de ${etudiant['nom']}'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Section 1: Formulaire d'ajout
            _buildAbsenceForm(etudiant),

            const SizedBox(height: 20),
            const Divider(),

            // Section 2: Liste des absences existantes avec filtre
            _buildAbsencesList(),
          ],
        ),
      ),
    );
  }

  Widget _buildAbsenceForm(Map etudiant) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text("Ajouter une nouvelle absence",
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

              // Dropdown Matière (pour l'ajout)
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

              // Date absence
              TextFormField(
                controller: _dateController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Date absence (AAAA-MM-JJ) *',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today, color: primaryColor),
                ),
                onTap: () => _selectDate(context),
                validator: (value) =>
                    value!.isEmpty ? "Date obligatoire" : null,
              ),
              const SizedBox(height: 15),

              // Nombre d'heures
              TextFormField(
                controller: _nhaController,
                decoration: InputDecoration(
                  labelText: 'Nombre d’heures (NHA) *',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(Icons.timelapse, color: primaryColor),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.isEmpty) return 'NHA obligatoire';
                  if (int.tryParse(value) == null || int.parse(value)! <= 0)
                    return 'Nombre invalide';
                  return null;
                },
              ),
              const SizedBox(height: 30),

              // Bouton d'insertion
              ElevatedButton.icon(
                onPressed: _insertAbsence,
                icon: const Icon(Icons.add, size: 24),
                label: const Text('Enregistrer l\'absence',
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

  Widget _buildAbsencesList() {
    // Calcul du total
    int totalGlobal = absencesEtudiant.fold(0, (sum, a) => sum + a.nha);

    int totalMatiere = 0;
    if (selectedFilterMatiere != null) {
      totalMatiere = absencesEtudiant
          .where((a) => a.codMat == selectedFilterMatiere!['codMat'])
          .fold(0, (sum, a) => sum + a.nha);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Titre
        Text(
          'Historique des absences (${filteredAbsences.length})',
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor),
        ),
        const SizedBox(height: 10),

        // Dropdown filtre par matière
        _buildMatiereFilter(),
        const SizedBox(height: 10),

        // Affichage du total
        Text(
          selectedFilterMatiere == null
              ? 'Total absences (heures) : $totalGlobal'
              : 'Total absences pour ${selectedFilterMatiere!['intMat']} : $totalMatiere',
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
        ),
        const SizedBox(height: 10),

        // Liste des absences
        isAbsencesLoading
            ? Center(child: CircularProgressIndicator(color: primaryColor))
            : filteredAbsences.isEmpty
                ? Center(
                    child: Text(selectedFilterMatiere == null
                        ? 'Aucune absence enregistrée pour cet étudiant.'
                        : 'Aucune absence trouvée pour cette matière.'),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredAbsences.length,
                    itemBuilder: (context, index) {
                      final a = filteredAbsences[index];

                      // Nom de la matière
                      final matiereNom = matieres.firstWhere(
                          (m) => m['codMat'] == a.codMat,
                          orElse: () =>
                              {'intMat': 'Code: ${a.codMat}'})['intMat'];

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: primaryColor.withOpacity(0.1),
                            child: Text('${a.nha}h',
                                style: TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.bold)),
                          ),
                          title: Text(
                            '$matiereNom',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('Date: ${a.dateA}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            onPressed: () => _deleteAbsence(a),
                          ),
                        ),
                      );
                    },
                  ),
      ],
    );
  }

  // absence_form_screen.dart (CORRECTION DANS _buildMatiereFilter)

  Widget _buildMatiereFilter() {
    // 1. Liste des options (L'option "Toutes les matières" sera à codMat: -1)
    final List<Map<String, dynamic>?> filterOptions = [
      {'codMat': -1, 'intMat': 'Toutes les matières'}
    ];
    filterOptions.addAll(matieres.cast<Map<String, dynamic>>());

    // 2. Détermine la valeur actuellement sélectionnée
    // Si selectedFilterMatiere est null (pour "Toutes"),
    // on utilise l'objet factice {codMat: -1} pour la valeur initiale du Dropdown.
    // SINON, on utilise l'objet de matière sélectionnée.
    final currentValue = selectedFilterMatiere ??
        filterOptions.firstWhere((m) => m!['codMat'] == -1,
            orElse: () => filterOptions.first);

    return DropdownButtonFormField<Map<String, dynamic>?>(
      decoration: const InputDecoration(
        labelText: "Filtrer par matière",
        border: OutlineInputBorder(),
      ),
      // 3. IMPORTANT : La valeur du Dropdown doit être l'objet lui-même.
      // Si selectedFilterMatiere est null, on utilise l'objet factice pour l'affichage.
      // Sinon, on utilise la Map de la matière.
      value: selectedFilterMatiere ??
          filterOptions.firstWhere((m) => m!['codMat'] == -1,
              orElse: () => filterOptions.first),

      // 4. Construction des items
      items: filterOptions.map<DropdownMenuItem<Map<String, dynamic>?>>((m) {
        return DropdownMenuItem(
          // La valeur du DropdownMenuItem DOIT être l'objet lui-même.
          // Flutter se chargera de trouver la correspondance.
          value: m,
          child: Text(m!['intMat'] ?? 'Matière inconnue'),
        );
      }).toList(),

      onChanged: (value) {
        setState(() {
          // 5. La variable d'état DOIT être réglée sur null si on choisit codMat: -1
          // Cela permet à 'filteredAbsences' de retourner toutes les absences.
          selectedFilterMatiere =
              (value != null && value['codMat'] == -1) ? null : value;
        });
      },
    );
  }
}
