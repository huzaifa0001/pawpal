import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_styles.dart';
import '../models/app_user.dart';
import '../services/app_state.dart';
import '../utils/formatters.dart';
import '../widgets/app_page.dart';
import '../widgets/custom_cards.dart';
import '../widgets/feedback.dart';
import '../widgets/photo_box.dart';
import '../widgets/reusable_buttons.dart';

/// Everyone in the family, and the code that invites others.
class FamilyMembersScreen extends StatelessWidget {
  const FamilyMembersScreen({super.key});

  Future<void> _copy(BuildContext context, String text, String done) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) showMessage(context, done);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final family = state.family;
    if (family == null) return const Scaffold();
    return AppPage(
      title: family.name,
      subtitle: 'Your care circle. Everyone shares the same pets.',
      children: [
        for (final member in state.members)
          _MemberCard(member: member, isMe: member.id == state.user?.id),
        MessageCard(
          color: AppColors.navy,
          title: 'Better together.',
          message: 'Share this code so no meal, walk or little moment gets '
              'missed.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                family.inviteCode,
                textAlign: TextAlign.center,
                style: AppText.display
                    .copyWith(color: AppColors.white, letterSpacing: 6),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Copy invite code',
                onPressed: () =>
                    _copy(context, family.inviteCode, 'Invite code copied.'),
              ),
              const SizedBox(height: 10),
              AppButton(
                label: 'Copy invite message',
                kind: ButtonKind.secondary,
                onPressed: () => _copy(
                  context,
                  'Join ${family.name} on ${AppConstants.appName}! Sign up, '
                      'choose "Join a family" and enter the code '
                      '${family.inviteCode}.',
                  'Invite message copied. Paste it into any chat.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.member, required this.isMe});

  final AppUser member;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final joined = member.joinedAt;
    return AppCard(
      child: Row(
        children: [
          PhotoBox(
              photo: member.photo,
              size: 48,
              icon: Icons.person_outline,
              circle: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member.name, style: AppText.itemTitle),
                const SizedBox(height: 2),
                Text(
                  joined == null
                      ? member.email
                      : 'Joined ${Formatters.shortDate(joined)}',
                  style: AppText.small,
                ),
              ],
            ),
          ),
          if (isMe) const StatusBadge(label: 'You'),
        ],
      ),
    );
  }
}
