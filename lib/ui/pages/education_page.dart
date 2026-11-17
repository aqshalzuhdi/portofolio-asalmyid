part of 'page.dart';

class EducationPage extends StatefulWidget {
  const new({super.key});

  @override
  State<EducationPage> createState() => _EducationPageState();
}

class _EducationPageState extends State<EducationPage> {
  @override
  Widget build(BuildContext context) {
    return InitialPage(
      title: Text('Education', style: textStyle.copyWith(fontSize: 16, fontWeight: bold)),
      centerTitle: true,
      appBarActions: [Icon(Icons.add)],
    );
  }
}