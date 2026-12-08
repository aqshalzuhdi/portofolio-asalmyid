part of 'page.dart';

class EducationFormPage extends StatefulWidget {
  final EducationModel? education;

  const EducationFormPage({super.key, this.education});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _institutionController;
  late TextEditingController _degreeController;
  late TextEditingController _majorController;
  late TextEditingController _locationController;
  late TextEditingController _startDateController;
  late TextEditingController _endDateController;
  late TextEditingController _gpaController;
  late TextEditingController _descriptionController;

  late FocusNode _institutionFocus;
  late FocusNode _degreeFocus;
  late FocusNode _majorFocus;
  late FocusNode _locationFocus;
  late FocusNode _startDateFocus;
  late FocusNode _endDateFocus;
  late FocusNode _gpaFocus;
  late FocusNode _descriptionFocus;

  bool _isActive = true;
  bool _isSubmitting = false;

  bool get _isEdit => widget.education?.id != null;

  @override
  void initState() {
    super.initState();
    final item = widget.education;
    _institutionController = TextEditingController(
      text: item?.institution ?? '',
    );
    _degreeController = TextEditingController(text: item?.degree ?? '');
    _majorController = TextEditingController(text: item?.major ?? '');
    _locationController = TextEditingController(text: item?.location ?? '');
    _startDateController = TextEditingController(text: item?.startDate ?? '');
    _endDateController = TextEditingController(text: item?.endDate ?? '');
    _gpaController = TextEditingController(
      text: item?.gpa != null ? item!.gpa.toString() : '',
    );
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    _isActive = item?.isActive ?? true;

    _institutionFocus = FocusNode();
    _degreeFocus = FocusNode();
    _majorFocus = FocusNode();
    _locationFocus = FocusNode();
    _startDateFocus = FocusNode();
    _endDateFocus = FocusNode();
    _gpaFocus = FocusNode();
    _descriptionFocus = FocusNode();
  }

  @override
  void dispose() {
    _institutionController.dispose();
    _degreeController.dispose();
    _majorController.dispose();
    _locationController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _gpaController.dispose();
    _descriptionController.dispose();

    _institutionFocus.dispose();
    _degreeFocus.dispose();
    _majorFocus.dispose();
    _locationFocus.dispose();
    _startDateFocus.dispose();
    _endDateFocus.dispose();
    _gpaFocus.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final rawGpa = _gpaController.text.trim();
    final parsedGpa = rawGpa.isNotEmpty ? double.tryParse(rawGpa) : null;

    final payload = EducationModel(
      id: widget.education?.id,
      institution: _institutionController.text.trim(),
      degree: _degreeController.text.trim(),
      major: _majorController.text.trim(),
      location: _locationController.text.trim(),
      startDate: _startDateController.text.trim(),
      endDate: _endDateController.text.trim(),
      gpa: parsedGpa,
      description: _descriptionController.text.trim(),
      isActive: _isActive,
    );

    final cubit = context.read<EducationCubit>();
    final result = _isEdit
        ? await cubit.updateEducation(widget.education!.id!, payload)
        : await cubit.createEducation(payload);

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
                  (_isEdit ? 'Education updated.' : 'Education created.'),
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
              result.message ?? 'Failed to save education.',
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
          _isEdit ? 'Edit Education' : 'New Education',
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
                      _buildFieldLabel('Institution', requiredField: true),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _institutionController,
                        focusNode: _institutionFocus,
                        nextFocus: _degreeFocus,
                        hintText:
                            'e.g. Politeknik Elektronika Negeri Surabaya',
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Institution is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Degree', requiredField: true),
                                const SizedBox(height: 6),
                                _buildTextFormField(
                                  controller: _degreeController,
                                  focusNode: _degreeFocus,
                                  nextFocus: _majorFocus,
                                  hintText: 'e.g. D4 / S1',
                                  validator: (val) {
                                    if (val == null || val.trim().isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Major', requiredField: true),
                                const SizedBox(height: 6),
                                _buildTextFormField(
                                  controller: _majorController,
                                  focusNode: _majorFocus,
                                  nextFocus: _locationFocus,
                                  hintText: 'e.g. Teknik Elektronika',
                                  validator: (val) {
                                    if (val == null || val.trim().isEmpty) {
                                      return 'Major is required';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Location'),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _locationController,
                        focusNode: _locationFocus,
                        nextFocus: _startDateFocus,
                        hintText: 'e.g. Surabaya',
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
                                  nextFocus: _endDateFocus,
                                  hintText: 'e.g. 2020',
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
                                  nextFocus: _gpaFocus,
                                  hintText: 'e.g. 2024',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('GPA'),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _gpaController,
                        focusNode: _gpaFocus,
                        nextFocus: _descriptionFocus,
                        hintText: 'e.g. 3.47',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (val) {
                          final trimmed = val?.trim() ?? '';
                          if (trimmed.isNotEmpty &&
                              double.tryParse(trimmed) == null) {
                            return 'Enter a valid numeric GPA';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Description'),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _descriptionController,
                        focusNode: _descriptionFocus,
                        hintText: 'Thesis, honors, or relevant coursework...',
                        maxLines: 3,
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
                                    'Display this education entry on public portfolio',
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
                  text: _isEdit ? 'Save Changes' : 'Create Education',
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
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      maxLines: maxLines,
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
        color: kBlackColor,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: textStyle.copyWith(fontSize: 13, color: kTextMutedColor),
        filled: true,
        fillColor: kWhiteColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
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