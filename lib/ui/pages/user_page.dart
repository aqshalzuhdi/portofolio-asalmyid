part of 'page.dart';

class UserPage extends StatefulWidget {
  const new({super.key});

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  @override
  Widget build(BuildContext context) {
    return InitialPage(
      title: Text('User', style: textStyle.copyWith(fontSize: 16, fontWeight: bold)),
      centerTitle: true,
      appBarActions: [Icon(Icons.add)],
    );
  }
}