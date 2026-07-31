import 'package:flutter/material.dart';

import '../ads/ad_policy.dart';
import '../ads/ad_service.dart';
import '../ads/native_ad_widget.dart';
import '../config/app_preferences.dart';
import '../config/flavor_config.dart';
import '../config/locale_manager.dart';
import '../config/theme_manager.dart';
import '../data/contacts/contacts_service.dart';
import '../l10n/generated/app_localizations.dart';
import '../widgets/app_footer.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _contactsSync = AppPreferences.contactsSync;
  bool _syncing = false;
  bool _privacyOptionsRequired = false;

  /// Whether a contacts sync completed this visit, so the caller knows to
  /// reload — but only once we actually leave, not the instant sync finishes.
  bool _contactsSynced = false;

  @override
  void initState() {
    super.initState();
    _checkPrivacyOptions();
  }

  Future<void> _checkPrivacyOptions() async {
    final required = await AdService.instance.isPrivacyOptionsRequired();
    if (!mounted) return;
    setState(() => _privacyOptionsRequired = required);
  }

  Future<void> _setContactsSync(bool enabled) async {
    if (!enabled) {
      await AppPreferences.setContactsSync(false);
      setState(() => _contactsSync = false);
      return;
    }

    // Play policy: the prominent disclosure must come before the system
    // prompt, and only the first time.
    if (!AppPreferences.contactsDisclosureShown) {
      final accepted = await _showDisclosure();
      if (accepted != true) return;
      await AppPreferences.setContactsDisclosureShown(true);
    }

    final outcome = await contactsService.ensureReadPermission();
    if (!mounted) return;

    switch (outcome) {
      case PermissionOutcome.granted:
        await AppPreferences.setContactsSync(true);
        if (!mounted) return;
        setState(() => _contactsSync = true);
        await _syncNow();
      case PermissionOutcome.permanentlyDenied:
        await _showPermanentlyDenied();
      case PermissionOutcome.denied:
        break; // The app stays fully usable without contacts.
    }
  }

  Future<bool?> _showDisclosure() {
    final l10n = AppL10n.of(context);
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.contactsDisclosureTitle),
        content: Text(l10n.contactsDisclosureBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.contactsDisclosureDeny),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.contactsDisclosureAllow),
          ),
        ],
      ),
    );
  }

  Future<void> _showPermanentlyDenied() {
    final l10n = AppL10n.of(context);
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.contactsDeniedTitle),
        content: Text(l10n.contactsDeniedBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              contactsService.openSettings();
            },
            child: Text(l10n.commonOpenSettings),
          ),
        ],
      ),
    );
  }

  Future<void> _syncNow() async {
    if (_syncing) return;
    setState(() => _syncing = true);

    final l10n = AppL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final updated = await contactsService.refreshLabelsFromContacts();

    if (!mounted) return;
    setState(() {
      _syncing = false;
      _contactsSynced = true;
    });
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.settingsContactsSynced(updated))),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);

    return PopScope(
      // Report back whether a sync happened, so the tab that opened Settings
      // knows to reload rather than showing stale contact-derived labels
      // until the next manual pull-to-refresh.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_contactsSynced);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              if (AdPolicy.nativeOnSettings)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: NativeAdWidget(adUnitId: AppConfig.nativeAdUnitId),
                ),
              AppBar(title: Text(l10n.settingsTitle)),
              Expanded(child: _buildList(l10n)),
              const AppFooter(padding: EdgeInsets.symmetric(vertical: 16)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(AppL10n l10n) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _SectionLabel(l10n.settingsAppearance),
        Card(
          child: ListenableBuilder(
            listenable: themeManager,
            builder: (context, _) {
              return ListTile(
                leading: const Icon(Icons.dark_mode_outlined),
                title: Text(l10n.settingsTheme),
                subtitle: Text(switch (themeManager.mode) {
                  ThemeMode.system => l10n.themeSystemSubtitle,
                  ThemeMode.light => l10n.themeLight,
                  ThemeMode.dark => l10n.themeDark,
                }),
                trailing: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: const Icon(
                        Icons.brightness_auto_outlined,
                        size: 18,
                      ),
                      tooltip: l10n.themeSystem,
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: const Icon(Icons.light_mode_outlined, size: 18),
                      tooltip: l10n.themeLight,
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: const Icon(Icons.dark_mode_outlined, size: 18),
                      tooltip: l10n.themeDark,
                    ),
                  ],
                  selected: {themeManager.mode},
                  onSelectionChanged: (selection) =>
                      themeManager.setMode(selection.first),
                ),
              );
            },
          ),
        ),

        _SectionLabel(l10n.settingsGeneral),
        Card(
          child: Column(
            children: [
              ListenableBuilder(
                listenable: localeManager,
                builder: (context, _) {
                  // Null = follow the system, represented by an empty string
                  // because DropdownButton cannot key on null.
                  final value = localeManager.locale?.languageCode ?? '';
                  return ListTile(
                    leading: const Icon(Icons.language_outlined),
                    title: Text(l10n.settingsLanguage),
                    trailing: DropdownButton<String>(
                      value: value,
                      underline: const SizedBox.shrink(),
                      items: [
                        DropdownMenuItem(
                          value: '',
                          child: Text(l10n.langSystem),
                        ),
                        DropdownMenuItem(value: 'en', child: Text(l10n.langEn)),
                        DropdownMenuItem(value: 'id', child: Text(l10n.langId)),
                      ],
                      onChanged: (code) {
                        localeManager.setLocale(
                          code == null || code.isEmpty ? null : Locale(code),
                        );
                      },
                    ),
                  );
                },
              ),
              const Divider(),
              SwitchListTile(
                secondary: const Icon(Icons.contacts_outlined),
                title: Text(l10n.settingsContactsSync),
                subtitle: Text(l10n.settingsContactsSyncSubtitle),
                value: _contactsSync,
                onChanged: _setContactsSync,
              ),
              if (_contactsSync)
                ListTile(
                  leading: const Icon(Icons.sync_rounded),
                  title: Text(l10n.settingsContactsSyncNow),
                  trailing: _syncing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right_rounded),
                  onTap: _syncing ? null : _syncNow,
                ),
            ],
          ),
        ),

        // Only meaningful where UMP requires it, i.e. EEA users.
        if (_privacyOptionsRequired) ...[
          _SectionLabel(l10n.settingsPrivacy),
          Card(
            child: ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(l10n.settingsPrivacyOptions),
              subtitle: Text(l10n.settingsPrivacyOptionsSubtitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                AdService.instance.showPrivacyOptionsForm((_) {
                  _checkPrivacyOptions();
                });
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
