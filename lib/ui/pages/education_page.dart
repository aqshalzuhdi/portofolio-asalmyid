part of 'page.dart';

class EducationPage extends StatefulWidget {
  const EducationPage({super.key});

  @override
  State<EducationPage> createState() => _EducationPageState();
}

class _EducationPageState extends State<EducationPage> {
  late ScrollController _scrollController;
  late TextEditingController _searchController;
  late FocusNode _searchFocusNode;
  Timer? _searchDebounce;
  bool _onlyTrashed = false;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    context.read<EducationCubit>().fetch(search: '', onlyTrashed: false);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<EducationCubit>().fetchNextPage();
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<EducationCubit>().fetch(
        search: value,
        onlyTrashed: Config.isDebug ? _onlyTrashed : false,
      );
    });
  }

  void _onSwitchTab(bool trashed) {
    if (!Config.isDebug || _onlyTrashed == trashed) return;
    setState(() => _onlyTrashed = trashed);
    context.read<EducationCubit>().fetch(
      search: _searchController.text,
      onlyTrashed: trashed,
    );
  }

  Future<void> _onRefresh() async {
    await context.read<EducationCubit>().fetch(
      search: _searchController.text,
      onlyTrashed: Config.isDebug ? _onlyTrashed : false,
    );
  }

  void _showFeedback(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: textStyle.copyWith(
              fontSize: 12,
              fontWeight: medium,
              color: kWhiteColor,
            ),
          ),
          backgroundColor: isError ? kRedColor : kDarkColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _confirmAction({
    required String title,
    required String message,
    required String confirmLabel,
    required Color confirmColor,
    required Future<ApiReturnValueModel<bool>> Function() action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: kWhiteColor,
        surfaceTintColor: kTransparentColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: kBorderColor, width: 1),
        ),
        title: Text(
          title,
          style: textStyle.copyWith(
            fontSize: 16,
            fontWeight: bold,
            color: kBlackColor,
          ),
        ),
        content: Text(
          message,
          style: textStyle.copyWith(
            fontSize: 13,
            color: kGreyColor,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            style: TextButton.styleFrom(
              foregroundColor: kGreyColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: Text(
              'Cancel',
              style: textStyle.copyWith(fontSize: 13, fontWeight: semiBold),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmColor,
              foregroundColor: kWhiteColor,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: Text(
              confirmLabel,
              style: textStyle.copyWith(
                fontSize: 13,
                fontWeight: semiBold,
                color: kWhiteColor,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final res = await action();
    _showFeedback(
      res.message ??
          (res.status == true ? 'Action completed.' : 'Action failed.'),
      isError: res.status != true,
    );
  }

  Future<void> _openForm([EducationModel? education]) async {
    final result = await Get.to<bool>(
      () => EducationFormPage(education: education),
    );
    if (result == true && mounted) {
      _onRefresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final showTrashTab = Config.isDebug;

    return InitialPage(
      onRefresh: _onRefresh,
      scrollController: _scrollController,
      centerTitle: !_isSearching,
      title: _isSearching
          ? TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              autofocus: true,
              onChanged: _onSearchChanged,
              style: textStyle.copyWith(
                fontSize: 14,
                fontWeight: medium,
                color: kBlackColor,
              ),
              decoration: InputDecoration(
                hintText: 'Search institution, degree, or major...',
                hintStyle: textStyle.copyWith(
                  fontSize: 14,
                  color: kTextMutedColor,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            )
          : Text(
              'Education',
              style: textStyle.copyWith(
                fontSize: 16,
                fontWeight: bold,
                color: kBlackColor,
              ),
            ),
      appBarActions: [
        if (_isSearching)
          IconButton(
            icon: Icon(Icons.close, color: kBlackColor),
            onPressed: () {
              _searchDebounce?.cancel();
              final hadQuery = _searchController.text.trim().isNotEmpty;
              _searchController.clear();
              setState(() {
                _isSearching = false;
              });
              if (hadQuery) {
                context.read<EducationCubit>().fetch(
                  search: '',
                  onlyTrashed: Config.isDebug ? _onlyTrashed : false,
                );
              }
            },
          )
        else
          IconButton(
            icon: Icon(Icons.search, color: kBlackColor, size: 26),
            onPressed: () {
              setState(() {
                _isSearching = true;
              });
              _searchFocusNode.requestFocus();
            },
          ),
      ],
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        backgroundColor: kDarkColor,
        foregroundColor: kWhiteColor,
        elevation: 0,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
      children: [
        if (showTrashTab) ...[
          _buildTrashTabs(),
          const SizedBox(height: 12),
        ],
        BlocBuilder<EducationCubit, EducationState>(
          builder: (context, state) {
            if (state is EducationInitial) {
              return _buildLoadingSkeleton();
            }

            if (state is EducationFailed) {
              return ErrorCustomableWidget(
                payload: state.exception,
                onRefresh: _onRefresh,
              );
            }

            if (state is EducationSuccess) {
              if (state.data.isEmpty) {
                return _buildEmptyState(isTrashed: state.onlyTrashed);
              }

              return Column(
                children: [
                  ...List.generate(state.data.length, (index) {
                    final education = state.data[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == state.data.length - 1 ? 0 : 10,
                      ),
                      child: _EducationCard(
                        education: education,
                        isTrashed: state.onlyTrashed && showTrashTab,
                        onEdit: () => _openForm(education),
                        onDelete: () {
                          if (education.id == null) return;
                          _confirmAction(
                            title: 'Delete Education',
                            message:
                                'Move "${education.institution ?? 'this education'}" to trash?',
                            confirmLabel: 'Delete',
                            confirmColor: kRedColor,
                            action: () => context
                                .read<EducationCubit>()
                                .deleteEducation(education.id!),
                          );
                        },
                        onRestore: () {
                          if (education.id == null) return;
                          _confirmAction(
                            title: 'Restore Education',
                            message:
                                'Restore "${education.institution ?? 'this education'}" back to active list?',
                            confirmLabel: 'Restore',
                            confirmColor: kSuccessColor,
                            action: () => context
                                .read<EducationCubit>()
                                .restoreEducation(education.id!),
                          );
                        },
                        onForceDelete: () {
                          if (education.id == null) return;
                          _confirmAction(
                            title: 'Permanent Delete',
                            message:
                                'Permanently delete "${education.institution ?? 'this education'}"? This action cannot be undone.',
                            confirmLabel: 'Force Delete',
                            confirmColor: kRedColor,
                            action: () => context
                                .read<EducationCubit>()
                                .forceDeleteEducation(education.id!),
                          );
                        },
                      ),
                    );
                  }),
                  if (state.isNextPage)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: kDarkColor,
                        ),
                      ),
                    ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  Widget _buildTrashTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: kSurfaceMutedColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentTab(
              label: 'Active',
              selected: !_onlyTrashed,
              onTap: () => _onSwitchTab(false),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _SegmentTab(
              label: 'Trash',
              selected: _onlyTrashed,
              isDestructive: true,
              onTap: () => _onSwitchTab(true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return Column(
      children: List.generate(4, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index == 3 ? 0 : 10),
          child: Shimmer.fromColors(
            baseColor: kSurfaceMutedColor,
            highlightColor: kBorderColor,
            child: Container(
              height: 124,
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: kBorderColor, width: 1),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildEmptyState({required bool isTrashed}) {
    final hasSearch = _searchController.text.trim().isNotEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor, width: 1),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: kSurfaceMutedColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: kBorderColor, width: 1),
            ),
            child: Icon(
              isTrashed ? Icons.delete_outline : Icons.school_outlined,
              size: 20,
              color: kTextMutedColor,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isTrashed
                ? 'Trash is empty'
                : (hasSearch ? 'No matching educations' : 'No educations yet'),
            style: textStyle.copyWith(
              fontSize: 15,
              fontWeight: bold,
              color: kBlackColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isTrashed
                ? 'Deleted education records will appear here while debug mode is active.'
                : (hasSearch
                      ? 'Try adjusting your search keyword.'
                      : 'Add your academic background to display on your portfolio.'),
            textAlign: TextAlign.center,
            style: textStyle.copyWith(
              fontSize: 12,
              color: kTextMutedColor,
              height: 1.5,
            ),
          ),
          if (!isTrashed && !hasSearch) ...[
            const SizedBox(height: 18),
            SizedBox(
              width: 180,
              child: ButtonWidget(
                text: 'Add Education',
                icon: Icons.add,
                iconLeading: true,
                height: 40,
                borderRadius: 8,
                color: kDarkColor,
                onPressed: () => _openForm(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EducationCard extends StatelessWidget {
  final EducationModel education;
  final bool isTrashed;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRestore;
  final VoidCallback onForceDelete;

  const _EducationCard({
    required this.education,
    required this.isTrashed,
    required this.onEdit,
    required this.onDelete,
    required this.onRestore,
    required this.onForceDelete,
  });

  @override
  Widget build(BuildContext context) {
    final institution = (education.institution ?? '').trim();
    final degree = (education.degree ?? '').trim();
    final major = (education.major ?? '').trim();
    final location = (education.location ?? '').trim();
    final startDate = (education.startDate ?? '').trim();
    final endDate = (education.endDate ?? '').trim();
    final description = (education.description ?? '').trim();

    final degreeMajor = [
      if (degree.isNotEmpty) degree,
      if (major.isNotEmpty) major,
    ].join(' - ');

    final period = [
      if (startDate.isNotEmpty) startDate,
      if (endDate.isNotEmpty) endDate,
    ].join(' - ');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: kSurfaceMutedColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: kBorderColor, width: 1),
                ),
                child: Icon(
                  Icons.school_outlined,
                  size: 20,
                  color: kDarkColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      institution.isNotEmpty
                          ? institution
                          : 'Unnamed Institution',
                      style: textStyle.copyWith(
                        fontSize: 15,
                        fontWeight: bold,
                        color: kBlackColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (degreeMajor.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        degreeMajor,
                        style: textStyle.copyWith(
                          fontSize: 13,
                          fontWeight: semiBold,
                          color: kGreyColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: education.isActive
                      ? kSuccessColor.withValues(alpha: 0.08)
                      : kSurfaceMutedColor,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: education.isActive
                        ? kSuccessColor.withValues(alpha: 0.3)
                        : kBorderColor,
                    width: 1,
                  ),
                ),
                child: Text(
                  education.isActive ? 'Active' : 'Inactive',
                  style: textStyle.copyWith(
                    fontSize: 10,
                    fontWeight: semiBold,
                    color: education.isActive
                        ? kSuccessColor
                        : kTextMutedColor,
                  ),
                ),
              ),
            ],
          ),
          if (period.isNotEmpty ||
              location.isNotEmpty ||
              education.gpa != null) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (period.isNotEmpty)
                  _EducationTag(
                    icon: Icons.calendar_today_outlined,
                    text: period,
                  ),
                if (location.isNotEmpty)
                  _EducationTag(
                    icon: Icons.location_on_outlined,
                    text: location,
                  ),
                if (education.gpa != null)
                  _EducationTag(
                    icon: Icons.grade_outlined,
                    text: 'GPA ${education.gpa!.toStringAsFixed(2)}',
                  ),
              ],
            ),
          ],
          if (description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              description,
              style: textStyle.copyWith(
                fontSize: 12,
                color: kGreyColor,
                height: 1.45,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 12),
          Divider(height: 1, thickness: 1, color: kSurfaceMutedColor),
          const SizedBox(height: 10),
          Row(
            children: isTrashed
                ? [
                    Expanded(
                      child: _CardActionButton(
                        label: 'Restore',
                        icon: Icons.restore_outlined,
                        textColor: kSuccessColor,
                        borderColor: kSuccessColor.withValues(alpha: 0.3),
                        backgroundColor: kSuccessColor.withValues(alpha: 0.08),
                        onTap: onRestore,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _CardActionButton(
                        label: 'Force Delete',
                        icon: Icons.delete_forever_outlined,
                        textColor: kRedColor,
                        borderColor: kRedColor.withValues(alpha: 0.25),
                        backgroundColor: kRedColor.withValues(alpha: 0.07),
                        onTap: onForceDelete,
                      ),
                    ),
                  ]
                : [
                    Expanded(
                      child: _CardActionButton(
                        label: 'Edit',
                        icon: Icons.edit_outlined,
                        textColor: kBlackColor,
                        borderColor: kBorderColor,
                        backgroundColor: kWhiteColor,
                        onTap: onEdit,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _CardActionButton(
                        label: 'Delete',
                        icon: Icons.delete_outline,
                        textColor: kRedColor,
                        borderColor: kRedColor.withValues(alpha: 0.25),
                        backgroundColor: kRedColor.withValues(alpha: 0.07),
                        onTap: onDelete,
                      ),
                    ),
                  ],
          ),
        ],
      ),
    );
  }
}

class _EducationTag extends StatelessWidget {
  final IconData icon;
  final String text;

  const _EducationTag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: kSurfaceMutedColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: kBorderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: kTextMutedColor),
          const SizedBox(width: 5),
          Text(
            text,
            style: textStyle.copyWith(
              fontSize: 11,
              fontWeight: semiBold,
              color: kDarkColor,
            ),
          ),
        ],
      ),
    );
  }
}