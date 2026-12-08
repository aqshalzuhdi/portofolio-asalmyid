part of 'page.dart';

class CompanyFormPage extends StatefulWidget {
  final CompanyModel? company;

  const CompanyFormPage({super.key, this.company});

  @override
  State<CompanyFormPage> createState() => _CompanyFormPageState();
}

class _CompanyFormPageState extends State<CompanyFormPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _industryController;
  late TextEditingController _logoController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _websiteController;
  late TextEditingController _addressController;
  late TextEditingController _descriptionController;

  late FocusNode _nameFocus;
  late FocusNode _industryFocus;
  late FocusNode _logoFocus;
  late FocusNode _emailFocus;
  late FocusNode _phoneFocus;
  late FocusNode _websiteFocus;
  late FocusNode _addressFocus;
  late FocusNode _descriptionFocus;

  bool _isSubmitting = false;

  bool get _isEdit => widget.company?.id != null;

  @override
  void initState() {
    super.initState();
    final item = widget.company;
    _nameController = TextEditingController(text: item?.name ?? '');
    _industryController = TextEditingController(text: item?.industry ?? '');
    _logoController = TextEditingController(text: item?.logo ?? '');
    _emailController = TextEditingController(text: item?.email ?? '');
    _phoneController = TextEditingController(text: item?.phone ?? '');
    _websiteController = TextEditingController(text: item?.website ?? '');
    _addressController = TextEditingController(text: item?.address ?? '');
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );

    _nameFocus = FocusNode();
    _industryFocus = FocusNode();
    _logoFocus = FocusNode();
    _emailFocus = FocusNode();
    _phoneFocus = FocusNode();
    _websiteFocus = FocusNode();
    _addressFocus = FocusNode();
    _descriptionFocus = FocusNode();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _industryController.dispose();
    _logoController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _websiteController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();

    _nameFocus.dispose();
    _industryFocus.dispose();
    _logoFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _websiteFocus.dispose();
    _addressFocus.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final payload = CompanyModel(
      id: widget.company?.id,
      name: _nameController.text.trim(),
      industry: _industryController.text.trim(),
      logo: _logoController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      website: _websiteController.text.trim(),
      address: _addressController.text.trim(),
      description: _descriptionController.text.trim(),
    );

    final cubit = context.read<CompanyCubit>();
    final result = _isEdit
        ? await cubit.updateCompany(widget.company!.id!, payload)
        : await cubit.createCompany(payload);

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
                  (_isEdit ? 'Company updated.' : 'Company created.'),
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
              result.message ?? 'Failed to save company.',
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
    final logoUrl = _logoController.text.trim();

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
          _isEdit ? 'Edit Company' : 'New Company',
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
                      _buildFieldLabel('Company Name', requiredField: true),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _nameController,
                        focusNode: _nameFocus,
                        nextFocus: _industryFocus,
                        hintText: 'e.g. PT Dharma Electrindo Manufacturing',
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Company name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Industry'),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _industryController,
                        focusNode: _industryFocus,
                        nextFocus: _logoFocus,
                        hintText: 'e.g. Automotive & Electronics Manufacturing',
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Logo URL'),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: kSurfaceMutedColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: kBorderColor, width: 1),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: logoUrl.isNotEmpty
                                ? Image.network(
                                    logoUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Center(
                                      child: Icon(
                                        Icons.broken_image_outlined,
                                        size: 18,
                                        color: kTextMutedColor,
                                      ),
                                    ),
                                  )
                                : Center(
                                    child: Icon(
                                      Icons.image_outlined,
                                      size: 18,
                                      color: kTextMutedColor,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildTextFormField(
                              controller: _logoController,
                              focusNode: _logoFocus,
                              nextFocus: _emailFocus,
                              hintText: 'https://example.com/logo.png',
                              keyboardType: TextInputType.url,
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Email'),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _emailController,
                        focusNode: _emailFocus,
                        nextFocus: _phoneFocus,
                        hintText: 'hr@company.com',
                        keyboardType: TextInputType.emailAddress,
                        validator: (val) {
                          final trimmed = val?.trim() ?? '';
                          if (trimmed.isNotEmpty && !trimmed.contains('@')) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Phone'),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _phoneController,
                        focusNode: _phoneFocus,
                        nextFocus: _websiteFocus,
                        hintText: '+628123456789',
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Website'),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _websiteController,
                        focusNode: _websiteFocus,
                        nextFocus: _addressFocus,
                        hintText: 'https://company.com',
                        keyboardType: TextInputType.url,
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Address'),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _addressController,
                        focusNode: _addressFocus,
                        nextFocus: _descriptionFocus,
                        hintText: 'City, Province, Indonesia',
                        maxLines: 2,
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Description'),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _descriptionController,
                        focusNode: _descriptionFocus,
                        hintText: 'Company profile or notes...',
                        maxLines: 3,
                        textInputAction: TextInputAction.done,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ButtonWidget(
                  text: _isEdit ? 'Save Changes' : 'Create Company',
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