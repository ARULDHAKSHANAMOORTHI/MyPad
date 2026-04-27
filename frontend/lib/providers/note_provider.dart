import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/note_service.dart';

class NoteProvider extends ChangeNotifier {
  final NoteService _service = NoteService();
  List<Note> _notes = [];
  bool _loading = false;
  String? _error;

  List<Note> get notes => _notes;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchNotes() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _notes = await _service.getAllNotes();
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> createNote(Note note) async {
    try {
      await _service.createNote(note);
      await fetchNotes();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateNote(int id, Note note) async {
    try {
      await _service.updateNote(id, note);
      await fetchNotes();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteNote(int id) async {
    try {
      await _service.deleteNote(id);
      await fetchNotes();
      return true;
    } catch (_) {
      return false;
    }
  }
}
