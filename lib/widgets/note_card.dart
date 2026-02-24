import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/note.dart';

/// Pastel background colours — the same note always gets the same colour
/// because it's derived from the note's ID hash.
const List<Color> _kCardColors = [
  Color(0xFFFFF9C4), // yellow
  Color(0xFFE8F5E9), // green
  Color(0xFFE3F2FD), // blue
  Color(0xFFFCE4EC), // pink
  Color(0xFFF3E5F5), // purple
  Color(0xFFE0F7FA), // cyan
  Color(0xFFFFF3E0), // orange
  Color(0xFFE8EAF6), // indigo
];

/// A single note card displayed in the staggered grid.
class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.note, required this.onTap});

  final Note note;
  final VoidCallback onTap;

  static final _dateFmt = DateFormat('dd/MM/yyyy HH:mm');

  Color get _bgColor =>
      _kCardColors[note.id.hashCode.abs() % _kCardColors.length];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.07),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Title ──────────────────────────────────────────────────────
            Text(
              note.title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF212121),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            // ── Content preview ────────────────────────────────────────────
            if (note.content.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                note.content,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF616161),
                  height: 1.45,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            // ── Timestamp ──────────────────────────────────────────────────
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                _dateFmt.format(note.updatedAt),
                style: const TextStyle(fontSize: 11, color: Color(0xFF9E9E9E)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
