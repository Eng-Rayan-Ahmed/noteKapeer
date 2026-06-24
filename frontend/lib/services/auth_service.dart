import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService {
  
  static const String baseUrl = 'http://localhost:7000/api';

  Future<Map<String, String>> _getHeaders() async {
    return {
      'Content-Type': 'application/json',
    };
  }

  Future<User?> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/register'),
        headers: await _getHeaders(),
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      print('Register response status: ${response.statusCode}');
      print('Register response body: ${response.body}');

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        final userData = data['data'];
        
        final user = User(
          id: userData['id'],
          name: userData['name'],
          email: userData['email'],
          token: userData['token'],
        );
        
        // Save token
        if (user.token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', user.token!);
          await prefs.setString('user', json.encode({
            'id': user.id,
            'name': user.name,
            'email': user.email,
          }));
        }
        
        return user;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Registration failed');
      }
    } catch (e) {
      print('Register error: $e');
      throw Exception('Connection error: $e');
    }
  }

  Future<User?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/login'),
        headers: await _getHeaders(),
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      print('Login response status: ${response.statusCode}');
      print('Login response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final userData = data['data'];
        
        final user = User(
          id: userData['id'],
          name: userData['name'],
          email: userData['email'],
          token: userData['token'],
        );
        
        // Save token
        if (user.token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', user.token!);
          await prefs.setString('user', json.encode({
            'id': user.id,
            'name': user.name,
            'email': user.email,
          }));
        }
        
        return user;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Login failed');
      }
    } catch (e) {
      print('Login error: $e');
      throw Exception('Connection error: $e');
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString('user');
    if (userStr != null) {
      final userData = json.decode(userStr);
      return User(
        id: userData['id'],
        name: userData['name'],
        email: userData['email'],
      );
    }
    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
  }
}