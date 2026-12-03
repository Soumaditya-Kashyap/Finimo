import 'package:flutter/material.dart';
import '../models/conjoined_event_summary.dart';
import '../models/family_member.dart';
import '../models/transaction_category.dart';
import '../models/transaction_item.dart';
import '../services/category_repository.dart';
import '../services/dashboard_repository.dart';
import '../services/event_repository.dart';
import '../services/family_repository.dart';
import '../services/home_repository.dart';
import '../services/transaction_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/amount_keypad_display.dart';
import '../widgets/beneficiary_chip_selector.dart';
import '../widgets/category_selector_grid.dart';
import '../widgets/conjoined_event_tag_card.dart';
import '../widgets/paid_by_payer_selector.dart';
import '../widgets/transaction_type_switch.dart';

class AddExpenseIncomeScreen extends StatefulWidget {
  final HomeRepository repository;
  final FamilyRepository? familyRepository;
  final CategoryRepository? categoryRepository;
  final TransactionRepository? transactionRepository;
  final DashboardRepository? dashboardRepository;
  final EventRepository? eventRepository;
  final TransactionType initialType;
  final String? initialEventId;
  final bool isEventExpenseOnly;

  const AddExpenseIncomeScreen({
    super.key,
    required this.repository,
    this.familyRepository,
    this.categoryRepository,
    this.transactionRepository,
    this.dashboardRepository,
    this.eventRepository,
    this.initialType = TransactionType.expense,
    this.initialEventId,
    this.isEventExpenseOnly = false,
  });

  /// Opens the screen as a full-height modal bottom sheet extending till top of screen
  static Future<bool?> show(
    BuildContext context, {
    required HomeRepository repository,
    FamilyRepository? familyRepository,
    CategoryRepository? categoryRepository,
    TransactionRepository? transactionRepository,
    DashboardRepository? dashboardRepository,
    EventRepository? eventRepository,
    TransactionType initialType = TransactionType.expense,
    String? initialEventId,
    bool isEventExpenseOnly = false,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddExpenseIncomeScreen(
        repository: repository,
        familyRepository: familyRepository,
        categoryRepository: categoryRepository,
        transactionRepository: transactionRepository,
        dashboardRepository: dashboardRepository,
        eventRepository: eventRepository,
        initialType: initialType,
        initialEventId: initialEventId,
        isEventExpenseOnly: isEventExpenseOnly,
      ),
    );
  }

  @override
  State<AddExpenseIncomeScreen> createState() => _AddExpenseIncomeScreenState();
}

class _AddExpenseIncomeScreenState extends State<AddExpenseIncomeScreen> {
  late final FamilyRepository _familyRepo;
  late final CategoryRepository _categoryRepo;
  late final TransactionRepository _transactionRepo;
  late final DashboardRepository _dashboardRepo;
  late final EventRepository _eventRepo;

  late TransactionType _selectedType;
  late final TextEditingController _amountController;
  late final FocusNode _amountFocusNode;
  String? _selectedPayerId;
  String? _selectedBeneficiaryMemberId; // null means 'Entire Family'
  String _selectedCategoryId = '';
  bool _isSubmitting = false;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  List<FamilyMember> _members = [];
  List<ConjoinedEventSummary> _events = [];
  ConjoinedEventSummary? _selectedEvent;
  List<TransactionCategory> _allCategories = [];

  late Future<_AddScreenDependencies> _depsFuture;

  final ScrollController _scrollController = ScrollController();
  bool _showStickyAmount = false;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.isEventExpenseOnly
        ? TransactionType.expense
        : widget.initialType;
    _amountController = TextEditingController();
    _amountFocusNode = FocusNode();
    _familyRepo = widget.familyRepository ?? HttpFamilyRepository();
    _categoryRepo = widget.categoryRepository ?? HttpCategoryRepository();
    _transactionRepo =
        widget.transactionRepository ?? HttpTransactionRepository();
    _dashboardRepo =
        widget.dashboardRepository ?? HttpDashboardRepository();
    _eventRepo = widget.eventRepository ?? HttpEventRepository();

