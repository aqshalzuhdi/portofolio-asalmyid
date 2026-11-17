part of 'page.dart';

class ProfilePage extends StatefulWidget {
  const new({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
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
      children: [
        Align(
          alignment: Alignment.center,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 122,
                height: 122,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                    colors: [Color(0xFF3B82F6), Color(0xFF2DD4BF)],
                  ),
                ),
                padding: EdgeInsets.all(4),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: kWhiteColor,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.network(
                    // 'https://i.pravatar.cc/150?img=45',
                    'https://asal.my.id/_nuxt/my-avatar.xOFCNaZO.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.account_circle,
                        size: 136,
                        color: kGreyColor.withValues(alpha: 0.4),
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: kPrimaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: kWhiteColor, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: kPrimaryColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(Icons.edit, size: 22, color: kWhiteColor),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Muhammad Aqshal Falasifah Zuhdi',
          textAlign: TextAlign.center,
          style: textStyle.copyWith(
            fontSize: 18,
            fontWeight: extraBold,
            color: kBlackColor,
          ),
        ),
        Text(
          'Software Engineer',
          textAlign: TextAlign.center,
          style: textStyle.copyWith(
            fontSize: 14,
            fontWeight: medium,
            color: kGreyColor,
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.center,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              'Laravel · Flutter · MySQL',
              textAlign: TextAlign.justify,
              style: textStyle.copyWith(
                fontSize: 10,
                fontWeight: regular,
                color: Colors.green,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Center(child: Text('Card total')),
        const SizedBox(height: 18),
        Column(
          children: [
            Row(
              children: [
                Icon(Icons.school, size: 16, color: kBlackColor),
                const SizedBox(width: 8),
                Text(
                  'Educations',
                  style: textStyle.copyWith(
                    fontSize: 16,
                    fontWeight: bold,
                    color: kBlackColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(Icons.school, color: kPrimaryColor),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Politeknik Elektronika Negeri Surabaya',
                          style: textStyle.copyWith(
                            fontSize: 14,
                            fontWeight: bold,
                            color: kBlackColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Teknik Elektronika • 2020 / 2024',
                          style: textStyle.copyWith(
                            fontSize: 12,
                            fontWeight: regular,
                            color: kGreyColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            'GPA 3.47 / 4.00',
                            style: textStyle.copyWith(
                              fontSize: 10,
                              fontWeight: bold,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Column(
          children: [
            Row(
              children: [
                Icon(Icons.settings, size: 16, color: kBlackColor),
                const SizedBox(width: 8),
                Text(
                  'Settings',
                  style: textStyle.copyWith(
                    fontSize: 16,
                    fontWeight: bold,
                    color: kBlackColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Icon(Icons.lock, color: Colors.green),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Change Password',
                              style: textStyle.copyWith(
                                fontSize: 14,
                                fontWeight: bold,
                                color: kBlackColor,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Update authentication info',
                              style: textStyle.copyWith(
                                fontSize: 12,
                                fontWeight: regular,
                                color: kGreyColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.navigate_next, size: 24, color: kGreyColor),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        ButtonWidget(
          text: 'Logout',
          color: Color(0xFF991B1B).withValues(alpha: 0.8),
          onPressed: () async {
            await Session.clearSession();
            
            Get.off(() => LoginPage());
          },
        ),
      ],
      // children: List.generate(30, (index) {
      //   return Container(
      //     margin: EdgeInsets.only(bottom: 16),
      //     padding: EdgeInsets.all(24),
      //     decoration: BoxDecoration(
      //       color: kWhiteColor,
      //       borderRadius: BorderRadius.circular(14),
      //       boxShadow: [
      //         BoxShadow(
      //           color: kBlackColor.withValues(alpha: 0.05),
      //           blurRadius: 10,
      //           offset: const Offset(0, -5),
      //         ),
      //       ],
      //     ),
      //     child: Row(
      //       children: [
      //         CircleAvatar(
      //           backgroundColor: Colors
      //               .primaries[index % Colors.primaries.length]
      //               .withValues(alpha: 0.2),
      //           child: Text('${index + 1}'),
      //         ),
      //         const SizedBox(width: 16),
      //         Column(
      //           crossAxisAlignment: CrossAxisAlignment.start,
      //           children: [
      //             Text(
      //               'Dummy item ${index + 1}',
      //               style: textStyle.copyWith(fontWeight: bold, fontSize: 16),
      //             ),
      //             Text(
      //               'Scroll ke bawah untuk test SliverAppBar',
      //               style: textStyle.copyWith(color: kGreyColor, fontSize: 12),
      //             ),
      //           ],
      //         ),
      //       ],
      //     ),
      //   );
      // }),
    );
  }
}
