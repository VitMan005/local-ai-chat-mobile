import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/message.dart';

class OllamaService {
  final String baseUrl;
  final String model;

  OllamaService({required this.baseUrl, required this.model});

  /// Send a chat request to Ollama and return the response text.
  Future<String> chat(List<Message> messages) async {
    final uri = Uri.parse('$baseUrl/api/chat');

    final body = jsonEncode({
      'model': model,
      'messages': messages.map((m) => m.toJson()).toList(),
      'stream': false,
    });

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode != 200) {
      throw Exception('Ollama error ${response.statusCode}: ${response.body}');
    }

    final data = jsonDecode(response.body);
    return data['message']['content'] as String;
  }

  /// Fetch available models from Ollama.
  Future<List<String>> listModels() async {
    final uri = Uri.parse('$baseUrl/api/tags');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Could not fetch models');
    }

    final data = jsonDecode(response.body);
    final models = data['models'] as List<dynamic>;
    return models.map((m) => m['name'] as String).toList();
  }
}
