import 'package:pfe_app/services/auth_service.dart'; //service mta3 auth li fih les fonctions mta3 login, register, forgot password, w logout

class AuthController {
  AuthController._(); //constructor privé bech manajmouchou ninstanciwhou min barra, w bech nforceiw l'utilisation de l'instance singleton
  static final AuthController instance = AuthController._();

  Future<Map<String, dynamic>> login(String email, String password) async { //fonction mta3 login, tasta3mil AuthService bech taamel login w traja3 response mta3ha
    return await AuthService.login(email, password); //traja3 map fiha success, token, user, w message
  }

  Future<void> logout() async { //fonction mta3 logout, tasta3mil AuthService bech taamel logout w tmas7 token w user men local storage
    await AuthService.logout(); 
  }

  Future<bool> register(Map<String, dynamic> userData) async { //fonction mta3 register, tasta3mil AuthService bech taamel register w traja3 true ki ykoun register naja7 w false ki ykoun fashl
    return await AuthService.register(
      userData['name'] ?? userData['nom'],
      userData['email'],
      userData['password'],
    );
  }

  Future<bool> forgotPassword(String email) async { //fonction mta3 forgot password, tasta3mil AuthService bech taamel forgot password w traja3 true ki ykoun email envoyé w false ki ykoun fashl
    return await AuthService.forgotPassword(email);
  }
}
