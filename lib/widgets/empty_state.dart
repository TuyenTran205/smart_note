import 'package:flutter/material.dart';

/// Shown on the Home screen when there are no notes.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.note_alt_outlined, size: 96, color: Colors.grey[300]),
            const SizedBox(height: 20),
            Text(
              "You don't have any notes yet,\nplease create a new one!",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[400],
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
