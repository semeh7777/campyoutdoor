import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pfe_app/provider/auth_provider.dart';
import 'package:pfe_app/core/utils/app_utils.dart';
import 'package:pfe_app/widgets/buttons/custom_button.dart';
import 'package:pfe_app/widgets/input/custom_input.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> { 
  final _formKey = GlobalKey<FormState>();
  final TextEditingController controllerName = TextEditingController();
  final TextEditingController controllerEmail = TextEditingController();
  final TextEditingController controllerPassword = TextEditingController();
  final TextEditingController controllerConfirmPassword =
      TextEditingController();
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;

  @override
  void dispose() {//dispose mta3 controllers bech nfara4 memory w netjaneb memory leaks
    controllerName.dispose();
    controllerEmail.dispose();
    controllerPassword.dispose();
    controllerConfirmPassword.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();

    try {
      final success = await authProvider.register(
        controllerName.text.trim(),
        controllerEmail.text.trim(),
        controllerPassword.text,
      );

      if (success && mounted) {
        AppUtils.showSnackBar(context, "Inscription réussie. Connectez-vous !");
        Navigator.pop(context);
      } else if (mounted) {
        AppUtils.showSnackBar(context, authProvider.error ?? "Échec de l'inscription", isError: true);
      }
    } catch (e) {
      if (mounted) AppUtils.showSnackBar(context, "Erreur: $e", isError: true);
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
                const SizedBox(height: 60),
                const Icon(Icons.forest, size: 80, color: Color(0xFF27BA65)),
                const SizedBox(height: 15),
                const Text(
                  "Créer un compte",
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Inscrivez-vous pour continuer",
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 16),
                ),
                const SizedBox(height: 30),
                AppTextField(
                  label: "Nom complet",
                  hintText: "Votre nom",
                  controller: controllerName,
                  prefixIcon: Icons.person,
                  validator: (v) =>
                      v == null || v.isEmpty ? "Nom obligatoire" : null,
                ),
                const SizedBox(height: 20),
                AppTextField(
                  label: "Adresse email",
                  hintText: "exemple@gmail.com",
                  controller: controllerEmail,
                  prefixIcon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.isEmpty) return "Email obligatoire";
                    if (!AppUtils.isValidEmail(v)) return "Email invalide";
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
                  validator: (v) =>
                      v == null || v.length < 6 ? "Min 6 caractères" : null,
                ),
                const SizedBox(height: 20),
                AppTextField(
                  label: "Confirmer mot de passe",
                  hintText: "••••••••",
                  controller: controllerConfirmPassword,
                  obscureText: obscureConfirmPassword,
                  prefixIcon: Icons.lock,
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureConfirmPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: const Color(0xFF9CA3AF),
                    ),
                    onPressed: () => setState(
                      () => obscureConfirmPassword = !obscureConfirmPassword,
                    ),
                  ),
                  validator: (v) => v != controllerPassword.text
                      ? "Mots de passe différents"
                      : null,
                ),
                const SizedBox(height: 35),
                AppPrimaryButton(
                  text: "S'inscrire",
                  isLoading: context.watch<AuthProvider>().isLoading,
                  onPressed: _handleRegister,
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Déjà un compte ? ",
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        "Se connecter",
                        style: TextStyle(
                          color: Color(0xFF27BA65),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
