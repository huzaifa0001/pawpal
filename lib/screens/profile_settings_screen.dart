import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_styles.dart';
import '../routes/app_routes.dart';
import '../services/app_state.dart';
import '../services/photo_service.dart';
import '../utils/validators.dart';
import '../widgets/app_page.dart';
import '../widgets/custom_cards.dart';
import '../widgets/custom_text_fields.dart';
import '../widgets/feedback.dart';
import '../widgets/photo_box.dart';
import '../widgets/reusable_buttons.dart';

/// Account details, notification settings and Log Out.
class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen>
    with ActionRunner {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = AppScope.read(context).user!;
    _name.text = user.name;
    _email.text = user.email;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _currentPassword.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final state = AppScope.read(context);
    await run(() async {
      final picked = await PhotoService.instance.pick();
      if (picked != null) await state.setProfilePhoto(picked);
    });
  }

  String? _validateNewPassword(String? value) {
    if ((value ?? '').isEmpty) {
      return _currentPassword.text.isEmpty ? null : 'Enter a new password';
    }
    return Validators.password(value);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final state = AppScope.read(context);
    final ok = await run(
      () => state.updateProfile(
        name: _name.text,
        email: _email.text,
        currentPassword: _currentPassword.text,
        newPassword: _newPassword.text,
      ),
      success: 'Your profile was saved.',
    );
    if (!ok) return;
    _currentPassword.clear();
    _newPassword.clear();
  }

  void _logout() {
    final state = AppScope.read(context);
    Navigator.pushNamedAndRemoveUntil(
        context, AppRoutes.login, (route) => false);
    state.logout();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.user;
    if (user == null) return const Scaffold();
    return AppPage(
      title: 'Profile and settings',
      subtitle: 'Your account and your notifications.',
      children: [
        AppCard(
          color: AppColors.navy,
          onTap: _pickPhoto,
          child: Row(
            children: [
              PhotoBox(
                  photo: user.photo,
                  size: 64,
                  icon: Icons.person_outline,
                  circle: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name,
                        style:
                            AppText.cardTitle.copyWith(color: AppColors.white)),
                    Text(user.email,
                        style: AppText.small.copyWith(color: AppColors.white)),
                    const SizedBox(height: 8),
                    StatusBadge(
                        label: user.photo == null
                            ? 'Add a photo'
                            : 'Change photo'),
                  ],
                ),
              ),
            ],
          ),
        ),
        Text('Edit your account', style: AppText.section),
        Form(
          key: _form,
          child: Column(
            children: [
              AppTextField(
                label: 'Your name',
                controller: _name,
                capitalization: TextCapitalization.words,
                validator: Validators.required('Name'),
              ),
              const SizedBox(height: AppSizes.gap),
              AppTextField(
                label: 'Email address',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: AppSizes.gap),
              AppTextField(
                label: 'Current password · only to change it',
                controller: _currentPassword,
                obscure: true,
              ),
              const SizedBox(height: AppSizes.gap),
              AppTextField(
                label: 'New password · optional',
                hint: 'At least ${AppConstants.minPasswordLength} characters',
                controller: _newPassword,
                obscure: true,
                validator: _validateNewPassword,
                action: TextInputAction.done,
              ),
            ],
          ),
        ),
        AppButton(label: 'Save changes', busy: busy, onPressed: _save),
        Text('Notification settings', style: AppText.section),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              AppToggle(
                label: 'Reminders for overdue tasks',
                value: user.remindersOn,
                onChanged: (on) => run(() => state.setReminders(on)),
              ),
              const Divider(height: 1, thickness: 1, color: AppColors.divider),
              AppToggle(
                label: 'When a family member finishes a task',
                value: user.activityOn,
                onChanged: (on) => run(() => state.setActivity(on)),
              ),
            ],
          ),
        ),
        AppButton(
          label: 'Log Out',
          icon: Icons.logout,
          kind: ButtonKind.secondary,
          onPressed: _logout,
        ),
      ],
    );
  }
}
