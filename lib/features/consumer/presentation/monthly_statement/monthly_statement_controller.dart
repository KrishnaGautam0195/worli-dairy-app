import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ConsumerMonthlyStatementController extends GetxController {
  final Rx<DateTime> selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  ).obs;

  String get formattedMonth =>
      DateFormat('MMMM yyyy').format(selectedMonth.value);

  void previousMonth() {
    final current = selectedMonth.value;
    selectedMonth.value = DateTime(current.year, current.month - 1, 1);
  }

  void nextMonth() {
    final current = selectedMonth.value;
    selectedMonth.value = DateTime(current.year, current.month + 1, 1);
  }
}
