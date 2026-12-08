import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const TradeApp());
}

class TradeApp extends StatelessWidget {
  const TradeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: '021 Trade',
      home: Scaffold(
        body: Center(child: Text('021 Trade')),
      ),
    );
  }
}
