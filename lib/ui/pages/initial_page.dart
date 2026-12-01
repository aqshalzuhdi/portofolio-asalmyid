part of 'page.dart';

class InitialPage extends StatelessWidget {
  final Object? state;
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
    this.state,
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
    final isFailed = state is AppFailureState;
    final bgColor = backgroundColor ?? const Color(0xFFF8F9FA);

    Widget scrollViewContent = CustomScrollView(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverAppBar(
          pinned: true,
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
            pinned: false,
            floating: true,
            delegate: _StickyHeaderDelegate(
              child: stickyHeader!,
              height: stickyHeaderHeight,
            ),
          ),

        if (isFailed)
          SliverToBoxAdapter(
            child: ErrorCustomableWidget(
              payload: (state as AppFailureState).exception,
              onRefresh: onRefresh,
              // shrinkWrap: true,
            ),
          )
        else ...[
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
