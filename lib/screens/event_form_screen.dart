import 'package:material_ui/material_ui.dart';

import '../models/event.dart';
import '../services/app_state.dart';
import '../utils/format.dart';

/// Create (event == null) or edit an event. Returns an Event with Navigator.pop.
class EventFormScreen extends StatefulWidget {
  final Event? event;
  final String clubId;

  const EventFormScreen({super.key, this.event, required this.clubId});

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  static const _membersTag = 'Membres';

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _venue;
  late final TextEditingController _onlineUrl;
  late final TextEditingController _capacity;
  late EventCategory _category;
  late DateTime _dateTime;
  late bool _isOnline;
  late bool _membersOnly;

  bool get _isEdit => widget.event != null;

  @override
  void initState() {
    super.initState();
    final e = widget.event;
    _title = TextEditingController(text: e?.title ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _venue = TextEditingController(text: e == null || e.isOnline ? '' : e.venueName);
    _onlineUrl = TextEditingController(text: e?.onlineUrl ?? '');
    _capacity = TextEditingController(text: '${e?.capacity ?? 30}');
    _category = e?.category ?? EventCategory.tech;
    final now = DateTime.now();
    _dateTime = e?.dateTime ?? DateTime(now.year, now.month, now.day + 7, 14);
    _isOnline = e?.isOnline ?? false;
    _membersOnly = e?.tags.contains(_membersTag) ?? false;
  }

  @override
  void dispose() {
    for (final c in [_title, _description, _venue, _onlineUrl, _capacity]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateTime,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_dateTime));
    if (!mounted) return;
    setState(() {
      final t = time ?? TimeOfDay.fromDateTime(_dateTime);
      _dateTime = DateTime(date.year, date.month, date.day, t.hour, t.minute);
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final old = widget.event;
    final tags = [...?old?.tags.where((t) => t != _membersTag)];
    if (_membersOnly) tags.add(_membersTag);
    final venue = _venue.text.trim();

    Navigator.pop(
      context,
      Event(
        id: old?.id ?? appState.newId('ev'),
        clubId: old?.clubId ?? widget.clubId,
        title: _title.text.trim(),
        description: _description.text.trim(),
        category: _category,
        dateTime: _dateTime,
        venueName: _isOnline ? 'En ligne' : venue,
        venueQuery: _isOnline ? (old?.venueQuery ?? 'ESCS Sfax') : '$venue, Sfax',
        isOnline: _isOnline,
        onlineUrl: _isOnline ? _onlineUrl.text.trim() : null,
        capacity: int.parse(_capacity.text.trim()),
        imageAsset: old != null && old.category == _category ? old.imageAsset : _category.defaultImage,
        tags: tags,
      ),
    );
  }

  String? _required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label est obligatoire' : null;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Modifier l\'événement' : 'Nouvel événement')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(labelText: 'Titre', prefixIcon: Icon(Icons.title)),
                  validator: (v) => _required(v, 'Le titre'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(labelText: 'Description', alignLabelWithHint: true),
                  validator: (v) => (v == null || v.trim().length < 20)
                      ? 'Décris l\'événement (20 caractères min.)'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<EventCategory>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Catégorie', prefixIcon: Icon(Icons.category)),
                  items: [
                    for (final c in EventCategory.values)
                      DropdownMenuItem(value: c, child: Text(c.label)),
                  ],
                  onChanged: (v) => setState(() => _category = v ?? _category),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.calendar_month),
                    title: const Text('Date et heure'),
                    subtitle: Text(formatDateTime(_dateTime)),
                    trailing: TextButton(onPressed: _pickDateTime, child: const Text('Changer')),
                    onTap: _pickDateTime,
                  ),
                ),
                const SizedBox(height: 16),
                Text('Format', style: text.titleSmall),
                RadioGroup<bool>(
                  groupValue: _isOnline,
                  onChanged: (v) => setState(() => _isOnline = v ?? _isOnline),
                  child: const Row(
                    children: [
                      Expanded(child: RadioListTile<bool>(value: false, title: Text('Présentiel'))),
                      Expanded(child: RadioListTile<bool>(value: true, title: Text('En ligne'))),
                    ],
                  ),
                ),
                if (_isOnline)
                  TextFormField(
                    controller: _onlineUrl,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(labelText: 'Lien de la réunion', prefixIcon: Icon(Icons.link)),
                    validator: (v) {
                      final uri = Uri.tryParse(v?.trim() ?? '');
                      return (uri == null || !uri.isScheme('https')) ? 'Lien https:// valide requis' : null;
                    },
                  )
                else
                  TextFormField(
                    controller: _venue,
                    decoration: const InputDecoration(labelText: 'Lieu', prefixIcon: Icon(Icons.place_outlined)),
                    validator: (v) => _required(v, 'Le lieu'),
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _capacity,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Capacité', prefixIcon: Icon(Icons.people_outline)),
                  validator: (v) {
                    final n = int.tryParse(v?.trim() ?? '');
                    return (n == null || n < 1 || n > 2000) ? 'Entre 1 et 2000 places' : null;
                  },
                ),
                CheckboxListTile(
                  value: _membersOnly,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('Réservé aux membres du club'),
                  onChanged: (v) => setState(() => _membersOnly = v ?? false),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: Icon(_isEdit ? Icons.save : Icons.publish),
                  label: Text(_isEdit ? 'Enregistrer' : 'Publier'),
                  onPressed: _save,
                ),
                const SizedBox(height: 8),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
