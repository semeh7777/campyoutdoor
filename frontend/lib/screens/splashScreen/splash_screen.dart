import 'dart:async'; // nest7a9oha bech nst3mlou Timer (delay)
import 'package:flutter/material.dart'; // Flutter UI basic widgets
import 'package:flutter_animate/flutter_animate.dart'; // animations package
import 'package:provider/provider.dart';
import 'package:pfe_app/provider/auth_provider.dart';
import 'package:pfe_app/screens/navigation/navigation.dart';
import 'package:pfe_app/screens/navigation/navigation_guide_camping.dart';
import 'package:pfe_app/screens/navigation/navigation_guide_sortie.dart';
import 'package:pfe_app/screens/onboardingScreen/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // nstanna 6 secondes ba3d nbdlou page
    await Future.delayed(const Duration(seconds: 6));

    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();
    
    if (authProvider.isAuthenticated) {
      final user = authProvider.user;
      if (user?.role != null && user!.role.startsWith('guide')) {
        if (user?.siteId != null) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const NavigationGuideCamping()),
          );
        } else if (user?.sortieId != null) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const NavigationGuideSortie()),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const Navigation()),
          );
        }
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const Navigation()),
        );
      }
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) { // build UI mta3 page

    return Scaffold( // structure principale mta3 screen

      body: Stack( // widgets fou9 b3adhhom

        children: [

          // background gradient
          Container(

            decoration: BoxDecoration(

              // dégradé men fou9 l t7t
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,

                // couleurs mta3 background
                colors: [
                  Colors.green.shade400,
                  const Color(0xFF1B5E20),
                  const Color(0xFF0A1A0B),
                ],
              ),
            ),
          ),

          // cercle decoration fi background
          Positioned(
            top: -50,
            right: -50,

            child: CircleAvatar(
              radius: 100, // taille cercle

              // couleur blanche faded
              backgroundColor: Colors.white.withOpacity(0.05),
            ),
          ),

          // content fi middle
          Center(

            child: Column(

              mainAxisAlignment: MainAxisAlignment.center, // centrer vertical

              children: [

                // app icon
                const Icon(
                  Icons.forest_rounded,
                  size: 120, // size mta3 icon
                  color: Colors.white, // color white
                )

                    // animation mta3 breathing effect ki tanafos
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(
                      duration: 2.seconds, // duration mta3 animation
                      begin: const Offset(1, 1), // start size
                      end: const Offset(1.1, 1.1), // end size
                      curve: Curves.easeInOut, // smooth animation
                    )

                    // animation entry
                    .animate()

                    // fade in effect
                    .fadeIn(duration: 800.ms)

                    // slide from bottom
                    .slideY(begin: 0.3, end: 0),

                const SizedBox(height: 24), // spacing

                // app name
                Text(
                  'CAMPY OUTDOORS',

                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(
                        color: Colors.white, // text color
                        fontWeight: FontWeight.w900, // bold text
                        letterSpacing: 4, // spacing between letters
                      ),
                )

                    // text animation
                    .animate()

                    // fade in after delay
                    .fadeIn(delay: 400.ms, duration: 800.ms)

                    // slide up effect
                    .slideY(begin: 0.5, end: 0),

                const SizedBox(height: 8), // spacing

                // subtitle
                Text(
                  'Explorez la nature sauvage',

                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7), // light white
                    fontSize: 16, // font size
                    letterSpacing: 1.2, // spacing
                  ),
                )

                    // subtitle animation
                    .animate()
                    .fadeIn(delay: 800.ms),

                const SizedBox(height: 60), //  spacing

                // loading spinner
                SizedBox(
                  width: 40,
                  height: 40,

                  child: CircularProgressIndicator(

                    strokeWidth: 2, // thickness

                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white.withOpacity(0.8), // spinner color
                    ),
                  ),
                )

                    // loader animation
                    .animate()
                    .fadeIn(delay: 1200.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}