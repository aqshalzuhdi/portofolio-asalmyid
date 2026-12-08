part of 'page.dart';

String _generateJobIdentity() {
  const chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  final random = Random.secure();
  return List.generate(
    4,
    (_) => chars[random.nextInt(chars.length)],
  ).join();
}

class JobApplicationFormPage extends StatefulWidget {
  final JobApplicationModel? jobApplication;

  const JobApplicationFormPage({super.key, this.jobApplication});

  @override
  State<JobApplicationFormPage> createState() => _JobApplicationFormPageState();
}

class _JobApplicationFormPageState extends State<JobApplicationFormPage> {
  static const List<String> _jobTypeOptions = [
    'Full-time',
    'Contract',
    'Internship',
    'Part-time',
    'Freelance',
  ];

  static const List<String> _sourceOptions = [
    'LinkedIn',
    'Jobstreet',
    'Glints',
    'Kalibrr',
    'Instagram',
    'Company Website',
    'Referral',
  ];

  static const List<String> _applyInOptions = [
    'Email',
    'LinkedIn',
    'Jobstreet',
    'Glints',
    'Kalibrr',
    'Job Portal',
    'Web Career',
    'Website',
    'Google Form',
    'WhatsApp',
  ];

  final _formKey = GlobalKey<FormState>();

  late TextEditingController _positionController;
  late TextEditingController _jobTypeController;
  late TextEditingController _locationController;
  late TextEditingController _sourceController;
  late TextEditingController _applyInController;
  late TextEditingController _appliedAtController;
  late TextEditingController _salaryController;
  late TextEditingController _cvUrlController;
  late TextEditingController _notesController;

  late FocusNode _positionFocus;
  late FocusNode _jobTypeFocus;
  late FocusNode _locationFocus;
  late FocusNode _sourceFocus;
  late FocusNode _applyInFocus;
  late FocusNode _salaryFocus;
  late FocusNode _cvUrlFocus;
  late FocusNode _notesFocus;

  List<CompanyModel> _companies = [];
  CompanyModel? _selectedCompany;
  int? _selectedCompanyId;
  int _selectedStatus = 1;
  String _jobIdentity = '';
  bool _isLoadingCompanies = false;
  bool _isSubmitting = false;

  bool get _isEdit => widget.jobApplication?.id != null;

  @override
  void initState() {
    super.initState();
    final item = widget.jobApplication;
    _selectedCompany = item?.company;
    _selectedCompanyId = item?.companyId ?? item?.company?.id;
    _selectedStatus = item?.status ?? item?.latestStatus ?? 1;

    final existingIdentity = (item?.jobIdentity ?? '').trim();
    _jobIdentity = existingIdentity.isNotEmpty
        ? existingIdentity
        : _generateJobIdentity();

    final initialAppliedAt = _isEdit
        ? Utils.normalizeApiDateTime(item?.appliedAt)
        : Utils.formatInputDateTime(DateTime.now());

    _positionController = TextEditingController(text: item?.position ?? '');
    _jobTypeController = TextEditingController(
      text: item?.jobType ?? 'Full-time',
    );
    _locationController = TextEditingController(text: item?.location ?? '');
    _sourceController = TextEditingController(text: item?.source ?? '');
    _applyInController = TextEditingController(text: item?.applyIn ?? '');
    _appliedAtController = TextEditingController(text: initialAppliedAt);
    _salaryController = TextEditingController(
      text: (item?.salary != null && item!.salary! > 0)
          ? item.salary.toString()
          : '',
    );
    _cvUrlController = TextEditingController(text: item?.cvUrl ?? '');
    _notesController = TextEditingController(text: item?.notes ?? '');

    _positionFocus = FocusNode();
    _jobTypeFocus = FocusNode();
    _locationFocus = FocusNode();
    _sourceFocus = FocusNode();
    _applyInFocus = FocusNode();
    _salaryFocus = FocusNode();
    _cvUrlFocus = FocusNode();
    _notesFocus = FocusNode();

    _loadCompanies();
  }

