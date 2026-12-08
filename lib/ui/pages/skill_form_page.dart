part of 'page.dart';

class SkillFormPage extends StatefulWidget {
  final SkillModel? skill;

  const SkillFormPage({super.key, this.skill});

  @override
  State<SkillFormPage> createState() => _SkillFormPageState();
}

class _SkillFormPageState extends State<SkillFormPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _categoryController;
  late TextEditingController _nameController;
  late TextEditingController _imageController;
  late TextEditingController _descriptionController;

  late FocusNode _categoryFocus;
  late FocusNode _nameFocus;
  late FocusNode _imageFocus;
  late FocusNode _descriptionFocus;

  bool _isActive = true;
  bool _isSubmitting = false;

  bool get _isEdit => widget.skill?.id != null;

  @override
  void initState() {
    super.initState();
    final item = widget.skill;
    _categoryController = TextEditingController(text: item?.category ?? '');
    _nameController = TextEditingController(text: item?.name ?? '');
    _imageController = TextEditingController(text: item?.image ?? '');
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    _isActive = item?.isActive ?? true;

    _categoryFocus = FocusNode();
    _nameFocus = FocusNode();
    _imageFocus = FocusNode();
    _descriptionFocus = FocusNode();
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _nameController.dispose();
    _imageController.dispose();
    _descriptionController.dispose();

    _categoryFocus.dispose();
    _nameFocus.dispose();
    _imageFocus.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final payload = SkillModel(
      id: widget.skill?.id,
      category: _categoryController.text.trim(),
      name: _nameController.text.trim(),
      image: _imageController.text.trim(),
      description: _descriptionController.text.trim(),
      isActive: _isActive,
    );

    final cubit = context.read<SkillCubit>();
    final result = _isEdit
        ? await cubit.updateSkill(widget.skill!.id!, payload)
        : await cubit.createSkill(payload);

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
                  (_isEdit ? 'Skill updated.' : 'Skill created.'),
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
              result.message ?? 'Failed to save skill.',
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
    final imageUrl = _imageController.text.trim();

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
          _isEdit ? 'Edit Skill' : 'New Skill',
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
                      _buildFieldLabel('Category', requiredField: true),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _categoryController,
                        focusNode: _categoryFocus,
                        nextFocus: _nameFocus,
                        hintText: 'e.g. Backend, Mobile, Industrial Automation',
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Category is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Skill Name', requiredField: true),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _nameController,
                        focusNode: _nameFocus,
                        nextFocus: _imageFocus,
                        hintText: 'e.g. Flutter, Laravel, Python',
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Skill name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Image URL'),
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
                            child: imageUrl.isNotEmpty
                                ? Image.network(
                                    imageUrl,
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
                              controller: _imageController,
                              focusNode: _imageFocus,
                              nextFocus: _descriptionFocus,
                              hintText: 'https://example.com/skill.png',
                              keyboardType: TextInputType.url,
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Description'),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _descriptionController,
                        focusNode: _descriptionFocus,
                        hintText: 'Frameworks, tools, or practical usage...',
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
                                    'Display this skill on public portfolio',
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
                  text: _isEdit ? 'Save Changes' : 'Create Skill',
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