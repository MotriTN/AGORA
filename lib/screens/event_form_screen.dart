import 'package:material_ui/material_ui.dart';

import 'package:image_picker/image_picker.dart';

import '../models/event.dart';
import '../services/ai_service.dart';
import '../services/app_state.dart';
import '../services/poster_scan_service.dart';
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
  bool _writing = false;
  bool _scanning = false;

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

  void _snack(String message) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  /// AI: drafts the description from the title, details and the organizer's notes.
  Future<void> _writeWithAi() async {
    if (_title.text.trim().isEmpty) {
      _snack('Saisis d\'abord un titre.');
      return;
    }
    setState(() => _writing = true);
    try {
      final text = await AiService.writeDescription(
        title: _title.text.trim(),
        category: _category,
        club: appState.clubById(widget.event?.clubId ?? widget.clubId),
        dateTime: _dateTime,
        isOnline: _isOnline,
        venue: _venue.text.trim(),
        notes: _description.text.trim(),
      );
      if (!mounted) return;
      final previous = _description.text;
      setState(() => _description.text = text);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Description rédigée par l\'IA. Relis-la avant de publier.'),
        action: SnackBarAction(label: 'Annuler', onPressed: () => _description.text = previous),
      ));
    } on AiException catch (e) {
      if (mounted) _snack(e.message);
    } finally {
      if (mounted) setState(() => _writing = false);
    }
  }

  /// AI: on-device OCR of a poster, then fills the form.
  Future<void> _scanPoster() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Prendre une photo de l\'affiche'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choisir dans la galerie'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    setState(() => _scanning = true);
    try {
      final text = await PosterScanService.pickAndRead(source);
      if (text == null || !mounted) return;
      if (text.trim().isEmpty) {
        _snack('Aucun texte reconnu sur l\'image.');
        return;
      }
      final draft = await PosterScanService.toDraft(text);
      if (!mounted) return;
      setState(() {
        if (draft.title != null) _title.text = draft.title!;
        if (draft.description != null) _description.text = draft.description!;
        if (draft.category != null) _category = draft.category!;
        if (draft.isOnline != null) _isOnline = draft.isOnline!;
        if (draft.onlineUrl != null) _onlineUrl.text = draft.onlineUrl!;
        if (draft.venue != null) _venue.text = draft.venue!;
        if (draft.date != null || draft.time != null) {
          final d = draft.date ?? _dateTime;
          final t = draft.time ?? TimeOfDay.fromDateTime(_dateTime);
          _dateTime = DateTime(d.year, d.month, d.day, t.hour, t.minute);
        }
      });
      _snack(draft.usedAi
          ? 'Formulaire pré-rempli par l\'IA. Vérifie chaque champ.'
          : 'Formulaire pré-rempli depuis l\'affiche. Vérifie chaque champ.');
    } catch (_) {
      if (mounted) _snack('Lecture de l\'affiche impossible sur cet appareil.');
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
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
                OutlinedButton.icon(
                  icon: _scanning
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.document_scanner_outlined),
                  label: const Text('Scanner une affiche (IA)'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48)),
                  onPressed: _scanning ? null : _scanPoster,
                ),
                const SizedBox(height: 16),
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
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    helperText: 'Astuce : écris quelques mots-clés puis « Rédiger avec l\'IA ».',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => (v == null || v.trim().length < 20)
                      ? 'Décris l\'événement (20 caractères min.)'
                      : null,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    icon: _writing
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.auto_awesome),
                    label: const Text('Rédiger avec l\'IA'),
                    onPressed: _writing ? null : _writeWithAi,
                  ),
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
