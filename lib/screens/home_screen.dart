import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/local_storage_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/note_card.dart';
import 'add_note_screen.dart';
import 'note_detail_screen.dart';

/// Main screen that displays the list of daily notes.
class HomeScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  const HomeScreen({super.key, required this.toggleTheme});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final LocalStorageService _localStorage = LocalStorageService();
  final FirestoreService _firestoreService = FirestoreService();
  List<Note> _notes = [];
  bool _isLoading = true;
  bool _isSyncing = false;
  String _selectedFilter = 'All';
  final List<String> _filters = [
    'All',
    'General',
    'Work',
    'Personal',
    'Ideas',
    'Study',
  ];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  /// Load notes from local storage first, then merge with Firestore.
  Future<void> _loadNotes() async {
    setState(() => _isLoading = true);

    // 1. Load local notes immediately
    final localNotes = await _localStorage.loadNotes();
    setState(() {
      _notes = localNotes;
      _isLoading = false;
    });

    // 2. Try to fetch from Firestore and merge
    _syncWithFirestore();
  }

  /// Merge local notes with Firestore data.
  Future<void> _syncWithFirestore() async {
    setState(() => _isSyncing = true);
    try {
      final firestoreNotes = await _firestoreService.fetchNotes();

      // Build a map of existing note ids for quick look-up
      final localMap = {for (final n in _notes) n.id: n};

      // Merge: Firestore notes take precedence, but keep local-only notes
      for (final fn in firestoreNotes) {
        localMap[fn.id] = fn;
      }

      // Push any unsynced local notes to Firestore
      for (final n in _notes) {
        if (!n.isSynced) {
          await _firestoreService.upsertNote(n);
          localMap[n.id] = n.copyWith(isSynced: true);
        }
      }

      final merged = localMap.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      setState(() => _notes = merged);
      await _localStorage.saveNotes(merged);
    } catch (_) {
      // Firestore unavailable — local notes remain as-is
    } finally {
      setState(() => _isSyncing = false);
    }
  }

  Future<void> _deleteNote(Note note) async {
    setState(() => _notes.removeWhere((n) => n.id == note.id));
    await _localStorage.saveNotes(_notes);

    try {
      await _firestoreService.deleteNote(note.id);
    } catch (_) {}

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${note.title}" deleted'),
          backgroundColor: AppTheme.deleteRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          action: SnackBarAction(
            label: 'Undo',
            textColor: Colors.white,
            onPressed: () async {
              setState(() {
                _notes.add(note);
                _notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
              });
              await _localStorage.saveNotes(_notes);
              try {
                await _firestoreService.upsertNote(note);
              } catch (_) {}
            },
          ),
        ),
      );
    }
  }

  Future<void> _navigateToAddNote({Note? existingNote}) async {
    final result = await Navigator.push<Note>(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            AddNoteScreen(existingNote: existingNote),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );

    if (result != null) {
      setState(() {
        final idx = _notes.indexWhere((n) => n.id == result.id);
        if (idx >= 0) {
          _notes[idx] = result;
        } else {
          _notes.insert(0, result);
        }
      });
      await _localStorage.saveNotes(_notes);

      // Sync to Firestore in background
      try {
        await _firestoreService.upsertNote(result);
        setState(() {
          final idx = _notes.indexWhere((n) => n.id == result.id);
          if (idx >= 0) {
            _notes[idx] = result.copyWith(isSynced: true);
          }
        });
        await _localStorage.saveNotes(_notes);
      } catch (_) {}
    }
  }

  void _navigateToDetail(Note note) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            NoteDetailScreen(
              note: note,
              onEdit: () => _navigateToAddNote(existingNote: note),
              onDelete: () {
                _deleteNote(note);
                Navigator.pop(context);
              },
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  List<Note> get _filteredNotes {
    if (_selectedFilter == 'All') return _notes;
    return _notes.where((n) => n.category == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ─── Header ────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 16,
                left: 20,
                right: 20,
                bottom: 24,
              ),
              decoration: const BoxDecoration(
                gradient: AppTheme.headerGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily Notes',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isTablet ? 30 : 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_notes.length} note${_notes.length == 1 ? '' : 's'}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          if (_isSyncing)
                            const Padding(
                              padding: EdgeInsets.only(right: 8),
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          IconButton(
                            onPressed: _syncWithFirestore,
                            icon: const Icon(
                              Icons.sync_rounded,
                              color: Colors.white,
                            ),
                            tooltip: 'Sync with cloud',
                          ),
                          IconButton(
                            onPressed: widget.toggleTheme,
                            icon: Icon(
                              isDark
                                  ? Icons.light_mode_rounded
                                  : Icons.dark_mode_rounded,
                              color: Colors.white,
                            ),
                            tooltip: 'Toggle theme',
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ─── Category Filter Chips ─────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: SizedBox(
                height: 38,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filters.length,
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    final selected = _selectedFilter == filter;
                    final color = filter == 'All'
                        ? AppTheme.primaryDark
                        : AppTheme.getCategoryColor(filter);

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(
                          filter,
                          style: TextStyle(
                            color: selected ? Colors.white : color,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _selectedFilter = filter),
                        selectedColor: color,
                        backgroundColor: color.withValues(alpha: 0.1),
                        checkmarkColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: selected ? color : color.withValues(alpha: 0.3),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // ─── Notes List / Grid ─────────────────────────────
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_filteredNotes.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.note_add_rounded,
                      size: 64,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.2)
                          : Colors.black12,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _selectedFilter == 'All'
                          ? 'No notes yet'
                          : 'No "$_selectedFilter" notes',
                      style: TextStyle(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.4)
                            : Colors.black38,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap + to create your first note',
                      style: TextStyle(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.25)
                            : Colors.black26,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else if (isTablet)
            // ─── Tablet Grid Layout ───────────────────────
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final note = _filteredNotes[index];
                  return NoteCard(
                    note: note,
                    onTap: () => _navigateToDetail(note),
                    onDelete: () => _deleteNote(note),
                  );
                }, childCount: _filteredNotes.length),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: screenWidth > 900 ? 3 : 2,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  childAspectRatio: 2.2,
                ),
              ),
            )
          else
            // ─── Phone List Layout ────────────────────────
            SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final note = _filteredNotes[index];
                return NoteCard(
                  note: note,
                  onTap: () => _navigateToDetail(note),
                  onDelete: () => _deleteNote(note),
                );
              }, childCount: _filteredNotes.length),
            ),

          // Bottom padding
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),

      // ─── FAB ──────────────────────────────────────────────
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.fabGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryDark.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () => _navigateToAddNote(),
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add_rounded, size: 28),
        ),
      ),
    );
  }
}
