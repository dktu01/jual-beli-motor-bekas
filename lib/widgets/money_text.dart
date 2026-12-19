import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

String rupiah(num value) => NumberFormat.currency(
  locale: 'id_ID', symbol: 'Rp', decimalDigits: 0).format(value);

class MoneyText extends StatelessWidget {
  final num value;
  final TextStyle? style;
  const MoneyText(this.value, {super.key, this.style});
  @override
  Widget build(BuildContext context) => Text(rupiah(value), style: style);
}
