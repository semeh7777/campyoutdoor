import 'package:flutter/material.dart'; //design 
import 'package:pfe_app/controllers/auth_controller.dart'; //controller mta3 auth
import 'package:pfe_app/core/utils/app_utils.dart'; //utils mta3 app
import 'package:pfe_app/widgets/buttons/custom_button.dart'; //button mta3 app
import 'package:pfe_app/widgets/input/custom_input.dart'; //input mta3 app

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState(); //state mta3 forget password screen
}

class _ForgetPasswordState extends State<ForgetPassword> {
  final _formKey = GlobalKey<FormState>(); //key mta3 form bech najmou nvalidiw form w naccessiw lstate mta3ha
  final TextEditingController controllerEmail = TextEditingController();
  bool isLoading = false;

  @override
  void dispose() {
    controllerEmail.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async { //fonction mta3 reset password
    if (!_formKey.currentState!.validate()) return; 

    setState(() => isLoading = true); 

    try {
      final success = await AuthController.instance.forgotPassword(controllerEmail.text.trim()); 
      if (success && mounted) {
        AppUtils.showSnackBar(context, "Lien de réinitialisation envoyé par email");
        Navigator.pop(context);
      } else if (mounted) {
        AppUtils.showSnackBar(context, "Erreur lors de l'envoi de l'email", isError: true);
      }
    } catch (e) {
      if (mounted) AppUtils.showSnackBar(context, "Erreur: $e", isError: true);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView( //bech ykoun 3ana acces lkol chay fel ecran
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            children: [
              const SizedBox(height: 80),
              const Icon(Icons.forest, size: 100, color: Color(0xFF27BA65)),
              const SizedBox(height: 20),
              const Text(
                "Mot de passe oublié",
                style: TextStyle(color: Color(0xFF0F172A), fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                "Entrez votre email pour recevoir un lien de réinitialisation",
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF64748B), fontSize: 16),
              ),
              const SizedBox(height: 40),
              Form(
                key: _formKey,
                child: AppTextField(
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
              ),
              const SizedBox(height: 30),
              AppPrimaryButton(
                text: "Envoyer le lien",
                isLoading: isLoading,
                onPressed: _handleReset,
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Retour à la connexion",
                  style: TextStyle(color: Color(0xFF27BA65), fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}