  @override
  void dispose() {
    _positionController.dispose();
    _jobTypeController.dispose();
    _locationController.dispose();
    _sourceController.dispose();
    _applyInController.dispose();
    _appliedAtController.dispose();
    _salaryController.dispose();
    _cvUrlController.dispose();
    _notesController.dispose();

    _positionFocus.dispose();
    _jobTypeFocus.dispose();
    _locationFocus.dispose();
    _sourceFocus.dispose();
    _applyInFocus.dispose();
    _salaryFocus.dispose();
    _cvUrlFocus.dispose();
    _notesFocus.dispose();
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

  Future<void> _pickAppliedAt() async {
    FocusScope.of(context).unfocus();
    final initial =
        Utils.parseDateTimeSafe(_appliedAtController.text) ?? DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: kDarkColor,
              onPrimary: kWhiteColor,
              surface: kWhiteColor,
              onSurface: kBlackColor,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: kWhiteColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: kBorderColor, width: 1),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: kDarkColor,
                onPrimary: kWhiteColor,
                surface: kWhiteColor,
                onSurface: kBlackColor,
              ),
              dialogTheme: DialogThemeData(
                backgroundColor: kWhiteColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: kBorderColor, width: 1),
                ),
              ),
            ),
            child: child!,
          ),
        );
      },
    );

    if (!mounted) return;
    final resolvedTime = pickedTime ?? TimeOfDay.fromDateTime(initial);
    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      resolvedTime.hour,
      resolvedTime.minute,
    );

    setState(() {
      _appliedAtController.text = Utils.formatInputDateTime(combined);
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
                              'No Company / Direct',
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

    final parsedSalary =
        Utils.toIntSafe(
          _salaryController.text.replaceAll(RegExp(r'[^0-9]'), ''),
        ) ??
        0;

    final resolvedIdentity = _jobIdentity.trim().isNotEmpty
        ? _jobIdentity.trim()
        : _generateJobIdentity();

    final payload = JobApplicationModel(
      id: widget.jobApplication?.id,
      jobIdentity: resolvedIdentity,
      companyId: _selectedCompanyId,
      company: _selectedCompany,
      position: _positionController.text.trim(),
      jobType: _jobTypeController.text.trim(),
      location: _locationController.text.trim(),
      source: _sourceController.text.trim(),
      applyIn: _applyInController.text.trim(),
      appliedAt: _appliedAtController.text.trim(),
      status: _selectedStatus,
      salary: parsedSalary,
      cvUrl: _cvUrlController.text.trim(),
      notes: _notesController.text.trim(),
    );

    final cubit = context.read<JobApplicationCubit>();
    final result = _isEdit
        ? await cubit.updateJobApplication(widget.jobApplication!.id!, payload)
        : await cubit.createJobApplication(payload);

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
                  (_isEdit
                      ? 'Job application updated.'
                      : 'Job application created.'),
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
              result.message ?? 'Failed to save job application.',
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
    final selectedJobType = _jobTypeController.text.trim();
    final selectedSource = _sourceController.text.trim();
    final selectedApplyIn = _applyInController.text.trim();
    final existingIdentity = (widget.jobApplication?.jobIdentity ?? '').trim();

    final companyDisplayName =
        _selectedCompany?.name ??
        (_selectedCompanyId != null
            ? 'Company #$_selectedCompanyId'
            : 'Select company');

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
          _isEdit ? 'Edit Job Application' : 'New Job Application',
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
                      if (_isEdit && existingIdentity.isNotEmpty) ...[
                        Container(
                          width: double.infinity,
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Job Identity',
                                style: textStyle.copyWith(
                                  fontSize: 12,
                                  fontWeight: semiBold,
                                  color: kTextMutedColor,
                                ),
                              ),
                              Text(
                                '#$existingIdentity',
                                style: textStyle.copyWith(
                                  fontSize: 12,
                                  fontWeight: bold,
                                  color: kBlackColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      _buildFieldLabel('Company', requiredField: true),
                      const SizedBox(height: 6),
                      FormField<int>(
                        validator: (_) {
                          if (_selectedCompanyId == null) {
                            return 'Company is required';
                          }
                          return null;
                        },
                        builder: (fieldState) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () async {
                                  await _openCompanyPicker();
                                  fieldState.didChange(_selectedCompanyId);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: kWhiteColor,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: fieldState.hasError
                                          ? kRedColor
                                          : kBorderColor,
                                      width: 1,
                                    ),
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
                              if (fieldState.hasError) ...[
                                const SizedBox(height: 6),
                                Padding(
                                  padding: const EdgeInsets.only(left: 12),
                                  child: Text(
                                    fieldState.errorText!,
                                    style: textStyle.copyWith(
                                      fontSize: 11,
                                      color: kRedColor,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Position', requiredField: true),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _positionController,
                        focusNode: _positionFocus,
                        nextFocus: _jobTypeFocus,
                        hintText: 'e.g. Backend Software Engineer',
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Position is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Job Type', requiredField: true),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _jobTypeController,
                        focusNode: _jobTypeFocus,
                        nextFocus: _locationFocus,
                        hintText: 'e.g. Full-time',
                        onChanged: (_) => setState(() {}),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Job type is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      _buildQuickChipList(
                        options: _jobTypeOptions,
                        selectedValue: selectedJobType,
                        onSelect: (option) {
                          setState(() {
                            _jobTypeController.text = option;
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Location', requiredField: true),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _locationController,
                        focusNode: _locationFocus,
                        nextFocus: _sourceFocus,
                        hintText: 'e.g. Surabaya, East Java',
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Location is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Source', requiredField: true),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _sourceController,
                        focusNode: _sourceFocus,
                        nextFocus: _applyInFocus,
                        hintText: 'e.g. LinkedIn',
                        onChanged: (_) => setState(() {}),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Source is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      _buildQuickChipList(
                        options: _sourceOptions,
                        selectedValue: selectedSource,
                        onSelect: (option) {
                          setState(() {
                            _sourceController.text = option;
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Submission Channel', requiredField: true),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _applyInController,
                        focusNode: _applyInFocus,
                        nextFocus: _salaryFocus,
                        hintText: 'e.g. Email',
                        onChanged: (_) => setState(() {}),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Submission channel is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      _buildQuickChipList(
                        options: _applyInOptions,
                        selectedValue: selectedApplyIn,
                        onSelect: (option) {
                          setState(() {
                            _applyInController.text = option;
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Applied At', requiredField: true),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _appliedAtController,
                        readOnly: true,
                        onTap: _pickAppliedAt,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Applied date and time is required';
                          }
                          if (Utils.parseDateTimeSafe(val) == null) {
                            return 'Invalid format (dd/MM/yyyy HH:mm)';
                          }
                          return null;
                        },
                        style: textStyle.copyWith(
                          fontSize: 13,
                          fontWeight: medium,
                          color: kBlackColor,
                        ),
                        decoration: InputDecoration(
                          hintText: 'dd/MM/yyyy HH:mm',
                          hintStyle: textStyle.copyWith(
                            fontSize: 13,
                            color: kTextMutedColor,
                          ),
                          prefixIcon: Icon(
                            Icons.calendar_today_outlined,
                            size: 17,
                            color: kDarkColor,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              Icons.access_time_outlined,
                              size: 18,
                              color: kTextMutedColor,
                            ),
                            onPressed: _pickAppliedAt,
                          ),
                          filled: true,
                          fillColor: kWhiteColor,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: kBorderColor,
                              width: 1,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: kDarkColor,
                              width: 1.2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: kRedColor,
                              width: 1,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: kRedColor,
                              width: 1.2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Application Status'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: JobApplicationStatus.values.map((st) {
                          final config = JobStatusHelper.getConfig(st);
                          final isSelected = st.code == _selectedStatus;
                          return InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () {
                              setState(() {
                                _selectedStatus = st.code;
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
                                config.label,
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
                      _buildFieldLabel('Expected / Offered Salary (IDR)'),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _salaryController,
                        focusNode: _salaryFocus,
                        nextFocus: _cvUrlFocus,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        hintText: 'e.g. 6000000',
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Notes'),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _notesController,
                        focusNode: _notesFocus,
                        hintText: 'Recruiter contact, salary notes, or follow-up details...',
                        maxLines: 4,
                        textInputAction: TextInputAction.done,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ButtonWidget(
                  text: _isEdit ? 'Save Changes' : 'Create Application',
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

  Widget _buildQuickChipList({
    required List<String> options,
    required String selectedValue,
    required ValueChanged<String> onSelect,
  }) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: options.map((option) {
        final isSelected =
            selectedValue.toLowerCase() == option.toLowerCase();
        return InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => onSelect(option),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: isSelected ? kDarkColor : kSurfaceMutedColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isSelected ? kDarkColor : kBorderColor,
                width: 1,
              ),
            ),
            child: Text(
              option,
              style: textStyle.copyWith(
                fontSize: 11,
                fontWeight: semiBold,
                color: isSelected ? kWhiteColor : kBlackColor,
              ),
            ),
          ),
        );
      }).toList(),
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
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    bool enabled = true,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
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