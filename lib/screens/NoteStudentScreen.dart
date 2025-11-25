import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'note_form_screen.dart';

class NoteStudentScreen extends StatefulWidget {
  final int classeId;
  final String classeNom;

  const NoteStudentScreen({
    super.key,
    required this.classeId,
    required this.classeNom,
  });

  @override
  State<NoteStudentScreen> createState() => _NoteStudentScreenState();
}

class _NoteStudentScreenState extends State<NoteStudentScreen> {
  final String baseUrl = "http://10.0.2.2:8088";
  final Color primaryColor = const Color.fromARGB(255, 58, 183, 106);
  List etudiants = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchEtudiantsByClasse();
  }

  void _showSnack(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _fetchEtudiantsByClasse() async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(
        Uri.parse("$baseUrl/api/etudiants/classe/${widget.classeId}"),
      );
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          etudiants = data;
          etudiants.sort((a, b) => (a["nom"] ?? "").compareTo(b["nom"] ?? ""));
        });
      }
    } catch (e) {
      _showSnack("Erreur de chargement des étudiants : $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _navigateToAbsenceForm(Map etudiant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteFormScreen(
          etudiant: etudiant,
          onNoteAdded: () {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Étudiants de ${widget.classeNom}'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Sélectionnez un étudiant pour enregistrer une absence (${etudiants.length})",
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: primaryColor),
            ),
            const Divider(),
            Expanded(
              child: isLoading
                  ? Center(
                      child: CircularProgressIndicator(color: primaryColor))
                  : etudiants.isEmpty
                      ? const Center(
                          child:
                              Text("Aucun étudiant trouvé dans cette classe."))
                      : ListView.builder(
                          itemCount: etudiants.length,
                          itemBuilder: (context, index) {
                            final e = etudiants[index];
                            return Card(
                              elevation: 2,
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: ListTile(
                                onTap: () => _navigateToAbsenceForm(e),
                                leading: CircleAvatar(
                                  backgroundColor: primaryColor,
                                  child: Text('${e["prenom"][0]}${e["nom"][0]}',
                                      style:
                                          const TextStyle(color: Colors.white)),
                                ),
                                title: Text(
                                    "${e['prenom']} ${e['nom']} (NCE: ${e['id']})",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                subtitle: Text(
                                  "Né le ${e['dateNais'] ?? '?'}, à ${e['lieuNais'] ?? '?'}",
                                ),
                                trailing:
                                    const Icon(Icons.keyboard_arrow_right),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
