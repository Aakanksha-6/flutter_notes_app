import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/note.dart';
import '../main.dart' show isFirebaseAvailable;

/// Handles Firestore CRUD operations for notes.
/// All methods are no-ops if Firebase is not available.
class FirestoreService {
  CollectionReference? _notesCollection;

  CollectionReference _getCollection() {
    _notesCollection ??= FirebaseFirestore.instance.collection('notes');
    return _notesCollection!;
  }

  /// Convert a Firestore document to a Note.
  Note _fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Note(
      id: doc.id,
      title: data['title'] as String? ?? '',
      content: data['content'] as String? ?? '',
      category: data['category'] as String? ?? 'General',
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(data['createdAt'] as int? ?? 0),
      updatedAt: data['updatedAt'] is Timestamp
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(data['updatedAt'] as int? ?? 0),
      isSynced: true,
    );
  }

  /// Fetch all notes from Firestore.
  Future<List<Note>> fetchNotes() async {
    if (!isFirebaseAvailable) {
      debugPrint('🔥 Firestore fetchNotes skipped — Firebase not available');
      return [];
    }
    try {
      debugPrint('🔥 Firestore: fetching notes...');
      final snapshot =
          await _getCollection().orderBy('createdAt', descending: true).get();
      debugPrint('🔥 Firestore: fetched ${snapshot.docs.length} notes');
      return snapshot.docs.map((doc) => _fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('🔥 Firestore fetchNotes ERROR: $e');
      return [];
    }
  }

  /// Add or update a note in Firestore.
  Future<bool> upsertNote(Note note) async {
    if (!isFirebaseAvailable) {
      debugPrint('🔥 Firestore upsertNote skipped — Firebase not available');
      return false;
    }
    try {
      debugPrint('🔥 Firestore: saving note "${note.title}" (${note.id})...');
      await _getCollection().doc(note.id).set(note.toFirestore());
      debugPrint('🔥 Firestore: note "${note.title}" saved ✅');
      return true;
    } catch (e) {
      debugPrint('🔥 Firestore upsertNote ERROR: $e');
      return false;
    }
  }

  /// Delete a note from Firestore.
  Future<bool> deleteNote(String noteId) async {
    if (!isFirebaseAvailable) {
      debugPrint('🔥 Firestore deleteNote skipped — Firebase not available');
      return false;
    }
    try {
      debugPrint('🔥 Firestore: deleting note $noteId...');
      await _getCollection().doc(noteId).delete();
      debugPrint('🔥 Firestore: note deleted ✅');
      return true;
    } catch (e) {
      debugPrint('🔥 Firestore deleteNote ERROR: $e');
      return false;
    }
  }

  /// Sync unsynced local notes to Firestore.
  Future<int> syncNotes(List<Note> localNotes) async {
    if (!isFirebaseAvailable) return 0;
    int syncedCount = 0;
    for (final note in localNotes) {
      if (!note.isSynced) {
        final success = await upsertNote(note);
        if (success) syncedCount++;
      }
    }
    debugPrint('🔥 Firestore: synced $syncedCount notes');
    return syncedCount;
  }
}
