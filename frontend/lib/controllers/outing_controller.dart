import 'dart:convert'; //bech nesta3mil jsonDecode fiha bech nconvertiw response mta3 api
import 'package:pfe_app/models/outing_model.dart'; //model mta3 outing li fih les champs mta3 sortie w fonction fromJson bech nconvertiw data mta3 api lobjet OutingModel
import 'package:pfe_app/services/api_service.dart'; //service mta3 api li fih les fonctions mta3 get, post, put, w delete bech nesta3milhom fiha bech naamel appels mta3 api fi controller mta3 outing

class OutingController { //controller mta3 outing li fih les fonctions mta3 getAllOutings, createOuting, updateOuting, w deleteOuting bech nesta3milhom fi les screens mta3 outing
  OutingController._();
  static final OutingController instance = OutingController._();

  Future<List<OutingModel>> getAllOutings() async { //fonction mta3 getAllOutings, tasta3mil ApiService bech taamel get request lel endpoint /sorties w traja3 liste mta3 OutingModel
    final response = await ApiService.get('/sorties');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body); //nconvertiw response body llist dynamic w nmapiwha llist mta3 OutingModel bech ntraja3ha
      return data.map((e) => OutingModel.fromJson(e)).toList(); //map bech nconvertiw kol element mta3 data lobjet OutingModel w nconvertiwha llist
    }
    return [];
  }

  Future<bool> createOuting(Map<String, dynamic> data) async { //fonction mta3 createOuting, tasta3mil ApiService bech taamel post request lel endpoint /sorties w traja3 true ki ykoun sortie m3ayena w false ki ykoun fashl
    final response = await ApiService.post('/sorties', data);
    return response.statusCode == 201;
  }

  Future<bool> updateOuting(int id, Map<String, dynamic> data) async { //fonction mta3 updateOuting, tasta3mil ApiService bech taamel put request lel endpoint /sorties/{id} w traja3 true ki ykoun sortie m3ayena w false ki ykoun fashl
    final response = await ApiService.put('/sorties/$id', data);
    return response.statusCode == 200;
  }

  Future<bool> deleteOuting(int id) async { //fonction mta3 deleteOuting, tasta3mil ApiService bech taamel delete request lel endpoint /sorties/{id} w traja3 true ki ykoun sortie mas7oua w false ki ykoun fashl
    final response = await ApiService.delete('/sorties/$id');
    return response.statusCode == 200;
  }
}
