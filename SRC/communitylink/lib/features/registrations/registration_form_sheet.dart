import 'package:material_ui/material_ui.dart';

import '../../data/models/models.dart';

class RegistrationDraft {
  const RegistrationDraft({
    required this.name,
    required this.headcount,
    required this.note,
  });

  final String name;
  final int headcount;
  final String note;
}

Future<RegistrationDraft?> showRegistrationFormSheet(
  BuildContext context, {
  Registration? existing,
}) {
  return showModalBottomSheet<RegistrationDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: _RegistrationForm(existing: existing),
      );
    },
  );
}

class _RegistrationForm extends StatefulWidget {
  const _RegistrationForm({this.existing});

  final Registration? existing;

  @override
  State<_RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<_RegistrationForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _headcountController;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _headcountController = TextEditingController(
      text: (widget.existing?.headcount ?? 1).toString(),
    );
    _noteController = TextEditingController(text: widget.existing?.note ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _headcountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _adjust(int delta) {
    final current = int.tryParse(_headcountController.text) ?? 1;
    final next = (current + delta).clamp(1, 100000);
    _headcountController.text = next.toString();
    _headcountController.selection = TextSelection.collapsed(
      offset: _headcountController.text.length,
    );
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final headcount = int.tryParse(_headcountController.text.trim()) ?? 1;
    Navigator.of(context).pop(
      RegistrationDraft(
        name: _nameController.text.trim(),
        headcount: headcount,
        note: _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.existing != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEditing ? 'Edit registration' : 'Add registration',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Headcount is the number of meals this group needs.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Person or group (optional)',
                hintText: 'e.g. Block A families',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton.filledTonal(
                  onPressed: () => _adjust(-1),
                  icon: const Icon(Icons.remove_rounded),
                  tooltip: 'Fewer people',
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _headcountController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      labelText: 'Headcount',
                    ),
                    validator: (value) {
                      final parsed = int.tryParse((value ?? '').trim());
                      if (parsed == null || parsed <= 0) {
                        return 'Enter at least 1';
                      }
                      if (parsed > 100000) {
                        return 'Too large';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  onPressed: () => _adjust(1),
                  icon: const Icon(Icons.add_rounded),
                  tooltip: 'More people',
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'Dietary needs, contact, special request',
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(isEditing ? 'Save changes' : 'Add registration'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
