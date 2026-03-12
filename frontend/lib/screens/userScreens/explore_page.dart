import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:pfe_app/services/api_service.dart';
import 'package:pfe_app/screens/userScreens/sites.dart';

// ═══════════════════════════════════════════════════════════════
//  EXPLORER PAGE  (carte interactive des sites de camping)
// ═══════════════════════════════════════════════════════════════
class ExplorerPage extends StatefulWidget {
  const ExplorerPage({super.key});

  @override
  State<ExplorerPage> createState() => _ExplorerPageState();
}

class _ExplorerPageState extends State<ExplorerPage> {
  int _selectedSite = -1;
  List<CampingSite> _allSites = [];
  bool _isLoading = true;
  String? _error;

  // Local static mapping for map coordinates (since DB doesn't have them)
  static const Map<String, Map<String, double>> _siteCoordinates = {
    'Parc National Ichkeul': {'x': 0.25, 'y': 0.18},
    'Jebel Zaghouan': {'x': 0.55, 'y': 0.42},
    'Plage de Sidi Ali El Mekki': {'x': 0.38, 'y': 0.28},
    'Désert de Douz': {'x': 0.62, 'y': 0.72},
    'Forêt de Ain Snoussi': {'x': 0.15, 'y': 0.35},
    'Gorges de Selja': {'x': 0.30, 'y': 0.65},
  };

  @override
  void initState() {
    super.initState();
    _fetchSites();
  }

