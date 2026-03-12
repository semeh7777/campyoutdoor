import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:pfe_app/screens/admin_dashboard.dart';
import 'package:pfe_app/screens/forgetpass.dart';
import 'package:pfe_app/screens/navigation.dart';
import 'package:pfe_app/screens/navigation_admin.dart';
import 'package:pfe_app/screens/register_screen.dart';
import 'package:pfe_app/services/auth_service.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}


class _LoginState extends State<Login> {
  final _formloginkey = GlobalKey<FormState>();
  final TextEditingController controllerEmail = TextEditingController();
  final TextEditingController controllerPassword = TextEditingController();
  bool obscurePassword = true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: SingleChildScrollView(
        child: Container(
          child: Column(
            children: [
              SizedBox(height: 50),
              Icon(Icons.forest, size: 100,
              color: Color(0xFF27BA65)),
              SizedBox(height: 20),
              Align(
                alignment: Alignment.center,
              child:Text("Bienvenu(e)",
                style: TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 26,
                fontWeight: FontWeight.bold,
                fontFamily:'Inter'),
              ),),
              SizedBox(height: 20),
              Align(
                alignment: Alignment.center,
              child: Text("Connectez-vous pour continuer ",
                  style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  fontFamily:'Inter'))),
              SizedBox(height: 30,),
              Padding(padding:
              const EdgeInsets.only(left: 25, right: 25),
              child: Container(
                child: Form(
                  key: _formloginkey,
                  child: Column(
                  children:[
                    Align(
                      alignment:Alignment.centerLeft,
                      child: Text("Adresse email ",
                      style: TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        fontFamily:'Inter',
                      ),
                      ),
                    ),
                    SizedBox(height: 10,),
                    TextFormField(
                      controller: controllerEmail,
                      validator: (value) {
                        if(value == null || value.trim().isEmpty){
                          return "Email vide";
                        }
                        final emailRegex = RegExp(
                            r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                        if (!emailRegex.hasMatch(value)){
                          return "Entrez un email correct";
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        hintText: "exemple@gmail.com ",
                        hintStyle: TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          fontFamily:'Inter',
                        ),
                        prefixIcon:Icon(Icons.email, color:Color(0xFF27BA65)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(17),
                            borderSide: BorderSide(
                              color: Color.fromARGB(255, 133, 130, 130),
                              width: 2,
                            )
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(17),
                            borderSide: BorderSide(
                              color: Color(0xFF27BA65),
                              width: 2,
                          ) 
                         ),
                      ),
                    ),
                    SizedBox(height: 20,),
                    Align(
                      alignment:Alignment.centerLeft,
                      child: Text("Mot de passe",
                      style: TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        fontFamily:'Inter',),),
                    ),
                    SizedBox(height: 10,),
                    TextFormField(
                      controller: controllerPassword,
                      obscureText: obscurePassword,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Mot de passe vide";
                        }

                        final passwordRegex = RegExp(
                            r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&]).{8,}$');

                        if (!passwordRegex.hasMatch(value)) {
                          return "Entrez un mot de passe valide";
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        hintText: "••••••••",
                        hintStyle: TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          fontFamily:'Inter',
                          ),
                          prefixIcon:Icon(Icons.lock, color:Color(0xFF27BA65)),
                          suffixIcon:IconButton( 
                            icon:Icon(
                            obscurePassword ?
                            Icons.visibility_off:
                            Icons.visibility ,
                            color: Color(0xFF9CA3AF) ),
                            onPressed: (){
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            }
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(17),
                              ),
                              enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(17),
                            borderSide: BorderSide(
                              color: Color.fromARGB(255, 133, 130, 130),
                              width: 2,
                            )
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(17),
                            borderSide: BorderSide(
                              color: Color(0xFF27BA65),
                              width: 2,
                          ) 
                         ),
                        ),
                        ),
                        SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: (){
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgetPassword()));
                        }, 
                        child: Text("Mot de passe oublié ?",
                        style: TextStyle(
                          color: Color(0xFF27BA65),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          fontFamily:'Inter',
                        ),))
                        ),
                        SizedBox(height:15),
                        Container(
                          height: 54,
                          width: 360,
                          decoration: BoxDecoration(
                            color:Color(0xFF27BA65),
                            borderRadius: BorderRadius.circular(17)
                          ),
                          child:CupertinoButton(
                            child: Text("Se connecter",
                            style: TextStyle(
                            color: Color(0xFFFFFFFF),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily:'Inter',
                          ),),
                          onPressed: () async {
                            if (_formloginkey.currentState!.validate()) {
                              final success = await AuthService.login(
                                controllerEmail.text.trim(),
                                controllerPassword.text,
                              );
                              if (success) {
                                final user = await AuthService.getCurrentUser();
                                if (user['role'] == 'admin') {
                                  if (context.mounted) {
                                    Navigator.pushReplacement(
                                        context, MaterialPageRoute(builder: (_) => const NavigationAdmin()));
                                  }
                                } else {
                                  if (context.mounted) {
                                    Navigator.pushReplacement(
                                        context, MaterialPageRoute(builder: (_) => const Navigation()));
                                  }
                                }
                              } else {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Email ou mot de passe invalide")),
                                  );
                                }
                              }
                            } else {
                              print("Form invalide");
                            }
                          }),
                        ),
                        SizedBox(height:20),
                        Padding(
                          padding: const EdgeInsets.only(left: 70),
                            child: Row(
                              children: [
                                Text("Pas encore de compte ?",
                                style:TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  fontFamily:'Inter',
                                ),),
                                TextButton(
                                  onPressed: (){
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => const Register()));
                                  },
                                 child: Text("S'inscrire",
                                 style: TextStyle(
                                  color: Color(0xFF27BA65),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  fontFamily:'Inter',
                                 ),
                                 ),
                                 ),
                              ],
                            ),
                          ),
                        


                  ],
                ),

              ),
              ),
              ),

              
            ],
          ),
        ),
      ),

    );
  }
}