    _scrollController.addListener(_onScroll);
    _depsFuture = _loadInitialDependencies();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _amountFocusNode.requestFocus();
      }
    });
  }

  Future<_AddScreenDependencies> _loadInitialDependencies() async {
    final results = await Future.wait([
      _familyRepo
          .getFamilyMembers()
          .catchError((_) => widget.repository.getFamilyMembers()),
      _eventRepo
          .getEvents(status: 'ACTIVE')
          .catchError((_) => <Map<String, dynamic>>[]),
      _categoryRepo
          .getCategories()
          .catchError((_) => TransactionCategory.defaultCategories),
      _dashboardRepo
          .getActiveConjoinedEvent()
          .catchError((_) => null),
    ]);

    final members = (results[0] as List<FamilyMember>?) ?? [];
    final rawEvents =
        (results[1] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
    List<ConjoinedEventSummary> events = rawEvents
        .map((e) => ConjoinedEventSummary.fromApiResponse(e))
        .toList();

    final fallbackEvent = results[3] as ConjoinedEventSummary?;
    if (events.isEmpty && fallbackEvent != null) {
      events = [fallbackEvent];
    }

    final categories =
        (results[2] as List<TransactionCategory>?) ?? TransactionCategory.defaultCategories;

    _members = members;
    _events = events;
    _allCategories = categories;

    if (widget.initialEventId != null) {
      _selectedEvent = events.cast<ConjoinedEventSummary?>().firstWhere(
            (e) => e?.id == widget.initialEventId,
            orElse: () => events.isNotEmpty ? events.first : null,
          );
    } else if (events.isNotEmpty && _selectedEvent == null) {
      _selectedEvent = events.first;
    }

    if (_selectedPayerId == null && members.isNotEmpty) {
      _selectedPayerId = members.first.id;
    }

    _syncSelectedCategoryForCurrentType();

    return _AddScreenDependencies(
      members: members,
      events: events,
      categories: categories,
    );
  }

  void _syncSelectedCategoryForCurrentType() {
    final targetTypeStr =
        _selectedType == TransactionType.expense ? 'EXPENSE' : 'INCOME';
    final matching = _allCategories
        .where((c) => c.type.toUpperCase() == targetTypeStr)
        .toList();

    if (matching.isEmpty) {
      final fallback = TransactionCategory.defaultCategories
          .where((c) => c.type.toUpperCase() == targetTypeStr)
          .toList();
      if (fallback.isNotEmpty) {
        _selectedCategoryId = fallback.first.id;
      }
      return;
    }

    final exists = matching.any((c) => c.id == _selectedCategoryId);
    if (!exists) {
      _selectedCategoryId = matching.first.id;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _amountFocusNode.dispose();
    _titleController.dispose();
    _notesController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final shouldShow =
        _scrollController.hasClients && _scrollController.offset > 170;
    if (shouldShow != _showStickyAmount) {
      setState(() => _showStickyAmount = shouldShow);
    }
  }

  void _handleClear() {
    _amountController.clear();
    setState(() {});
  }

  void _handlePresetAdd(double val) {
    final cur = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final next = cur + val;
    final formatted =
        (next % 1 == 0) ? next.toInt().toString() : next.toStringAsFixed(2);
    _amountController.text = formatted;
    _amountController.selection = TextSelection.fromPosition(
      TextPosition(offset: _amountController.text.length),
    );
    setState(() {});
  }

  Future<void> _recordTransaction() async {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter an amount greater than ₹0'),
          backgroundColor: AppColors.of(context).dangerCoral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    if (_selectedCategoryId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a category'),
          backgroundColor: AppColors.of(context).dangerCoral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    String payerId = _selectedPayerId ?? '';
    if (payerId.isEmpty && _members.isNotEmpty) {
      payerId = _members.first.id;
    }
    if (payerId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No member selected'),
          backgroundColor: AppColors.of(context).dangerCoral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    if (widget.isEventExpenseOnly) {
      if (_selectedEvent == null && widget.initialEventId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please select or create an active event pool to log event expenses.'),
            backgroundColor: AppColors.of(context).dangerCoral,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        return;
      }
    }

    // Resolve transaction title
    String title = _titleController.text.trim();
    if (title.isEmpty) {
      final selectedCat = _allCategories.firstWhere(
        (c) => c.id == _selectedCategoryId,
        orElse: () => TransactionCategory(
          id: _selectedCategoryId,
          name: _selectedType == TransactionType.expense ? 'Expense' : 'Income',
          icon: Icons.receipt_long_outlined,
          iconColor: _selectedType == TransactionType.expense
              ? AppColors.primaryFixed
              : AppColors.of(context).tertiaryFixed,
        ),
      );
      title = selectedCat.name;
    }

    setState(() => _isSubmitting = true);

    try {
      final isExpense = _selectedType == TransactionType.expense;
      final typeStr = isExpense ? 'EXPENSE' : 'INCOME';
      final uuidRegex = RegExp(
          r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$');

      final beneficiaryId =
          (uuidRegex.hasMatch(_selectedBeneficiaryMemberId ?? ''))
              ? _selectedBeneficiaryMemberId
              : null;

      final candidateEventId = _selectedEvent?.id ?? widget.initialEventId;
      final eventId = isExpense &&
              widget.isEventExpenseOnly &&
              candidateEventId != null &&
              uuidRegex.hasMatch(candidateEventId)
          ? candidateEventId
          : null;

      await _transactionRepo.createTransaction(
        type: typeStr,
        amount: amount,
        title: title,
        categoryId: _selectedCategoryId,
        paidByMemberId: payerId,
        beneficiaryMemberId: beneficiaryId,
        eventId: eventId,
        transactionDate: DateTime.now(),
        paymentMode: 'UPI',
        notes: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
      );

      if (!mounted) return;

      final accentColor = widget.isEventExpenseOnly
          ? AppColors.of(context).secondary
          : (isExpense ? AppColors.primaryFixed : AppColors.of(context).tertiaryFixed);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle_rounded,
                  color: AppColors.of(context).canvasBase, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$title (₹${amount.toStringAsFixed(2)}) recorded successfully!',
                  style: TextStyle(
                      color: AppColors.of(context).canvasBase, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          backgroundColor: accentColor,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );

      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to record transaction: $e'),
          backgroundColor: AppColors.of(context).dangerCoral,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final topOffset = topPadding + 36.0;
    final bottomInset = mediaQuery.viewInsets.bottom;
    final systemBottomPadding = mediaQuery.viewPadding.bottom > 0
        ? mediaQuery.viewPadding.bottom
        : mediaQuery.padding.bottom;

    final isExpense = _selectedType == TransactionType.expense;
    final accentColor = widget.isEventExpenseOnly
        ? AppColors.of(context).secondary
        : (isExpense ? AppColors.primaryFixed : AppColors.of(context).tertiaryFixed);

    return Padding(
      padding: EdgeInsets.only(top: topOffset, bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.of(context).canvasBase,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black,
              blurRadius: 24,
              offset: Offset(0, -6),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: bottomInset > 0 ? 0 : systemBottomPadding,
          ),
          child: Column(
            children: [
            // Drag Handle & Top Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                children: [
                  // Modal Drag Handle
                  Container(
                    width: 44,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: AppColors.of(context).surface03,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                  SizedBox(height: 12),

                  // Bar Row: Dot + Title + Close Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: accentColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: accentColor.withValues(alpha: 0.8),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 8),
                          Text(
                            widget.isEventExpenseOnly
                                ? 'Add Event Expense'
                                : (isExpense ? 'Add Expense' : 'Add Income'),
                            style: AppTypography.headlineSm(
                              color: AppColors.of(context).textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: AppColors.of(context).textMuted,
                          size: 20,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.of(context).surface02,
                          padding: const EdgeInsets.all(6),
                          minimumSize: const Size(32, 32),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Scrollable Form Content with Floating Sticky Amount Bar
            Expanded(
              child: FutureBuilder<_AddScreenDependencies>(
                future: _depsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(color: accentColor),
                    );
                  }

                  final deps = snapshot.data ??
                      _AddScreenDependencies(
                        members: _members,
                        events: _events,
                        categories: _allCategories,
                      );

                  final targetTypeStr = isExpense ? 'EXPENSE' : 'INCOME';
                  final currentCategories = deps.categories
                      .where((c) => c.type.toUpperCase() == targetTypeStr)
                      .toList();

                  return Stack(
                    children: [
                      SingleChildScrollView(
                        controller: _scrollController,
                        physics: const ClampingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        child: Column(
                          children: [
                            // 1. Segmented Expense / Income Switch (Hidden for Event Expense)
                            if (!widget.isEventExpenseOnly) ...[
                              TransactionTypeSegmentedSwitch(
                                selectedType: _selectedType,
                                onTypeChanged: (type) {
                                  setState(() {
                                    _selectedType = type;
                                    _syncSelectedCategoryForCurrentType();
                                  });
                                },
                              ),
                              SizedBox(height: 14),
                            ],

                            // 2. Transaction Value Display & Quick Presets
                            AmountKeypadDisplay(
                              controller: _amountController,
                              focusNode: _amountFocusNode,
                              onPresetAdd: _handlePresetAdd,
                              onClear: _handleClear,
                              onChanged: (_) => setState(() {}),
                            ),

                            SizedBox(height: 14),

                            // Optional Title / Merchant note input
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.of(context).surface01,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: AppColors.of(context).ghostBorder, width: 1),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 2),
                              child: TextField(
                                controller: _titleController,
                                style: AppTypography.labelMd(
                                    color: AppColors.of(context).textPrimary),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  hintText: isExpense
                                      ? 'Optional title / note (e.g. Swiggy, Fuel)'
                                      : 'Optional title / note (e.g. Salary, Client Payout, Bonus)',
                                  hintStyle: AppTypography.bodySm(
                                      color: AppColors.of(context).textMuted),
                                  icon: Icon(
                                    Icons.edit_note_rounded,
                                    color: AppColors.of(context).textMuted,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: 16),

                            // 3. Paid By / Income By Selector (Dynamic members & contextual labels)
                            PaidByPayerSelector(
                              members: deps.members,
                              selectedMemberId: _selectedPayerId ??
                                  (deps.members.isNotEmpty
                                      ? deps.members.first.id
                                      : ''),
                              onSelected: (id) =>
                                  setState(() => _selectedPayerId = id),
                              title: isExpense ? 'Paid By' : 'Income By',
                              subtitle: isExpense
                                  ? 'Family Account'
                                  : 'Inflow Source',
                              activeColor: accentColor,
                            ),

                            SizedBox(height: 16),

                            // 4. Spent For / Income For (Whom?) Chips (Dynamic members & contextual labels)
                            BeneficiaryChipSelector(
                              members: deps.members,
                              selectedBeneficiaryMemberId:
                                  _selectedBeneficiaryMemberId,
                              onSelected: (id) => setState(
                                  () => _selectedBeneficiaryMemberId = id),
                              title: isExpense
                                  ? 'Spent For (Whom?)'
                                  : 'Income For (Whom?)',
                              subtitle:
                                  isExpense ? 'Full Share' : 'Family Inflow',
                              activeColor: accentColor,
                            ),

                            SizedBox(height: 16),

                            // 5. Category Selector Grid (Dynamic categories from API)
                            CategorySelectorGrid(
                              categories: currentCategories,
                              selectedCategoryId: _selectedCategoryId,
                              onSelected: (catId) =>
                                  setState(() => _selectedCategoryId = catId),
                              activeColor: accentColor,
                            ),

                            // 6. Conjoined Event Tag Card (Only for Event Expense mode)
                            if (widget.isEventExpenseOnly && deps.events.isNotEmpty) ...[
                              SizedBox(height: 16),
                              ConjoinedEventTagCard(
                                events: deps.events,
                                selectedEvent: _selectedEvent ?? deps.events.firstOrNull,
                                isTagged: true,
                                isMandatory: true,
                                onToggle: null,
                                onEventSelected: (ev) =>
                                    setState(() => _selectedEvent = ev),
                              ),
                            ],

                            SizedBox(height: 20),

                            // 7. Record Transaction Primary Action Button
                            InkWell(
                              onTap: _isSubmitting ? null : _recordTransaction,
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                decoration: BoxDecoration(
                                  color: accentColor,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: accentColor.withValues(alpha: 0.28),
                                      blurRadius: 28,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Builder(
                                    builder: (context) {
                                      final isLight = Theme.of(context).brightness == Brightness.light;
                                      final ctaFgColor = (isLight && accentColor == AppColors.primaryFixed)
                                          ? const Color(0xFF0F172A)
                                          : AppColors.of(context).canvasBase;
                                      return _isSubmitting
                                          ? SizedBox(
                                              width: 22,
                                              height: 22,
                                              child: CircularProgressIndicator(
                                                color: ctaFgColor,
                                                strokeWidth: 2.5,
                                              ),
                                            )
                                          : Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  widget.isEventExpenseOnly
                                                      ? 'Record Event Expense'
                                                      : (isExpense
                                                          ? 'Record Expense'
                                                          : 'Record Income'),
                                                  style: AppTypography.headlineSm(
                                                    color: ctaFgColor,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Icon(
                                                  Icons.arrow_forward_rounded,
                                                  color: ctaFgColor,
                                                  size: 20,
                                                ),
                                              ],
                                            );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Floating Sticky Amount Banner
                      Positioned(
                        top: 0,
                        left: 16,
                        right: 16,
                        child: AnimatedCrossFade(
                          duration: const Duration(milliseconds: 200),
                          crossFadeState: _showStickyAmount
                              ? CrossFadeState.showSecond
                              : CrossFadeState.showFirst,
                          firstChild: SizedBox(
                              width: double.infinity, height: 0),
                          secondChild: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.of(context).surface01,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: accentColor.withValues(alpha: 0.35),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: widget.isEventExpenseOnly
                                            ? AppColors.of(context).secondary
                                                .withValues(alpha: 0.15)
                                            : (isExpense
                                                ? AppColors.primaryFixed
                                                    .withValues(alpha: 0.15)
                                                : AppColors.of(context).tertiaryFixed
                                                    .withValues(alpha: 0.15)),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        widget.isEventExpenseOnly
                                            ? 'EVENT EXPENSE'
                                            : (isExpense
                                                ? 'EXPENSE'
                                                : 'INCOME'),
                                        style: AppTypography.labelSm(
                                          color: accentColor,
                                          fontWeight: FontWeight.w800,
                                        ).copyWith(fontSize: 9),
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      '₹${_amountController.text.trim().isEmpty ? '0.00' : _amountController.text.trim()}',
                                      style: AppTypography.headlineSm(
                                        color: AppColors.of(context).textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ).copyWith(fontSize: 18),
                                    ),
                                  ],
                                ),
                                InkWell(
                                  onTap: () {
                                    _scrollController.animateTo(
                                      0,
                                      duration:
                                          const Duration(milliseconds: 300),
                                      curve: Curves.easeOutCubic,
                                    );
                                  },
                                  child: Text(
                                    'Edit Value',
                                    style: AppTypography.labelSm(
                                      color: AppColors.of(context).textMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _AddScreenDependencies {
  final List<FamilyMember> members;
  final List<ConjoinedEventSummary> events;
  final List<TransactionCategory> categories;

  _AddScreenDependencies({
    required this.members,
    required this.events,
    required this.categories,
  });
}
