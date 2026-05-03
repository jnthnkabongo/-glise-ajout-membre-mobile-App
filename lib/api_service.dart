import 'dart:convert';
//import 'dart:io';
//import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  //static const String baseUrl = '';

  static const String baseUrl = 'https://dajcministry.alwaysdata.net';
  // static String get baseUrl {
  //   if (kIsWeb) {
  //     //Web
  //     return 'http://127.0.0.1:8000';
  //   } else if (Platform.isAndroid) {
  //     //Mobile Android
  //     return 'http://10.0.2.2:8000';
  //   } else if (Platform.isIOS) {
  //     //Mobile Iphone
  //     return 'http://127.0.0.1:8000';
  //   }
  //   // Default fallback for other platforms
  //   return 'http://127.0.0.1:8000';
  // }

  static const String _tokenKey = 'auth_token';
  static const String _userkey = 'user';

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email, 'password': password}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        final data = jsonDecode(response.body);
        final message =
            data['message'] ?? 'Erreur de connexion lors de la connexion';
        throw Exception(message);
      }
    } catch (e) {
      throw Exception('Erreur de réseau : ${e.toString()}');
    }
  }

  // Sauvegarder n'importe quelle donnée
  static Future<void> sauvegarderData(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();

    if (value is String) {
      await prefs.setString(key, value);
    } else {
      await prefs.setString(key, jsonEncode(value));
    }
  }

  // Récupérer n'importe quelle donnée
  static Future<dynamic> recupererData(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(key);

    if (data == null) return null;
    print("Les donnees de l'utilisateur: $data");

    try {
      return jsonDecode(data); // si JSON
    } catch (e) {
      return data; // si simple String
    }
  }

  //CRUD Dashboard
  static Future<Map<String, dynamic>> getDashboard() async {
    try {
      final token = await recupererData(_tokenKey);
      if (token == null) {
        throw Exception('Token non trouvé');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/api/dashboard'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        final data = jsonDecode(response.body);
        final message =
            data['message'] ?? 'Erreur de connexion lors de la connexion';
        throw Exception(message);
      }
    } catch (e) {
      throw Exception('Erreur de réseau : ${e.toString()}');
    }
  }

  //Logout de l'application
  static Future<void> logout() async {
    try {
      // Supprimer le token d'authentification
      await supprimerData(_tokenKey);

      // Supprimer les données utilisateur
      await supprimerData(_userkey);

      print("Déconnexion réussie - données effacées");
    } catch (e) {
      print("Erreur lors de la déconnexion: ${e.toString()}");
      throw Exception('Erreur lors de la déconnexion: ${e.toString()}');
    }
  }

  // Méthode pour supprimer n'importe quelle donnée
  static Future<void> supprimerData(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
    } catch (e) {
      print("Erreur lors de la suppression des données: ${e.toString()}");
    }
  }

  // Récupérer la liste des provinces (public endpoint)
  static Future<List<dynamic>> getProvinces() async {
    try {
      final token = await recupererData(_tokenKey);
      if (token == null) {
        throw Exception('Token non trouvé');
      }

      final url = '$baseUrl/api/province';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final provinces = data['provinces'] as List<dynamic>;
        return provinces;
      } else {
        throw Exception('Erreur HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('Detailed error: $e');
      throw Exception('Erreur de réseau : ${e.toString()}');
    }
  }

  // Récupérer la liste des communes (public endpoint)
  static Future<List<dynamic>> getCommunes() async {
    try {
      final token = await recupererData(_tokenKey);
      if (token == null) {
        throw Exception('Token non trouvé');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/api/commune'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final communes = data['communes'] as List<dynamic>;
        return communes;
      } else {
        throw Exception('Erreur lors de la récupération des communes');
      }
    } catch (e) {
      throw Exception('Erreur de réseau : ${e.toString()}');
    }
  }

  // Récupérer la liste des quartiers (public endpoint)
  static Future<List<dynamic>> getQuartiers() async {
    try {
      final token = await recupererData(_tokenKey);
      if (token == null) {
        throw Exception('Token non trouvé');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/api/quartier'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final quartiers = data['quartiers'] as List<dynamic>;
        return quartiers;
      } else {
        throw Exception('Erreur lors de la récupération des quartiers');
      }
    } catch (e) {
      throw Exception('Erreur de réseau : ${e.toString()}');
    }
  }

  static Future<List<dynamic>> getContacts() async {
    try {
      final token = await recupererData(_tokenKey);
      if (token == null) {
        throw Exception('Token non trouvé');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/api/liste-contact'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final contacts = data['contacts'] as List<dynamic>;
        return contacts;
      } else {
        throw Exception('Erreur lors de la récupération des contacts');
      }
    } catch (e) {
      throw Exception('Erreur de réseau : ${e.toString()}');
    }
  }

  static Future<Map<String, dynamic>> addContact(
    Map<String, dynamic> data,
  ) async {
    try {
      final token = await recupererData(_tokenKey);
      if (token == null) {
        throw Exception('Token non trouvé');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/api/add-contact'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        // Ajouter un champ status pour faciliter le traitement
        data['status'] = true;
        return data;
      } else {
        final errorData = jsonDecode(response.body);
        // Ajouter un champ status pour faciliter le traitement
        errorData['status'] = false;
        return errorData;
      }
    } catch (e) {
      throw Exception('Erreur de réseau : ${e.toString()}');
    }
  }
}
