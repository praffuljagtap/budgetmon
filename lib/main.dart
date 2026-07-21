import 'package:flutter/cupertino.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'schema.dart';
import 'screens/root_tab_scaffold.dart';

late final Isar isar;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dir = await getApplicationDocumentsDirectory();
  isar = await Isar.open(
    [ExpenseSchema, BudgetSchema],
    directory: dir.path,
  );

  runApp(const BudgetMonApp());
}

class BudgetMonApp extends StatelessWidget {
  const BudgetMonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: 'BudgetMon',
      home: RootTabScaffold(),
    );
  }
}
