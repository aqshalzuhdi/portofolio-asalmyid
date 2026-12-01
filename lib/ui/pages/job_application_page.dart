part of 'page.dart';

class JobApplicationPage extends StatefulWidget {
  const JobApplicationPage({super.key});

  @override
  State<JobApplicationPage> createState() => _JobApplicationPageState();
}

class _JobApplicationPageState extends State<JobApplicationPage> {
  late ScrollController _scrollController;

  final TextEditingController _searchTextController = TextEditingController();

  bool _isScrolled = false;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    _initialize();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 300) {
      context.read<JobApplicationCubit>().fetchNextPage();
    }

    final isScrolled = _scrollController.offset > 60;

    if (isScrolled != _isScrolled) {
      setState(() => _isScrolled = isScrolled);
    }
  }

  void _initialize() async {
    context.read<JobApplicationCubit>().fetch();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    setState(() {
      _searchTextController.clear();
      _isSearching = false;
    });

    _initialize();
    await Future.delayed(const Duration(seconds: 2));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JobApplicationCubit, JobApplicationState>(
      builder: (context, state) {
        return InitialPage(
          state: state,
          onRefresh: _refreshData,
          scrollController: _scrollController,
          title: _isSearching
              ? TextField(
                  controller: _searchTextController,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Search job application',
                    border: InputBorder.none,
                    hintStyle: textStyle.copyWith(
                      color: kGreyColor,
                      fontSize: 14,
                    ),
                  ),
                  style: textStyle.copyWith(fontSize: 16),
                  // onSubmitted: (value) {
                  //   Utils.log('search: $value');
                  //   context.read<JobApplicationCubit>().fetch(search: value);
                  // },
                  onEditingComplete: () {
                    var value = _searchTextController.text;
                    Utils.log('search: $value');
                    
                    context.read<JobApplicationCubit>().fetch(search: value);
                  },
                  // onEditingComplete: (value) {
                  //   // context.read<JobApplicationCubit>().search(value);
                  //   Utils.log('search: $value');
                  // },
                  onChanged: (value) {
                    // context.read<JobApplicationCubit>().search(value);
                  },
                )
              : AppBarLogoWidget(),
          appBarActions: [
            if (_isSearching)
              IconButton(
                icon: Icon(Icons.close, color: kBlackColor),
                onPressed: () {
                  _initialize();
                  _searchTextController.clear();

                  setState(() {
                    _isSearching = false;
                  });

                  // context.read<JobApplicationCubit>().search('');
                },
              )
            else
              IconButton(
                icon: Icon(Icons.search, color: kBlackColor, size: 26),
                onPressed: () {
                  setState(() {
                    _isSearching = true;
                  });
                },
              ),

            // IconButton(
            //   icon: Icon(Icons.add, color: kBlackColor, size: 28),
            //   onPressed: () {},
            // ),
          ],
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              // Navigate to add job application page
            },
            backgroundColor: kPrimaryColor,
            foregroundColor: kWhiteColor,
            shape: CircleBorder(),
            child: Icon(Icons.add),
          ),
          children: (state is JobApplicationSuccess)
              ? [
                  ...state.data.map(
                    (e) => Column(
                      children: [
                        _JobApplicationWidget(
                          id: e.id ?? 0,
                          position: e.position ?? '',
                          companyName: e.company?.name ?? '',
                          companyLogoUrl: e.company?.logo ?? '',
                          companyLocation: e.location ?? '',
                          status: e.jobApplicationActivities?.first.status ?? 0,
                          viewCount:
                              (e.jobApplicationActivities?.isEmpty == false)
                              ? Utils.toStringSafe(
                                  e.jobApplicationActivities
                                      ?.where(
                                        (e) =>
                                            e.status ==
                                            JobApplicationStatus
                                                .portfolioReview
                                                .code,
                                      )
                                      .length,
                                )!
                              : '0',
                          lastUpdate: Utils.formatDateTime(
                            e.jobApplicationActivities?.first.activityDate,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                    ),
                  ),

                  if (state.isNextPage)
                    _JobApplicationWidget(
                      id: 0,
                      position: '',
                      companyName: '',
                      companyLogoUrl: '',
                      companyLocation: '',
                      status: 0,
                      viewCount: '0',
                      lastUpdate: '',
                      isLoading: true,
                    ),
                ]
              : List.generate(
                  5,
                  (index) => Column(
                    children: [
                      _JobApplicationWidget(
                        id: 0,
                        position: '',
                        companyName: '',
                        companyLogoUrl: '',
                        companyLocation: '',
                        status: 0,
                        viewCount: '0',
                        lastUpdate: '',
                        isLoading: true,
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),

          // children: (state is JobApplicationSuccess)
          //     ? state.data
          //           .map(
          //             (e) => Column(
          //               children: [
          //                 _JobApplicationWidget(
          //                   position: e.position ?? '',
          //                   companyName: e.company?.name ?? '',
          //                   companyLogoUrl: e.company?.logo ?? '',
          //                   companyLocation: e.location ?? '',
          //                   status:
          //                       (e.jobApplicationActivities?.isNotEmpty == true)
          //                       ? (e.jobApplicationActivities?.first.status ??
          //                             0)
          //                       : 0,
          //                   viewCount:
          //                       Utils.toStringSafe(
          //                         e.jobApplicationActivities
          //                             ?.where(
          //                               (e) =>
          //                                   e.status ==
          //                                   JobApplicationStatus
          //                                       .portfolioReview
          //                                       .code,
          //                             )
          //                             .length,
          //                       ) ??
          //                       '0',
          //                   lastUpdate: Utils.formatDateTime(
          //                     e.jobApplicationActivities?.first.activityDate,
          //                   ),
          //                 ),
          //                 const SizedBox(height: 14),
          //               ],
          //             ),
          //           )
          //           .toList()
          //     : [Text('Loading...')],
        );
      },
    );
  }
}

class _JobApplicationWidget extends StatelessWidget {
  final int? id;
  final String position;
  final String companyName;
  final String companyLogoUrl;
  final String companyLocation;
  final int status;
  final String viewCount;
  final String lastUpdate;
  final bool isLoading;

  const _JobApplicationWidget({
    required this.id,
    required this.position,
    required this.companyName,
    required this.companyLogoUrl,
    required this.companyLocation,
    required this.status,
    required this.viewCount,
    required this.lastUpdate,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return (isLoading)
        ? Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: 140,
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: kBlackColor.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
            ),
          )
        : Container(
            // height: 150,
            // padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              // color: kWhiteColor,
              // borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: kBlackColor.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: kWhiteColor,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: () {
                  Get.to(JobApplicationActivityPage(jobApplicationId: id,));
                },
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: kBlackColor.withValues(alpha: 0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, -5),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.network(
                                companyLogoUrl,
                                width: 32,
                                height: 32,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 32,
                                    height: 32,
                                    color: kGreyColor.withValues(alpha: 0.1),
                                    child: Icon(
                                      Icons.business,
                                      size: 16,
                                      color: kGreyColor,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  position,
                                  style: textStyle.copyWith(
                                    fontSize: 16,
                                    fontWeight: bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  companyName + (' • ') + companyLocation,
                                  style: textStyle.copyWith(
                                    fontSize: 14,
                                    fontWeight: medium,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          JobStatusWidget(
                            status: JobApplicationStatus.fromInt(status),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.remove_red_eye,
                                size: 12,
                                color: kGreyColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                viewCount + (' viewers'),
                                style: textStyle.copyWith(
                                  fontSize: 12,
                                  fontWeight: medium,
                                  color: kGreyColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.date_range_outlined,
                                size: 12,
                                color: kGreyColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                ('Last update ') + lastUpdate,
                                style: textStyle.copyWith(
                                  fontSize: 12,
                                  fontWeight: medium,
                                  color: kGreyColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
  }
}
