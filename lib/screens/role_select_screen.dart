import 'package:material_ui/material_ui.dart';

import '../models/user_role.dart';
import '../services/app_state.dart';
import 'home_shell.dart';

/// Welcome screen (StatelessWidget): choose Étudiant or Organisateur.
class RoleSelectScreen extends StatelessWidget {
  const RoleSelectScreen({super.key});

  void _enter(BuildContext context, UserRole role) {
    appState.setRole(role);
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeShell()));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Image.asset('assets/images/agora_logo.png', width: 120, height: 120),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Agora', style: text.headlineLarge, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(
                    'La vie associative de l\'ESCS au même endroit : clubs, événements et inscriptions.',
                    style: text.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.school),
                    label: const Text('Je suis étudiant'),
                    onPressed: () => _enter(context, UserRole.student),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    icon: const Icon(Icons.campaign_outlined),
                    label: const Text('Je suis organisateur d\'un club'),
                    onPressed: () => _enter(context, UserRole.organizer),
                  ),
                  const SizedBox(height: 24),
                  Text('Données de démonstration', style: text.bodySmall, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
