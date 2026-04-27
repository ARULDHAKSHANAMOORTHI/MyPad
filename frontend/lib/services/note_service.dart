import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/note.dart';

class NoteService {
  Future<Note> createNote(Note note) async {
    final response = await http.post(
      Uri.parse(ApiConstants.notes),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(note.toJson()),
    );
    if (response.statusCode == 200) {
      return Note.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create note');
  }

  Future<List<Note>> getAllNotes() async {
    final response = await http.get(Uri.parse(ApiConstants.notes));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Note.fromJson(e)).toList();
    }
    throw Exception('Failed to load notes');
  }

  Future<Note> updateNote(int id, Note note) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.notes}/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(note.toJson()),
    );
    if (response.statusCode == 200) {
      return Note.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to update note');
  }

  Future<void> deleteNote(int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConstants.notes}/$id'),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete note');
    }
  }
}
