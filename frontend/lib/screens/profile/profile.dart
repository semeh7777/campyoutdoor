import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pfe_app/main.dart';
import 'package:pfe_app/screens/auth/login_screen.dart';
import 'package:pfe_app/services/api_service.dart';
import 'dart:convert';
import 'package:pfe_app/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pfe_app/widgets/buttons/custom_button.dart';
import 'package:pfe_app/widgets/lists/custom_list_item.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  String userName = 'Chargement...';
  String userEmail = '';
  String userRole = '';

  // counts fetched from backend (-1 means not yet loaded)
  int sortiesCount = -1;
  int photosCount = -1;
  int friendsCount = -1;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await AuthService.getCurrentUser();
    if (mounted) {
      setState(() {
        userName = user['name'] ?? 'Utilisateur';
        userEmail = user['email'] ?? '';
        userRole = user['role']!;
      });
      // once we have user id, fetch counts
      _loadStats();
    }
  }

  Future<void> _loadStats() async {
    try {
      final user = await AuthService.getCurrentUser();
      final userId = user['id'];
      if (userId == null) return;
      final response = await ApiService.get('/users/$userId/stats');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            sortiesCount = data['sorties'] ?? 0;
            photosCount = data['photos'] ?? 0;
            friendsCount = data['amis'] ?? 0;
          });
        }
      }
    } catch (e) {
      print('Error fetching stats: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: Theme.of(context).brightness == Brightness.light
                ? [
                    const Color.fromARGB(255, 168, 215, 172),
                    const Color.fromARGB(255, 255, 255, 255),
                  ]
                : [const Color(0xFF1B5E20), const Color(0xFF121212)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              // --- SECTION HEADER ---
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundImage: Image.network(
                          'data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQABAAD/2wCEAAkGBxETEhMTEhQVFhUVGBgSGBgYGBIXHRoYFhcdFxUYGBgaHSkhGBolGxcYIjIiJikrLi8uGB8zODMtNygtLisBCgoKDg0OGxAQGy0lHSUtLy0tMC0tLTcuMC8wLTctLS0uLS0tLzItLi0tLy0tLS0tLSstLS0tLS0tNS8tLS0tLf/AABEIAOEA4QMBIgACEQEDEQH/xAAcAAEAAgIDAQAAAAAAAAAAAAAABgcEBQEDCAL/xABJEAACAQIDBQQGCAIGCAcAAAABAgADEQQSIQUGMUFREyJhgQcycZGhsRRCUmJygpLwI8FjorLR4fEIFTM0Q8PS0xYkZHODs8L/xAAZAQEAAwEBAAAAAAAAAAAAAAAAAQIDBAX/xAAlEQEAAgIDAAIBBAMAAAAAAAAAAQIDERIhMQRBURQiYXETIzP/2gAMAwEAAhEDEQA/ALxiIgIiICIiAiIgIiICIiAiIgIiICIiAiIgIiICIiAiIgIiICIiAiIgIiICIiAiIgIiICInRjcbSooXrVEpoOLOyoo9pY2gd8SN/wDj3ZVyBjcOSP6RLe+9vjIltH0wJ3vouGZwgbM1R0UErwFPsy4cG3rXA5i4kTMQmKzPi0AZzPPG6e/mMwpY5lqdoxqVKdXMAzsbu6sLmmxPOxU9OcszY3pPw9XSrRq0j1GSsp8F7Ml2/RKxeF5x2hO4mHs/alCvfsaivl0YA95SRcB14obciAZmS7MiIgIiICIiAiIgIiICIiAiIgIiICIiAiIgIiQX0nb3JhaLU6eIKYhholMUy4vwZmYEU14/VzH6trEgmI279/N/aWBU06QWriSNEv3UvwaqRqOoUanTgO8KJ2vjMRiaprYqrUqVOVwmVR0poykIPZbxvNXnqOx7zMxuzMWYDU3LOeLEm/Uk346zsTCUF1ZQ55ltB5KP53Mymdtq1iGeuIYC+bMBqQ4Xh4MoAHmPMTnCOFAU+q6kHzJX+VpisKJU5AFIsbLmGgIzd3npeGNwBcAjVSeBB4qT0OhBldL7d4BBNNtSNfAj7QHT5TsVehtMQYpTZKoII1APdZfFW6fAzvDsP6QeHdfzA0f2jXwMrMLRZvNkbYqB0VmdWT/ZuptUp+NNua6a0z3G4MAdRZu6npEzZqWPyJUpEK1VLimVe3ZVWU600cMve1AJIbJoDTIqggMhuQcy8tRrY+BGnsPhJFhFVsRhmI7lVKtCpfgaNgWv5V6msit5rOlr44vXl9vQ8TUboCp9Awfa37T6PRz345uzXNfxvNvOpwkREBERAREQEREBERAREQEREBERAREQNftzbNHCUxVrsVp5ghYKzZS3qkhQSBfS9uYnmTekUamMrvhQUoO5dc3G5N2KqOCk3IB4Ai9joPTu3NlUsVQq4esLpVXKbcRzVlPJgQCD1Anl/erYlXA4l8K7hytiHXMoKtqpIbUG3IEjxMrZpTTEzqoyjgNT4k9ep/w5THsWNzoBPi3LgBrc/EmSfYW6xrAPWzJS+quqs/iear8T4c8rWisbltSs3nUIwcUinTiOd59U8cp4ac+6QR4906DytLW2fsOimlGgg8VQE+bWufMzJx26QxChatMAA35KfeBmHlaY/qK78dH6W2vVRVMRp6y26EWHkrXHxnbh1qCxWnVy+CVSvgQbaS49l7k4WjYoig9Qt2/W1zN0my6Y5HzkT8mPqCPjfmVCpUDVCEtdtD+LqenMnzkq2Zj6TVkTLnpoopZcyrnS5NVFLC2aoCU1sMtrlCbifbxbm0cVQrEKBWVCab2F7jUAkaldOHCVXu3SompTZyzWIPYgEOxGuThYDlfgOdtZat4tHJWa8Zmr0zsnaNPEUUrUiSji4uCCCDZlYH1WBBBHIgzLkc9Hrk4CkSAHzVhUy3t2or1BWIvrY1A585I52PPIiICIiAiIgIiICIiAiIgIiICIiAiIgJSv+kLhb1ME40JSut+uVqVgf1t8ZdUrH09YUthMPUA9SsUPgHpOf7SIPORPi1fVT7iYNHxBNTvFEzoDwBzAZrcyL/GW5sPDA5nYX+qL+8n5fGVv6P8AZ/8AtMQfGins0Zz465R+UyyMDtrBplonEUBUA1Q1KYYE6kWJ468J52fu/T1cH7ccb+24JnRUxYH1ah9iP/dOxMQh4Op9jKZ2X1t5+/h8pg1YBxSniKw/LVH9mZNBRxDNbobn4sM3xn3TqggnoSp8j/lOuti6SC71EUdWZR8zJG22Qe8R1H8xKT2MF+l12XgK7Mv4DXbKPcV90tjd/bOHrVbUK9KoV0YI6PYEG17HqOMiG8ewxQ2mcgATFlKwGlgwqWrgeGZkb21DN6/85hzTP+6JWB6Pv90bocVjSPZ9MqySyPbgKP8AV+HcXHaq2J1/9Q7Vv+ZJDPReZJERAREQEREBERAREQEREBERAREQEREBIF6W8ZhqmAxOHNeiK6KlcUjUp9pam61Gsl82qBuXOT2UTiAGWstQK2d6vaBgCe0eq6k35kOrA34AC1stjnkvxhrhx859Y2yqNRdmUVpMFqVA5ztwXtKhJbxIB0HW0jeO3Qw9IWapXqPpcIinU8NLMRfXUm3HWTDYit9CwgAuTRTmR62vLX3fCSeju/T7Io6KxcL2gvUUNlOZM2Vu9lPq31BvY6mcUZONp/t6Nse6Rr3UKc2Hu9g8UGNNsQMtgSRSIBa+XNYaXynmOEtzcbALQw4pCo9RlPeZyefqhRfuoNbD2zspbv06VNlRKdNfXOUMSSoOUlnYm4uevE8Jzu6O9U8VX+qT/wBUrlycuonpOLHxjcx2jW/+7VPE1ge3dQovUpjVblbgi5srlSDz0t1lf4vZWz6FUJV+mWOtwtJdBe5GZbkCxvYHgZe+M2Ujhs32mN/xHgfCwtMBd3sM9TNUpguLakXPdsFNxYNbKNTroOEvjy8ep8UyYuUbj1G9hej9EIxOz8TWp4jDt3qWJRQCbX7J8oUqraakHQg21Bkn9JlQilhsQo76CtlFx6zUSyqfz01HlNk+GXUro17km/eP3iDcnxN/Oazf6kr4PB9oBkGLpdoCMwKDOzgjmCB5iXrk5WY2xcIiUx3bx+DNNMPhq9Gr9HRKRWnUpvlCKFFwpNhpbym4lXbKrOcbgWNlJrNTVVCjLTOFrMyXAuykoCb3BamhAHCWjOql+UbcmSnC2iIiXUIiICIiAiIgIiICIiAiIgIiICIiAlObawYXG42lawNRmU9RWUVmI/PVbzU9JccgfpE2TldcaoJVVFKvYEkIrE0qwA5IXcN9yoSdEtMs1ZtTpv8AHvFbxvxDN264+jYbKdUTJ50nKH4r8ZO6NQMoYcCLypt0Nqpmr0cwOWrVamb3vTZydD9bUXvzzSydhVroV+yfg3+N55+WurS9PHO6Q7ts1wlCoSbEqUXxZhZQBzNzMbYFDul+pyAey1z7/kZod79vYcOKZqd6mVIVQXOdWDgkDxUCxtztxmg2bvpVR8qK5Rrm9U0VOg5BFtbyvJjHaa9InJWJ1MrQxWLyU6rEeqoe/EWB7xPSwBv0Gs+cNXDqGHsPgeY/fUSrsPv1VeqWqiqF9UCkaJAB4llYAt7wLcuss2DvDhGqBKT5c1kyMGUggd21/W6aE8TJtjmI7VreN9SlZM0O/GIBXZ2GuQatd6hsCe5SpVA3DgL1F1m5r1QouZWlfeWhX2wjVHVaFCm9FWY2GfKS7DmST3QBqcotGGJ7n+EZtdRP5T3dOnnx6m3dp0qrk/fLIiEeGU1R7VMsORvczZrItTEVFKPXy5UYWanQpg9ijDkxzO7Dk1Ur9WSSehjrxrEPNy353mSIiXZkREBERAREQEREBERAREQEREBERAREQPI23qr08fimGjria55aEVm6aSRDfpkw7Cl3azDs/wAIIBLjxFrDxMyvTlsRsPtA1wAKeKGdbfbpqq1Rbx7rfmMgFKiW1AJt01mV6Rae3VjyTWvSSbM3WxDpTrOWSnVGZStmZgddSTZSeOt+PCSPB7Ao07ZaDsepdST4nvge63smFutvr2OGejVXMqqTS4a6E5Gv0PPx8Jo8RvbjCxK1Ag+yEpkf1lJ/fKc96ZbT7qHVjyYKV7jcpVi91aVQEik9NjwKslx5FiPnIrtjYeJwirUcnIWsraK2Yd4ELckDTjMnZG+uLp1AarCootdSlIaX1IyqNbdZ9b5bxfS6t1v2agIoPMn1mt8B4DxjHTLWdWncIzXw2jdY1LM2zv5Vr0FQXFQrlqEaDQ62/FofDhOfQ6p/1thQNdKpPsFJvfrlPlIZVGUXHhLh/wBHzYTXxGOcDKw+jUuNzYhqp6WuEF+qt016aUivjky3m0droiImjnIiICIiAiIgIiICIiAiIgIiICIiAiIgJH95t88FgbLXqfxCLikgLuRyOUeqDY95iBodZ9767xLgcJUrmxfSnSU8GqN6oP3QAWP3VYzzJXxNXEVHqOzOznMzNxYn6zePDTgBYCwEiZWiNrB3x35Xa2TBJhwiPUS1R2DVFswJsFGVDYEHvNcXlcvSNAlKgYMDqO7dSVuOduBBHS8327mGC4qh4ub9QUpVGuR5Td74bvnEqHp27ZNBc2DLfVT48wfKYXy8bxEurHh5UmYQIkEseAJvbp+zFlOX9/vhMIMQSDcEGxB0II4gjrO1WmrLTJampHHiJ190WP715zpZ/wB/Gc4TD1K1RaVJS7scqqOZ4+QsDrCdNnu5sapjsTSoopK5k7Rh9WmWAJv1tw6nzlj+j/0nPSoUMO9CkaaItNSjdkwAUWvmJR2J4ljTGtyeJkm9H27SYNaVMWNRj2lVvtEDl91SVAH+MpWgtmdPssy/pYqflKY78tzHictOOol6k2RteliFY0yQyHK6MMro1r2dTwuCCDwIIIJBBmfKA3Q3oqUalM6s9JcqjnUojV8OftEatTvwcWuA7XvrC4hKiJUpsGR1Dqw1DKwupB5gggzWJc8xp2xESUEREBERAREQEREBERAREQERPmo4UEsQABck6AAcSTygfU4Jlfbx+ljB0bphQcVUGl0OWkD41SCG/IG8pV+8W92OxtxXq2pH/g0rpT9ja5qn5iR4CRtMQ2vpl3pp4ytToYZxUpUQczKbqajG1TXgwVAouNP4zjlIbgkRQ3G97G5HI8tNOMyd3VVy7HRVJFhbUXsCPG2n5Zh7SBp9qp6WHsY2Eq0iOkh3Rw4epTxJGl6lNBe4yKpVmPiSbflksQ8AePD2lTYzT7lsrYOjYarnU+B7Rr+/Q+c3Dpf4Ee0afL5mefltu87erhrxpGmk3g3Yo4nvD+HVH1wBr4OPrDx4yGYjdPFq5REz2zd66gEDUcTxPTxlntxB8vfw+PzmdgdntU14L1/u6xTNasIvhpbtVex9yMZiKmRl7K3FjZh6twdDY6lefXpLc3U3Qw+CQ9mLvbvVWALNfkD9VdOA6TbU6SUkNhYDU8yf7zMqoSAF5jVvxHiPLh74vltf3xWuOtJ69dWGcipmH1SFHzb36D8spbe7ZooPTrqLCoz06g+9mYq3tIBufuiXUq2/fPifjK29KxUUWWwF6iKAOuUs3wv75OC8xaIhXNSJrMyh9KqQVINmGVh7eIl4eirbi1KL4csM9I50W4uaNXvrYdFfOgA4BVlC4Z7hfwJ77G82uFrIr4aq6BwlQ0yCzJ3W71xUXvUyLEBhqLz0HnTG3qCJAqG08VhXFPtC4Oi0McQjnjpQxq3p1zYaK93+0wkh2fvRQqVBRqZ8PXPCjXARm69mblKw8abNLM28iIgIiICIiAiIgIiICIiBGt/N4cRgsOKtDD9sS2QksQtO47rOACSL6aW1I1EpjbGMxuON8bXLLe4pL3aY6fwxoT4sWM9EYmgtRWRwGVgVYHgQeIlM727uPg6ttTRc/wAN/wD8N94fEa9QK22vTSI43BIiKQDqbDx069JgtRBUstxbiDrN9jbGmOqG487j+c09eoqgqDctf387+XykQtL43cof+WNuLA+8i/zaY+8rhqdKoOD2/ky/zmTu/XC5qR5G6+zl8Bb8pmNtpf4FRDxpVFYfhqHu+XfZfyyPtY3Q239Hco+tJ9T908A46i1gR4DpY2bhaLVADTGYEAgi1rHgb8JTGCPGSjdrevEYPRLVKRNzTYm3iUbUob8dCOOlzeY5sHLuvrfD8nh+23i1cPsUWOc6kEacBfn4kTM2bjA662Dr3WXoV0a3gCCPKaPZm/mBqjvVDRbmKoyj9Yunxv4THx2Lodo7JWpMj2cFXQjUWYXB6gt+ecc0tHUw7K3i3kt6MUKtdEXVKd6zHkzKQKa+zMc3j2ZmykV2RtrB0u1ariKKsxVQDUS5VASDlBv6zvy5TE2p6SMKgIoI9ZuRsaaX8Swze5fOT/jtbqIVnJWu5mUwxWJSmjVKjBUQFmYmwAHjKO3s22cXUZ7EIM2QHnfUsRyJsLDkB1JnO3t48Ti2vWfug3Wmt1RfG1+83iSTxta801Y90+ydmHBw7n1x5vkc+o8duzT3fO3u/wA5n1v93qeDUvi4B+BmFgF7i+be8m38/dNk9IstKiur1qgsPZbL/WKfGbMHpnD00rYdBVVXV6a5lYBgbqCQQdDNFtLc1GQpRcCmdTh66/SKBtrojnNT8CjADpJPQphVVRwUBR5C0+5dkgmy8PtHDVEpJnyEgZKrVMTRsBduyxNu2omwNhVVl4AESdxEBERAREQEREBERAREQExto4GnXptSqqGRtCPkQeRHWZMQKS313Sq4UNxei3qvbgeIV+jX58D8BXjj4aiera1JXUqwDKwsQQCCDxBB4iVNvl6LGBatgNRxNBjqP/bY8R91vfwErpflv1VNS+jrxXXTmOdvHmPETK2vUD0u1FiGTs26fbpN+sAf/J4TrrUWRijqyspsVYFWU9CDqJ9YCooY03sUqgix4XPEfM++RK0S0mBOh8pk+yY9GkUd0P1SV/SbXmRLKz64LH/Kx+BI+Znzm9nmHH8jPuIADxA8ifnac6eJ9v8AcJxOCYHM6MY9l/ftndOp0LVEUfiPsGp+A+MENls+hoq+AvfkAOfTQa+cmfo12P8ASdpU6mpSh/FNxyQ/wvYTUIa3HQ9JFqtUICl9Xsx/AeA8yD5A9ZePoq2EcPgxUcHtMRaqb8Vp/wDCU/lJb2uRykQmZ6TQmBAE5lmZERAREQEREBERAREQEREBERAREQNPvBuzhMYtsRSDEaK47rr7HGtvDh4Srt4vQ/iFucJVFVeIV7JUBGos3qMb9csumI0mJeT9v7IxWHqhsTQqUSwCtmU5cw7uj+q3BeBmHeeu2UEWIuDymg2huRsytc1MJRueLKvZsfEsljfzkJ5PMc4noDEeiLZbeqtan+Gqx/8AszTAb0K4HliMX+rDf9mDaj4l7Yf0N7OX1qmJf8T0h/YpibjA+jTZNPUYYOf6R6tQfpZivwg2850abOwRFZ3PBVBZj7FGpk23X9Ge0KtTM9LsKdh3qpALX4jsh3hYcjl4+6+8Bs+jRXJRpU6S/ZpoqD3KBMmEbQnd30Z4LDkVKt8TVuTmqAZATb1KfADQWzZiLcZNhESUEREBERAREQEREBERAREQEREBERAREQEREBERAREQEREBERAREQEREBERAREQEREBERAREQEREBERAREQEREBERAREQEREBERAREQEREBERAREQEREBERA//Z',
                          fit: BoxFit.cover,
                        ).image,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        // Action pour changer la photo de profil
                      },
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.green[700],
                        child: const Icon(
                          Icons.camera_alt,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Text(
                userName + " - " + userRole,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                userEmail,
                style: TextStyle(
                  color: const Color.fromARGB(255, 255, 255, 255),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 30),

              // --- SECTION STATISTIQUES (Optionnel mais moderne) ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatItem("Sorties", sortiesCount),
                  _buildStatItem("Photos", photosCount),
                  _buildStatItem("Amis", friendsCount),
                ],
              ),
              const SizedBox(height: 30),

              // --- MENU DES OPTIONS ---
              _buildMenuCard(context, [
                _buildMenuItem(
                  context,
                  Icons.history_rounded,
                  "Historique des sorties",
                  Colors.orange,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HistoriqueSortiesPage(),
                      ),
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  Icons.photo_library_rounded,
                  "Mes photos",
                  Colors.purple,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MesPhotosPage(),
                      ),
                    );
                  },
                ),

                _buildMenuItem(
                  context,
                  Icons.settings_suggest_rounded,
                  "Paramètres",
                  Colors.blue,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ParametresPage(),
                      ),
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  Icons.shield_moon_outlined,
                  "Confidentialité",
                  Colors.green,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ConfidentialitePage(),
                      ),
                    );
                  },
                ),
              ]),

              const SizedBox(height: 20),

              // --- BOUTON DÉCONNEXION ---
              AppPrimaryButton(
                label: 'Déconnexion',
                icon: Icons.logout_rounded,
                onPressed: () => _showLogoutDialog(context),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // Widget pour les petites statistiques (utilisé dans le profil)
  Widget _buildStatItem(String label, int value) {
    final display = value < 0 ? '...' : value.toString();
    return Column(
      children: [
        Text(
          display,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }

  // Widget pour grouper les items dans une carte blanche
  Widget _buildMenuCard(BuildContext context, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  // Widget pour chaque ligne du menu
  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }

  // Dialogue de confirmation moderne
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Déconnexion"),
        content: const Text("Voulez-vous vraiment quitter l'application ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () async {
              await AuthService.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const Login()),
                  (route) => false,
                );
              }
            },
            child: const Text("Quitter", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class HistoriqueSortiesPage extends StatefulWidget {
  const HistoriqueSortiesPage({super.key});

  @override
  State<HistoriqueSortiesPage> createState() => _HistoriqueSortiesPageState();
}

class _HistoriqueSortiesPageState extends State<HistoriqueSortiesPage> {
  List<dynamic> _sorties = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchHistorique();
  }

  Future<void> _fetchHistorique() async {
    try {
      final user = await AuthService.getCurrentUser();
      // Wait for auth to be fully loaded
      if (user['id'] == null) {
        setState(() {
          _error = "Utilisateur non connecté";
          _isLoading = false;
        });
        return;
      }

      final response = await ApiService.get('/sorties');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        // Filter out sorties for the current user if possible (backend does not have user specific filtered endpoint)
        // Adjust logic if needed or just display past history
        final userId = user['id'];
        final userSorties = data
            .where((s) => s['organisateur_id'].toString() == userId)
            .toList();
        // note: only sorties organisées par l'utilisateur sont listées

        setState(() {
          _sorties = userSorties;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Erreur lors du chargement: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Erreur de connexion: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des sorties'),
        backgroundColor: Colors.green[700],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : _error != null
          ? Center(
              child: Text(_error!, style: const TextStyle(color: Colors.grey)),
            )
          : _sorties.isEmpty
          ? const Center(
              child: AppEmptyState(
                icon: Icons.hiking,
                title: 'Aucun historique trouvé',
                subtitle: 'Vous n\'avez pas encore organisé de sortie.',
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _sorties.length,
              itemBuilder: (context, index) {
                final sortie = _sorties[index];
                final dateStr = sortie['date_sortie'] != null
                    ? sortie['date_sortie'].toString().split('T')[0]
                    : 'Date inconnue';

                return _buildHistoryCard(
                  title: sortie['titre'] ?? 'Sortie',
                  date: dateStr,
                  location: sortie['localisation'] ?? 'Lieu inconnu',
                  status: sortie['status'] ?? 'Terminée',
                );
              },
            ),
    );
  }

  Widget _buildHistoryCard({
    required String title,
    required String date,
    required String location,
    required String status,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                const SizedBox(width: 6),
                Text(date, style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.place, size: 14, color: Colors.grey),
                const SizedBox(width: 6),
                Text(location, style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Chip(
                label: Text(
                  status,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                backgroundColor: Colors.green[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// simple data model for a photo item
class Photo {
  final int id;
  final String url;
  final String? caption;
  final String createdAt;

  Photo({
    required this.id,
    required this.url,
    this.caption,
    required this.createdAt,
  });

  factory Photo.fromJson(Map<String, dynamic> json) {
    return Photo(
      id: json['id'],
      url: json['url'],
      caption: json['caption'],
      createdAt: json['created_at'],
    );
  }
}

class MesPhotosPage extends StatefulWidget {
  const MesPhotosPage({super.key});

  @override
  State<MesPhotosPage> createState() => _MesPhotosPageState();
}

class _MesPhotosPageState extends State<MesPhotosPage> {
  List<Photo> _photos = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    try {
      final user = await AuthService.getCurrentUser();
      final userId = user['id'];
      if (userId == null) {
        setState(() {
          _error = 'Utilisateur non connecté';
          _isLoading = false;
        });
        return;
      }
      final response = await ApiService.get('/users/$userId/photos');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final pics = data.map((j) => Photo.fromJson(j)).toList();
        setState(() {
          _photos = pics;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Erreur: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Erreur de chargement: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes photos'),
        backgroundColor: Colors.green[700],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.green),
              )
            : _error != null
            ? Center(
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.grey),
                ),
              )
            : _photos.isEmpty
            ? const Center(
                child: Text(
                  'Aucune photo trouvée',
                  style: TextStyle(color: Colors.grey),
                ),
              )
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: _photos.length,
                itemBuilder: (context, index) {
                  final photo = _photos[index];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      color: Colors.grey[200],
                      child: Image.network(photo.url, fit: BoxFit.cover),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class ParametresPage extends StatefulWidget {
  const ParametresPage({super.key});

  @override
  State<ParametresPage> createState() => _ParametresPageState();
}

class _ParametresPageState extends State<ParametresPage> {
  bool notificationsEnabled = false;
  bool darkModeEnabled = false;
  bool emailUpdatesEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      notificationsEnabled = prefs.getBool('notifications') ?? true;
      darkModeEnabled = prefs.getBool('darkMode') ?? false;
      emailUpdatesEnabled = prefs.getBool('emailUpdates') ?? true;
    });
    // make sure global theme matches saved preference
    themeNotifier.value = darkModeEnabled ? ThemeMode.dark : ThemeMode.light;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
        backgroundColor: Colors.green[700],
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Notifications'),
            subtitle: const Text(
              'Recevoir les notifications des nouvelles sorties',
            ),
            value: notificationsEnabled,
            activeThumbColor: Colors.green[700],
            onChanged: (value) async {
              setState(() {
                notificationsEnabled = value;
              });
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('notifications', value);
              // TODO: optionally register/unregister with backend or push service
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Mode sombre'),
            subtitle: const Text('Utiliser un thème sombre dans l’application'),
            value: darkModeEnabled,
            activeThumbColor: Colors.green[700],
            onChanged: (value) async {
              // update local state for the switch
              setState(() {
                darkModeEnabled = value;
              });
              // persist preference so it survives restart
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('darkMode', value);
              // notify the global theme notifier so the app theme changes immediately
              themeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Mises à jour par e-mail'),
            subtitle: const Text('Recevoir des récapitulatifs par e-mail'),
            value: emailUpdatesEnabled,
            activeColor: Colors.green[700],
            onChanged: (value) async {
              setState(() {
                emailUpdatesEnabled = value;
              });
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('emailUpdates', value);
            },
          ),
        ],
      ),
    );
  }
}

class ConfidentialitePage extends StatefulWidget {
  const ConfidentialitePage({super.key});

  @override
  State<ConfidentialitePage> createState() => _ConfidentialitePageState();
}

class _ConfidentialitePageState extends State<ConfidentialitePage> {
  bool profilePublic = true;
  bool shareLocation = false;
  bool messagesFromStrangers = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confidentialité'),
        backgroundColor: Colors.green[700],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Gérez qui peut voir vos informations et comment vos données sont utilisées.',
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Profil public'),
            subtitle: const Text(
              'Permettre aux autres utilisateurs de voir votre profil',
            ),
            value: profilePublic,
            activeColor: Colors.green[700],
            onChanged: (value) {
              setState(() {
                profilePublic = value;
              });
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Partage de localisation'),
            subtitle: const Text(
              'Autoriser le partage de votre position lors des sorties',
            ),
            value: shareLocation,
            activeColor: Colors.green[700],
            onChanged: (value) {
              setState(() {
                shareLocation = value;
              });
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Messages des inconnus'),
            subtitle: const Text(
              'Autoriser les messages d’utilisateurs que vous ne connaissez pas',
            ),
            value: messagesFromStrangers,
            activeColor: Colors.green[700],
            onChanged: (value) {
              setState(() {
                messagesFromStrangers = value;
              });
            },
          ),
        ],
      ),
    );
  }
}
