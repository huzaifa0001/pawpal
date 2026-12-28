import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../constants/app_styles.dart';
import '../routes/app_routes.dart';
import '../services/app_state.dart';
import '../utils/validators.dart';
import '../widgets/app_page.dart';
import '../widgets/custom_text_fields.dart';
import '../widgets/feedback.dart';
import '../widgets/reusable_buttons.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with ActionRunner {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final state = AppScope.read(context);
    final ok = await run(() => state.login(_email.text, _password.text));
    if (!ok || !mounted) return;
    _password.clear();
    if (state.family == null) {
      // Registered earlier but closed the app before choosing a family.
      Navigator.pushNamed(context, AppRoutes.createJoinFamily);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Welcome back',
      subtitle: 'Your pack has missed you.',
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          child: AspectRatio(
            aspectRatio: 350 / 180,
            child: Image.asset(AppConstants.catImage, fit: BoxFit.cover),
          ),
        ),
        Form(
          key: _form,
          child: Column(
            children: [
              AppTextField(
                label: 'Email address',
                hint: 'name@example.com',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: AppSizes.gap),
              AppTextField(
                label: 'Password',
                hint: 'Your password',
                controller: _password,
                obscure: true,
                validator: Validators.password,
                action: TextInputAction.done,
                onSubmitted: _login,
              ),
            ],
          ),
        ),
        AppButton(label: 'Log In', busy: busy, onPressed: _login),
        Text('New here? Create a free account.', style: AppText.body),
        AppButton(
          label: 'Sign Up',
          kind: ButtonKind.plain,
          onPressed: () => Navigator.pushNamed(context, AppRoutes.registration),
        ),
      ],
    );
  }
}
