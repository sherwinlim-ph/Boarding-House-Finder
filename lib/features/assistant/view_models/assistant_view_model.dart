import 'package:flutter/foundation.dart';

import 'package:boarding_house_finder/features/assistant/data/gemini_assistant_service.dart';
import 'package:boarding_house_finder/features/assistant/models/chat_message.dart';
import 'package:boarding_house_finder/features/listings/models/boarding_house.dart';

/// MVVM ViewModel for the StayFinder Gemini AI Assistant chat screen.
class AssistantViewModel extends ChangeNotifier {
  AssistantViewModel({GeminiAssistantService? service})
    : _service = service ?? GeminiAssistantService() {
    _messages = [
      ChatMessage(
        id: 'welcome',
        text:
            'Hi! I am your StayFinder AI Assistant powered by Gemini. Tell me your school, monthly budget in ₱, or must-have amenities (like Wi-Fi or study area) and I will help you find and compare boarding houses anywhere in the Philippines.',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    ];
  }

  final GeminiAssistantService _service;

  late List<ChatMessage> _messages;
  bool _isSending = false;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isSending => _isSending;
  bool get hasApiKey => _service.hasApiKey;

  static const List<String> quickPrompts = [
    'Recommend the best nearby boarding houses under ₱5,000/mo',
    'Compare the top-rated stays with Wi-Fi and study area',
    'What should a Filipino student check before signing a contract?',
  ];

  Future<void> sendMessage({
    required String text,
    required List<BoardingHouse> activeListings,
    required String activeLocation,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isSending) return;

    final priorHistory = List<ChatMessage>.from(_messages);
    final userMessage = ChatMessage(
      id: 'u_${DateTime.now().microsecondsSinceEpoch}',
      text: trimmed,
      isUser: true,
      timestamp: DateTime.now(),
    );

    _messages = [..._messages, userMessage];
    _isSending = true;
    notifyListeners();

    try {
      final reply = await _service.sendMessage(
        prompt: trimmed,
        history: priorHistory,
        activeListings: activeListings,
        activeLocation: activeLocation,
      );
      _messages = [
        ..._messages,
        ChatMessage(
          id: 'a_${DateTime.now().microsecondsSinceEpoch}',
          text: reply,
          isUser: false,
          timestamp: DateTime.now(),
        ),
      ];
    } on GeminiApiException catch (e) {
      _messages = [
        ..._messages,
        ChatMessage(
          id: 'e_${DateTime.now().microsecondsSinceEpoch}',
          text: e.message,
          isUser: false,
          timestamp: DateTime.now(),
          isError: true,
        ),
      ];
    } catch (_) {
      _messages = [
        ..._messages,
        ChatMessage(
          id: 'e_${DateTime.now().microsecondsSinceEpoch}',
          text: 'Unable to reach Gemini right now. Please try again.',
          isUser: false,
          timestamp: DateTime.now(),
          isError: true,
        ),
      ];
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  void clearChat() {
    _messages = [_messages.first];
    notifyListeners();
  }
}
