part of 'page.dart';

class UserPage extends StatefulWidget {
  const UserPage({super.key});

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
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
    context.read<UserCubit>().fetch(search: '', onlyTrashed: false);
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
      context.read<UserCubit>().fetchNextPage();
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<UserCubit>().fetch(
        search: value,
        onlyTrashed: Config.isDebug ? _onlyTrashed : false,
      );
    });
  }

  void _onSwitchTab(bool trashed) {
    if (!Config.isDebug || _onlyTrashed == trashed) return;
    setState(() => _onlyTrashed = trashed);
    context.read<UserCubit>().fetch(
      search: _searchController.text,
      onlyTrashed: trashed,
    );
  }

  Future<void> _onRefresh() async {
    await context.read<UserCubit>().fetch(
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

  Future<void> _openForm([UserModel? user]) async {
    final result = await Get.to<bool>(
      () => UserFormPage(user: user),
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
                hintText: 'Search name, username, or email...',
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
              'User',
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
                context.read<UserCubit>().fetch(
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
        BlocBuilder<UserCubit, UserState>(
          builder: (context, state) {
            if (state is UserInitial) {
              return _buildLoadingSkeleton();
            }

            if (state is UserFailed) {
              return ErrorCustomableWidget(
                payload: state.exception,
                onRefresh: _onRefresh,
              );
            }

            if (state is UserSuccess) {
              if (state.data.isEmpty) {
                return _buildEmptyState(isTrashed: state.onlyTrashed);
              }

              return Column(
                children: [
                  ...List.generate(state.data.length, (index) {
                    final user = state.data[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == state.data.length - 1 ? 0 : 10,
                      ),
                      child: _UserCard(
                        user: user,
                        isTrashed: state.onlyTrashed && showTrashTab,
                        onEdit: () => _openForm(user),
                        onDelete: () {
                          if (user.id == null) return;
                          _confirmAction(
                            title: 'Delete User',
                            message:
                                'Move "${user.name ?? user.email ?? 'this user'}" to trash?',
                            confirmLabel: 'Delete',
                            confirmColor: kRedColor,
                            action: () => context
                                .read<UserCubit>()
                                .deleteUser(user.id!),
                          );
                        },
                        onRestore: () {
                          if (user.id == null) return;
                          _confirmAction(
                            title: 'Restore User',
                            message:
                                'Restore "${user.name ?? user.email ?? 'this user'}" back to active list?',
                            confirmLabel: 'Restore',
                            confirmColor: kSuccessColor,
                            action: () => context
                                .read<UserCubit>()
                                .restoreUser(user.id!),
                          );
                        },
                        onForceDelete: () {
                          if (user.id == null) return;
                          _confirmAction(
                            title: 'Permanent Delete',
                            message:
                                'Permanently delete "${user.name ?? user.email ?? 'this user'}"? This action cannot be undone.',
                            confirmLabel: 'Force Delete',
                            confirmColor: kRedColor,
                            action: () => context
                                .read<UserCubit>()
                                .forceDeleteUser(user.id!),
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
              isTrashed ? Icons.delete_outline : Icons.person_outline,
              size: 20,
              color: kTextMutedColor,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isTrashed
                ? 'Trash is empty'
                : (hasSearch ? 'No matching users' : 'No users yet'),
            style: textStyle.copyWith(
              fontSize: 15,
              fontWeight: bold,
              color: kBlackColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isTrashed
                ? 'Deleted user accounts will appear here while debug mode is active.'
                : (hasSearch
                      ? 'Try adjusting your search keyword.'
                      : 'Create backoffice user accounts to manage access.'),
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
                text: 'Add User',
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

class _UserCard extends StatelessWidget {
  final UserModel user;
  final bool isTrashed;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRestore;
  final VoidCallback onForceDelete;

  const _UserCard({
    required this.user,
    required this.isTrashed,
    required this.onEdit,
    required this.onDelete,
    required this.onRestore,
    required this.onForceDelete,
  });

  String _getInitials(String source) {
    final trimmed = source.trim();
    if (trimmed.isEmpty) return 'U';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final name = (user.name ?? '').trim();
    final username = (user.username ?? '').trim();
    final email = (user.email ?? '').trim();
    final sessionExpiresAt = (user.sessionExpiresAt ?? '').trim();

    final displayName = name.isNotEmpty
        ? name
        : (username.isNotEmpty ? username : 'Unnamed User');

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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: kSurfaceMutedColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: kBorderColor, width: 1),
                ),
                alignment: Alignment.center,
                child: Text(
                  _getInitials(displayName),
                  style: textStyle.copyWith(
                    fontSize: 14,
                    fontWeight: bold,
                    color: kDarkColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: textStyle.copyWith(
                        fontSize: 15,
                        fontWeight: bold,
                        color: kBlackColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (username.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        '@$username',
                        style: textStyle.copyWith(
                          fontSize: 12,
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
            ],
          ),
          if (email.isNotEmpty || sessionExpiresAt.isNotEmpty) ...[
            const SizedBox(height: 10),
            if (email.isNotEmpty)
              _MetaLine(icon: Icons.mail_outline, text: email),
            if (sessionExpiresAt.isNotEmpty) ...[
              const SizedBox(height: 4),
              _MetaLine(
                icon: Icons.schedule_outlined,
                text: 'Session expires: $sessionExpiresAt',
              ),
            ],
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