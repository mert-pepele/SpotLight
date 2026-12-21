import 'package:intl/intl.dart';

final _dateFormat = DateFormat('dd.MM.yyyy');
final _dateTimeFormat = DateFormat('dd.MM.yyyy HH:mm');

String formatDate(DateTime? date) => date == null ? '-' : _dateFormat.format(date);

String formatDateTime(DateTime? date) =>
    date == null ? '-' : _dateTimeFormat.format(date);