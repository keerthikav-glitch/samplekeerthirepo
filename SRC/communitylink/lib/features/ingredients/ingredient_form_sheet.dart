import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../data/models/models.dart';

class IngredientDraft {
  const IngredientDraft({
    required this.name,
    required this.qtyPerServing,
    required this.unit,
  });

  final String name;
  final double qtyPerServing;
  final String unit;
}

Future<IngredientDraft?> showIngredientFormSheet(
  BuildContext context, {
  Ingredient? existing,
  required int suggestedServings,
}) {
  return showModalBottomSheet<IngredientDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: _IngredientForm(
          existing: existing,
          suggestedServings: suggestedServings,
        ),
      );
    },
  );
}

class _IngredientForm extends StatefulWidget {
  const _IngredientForm({
    this.existing,
    required this.suggestedServings,
  });

  final Ingredient? existing;
  final int suggestedServings;

  @override
  State<_IngredientForm> createState() => _IngredientFormState();
}

class _IngredientFormState extends State<_IngredientForm> {
  static const _unitSuggestions = ['kg', 'g', 'L', 'ml', 'pcs', 'cups'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _qtyController;
  late final TextEditingController _unitController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _qtyController = TextEditingController(
      text: widget.existing == null
          ? ''
          : formatQuantity(widget.existing!.qtyPerServing),
    );
    _unitController = TextEditingController(text: widget.existing?.unit ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _qtyController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final qty = double.tryParse(
      _qtyController.text.trim().replaceAll(',', '.'),
    );
    if (qty == null) return;
    Navigator.of(context).pop(
      IngredientDraft(
        name: _nameController.text.trim(),
        qtyPerServing: qty,
        unit: _unitController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.existing != null;
    final qty = double.tryParse(
      _qtyController.text.trim().replaceAll(',', '.'),
    );
    final total = qty == null ? null : qty * widget.suggestedServings;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEditing ? 'Edit ingredient' : 'Add ingredient',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              total == null
                  ? 'Quantity per meal lets the list scale with the estimate.'
                  : 'Needed for ~${widget.suggestedServings} meals: '
                        '${formatQuantity(total)} ${_unitController.text.trim()}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Ingredient',
                hintText: 'e.g. Rice',
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? 'Enter an ingredient name'
                  : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _qtyController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Quantity per meal',
                      hintText: '0.15',
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (value) {
                      final parsed = double.tryParse(
                        (value ?? '').trim().replaceAll(',', '.'),
                      );
                      if (parsed == null || parsed <= 0) {
                        return 'Enter a positive number';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 110,
                  child: TextFormField(
                    controller: _unitController,
                    decoration: const InputDecoration(labelText: 'Unit'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _unitSuggestions
                  .map(
                    (unit) => ActionChip(
                      label: Text(unit),
                      onPressed: () {
                        _unitController.text = unit;
                        setState(() {});
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(isEditing ? 'Save changes' : 'Add ingredient'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
