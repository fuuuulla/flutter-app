import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_colors.dart';
import '../../models/note_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/chat_service.dart';
import '../../services/notes_service.dart';
import '../../models/message_model.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  final String  conversationId;
  final String? noteId;

  const NoteEditorScreen({
    required this.conversationId,
    this.noteId,
    super.key,
  });

  @override
  ConsumerState<NoteEditorScreen> createState() =>
      _NoteEditorScreenState();
}

class _NoteEditorScreenState
    extends ConsumerState<NoteEditorScreen> {
  final _titleCtrl   = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _tagCtrl     = TextEditingController();

  List<String> _tags            = [];
  bool         _notifyMembers   = false;
  bool         _loading         = false;
  bool         _isEdit          = false;
  NoteModel?   _existingNote;

  @override
  void initState() {
    super.initState();
    _isEdit = widget.noteId != null;
    if (_isEdit) _loadNote();
  }

  Future<void> _loadNote() async {
    final note = await NotesService.instance.getNote(widget.noteId!);
    if (note != null && mounted) {
      setState(() {
        _existingNote = note;
        _titleCtrl.text   = note.title;
        _contentCtrl.text = note.content;
        _tags             = List.from(note.tags);
        _notifyMembers    = note.notifyMembers;
      });
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _tagCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title   = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Title required')));
      return;
    }

    setState(() => _loading = true);
    try {
      final uid  = ref.read(currentUidProvider);
      final user = ref.read(currentUserProvider).asData?.value;

      if (_isEdit && _existingNote != null) {
        await NotesService.instance.updateNote(
          _existingNote!.id,
          title:   title,
          content: content,
          tags:    _tags,
        );
      } else {
        // Create note
        final noteId = await NotesService.instance.createNote(
          conversationId: widget.conversationId,
          authorId:       uid,
          authorName:     user?.displayName ?? '',
          title:          title,
          content:        content,
          tags:           _tags,
          notifyMembers:  _notifyMembers,
        );

        // Send as message in chat
        await ChatService.instance.sendMessage(
          convId:     widget.conversationId,
          senderId:   uid,
          senderName: user?.displayName ?? '',
          content:    title,
          type:       MessageType.note,
          noteId:     noteId,
          noteTitle:  title,
        );
      }

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error saving note: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _addTag() {
    final tag = _tagCtrl.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagCtrl.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.brown, AppColors.brownLight],
              begin:  Alignment.topLeft,
              end:    Alignment.bottomRight,
            ),
          ),
        ),
        title: Text(_isEdit ? 'Edit Note' : 'New Note',
            style: const TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: _loading ? null : _save,
            child: _loading
                ? const SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : const Text('Save',
                    style: TextStyle(
                        color:      Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize:   15)),
          ),
        ],
      ),
      backgroundColor: AppColors.cream,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            TextField(
              controller:    _titleCtrl,
              style: const TextStyle(
                  fontSize:   20,
                  fontWeight: FontWeight.w600,
                  color:      AppColors.burgundyDark),
              decoration: InputDecoration(
                hintText:  'Note title...',
                hintStyle: TextStyle(
                    color:    AppColors.brown.withValues(alpha: 0.4),
                    fontSize: 20),
                border:    InputBorder.none,
                filled:    false,
              ),
              textCapitalization: TextCapitalization.sentences,
            ),

            const Divider(color: AppColors.creamDark),
            const SizedBox(height: 8),

            // Content
            TextField(
              controller: _contentCtrl,
              maxLines:   null,
              minLines:   8,
              style: const TextStyle(
                  fontSize: 15,
                  color:    AppColors.darkSurface,
                  height:   1.6),
              decoration: InputDecoration(
                hintText:  'Write your note...',
                hintStyle: TextStyle(
                    color:    AppColors.brown.withValues(alpha: 0.4),
                    fontSize: 15),
                border:    InputBorder.none,
                filled:    false,
              ),
              textCapitalization: TextCapitalization.sentences,
            ),

            const SizedBox(height: 16),
            const Divider(color: AppColors.creamDark),
            const SizedBox(height: 12),

            // Tags
            Text('Tags',
                style: TextStyle(
                    fontSize:   12,
                    fontWeight: FontWeight.w600,
                    color:      AppColors.brown.withValues(alpha: 0.6),
                    letterSpacing: 0.8)),
            const SizedBox(height: 8),

            Wrap(
              spacing:  6,
              runSpacing: 6,
              children: [
                ..._tags.map((t) => Chip(
                  label:    Text(t),
                  onDeleted: () =>
                      setState(() => _tags.remove(t)),
                  deleteIconColor: AppColors.burgundy,
                  backgroundColor: AppColors.cream,
                  labelStyle: const TextStyle(
                      color: AppColors.brown, fontSize: 12),
                  side: const BorderSide(color: AppColors.creamDark),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize:
                      MaterialTapTargetSize.shrinkWrap,
                )),
              ],
            ),

            const SizedBox(height: 8),

            Row(children: [
              Expanded(
                child: TextField(
                  controller: _tagCtrl,
                  decoration: InputDecoration(
                    hintText:       'Add tag...',
                    hintStyle: TextStyle(
                        color: AppColors.brown.withValues(alpha: 0.4),
                        fontSize: 13),
                    prefixIcon: const Icon(Icons.tag,
                        size: 16),
                    isDense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                  ),
                  onSubmitted: (_) => _addTag(),
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: _addTag,
                child: const Text('Add'),
              ),
            ]),

            const SizedBox(height: 16),
            const Divider(color: AppColors.creamDark),
            const SizedBox(height: 8),

            // Notify switch (only for new notes)
            if (!_isEdit)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value:    _notifyMembers,
                onChanged: (v) =>
                    setState(() => _notifyMembers = v),
                title: const Text('Notify members',
                    style: TextStyle(
                        fontSize: 14,
                        color:    AppColors.darkSurface)),
                subtitle: Text(
                    'Send this note as a message in the chat',
                    style: TextStyle(
                        fontSize: 12,
                        color:    AppColors.brown.withValues(alpha: 0.6))),
                activeThumbColor: AppColors.burgundy,
              ),
          ],
        ),
      ),
    );
  }
}