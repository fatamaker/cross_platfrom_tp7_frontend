import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tp7_front/screens/NoteClasseScreen.dart';

class NoteDepartementScreen extends StatefulWidget {
  const NoteDepartementScreen({super.key});

  @override
  State<NoteDepartementScreen> createState() => _NoteDepartementScreenState();
}

class _NoteDepartementScreenState extends State<NoteDepartementScreen> {
  final String baseUrl = "http://10.0.2.2:8088";
  final Color primaryColor = const Color.fromARGB(255, 58, 183, 106);

  List departements = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDepartements();
  }

  Future<void> _fetchDepartements() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/departements"));
      if (res.statusCode == 200) {
        setState(() => departements = json.decode(res.body));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Erreur : $e")));
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _navigate(Map dep) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteClasseScreen(
          depId: dep["id"],
          depNom: dep["nomDept"],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Départements - Notes"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : ListView.builder(
              itemCount: departements.length,
              itemBuilder: (context, i) {
                final dep = departements[i];
                return Card(
                  child: ListTile(
                    title: Text(dep["nomDept"]),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _navigate(dep),
                  ),
                );
              },
            ),
    );
  }
}
