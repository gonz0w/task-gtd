import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/providers/sync_providers.dart';
import 'package:task_gtd/core/sync/sync_orchestrator.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart';
import 'package:task_gtd/features/settings/presentation/widgets/about_tab.dart';
import 'package:task_gtd/features/settings/presentation/widgets/appearance_tab.dart';
import 'package:task_gtd/features/settings/presentation/widgets/sync_tab.dart';
import 'package:task_gtd/features/settings/presentation/widgets/workflow_tab.dart';

/// Consolidated settings page with horizontal tab bar.
///
/// Tab order (per CONTEXT.md): Workflow, Appearance, Sync, About.
/// Tab bar is sticky at top; only content area scrolls.
/// Title updates to "Settings — {active tab name}".
/// Remembers last visited tab across sessions.
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _initialTabLoaded = false;

  static const _tabLabels = ['Workflow', 'Appearance', 'Sync', 'About'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadLastTab();
  }

  Future<void> _loadLastTab() async {
    final repo = ref.read(settingsRepositoryProvider);
    final lastTab = await repo.getLastSettingsTab();
    if (lastTab != null && lastTab >= 0 && lastTab <= 3 && mounted) {
      _tabController.index = lastTab;
    }
    _initialTabLoaded = true;
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging && _initialTabLoaded) {
      ref
          .read(settingsRepositoryProvider)
          .setLastSettingsTab(_tabController.index);
    }
    // Trigger rebuild for title update
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: AnimatedBuilder(
          animation: _tabController,
          builder: (context, _) {
            return Text('Settings — ${_tabLabels[_tabController.index]}');
          },
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: _tabLabels.map((label) {
            if (label == 'Sync') {
              return Tab(
                child: _SyncTabLabel(label: label),
              );
            }
            return Tab(text: label);
          }).toList(),
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor: theme.textTheme.bodyMedium?.color
              ?.withValues(alpha: 0.6),
          indicatorColor: theme.colorScheme.primary,
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: TabBarView(
            controller: _tabController,
            children: const [
              WorkflowTab(),
              AppearanceTab(),
              SyncTab(),
              AboutTab(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows a coral error dot next to the Sync tab label when sync has errors.
class _SyncTabLabel extends ConsumerWidget {
  const _SyncTabLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncStatusAsync = ref.watch(syncStatusProvider);
    final hasError = syncStatusAsync.asData?.value == SyncStatus.error;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        if (hasError) ...[
          const SizedBox(width: 6),
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFFE57373), // coral error dot
              shape: BoxShape.circle,
            ),
          ),
        ],
      ],
    );
  }
}
