part of 'page.dart';

class InitialPage extends StatelessWidget {
  final Widget? title;
  final bool? centerTitle;
  final List<Widget>? appBarActions;
  final Widget? appBarLeading;
  final Widget? stickyHeader;
  final double stickyHeaderHeight;
  final FloatingActionButton? floatingActionButton;
  final Widget? body;
  final List<Widget>? children;
  final Widget? child;
  final Color? backgroundColor;
  final Future<void> Function()? onRefresh;
  final ScrollController? scrollController;
  final Widget? bottomNavigationBar;

  const InitialPage({
    super.key,
    this.title,
    this.centerTitle,
    this.appBarActions,
    this.appBarLeading,
    this.stickyHeader,
    this.stickyHeaderHeight = 100.0,
    this.floatingActionButton,
    this.body,
    this.children,
    this.child,
    this.backgroundColor,
    this.onRefresh,
    this.scrollController,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    // final scaffoldKey = GlobalKey<ScaffoldState>();
    final bgColor = backgroundColor ?? const Color(0xFFF8F9FA);

    Widget scrollViewContent = CustomScrollView(
      // 2. Pasang controller ke CustomScrollView
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverAppBar(
          pinned: true, // Wajib true agar AppBar tidak hilang
          floating: false,
          elevation: 0,
          backgroundColor: bgColor,
          leading: appBarLeading,
          actions: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: appBarActions ?? []),
            ),
          ],
          centerTitle: centerTitle ?? false,
          title: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: title,
          ),
        ),

        if (stickyHeader != null)
          SliverPersistentHeader(
            // 3. Ubah pinned menjadi false agar saat title terganti,
            // header lama ini mulus ikut ter-scroll ke atas layar
            pinned: false,
            floating: true,
            delegate: _StickyHeaderDelegate(
              child: stickyHeader!,
              height: stickyHeaderHeight,
            ),
          ),

        if (body != null) SliverToBoxAdapter(child: body),

        if (body == null && children != null)
          SliverPadding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
            sliver: SliverList(delegate: SliverChildListDelegate(children!)),
          ),

        if (body == null && child != null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Align(alignment: Alignment.bottomCenter, child: child),
          ),
      ],
    );

    return Scaffold(
      // key: scaffoldKey,
      backgroundColor: bgColor,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      body: onRefresh != null
          ? RefreshIndicator(onRefresh: onRefresh!, child: scrollViewContent)
          : scrollViewContent,
    );
  }
}

// Pindahkan Delegate ke sini agar InitialPage bisa memakainya berulang kali
class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _StickyHeaderDelegate({required this.child, required this.height});

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(covariant _StickyHeaderDelegate oldDelegate) {
    return oldDelegate.child != child || oldDelegate.height != height;
  }
}
