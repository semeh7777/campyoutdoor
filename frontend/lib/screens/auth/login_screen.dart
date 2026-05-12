import 'package:flutter/material.dart'; //mta3 design
import 'package:pfe_app/controllers/auth_controller.dart'; //mta3 controller mta3 login 
import 'package:pfe_app/core/utils/app_utils.dart'; //mta3 utils li fih validation mta3 email w affichage mta3 snack bar
import 'package:pfe_app/screens/auth/forgetpass.dart'; 
import 'package:pfe_app/screens/auth/register_screen.dart';
import 'package:pfe_app/screens/navigation/navigation.dart';
import 'package:pfe_app/screens/navigation/navigation_guide_camping.dart';
import 'package:pfe_app/screens/navigation/navigation_guide_sortie.dart';
import 'package:pfe_app/services/auth_service.dart'; //mta3 service mta3 auth li fih fonction getCurrentUser li na3mlou biha role mta3 user ba3d login
import 'package:pfe_app/widgets/buttons/custom_button.dart'; //mta3 bouton mta3 login
import 'package:pfe_app/widgets/input/custom_input.dart'; //mta3 input mta3 email w password

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState(); //mta3 state mta3 login
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>(); //mta3 form key li na3mlou biha validation mta3 form
  final TextEditingController controllerEmail = TextEditingController(); // controller mta3 email
  final TextEditingController controllerPassword = TextEditingController(); // controller mta3 password
  bool obscurePassword = true; //bech n7ebou n3mlou password masquer wala nwarriwouh b click 3la icon
  bool isLoading = false; //bech n7ebou nwarriwou loading indicator 3la bouton mta3 login waqt li user y3ml click w n5alih yesta3mlouh 7ata ykml login process

  @override
  void dispose() { //bech n7ebou n3mlou dispose l controllers mta3 email w password bech nfree memory w n7awlou n9alil memory leaks
    controllerEmail.dispose(); // dispose mta3 email controller
    controllerPassword.dispose(); // dispose mta3 password controller
    super.dispose(); // dispose mta3 state mta3 login
  }

  Future<void> _handleLogin() async { //fonction li bech n7ebou n3mlouha waqt li user y3ml click 3la bouton mta3 login w bech t9oum b validation mta3 form w ba3d t9oum b login process w redirection 7asb role mta3 user
    if (!_formKey.currentState!.validate()) return; // validation mta3 form, ki ykoun 7aja ghalta f email wala password, validation t9oum b affichage mta3 message tahta input li fih l'erreur w ma t5allich user ykml login process hata y9oum b correction l'erreur

    setState(() => isLoading = true); // waqt li user y3ml click 3la login, n7ebou nwarriwou loading indicator 3la bouton mta3 login w n5alih yesta3mlouh 7ata ykml login process, bech n3mlou setState w nbadlou isLoading l true bech nwarriwou loading indicator

    try { // bech n7ebou n3mlou try catch bech nhandlei les erreurs li t9oum biha login process, ki ykoun 7aja ghalta f login process, catch t9oum b affichage mta3 message tahta bouton mta3 login w t5allich user y3rf chnouwa li sar ghalta
      final result = await AuthController.instance.login( // bech n7ebou n3mlou login process, bech n3mlou call l fonction login li fi AuthController w n3tiwha email w password li user 3mlhom input, w resultat mta3 login process ykoun f result, ki ykoun login successful, result['success'] t9oum b true w result['message'] t9oum b message tahta bouton mta3 login, ki ykoun login failed, result['success'] t9oum b false w result['message'] t9oum b message tahta bouton mta3 login li fih l'erreur
        controllerEmail.text.trim(), // email li user 3mlou input, bech n3mlou trim bech n7aydou les espaces li ykounou 7awlou email 
        controllerPassword.text, // password li user 3mlou input, ma n7awlouhouch trim bech n5alih kif ma howa, 7ata les espaces li ykounou 7awlou password
      );

      if (result['success']) {
        final currentUser = await AuthService.getCurrentUser(); // ba3d login successful, bech n3mlou call l fonction getCurrentUser li fi AuthService bech n7awlou njiwou role mta3 user li 3ml login w n5alih f currentUser, currentUser t9oum b map li fih les informations mta3 user li 3ml login, ki ykoun 7aja ghalta f getCurrentUser, currentUser t9oum b null
        final role = currentUser['role'];

        print("Role from SharedPreferences: '$role'");

        if (mounted) { // bech n7ebou n3mlou redirection 7asb role mta3 user
        final normalizedRole = role?.trim().toLowerCase(); // nahi espaces w y7awel role l lowercase
          if (normalizedRole == 'user') { 
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const Navigation()),
            );
          } else if (normalizedRole == 'guide_camping') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const NavigationGuideCamping()),
            );
          } else if (normalizedRole == 'guide_sortie') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const NavigationGuideSortie()),
            );
          }
        }
      } else {
        if (mounted) { // ki ykoun login failed, bech n7ebou nwarriwou message tahta bouton mta3 login li fih l'erreur, bech n3mlou check 3la mounted bech n5alih yesta3mlou context w nwarriwou snack bar, ki ykoun widget ma mountach, ma n5alihouch yesta3mlou context w ma nwarriwouch snack bar bech navoidou les erreurs li t9oum biha context 
          AppUtils.showSnackBar( 
            context,
            result['message'] ?? "Email ou mot de passe invalide",
            isError: true,
          );
        }
      }
    } catch (e) { // exeption
      if (mounted) {
        AppUtils.showSnackBar(
          context,
          "Une erreur est survenue",
          isError: true,
        );
      }
    } finally { 
      if (mounted) setState(() => isLoading = false); 
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView( // bech ykoun 3ana acces lkol chay fel ecran
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 80),
                const Icon(Icons.forest, size: 100, color: Color(0xFF27BA65)),
                const SizedBox(height: 20),
                const Text(
                  "Bienvenu(e)",
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Connectez-vous pour continuer",
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 16),
                ),
                const SizedBox(height: 40),
                AppTextField(
                  label: "Adresse email",
                  hintText: "exemple@gmail.com", //placeholder
                  controller: controllerEmail,
                  prefixIcon: Icons.email, //icon mta3 email f input
                  keyboardType: TextInputType.emailAddress, 
                  validator: (value) { 
                    if (value == null || value.isEmpty) return "Email vide";
                    if (!AppUtils.isValidEmail(value)) return "Email invalide";
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                AppTextField( //input mta3 password
                  label: "Mot de passe",
                  hintText: "••••••••",
                  controller: controllerPassword,
                  obscureText: obscurePassword, 
                  prefixIcon: Icons.lock,
                  suffixIcon: IconButton( //icon mta3 visibility
                    icon: Icon(
                      obscurePassword ? Icons.visibility_off : Icons.visibility, // ki ykoun password masqué, icon t9oum b visibility_off, w ki ykoun password morri, icon t9oum b visibility
                      color: const Color(0xFF9CA3AF),
                    ),
                    onPressed: () =>
                        setState(() => obscurePassword = !obscurePassword), // waqt li user y3ml click 3la icon mta3 visibility, n7ebou nbadlou obscurePassword l opposite mta3ha bech nwarriwou password w nmasquih b click 3la icon
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return "Mot de passe vide";
                    if (value.length < 6) return "Trop court (min 6)";
                    return null;
                  },
                ),
                Align( 
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ForgetPassword()),
                    ),
                    child: const Text(
                      "Mot de passe oublié ?",
                      style: TextStyle(
                        color: Color(0xFF27BA65),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                AppPrimaryButton(
                  text: "Se connecter",
                  isLoading: isLoading,
                  onPressed: _handleLogin,
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Pas encore de compte ?",
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const Register()),
                      ),
                      child: const Text(
                        "S'inscrire",
                        style: TextStyle(
                          color: Color(0xFF27BA65),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
