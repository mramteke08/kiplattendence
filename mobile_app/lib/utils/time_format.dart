String formatTime12(DateTime? value) {
  if (value == null) return '--:--';
  final period = value.hour >= 12 ? 'PM' : 'AM';
  final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
  final minute = value.minute.toString().padLeft(2, '0');
  return '${hour.toString().padLeft(2, '0')}:$minute $period';
}

String formatDateTime12(DateTime? value) {
  if (value == null) return '--';
  final day = value.day.toString().padLeft(2, '0');
  final month = value.month.toString().padLeft(2, '0');
  final year = value.year.toString();
  return '$day/$month/$year ${formatTime12(value)}';
}
