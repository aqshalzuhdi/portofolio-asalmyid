part of 'page.dart';

class SkillPage extends StatefulWidget {
  const SkillPage({super.key});

  @override
  State<SkillPage> createState() => _SkillPageState();
}

class _SkillPageState extends State<SkillPage> {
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
    context.read<SkillCubit>().fetch(search: '', onlyTrashed: false);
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
      context.read<SkillCubit>().fetchNextPage();
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<SkillCubit>().fetch(
        search: value,
        onlyTrashed: Config.isDebug ? _onlyTrashed : false,
      );
    });
  }

  void _onSwitchTab(bool trashed) {
    if (!Config.isDebug || _onlyTrashed == trashed) return;
    setState(() => _onlyTrashed = trashed);
    context.read<SkillCubit>().fetch(
      search: _searchController.text,
      onlyTrashed: trashed,
    );
  }

  Future<void> _onRefresh() async {
    await context.read<SkillCubit>().fetch(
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

  Future<void> _openForm([SkillModel? skill]) async {
    final result = await Get.to<bool>(
      () => SkillFormPage(skill: skill),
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
                hintText: 'Search skill name or category...',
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
              'Skill',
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
                context.read<SkillCubit>().fetch(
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
        BlocBuilder<SkillCubit, SkillState>(
          builder: (context, state) {
            if (state is SkillInitial) {
              return _buildLoadingSkeleton();
            }

            if (state is SkillFailed) {
              return ErrorCustomableWidget(
                payload: state.exception,
                onRefresh: _onRefresh,
              );
            }

            if (state is SkillSuccess) {
              if (state.data.isEmpty) {
                return _buildEmptyState(isTrashed: state.onlyTrashed);
              }

              return Column(
                children: [
                  ...List.generate(state.data.length, (index) {
                    final skill = state.data[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == state.data.length - 1 ? 0 : 10,
                      ),
                      child: _SkillCard(
                        skill: skill,
                        isTrashed: state.onlyTrashed && showTrashTab,
                        onEdit: () => _openForm(skill),
                        onDelete: () {
                          if (skill.id == null) return;
                          _confirmAction(
                            title: 'Delete Skill',
                            message:
                                'Move "${skill.name ?? 'this skill'}" to trash?',
                            confirmLabel: 'Delete',
                            confirmColor: kRedColor,
                            action: () => context
                                .read<SkillCubit>()
                                .deleteSkill(skill.id!),
                          );
                        },
                        onRestore: () {
                          if (skill.id == null) return;
                          _confirmAction(
                            title: 'Restore Skill',
                            message:
                                'Restore "${skill.name ?? 'this skill'}" back to active list?',
                            confirmLabel: 'Restore',
                            confirmColor: kSuccessColor,
                            action: () => context
                                .read<SkillCubit>()
                                .restoreSkill(skill.id!),
                          );
                        },
                        onForceDelete: () {
                          if (skill.id == null) return;
                          _confirmAction(
                            title: 'Permanent Delete',
                            message:
                                'Permanently delete "${skill.name ?? 'this skill'}"? This action cannot be undone.',
                            confirmLabel: 'Force Delete',
                            confirmColor: kRedColor,
                            action: () => context
                                .read<SkillCubit>()
                                .forceDeleteSkill(skill.id!),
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
              height: 112,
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
              isTrashed ? Icons.delete_outline : Icons.code_outlined,
              size: 20,
              color: kTextMutedColor,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isTrashed
                ? 'Trash is empty'
                : (hasSearch ? 'No matching skills' : 'No skills yet'),
            style: textStyle.copyWith(
              fontSize: 15,
              fontWeight: bold,
              color: kBlackColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isTrashed
                ? 'Deleted skill records will appear here while debug mode is active.'
                : (hasSearch
                      ? 'Try adjusting your search keyword.'
                      : 'Add your technical and domain skills to showcase on your portfolio.'),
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
                text: 'Add Skill',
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

class _SkillCard extends StatelessWidget {
  final SkillModel skill;
  final bool isTrashed;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRestore;
  final VoidCallback onForceDelete;

  const _SkillCard({
    required this.skill,
    required this.isTrashed,
    required this.onEdit,
    required this.onDelete,
    required this.onRestore,
    required this.onForceDelete,
  });

  @override
  Widget build(BuildContext context) {
    final name = (skill.name ?? '').trim();
    final category = (skill.category ?? '').trim();
    final imageUrl = (skill.image ?? '').trim();
    final description = (skill.description ?? '').trim();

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
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: kSurfaceMutedColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: kBorderColor, width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildFallbackImage(),
                      )
                    : _buildFallbackImage(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isNotEmpty ? name : 'Unnamed Skill',
                      style: textStyle.copyWith(
                        fontSize: 15,
                        fontWeight: bold,
                        color: kBlackColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (category.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: kSurfaceMutedColor,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: kBorderColor, width: 1),
                        ),
                        child: Text(
                          category,
                          style: textStyle.copyWith(
                            fontSize: 11,
                            fontWeight: semiBold,
                            color: kDarkColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: skill.isActive
                      ? kSuccessColor.withValues(alpha: 0.08)
                      : kSurfaceMutedColor,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: skill.isActive
                        ? kSuccessColor.withValues(alpha: 0.3)
                        : kBorderColor,
                    width: 1,
                  ),
                ),
                child: Text(
                  skill.isActive ? 'Active' : 'Inactive',
                  style: textStyle.copyWith(
                    fontSize: 10,
                    fontWeight: semiBold,
                    color: skill.isActive ? kSuccessColor : kTextMutedColor,
                  ),
                ),
              ),
            ],
          ),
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

  Widget _buildFallbackImage() {
    return Center(
      child: Icon(Icons.code_outlined, size: 20, color: kTextMutedColor),
    );
  }
}