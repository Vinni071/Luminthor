/// Formats [date] relative to [now] in Portuguese, e.g. "Há 5 min".
String formatRelativeDate(DateTime date, {DateTime? now}) {
  final difference = (now ?? DateTime.now()).difference(date);
  if (difference.inMinutes < 1) return 'Agora';
  if (difference.inHours < 1) return 'Há ${difference.inMinutes} min';
  if (difference.inHours < 24) return 'Há ${difference.inHours} h';
  if (difference.inDays == 1) return 'Ontem';
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '${twoDigits(date.day)}/${twoDigits(date.month)}/${date.year}';
}

/// Calendar groups used to list files, most recent first.
enum Recency {
  today('Hoje'),
  thisWeek('Esta semana'),
  older('Mais antigos');

  final String label;

  const Recency(this.label);

  factory Recency.of(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    // UTC midnights are always 24 hours apart, even when daylight saving
    // changes in between.
    final days = DateTime.utc(reference.year, reference.month, reference.day)
        .difference(DateTime.utc(date.year, date.month, date.day))
        .inDays;
    if (days <= 0) return today;
    return days < 7 ? thisWeek : older;
  }
}
