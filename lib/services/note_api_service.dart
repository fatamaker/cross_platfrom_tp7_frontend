import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/note.dart';

class NoteApiService {
  final String baseUrl = "http://10.0.2.2:8088";

  Future<List<Note>> getNotesByNce(int nce) async {
    final res = await http.get(Uri.parse("$baseUrl/api/notes/etudiant/$nce"));
    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      return data.map((e) => Note.fromJson(e)).toList();
    }
    throw Exception("Erreur chargement notes: ${res.statusCode}");
  }

  Future<void> insert(Note note) async {
    final url = Uri.parse("$baseUrl/api/notes");

    print("Envoi au backend: ${json.encode(note.toJson())}"); // Debug

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode(note.toJson()),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Failed to insert note: ${response.body}");
    }
  }

  Future<void> delete(Note note) async {
    final response = await http.delete(
      Uri.parse(
          "$baseUrl/api/notes/etudiant/${note.nce}/matiere/${note.codMat}"),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete note: ${response.statusCode}');
    }
  }

  Future<void> update(Note note) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/notes'),
      headers: {"Content-Type": "application/json"},
      body: json.encode(note.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update note: ${response.statusCode}');
    }
  }
}
