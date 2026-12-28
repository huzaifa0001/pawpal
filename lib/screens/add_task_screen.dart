import 'package:flutter/material.dart';

import '../models/pet.dart';
import '../models/pet_task.dart';
import '../services/app_state.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/app_page.dart';
import '../widgets/custom_cards.dart';
import '../widgets/custom_text_fields.dart';
import '../widgets/feedback.dart';
import '../widgets/reusable_buttons.dart';

/// Adds a daily task for [pet], or edits [task] when one is given.
class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key, required this.pet, this.task});

  final Pet pet;
  final PetTask? task;

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> with ActionRunner {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.task?.name);
  late TimeOfDay _time = TimeOfDay(
    hour: widget.task?.hour ?? 8,
    minute: widget.task?.minute ?? 0,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    FocusScope.of(context).unfocus();
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null && mounted) setState(() => _time = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final state = AppScope.read(context);
    final ok = await run(
      () => state.saveTask(
        existing: widget.task,
        petId: widget.pet.id!,
        name: _name.text,
        hour: _time.hour,
        minute: _time.minute,
      ),
      success: '${_name.text.trim()} was saved.',
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.task != null;
    return AppPage(
      title: editing ? 'Edit task' : 'Add a task',
      subtitle: 'A daily task for ${widget.pet.name}.',
      children: [
        Form(
          key: _form,
          child: AppTextField(
            label: 'Task name',
            hint: 'e.g. Breakfast',
            controller: _name,
            capitalization: TextCapitalization.sentences,
            validator: Validators.required('Task name'),
            action: TextInputAction.done,
          ),
        ),
        AppPickerField(
          label: 'Time',
          text: Formatters.clock(_time.hour, _time.minute),
          icon: Icons.schedule,
          onTap: _pickTime,
        ),
        const MessageCard(
          title: 'A fresh start every morning',
          message: 'This task goes back on the checklist each day. If it is '
              'not done by its time, your family gets a reminder in PawPal.',
        ),
        AppButton(
          label: editing ? 'Save changes' : 'Save task',
          busy: busy,
          onPressed: _save,
        ),
      ],
    );
  }
}
