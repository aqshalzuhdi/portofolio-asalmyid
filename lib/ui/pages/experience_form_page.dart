part of 'page.dart';

class ExperienceFormPage extends StatefulWidget {
  final ExperienceModel? experience;

  const ExperienceFormPage({super.key, this.experience});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  static const List<String> _employmentTypeOptions = [
    'Full-time',
    'Contract',
    'Internship',
    'Part-time',
    'Freelance',
  ];

  final _formKey = GlobalKey<FormState>();

  late TextEditingController _positionController;
  late TextEditingController _employmentTypeController;
  late TextEditingController _locationController;
  late TextEditingController _startDateController;
  late TextEditingController _endDateController;
  late TextEditingController _descriptionController;

  late FocusNode _positionFocus;
  late FocusNode _employmentTypeFocus;
  late FocusNode _locationFocus;
  late FocusNode _startDateFocus;
  late FocusNode _endDateFocus;
  late FocusNode _descriptionFocus;

  List<CompanyModel> _companies = [];
  CompanyModel? _selectedCompany;
  int? _selectedCompanyId;
  bool _isLoadingCompanies = false;
  bool _isCurrent = false;
  bool _isActive = true;
  bool _isSubmitting = false;

  bool get _isEdit => widget.experience?.id != null;

  @override
  void initState() {
    super.initState();
    final item = widget.experience;
    _selectedCompany = item?.company;
    _selectedCompanyId = item?.companyId ?? item?.company?.id;

    _positionController = TextEditingController(text: item?.position ?? '');
    _employmentTypeController = TextEditingController(
      text: item?.employmentType ?? '',
    );
    _locationController = TextEditingController(text: item?.location ?? '');
    _startDateController = TextEditingController(text: item?.startDate ?? '');
    _endDateController = TextEditingController(text: item?.endDate ?? '');
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    _isCurrent = item?.isCurrent ?? false;
    _isActive = item?.isActive ?? true;

    _positionFocus = FocusNode();
    _employmentTypeFocus = FocusNode();
    _locationFocus = FocusNode();
    _startDateFocus = FocusNode();
    _endDateFocus = FocusNode();
    _descriptionFocus = FocusNode();

    _loadCompanies();
  }

