part of 'page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  List<Widget> get _pages => [
    HomePage(
      onNavigate: (index) {
        setState(() {
          _selectedIndex = index;
        });
      },
    ),
    const JobApplicationPage(),
    const AnalyticsPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationWidget(
        selectedIndex: _selectedIndex,
        onTapItem: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}
