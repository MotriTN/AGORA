import 'package:material_ui/material_ui.dart';

import '../models/event.dart';
import '../services/ai_service.dart';
import '../services/app_state.dart';
import 'event_detail_screen.dart';

/// "Assistant Agora": chat with Gemini, grounded on the events list.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  static const _suggestions = [
    'Qu\'est-ce qui se passe ce mois-ci ?',
    'Je cherche un événement tech',
    'Je veux faire du bénévolat',
  ];

  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final List<AiMessage> _messages = [];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send(String question) async {
    final q = question.trim();
    if (q.isEmpty || _loading) return;
    _controller.clear();
    setState(() {
      _messages.add(AiMessage(fromUser: true, text: q));
      _loading = true;
      _error = null;
    });
    _scrollDown();
    try {
      final answer = await AiService.askAssistant(
        events: appState.events,
        clubOf: appState.clubById,
        history: _messages,
      );
      if (!mounted) return;
      setState(() => _messages.add(AiMessage(fromUser: false, text: answer)));
    } on AiException catch (e) {
      if (!mounted) return;
      // Drop the unanswered question so the history stays user/model.
      setState(() {
        _messages.removeLast();
        _controller.text = q;
        _error = e.message;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
      _scrollDown();
    }
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  /// Events whose title appears in the answer, shown as shortcuts.
  List<Event> _mentioned(String answer) {
    final a = answer.toLowerCase();
    return appState.events.where((e) => a.contains(e.title.toLowerCase())).toList();
  }

  Widget _bubble(AiMessage m) {
    final scheme = Theme.of(context).colorScheme;
    final mentioned = m.fromUser ? const <Event>[] : _mentioned(m.text);
    return Align(
      alignment: m.fromUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          crossAxisAlignment: m.fromUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: m.fromUser ? scheme.primary : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(m.text, style: TextStyle(color: m.fromUser ? scheme.onPrimary : scheme.onSurface)),
            ),
            if (mentioned.isNotEmpty)
              Wrap(
                spacing: 6,
                children: [
                  for (final e in mentioned)
                    ActionChip(
                      avatar: Icon(e.category.icon, size: 16),
                      label: Text(e.title),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => EventDetailScreen(event: e)),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [Icon(Icons.auto_awesome), SizedBox(width: 8), Text('Assistant Agora')],
        ),
      ),
      body: Column(
        children: [
          if (!AiService.isConfigured)
            Container(
              width: double.infinity,
              color: scheme.errorContainer,
              padding: const EdgeInsets.all(12),
              child: Text(AiService.notConfiguredMessage, style: TextStyle(color: scheme.onErrorContainer)),
            ),
          Expanded(
            child: _messages.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Icon(Icons.auto_awesome, size: 48, color: scheme.tertiary),
                      const SizedBox(height: 12),
                      Text('Pose une question sur les événements des clubs.',
                          textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final s in _suggestions) ActionChip(label: Text(s), onPressed: () => _send(s)),
                        ],
                      ),
                    ],
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) => _bubble(_messages[i]),
                  ),
          ),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(_error!, style: TextStyle(color: scheme.error)),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      decoration: const InputDecoration(hintText: 'Ex. : un atelier ce week-end ?'),
                      onSubmitted: _send,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Envoyer',
                    icon: const Icon(Icons.send),
                    onPressed: _loading ? null : () => _send(_controller.text),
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
