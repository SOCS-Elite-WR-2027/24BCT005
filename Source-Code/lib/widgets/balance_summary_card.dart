import 'package:material_ui/material_ui.dart';

class BalanceSummaryCard extends StatelessWidget {
  const BalanceSummaryCard({super.key, this.label = 'Outstanding', this.amount = 0});

  final String label;
  final num amount;

  @override
  Widget build(BuildContext context) {
    return Card(child: ListTile(title: Text(label), subtitle: Text('$amount')));
  }
}
