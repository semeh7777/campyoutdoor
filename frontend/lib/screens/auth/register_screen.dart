import 'package:flutter/material.dart';
import 'package:pfe_app/controllers/auth_controller.dart';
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
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _confirmPasswordCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  // ─── Singleton controller ────────────────────────────────────────────────
  final _auth = AuthController.instance;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final success = await _auth.register(
      _nameCtrl.text,
      _emailCtrl.text,
      _passwordCtrl.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      AppUtils.showSnackBar(context, 'Inscription réussie. Connectez-vous !');
      Navigator.pop(context);
    } else {
      AppUtils.showSnackBar(context, "Échec de l'inscription", isError: true);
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

              const Text(
                'Créer un compte',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Inscrivez-vous pour continuer',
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
                    // Nom
                    AppTextField(
                      controller: _nameCtrl,
                      label: 'Nom complet',
                      hintText: 'Votre nom',
                      prefixIcon: Icons.person,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Nom obligatoire'
                          : null,
                    ),

                    const SizedBox(height: 20),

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
                        if (value == null || value.length < 6) {
                          return 'Minimum 6 caractères';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // Confirmer mot de passe
                    AppTextField(
                      controller: _confirmPasswordCtrl,
                      label: 'Confirmer mot de passe',
                      hintText: '••••••••',
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obscureConfirm,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: const Color(0xFF9CA3AF),
                        ),
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                      validator: (value) {
                        if (value != _passwordCtrl.text) {
                          return 'Les mots de passe ne correspondent pas';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 30),

                    // Bouton inscription
                    AppPrimaryButton(
                      label: "S'inscrire",
                      isLoading: _isLoading,
                      onPressed: _register,
                    ),

                    const SizedBox(height: 20),

                    // Lien connexion
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Déjà un compte ? ',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 14,
                            fontFamily: 'Inter',
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            'Se connecter',
                            style: TextStyle(
                              color: Color(0xFF27BA65),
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
