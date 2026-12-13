import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:boarding_house_finder/core/utils/env_config.dart';
import 'package:boarding_house_finder/core/utils/formatters.dart';
import 'package:boarding_house_finder/features/assistant/models/chat_message.dart';
import 'package:boarding_house_finder/features/listings/models/boarding_house.dart';

class GeminiApiException implements Exception {
  const GeminiApiException(this.message, {this.isOffline = false});

  final String message;
  final bool isOffline;

  @override
  String toString() => message;
}

/// Live Gemini API client grounded on the student's active Philippine listings.
/// Tries the Gemini Developer API first and falls back to Vertex AI Express
/// Mode if the key is scoped exclusively to Vertex AI.
class GeminiAssistantService {
  GeminiAssistantService({
    http.Client? client,
    this.apiKeyOverride,
    this.modelOverride,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String? apiKeyOverride;
  final String? modelOverride;

  String get apiKey => (apiKeyOverride ?? EnvConfig.geminiApiKey).trim();
  String get model => (modelOverride ?? EnvConfig.geminiModel).trim();
  bool get hasApiKey => apiKey.isNotEmpty;

  Future<String> sendMessage({
    required String prompt,
    required List<ChatMessage> history,
    required List<BoardingHouse> activeListings,
    required String activeLocation,
  }) async {
    if (!hasApiKey) {
      throw const GeminiApiException(
        'Gemini API key is not configured yet. Run with --dart-define-from-file=.env to activate live Gemini answers.',
      );
    }

    final systemInstruction = _buildSystemInstruction(
      activeListings: activeListings,
      activeLocation: activeLocation,
    );

    final contents = <Map<String, dynamic>>[];
    for (final msg in history.where((m) => !m.isError).take(12)) {
      contents.add({
        'role': msg.isUser ? 'user' : 'model',
        'parts': [
          {'text': msg.text},
        ],
      });
    }
    contents.add({
      'role': 'user',
      'parts': [
        {'text': prompt.trim()},
      ],
    });

    final payload = jsonEncode({
      'systemInstruction': {
        'parts': [
          {'text': systemInstruction},
        ],
      },
      'contents': contents,
      'generationConfig': {
        'temperature': 0.5,
        'maxOutputTokens': 700,
      },
    });

    final primaryUri = Uri.https(
      'generativelanguage.googleapis.com',
      '/v1beta/models/$model:generateContent',
    );

    final fallbackUri = Uri.https(
      'aiplatform.googleapis.com',
      '/v1/publishers/google/models/$model:generateContent',
    );

    try {
      var response = await _postGenerate(primaryUri, payload);
      if (response.statusCode == 400 ||
          response.statusCode == 401 ||
          response.statusCode == 403 ||
          response.statusCode == 404) {
        final fallback = await _postGenerate(fallbackUri, payload);
        if (fallback.statusCode == 200) {
          response = fallback;
        }
      }

      if (response.statusCode != 200) {
        String detail = 'HTTP ${response.statusCode}';
        try {
          final parsed = jsonDecode(response.body) as Map<String, dynamic>;
          final err = parsed['error'] as Map<String, dynamic>?;
          if (err?['message'] is String) {
            detail = err!['message'] as String;
          }
        } catch (_) {}
        throw GeminiApiException('Gemini API error: $detail');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = (data['candidates'] as List<dynamic>?) ?? const [];
      if (candidates.isEmpty) {
        throw const GeminiApiException(
          'Gemini did not return a response. Please try rephrasing your question.',
        );
      }

      final content =
          (candidates.first as Map<String, dynamic>)['content']
              as Map<String, dynamic>?;
      final parts = (content?['parts'] as List<dynamic>?) ?? const [];
      final text = parts
          .whereType<Map<String, dynamic>>()
          .map((p) => p['text'] as String? ?? '')
          .join()
          .trim();

      if (text.isEmpty) {
        throw const GeminiApiException('Received an empty response from Gemini.');
      }
      return text;
    } on SocketException {
      throw const GeminiApiException(
        'No internet connection. Please check your connection and try again.',
        isOffline: true,
      );
    } on http.ClientException {
      throw const GeminiApiException(
        'Unable to reach Gemini right now. Please check your internet connection and try again.',
        isOffline: true,
      );
    }
  }

  Future<http.Response> _postGenerate(Uri uri, String payload) {
    return _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          body: payload,
        )
        .timeout(const Duration(seconds: 25));
  }

  String _buildSystemInstruction({
    required List<BoardingHouse> activeListings,
    required String activeLocation,
  }) {
    final buffer = StringBuffer()
      ..writeln(
        'You are the StayFinder AI Assistant helping college and university students across the Philippines find, compare, and evaluate boarding houses.',
      )
      ..writeln(
        'Tone: friendly, welcoming, concise, practical. Use Philippine Pesos (₱), meters/kilometers (m/km), and DD/MM/YYYY dates.',
      )
      ..writeln(
        'Never invent rental prices or facts that are not in the provided listings; if a listing has no monthly rate recorded yet, say "Rate not listed yet — contact owner".',
      )
      ..writeln('Current search area: $activeLocation.');

    if (activeListings.isNotEmpty) {
      buffer.writeln('\nLive loaded boarding houses:');
      for (final item in activeListings.take(15)) {
        final rent = AppFormatters.formatPeso(item.monthlyRent, perMonth: true);
        final dist = AppFormatters.formatDistance(item.distanceMeters);
        final amenities = item.amenities.isEmpty
            ? 'Not specified'
            : item.amenities.join(', ');
        buffer.writeln(
          '- ${item.name} | Rent: $rent | Rating: ${item.rating.toStringAsFixed(1)} (${item.reviewCount} reviews) | Room: ${item.roomType} | Gender: ${item.genderPreference} | Status: ${item.availabilityStatus} | Distance: $dist | Amenities: $amenities | Address: ${item.address}',
        );
      }
    } else {
      buffer.writeln(
        '\nNo live listings are currently loaded in the viewport yet. Still answer student boarding house questions helpfully and suggest searching a Philippine school or city on the Map or Explore tab.',
      );
    }
    return buffer.toString();
  }
}
