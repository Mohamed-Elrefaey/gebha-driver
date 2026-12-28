import 'package:material_ui/material_ui.dart';

void main() => runApp(const GebhaDriver());

class GebhaDriver extends StatelessWidget {
  const GebhaDriver({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'جبها كابتن',
      debugShowCheckedModeBanner: false,
      // The app is Arabic only, so every route and dialog is laid out RTL.
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const Scaffold(
        body: Center(child: Text('تطبيق الكابتن لسه تحت التجهيز')),
      ),
    );
  }
}
