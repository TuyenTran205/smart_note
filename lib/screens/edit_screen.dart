import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/note.dart';
import '../services/note_service.dart';

/// Minimalist note editor.
/// • No "Save" button — data is persisted automatically when the user leaves.
/// • Uses [PopScope] with canPop:false so the back gesture / button always
///   triggers [_autoSave] before the route is removed from the navigator.
class EditScreen extends StatefulWidget {
  const EditScreen({super.key, this.note});

  /// Pass an existing note to edit it; omit to create a new one.
  final Note? note;

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _service = NoteService();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _contentCtrl;

  late final String _id;
  late final DateTime _createdAt;
  bool _saving = false;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _id = widget.note?.id ?? const Uuid().v4();
    _createdAt = widget.note?.createdAt ?? DateTime.now();
    _titleCtrl = TextEditingController(text: widget.note?.title ?? '');
    _contentCtrl = TextEditingController(text: widget.note?.content ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  // ── Auto-save ─────────────────────────────────────────────────────────────

  Future<void> _autoSave() async {
    if (_saving) return;
    _saving = true;

    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();

    // Skip saving completely empty notes.
    if (title.isEmpty && content.isEmpty) {
      _saving = false;
      return;
    }

    final note = Note(
      id: _id,
      title: title.isEmpty ? 'Untitled' : title,
      content: content,
      createdAt: _createdAt,
      updatedAt: DateTime.now(),
    );

    await _service.saveNote(note);
    _saving = false;
  }

  /// Saves and then pops the route.
  Future<void> _saveAndPop() async {
    await _autoSave();
    if (mounted) Navigator.pop(context);
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Prevent the system from auto-popping — we intercept every pop
      // attempt so we can save first.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop)
          return; // already popped (shouldn't happen with canPop:false)
        await _saveAndPop();
      },
      child: Scaffold(
        backgroundColor: Colors.white,

        // ── AppBar ──────────────────────────────────────────────────────────
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _saveAndPop,
            tooltip: 'Save & Back',
          ),
          title: Text(
            widget.note == null ? 'New Note' : 'Edit Note',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),

        // ── Body — blank-paper style ────────────────────────────────────────
        body: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title field
              TextField(
                controller: _titleCtrl,
                autofocus: widget.note == null,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF212121),
                ),
                decoration: const InputDecoration(
                  hintText: 'Title',
                  hintStyle: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFBDBDBD),
                  ),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),

              const Divider(height: 1, color: Color(0xFFE0E0E0)),
              const SizedBox(height: 8),

              // Content field — expands to fill remaining screen space.
              Expanded(
                child: TextField(
                  controller: _contentCtrl,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF424242),
                    height: 1.65,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Start writing your note…',
                    hintStyle: TextStyle(
                      fontSize: 16,
                      color: Color(0xFFBDBDBD),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
