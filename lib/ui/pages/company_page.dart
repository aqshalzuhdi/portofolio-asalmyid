part of 'page.dart';

class CompanyPage extends StatefulWidget {
  const CompanyPage({super.key});

  @override
  State<CompanyPage> createState() => _CompanyPageState();
}

class _CompanyPageState extends State<CompanyPage> {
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
    context.read<CompanyCubit>().fetch(search: '', onlyTrashed: false);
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
      context.read<CompanyCubit>().fetchNextPage();
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<CompanyCubit>().fetch(
        search: value,
        onlyTrashed: Config.isDebug ? _onlyTrashed : false,
      );
    });
  }

  void _onSwitchTab(bool trashed) {
    if (!Config.isDebug || _onlyTrashed == trashed) return;
    setState(() => _onlyTrashed = trashed);
    context.read<CompanyCubit>().fetch(
      search: _searchController.text,
      onlyTrashed: trashed,
    );
  }

  Future<void> _onRefresh() async {
    await context.read<CompanyCubit>().fetch(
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
      res.message ?? (res.status == true ? 'Action completed.' : 'Action failed.'),
      isError: res.status != true,
    );
  }

  Future<void> _openForm([CompanyModel? company]) async {
    final result = await Get.to<bool>(() => CompanyFormPage(company: company));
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
                hintText: 'Search company name or industry...',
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
              'Company',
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
                context.read<CompanyCubit>().fetch(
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
        BlocBuilder<CompanyCubit, CompanyState>(
          builder: (context, state) {
            if (state is CompanyInitial) {
              return _buildLoadingSkeleton();
            }

            if (state is CompanyFailed) {
              return ErrorCustomableWidget(
                payload: state.exception,
                onRefresh: _onRefresh,
              );
            }

            if (state is CompanySuccess) {
              if (state.data.isEmpty) {
                return _buildEmptyState(isTrashed: state.onlyTrashed);
              }

              return Column(
                children: [
                  ...List.generate(state.data.length, (index) {
                    final company = state.data[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == state.data.length - 1 ? 0 : 10,
                      ),
                      child: _CompanyCard(
                        company: company,
                        isTrashed: state.onlyTrashed && showTrashTab,
                        onEdit: () => _openForm(company),
                        onDelete: () {
                          if (company.id == null) return;
                          _confirmAction(
                            title: 'Delete Company',
                            message:
                                'Move "${company.name ?? 'this company'}" to trash?',
                            confirmLabel: 'Delete',
                            confirmColor: kRedColor,
                            action: () => context
                                .read<CompanyCubit>()
                                .deleteCompany(company.id!),
                          );
                        },
                        onRestore: () {
                          if (company.id == null) return;
                          _confirmAction(
                            title: 'Restore Company',
                            message:
                                'Restore "${company.name ?? 'this company'}" back to active list?',
                            confirmLabel: 'Restore',
                            confirmColor: kSuccessColor,
                            action: () => context
                                .read<CompanyCubit>()
                                .restoreCompany(company.id!),
                          );
                        },
                        onForceDelete: () {
                          if (company.id == null) return;
                          _confirmAction(
                            title: 'Permanent Delete',
                            message:
                                'Permanently delete "${company.name ?? 'this company'}"? This action cannot be undone.',
                            confirmLabel: 'Force Delete',
                            confirmColor: kRedColor,
                            action: () => context
                                .read<CompanyCubit>()
                                .forceDeleteCompany(company.id!),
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
              isTrashed ? Icons.delete_outline : Icons.business_outlined,
              size: 20,
              color: kTextMutedColor,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isTrashed
                ? 'Trash is empty'
                : (hasSearch ? 'No matching companies' : 'No companies yet'),
            style: textStyle.copyWith(
              fontSize: 15,
              fontWeight: bold,
              color: kBlackColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isTrashed
                ? 'Deleted companies will appear here while debug mode is active.'
                : (hasSearch
                      ? 'Try adjusting your search keyword.'
                      : 'Add your first company record to link with work experiences and applications.'),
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
                text: 'Add Company',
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

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isDestructive;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.selected,
    this.isDestructive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeTextColor = isDestructive ? kRedColor : kBlackColor;
    return Material(
      color: selected ? kWhiteColor : kTransparentColor,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Container(
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: selected
                ? Border.all(color: kBorderColor, width: 1)
                : null,
          ),
          child: Text(
            label,
            style: textStyle.copyWith(
              fontSize: 12,
              fontWeight: selected ? bold : semiBold,
              color: selected ? activeTextColor : kTextMutedColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _CompanyCard extends StatelessWidget {
  final CompanyModel company;
  final bool isTrashed;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRestore;
  final VoidCallback onForceDelete;

  const _CompanyCard({
    required this.company,
    required this.isTrashed,
    required this.onEdit,
    required this.onDelete,
    required this.onRestore,
    required this.onForceDelete,
  });

  @override
  Widget build(BuildContext context) {
    final logoUrl = (company.logo ?? '').trim();
    final industry = (company.industry ?? '').trim();
    final address = (company.address ?? '').trim();
    final email = (company.email ?? '').trim();
    final website = (company.website ?? '').trim();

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
                child: logoUrl.isNotEmpty
                    ? Image.network(
                        logoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildFallbackAvatar(),
                      )
                    : _buildFallbackAvatar(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      company.name ?? 'Unnamed Company',
                      style: textStyle.copyWith(
                        fontSize: 15,
                        fontWeight: bold,
                        color: kBlackColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (industry.isNotEmpty) ...[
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
                          industry,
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
            ],
          ),
          if (address.isNotEmpty || email.isNotEmpty || website.isNotEmpty) ...[
            const SizedBox(height: 10),
            if (address.isNotEmpty)
              _MetaLine(icon: Icons.location_on_outlined, text: address),
            if (email.isNotEmpty) ...[
              const SizedBox(height: 4),
              _MetaLine(icon: Icons.mail_outline, text: email),
            ],
            if (website.isNotEmpty) ...[
              const SizedBox(height: 4),
              _MetaLine(icon: Icons.language_outlined, text: website),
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

  Widget _buildFallbackAvatar() {
    return Center(
      child: Icon(Icons.business_outlined, size: 20, color: kTextMutedColor),
    );
  }
}

class _MetaLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: kTextMutedColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: textStyle.copyWith(
              fontSize: 12,
              color: kGreyColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _CardActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color textColor;
  final Color borderColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _CardActionButton({
    required this.label,
    required this.icon,
    required this.textColor,
    required this.borderColor,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Container(
          height: 34,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: textColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: textStyle.copyWith(
                  fontSize: 12,
                  fontWeight: semiBold,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}