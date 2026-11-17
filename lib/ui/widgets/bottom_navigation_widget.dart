part of 'widget.dart';

class BottomNavigationWidget extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTapItem;

  const BottomNavigationWidget({
    super.key,
    required this.selectedIndex,
    required this.onTapItem,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 0,
        currentIndex: selectedIndex,
        onTap: (index) {
          onTapItem(index);
        },
        selectedItemColor: const Color(0xFF3B2A99),
        unselectedItemColor: Colors.grey.shade600,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 11,
        ),
        items: const [
          BottomNavigationBarItem(
            activeIcon: Icon(Icons.grid_view_rounded),
            icon: Icon(Icons.grid_view_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            activeIcon: Icon(Icons.work_rounded),
            icon: Icon(Icons.work_outline_rounded),
            label: 'Applications',
          ),
          BottomNavigationBarItem(
            // activeIcon: Icon(Icons.insert_chart_rounded),
            // icon: Icon(Icons.insert_chart_outlined_rounded),
            activeIcon: Icon(Icons.trending_up_rounded),
            icon: Icon(Icons.trending_up_rounded),
            label: 'Analytics',
          ),
          BottomNavigationBarItem(
            activeIcon: Icon(Icons.person_rounded),
            icon: Icon(Icons.person_outline_rounded),
            // icon: CircleAvatar(
            //   radius: 14,
            //   backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=47'),
            // ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
