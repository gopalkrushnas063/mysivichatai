import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiRepository {
  final http.Client client;

  ApiRepository({required this.client});

  Future<List<String>> fetchRandomMessages({int count = 5}) async {
    try {
      final response = await client.get(
        Uri.parse('https://dummyjson.com/comments?limit=$count'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final comments = data['comments'] as List;
        return comments.map<String>((comment) => comment['body'].toString()).toList();
      }
      
      return await _fetchFallbackMessages(count: count);
    } catch (e) {
      print('Error fetching messages: $e');
      return _getDefaultMessages(count);
    }
  }

  Future<List<String>> _fetchFallbackMessages({int count = 5}) async {
    try {
      final response = await client.get(
        Uri.parse('https://jsonplaceholder.typicode.com/comments?postId=1'),
      );

      if (response.statusCode == 200) {
        final comments = jsonDecode(response.body) as List;
        return comments.take(count).map<String>((comment) => comment['body'].toString()).toList();
      }
    } catch (e) {
      print('Fallback 1 failed: $e');
    }

    return _getDefaultMessages(count);
  }

  List<String> _getDefaultMessages(int count) {
    return List.generate(count, (index) => 'Message ${index + 1} from API');
  }

  Future<String?> fetchWordMeaning(String word) async {
    try {
      final response = await client.get(
        Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/$word'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List && data.isNotEmpty) {
          final meanings = data[0]['meanings'];
          if (meanings is List && meanings.isNotEmpty) {
            final definitions = meanings[0]['definitions'];
            if (definitions is List && definitions.isNotEmpty) {
              return definitions[0]['definition'];
            }
          }
        }
      }
    } catch (e) {
      print('Error fetching word meaning: $e');
      return null;
    }
    return null;
  }
}