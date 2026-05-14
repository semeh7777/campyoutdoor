import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/post_model.dart';

class PostService {
  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  POSTS
  // ──────────────────────────────────────────────────────────────────────────

  static Future<List<PostModel>> fetchPosts() async {
    final headers = await _headers();
    final resp = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/posts'),
      headers: headers,
    );
    if (resp.statusCode == 200) {
      final List<dynamic> data = jsonDecode(resp.body);
      return data.map((j) => PostModel.fromJson(j as Map<String, dynamic>)).toList();
    }
    throw Exception('Impossible de charger le fil d\'actualité');
  }

  static Future<bool> createPost({
    required String content,
    required List<File> mediaFiles,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.baseUrl}/posts'),
    );
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    request.fields['content'] = content;

    for (final file in mediaFiles) {
      request.files.add(await http.MultipartFile.fromPath('media', file.path));
    }

    final streamed = await request.send();
    return streamed.statusCode == 201;
  }

  static Future<bool> updatePost(int postId, String content) async {
    final headers = await _headers();
    final resp = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/posts/$postId'),
      headers: headers,
      body: jsonEncode({'content': content}),
    );
    return resp.statusCode == 200;
  }

  static Future<bool> hidePost(int postId) async {
    final headers = await _headers();
    final resp = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/posts/hide'),
      headers: headers,
      body: jsonEncode({'post_id': postId}),
    );
    return resp.statusCode == 200;
  }

  static Future<bool> deletePost(int postId) async {
    final headers = await _headers();
    final resp = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/posts/$postId'),
      headers: headers,
    );
    return resp.statusCode == 200;
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  REACTIONS
  // ──────────────────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> reactToPost(
      int postId, String reactionType) async {
    final headers = await _headers();
    final resp = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/posts/$postId/react'),
      headers: headers,
      body: jsonEncode({'reaction_type': reactionType}),
    );
    if (resp.statusCode == 200) return jsonDecode(resp.body) as Map<String, dynamic>;
    throw Exception('Erreur lors de la réaction');
  }

  // ──────────────────────────────────────────────────────────────────────────
  //  COMMENTS
  // ──────────────────────────────────────────────────────────────────────────

  static Future<List<PostComment>> fetchComments(int postId) async {
    final headers = await _headers();
    final resp = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/posts/$postId/comments'),
      headers: headers,
    );
    if (resp.statusCode == 200) {
      final List<dynamic> data = jsonDecode(resp.body);
      return data
          .map((j) => PostComment.fromJson(j as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Impossible de charger les commentaires');
  }

  static Future<PostComment?> addComment(int postId, String content) async {
    final headers = await _headers();
    final resp = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/posts/$postId/comments'),
      headers: headers,
      body: jsonEncode({'content': content}),
    );
    if (resp.statusCode == 201) {
      return PostComment.fromJson(
          jsonDecode(resp.body) as Map<String, dynamic>);
    }
    return null;
  }

  static Future<bool> deleteComment(int commentId) async {
    final headers = await _headers();
    final resp = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/posts/comments/$commentId'),
      headers: headers,
    );
    return resp.statusCode == 200;
  }
}
