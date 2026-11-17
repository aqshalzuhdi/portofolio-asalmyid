part of 'page.dart';

class CompanyPage extends StatefulWidget {
  const new({super.key});

  @override
  State<CompanyPage> createState() => CompanyPageState();
}

class CompanyPageState extends State<CompanyPage> {
  @override
  Widget build(BuildContext context) {
    return InitialPage(
      title: Text('Company', style: textStyle.copyWith(fontSize: 16, fontWeight: bold)),
      centerTitle: true,
      appBarActions: [Icon(Icons.add)],
    );
  }
}