import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BuyerCareSummary extends StatelessWidget {
  const BuyerCareSummary({
    super.key,
    required this.client,
    required this.onOpen,
  });
  final SupabaseClient client;
  final VoidCallback onOpen;

  Future<List<Map<String, dynamic>>> _load() async {
    final id = client.auth.currentUser?.id;
    if (id == null) return [];
    return await client
        .from('pets')
        .select('id,name,vaccination_records(vaccine_name,next_due_on)')
        .eq('owner_id', id);
  }

  @override
  Widget build(
    BuildContext context,
  ) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _load(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Card(child: LinearProgressIndicator());
      }
      if (snapshot.hasError) return const SizedBox.shrink();
      final pets = snapshot.data ?? [];
      final due = <({String name, String vaccine, DateTime date})>[];
      for (final pet in pets) {
        for (final record
            in (pet['vaccination_records'] as List? ?? []).whereType<Map>()) {
          final date = DateTime.tryParse(
            record['next_due_on'] as String? ?? '',
          );
          if (date != null) {
            due.add((
              name: pet['name'] as String,
              vaccine: record['vaccine_name'] as String,
              date: date,
            ));
          }
        }
      }
      due.sort((a, b) => a.date.compareTo(b.date));
      final today = DateTime.now();
      final start = DateTime(today.year, today.month, today.day);
      final upcoming = due.where((x) => !x.date.isBefore(start)).firstOrNull;
      final days = upcoming == null
          ? null
          : DateTime(
              upcoming.date.year,
              upcoming.date.month,
              upcoming.date.day,
            ).difference(start).inDays;
      return Card(
        child: ListTile(
          leading: const Icon(Icons.pets),
          title: Text(
            upcoming == null
                ? (pets.isEmpty
                      ? 'Add your first pet'
                      : 'Your pet health cards')
                : '${upcoming.name} · ${upcoming.vaccine}',
          ),
          subtitle: Text(
            upcoming == null
                ? 'Keep pet and vaccination records together.'
                : days == 0
                ? 'Vaccine due today'
                : 'Vaccine due in $days days',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: onOpen,
        ),
      );
    },
  );
}

class BuyerHealthPage extends StatefulWidget {
  const BuyerHealthPage({
    super.key,
    required this.client,
    this.embedded = false,
  });
  final SupabaseClient client;
  final bool embedded;

  @override
  State<BuyerHealthPage> createState() => _BuyerHealthPageState();
}

class ProfileDetails extends StatefulWidget {
  const ProfileDetails({
    super.key,
    required this.client,
    required this.onSaved,
  });
  final SupabaseClient client;
  final VoidCallback onSaved;

  @override
  State<ProfileDetails> createState() => _ProfileDetailsState();
}

class _ProfileDetailsState extends State<ProfileDetails> {
  final _phone = TextEditingController();
  final _city = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.client.auth.currentUser?.id;
    if (id == null) return;
    try {
      final row = await widget.client
          .from('profiles')
          .select('phone,city')
          .eq('id', id)
          .single();
      if (!mounted) return;
      _phone.text = row['phone'] as String? ?? '';
      _city.text = row['city'] as String? ?? '';
      setState(() {
        _loading = false;
        _error = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = true;
        });
      }
    }
  }

  Future<void> _save() async {
    final id = widget.client.auth.currentUser?.id;
    if (id == null) return;
    setState(() => _saving = true);
    try {
      await widget.client
          .from('profiles')
          .update({
            'phone': _phone.text.trim().isEmpty ? null : _phone.text.trim(),
            'city': _city.text.trim().isEmpty ? null : _city.text.trim(),
          })
          .eq('id', id);
      if (mounted) {
        widget.onSaved();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profile saved.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save profile.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LinearProgressIndicator();
    if (_error) {
      return TextButton(
        onPressed: _load,
        child: const Text('Could not load profile. Retry'),
      );
    }
    final completed = [
      _phone,
      _city,
    ].where((x) => x.text.trim().isNotEmpty).length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Profile completion · ${completed * 50}%',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: completed / 2),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
            TextField(
              controller: _city,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'City'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: const Text('Save profile'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BuyerHealthPageState extends State<BuyerHealthPage> {
  late Future<List<Map<String, dynamic>>> _pets = _load();

  Future<List<Map<String, dynamic>>> _load() async {
    final id = widget.client.auth.currentUser?.id;
    if (id == null) return [];
    return await widget.client
        .from('pets')
        .select(
          'id,name,gender,vaccination_records(id,vaccine_name,given_on,next_due_on)',
        )
        .eq('owner_id', id)
        .order('created_at', ascending: false);
  }

  void _refresh() => setState(() => _pets = _load());

  Future<void> _addPet() async {
    final name = await _askText('Add pet', 'Pet name');
    final id = widget.client.auth.currentUser?.id;
    if (name == null || id == null) return;
    try {
      await widget.client.from('pets').insert({'owner_id': id, 'name': name});
      if (mounted) _refresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Could not add pet.')));
      }
    }
  }

  Future<void> _addVaccine(String petId) async {
    final name = await _askText('Add vaccination', 'Vaccine name');
    if (name == null || !mounted) return;
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 3650)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      helpText: 'Next due date',
    );
    if (date == null) return;
    try {
      await widget.client.from('vaccination_records').insert({
        'pet_id': petId,
        'vaccine_name': name,
        'next_due_on':
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      });
      if (mounted) _refresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save vaccination.')),
        );
      }
    }
  }

  Future<String?> _askText(String title, String label) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: label),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.isNotEmpty) Navigator.pop(context, value);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: widget.embedded ? null : AppBar(title: const Text('Pet health')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _addPet,
      icon: const Icon(Icons.add),
      label: const Text('Add pet'),
    ),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: _pets,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LinearProgressIndicator();
        }
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: _refresh,
              child: const Text('Could not load pets. Retry'),
            ),
          );
        }
        final pets = snapshot.data ?? [];
        if (pets.isEmpty) {
          return const Center(
            child: Text('No pets yet. Add a pet to start a health card.'),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          children: [
            for (final pet in pets)
              Card(
                child: ExpansionTile(
                  title: Text(pet['name'] as String),
                  children: [
                    for (final record
                        in (pet['vaccination_records'] as List? ?? [])
                            .whereType<Map>())
                      ListTile(
                        title: Text(record['vaccine_name'] as String),
                        subtitle: Text(
                          'Next due: ${record['next_due_on'] ?? 'Not set'}',
                        ),
                      ),
                    TextButton.icon(
                      onPressed: () => _addVaccine(pet['id'] as String),
                      icon: const Icon(Icons.add),
                      label: const Text('Add vaccination'),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}
