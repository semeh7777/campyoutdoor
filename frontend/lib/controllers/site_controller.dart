import 'dart:convert'; //bech nesta3mil jsonDecode fiha bech nconvertiw response mta3 api
import 'package:pfe_app/models/site_model.dart';
import 'package:pfe_app/services/api_service.dart';

class SiteController { //controller mta3 site li fih les fonctions mta3 getAllSites, createSite, updateSite, w deleteSite bech nesta3milhom fi les screens mta3 site
  SiteController._();
  static final SiteController instance = SiteController._();

  Future<List<SiteModel>> getAllSites() async { //fonction mta3 getAllSites, tasta3mil ApiService bech taamel get request lel endpoint /sites w traja3 liste mta3 SiteModel
    final response = await ApiService.get('/sites');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => SiteModel.fromJson(e)).toList();
    }
    return []; //ki ykoun fama erreur, traja3 liste fer4a
    }

  Future<bool> createSite(Map<String, dynamic> data) async { //fonction mta3 createSite, tasta3mil ApiService bech taamel post request lel endpoint /sites w traja3 true ki ykoun site m3ayena w false ki ykoun fashl
    final response = await ApiService.post('/sites', data);
    return response.statusCode == 201;
  }

  Future<bool> updateSite(int id, Map<String, dynamic> data) async { //fonction mta3 updateSite, tasta3mil ApiService bech taamel put request lel endpoint /sites/{id} w traja3 true ki ykoun site m3ayena w false ki ykoun fashl
    final response = await ApiService.put('/sites/$id', data);
    return response.statusCode == 200;
  }

  Future<bool> deleteSite(int id) async { //fonction mta3 deleteSite, tasta3mil ApiService bech taamel delete request lel endpoint /sites/{id} w traja3 true ki ykoun site mas7oua w false ki ykoun fashl
    final response = await ApiService.delete('/sites/$id');
    return response.statusCode == 200;
  }
}
