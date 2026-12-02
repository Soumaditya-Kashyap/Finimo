import 'package:flutter/material.dart';
import '../models/transaction_category.dart';
import '../services/category_repository.dart';
import '../services/target_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../utils/currency_formatter.dart';

class CreateTargetSheet extends StatefulWidget {
  final TargetRepository targetRepository;
  final CategoryRepository categoryRepository;
  final VoidCallback onTargetCreated;
  final bool hasMasterBudget;
  final String? masterBudgetId;
  final double? masterBudgetAmount;
  final double? allocatedCategoriesAmount;

  const CreateTargetSheet({
    super.key,
    required this.targetRepository,
    required this.categoryRepository,
    required this.onTargetCreated,
    this.hasMasterBudget = false,
    this.masterBudgetId,
    this.masterBudgetAmount,
    this.allocatedCategoriesAmount,
  });

  static Future<void> show(
    BuildContext context, {
    required TargetRepository targetRepository,
    required CategoryRepository categoryRepository,
    required VoidCallback onTargetCreated,
    bool hasMasterBudget = false,
    String? masterBudgetId,
    double? masterBudgetAmount,
    double? allocatedCategoriesAmount,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => CreateTargetSheet(
        targetRepository: targetRepository,
        categoryRepository: categoryRepository,
        onTargetCreated: onTargetCreated,
        hasMasterBudget: hasMasterBudget,
        masterBudgetId: masterBudgetId,
        masterBudgetAmount: masterBudgetAmount,
        allocatedCategoriesAmount: allocatedCategoriesAmount,
      ),
    );
  }

  @override
  State<CreateTargetSheet> createState() => _CreateTargetSheetState();
}

