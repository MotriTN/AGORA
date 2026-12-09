import 'package:material_ui/material_ui.dart';

import '../models/event.dart';
import '../models/registration.dart';
import '../services/app_state.dart';
import '../utils/format.dart';

/// Registration form. Returns a Registration with Navigator.pop.
class RegistrationScreen extends StatefulWidget {
  final Event event;

  const RegistrationScreen({super.key, required this.event});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  static const _levels = ['L1', 'L2', 'L3', 'M1', 'M2', 'Autre'];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  String _level = 'L1';
  ParticipationType _type = ParticipationType.participant;
  bool _consent = false;
  bool _consentError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    final valid = _formKey.currentState!.validate();
    setState(() => _consentError = !_consent);
    if (!valid || !_consent) return;
    Navigator.pop(
      context,
      Registration(
        id: appState.newId('reg'),
        eventId: widget.event.id,
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        studyLevel: _level,
        participationType: _type,
        consent: _consent,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Inscription')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.event),
                    title: Text(widget.event.title),
                    subtitle: Text(formatDateTime(widget.event.dateTime)),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nom et prénom',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().length < 3) ? 'Saisis ton nom complet (3 caractères min.)' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'E-mail',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                  validator: (v) {
                    final value = v?.trim() ?? '';
                    if (value.isEmpty) return 'L\'e-mail est obligatoire';
                    if (!RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(value)) return 'E-mail invalide';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _level,
                  decoration: const InputDecoration(
                    labelText: 'Niveau d\'études',
                    prefixIcon: Icon(Icons.school_outlined),
                  ),
                  items: [for (final l in _levels) DropdownMenuItem(value: l, child: Text(l))],
                  onChanged: (v) => setState(() => _level = v ?? _level),
                ),
                const SizedBox(height: 16),
                Text('Je participe en tant que', style: text.titleSmall),
                RadioGroup<ParticipationType>(
                  groupValue: _type,
                  onChanged: (v) => setState(() => _type = v ?? _type),
                  child: Column(
                    children: [
                      for (final t in ParticipationType.values)
                        RadioListTile<ParticipationType>(
                          value: t,
                          title: Text(t.label),
                          subtitle: Text(t == ParticipationType.participant
                              ? 'J\'assiste à l\'événement'
                              : 'J\'aide à l\'organisation'),
                        ),
                    ],
                  ),
                ),
                CheckboxListTile(
                  value: _consent,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('J\'accepte que le club utilise mes coordonnées pour cet événement.'),
                  subtitle: _consentError
                      ? Text('Le consentement est obligatoire',
                          style: TextStyle(color: Theme.of(context).colorScheme.error))
                      : null,
                  onChanged: (v) => setState(() {
                    _consent = v ?? false;
                    if (_consent) _consentError = false;
                  }),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text('Confirmer l\'inscription'),
                  onPressed: _submit,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
