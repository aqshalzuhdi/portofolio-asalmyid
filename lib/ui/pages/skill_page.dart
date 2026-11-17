part of 'page.dart';

class SkillPage extends StatefulWidget {
  const SkillPage({super.key});

  @override
  State<SkillPage> createState() => _SkillPageState();
}

class _SkillPageState extends State<SkillPage> {
  @override
  Widget build(BuildContext context) {
    return InitialPage(
      title: Text('Skill', style: textStyle.copyWith(fontSize: 16, fontWeight: bold)),
      centerTitle: true,
      appBarActions: [Icon(Icons.add)],
    );
  }
}