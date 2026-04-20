import 'package:intl/intl.dart';

String prettyDate(DateTime dt) {
  return DateFormat('d MMM, h:mm a').format(dt);
}
