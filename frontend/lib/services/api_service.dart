import 'dart:convert';
import 'package:http/http.dart' as http; // bech nesta3mil http package bech naamel les requetes lel api
import 'package:shared_preferences/shared_preferences.dart'; // bech nesta3mil shared_preferences bech n7otou fih token mta3 authentication w nasta3milouh fi les requetes lel api li y7ebou token fi header mta3hom
import '../config/api_config.dart';

class ApiService { //service mta3 api li fih les fonctions mta3 get, post, put, w delete bech nesta3milhom fi les controllers bech naamel appels mta3 api fi controllers mta3 user, site, w outing. Fiha zeda fonction uploadFile bech nesta3milha fi controller mta3 user bech naamel upload lprofile picture mta3 user.
  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<http.Response> get(String endpoint) async { //fonction mta3 get, tasta3mil http package bech taamel get request lel endpoint li t3tiha w traja3 response mta3ha. Fiha zeda headers li fih token mta3 authentication ki ykoun mawjouda fi shared_preferences.
    final headers = await _getHeaders();
    return await http.get(Uri.parse('${ApiConfig.baseUrl}$endpoint'), headers: headers);
  }

  static Future<http.Response> post(String endpoint, Map<String, dynamic> body) async { // fonction mta3 post, tasta3mil http package bech taamel post request lel endpoint li t3tiha w traja3 response mta3ha. Fiha zeda headers li fih token mta3 authentication ki ykoun mawjouda fi shared_preferences w body li tconvertiwha ljson bech tab3athha lel api.
    final headers = await _getHeaders();
    return await http.post(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );
  }

  static Future<http.Response> put(String endpoint, Map<String, dynamic> body) async { 
    final headers = await _getHeaders();
    return await http.put(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );
  }

  static Future<http.Response> patch(String endpoint, Map<String, dynamic> body) async { 
    final headers = await _getHeaders();
    return await http.patch(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );
  }

  static Future<http.Response> delete(String endpoint) async { // fonction mta3 delete, tasta3mil http package bech taamel delete request lel endpoint li t3tiha w traja3 response mta3ha. Fiha zeda headers li fih token mta3 authentication ki ykoun mawjouda fi shared_preferences.
    final headers = await _getHeaders();
    return await http.delete(Uri.parse('${ApiConfig.baseUrl}$endpoint'), headers: headers);
  }

  static Future<http.Response> uploadFile(String endpoint, String filePath) async { //fonction mta3 uploadFile, tasta3mil http package bech taamel post request lel endpoint li t3tiha w traja3 response mta3ha. Fiha zeda headers li fih token mta3 authentication ki ykoun mawjouda fi shared_preferences w filePath li tconvertiwha lMultipartFile bech tab3athha lel api.
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    
    var request = http.MultipartRequest('POST', Uri.parse('${ApiConfig.baseUrl}$endpoint'));
    
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    
    request.files.add(await http.MultipartFile.fromPath('file', filePath));
    
    var streamedResponse = await request.send();
    return await http.Response.fromStream(streamedResponse);
  }

  // Evaluation Methods
  static Future<http.Response> getEvaluations(String type, int id) async {
    return await get('/evaluations/$type/$id');
  }

  static Future<http.Response> submitEvaluation({
    required int userId,
    int? siteId,
    int? sortieId,
    required int note,
    String? commentaire,
  }) async {
    return await post('/evaluations', {
      'user_id': userId,
      'site_id': siteId,
      'sortie_id': sortieId,
      'note': note,
      'commentaire': commentaire,
    });
  }
}
