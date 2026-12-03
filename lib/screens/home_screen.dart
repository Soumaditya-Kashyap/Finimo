import 'package:flutter/material.dart';
import '../models/conjoined_event_summary.dart';
import '../models/family_member.dart';
import '../models/home_dashboard_data.dart';
import '../models/transaction_item.dart';
import '../services/category_repository.dart';
import '../services/dashboard_repository.dart';
import '../services/event_repository.dart';
import '../services/family_repository.dart';
import '../services/home_repository.dart';
import '../services/transaction_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/active_events_carousel.dart';
import '../widgets/create_event_sheet.dart';
import '../widgets/family_orbit_selector.dart';
import '../widgets/finimo_app_bar.dart';
import '../widgets/liquidity_hero_card.dart';
import '../widgets/quick_action_grid.dart';
import '../widgets/recent_flows_section.dart';
import 'add_expense_income_screen.dart';
import 'conjoined_event_detail_screen.dart';
import 'insurance_vault_screen.dart';
import 'user_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final HomeRepository repository;
  final DashboardRepository? dashboardRepository;
  final FamilyRepository? familyRepository;
  final TransactionRepository? transactionRepository;
  final CategoryRepository? categoryRepository;
  final EventRepository? eventRepository;
  final VoidCallback? onSeeLedgerTap;
  final bool isActive;

  const HomeScreen({
    super.key,
    required this.repository,
    this.dashboardRepository,
    this.familyRepository,
    this.transactionRepository,
    this.categoryRepository,
    this.eventRepository,
    this.onSeeLedgerTap,
    this.isActive = true,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final DashboardRepository _dashboardRepo;
  late final FamilyRepository _familyRepo;
  late final TransactionRepository _transactionRepo;
  late final CategoryRepository _categoryRepo;
  late final EventRepository _eventRepo;

  late Future<_HomeScreenData> _futureData;
  _HomeScreenData? _lastLoadedData;
  String _selectedFamilyScope = 'Family (All)';
  String? _selectedMemberId;
  bool _isCheckingEvents = false;

  @override
  void initState() {
    super.initState();
    _dashboardRepo =
        widget.dashboardRepository ?? HttpDashboardRepository();
    _familyRepo = widget.familyRepository ?? HttpFamilyRepository();
    _transactionRepo =
        widget.transactionRepository ?? HttpTransactionRepository();
    _categoryRepo =
        widget.categoryRepository ?? HttpCategoryRepository();
    _eventRepo =
        widget.eventRepository ?? HttpEventRepository();
    _loadData();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _loadData(selectedMemberId: _selectedMemberId);
    }
  }

  void _loadData({String? selectedMemberId}) {
    setState(() {
      _futureData = Future.wait([
        _familyRepo.getFamilyMembers().catchError((_) async {
          if (_lastLoadedData != null && _lastLoadedData!.members.isNotEmpty) {
            return _lastLoadedData!.members;
          }
          return widget.repository.getFamilyMembers();
        }),
        _dashboardRepo
            .getDashboardMetrics(memberId: selectedMemberId)
            .catchError((_) async {
          if (_lastLoadedData != null) {
            return _lastLoadedData!.dashboard;
          }
          return widget.repository.getDashboardMetrics();
        }),
        _eventRepo.getEvents(status: 'ACTIVE').then((list) {
          return list
              .map((e) => ConjoinedEventSummary.fromJson(e))
              .toList();
        }).catchError((_) async {
          if (_lastLoadedData != null) {
            return _lastLoadedData!.activeEvents;
          }
          final fallback = await widget.repository.getActiveConjoinedEvent();
          return [fallback];
        }),
        _transactionRepo
            .getRecentTransactions(limit: 5, memberId: selectedMemberId)
            .catchError((_) async {
          if (_lastLoadedData != null) {
            return _lastLoadedData!.recentFlows;
          }
          return widget.repository.getRecentFlows();
        }),
      ]).then((results) {
        final data = _HomeScreenData(
          members: results[0] as List<FamilyMember>,
          dashboard: results[1] as HomeDashboardData,
          activeEvents: results[2] as List<ConjoinedEventSummary>,
          recentFlows: results[3] as List<TransactionItem>,
        );
        _lastLoadedData = data;
        return data;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.of(context).canvasBase,
      appBar: FinimoAppBar(
        onNotificationTap: () {
          // Future notification tray
        },
        onProfileTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (ctx) =>
                  UserProfileScreen(repository: widget.repository),
            ),
          );
          if (mounted) _loadData(selectedMemberId: _selectedMemberId);
        },
      ),
      body: FutureBuilder<_HomeScreenData>(
        future: _futureData,
        initialData: _lastLoadedData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryFixed,
              ),
            );
          }

          if (snapshot.hasError && snapshot.data == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Error loading dashboard: ${snapshot.error}',
                    style: TextStyle(color: AppColors.of(context).dangerCoral),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () =>
                        _loadData(selectedMemberId: _selectedMemberId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryFixed,
                      foregroundColor: Colors.black,
                    ),
                    child: Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data!;

          return RefreshIndicator(
            color: AppColors.primaryFixed,
            backgroundColor: AppColors.of(context).surface01,
            onRefresh: () async {
              _loadData(selectedMemberId: _selectedMemberId);
              await _futureData;
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Simplified Family / You / Others Toggle Bar
                  FamilyOrbitSelector(
                    members: data.members,
                    selectedLabel: _selectedFamilyScope,
                    selectedMemberId: _selectedMemberId,
                    onScopeChanged: (member) {
                      setState(() {
                        if (member == null) {
                          _selectedFamilyScope = 'Family (All)';
                          _selectedMemberId = null;
                        } else {
                          _selectedFamilyScope = member.name;
                          _selectedMemberId = member.id;
                        }
                      });
                      _loadData(selectedMemberId: _selectedMemberId);
                    },
                    onTap: () {
                      FamilyMember? selfMember;
                      for (final m in data.members) {
                        if (m.relationType == MemberRelation.self) {
                          selfMember = m;
                          break;
                        }
                      }
                      selfMember ??=
                          data.members.isNotEmpty ? data.members.first : null;
                      final others = selfMember == null
                          ? <FamilyMember>[]
                          : data.members
                              .where((m) => m.id != selfMember!.id)
                              .toList();
                      _showFamilySelectorSheet(others);
                    },
                  ),

                  const SizedBox(height: 18),

                  // 2. Consolidated Liquid Cash Hero Card
                  LiquidityHeroCard(
                    data: data.dashboard,
                  ),

                  const SizedBox(height: 18),

                  // 3. Quick Action Grid (Expense, Income, Event Bill, Policy)
                  QuickActionGrid(
                    isEventLoading: _isCheckingEvents,
                    onExpenseTap: () async {
                      final result = await AddExpenseIncomeScreen.show(
                        context,
                        repository: widget.repository,
                        familyRepository: _familyRepo,
                        categoryRepository: _categoryRepo,
                        transactionRepository: _transactionRepo,
                        dashboardRepository: _dashboardRepo,
                        eventRepository: _eventRepo,
                        initialType: TransactionType.expense,
                      );
                      if (result == true && mounted) {
                        _loadData(selectedMemberId: _selectedMemberId);
                      }
                    },
                    onIncomeTap: () async {
                      final result = await AddExpenseIncomeScreen.show(
                        context,
                        repository: widget.repository,
                        familyRepository: _familyRepo,
                        categoryRepository: _categoryRepo,
                        transactionRepository: _transactionRepo,
                        dashboardRepository: _dashboardRepo,
                        eventRepository: _eventRepo,
                        initialType: TransactionType.income,
                      );
                      if (result == true && mounted) {
                        _loadData(selectedMemberId: _selectedMemberId);
                      }
                    },
                    onEventBillTap: _handleEventExpenseTap,
                    onPolicyTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (ctx) => InsuranceVaultScreen(
                            repository: widget.repository,
                            familyRepository: _familyRepo,
                          ),
                        ),
                      );
                      if (mounted) {
                        _loadData(selectedMemberId: _selectedMemberId);
                      }
                    },
                  ),

                  const SizedBox(height: 18),

                  // 4. Conjoined Sinking Fund Carousel
                  ActiveEventsCarousel(
                    events: data.activeEvents,
                    onBreakdownTap: (event) async {
                      final result = await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (ctx) => ConjoinedEventDetailScreen(
                            repository: widget.repository,
                            eventId: event.id,
                            eventTitle: event.title,
                            backLabel: 'Home',
                          ),
                        ),
                      );
                      if (result == true && mounted) {
                        _loadData(selectedMemberId: _selectedMemberId);
                      }
                    },
                  ),

                  const SizedBox(height: 22),

                  // 5. Recent Flows Ledger Feed
                  RecentFlowsSection(
                    items: data.recentFlows,
                    onSeeLedgerTap: widget.onSeeLedgerTap,
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showFamilySelectorSheet(List<FamilyMember> members) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.of(context).surface01,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final systemBottom = MediaQuery.viewPaddingOf(ctx).bottom > 0
            ? MediaQuery.viewPaddingOf(ctx).bottom
            : MediaQuery.paddingOf(ctx).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 20 + systemBottom),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Whose View?',
                  style: TextStyle(
                    color: AppColors.of(context).textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppColors.of(context).surface03,
                    child: Icon(Icons.group, color: AppColors.primaryFixed),
                  ),
                  title: Text(
                    'Family (All)',
                    style: TextStyle(color: AppColors.of(context).textPrimary),
                  ),
                  trailing: _selectedFamilyScope == 'Family (All)'
                      ? Icon(Icons.check, color: AppColors.primaryFixed)
                      : null,
                  onTap: () {
                    setState(() {
                      _selectedFamilyScope = 'Family (All)';
                      _selectedMemberId = null;
                    });
                    Navigator.pop(ctx);
                    _loadData(selectedMemberId: null);
                  },
                ),
                ...members.map(
                  (m) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: AppColors.of(context).surface02,
                      child: Text(
                        m.initial,
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      m.name,
                      style: TextStyle(color: AppColors.of(context).textPrimary),
                    ),
                    subtitle: Text(
                      m.relationType.name.toUpperCase(),
                      style: TextStyle(
                          color: AppColors.of(context).textMuted, fontSize: 11),
                    ),
                    trailing: _selectedFamilyScope == m.name
                        ? Icon(Icons.check, color: AppColors.primaryFixed)
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedFamilyScope = m.name;
                        _selectedMemberId = m.id;
                      });
                      Navigator.pop(ctx);
                      _loadData(selectedMemberId: m.id);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleEventExpenseTap() async {
    if (_isCheckingEvents) return;
    setState(() => _isCheckingEvents = true);
    try {
      final activeEvents = await _eventRepo.getEvents(status: 'ACTIVE');
      if (!mounted) return;
      if (activeEvents.isNotEmpty) {
        await _openAddEventExpenseSheet();
      } else {
        await _showNoActiveEventsSheet();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not check active events. Please try again.'),
          backgroundColor: AppColors.of(context).dangerCoral,
        ),
      );
    } finally {
      if (mounted) setState(() => _isCheckingEvents = false);
    }
  }

  Future<void> _openAddEventExpenseSheet({String? initialEventId}) async {
    final result = await AddExpenseIncomeScreen.show(
      context,
      repository: widget.repository,
      familyRepository: _familyRepo,
      categoryRepository: _categoryRepo,
      transactionRepository: _transactionRepo,
      dashboardRepository: _dashboardRepo,
      eventRepository: _eventRepo,
      initialType: TransactionType.expense,
      initialEventId: initialEventId,
      isEventExpenseOnly: true,
    );
    if (result == true && mounted) {
      _loadData(selectedMemberId: _selectedMemberId);
    }
  }

  Future<void> _showNoActiveEventsSheet() {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final isDark = Theme.of(sheetCtx).brightness == Brightness.dark;
        return Container(
          padding: EdgeInsets.fromLTRB(
            24,
            16,
            24,
            MediaQuery.paddingOf(sheetCtx).bottom + 24,
          ),
          decoration: BoxDecoration(
            color: AppColors.of(sheetCtx).surface01,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: AppColors.of(sheetCtx).ghostBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.of(sheetCtx).ghostBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.of(sheetCtx).purpleSubtle
                      : const Color(0xFFEDE9FE),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.celebration_rounded,
                  color: isDark
                      ? AppColors.of(sheetCtx).secondary
                      : const Color(0xFF7C3AED),
                  size: 26,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No Active Events',
                style: AppTypography.headlineSm(
                  color: AppColors.of(sheetCtx).textPrimary,
                  fontWeight: FontWeight.w700,
                ).copyWith(fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                "You don't have any active event yet. Create an event budget first to track event expenses.",
                textAlign: TextAlign.center,
                style: AppTypography.bodySm(
                  color: AppColors.of(sheetCtx).textMuted,
                ).copyWith(fontSize: 13),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    CreateEventSheet.show(
                      context,
                      eventRepository: _eventRepo,
                      onEventCreated: () async {
                        if (!mounted) return;
                        _loadData(selectedMemberId: _selectedMemberId);
                        try {
                          final updatedEvents =
                              await _eventRepo.getEvents(status: 'ACTIVE');
                          if (!mounted) return;
                          final newEventId = updatedEvents.isNotEmpty
                              ? updatedEvents.first['id']?.toString()
                              : null;
                          await _openAddEventExpenseSheet(
                            initialEventId: newEventId,
                          );
                        } catch (_) {}
                      },
                    );
                  },
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Create an Event'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeScreenData {
  final List<FamilyMember> members;
  final HomeDashboardData dashboard;
  final List<ConjoinedEventSummary> activeEvents;
  final List<TransactionItem> recentFlows;

  _HomeScreenData({
    required this.members,
    required this.dashboard,
    required this.activeEvents,
    required this.recentFlows,
  });
}