class _CreateTargetSheetState extends State<CreateTargetSheet> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();

  String _timeFrame = 'MONTHLY';
  int _notifyThreshold = 80;
  String? _selectedCategoryId;

  List<TransactionCategory> _categories = [];
  bool _isLoadingCategories = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (!widget.hasMasterBudget) {
      _nameController.text = 'Master Monthly Budget';
      _selectedCategoryId = null;
    }
    _loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final list = await widget.categoryRepository.getCategories(type: 'EXPENSE');
      if (mounted) {
        setState(() {
          _categories = list;
          _isLoadingCategories = false;
          if (widget.hasMasterBudget && _categories.isNotEmpty && _selectedCategoryId == null && _nameController.text.isEmpty) {
            _selectedCategoryId = _categories.first.id;
            _nameController.text = _categories.first.name;
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingCategories = false);
      }
    }
  }

  Future<void> _submitTarget() async {
    final name = _nameController.text.trim();
    final amountText = _amountController.text.trim();
    final amount = double.tryParse(amountText);

    if (name.isEmpty) {
      setState(() => _errorMessage = 'Please enter a target name');
      return;
    }
    if (amount == null || amount <= 0) {
      setState(() => _errorMessage = 'Please enter a valid limit amount');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await widget.targetRepository.createTarget(
        targetName: name,
        limitAmount: amount,
        timeFrame: _timeFrame,
        categoryId: _selectedCategoryId,
        notifyThresholdPct: _notifyThreshold,
      );

      // If this was a category target and it caused total allocations to exceed Master Budget:
      if (_selectedCategoryId != null &&
          widget.hasMasterBudget &&
          widget.masterBudgetId != null) {
        final currentMaster = widget.masterBudgetAmount ?? 0.0;
        final currentAllocated = widget.allocatedCategoriesAmount ?? 0.0;
        final newTotalAllocated = currentAllocated + amount;
        if (newTotalAllocated > currentMaster) {
          await widget.targetRepository.updateTarget(
            widget.masterBudgetId!,
            limitAmount: newTotalAllocated,
          );
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
        widget.onTargetCreated();
        final isMaster = _selectedCategoryId == null;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isMaster
                  ? 'Master Monthly Budget set to ₹${CurrencyFormatter.formatInr(amount)}!'
                  : 'Target "$name" created successfully!',
            ),
            backgroundColor: AppColors.of(context).surface03,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final unallocatedBuffer = widget.hasMasterBudget
        ? ((widget.masterBudgetAmount ?? 0) -
                (widget.allocatedCategoriesAmount ?? 0))
            .clamp(0.0, double.infinity)
        : 0.0;

    final systemBottom = MediaQuery.viewPaddingOf(context).bottom > 0
        ? MediaQuery.viewPaddingOf(context).bottom
        : MediaQuery.paddingOf(context).bottom;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final effectiveBottom =
        bottomInset > 0 ? bottomInset + 16 : systemBottom + 24;

    return Padding(
      padding: EdgeInsets.only(
        bottom: bottomInset > 0 ? bottomInset : 0,
      ),
      child: Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, effectiveBottom),
        decoration: BoxDecoration(
          color: AppColors.of(context).canvasBase,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(color: AppColors.of(context).ghostBorder, width: 1),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Grab handle
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.of(context).surface03,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.hasMasterBudget
                        ? 'Set Spending Target'
                        : 'Set Master Monthly Budget',
                    style: AppTypography.headlineSm(
                      color: AppColors.of(context).textPrimary,
                      fontWeight: FontWeight.w700,
                    ).copyWith(fontSize: 20),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded,
                        color: AppColors.of(context).textMuted),
                  ),
                ],
              ),
              SizedBox(height: 14),

              if (!widget.hasMasterBudget)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.limeText(context).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.limeText(context).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.account_balance_wallet_outlined,
                          color: AppColors.limeText(context), size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Step 1: Set your Family Master Monthly Budget. All family expenses will track against this cap.',
                          style: AppTypography.bodySm(
                            color: AppColors.of(context).textPrimary,
                          ).copyWith(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.of(context).surface01,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.of(context).ghostBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Master: ₹${CurrencyFormatter.formatInr(widget.masterBudgetAmount ?? 0)}',
                        style: AppTypography.bodySm(color: AppColors.of(context).textMuted),
                      ),
                      Text(
                        'Available Cushion: ₹${CurrencyFormatter.formatInr(unallocatedBuffer)}',
                        style: AppTypography.bodySm(color: AppColors.limeText(context))
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.of(context).dangerCoral.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline,
                          color: AppColors.of(context).dangerCoral, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                              color: AppColors.of(context).dangerCoral, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 14),
              ],

              // Target Name Field
              Text('TARGET NAME',
                  style: AppTypography.labelSm(color: AppColors.of(context).textMuted)),
              SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.of(context).surface01,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.of(context).ghostBorder),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: TextField(
                  controller: _nameController,
                  style: TextStyle(color: AppColors.of(context).textPrimary),
                  decoration: InputDecoration(
                    hintText: 'e.g. Master Monthly Budget, Groceries',
                    hintStyle:
                        TextStyle(color: AppColors.of(context).textMuted, fontSize: 14),
                    border: InputBorder.none,
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Limit Amount
              Text('LIMIT AMOUNT (₹)',
                  style: AppTypography.labelSm(color: AppColors.of(context).textMuted)),
              SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.of(context).surface01,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.of(context).ghostBorder),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: TextField(
                  controller: _amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(
                    color: AppColors.limeText(context),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    prefixText: '₹ ',
                    prefixStyle:
                        TextStyle(color: AppColors.limeText(context), fontSize: 20),
                    hintText: '20000',
                    hintStyle:
                        TextStyle(color: AppColors.of(context).textMuted, fontSize: 18),
                    border: InputBorder.none,
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Category Selector
              Text(
                widget.hasMasterBudget
                    ? 'CATEGORY ALLOCATION'
                    : 'CATEGORY (MANDATORY MASTER BUDGET)',
                style: AppTypography.labelSm(color: AppColors.of(context).textMuted),
              ),
              SizedBox(height: 8),
              if (_isLoadingCategories)
                Center(
                    child: CircularProgressIndicator(color: AppColors.limeText(context)))
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('All Expenses (Family Cap)'),
                          selected: _selectedCategoryId == null,
                          selectedColor: AppColors.primaryFixed,
                          backgroundColor: AppColors.of(context).surface01,
                          labelStyle: TextStyle(
                            color: _selectedCategoryId == null
                                ? AppColors.of(context).canvasBase
                                : AppColors.of(context).textMuted,
                            fontWeight: FontWeight.w700,
                          ),
                          onSelected: (_) {
                            setState(() {
                              _selectedCategoryId = null;
                              if (!widget.hasMasterBudget ||
                                  _nameController.text.isEmpty ||
                                  _categories.any((c) =>
                                      c.name == _nameController.text)) {
                                _nameController.text = 'Master Monthly Budget';
                              }
                            });
                          },
                        ),
                      ),
                      if (widget.hasMasterBudget)
                        ..._categories.map((cat) {
                          final isSel = _selectedCategoryId == cat.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(cat.icon,
                                      size: 14,
                                      color: isSel
                                          ? AppColors.of(context).canvasBase
                                          : cat.iconColor),
                                  SizedBox(width: 4),
                                  Text(cat.name),
                                ],
                              ),
                              selected: isSel,
                              selectedColor: AppColors.primaryFixed,
                              backgroundColor: AppColors.of(context).surface01,
                              labelStyle: TextStyle(
                                color: isSel
                                    ? AppColors.of(context).canvasBase
                                    : AppColors.of(context).textPrimary,
                                fontWeight:
                                    isSel ? FontWeight.w700 : FontWeight.w500,
                              ),
                              onSelected: (_) {
                                setState(() {
                                  _selectedCategoryId = cat.id;
                                  _nameController.text = cat.name;
                                });
                              },
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              SizedBox(height: 16),

              // Time Frame (Monthly / Weekly)
              Text('TIMEFRAME',
                  style: AppTypography.labelSm(color: AppColors.of(context).textMuted)),
              SizedBox(height: 8),
              Row(
                children: ['MONTHLY', 'WEEKLY', 'DAILY'].map((tf) {
                  final isSel = _timeFrame == tf;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(tf),
                      selected: isSel,
                      selectedColor: AppColors.of(context).secondary,
                      backgroundColor: AppColors.of(context).surface01,
                      labelStyle: TextStyle(
                        color:
                            isSel ? AppColors.of(context).canvasBase : AppColors.of(context).textMuted,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) => setState(() => _timeFrame = tf),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 16),

              // Notify Threshold (Slider or Pills)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('NOTIFY THRESHOLD',
                      style: AppTypography.labelSm(color: AppColors.of(context).textMuted)),
                  Text('$_notifyThreshold%',
                      style: TextStyle(
                          color: AppColors.of(context).dangerCoral,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              Slider(
                value: _notifyThreshold.toDouble(),
                min: 50,
                max: 100,
                divisions: 10,
                activeColor: AppColors.of(context).dangerCoral,
                inactiveColor: AppColors.of(context).surface03,
                onChanged: (val) =>
                    setState(() => _notifyThreshold = val.round()),
              ),
              SizedBox(height: 20),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitTarget,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryFixed,
                    foregroundColor: AppColors.of(context).canvasBase,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isSubmitting
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                              color: AppColors.of(context).canvasBase, strokeWidth: 2),
                        )
                      : Text(
                          widget.hasMasterBudget
                              ? 'Save Spending Limit'
                              : 'Set Master Monthly Budget',
                          style: AppTypography.headlineSm(
                            color: AppColors.of(context).canvasBase,
                            fontWeight: FontWeight.w700,
                          ).copyWith(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
