import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../constants/app_styles.dart';
import '../routes/app_routes.dart';
import '../services/app_state.dart';
import '../utils/validators.dart';
import '../widgets/app_page.dart';
import '../widgets/custom_cards.dart';
import '../widgets/custom_text_fields.dart';
import '../widgets/feedback.dart';
import '../widgets/reusable_buttons.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen>
    with ActionRunner {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final state = AppScope.read(context);
    final ok = await run(
      () => state.register(_name.text, _email.text, _password.text),
      success: 'Account created. Now set up your family.',
    );
    if (!ok || !mounted) return;
    // Replaces this form, so that Back cannot register the same person twice.
    Navigator.pushReplacementNamed(context, AppRoutes.createJoinFamily);
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Join the pack',
      subtitle: 'A calmer day for you and your pets.',
      children: [
        Form(
          key: _form,
          child: Column(
            children: [
              AppTextField(
                label: 'Your name',
                hint: 'Ali Khan',
                controller: _name,
                capitalization: TextCapitalization.words,
                validator: Validators.required('Name'),
              ),
              const SizedBox(height: AppSizes.gap),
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
                hint: 'At least ${AppConstants.minPasswordLength} characters',
                controller: _password,
                obscure: true,
                validator: Validators.password,
                action: TextInputAction.done,
                onSubmitted: _register,
              ),
            ],
          ),
        ),
        const MessageCard(
          title: 'Your pack. Your privacy.',
          message: 'Only people with your invite code can see your pets.',
        ),
        AppButton(label: 'Register', busy: busy, onPressed: _register),
        AppButton(
          label: 'Already a member? Log in',
          kind: ButtonKind.secondary,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
