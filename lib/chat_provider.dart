import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({required this.text, required this.isUser});
}

class ChatProvider with ChangeNotifier {
  List<ChatMessage> _messages = [];

  List<ChatMessage> get messages => _messages;

  Future<void> sendMessage(String message) async {
    _messages.add(ChatMessage(text: message, isUser: true));
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('https://carrier-cockpit-agent-846844743832.us-central1.run.app/chat'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'message': message}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _messages.add(ChatMessage(text: data['response'], isUser: false));
      } else {
        _messages.add(ChatMessage(text: 'Bot error: ${response.statusCode}', isUser: false));
      }
    } catch (e) {
      _messages.add(ChatMessage(text: 'Connection error.', isUser: false));
    }

    notifyListeners();
  }
}
