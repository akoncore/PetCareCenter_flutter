import 'package:intl/intl.dart';

String formatDateTime(DateTime d) => DateFormat('EEE, d MMM y • HH:mm').format(d);
String formatDate(DateTime d) => DateFormat('d MMM y').format(d);
String formatPrice(double price) => '${NumberFormat('#,##0', 'en').format(price)} ₸';
String capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
