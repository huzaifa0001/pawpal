import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_styles.dart';
import '../models/pet.dart';
import '../services/app_state.dart';
import '../services/photo_service.dart';
import '../utils/validators.dart';
import '../widgets/app_page.dart';
import '../widgets/custom_cards.dart';
import '../widgets/custom_text_fields.dart';
import '../widgets/feedback.dart';
import '../widgets/photo_box.dart';
import '../widgets/reusable_buttons.dart';

/// Adds a pet, or edits [pet] when one is given.
class AddEditPetScreen extends StatefulWidget {
  const AddEditPetScreen({super.key, this.pet});

  final Pet? pet;

  @override
  State<AddEditPetScreen> createState() => _AddEditPetScreenState();
}

class _AddEditPetScreenState extends State<AddEditPetScreen> with ActionRunner {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.pet?.name);
  late final _age = TextEditingController(text: widget.pet?.age.toString());
  late final _notes = TextEditingController(text: widget.pet?.careNotes);
  late String _type = widget.pet?.type ?? AppConstants.petTypes.first;
  late String _ageUnit = widget.pet?.ageUnit ?? AppConstants.ageUnits.first;
  late String? _photo = widget.pet?.photo;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    await run(() async {
      final picked = await PhotoService.instance.pick();
      if (picked != null) _photo = picked;
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final state = AppScope.read(context);
    final ok = await run(
      () => state.savePet(
        existing: widget.pet,
        name: _name.text,
        type: _type,
        age: int.parse(_age.text.trim()),
        ageUnit: _ageUnit,
        careNotes: _notes.text,
        photo: _photo,
      ),
      success: '${_name.text.trim()} was saved.',
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.pet != null;
    return AppPage(
      title: editing ? 'Edit ${widget.pet!.name}' : 'Meet your pet',
      subtitle: editing
          ? 'Changes show for the whole family.'
          : 'A few details to make care personal.',
      children: [
        AppCard(
          color: AppColors.peach,
          onTap: _pickPhoto,
          child: Row(
            children: [
              if (_photo != null) ...[
                PhotoBox(photo: _photo, size: 70),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _photo == null
                          ? '+  Add a pet photo'
                          : 'Change the photo',
                      style: AppText.itemTitle.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 8),
                    Text('A clear face photo works best. Optional.',
                        style: AppText.small),
                  ],
                ),
              ),
            ],
          ),
        ),
        Form(
          key: _form,
          child: Column(
            children: [
              AppTextField(
                label: 'Pet’s name',
                hint: 'e.g. Mano',
                controller: _name,
                capitalization: TextCapitalization.words,
                validator: Validators.required('Name'),
              ),
              const SizedBox(height: AppSizes.gap),
              AppDropdown(
                label: 'Type',
                value: _type,
                options: AppConstants.petTypes,
                onChanged: (type) => setState(() => _type = type),
              ),
              const SizedBox(height: AppSizes.gap),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Age',
                      hint: 'e.g. 3',
                      controller: _age,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      maxLength: 3,
                      validator: Validators.age,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppDropdown(
                      label: 'Years or months',
                      value: _ageUnit,
                      options: AppConstants.ageUnits,
                      onChanged: (unit) => setState(() => _ageUnit = unit),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.gap),
              AppTextField(
                label: 'Care notes · optional',
                hint: 'Food brand, allergies, medicine…',
                controller: _notes,
                maxLines: 4,
                maxLength: 500,
                capitalization: TextCapitalization.sentences,
              ),
            ],
          ),
        ),
        AppButton(
          label: editing ? 'Save changes' : 'Save pet',
          busy: busy,
          onPressed: _save,
        ),
      ],
    );
  }
}
