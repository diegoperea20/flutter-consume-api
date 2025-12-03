import 'dart:async';
import 'dart:convert';

import 'package:flutter_apis/data/model/anime_response.dart';
import 'package:http/http.dart' as http;

class Repository {
  static const String _baseUrl = 'https://listanime-umber.vercel.app/api/listanimes';

  Future<AnimeResponse?> getListAnime(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(
        Duration(seconds: 10),
        onTimeout: () => throw TimeoutException('Request timeout'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return AnimeResponse.fromJson(json);
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Error: ${response.statusCode}');
      }
    } on TimeoutException catch (e) {
      print('Timeout: $e');
      return null;
    } catch (e) {
      print('Error: $e');
      return null;
    }
  }
}