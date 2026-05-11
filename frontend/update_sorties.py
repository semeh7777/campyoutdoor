import re

with open(r'lib/screens/userScreens/sorties.dart', 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Add id to Sortie
content = content.replace(
    'class Sortie {\n  final String title;',
    'class Sortie {\n  final int id;\n  final String title;'
)

content = content.replace(
    '  const Sortie({\n    required this.title,',
    '  const Sortie({\n    required this.id,\n    required this.title,'
)

content = content.replace(
    '    return Sortie(\n      title: json[\'titre\'],',
    '    return Sortie(\n      id: json[\'id\'],\n      title: json[\'titre\'],'
)

# 2. Update _allSorties and _SortiesState
content = content.replace(
    'List<Sortie> _allSorties = []; // Now a mutable list for future sync if needed, though we use FutureBuilder',
    ''
)

content = content.replace(
    'class _SortiesState extends State<Sorties> with SingleTickerProviderStateMixin {\n  late TabController _tabController;\n  String _search = \'\';\n\n  static const _tabs = [\'Toutes\', \'À venir\', \'En cours\', \'Terminées\'];\n\n  @override\n  void initState() {\n    super.initState();\n    _tabController = TabController(length: _tabs.length, vsync: this);\n  }\n\n  @override\n  void dispose() {\n    _tabController.dispose();\n    super.dispose();\n  }\n\n  Future<List<Sortie>> _fetchSorties() async {\n    try {\n      final response = await ApiService.get(\'/sorties\');\n      if (response.statusCode == 200) {\n        final List<dynamic> data = jsonDecode(response.body);\n        return data.map((json) => Sortie.fromJson(json)).toList();\n      }\n      return [];\n    } catch (e) {\n      print(\'Error fetching sorties: $e\');\n      return [];\n    }\n  }',
    '''class _SortiesState extends State<Sorties> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _search = '';
  List<Sortie> _sorties = [];
  bool _isLoading = true;

  static const _tabs = ['Toutes', 'À venir', 'En cours', 'Terminées'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _fetchSorties();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchSorties() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/sorties');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _sorties = data.map((json) => Sortie.fromJson(json)).toList();
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      print('Error fetching sorties: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }'''
)

content = content.replace(
    '\'${_allSorties.length} sorties au total\'',
    '\'${_sorties.length} sorties au total\''
)

old_list_view = '''              Expanded(
                child: FutureBuilder<List<Sortie>>(
                  future: _fetchSorties(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white));
                    }
                    if (snapshot.hasError || !snapshot.hasData) {
                      return const Center(child: Text('Erreur de chargement', style: TextStyle(color: Colors.white)));
                    }
                    final allFetched = snapshot.data!;
                    return TabBarView(
                      controller: _tabController,
                      children: List.generate(
                        _tabs.length,
                        (i) => AnimatedBuilder(
                          animation: _tabController,
                          builder: (context, _) {
                            final items = _filtered(allFetched, i);
                            if (items.isEmpty) {
                              return const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.event_busy,
                                        size: 60, color: Colors.white54),
                                    SizedBox(height: 12),
                                    Text(
                                      'Aucune sortie trouvée',
                                      style: TextStyle(
                                          color: Colors.white70, fontSize: 16),
                                    ),
                                  ],
                                ),
                              );
                            }
                            return ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                              itemCount: items.length,
                              itemBuilder: (context, index) =>
                                  _SortieCard(sortie: items[index]),
                            );
                          },
                        ),
                      ),
                    );
                  }
                ),
              ),'''

new_list_view = '''              Expanded(
                child: _isLoading 
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : TabBarView(
                      controller: _tabController,
                      children: List.generate(
                        _tabs.length,
                        (i) => AnimatedBuilder(
                          animation: _tabController,
                          builder: (context, _) {
                            final items = _filtered(_sorties, i);
                            if (items.isEmpty) {
                              return const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.event_busy,
                                        size: 60, color: Colors.white54),
                                    SizedBox(height: 12),
                                    Text(
                                      'Aucune sortie trouvée',
                                      style: TextStyle(
                                          color: Colors.white70, fontSize: 16),
                                    ),
                                  ],
                                ),
                              );
                            }
                            return ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                              itemCount: items.length,
                              itemBuilder: (context, index) =>
                                  _SortieCard(sortie: items[index], onRefresh: _fetchSorties),
                            );
                          },
                        ),
                      ),
                    ),
              ),'''

content = content.replace(old_list_view, new_list_view)

# 3. Update _SortieCard
content = content.replace(
    'class _SortieCard extends StatelessWidget {\n  final Sortie sortie;\n  const _SortieCard({required this.sortie});',
    'class _SortieCard extends StatelessWidget {\n  final Sortie sortie;\n  final VoidCallback? onRefresh;\n  const _SortieCard({required this.sortie, this.onRefresh});'
)

content = content.replace(
    '          onTap: () {\n            Navigator.push(\n              context,\n              MaterialPageRoute(\n                  builder: (_) => _SortieDetailPage(sortie: sortie)),\n            );\n          },',
    '          onTap: () async {\n            final result = await Navigator.push(\n              context,\n              MaterialPageRoute(\n                  builder: (_) => _SortieDetailPage(sortie: sortie)),\n            );\n            if (result == true && onRefresh != null) {\n              onRefresh!();\n            }\n          },'
)

# 4. _SortieDetailPage Stateful substitution
# First change the class definition
content = content.replace(
    '''class _SortieDetailPage extends StatelessWidget {
  final Sortie sortie;
  const _SortieDetailPage({required this.sortie});

  Color get _statusColor {
    switch (sortie.status) {''',
    '''class _SortieDetailPage extends StatefulWidget {
  final Sortie sortie;
  const _SortieDetailPage({required this.sortie});

  @override
  State<_SortieDetailPage> createState() => _SortieDetailPageState();
}

class _SortieDetailPageState extends State<_SortieDetailPage> {
  bool _isJoining = false;

  Future<void> _joinSortie() async {
    setState(() => _isJoining = true);
    try {
      final response = await ApiService.post('/sorties/${widget.sortie.id}/join', {});
      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Vous avez rejoint la sortie !')),
          );
          Navigator.pop(context, true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur: ${response.statusCode}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isJoining = false);
    }
  }

  Color get _statusColor {
    switch (widget.sortie.status) {'''
)

# Now we must replace all 'sortie.' with 'widget.sortie.' within the _SortieDetailPage build method and properties
# We can do this efficiently by slicing the content after '_SortieDetailPageState' definition
state_idx = content.find('class _SortieDetailPageState extends State<_SortieDetailPage> {')
if state_idx != -1:
    pre_content = content[:state_idx]
    post_content = content[state_idx:]
    # Replace ONLY whole word "sortie." -> "widget.sortie."
    post_content = re.sub(r'\bsortie\.', 'widget.sortie.', post_content)
    
    # And we also need to change the button onPressed logic
    cta_old = '''                            onPressed: fillRatio >= 1
                                ? null
                                : () => Navigator.pop(context),'''
    cta_new = '''                            onPressed: fillRatio >= 1 || _isJoining
                                ? null
                                : _joinSortie,'''
    post_content = post_content.replace(cta_old, cta_new)
    
    button_child_old = '''                            label: const Text(
                              'Rejoindre la sortie',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold),
                            ),'''
    button_child_new = '''                            label: _isJoining ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text(
                              'Rejoindre la sortie',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold),
                            ),'''
    post_content = post_content.replace(button_child_old, button_child_new)

    content = pre_content + post_content

with open(r'lib/screens/userScreens/sorties.dart', 'w', encoding='utf-8') as f:
    f.write(content)
print("Updated sorties.dart successfully!")
