import 'package:flutter/material.dart';
import 'package:pfe_app/controllers/auth_controller.dart';
import 'package:pfe_app/core/constants/app_constants.dart';
import 'package:pfe_app/core/utils/app_utils.dart';
import 'package:pfe_app/screens/auth/forgetpass.dart';
import 'package:pfe_app/screens/navigation/navigation.dart';
import 'package:pfe_app/screens/navigation/navigation_admin.dart';
import 'package:pfe_app/screens/auth/register_screen.dart';
import 'package:pfe_app/widgets/buttons/custom_button.dart';
import 'package:pfe_app/widgets/input/custom_input.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  // ─── Singleton controller ────────────────────────────────────────────────
  final _auth = AuthController.instance;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final success = await _auth.login(_emailCtrl.text, _passwordCtrl.text);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      final user = await _auth.getCurrentUser();
      if (!mounted) return;
      if (user['role'] == AppConstants.roleAdmin) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const NavigationAdmin()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Navigation()),
        );
      }
    } else {
      AppUtils.showSnackBar(
        context,
        'Email ou mot de passe invalide',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Column(
            children: [
              const SizedBox(height: 40),

              // ─── Logo ─────────────────────────────────────────────────────
              const Icon(Icons.forest, size: 100, color: Color(0xFF27BA65)),
              const SizedBox(height: 20),

              Text(
                'Bienvenu(e) sur\n${AppConstants.appName}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Connectez-vous pour continuer',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 16,
                  fontFamily: 'Inter',
                ),
              ),

              const SizedBox(height: 36),

              // ─── Form ─────────────────────────────────────────────────────
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Email
                    AppTextField(
                      controller: _emailCtrl,
                      label: 'Adresse email',
                      hintText: 'exemple@gmail.com',
                      prefixIcon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Email vide';
                        }
                        if (!AppUtils.isValidEmail(value)) {
                          return 'Entrez un email correct';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // Mot de passe
                    AppTextField(
                      controller: _passwordCtrl,
                      label: 'Mot de passe',
                      hintText: '••••••••',
                      prefixIcon: Icons.lock,
                      obscureText: _obscurePassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: const Color(0xFF9CA3AF),
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Mot de passe vide';
                        }
                        return null;
                      },
                    ),

                    // Mot de passe oublié
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ForgetPassword(),
                          ),
                        ),
                        child: const Text(
                          'Mot de passe oublié ?',
                          style: TextStyle(
                            color: Color(0xFF27BA65),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Bouton connexion
                    AppPrimaryButton(
                      label: 'Se connecter',
                      isLoading: _isLoading,
                      onPressed: _login,
                    ),

                    const SizedBox(height: 20),

                    // Lien inscription
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Pas encore de compte ?",
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 14,
                            fontFamily: 'Inter',
                          ),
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
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
