const _days = ['lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.', 'dim.'];
const _months = [
  'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
  'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// "sam. 16 janv. 2027"
String formatDate(DateTime d) => '${_days[d.weekday - 1]} ${d.day} ${_months[d.month - 1]} ${d.year}';

/// "14:30"
String formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

/// "sam. 16 janv. 2027 · 14:30"
String formatDateTime(DateTime d) => '${formatDate(d)} · ${formatTime(d)}';

/// Short badge: "16 janv."
String formatShort(DateTime d) => '${d.day} ${_months[d.month - 1]}';
