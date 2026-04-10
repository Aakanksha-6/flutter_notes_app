import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';

/// Full-screen detail view for a note with Hero animation.
class NoteDetailScreen extends StatelessWidget {
  final Note note;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const NoteDetailScreen({
    super.key,
    required this.note,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final catColor = AppTheme.getCategoryColor(note.category);
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Hero(
        tag: 'note_${note.id}',
        child: Material(
          color: isDark ? const Color(0xFF121220) : AppTheme.surfaceLight,
          child: CustomScrollView(
            slivers: [
              // ─── Header ──────────────────────────────────────
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 8,
                    left: 8,
                    right: 8,
                    bottom: 24,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [catColor, catColor.withValues(alpha: 0.6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(28),
                      bottomRight: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back_rounded,
                                color: Colors.white),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: onEdit,
                            icon: const Icon(Icons.edit_rounded,
                                color: Colors.white),
                            tooltip: 'Edit',
                          ),
                          IconButton(
                            onPressed: () => _confirmDelete(context),
                            icon: const Icon(Icons.delete_rounded,
                                color: Colors.white),
                            tooltip: 'Delete',
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                note.category,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              note.title,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: screenWidth > 600 ? 28 : 22,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.access_time_rounded,
                                    size: 14,
                                    color: Colors.white.withValues(alpha: 0.7)),
                                const SizedBox(width: 6),
                                Text(
                                  DateFormat('EEEE, MMM d, yyyy • h:mm a')
                                      .format(note.createdAt),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Content Body ────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth > 600 ? 48 : 24,
                    vertical: 28,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sync status badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: note.isSynced
                              ? AppTheme.successGreen.withValues(alpha: 0.12)
                              : AppTheme.warningOrange.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              note.isSynced
                                  ? Icons.cloud_done_rounded
                                  : Icons.cloud_off_rounded,
                              size: 16,
                              color: note.isSynced
                                  ? AppTheme.successGreen
                                  : AppTheme.warningOrange,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              note.isSynced
                                  ? 'Synced to cloud'
                                  : 'Saved locally only',
                              style: TextStyle(
                                color: note.isSynced
                                    ? AppTheme.successGreen
                                    : AppTheme.warningOrange,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Note content
                      Text(
                        note.content.isNotEmpty
                            ? note.content
                            : 'No content added.',
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.8,
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.8)
                              : Colors.black87,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Meta info
                      Divider(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.black12,
                      ),
                      const SizedBox(height: 16),
                      _buildMetaRow(
                        Icons.calendar_today_rounded,
                        'Created',
                        DateFormat('MMM d, yyyy at h:mm a')
                            .format(note.createdAt),
                        isDark,
                      ),
                      const SizedBox(height: 10),
                      _buildMetaRow(
                        Icons.update_rounded,
                        'Last updated',
                        DateFormat('MMM d, yyyy at h:mm a')
                            .format(note.updatedAt),
                        isDark,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetaRow(
      IconData icon, String label, String value, bool isDark) {
    return Row(
      children: [
        Icon(icon,
            size: 16,
            color: isDark ? Colors.white.withValues(alpha: 0.3) : Colors.black38),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white.withValues(alpha: 0.4) : Colors.black45,
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white.withValues(alpha: 0.5) : Colors.black54,
            ),
          ),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Note'),
        content: Text('Are you sure you want to delete "${note.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onDelete();
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.deleteRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
