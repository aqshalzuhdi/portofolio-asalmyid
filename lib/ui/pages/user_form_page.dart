part of 'page.dart';

class UserFormPage extends StatefulWidget {
  final UserModel? user;

  const UserFormPage({super.key, this.user});

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;

  late FocusNode _nameFocus;
  late FocusNode _usernameFocus;
  late FocusNode _emailFocus;
  late FocusNode _passwordFocus;
  late FocusNode _confirmPasswordFocus;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;

  bool get _isEdit => widget.user?.id != null;

  @override
  void initState() {
    super.initState();
    final item = widget.user;
    _nameController = TextEditingController(text: item?.name ?? '');
    _usernameController = TextEditingController(text: item?.username ?? '');
    _emailController = TextEditingController(text: item?.email ?? '');
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();

    _nameFocus = FocusNode();
    _usernameFocus = FocusNode();
    _emailFocus = FocusNode();
    _passwordFocus = FocusNode();
    _confirmPasswordFocus = FocusNode();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    _nameFocus.dispose();
    _usernameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final payload = UserModel(
      id: widget.user?.id,
      name: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
    );

    final password = _passwordController.text.trim();
    final cubit = context.read<UserCubit>();
    final result = _isEdit
        ? await cubit.updateUser(
            widget.user!.id!,
            payload,
            password: password.isNotEmpty ? password : null,
          )
        : await cubit.createUser(payload, password: password);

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
                  (_isEdit ? 'User updated.' : 'User created.'),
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
              result.message ?? 'Failed to save user.',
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
          _isEdit ? 'Edit User' : 'New User',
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
                      _buildFieldLabel('Name', requiredField: true),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _nameController,
                        focusNode: _nameFocus,
                        nextFocus: _usernameFocus,
                        hintText: 'e.g. Muhammad Aqshal',
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Username', requiredField: true),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _usernameController,
                        focusNode: _usernameFocus,
                        nextFocus: _emailFocus,
                        hintText: 'e.g. aqshal',
                        validator: (val) {
                          final trimmed = val?.trim() ?? '';
                          if (trimmed.isEmpty) {
                            return 'Username is required';
                          }
                          if (trimmed.contains(' ')) {
                            return 'Username cannot contain spaces';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel('Email', requiredField: true),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _emailController,
                        focusNode: _emailFocus,
                        nextFocus: _passwordFocus,
                        hintText: 'user@asal.my.id',
                        keyboardType: TextInputType.emailAddress,
                        validator: (val) {
                          final trimmed = val?.trim() ?? '';
                          if (trimmed.isEmpty) {
                            return 'Email is required';
                          }
                          if (!trimmed.contains('@') ||
                              !trimmed.contains('.')) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel(
                        _isEdit ? 'New Password (Optional)' : 'Password',
                        requiredField: !_isEdit,
                      ),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        nextFocus: _confirmPasswordFocus,
                        hintText: _isEdit
                            ? 'Leave blank to keep current password'
                            : 'Minimum 6 characters',
                        obscureText: _obscurePassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 18,
                            color: kTextMutedColor,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        validator: (val) {
                          final trimmed = val?.trim() ?? '';
                          if (!_isEdit && trimmed.isEmpty) {
                            return 'Password is required';
                          }
                          if (trimmed.isNotEmpty && trimmed.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildFieldLabel(
                        'Confirm Password',
                        requiredField: !_isEdit,
                      ),
                      const SizedBox(height: 6),
                      _buildTextFormField(
                        controller: _confirmPasswordController,
                        focusNode: _confirmPasswordFocus,
                        hintText: 'Re-enter password',
                        obscureText: _obscureConfirmPassword,
                        textInputAction: TextInputAction.done,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 18,
                            color: kTextMutedColor,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureConfirmPassword =
                                  !_obscureConfirmPassword;
                            });
                          },
                        ),
                        validator: (val) {
                          final password = _passwordController.text.trim();
                          final confirm = val?.trim() ?? '';
                          if (password.isNotEmpty && confirm != password) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ButtonWidget(
                  text: _isEdit ? 'Save Changes' : 'Create User',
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
    bool obscureText = false,
    Widget? suffixIcon,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      maxLines: obscureText ? 1 : maxLines,
      obscureText: obscureText,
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
        suffixIcon: suffixIcon,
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