  Future<void> _fetchSites() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ApiService.get('/sites');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _allSites = data.map((json) => CampingSite.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Failed to load sites: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error connecting to server: $e';
          _isLoading = false;
        });
      }
    }
  }

  double _getCoord(String siteName, String axis) {
    if (_siteCoordinates.containsKey(siteName)) {
      return _siteCoordinates[siteName]![axis]!;
    }
    // Random fallback or center if not mapped
    return 0.5;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: Theme.of(context).brightness == Brightness.light
                ? [const Color(0xFFE8F5E9), Colors.white]
                : [const Color(0xFF1B5E20), const Color(0xFF121212)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Explorer les sites',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(Icons.filter_list, color: Colors.white),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // "Carte" simulée
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        // Map background
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFD4E8C2).withOpacity(0.85),
                          ),
                          child: CustomPaint(
                            painter: _MapPainter(),
                            child: const SizedBox.expand(),
                          ),
                        ),
                        // Pins (using Align for fractional positioning)
                        // Pins (using Align for fractional positioning)
                        if (_isLoading)
                          const Center(
                            child: CircularProgressIndicator(
                              color: Colors.green,
                            ),
                          )
                        else if (_error != null)
                          Center(
                            child: Text(
                              _error!,
                              style: const TextStyle(color: Colors.black54),
                            ),
                          )
                        else
                          ..._allSites.asMap().entries.map((entry) {
                            final i = entry.key;
                            final site = entry.value;
                            final selected = _selectedSite == i;
                            return Align(
                              alignment: Alignment(
                                _getCoord(site.name, 'x') * 2 - 1,
                                _getCoord(site.name, 'y') * 2 - 1,
                              ),
                              child: GestureDetector(
                                onTap: () => setState(
                                  () => _selectedSite = selected ? -1 : i,
                                ),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? site.iconColor
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    site.icon,
                                    color: selected
                                        ? Colors.white
                                        : site.iconColor,
                                    size: selected ? 26 : 20,
                                  ),
                                ),
                              ),
                            );
                          }),

                        // Map title overlay
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.85),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '🗺️  Tunisie',
                              style: TextStyle(
                                color: Colors.green[800],
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.my_location,
                              color: Colors.green[700],
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Selected site card OR site list
              Expanded(
                flex: 4,
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.green),
                      )
                    : _allSites.isEmpty
                    ? const Center(child: Text("Aucun site trouvé"))
                    : _selectedSite >= 0
                    ? _buildSelectedCard(context, _allSites[_selectedSite])
                    : _buildSiteList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedCard(BuildContext context, CampingSite site) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border(top: BorderSide(color: site.iconColor, width: 4)),
          boxShadow: [
            BoxShadow(
              color: site.iconColor.withOpacity(0.22),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: site.iconColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(site.icon, color: site.iconColor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        site.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.place, size: 12, color: Colors.grey),
                          Text(
                            site.location,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.people,
                            size: 12,
                            color: Colors.grey,
                          ),
                          Text(
                            'Capacité: ${site.capacity}',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    Text(
                      '${site.rating}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              site.description.isNotEmpty
                  ? site.description
                  : 'Aucune description disponible pour ce site.',
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              children: site.tags
                  .take(3)
                  .map(
                    (t) => Chip(
                      label: Text(
                        t,
                        style: TextStyle(
                          color: Colors.green[700],
                          fontSize: 11,
                        ),
                      ),
                      backgroundColor: Colors.green[50],
                      side: BorderSide(color: Colors.green[200]!),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: EdgeInsets.zero,
                    ),
                  )
                  .toList(),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.calendar_today, size: 16),
                label: const Text(
                  'Planifier une sortie ici',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateOutingPage()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSiteList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Sites à proximité',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _allSites.length,
            itemBuilder: (context, i) {
              final site = _allSites[i];
              return GestureDetector(
                onTap: () => setState(() => _selectedSite = i),
                child: Container(
                  width: 160,
                  margin: const EdgeInsets.only(right: 12, bottom: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border(
                      top: BorderSide(color: site.iconColor, width: 3),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: site.iconColor.withOpacity(0.20),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: site.iconColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(site.icon, color: site.iconColor, size: 22),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        site.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 12),
                          const SizedBox(width: 2),
                          Text(
                            '${site.rating}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${site.pricePerNight} DT',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// Custom painter for fake map background
class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Sea
    paint.color = const Color(0xFFADD8E6).withOpacity(0.6);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width * 0.12, size.height), paint);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height * 0.08), paint);

    // Roads
    paint.color = Colors.white54;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 2;
    canvas.drawLine(
      Offset(size.width * 0.2, size.height * 0.1),
      Offset(size.width * 0.8, size.height * 0.9),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.1, size.height * 0.5),
      Offset(size.width * 0.9, size.height * 0.5),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.5, size.height * 0.1),
      Offset(size.width * 0.4, size.height * 0.9),
      paint,
    );

    // Green regions
    paint.style = PaintingStyle.fill;
    paint.color = const Color(0xFF90C777).withOpacity(0.35);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.13,
          size.height * 0.05,
          size.width * 0.35,
          size.height * 0.5,
        ),
        const Radius.circular(20),
      ),
      paint,
    );
    paint.color = const Color(0xFFD4C877).withOpacity(0.3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.45,
          size.height * 0.5,
          size.width * 0.5,
          size.height * 0.45,
        ),
        const Radius.circular(20),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

// ═══════════════════════════════════════════════════════════════
//  CRÉER UNE SORTIE PAGE
// ═══════════════════════════════════════════════════════════════
class CreateOutingPage extends StatefulWidget {
  const CreateOutingPage({super.key});

  @override
  State<CreateOutingPage> createState() => _CreateOutingPageState();
}

