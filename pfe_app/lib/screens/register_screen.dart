import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:pfe_app/services/auth_service.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final _formRegisterKey = GlobalKey<FormState>();

  final TextEditingController controllerName = TextEditingController();
  final TextEditingController controllerEmail = TextEditingController();
  final TextEditingController controllerPassword = TextEditingController();
  final TextEditingController controllerConfirmPassword = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  @override
  void dispose() {
    controllerName.dispose();
    controllerEmail.dispose();
    controllerPassword.dispose();
    controllerConfirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 50),

            const Icon(
              Icons.forest,
              size: 100,
              color: Color(0xFF27BA65),
            ),

            const SizedBox(height: 20),

            const Text(
              "Créer un compte",
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 26,
                fontWeight: FontWeight.bold,
                fontFamily: 'Inter',
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Inscrivez-vous pour continuer",
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 16,
                fontWeight: FontWeight.w400,
                fontFamily: 'Inter',
              ),
            ),

            const SizedBox(height: 30),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Form(
                key: _formRegisterKey,
                child: Column(
                  children: [

                    /// NOM
                    _buildLabel("Nom complet"),
                    const SizedBox(height: 10),
                    _buildTextField(
                      controller: controllerName,
                      hint: "Votre nom",
                      icon: Icons.person,
                      validator: (value) =>
                          value == null || value.isEmpty
                              ? "Nom obligatoire"
                              : null,
                    ),

                    const SizedBox(height: 20),

                    /// EMAIL
                    _buildLabel("Adresse email"),
                    const SizedBox(height: 10),
                    _buildTextField(
                      controller: controllerEmail,
                      hint: "exemple@gmail.com",
                      icon: Icons.email,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Email vide";
                        }
                        final emailRegex = RegExp(
                            r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                        if (!emailRegex.hasMatch(value)) {
                          return "Entrer correcte email";
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    /// PASSWORD
                    _buildLabel("Mot de passe"),
                    const SizedBox(height: 10),
                    _buildTextField(
                      controller: controllerPassword,
                      hint: "••••••••",
                      icon: Icons.lock,
                      obscure: obscurePassword,
                      suffix: IconButton(
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: const Color(0xFF9CA3AF),
                        ),
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                      ),
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return "Minimum 6 caractères";
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    /// CONFIRM PASSWORD
                    _buildLabel("Confirmer mot de passe"),
                    const SizedBox(height: 10),
                    _buildTextField(
                      controller: controllerConfirmPassword,
                      hint: "••••••••",
                      icon: Icons.lock,
                      obscure: obscureConfirmPassword,
                      suffix: IconButton(
                        icon: Icon(
                          obscureConfirmPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: const Color(0xFF9CA3AF),
                        ),
                        onPressed: () {
                          setState(() {
                            obscureConfirmPassword =
                                !obscureConfirmPassword;
                          });
                        },
                      ),
                      validator: (value) {
                        if (value != controllerPassword.text) {
                          return "Les mots de passe ne correspondent pas";
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 30),

                    /// BOUTON INSCRIPTION
                    Container(
                      height: 54,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF27BA65),
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: CupertinoButton(
                        padding: EdgeInsets.zero,
                        child: const Text(
                          "S'inscrire",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Inter',
                          ),
                        ),
                        onPressed: () async {
                          if (_formRegisterKey.currentState!.validate()) {
                            final success = await AuthService.register(
                              controllerName.text.trim(),
                              controllerEmail.text.trim(),
                              controllerPassword.text,
                            );
                            if (success && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Inscription réussie. Connectez-vous!")),
                              );
                              Navigator.pop(context);
                            } else if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Échec de l'inscription")),
                              );
                            }
                          }
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// RETOUR LOGIN
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Déjà un compte ? ",
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 14,
                            fontFamily: 'Inter',
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            "Se connecter",
                            style: TextStyle(
                              color: Color(0xFF27BA65),
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF0F172A),
          fontSize: 14,
          fontFamily: 'Inter',
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    bool obscure = false,
    Widget? suffix,
    
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: Color(0xFF9CA3AF),
          fontSize: 14,
          fontFamily: 'Inter',
        ),
        prefixIcon: Icon(icon, color: const Color(0xFF27BA65)),
        suffixIcon: suffix,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(
            color: Color(0xFFD1D5DB),
            width: 2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(
            color: Color(0xFF27BA65),
            width: 2,
          ),
        ),
      ),
    );
  }
}