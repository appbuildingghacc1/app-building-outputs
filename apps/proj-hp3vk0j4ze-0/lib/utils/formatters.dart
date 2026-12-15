String formatDistance(double meters) {
  if (meters < 10) {
    return '${meters.round()} m';
  }
  if (meters < 1000) {
    final rounded = (meters / 5).round() * 5;
    return '${rounded.clamp(10, 995)} m';
  }
  final km = meters / 1000;
  return '${km.toStringAsFixed(km >= 10 ? 0 : 1)} km';
}

String formatWalkMinutes(double meters) {
  if (meters < 10) {
    return '0 min';
  }
  final minutes = (meters / 80).round().clamp(1, 999);
  return '$minutes min';
}

String formatRelativeTime(DateTime then, DateTime now) {
  final difference = now.difference(then);
  if (difference.inSeconds < 45) {
    return 'Just now';
  }
  if (difference.inMinutes < 60) {
    return '${difference.inMinutes} min ago';
  }
  if (difference.inHours < 24) {
    final hours = difference.inHours;
    return '$hours ${hours == 1 ? 'hr' : 'hrs'} ago';
  }
  if (difference.inDays == 1) {
    return 'Yesterday';
  }
  if (difference.inDays < 7) {
    return '${difference.inDays} days ago';
  }
  const months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[then.month - 1]} ${then.day}';
}

String formatSavedLabel(DateTime savedAt, DateTime now) {
  final relative = formatRelativeTime(savedAt, now);
  if (relative == 'Just now') {
    return 'Saved just now';
  }
  if (relative == 'Yesterday') {
    return 'Saved yesterday';
  }
  return 'Saved $relative';
}

String formatClock(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.hour < 12 ? 'AM' : 'PM';
  return '$hour:$minute $period';
}
