import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pfe_app/provider/auth_provider.dart';
import 'package:pfe_app/core/utils/app_utils.dart';
import 'package:pfe_app/screens/auth/forgetpass.dart'; 
import 'package:pfe_app/screens/auth/register_screen.dart';
import 'package:pfe_app/screens/navigation/navigation.dart';
import 'package:pfe_app/screens/navigation/navigation_guide_camping.dart';
import 'package:pfe_app/screens/navigation/navigation_guide_sortie.dart';
import 'package:pfe_app/widgets/buttons/custom_button.dart';
import 'package:pfe_app/widgets/input/custom_input.dart';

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

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();

    final result = await authProvider.login(
      controllerEmail.text.trim(),
      controllerPassword.text,
    );

    if (result['success']) {
      final user = authProvider.user;
      final role = user?.role;

      if (mounted) {
        final normalizedRole = role?.trim().toLowerCase();
        if (normalizedRole == 'user') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const Navigation()),
          );
        } else if (normalizedRole != null && normalizedRole.startsWith('guide')) {
          if (user?.siteId != null) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const NavigationGuideCamping()),
            );
          } else if (user?.sortieId != null) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const NavigationGuideSortie()),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const Navigation()),
            );
          }
        }
      }
    } else {
      if (mounted) {
        AppUtils.showSnackBar(
          context,
          result['message'] ?? "Email ou mot de passe invalide",
          isError: true,
        );
      }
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
                  isLoading: context.watch<AuthProvider>().isLoading,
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
