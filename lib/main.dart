import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const LuumApp());
}

class LuumApp extends StatelessWidget {
  const LuumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Lúum',
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: Center(child: Text('Lúum'))),
    );
  }
}
