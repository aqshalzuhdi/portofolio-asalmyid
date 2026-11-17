part of 'page.dart';

class AnalyticsPage extends StatefulWidget {
  const new({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  late ScrollController _scrollController;
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    // Dengarkan saat layar di-scroll
    _scrollController.addListener(() {
      // Jika di-scroll ke bawah lebih dari 60 piksel, ubah status
      if (_scrollController.offset > 60 && !_isScrolled) {
        setState(() => _isScrolled = true);
      } else if (_scrollController.offset <= 60 && _isScrolled) {
        setState(() => _isScrolled = false);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    await Future.delayed(const Duration(seconds: 2));
  }

  @override
  Widget build(BuildContext context) {
    return InitialPage(
      onRefresh: _refreshData,
      scrollController: _scrollController,
      title: AppBarLogoWidget(
        // alternativeText: _isScrolled ? getGreeting(name: 'Aqshal') : null,
      ),
      children: []
    );
  }
}
