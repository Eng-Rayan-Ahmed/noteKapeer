import 'package:flutter/material.dart' hide SearchBar;
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/note_model.dart';
import '../widgets/note_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/empty_state.dart';
import '../widgets/custom_button.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/snackbar_widget.dart';
import '../widgets/search_bar.dart';
import '../widgets/app_drawer.dart';
import 'add_edit_note_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();
  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  bool _isLoading = true;
  String? _userName;
  String? _userEmail;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
    _fetchNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final user = await _authService.getCurrentUser();
    setState(() {
      _userName = user?.name;
      _userEmail = user?.email;
    });
  }

  Future<void> _fetchNotes() async {
    try {
      final notes = await _apiService.getNotes();
      setState(() {
        _notes = notes;
        _filteredNotes = notes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      SnackbarWidget.showError(context, 'Error: $e');
    }
  }

  Future<void> _deleteNote(String id) async {
    try {
      await _apiService.deleteNote(id);
      setState(() {
        _notes.removeWhere((note) => note.id == id);
        _filterNotes(_searchQuery);
      });
      SnackbarWidget.showSuccess(context, 'Note deleted successfully');
    } catch (e) {
      SnackbarWidget.showError(context, 'Delete failed: $e');
    }
  }

  void _filterNotes(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredNotes = _notes;
      } else {
        _filteredNotes = _notes.where((note) =>
          note.title.toLowerCase().contains(query.toLowerCase()) ||
          note.description.toLowerCase().contains(query.toLowerCase())
        ).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '🎨 My Notes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          if (_userName != null)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: Row(
                  children: [
                    Icon(Icons.person, size: 18),
                    SizedBox(width: 4),
                    Text(
                      _userName!,
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      drawer: _userName != null && _userEmail != null
          ? AppDrawer(
              userName: _userName!,
              userEmail: _userEmail!,
              onAddNote: _addNewNote,
              onAllNotes: _fetchNotes,
            )
          : null,
      body: Column(
        children: [
          // Search Bar
          if (!_isLoading && _notes.isNotEmpty)
            SearchBar(
              controller: _searchController,
              onSearch: _filterNotes,
              hint: 'Search notes by title or description...',
            ),
          
          // Body Content
          Expanded(
            child: _isLoading
                ? LoadingWidget(message: 'Loading your notes...')
                : _notes.isEmpty
                    ? EmptyState(
                        title: 'No Notes Yet',
                        subtitle: 'Tap the + button to create your first note',
                        icon: Icons.note_add,
                        onAction: () => _addNewNote(),
                        actionText: 'Create Note',
                      )
                    : _filteredNotes.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.search_off,
                                  size: 80,
                                  color: Colors.grey.shade400,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No matching notes',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Try a different search term',
                                  style: TextStyle(color: Colors.grey.shade500),
                                ),
                                SizedBox(height: 24),
                                CustomButton(
                                  text: 'Clear Search',
                                  onPressed: () {
                                    _searchController.clear();
                                    _filterNotes('');
                                  },
                                  icon: Icons.clear,
                                  backgroundColor: Colors.grey,
                                ),
                              ],
                            ),
                          )
                        : GridView.builder(
                            padding: EdgeInsets.all(16),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.8,
                            ),
                            itemCount: _filteredNotes.length,
                            itemBuilder: (context, index) {
                              final note = _filteredNotes[index];
                              return NoteCard(
                                note: note,
                                onTap: () => _editNote(note),
                                onDelete: () => _showDeleteDialog(note.id!),
                                onEdit: () => _editNote(note),
                              );
                            },
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewNote,
        icon: Icon(Icons.add),
        label: Text('New Note'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
    );
  }

  Future<void> _addNewNote() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditNoteScreen()),
    );
    if (result == true) {
      _fetchNotes();
    }
  }

  Future<void> _editNote(Note note) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditNoteScreen(note: note)),
    );
    if (result == true) {
      _fetchNotes();
    }
  }

  void _showDeleteDialog(String id) {
    ConfirmationDialog.show(
      context,
      title: 'Delete Note',
      message: 'Are you sure you want to delete this note? This action cannot be undone.',
      confirmText: 'Delete',
      cancelText: 'Cancel',
      confirmColor: Colors.red,
    ).then((confirmed) {
      if (confirmed == true) {
        _deleteNote(id);
      }
    });
  }

  Future<void> _logout() async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Logout',
      message: 'Are you sure you want to logout?',
      confirmText: 'Logout',
      cancelText: 'Cancel',
      confirmColor: Colors.orange,
    );
    
    if (confirmed == true) {
      await _authService.logout();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoginScreen()),
        );
      }
    }
  }
}