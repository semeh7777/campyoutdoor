import 'package:flutter/material.dart';
import 'package:pfe_app/controllers/auth_controller.dart';
import 'package:pfe_app/core/utils/app_utils.dart';
import 'package:pfe_app/widgets/buttons/custom_button.dart';
import 'package:pfe_app/widgets/input/custom_input.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailCtrl = TextEditingController();
  bool _isLoading = false;

  // ─── Singleton controller ────────────────────────────────────────────────
  final _auth = AuthController.instance;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final success = await _auth.forgotPassword(_emailCtrl.text);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      AppUtils.showSnackBar(context, 'Lien de réinitialisation envoyé');
      Navigator.pop(context);
    } else {
      AppUtils.showSnackBar(
        context,
        "Erreur lors de l'envoi de l'email",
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

              const Text(
                'Mot de passe oublié',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Entrez votre email pour recevoir un lien de réinitialisation',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 15,
                    fontFamily: 'Inter',
                  ),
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

                    const SizedBox(height: 30),

                    AppPrimaryButton(
                      label: 'Envoyer',
                      isLoading: _isLoading,
                      onPressed: _resetPassword,
                    ),

                    const SizedBox(height: 16),

                    AppOutlinedButton(
                      label: 'Retour à la connexion',
                      icon: Icons.arrow_back_rounded,
                      onPressed: () => Navigator.pop(context),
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
