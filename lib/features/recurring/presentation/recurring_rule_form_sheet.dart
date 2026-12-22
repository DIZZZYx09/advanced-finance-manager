import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../settings/providers/settings_providers.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../data/recurring_rule_model.dart';
import '../providers/recurring_providers.dart';

Future<void> showRecurringRuleFormSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => const RecurringRuleFormSheet(),
  );
}

class RecurringRuleFormSheet extends ConsumerStatefulWidget {
  const RecurringRuleFormSheet({super.key});

  @override
  ConsumerState<RecurringRuleFormSheet> createState() => _RecurringRuleFormSheetState();
}

class _RecurringRuleFormSheetState extends ConsumerState<RecurringRuleFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _type = 'expense';
  String _interval = 'monthly';
  int? _categoryId;
  DateTime _startDate = DateTime.now();
  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _categoryId == null) return;
    setState(() => _isSaving = true);
    try {
      final amount = double.parse(_amountController.text.trim().replaceAll(',', ''));
      final iso = AppFormatters.isoDate(_startDate);
      await ref.read(recurringRulesProvider.notifier).addRule(
            RecurringRuleModel(
              amount: amount,
              type: _type,
              categoryId: _categoryId!,
              description: _descriptionController.text.trim(),
              interval: _interval,
              startDate: iso,
              nextDueDate: iso,
            ),
          );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider(_type));
    final currencySymbol = ref.watch(settingsProvider).maybeWhen(
          data: (settings) => settings.currencySymbol,
          orElse: () => '₦',
        );
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('New Recurring Rule', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'expense', label: Text('Expense'), icon: Icon(Icons.arrow_downward)),
                  ButtonSegment(value: 'income', label: Text('Income'), icon: Icon(Icons.arrow_upward)),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() {
                  _type = s.first;
                  _categoryId = null;
                }),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Amount', prefixText: '$currencySymbol '),
                validator: AppValidators.positiveAmount,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description', hintText: 'e.g., Internet Bill, Salary'),
                validator: (v) => AppValidators.requiredField(v, fieldName: 'Description'),
              ),
              const SizedBox(height: 12),
              categoriesAsync.when(
                data: (categories) => DropdownButtonFormField<int>(
                  initialValue: categories.any((c) => c.id == _categoryId) ? _categoryId : null,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: categories.map((c) => DropdownMenuItem<int>(value: c.id, child: Text(c.name))).toList(),
                  onChanged: (val) => setState(() => _categoryId = val),
                  validator: (val) => val == null ? 'Category is required' : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('Error: $e'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _interval,
                decoration: const InputDecoration(labelText: 'Frequency'),
                items: const [
                  DropdownMenuItem(value: 'daily', child: Text('Daily')),
                  DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                  DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                  DropdownMenuItem(value: 'yearly', child: Text('Yearly')),
                ],
                onChanged: (val) => setState(() => _interval = val ?? 'monthly'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _startDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) setState(() => _startDate = picked);
                },
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text('Start Date: ${AppFormatters.shortDate(_startDate)}'),
                style: OutlinedButton.styleFrom(alignment: Alignment.centerLeft, padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                child: Text(_isSaving ? 'Saving...' : 'Save Rule'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}