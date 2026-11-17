// ignore_for_file: use_build_context_synchronously

part of 'page.dart';

class LoginPage extends StatefulWidget {
  const new({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController usernameTextController = TextEditingController();
  TextEditingController passwordTextController = TextEditingController();

  bool isLoading = false;
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return InitialPage(
      children: [
        Image.asset(
          'assets/images/logo-asalmyid.png',
          height: 28,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            'Welcome Back 👋',
            style: textStyle.copyWith(
              fontSize: 16,
              fontWeight: bold,
              color: kBlackColor,
            ),
          ),
        ),
        Center(
          child: Text(
            'Sign in with your account to track applications & career telemetry',
            textAlign: TextAlign.center,
            style: textStyle.copyWith(
              fontSize: 14,
              fontWeight: regular,
              color: kGreyColor,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          decoration: BoxDecoration(
            color: kWhiteColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              InputFieldWidget(
                controller: usernameTextController,
                label: 'Username',
                hintText: 'Input Username',
                prefixIcon: Icons.account_circle_outlined,
              ),
              const SizedBox(height: 14),
              InputFieldWidget(
                controller: passwordTextController,
                label: 'Password',
                hintText: 'Input Password',
                prefixIcon: Icons.lock_outline,
                isPassword: _obscurePassword,
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: kGreyColor,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ButtonWidget(
                isLoading: isLoading,
                text: 'Login',
                color: kPrimaryColor,
                onPressed: () async {
                  Utils.log('test loading...');
                  setState(() {
                    isLoading = !isLoading;
                  });

                  await login(
                    context: context,
                    username: usernameTextController.text,
                    password: passwordTextController.text,
                  );

                  setState(() {
                    isLoading = !isLoading;
                  });

                  Utils.log('Done...');
                  // Get.off(MainPage());
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified, size: 14, color: Colors.blue),
            const SizedBox(width: 4),
            Text(
              'Asal.My.ID portal job telemetry Trust',
              style: textStyle.copyWith(
                fontSize: 12,
                fontWeight: regular,
                color: kGreyColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        FutureBuilder(
          future: Utils.getAppVersion(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              return Center(
                child: Text(
                  snapshot.data ?? '',
                  style: textStyle.copyWith(
                    fontSize: 12,
                    fontWeight: regular,
                    color: kGreyColor,
                  ),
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

Future<void> login({
  required BuildContext context,
  required String username,
  required String password,
}) async {
  await context.read<AuthLoginCubit>().login(
    username: username,
    password: password,
  );
  AuthLoginState state = context.read<AuthLoginCubit>().state;

  if (state is AuthLoginSuccess) {
    Get.off(() => MainPage());
  } else if (state is AuthLoginFailed) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          state.message,
          style: textStyle.copyWith(color: kWhiteColor),
        ),
        backgroundColor: Colors.redAccent,
      ),
    );
  }
}
