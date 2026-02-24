import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';

/// Handles all read/write operations for notes using SharedPreferences.
/// Every note list is stored as a single JSON-encoded string under [_key].
class NoteService {
  static const String _key = 'smart_notes_data';

  // ── Read ──────────────────────────────────────────────────────────────────

  /// Returns all notes sorted by [Note.updatedAt] descending (newest first).
  Future<List<Note>> getNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];

    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final notes = list
          .map((e) => Note.fromJson(e as Map<String, dynamic>))
          .toList();
      notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return notes;
    } catch (_) {
      return [];
    }
  }

  // ── Write ─────────────────────────────────────────────────────────────────

  /// Persists the entire note list as a JSON string.
  Future<void> _saveAll(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(notes.map((n) => n.toJson()).toList()),
    );
  }

  /// Inserts a new note or updates an existing one (matched by [Note.id]).
  Future<void> saveNote(Note note) async {
    final notes = await getNotes();
    final idx = notes.indexWhere((n) => n.id == note.id);
    if (idx >= 0) {
      notes[idx] = note;
    } else {
      notes.insert(0, note); // newest at front
    }
    await _saveAll(notes);
  }

  // ── Delete ────────────────────────────────────────────────────────────────

  /// Removes the note with the given [id] from storage.
  Future<void> deleteNote(String id) async {
    final notes = await getNotes();
    notes.removeWhere((n) => n.id == id);
    await _saveAll(notes);
  }
}
