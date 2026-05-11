import 'package:flutter/material.dart';
import 'package:pfe_app/controllers/auth_controller.dart';
import 'package:pfe_app/core/utils/app_utils.dart';
import 'package:pfe_app/screens/auth/forgetpass.dart';
import 'package:pfe_app/screens/auth/register_screen.dart';
import 'package:pfe_app/screens/navigation/navigation.dart';
import 'package:pfe_app/screens/navigation/navigation_guide_camping.dart';
import 'package:pfe_app/screens/navigation/navigation_guide_sortie.dart';
import 'package:pfe_app/services/auth_service.dart';
import 'package:pfe_app/widgets/buttons/custom_button.dart';
import 'package:pfe_app/widgets/input/custom_input.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController controllerEmail = TextEditingController();
  final TextEditingController controllerPassword = TextEditingController();
  bool obscurePassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    controllerEmail.dispose();
    controllerPassword.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final result = await AuthController.instance.login(
        controllerEmail.text.trim(),
        controllerPassword.text,
      );

      if (result['success']) {
        final currentUser = await AuthService.getCurrentUser();
        final role = currentUser['role'];

        print("--- DEBUG REDIRECTION ---");
        print("Role from SharedPreferences: '$role'");

        if (mounted) {
          final normalizedRole = role?.trim().toLowerCase();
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
        if (mounted) {
          AppUtils.showSnackBar(
            context,
            result['message'] ?? "Email ou mot de passe invalide",
            isError: true,
          );
        }
      }
    } catch (e) {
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
      body: SingleChildScrollView(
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
                  hintText: "exemple@gmail.com",
                  controller: controllerEmail,
                  prefixIcon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Email vide";
                    if (!AppUtils.isValidEmail(value)) return "Email invalide";
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                AppTextField(
                  label: "Mot de passe",
                  hintText: "••••••••",
                  controller: controllerPassword,
                  obscureText: obscurePassword,
                  prefixIcon: Icons.lock,
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: const Color(0xFF9CA3AF),
                    ),
                    onPressed: () =>
                        setState(() => obscurePassword = !obscurePassword),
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
