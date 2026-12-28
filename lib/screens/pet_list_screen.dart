import 'package:flutter/material.dart';

import '../constants/app_styles.dart';
import '../models/pet.dart';
import '../routes/app_routes.dart';
import '../services/app_state.dart';
import '../widgets/app_page.dart';
import '../widgets/custom_cards.dart';
import '../widgets/feedback.dart';
import '../widgets/photo_box.dart';
import '../widgets/reusable_buttons.dart';

class PetListScreen extends StatefulWidget {
  const PetListScreen({super.key});

  @override
  State<PetListScreen> createState() => _PetListScreenState();
}

class _PetListScreenState extends State<PetListScreen> with ActionRunner {
  void _openForm([Pet? pet]) =>
      Navigator.pushNamed(context, AppRoutes.addEditPet, arguments: pet);

  Future<void> _delete(Pet pet) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete ${pet.name}?',
      message: '${pet.name} and the daily tasks will be removed for the whole '
          'family. Past days stay in History.',
    );
    if (!confirmed || !mounted) return;
    final state = AppScope.read(context);
    await run(() => state.deletePet(pet), success: '${pet.name} was deleted.');
  }

  @override
  Widget build(BuildContext context) {
    final pets = AppScope.of(context).pets;
    return AppPage(
      title: 'Your little pack',
      subtitle: switch (pets.length) {
        0 => 'One place for all their care.',
        1 => 'One pet. One place for all the care.',
        final count => '$count pets. One place for all their care.',
      },
      children: [
        if (pets.isEmpty)
          const EmptyState(
            icon: Icons.pets,
            title: 'No pets yet',
            message: 'Add your first pet to start a daily checklist.',
          ),
        for (final pet in pets)
          AppCard(
            onTap: () => Navigator.pushNamed(context, AppRoutes.petProfile,
                arguments: pet.id),
            padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
            child: Row(
              children: [
                PhotoBox(photo: pet.photo, size: 70),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pet.name, style: AppText.section),
                      const SizedBox(height: 6),
                      Text('${pet.type} · ${pet.ageText}',
                          style: AppText.small),
                    ],
                  ),
                ),
                EditDeleteMenu(
                  label: pet.name,
                  onEdit: () => _openForm(pet),
                  onDelete: () => _delete(pet),
                ),
              ],
            ),
          ),
        AppButton(
          label: 'Add a pet',
          icon: Icons.add,
          busy: busy,
          onPressed: _openForm,
        ),
      ],
    );
  }
}
