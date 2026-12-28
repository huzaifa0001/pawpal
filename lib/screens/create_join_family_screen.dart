import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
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

class CreateJoinFamilyScreen extends StatefulWidget {
  const CreateJoinFamilyScreen({super.key});

  @override
  State<CreateJoinFamilyScreen> createState() => _CreateJoinFamilyScreenState();
}

class _CreateJoinFamilyScreenState extends State<CreateJoinFamilyScreen>
    with ActionRunner {
  final _form = GlobalKey<FormState>();
  final _familyName = TextEditingController();
  final _inviteCode = TextEditingController();
  bool _joining = false;

  @override
  void dispose() {
    _familyName.dispose();
    _inviteCode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final state = AppScope.read(context);
    final ok = await run(() => _joining
        ? state.joinFamily(_inviteCode.text)
        : state.createFamily(_familyName.text));
    if (!ok || !mounted) return;
    showMessage(context, 'Welcome to ${state.family!.name}!');
    Navigator.pushNamedAndRemoveUntil(
        context, AppRoutes.home, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Your pack, your family',
      subtitle: 'How will you use PawPal?',
      children: [
        _ChoiceCard(
          icon: Icons.home_outlined,
          title: 'Create a family',
          message: 'Start a new family and invite the others.',
          selected: !_joining,
          onTap: () => setState(() => _joining = false),
        ),
        _ChoiceCard(
          icon: Icons.group_outlined,
          title: 'Join a family',
          message: 'Use the invite code a family member gave you.',
          selected: _joining,
          onTap: () => setState(() => _joining = true),
        ),
        Form(
          key: _form,
          child: _joining
              ? AppTextField(
                  key: const ValueKey('code'),
                  label: 'Invite code',
                  hint: 'e.g. K7N4Q2',
                  controller: _inviteCode,
                  maxLength: AppConstants.inviteCodeLength,
                  capitalization: TextCapitalization.characters,
                  validator: Validators.inviteCode,
                  action: TextInputAction.done,
                  onSubmitted: _submit,
                )
              : AppTextField(
                  key: const ValueKey('name'),
                  label: 'Family name',
                  hint: 'e.g. Ali’s House',
                  controller: _familyName,
                  capitalization: TextCapitalization.words,
                  validator: Validators.required('Family name'),
                  action: TextInputAction.done,
                  onSubmitted: _submit,
                ),
        ),
        AppButton(
          label: _joining ? 'Join' : 'Create',
          busy: busy,
          onPressed: _submit,
        ),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: AppCard(
        color: selected ? AppColors.peach : AppColors.white,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 22, color: AppColors.navy),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: AppText.section)),
              ],
            ),
            const SizedBox(height: 8),
            Text(message, style: AppText.body),
          ],
        ),
      ),
    );
  }
}
