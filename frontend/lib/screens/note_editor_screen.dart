import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/note_provider.dart';
import '../models/note.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;
  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late FocusNode _contentFocus;
  bool _saving = false;
  bool _hasChanges = false;

  bool get _isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(text: widget.note?.content ?? '');
    _contentFocus = FocusNode();

    _titleController.addListener(_markChanged);
    _contentController.addListener(_markChanged);

    // Auto-focus content for new notes after a short delay
    if (!_isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Focus title first for new notes
      });
    }
  }

  void _markChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  Future<bool> _saveNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    // Don't save empty notes
    if (title.isEmpty && content.isEmpty) return false;

    // Auto-generate title from first line of content if title is empty
    final effectiveTitle = title.isNotEmpty
        ? title
        : content.split('\n').first.substring(
            0, content.split('\n').first.length > 50 ? 50 : content.split('\n').first.length);

    setState(() => _saving = true);

    final note = Note(
      title: effectiveTitle,
      content: content.isNotEmpty ? content : effectiveTitle,
    );

    bool success;
    if (_isEditing) {
      success = await context.read<NoteProvider>().updateNote(widget.note!.id!, note);
    } else {
      success = await context.read<NoteProvider>().createNote(note);
    }

    setState(() => _saving = false);
    return success;
  }

  Future<void> _onSavePressed() async {
    final success = await _saveNote();
    if (success && mounted) {
      Navigator.pop(context, true);
    } else if (mounted) {
      final title = _titleController.text.trim();
      final content = _contentController.text.trim();
      if (title.isEmpty && content.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Empty note discarded')),
        );
        Navigator.pop(context, false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save note')),
        );
      }
    }
  }

  Future<void> _onDelete() async {
    if (!_isEditing) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('This note will be permanently deleted.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error),
              child: const Text('Delete')),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await context.read<NoteProvider>().deleteNote(widget.note!.id!);
      if (mounted) Navigator.pop(context, true);
    }
  }

  Future<bool> _onWillPop() async {
    if (_hasChanges) {
      final title = _titleController.text.trim();
      final content = _contentController.text.trim();
      if (title.isNotEmpty || content.isNotEmpty) {
        await _saveNote();
        return true;
      }
    }
    return true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _contentFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final canPop = await _onWillPop();
        if (canPop && context.mounted) {
          Navigator.pop(context, _hasChanges);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              final canPop = await _onWillPop();
              if (canPop && context.mounted) {
                Navigator.pop(context, _hasChanges);
              }
            },
          ),
          actions: [
            if (_isEditing)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: _onDelete,
                tooltip: 'Delete',
              ),
            IconButton(
              icon: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.check),
              onPressed: _saving ? null : _onSavePressed,
              tooltip: 'Save',
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              // Title field - large, no border (like Mi Notes)
              TextField(
                controller: _titleController,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                decoration: const InputDecoration(
                  hintText: 'Title',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => _contentFocus.requestFocus(),
              ),

              // Subtle divider
              Divider(
                color: theme.colorScheme.outlineVariant.withOpacity(0.3),
                height: 1,
              ),

              // Content field - fills remaining space
              Expanded(
                child: TextField(
                  controller: _contentController,
                  focusNode: _contentFocus,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                  decoration: const InputDecoration(
                    hintText: 'Start typing...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  textCapitalization: TextCapitalization.sentences,
                  keyboardType: TextInputType.multiline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