class _CreateOutingPageState extends State<CreateOutingPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int _maxParticipants = 10;
  String _selectedType = 'Randonnée';

  static const _types = [
    'Randonnée',
    'Plage',
    'Camping',
    'Montagne',
    'Désert',
    'Forêt',
    'Autre',
  ];

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: ColorScheme.light(primary: Colors.green[700]!),
        ),
        child: child!,
      ),
    );
    if (d != null) setState(() => _selectedDate = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: ColorScheme.light(primary: Colors.green[700]!),
        ),
        child: child!,
      ),
    );
    if (t != null) setState(() => _selectedTime = t);
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green[700]),
              const SizedBox(width: 8),
              const Text('Sortie créée !'),
            ],
          ),
          content: Text(
            'Votre sortie "${_titleCtrl.text}" a été créée avec succès.\nElle est maintenant visible par la communauté.',
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[700],
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.green[100]!,
              Colors.green[300]!,
              Colors.green[500]!,
              Colors.green[700]!,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Créer une sortie',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _formCard([
                          _sectionTitle('Informations générales'),
                          const SizedBox(height: 12),
                          _field(
                            _titleCtrl,
                            'Titre de la sortie',
                            Icons.title,
                            (v) {
                              if (v == null || v.isEmpty) return 'Champ requis';
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          _field(
                            _locationCtrl,
                            'Lieu / Destination',
                            Icons.place,
                            (v) {
                              if (v == null || v.isEmpty) return 'Champ requis';
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          // Type selector
                          const Text(
                            'Type de sortie',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: _types.map((t) {
                              final sel = _selectedType == t;
                              return GestureDetector(
                                onTap: () => setState(() => _selectedType = t),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: sel
                                        ? Colors.green[700]
                                        : Colors.green[50],
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: sel
                                          ? Colors.green[700]!
                                          : Colors.green[200]!,
                                    ),
                                  ),
                                  child: Text(
                                    t,
                                    style: TextStyle(
                                      color: sel
                                          ? Colors.white
                                          : Colors.green[700],
                                      fontSize: 13,
                                      fontWeight: sel
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ]),
                        const SizedBox(height: 14),
                        _formCard([
                          _sectionTitle('Date & Heure'),
                          const SizedBox(height: 12),
                          // Date picker button
                          GestureDetector(
                            onTap: _pickDate,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    color: Colors.green[700],
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _selectedDate == null
                                          ? 'Choisir une date'
                                          : '${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}',
                                      style: TextStyle(
                                        color: _selectedDate == null
                                            ? Colors.grey
                                            : Colors.black87,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Time picker button
                          GestureDetector(
                            onTap: _pickTime,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    color: Colors.green[700],
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _selectedTime == null
                                          ? 'Choisir une heure'
                                          : '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}',
                                      style: TextStyle(
                                        color: _selectedTime == null
                                            ? Colors.grey
                                            : Colors.black87,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 14),
                        _formCard([
                          _sectionTitle('Participants'),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Nombre max de participants',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey,
                                ),
                              ),
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => setState(() {
                                      if (_maxParticipants > 2)
                                        _maxParticipants--;
                                    }),
                                    child: CircleAvatar(
                                      radius: 16,
                                      backgroundColor: Colors.green[50],
                                      child: Icon(
                                        Icons.remove,
                                        size: 16,
                                        color: Colors.green[700],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    '$_maxParticipants',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  GestureDetector(
                                    onTap: () => setState(() {
                                      if (_maxParticipants < 50)
                                        _maxParticipants++;
                                    }),
                                    child: CircleAvatar(
                                      radius: 16,
                                      backgroundColor: Colors.green[700],
                                      child: const Icon(
                                        Icons.add,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ]),
                        const SizedBox(height: 14),
                        _formCard([
                          _sectionTitle('Description'),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _descCtrl,
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText:
                                  'Décrivez votre sortie, ce qu\'il faut emporter, le niveau requis...',
                              hintStyle: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 13,
                              ),
                              filled: true,
                              fillColor: Colors.grey[100],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.check_circle_outline),
                            label: const Text(
                              'Créer la sortie',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green[700],
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: _submit,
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

  Widget _formCard(List<Widget> children) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border(left: BorderSide(color: Colors.green[600]!, width: 4)),
      boxShadow: [
        BoxShadow(
          color: Colors.green.withOpacity(0.15),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );

  Widget _sectionTitle(String t) => Text(
    t,
    style: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.bold,
      color: Colors.green[700],
    ),
  );

  Widget _field(
    TextEditingController ctrl,
    String hint,
    IconData icon,
    String? Function(String?) validator,
  ) {
    return TextFormField(
      controller: ctrl,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400]),
        prefixIcon: Icon(icon, color: Colors.green[700], size: 20),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  ASSISTANT IA PAGE
// ═══════════════════════════════════════════════════════════════
class _IAMessage {
  final String text;
  final bool isUser;
  final String time;
  _IAMessage({required this.text, required this.isUser, required this.time});
}

class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _isTyping = false;

  final List<_IAMessage> _messages = [
    _IAMessage(
      text:
          'Bonjour ! Je suis votre assistant IA pour le camping et les sorties en plein air. 🏕️\n\nJe peux vous aider à :\n• Trouver des sites de camping adaptés\n• Planifier vos sorties\n• Donner des conseils d\'équipement\n• Suggérer des activités selon la météo\n\nQue souhaitez-vous faire ?',
      isUser: false,
      time: 'maintenant',
    ),
  ];

  static const List<String> _suggestions = [
    '🏕️ Meilleurs sites près de Tunis',
    '🎒 Équipement essentiel',
    '🗓️ Planifier une sortie',
    '🌤️ Conditions météo camping',
  ];

  static final Map<String, String> _responses = {
    'site':
        '📍 Voici quelques sites de camping recommandés près de Tunis :\n\n1. **Parc National Ichkeul** (Bizerte) - ⭐ 4.8 - Idéal pour l\'observation des oiseaux\n2. **Plage Sidi Ali El Mekki** (Ghar el Melh) - ⭐ 4.7 - Plage sauvage magnifique\n3. **Jebel Zaghouan** - ⭐ 4.5 - Parfait pour la randonnée\n\nVoulez-vous plus d\'informations sur l\'un de ces sites ?',
    'equip':
        '🎒 L\'équipement essentiel pour le camping :\n\n**Hébergement**\n• Tente adaptée à la saison\n• Sac de couchage (-5°C minimum)\n• Matelas gonflable\n\n**Cuisine**\n• Réchaud portable + gaz\n• Vaisselle légère\n• Boîtes hermétiques\n\n**Sécurité**\n• Trousse de premiers secours\n• Lampe frontale + piles\n• Couverture de survie\n\nAvez-vous besoin de conseils spécifiques ?',
    'planif':
        '🗓️ Pour planifier une sortie réussie :\n\n**1. Choisir le lieu** - Utilisez l\'onglet "Sites" pour explorer\n**2. Vérifier la météo** - Idéalement 3 jours avant\n**3. Constituer le groupe** - 4-8 personnes est idéal\n**4. Préparer l\'équipement** - Checklist 1 semaine avant\n**5. Informer un proche** - Sécurité d\'abord !\n\nVoulez-vous créer une sortie maintenant ?',
    'meteo':
        '🌤️ Conseils selon la météo :\n\n**Printemps (Mars-Mai)** ✅ Idéal\n• Températures douces 15-25°C\n• Idéal pour randonnées et plages\n\n**Été (Jun-Août)** ⚠️ Chaud\n• Préférez les zones montagneuses\n• Partez tôt le matin\n\n**Automne (Sep-Nov)** ✅ Très bien\n• Parfait pour le désert\n• Moins de monde sur les sites\n\n**Hiver (Déc-Fév)** ❄️ Prévoir\n• Équipement chaud obligatoire\n• Certains sites peuvent être fermés',
    'default':
        '🤔 Je comprends votre demande. Pour vous donner la meilleure réponse, voici ce que je vous suggère :\n\n• Explorez les sites disponibles dans l\'onglet "Sites"\n• Consultez les sorties existantes dans "Sorties"\n• Créez votre propre sortie avec le bouton "Créer une sortie"\n\nPsst... essayez de me poser une question plus précise sur le camping, les équipements ou la planification 😊',
  };

  String _getResponse(String input) {
    final lower = input.toLowerCase();
    if (lower.contains('site') ||
        lower.contains('camping') ||
        lower.contains('tunis') ||
        lower.contains('lieu')) {
      return _responses['site']!;
    } else if (lower.contains('equip') ||
        lower.contains('material') ||
        lower.contains('sac') ||
        lower.contains('tente')) {
      return _responses['equip']!;
    } else if (lower.contains('plan') ||
        lower.contains('organi') ||
        lower.contains('préparer')) {
      return _responses['planif']!;
    } else if (lower.contains('météo') ||
        lower.contains('meteo') ||
        lower.contains('temps') ||
        lower.contains('saison')) {
      return _responses['meteo']!;
    }
    return _responses['default']!;
  }

  void _send([String? override]) {
    final text = override ?? _ctrl.text.trim();
    if (text.isEmpty) return;

    final now = TimeOfDay.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    setState(() {
      _messages.add(_IAMessage(text: text, isUser: true, time: timeStr));
      _isTyping = true;
    });
    _ctrl.clear();
    _scrollDown();

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _messages.add(
          _IAMessage(text: _getResponse(text), isUser: false, time: timeStr),
        );
      });
      _scrollDown();
    });
  }

  void _scrollDown() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[700],
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.green[100]!,
              Colors.green[300]!,
              Colors.green[500]!,
              Colors.green[700]!,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const CircleAvatar(
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.smart_toy, color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Assistant IA',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Camping & Outdoor',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green[800],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.circle,
                            color: Colors.greenAccent,
                            size: 8,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'En ligne',
                            style: TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Messages list
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFF0F4F0),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView.builder(
                            controller: _scroll,
                            padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
                            itemCount: _messages.length + (_isTyping ? 1 : 0),
                            itemBuilder: (context, i) {
                              if (_isTyping && i == _messages.length) {
                                return _TypingIndicator();
                              }
                              return _IaBubble(msg: _messages[i]);
                            },
                          ),
                        ),

                        // Suggestions
                        if (_messages.length == 1)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: _suggestions
                                  .map(
                                    (s) => GestureDetector(
                                      onTap: () => _send(s),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Colors.green[200]!,
                                          ),
                                        ),
                                        child: Text(
                                          s,
                                          style: TextStyle(
                                            color: Colors.green[700],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),

                        // Input
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0F4F0),
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: TextField(
                                    controller: _ctrl,
                                    decoration: const InputDecoration(
                                      hintText: 'Posez une question...',
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                    ),
                                    onSubmitted: (_) => _send(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: _send,
                                child: CircleAvatar(
                                  backgroundColor: Colors.green[700],
                                  radius: 24,
                                  child: const Icon(
                                    Icons.send,
                                    color: Colors.white,
                                    size: 20,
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

class _IaBubble extends StatelessWidget {
  final _IAMessage msg;
  const _IaBubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Row(
        mainAxisAlignment: msg.isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!msg.isUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.green[100],
              child: Icon(Icons.smart_toy, color: Colors.green[700], size: 16),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              decoration: BoxDecoration(
                color: msg.isUser ? Colors.green[700] : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(msg.isUser ? 16 : 4),
                  bottomRight: Radius.circular(msg.isUser ? 4 : 16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    msg.text,
                    style: TextStyle(
                      color: msg.isUser ? Colors.white : Colors.black87,
                      fontSize: 13.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      msg.time,
                      style: TextStyle(
                        color: msg.isUser ? Colors.white60 : Colors.grey,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) => _Dot(delay: i * 200)),
        ),
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  final int delay;
  const _Dot({required this.delay});

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _anim = Tween<double>(
      begin: 0,
      end: -6,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Transform.translate(
          offset: Offset(0, _anim.value),
          child: Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: Colors.green[400],
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