  @override
  void dispose() {
    _positionController.dispose();
    _employmentTypeController.dispose();
    _locationController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _descriptionController.dispose();

    _positionFocus.dispose();
    _employmentTypeFocus.dispose();
    _locationFocus.dispose();
    _startDateFocus.dispose();
    _endDateFocus.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  Future<void> _loadCompanies() async {
    setState(() => _isLoadingCompanies = true);
    final res = await CompanyService().list(
      page: '1',
      perPage: '100',
      onlyTrashed: false,
    );
    if (!mounted) return;
    setState(() {
      _isLoadingCompanies = false;
      if (res.status == true && res.data != null) {
        _companies = res.data!;
        if (_selectedCompanyId != null && _selectedCompany == null) {
          for (final item in _companies) {
            if (item.id == _selectedCompanyId) {
              _selectedCompany = item;
              break;
            }
          }
        }
      }
    });
  }

  Future<void> _openCompanyPicker() async {
    String filterQuery = '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kWhiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = _companies.where((c) {
              if (filterQuery.trim().isEmpty) return true;
              final q = filterQuery.trim().toLowerCase();
              final nameMatch = (c.name ?? '').toLowerCase().contains(q);
              final indMatch = (c.industry ?? '').toLowerCase().contains(q);
              return nameMatch || indMatch;
            }).toList();

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Select Company',
                            style: textStyle.copyWith(
                              fontSize: 15,
                              fontWeight: bold,
                              color: kBlackColor,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, size: 20, color: kBlackColor),
                          onPressed: () => Navigator.pop(sheetContext),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      onChanged: (val) =>
                          setModalState(() => filterQuery = val),
                      style: textStyle.copyWith(
                        fontSize: 13,
                        fontWeight: medium,
                        color: kBlackColor,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search company...',
                        hintStyle: textStyle.copyWith(
                          fontSize: 13,
                          color: kTextMutedColor,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          size: 18,
                          color: kTextMutedColor,
                        ),
                        filled: true,
                        fillColor: kSurfaceMutedColor,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: kBorderColor, width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: kDarkColor, width: 1.2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.45,
                      ),
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            leading: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: kSurfaceMutedColor,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: kBorderColor,
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                Icons.block_outlined,
                                size: 16,
                                color: kTextMutedColor,
                              ),
                            ),
                            title: Text(
                              'No Company / Independent',
                              style: textStyle.copyWith(
                                fontSize: 13,
                                fontWeight: semiBold,
                                color: kBlackColor,
                              ),
                            ),
                            trailing: _selectedCompanyId == null
                                ? Icon(
                                    Icons.check,
                                    size: 18,
                                    color: kDarkColor,
                                  )
                                : null,
                            onTap: () {
                              setState(() {
                                _selectedCompany = null;
                                _selectedCompanyId = null;
                              });
                              Navigator.pop(sheetContext);
                            },
                          ),
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: kSurfaceMutedColor,
                          ),
                          if (filtered.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: Text(
                                  'No companies found',
                                  style: textStyle.copyWith(
                                    fontSize: 12,
                                    color: kTextMutedColor,
                                  ),
                                ),
                              ),
                            )
                          else
                            ...filtered.map((company) {
                              final isSelected =
                                  company.id != null &&
                                  company.id == _selectedCompanyId;
                              final logo = (company.logo ?? '').trim();
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                leading: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: kSurfaceMutedColor,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: kBorderColor,
                                      width: 1,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: logo.isNotEmpty
                                      ? Image.network(
                                          logo,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Icon(
                                            Icons.business_outlined,
                                            size: 16,
                                            color: kTextMutedColor,
                                          ),
                                        )
                                      : Icon(
                                          Icons.business_outlined,
                                          size: 16,
                                          color: kTextMutedColor,
                                        ),
                                ),
                                title: Text(
                                  company.name ?? 'Unnamed Company',
                                  style: textStyle.copyWith(
                                    fontSize: 13,
                                    fontWeight: semiBold,
                                    color: kBlackColor,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: (company.industry ?? '').isNotEmpty
                                    ? Text(
                                        company.industry!,
                                        style: textStyle.copyWith(
                                          fontSize: 11,
                                          color: kTextMutedColor,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      )
                                    : null,
                                trailing: isSelected
                                    ? Icon(
                                        Icons.check,
                                        size: 18,
                                        color: kDarkColor,
                                      )
                                    : null,
                                onTap: () {
                                  setState(() {
                                    _selectedCompany = company;
                                    _selectedCompanyId = company.id;
                                    if (_locationController.text
                                            .trim()
                                            .isEmpty &&
                                        (company.address ?? '')
                                            .trim()
                                            .isNotEmpty) {
                                      _locationController.text =
                                          company.address!.trim();
                                    }
                                  });
                                  Navigator.pop(sheetContext);
                                },
                              );
                            }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          Navigator.pop(sheetContext);
                          final created = await Get.to<bool>(
                            () => const CompanyFormPage(),
                          );
                          if (created == true && mounted) {
                            await _loadCompanies();
                          }
                        },
                        icon: Icon(Icons.add, size: 16, color: kBlackColor),
                        label: Text(
                          'Add New Company',
                          style: textStyle.copyWith(
                            fontSize: 12,
                            fontWeight: semiBold,
                            color: kBlackColor,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: kBorderColor, width: 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final payload = ExperienceModel(
      id: widget.experience?.id,
      companyId: _selectedCompanyId,
      company: _selectedCompany,
      position: _positionController.text.trim(),
      employmentType: _employmentTypeController.text.trim(),
      location: _locationController.text.trim(),
      startDate: _startDateController.text.trim(),
      endDate: _isCurrent ? '' : _endDateController.text.trim(),
      isCurrent: _isCurrent,
      description: _descriptionController.text.trim(),
      isActive: _isActive,
    );

    final cubit = context.read<ExperienceCubit>();
    final result = _isEdit
        ? await cubit.updateExperience(widget.experience!.id!, payload)
        : await cubit.createExperience(payload);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.status == true) {
      Get.back(result: true);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              result.message ??
                  (_isEdit ? 'Experience updated.' : 'Experience created.'),
              style: textStyle.copyWith(
                fontSize: 12,
                fontWeight: medium,
                color: kWhiteColor,
              ),
            ),
            backgroundColor: kDarkColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              result.message ?? 'Failed to save experience.',
              style: textStyle.copyWith(
                fontSize: 12,
                fontWeight: medium,
                color: kWhiteColor,
              ),
            ),
            backgroundColor: kRedColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedType = _employmentTypeController.text.trim();
    final companyDisplayName = _selectedCompany?.name ??
        (_selectedCompanyId != null
            ? (Config.isDebug ? 'Company #$_selectedCompanyId' : 'Selected Company')
            : 'Select company (optional)');

    return Scaffold(
      backgroundColor: kBgSurfaceColor,
      appBar: AppBar(
        backgroundColor: kWhiteColor,
        surfaceTintColor: kTransparentColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: kBlackColor, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Text(
          _isEdit ? 'Edit Experience' : 'New Experience',
          style: textStyle.copyWith(
            fontSize: 16,
            fontWeight: bold,
            color: kBlackColor,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: kBorderColor),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kWhiteColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: kBorderColor, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Company'),
                      const SizedBox(height: 6),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: _openCompanyPicker,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: kWhiteColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: kBorderColor, width: 1),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.business_outlined,
                                size: 18,
                                color: _selectedCompanyId != null
                                    ? kBlackColor
                                    : kTextMutedColor,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _isLoadingCompanies
                                      ? 'Loading companies...'
                                      : companyDisplayName,
                                  style: textStyle.copyWith(
                                    fontSize: 13,
                                    fontWeight: medium,
                                    color: _selectedCompanyId != null
                                        ? kBlackColor
                                        : kTextMutedColor,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Icon(
                                Icons.keyboard_arrow_down,
                                size: 18,
                                color: kTextMutedColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Position', requiredField: true),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _positionController,
                        focusNode: _positionFocus,
                        nextFocus: _employmentTypeFocus,
                        hintText: 'e.g. Application Development Staff',
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Position is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Employment Type'),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _employmentTypeController,
                        focusNode: _employmentTypeFocus,
                        nextFocus: _locationFocus,
                        hintText: 'e.g. Full-time',
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _employmentTypeOptions.map((option) {
                          final isSelected =
                              selectedType.toLowerCase() ==
                              option.toLowerCase();
                          return InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () {
                              setState(() {
                                _employmentTypeController.text = option;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? kDarkColor
                                    : kSurfaceMutedColor,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: isSelected
                                      ? kDarkColor
                                      : kBorderColor,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                option,
                                style: textStyle.copyWith(
                                  fontSize: 11,
                                  fontWeight: semiBold,
                                  color: isSelected
                                      ? kWhiteColor
                                      : kBlackColor,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Location'),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _locationController,
                        focusNode: _locationFocus,
                        nextFocus: _startDateFocus,
                        hintText: 'e.g. East Java, Indonesia',
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel(
                                  'Start Date',
                                  requiredField: true,
                                ),
                                const SizedBox(height: 6),
                                _buildTextFormField(
                                  controller: _startDateController,
                                  focusNode: _startDateFocus,
                                  nextFocus:
                                      _isCurrent ? _descriptionFocus : _endDateFocus,
                                  hintText: 'e.g. Jul 2024',
                                  validator: (val) {
                                    if (val == null || val.trim().isEmpty) {
                                      return 'Start date is required';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('End Date'),
                                const SizedBox(height: 6),
                                _buildTextFormField(
                                  controller: _endDateController,
                                  focusNode: _endDateFocus,
                                  nextFocus: _descriptionFocus,
                                  hintText: _isCurrent ? 'Present' : 'e.g. Jul 2026',
                                  enabled: !_isCurrent,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: kSurfaceMutedColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: kBorderColor, width: 1),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Currently Working Here',
                                    style: textStyle.copyWith(
                                      fontSize: 13,
                                      fontWeight: semiBold,
                                      color: kBlackColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Set end period as Present',
                                    style: textStyle.copyWith(
                                      fontSize: 11,
                                      color: kTextMutedColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: _isCurrent,
                              activeColor: kWhiteColor,
                              activeTrackColor: kDarkColor,
                              inactiveThumbColor: kWhiteColor,
                              inactiveTrackColor: kBorderColor,
                              onChanged: (val) {
                                setState(() {
                                  _isCurrent = val;
                                  if (val) {
                                    _endDateController.clear();
                                  }
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Description'),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _descriptionController,
                        focusNode: _descriptionFocus,
                        hintText: 'Key responsibilities, systems built, and achievements...',
                        maxLines: 4,
                        textInputAction: TextInputAction.done,
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: kSurfaceMutedColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: kBorderColor, width: 1),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Active Status',
                                    style: textStyle.copyWith(
                                      fontSize: 13,
                                      fontWeight: semiBold,
                                      color: kBlackColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Display this experience entry on public portfolio',
                                    style: textStyle.copyWith(
                                      fontSize: 11,
                                      color: kTextMutedColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: _isActive,
                              activeColor: kWhiteColor,
                              activeTrackColor: kDarkColor,
                              inactiveThumbColor: kWhiteColor,
                              inactiveTrackColor: kBorderColor,
                              onChanged: (val) =>
                                  setState(() => _isActive = val),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ButtonWidget(
                  text: _isEdit ? 'Save Changes' : 'Create Experience',
                  loadingText: _isEdit ? 'Saving...' : 'Creating...',
                  isLoading: _isSubmitting,
                  color: kDarkColor,
                  borderRadius: 8,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label, {bool requiredField = false}) {
    return Row(
      children: [
        Text(
          label,
          style: textStyle.copyWith(
            fontSize: 12,
            fontWeight: semiBold,
            color: kBlackColor,
          ),
        ),
        if (requiredField)
          Text(
            ' *',
            style: textStyle.copyWith(
              fontSize: 12,
              fontWeight: bold,
              color: kRedColor,
            ),
          ),
      ],
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required FocusNode focusNode,
    FocusNode? nextFocus,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction? textInputAction,
    int maxLines = 1,
    bool enabled = true,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      maxLines: maxLines,
      enabled: enabled,
      onChanged: onChanged,
      validator: validator,
      textInputAction:
          textInputAction ??
          (nextFocus != null ? TextInputAction.next : TextInputAction.done),
      onFieldSubmitted: (_) {
        if (nextFocus != null) {
          FocusScope.of(context).requestFocus(nextFocus);
        }
      },
      style: textStyle.copyWith(
        fontSize: 13,
        fontWeight: medium,
        color: enabled ? kBlackColor : kTextMutedColor,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: textStyle.copyWith(fontSize: 13, color: kTextMutedColor),
        filled: true,
        fillColor: enabled ? kWhiteColor : kSurfaceMutedColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: kBorderColor, width: 1),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: kBorderColor, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: kDarkColor, width: 1.2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: kRedColor, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: kRedColor, width: 1.2),
        ),
      ),
    );
  }
}