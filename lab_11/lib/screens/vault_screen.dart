import 'package:flutter/material.dart';
import '../models/note_item.dart';
import '../services/storage_service.dart';

class VaultScreen extends StatefulWidget {
  final StorageService storage;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const VaultScreen({
    super.key,
    required this.storage,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  late final TextEditingController _usernameController;
  late final TextEditingController _noteController;

  late String _username;
  late List<NoteItem> _notes;

  @override
  void initState() {
    super.initState();
    // Автозагрузка имени и заметок с диска при старте экрана
    _username = widget.storage.getUsername();
    _usernameController = TextEditingController(
      text: _username == 'Guest User' ? '' : _username,
    );
    _noteController = TextEditingController();
    _notes = widget.storage.getNotes();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // Сохранение имени пользователя в SharedPreferences
  Future<void> _saveUsername() async {
    final input = _usernameController.text.trim();
    final updatedName = input.isEmpty ? 'Guest User' : input;

    await widget.storage.setUsername(updatedName);
    setState(() {
      _username = updatedName;
    });

    if (!mounted) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Username saved as "$_username"'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    final d = now.day.toString().padLeft(2, '0');
    final m = now.month.toString().padLeft(2, '0');
    final h = now.hour.toString().padLeft(2, '0');
    final min = now.minute.toString().padLeft(2, '0');
    return '$d.$m.${now.year} $h:$min';
  }

  // Добавление новой заметки в начало списка (Prepend) и сохранение JSON на диск
  Future<void> _addNote() async {
    final title = _noteController.text.trim();
    if (title.isEmpty) return;

    final newNote = NoteItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      dateText: _getFormattedDate(),
      isCompleted: false,
    );

    setState(() {
      _notes.insert(0, newNote);
      _noteController.clear();
    });

    await widget.storage.saveNotes(_notes);
  }

  // Переключение чекбокса и синхронизация с диском
  Future<void> _toggleNote(int index, bool? value) async {
    final current = _notes[index];
    setState(() {
      _notes[index] = NoteItem(
        id: current.id,
        title: current.title,
        dateText: current.dateText,
        isCompleted: value ?? !current.isCompleted,
      );
    });

    await widget.storage.saveNotes(_notes);
  }

  // Удаление заметки и синхронизация с диском (+ UNDO из Лекции 8, Слайд 5)
  Future<void> _deleteNote(int index) async {
    final deletedNote = _notes[index];

    setState(() {
      _notes.removeAt(index);
    });

    await widget.storage.saveNotes(_notes);

    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${deletedNote.title} deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () async {
            setState(() {
              final insertIndex =
                  index <= _notes.length ? index : _notes.length;
              _notes.insert(insertIndex, deletedNote);
            });
            await widget.storage.saveNotes(_notes);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, $_username'),
        actions: [
          Row(
            children: [
              Icon(
                widget.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                size: 20,
              ),
              Switch(
                value: widget.isDarkMode,
                onChanged: widget.onThemeChanged,
              ),
              const SizedBox(width: 8),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Блок профиля пользователя (User Profile Persistence)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'User Profile Settings',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _usernameController,
                            decoration: const InputDecoration(
                              labelText: 'Username',
                              hintText: 'Enter display name',
                              prefixIcon: Icon(Icons.person_outline),
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            onSubmitted: (_) => _saveUsername(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: _saveUsername,
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 2. Поле добавления новой заметки
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _noteController,
                    decoration: const InputDecoration(
                      labelText: 'New Note',
                      hintText: 'Enter note title...',
                      prefixIcon: Icon(Icons.edit_note),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _addNote(),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: _addNote,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
          ),

          const Divider(height: 16),

          // 3. Список заметок
          Expanded(
            child: _notes.isEmpty
                ? const Center(
                    child: Text(
                      'No saved notes yet.\nAdd a note above to persist it on disk!',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: _notes.length,
                    separatorBuilder: (context, index) => const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                    ),
                    itemBuilder: (context, index) {
                      final note = _notes[index];

                      return Dismissible(
                        key: ValueKey(note.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                          ),
                        ),
                        onDismissed: (direction) {
                          _deleteNote(index);
                        },
                        child: ListTile(
                          leading: Checkbox(
                            value: note.isCompleted,
                            onChanged: (val) => _toggleNote(index, val),
                          ),
                          title: Text(
                            note.title,
                            style: TextStyle(
                              decoration: note.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: Text(note.dateText),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                            onPressed: () => _deleteNote(index),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}