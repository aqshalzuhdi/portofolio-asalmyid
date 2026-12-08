part of 'page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usernameTextController = TextEditingController();
  final TextEditingController passwordTextController = TextEditingController();

  final FocusNode _usernameFocusScope = FocusNode(skipTraversal: true);
  final FocusNode _passwordFocusScope = FocusNode(skipTraversal: true);
  final FocusNode _togglePasswordFocusNode = FocusNode(skipTraversal: true);

  bool isLoading = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    usernameTextController.dispose();
    passwordTextController.dispose();
    _usernameFocusScope.dispose();
    _passwordFocusScope.dispose();
    _togglePasswordFocusNode.dispose();
    super.dispose();
  }

  void _focusFirstDescendant(FocusNode scopeNode) {
    final target = scopeNode.traversalDescendants
        .where((node) => node.canRequestFocus && !node.skipTraversal)
        .firstOrNull;
    if (target != null) {
      target.requestFocus();
    } else {
      scopeNode.requestFocus();
    }
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (!mounted || event is! KeyDownEvent) return false;

    final key = event.logicalKey;
    final isEnter =
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter;
    final isForwardTab =
        key == LogicalKeyboardKey.tab &&
        !HardwareKeyboard.instance.isShiftPressed;

    if (_usernameFocusScope.hasFocus) {
      if (isEnter || isForwardTab) {
        _focusFirstDescendant(_passwordFocusScope);
        return true;
      }
    } else if (_passwordFocusScope.hasFocus) {
      if (isEnter) {
        _submitLogin();
        return true;
      }
    }

    return false;
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: textStyle.copyWith(fontSize: 12, color: kWhiteColor),
          ),
          backgroundColor: kRedColor,
        ),
      );
  }

  Future<void> _submitLogin() async {
    if (isLoading) return;

    final username = usernameTextController.text.trim();
    final password = passwordTextController.text;

    if (username.isEmpty) {
      _focusFirstDescendant(_usernameFocusScope);
      _showErrorSnackBar('Username is required.');
      return;
    }

    if (password.isEmpty) {
      _focusFirstDescendant(_passwordFocusScope);
      _showErrorSnackBar('Password is required.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => isLoading = true);

    try {
      await context.read<AuthLoginCubit>().login(
        username: username,
        password: password,
      );
      if (!mounted) return;

      final state = context.read<AuthLoginCubit>().state;
      if (state is AuthLoginSuccess) {
        await PushNotificationService.instance.syncDeviceToken();
        if (!mounted) return;
        Get.off(() => MainPage());
      } else if (state is AuthLoginFailed) {
        _showErrorSnackBar(state.message);
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return InitialPage(
      children: [
        const SizedBox(height: 24),
        Center(
          child: Image.asset(
            'assets/images/logo-asalmyid.png',
            height: 28,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Sign in to Asal.My.ID',
          textAlign: TextAlign.center,
          style: textStyle.copyWith(
            fontSize: 18,
            fontWeight: extraBold,
            color: kBlackColor,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Track job applications and career telemetry.',
          textAlign: TextAlign.center,
          style: textStyle.copyWith(
            fontSize: 13,
            fontWeight: regular,
            color: kGreyColor,
          ),
        ),
        const SizedBox(height: 24),
        FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: kWhiteColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE4E4E7), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FocusTraversalOrder(
                  order: const NumericFocusOrder(1),
                  child: Focus(
                    focusNode: _usernameFocusScope,
                    skipTraversal: true,
                    child: InputFieldWidget(
                      controller: usernameTextController,
                      label: 'Username',
                      hintText: 'Enter username',
                      prefixIcon: Icons.person_outline_rounded,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FocusTraversalOrder(
                  order: const NumericFocusOrder(2),
                  child: Focus(
                    focusNode: _passwordFocusScope,
                    skipTraversal: true,
                    child: InputFieldWidget(
                      controller: passwordTextController,
                      label: 'Password',
                      hintText: 'Enter password',
                      prefixIcon: Icons.lock_outline_rounded,
                      isPassword: _obscurePassword,
                      suffixIcon: IconButton(
                        focusNode: _togglePasswordFocusNode,
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 18,
                          color: kGreyColor,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FocusTraversalOrder(
                  order: const NumericFocusOrder(3),
                  child: ButtonWidget(
                    isLoading: isLoading,
                    text: 'Login',
                    color: kBlackColor,
                    onPressed: _submitLogin,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified, size: 14, color: Colors.blue),
            const SizedBox(width: 4),
            Text(
              'Asal.My.ID portal job telemetry',
              style: textStyle.copyWith(
                fontSize: 12,
                fontWeight: regular,
                color: kGreyColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        FutureBuilder(
          future: Utils.getAppVersion(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done &&
                (snapshot.data ?? '').isNotEmpty) {
              return Text(
                snapshot.data!,
                textAlign: TextAlign.center,
                style: textStyle.copyWith(
                  fontSize: 11,
                  fontWeight: regular,
                  color: kGreyColor,
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }
}