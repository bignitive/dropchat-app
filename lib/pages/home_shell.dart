import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ads/ad_policy.dart';
import '../ads/app_lifecycle_reactor.dart';
import '../ads/native_ad_widget.dart';
import '../config/flavor_config.dart';
import '../l10n/generated/app_localizations.dart';
import '../routes.dart';
import '../widgets/exit_confirm_dialog.dart';
import 'messages_tab.dart';
import 'numbers_tab.dart';

/// The app's root screen: two tabs plus the bottom navigation bar.
///
/// Reached via `pushReplacementNamed`, so this is the only route on the stack
/// and therefore the only place the exit prompt belongs.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _lifecycleReactor = AppLifecycleReactor();
  final _messagesKey = GlobalKey<MessagesTabState>();
  final _numbersKey = GlobalKey<NumbersTabState>();

  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _lifecycleReactor.start();
  }

  @override
  void dispose() {
    _lifecycleReactor.stop();
    super.dispose();
  }

  void _onTabChanged(int index) {
    if (index == _tabIndex) return;
    setState(() => _tabIndex = index);
    // A number gains messages by sending, and a message gains a "last sent to"
    // by the same act, so each tab can go stale while the other is in use.
    if (index == 0) {
      _messagesKey.currentState?.reload();
    } else {
      _numbersKey.currentState?.reload();
    }
  }

  Future<void> _handleBack() async {
    // Clear a transient UI state before navigating, and only offer to leave
    // once there is genuinely nothing left to back out of. Both tabs sit on
    // the same (only) route, so either one triggers the exit prompt directly
    // rather than requiring a detour through the other tab first.
    if (_messagesKey.currentState?.exitSelectionMode() ?? false) return;

    final shouldExit = await showExitConfirmDialog(context);
    if (shouldExit != true) return;

    // Android only. iOS has no back button to trigger this, and programmatic
    // termination is against App Store guideline 2.5.
    if (Platform.isAndroid) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        // SafeArea wraps the whole column, not just the ad: the ad collapses
        // to nothing when it fails to load, and padding attached to it alone
        // would leave a status-bar-sized gap above the app bar.
        body: SafeArea(
          bottom: false, // the nav bar below handles the bottom inset
          child: Column(
            children: [
              if (AdPolicy.nativeOnTabs)
                NativeAdWidget(adUnitId: AppConfig.nativeAdUnitId),
              // IndexedStack, not a swap: switching tabs keeps each list's
              // scroll position and avoids re-querying the database.
              Expanded(
                child: IndexedStack(
                  index: _tabIndex,
                  children: [
                    MessagesTab(key: _messagesKey),
                    NumbersTab(key: _numbersKey),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: _onTabChanged,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.chat_bubble_outline_rounded),
                selectedIcon: const Icon(Icons.chat_bubble_rounded),
                label: l10n.navMessages,
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                selectedIcon: const Icon(Icons.person_rounded),
                label: l10n.navNumbers,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared app bar action opening Settings, used by both tabs.
class SettingsAction extends StatelessWidget {
  const SettingsAction({super.key, this.onContactsSynced});

  /// Called when Settings reports a contacts sync happened, so the tab can
  /// reload — without this, a sync only shows up after a manual
  /// pull-to-refresh.
  final VoidCallback? onContactsSynced;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.settings_outlined),
      tooltip: AppL10n.of(context).commonSettings,
      onPressed: () async {
        final synced = await AppRoutes.openSettings(context);
        if (synced == true) onContactsSynced?.call();
      },
    );
  }
}
