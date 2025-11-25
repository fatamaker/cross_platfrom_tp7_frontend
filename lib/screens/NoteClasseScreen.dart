import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tp7_front/screens/NoteStudentScreen.dart';

class NoteClasseScreen extends StatefulWidget {
  final int depId;
  final String depNom;

  const NoteClasseScreen({
    super.key,
    required this.depId,
    required this.depNom,
  });

  @override
  State<NoteClasseScreen> createState() => _NoteClasseScreenState();
}

class _NoteClasseScreenState extends State<NoteClasseScreen> {
  final String baseUrl = "http://10.0.2.2:8088";
  final Color primaryColor = const Color.fromARGB(255, 58, 183, 106);
  List classes = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchClasses();
  }

  void _showSnack(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _fetchClasses() async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/classes"));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          classes = data;
          classes.sort(
              (a, b) => (a["nomClass"] ?? "").compareTo(b["nomClass"] ?? ""));
        });
      }
    } catch (e) {
      _showSnack("Erreur de chargement des classes : $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _navigateToEtudiantList(Map classe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteStudentScreen(
          classeId: classe["id"],
          classeNom: classe["nomClass"],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sélectionner une Classe'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Classes disponibles (${classes.length})",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primaryColor),
            ),
            const Divider(),
            Expanded(
              child: isLoading
                  ? Center(
                      child: CircularProgressIndicator(color: primaryColor))
                  : classes.isEmpty
                      ? const Center(child: Text("Aucune classe disponible."))
                      : ListView.builder(
                          itemCount: classes.length,
                          itemBuilder: (context, index) {
                            final c = classes[index];
                            return Card(
                              elevation: 2,
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: ListTile(
                                onTap: () => _navigateToEtudiantList(c),
                                leading: CircleAvatar(
                                  backgroundColor:
                                      primaryColor.withOpacity(0.1),
                                  child:
                                      Icon(Icons.school, color: primaryColor),
                                ),
                                title: Text(c["nomClass"] ?? "Classe inconnue",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                subtitle: Text(
                                    "Capacité: ${c["nbr_etud"] ?? 0} étudiants"),
                                trailing: const Icon(Icons.arrow_forward_ios,
                                    size: 16),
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
