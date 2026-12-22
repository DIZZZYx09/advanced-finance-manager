import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../data/budget_model.dart';
import '../providers/budget_providers.dart';

Future<void> showBudgetFormSheet(
  BuildContext context, {
  BudgetModel? existingBudget,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => BudgetFormSheet(existingBudget: existingBudget),
  );
}

class BudgetFormSheet extends ConsumerStatefulWidget {
  final BudgetModel? existingBudget;

  const BudgetFormSheet({super.key, this.existingBudget});

  @override
  ConsumerState<BudgetFormSheet> createState() => _BudgetFormSheetState();
}

class _BudgetFormSheetState extends ConsumerState<BudgetFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _limitController;
  int? _selectedCategoryId; // null = Overall Monthly Budget
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _limitController = TextEditingController(
      text: widget.existingBudget != null ? widget.existingBudget!.limitAmount.toStringAsFixed(2) : '',
    );
    _selectedCategoryId = widget.existingBudget?.categoryId;
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final month = ref.read(selectedBudgetMonthProvider);
      final limit = double.parse(_limitController.text.trim().replaceAll(',', ''));
      final budget = BudgetModel(
        id: widget.existingBudget?.id,
        categoryId: _selectedCategoryId,
        monthYear: AppFormatters.monthYearKey(month),
        limitAmount: limit,
      );

      await ref.read(budgetsProvider.notifier).saveBudget(budget);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save budget: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider('expense'));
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
              Text(
                widget.existingBudget == null ? 'Set Monthly Budget' : 'Edit Budget',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              categoriesAsync.when(
                data: (categories) => DropdownButtonFormField<int?>(
                  initialValue: _selectedCategoryId,
                  decoration: const InputDecoration(labelText: 'Budget Scope'),
                  items: [
                    const DropdownMenuItem<int?>(value: null, child: Text('Overall Monthly Budget')),
                    ...categories.map(
                      (c) => DropdownMenuItem<int?>(value: c.id, child: Text(c.name)),
                    ),
                  ],
                  onChanged: (val) => setState(() => _selectedCategoryId = val),
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('Error: $e'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _limitController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Spending Limit',
                  prefixText: '₦ ',
                ),
                validator: AppValidators.positiveAmount,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                child: Text(_isSaving ? 'Saving...' : 'Save Budget'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}