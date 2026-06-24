import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/note_model.dart';
import '../services/auth_service.dart';

class ApiService {
  // For Android emulator
  static const String baseUrl = 'http://localhost:7000/api';
  
  final AuthService _authService = AuthService();

  Future<String?> _getToken() async {
    return await _authService.getToken();
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Get all notes - FIXED
  Future<List<Note>> getNotes() async {
    try {
      final token = await _getToken();
      print('Token: $token');
      
      final response = await http.get(
        Uri.parse('$baseUrl/notes'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('Get notes status: ${response.statusCode}');
      print('Get notes body: ${response.body}');

      if (response.statusCode == 200) {
        // Response is a LIST directly, not a Map
        final List<dynamic> notesList = json.decode(response.body);
        return notesList.map((json) => Note.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load notes: ${response.statusCode}');
      }
    } catch (e) {
      print('Get notes error: $e');
      throw Exception('Error: $e');
    }
  }

  // Create note - FIXED
  Future<Note> createNote(Note note) async {
    try {
      final token = await _getToken();
      
      final response = await http.post(
        Uri.parse('$baseUrl/notes'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(note.toJson()),
      );

      print('Create note status: ${response.statusCode}');
      print('Create note body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return Note.fromJson(responseData);
      } else {
        throw Exception('Failed to create note');
      }
    } catch (e) {
      print('Create note error: $e');
      throw Exception('Error: $e');
    }
  }

  // Update note - FIXED
  Future<Note> updateNote(String id, Note note) async {
    try {
      final token = await _getToken();
      
      final response = await http.put(
        Uri.parse('$baseUrl/notes/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(note.toJson()),
      );

      print('Update note status: ${response.statusCode}');
      print('Update note body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return Note.fromJson(responseData);
      } else {
        throw Exception('Failed to update note');
      }
    } catch (e) {
      print('Update note error: $e');
      throw Exception('Error: $e');
    }
  }

  // Delete note
  Future<void> deleteNote(String id) async {
    try {
      final token = await _getToken();
      
      final response = await http.delete(
        Uri.parse('$baseUrl/notes/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('Delete note status: ${response.statusCode}');

      if (response.statusCode != 200) {
        throw Exception('Failed to delete note');
      }
    } catch (e) {
      print('Delete note error: $e');
      throw Exception('Error: $e');
    }
  }
}