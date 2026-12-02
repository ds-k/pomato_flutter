String formatWon(int value) {
  final s = value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '$s원';
}

/// 40만원, 1,500만원, 1.2억 처럼 짧게
String formatWonShort(int value) {
  if (value >= 100000000) {
    final eok = value / 100000000;
    return '${eok.toStringAsFixed(eok == eok.roundToDouble() ? 0 : 1)}억원';
  }
  if (value >= 10000 && value % 10000 == 0) {
    return '${formatWon(value ~/ 10000).replaceAll('원', '')}만원';
  }
  return formatWon(value);
}

String timeAgo(DateTime time, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(time);
  if (diff.inSeconds < 60) return '방금 전';
  if (diff.inMinutes < 60) return '${diff.inMinutes}분 전';
  if (diff.inHours < 24) return '${diff.inHours}시간 전';
  if (diff.inDays < 7) return '${diff.inDays}일 전';
  if (diff.inDays < 30) return '${diff.inDays ~/ 7}주 전';
  if (diff.inDays < 365) return '${diff.inDays ~/ 30}달 전';
  return '${diff.inDays ~/ 365}년 전';
}

String formatDate(DateTime d) =>
    '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';

String formatTime(DateTime d) {
  final h = d.hour;
  final m = d.minute.toString().padLeft(2, '0');
  final period = h < 12 ? '오전' : '오후';
  final hh = h % 12 == 0 ? 12 : h % 12;
  return '$period $hh:$m';
}

/// 마감일까지 D-n
String? dDay(DateTime? deadline, {DateTime? now}) {
  if (deadline == null) return null;
  final today = DateTime(
    (now ?? DateTime.now()).year,
    (now ?? DateTime.now()).month,
    (now ?? DateTime.now()).day,
  );
  final target = DateTime(deadline.year, deadline.month, deadline.day);
  final days = target.difference(today).inDays;
  if (days < 0) return '마감';
  if (days == 0) return 'D-Day';
  return 'D-$days';
}
