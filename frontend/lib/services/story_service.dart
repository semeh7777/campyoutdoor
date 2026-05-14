import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/story_model.dart';

class StoryService {
  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  FETCH all active stories
  // ──────────────────────────────────────────────────────────────────────────
  static Future<List<StoryModel>> fetchStories() async {
    final headers = await _headers();
    final resp = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/stories'),
      headers: headers,
    );
    if (resp.statusCode == 200) {
      final List<dynamic> data = jsonDecode(resp.body);
      return data
          .map((j) => StoryModel.fromJson(j as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Impossible de charger les stories');
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  CREATE a text story
  // ──────────────────────────────────────────────────────────────────────────
  static Future<bool> createTextStory({
    required String content,
    required String backgroundColor,
  }) async {
    final headers = await _headers();
    final resp = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/stories'),
      headers: headers,
      body: jsonEncode({
        'content': content,
        'media_type': 'text',
        'background_color': backgroundColor,
      }),
    );
    return resp.statusCode == 201;
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  CREATE a media story (image/video)
  // ──────────────────────────────────────────────────────────────────────────
  static Future<bool> createMediaStory({
    required File file,
    String? caption,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.baseUrl}/stories'),
    );
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (caption != null && caption.isNotEmpty) {
      request.fields['content'] = caption;
    }
    request.files.add(await http.MultipartFile.fromPath('media', file.path));

    final streamed = await request.send();
    return streamed.statusCode == 201;
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  DELETE own story
  // ──────────────────────────────────────────────────────────────────────────
  static Future<bool> deleteStory(int storyId) async {
    final headers = await _headers();
    final resp = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/stories/$storyId'),
      headers: headers,
    );
    return resp.statusCode == 200;
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  MARK story as viewed
  // ──────────────────────────────────────────────────────────────────────────
  static Future<void> markViewed(int storyId) async {
    try {
      final headers = await _headers();
      await http.post(
        Uri.parse('${ApiConfig.baseUrl}/stories/$storyId/view'),
        headers: headers,
      );
    } catch (_) {}
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  REACT to a story
  // ──────────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> reactToStory(
      int storyId, String reactionType) async {
    final headers = await _headers();
    final resp = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/stories/$storyId/react'),
      headers: headers,
      body: jsonEncode({'reaction_type': reactionType}),
    );
    if (resp.statusCode == 200) {
      return jsonDecode(resp.body) as Map<String, dynamic>;
    }
    throw Exception('Erreur lors de la réaction');
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  FETCH replies for a story
  // ──────────────────────────────────────────────────────────────────────────
  static Future<List<StoryReply>> fetchReplies(int storyId) async {
    final headers = await _headers();
    final resp = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/stories/$storyId/replies'),
      headers: headers,
    );
    if (resp.statusCode == 200) {
      final List<dynamic> data = jsonDecode(resp.body);
      return data
          .map((j) => StoryReply.fromJson(j as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Impossible de charger les réponses');
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  POST a reply to a story
  // ──────────────────────────────────────────────────────────────────────────
  static Future<StoryReply?> replyToStory(int storyId, String content) async {
    final headers = await _headers();
    final resp = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/stories/$storyId/replies'),
      headers: headers,
      body: jsonEncode({'content': content}),
    );
    if (resp.statusCode == 201) {
      return StoryReply.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
    }
    return null;
  }
}
