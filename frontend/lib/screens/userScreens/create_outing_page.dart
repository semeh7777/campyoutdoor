import 'package:flutter/material.dart';
import 'package:pfe_app/widgets/input/custom_input.dart';
import 'package:pfe_app/widgets/buttons/custom_button.dart';
import 'package:pfe_app/services/api_service.dart';
import 'package:pfe_app/services/auth_service.dart';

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
  bool _isSubmitting = false;
  final List<TextEditingController> _imageCtrls = [TextEditingController()];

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

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedDate == null || _selectedTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez choisir une date et une heure')),
        );
        return;
      }

      setState(() => _isSubmitting = true);
      try {
        final user = await AuthService.getCurrentUser();
        final String? userId = user['id'];

        if (userId == null) {
          throw Exception('Utilisateur non connecté');
        }

        final String dateStr =
            "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}";
        final String timeStr =
            "${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}:00";

        final response = await ApiService.post('/sorties', {
          'titre': _titleCtrl.text,
          'organisateur_id': int.parse(userId),
          'localisation': _locationCtrl.text,
          'date_sortie': dateStr,
          'heure': timeStr,
          'max_participants': _maxParticipants,
          'description': _descCtrl.text,
          'status': 'upcoming',
          'images': _imageCtrls.map((c) => c.text).where((t) => t.isNotEmpty).toList(),
        });

        if (response.statusCode == 201 || response.statusCode == 200) {
          if (mounted) {
            setState(() => _isSubmitting = false);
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
                      Navigator.pop(context, true); // Return true to refresh list
                    },
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          }
        } else {
          throw Exception('Erreur serveur: ${response.statusCode}');
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isSubmitting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur: $e')),
          );
        }
      }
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
                          AppTextField(
                            controller: _titleCtrl,
                            label: 'Titre de la sortie',
                            hintText: 'Ex: Randonnée à Ichkeul',
                            prefixIcon: Icons.title,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Champ requis';
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          AppTextField(
                            controller: _locationCtrl,
                            label: 'Lieu / Destination',
                            hintText: 'Où allez-vous ?',
                            prefixIcon: Icons.place,
                            validator: (v) {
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
                              color: Color(0xFF0F172A),
                              fontWeight: FontWeight.w400,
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
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(17),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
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
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(17),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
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
                          AppTextField(
                            controller: _descCtrl,
                            label: 'Détails',
                            hintText: 'Décrivez votre sortie...',
                            maxLines: 3,
                          ),
                        ]),
                        const SizedBox(height: 14),
                        _formCard([
                          _sectionTitle('Images (URLs)'),
                          const SizedBox(height: 12),
                          ..._imageCtrls.asMap().entries.map((entry) {
                            final index = entry.key;
                            final ctrl = entry.value;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: AppTextField(
                                      controller: ctrl,
                                      label: 'URL Image ${index + 1}',
                                      hintText: 'https://example.com/photo.jpg',
                                      prefixIcon: Icons.image,
                                    ),
                                  ),
                                  if (_imageCtrls.length > 1)
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                      onPressed: () => setState(() => _imageCtrls.removeAt(index)),
                                    ),
                                ],
                              ),
                            );
                          }),
                          TextButton.icon(
                            onPressed: () => setState(() => _imageCtrls.add(TextEditingController())),
                            icon: const Icon(Icons.add_photo_alternate),
                            label: const Text('Ajouter une autre image'),
                            style: TextButton.styleFrom(foregroundColor: Colors.green[700]),
                          ),
                        ]),
                        const SizedBox(height: 20),
                        AppPrimaryButton(
                          text: 'Créer la sortie',
                          onPressed: _submit,
                          isLoading: _isSubmitting,
                          color: Colors.green[700],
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
    margin: const EdgeInsets.only(bottom: 14),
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
}
