import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/defaults.dart';
import '../../../core/theme/zebra_theme.dart';
import '../../../data/healthkit/health_kit_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/app_providers.dart';
import '../../../providers/auth_providers.dart';
import '../../../providers/cloud_sync_providers.dart';
import '../../../providers/locale_providers.dart';
import '../../../providers/text_scale_providers.dart';
import '../../widgets/section_card.dart';
import '../welcome/welcome_screen.dart';
import 'reminders_section.dart';
import '../sources/sources_screen.dart';
import 'share_zebraup_section.dart';
import 'plus_section.dart';

class SettingsTab extends ConsumerStatefulWidget {
  const SettingsTab({super.key});

  @override
  ConsumerState<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends ConsumerState<SettingsTab> {
  final _growthGoalController = TextEditingController();
  final _cautionController = TextEditingController();
  final _comfortController = TextEditingController();
  final _waterGoalController = TextEditingController();
  final _proteinGoalController = TextEditingController();
  final _sleepGoalController = TextEditingController();
  final _locationSearchController = TextEditingController();
  final _locationNameController = TextEditingController();
  final _latController = TextEditingController();
  final _lonController = TextEditingController();
  bool _loaded = false;
  bool _confirmDelete = false;
  bool _geocoding = false;
  bool _replaceOnImport = false;
  String? _statusMessage;

  @override
  void dispose() {
    _growthGoalController.dispose();
    _cautionController.dispose();
    _comfortController.dispose();
    _waterGoalController.dispose();
    _proteinGoalController.dispose();
    _sleepGoalController.dispose();
    _locationSearchController.dispose();
    _locationNameController.dispose();
    _latController.dispose();
    _lonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settingsAsync = ref.watch(settingsSnapshotProvider);

    return CupertinoPageScaffold(
      backgroundColor: ZebraColors.bg,
      navigationBar: CupertinoNavigationBar(
        middle: Text(l10n.settingsTabTitle),
        backgroundColor: ZebraColors.paper,
      ),
      child: SafeArea(
        child: settingsAsync.when(
          loading: () => const Center(child: CupertinoActivityIndicator()),
          error: (e, st) => Center(child: Text('$e')),
          data: (settings) {
            if (!_loaded) {
              _loaded = true;
              _growthGoalController.text = settings.growthGoalPct.toString();
              _cautionController.text = settings.cautionPct.toString();
              _comfortController.text = settings.comfortThreshold.toString();
              _waterGoalController.text = settings.waterGoalMl.toString();
              _proteinGoalController.text = settings.proteinGoalG.toString();
              _sleepGoalController.text = settings.sleepGoalHours.toString();
              _locationNameController.text = settings.locationName;
              _latController.text = settings.locationLat?.toString() ?? '';
              _lonController.text = settings.locationLon?.toString() ?? '';
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const _NameSection(),
                const _LanguageSection(),
                const _TextSizeSection(),
                const _ContrastSection(),
                SectionCard(
                  title: l10n.settingsTabGoalsTitle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _LabeledField(l10n.settingsTabGrowthGoalLabel, _growthGoalController),
                      _LabeledField(l10n.settingsTabCautionMultiplierLabel, _cautionController),
                      _LabeledField(l10n.settingsTabComfortThresholdLabel, _comfortController),
                      _LabeledField(l10n.settingsTabWaterGoalLabel, _waterGoalController),
                      _LabeledField(l10n.settingsTabProteinGoalLabel, _proteinGoalController),
                      _LabeledField(l10n.settingsTabSleepGoalLabel, _sleepGoalController),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: CupertinoButton(
                          color: ZebraColors.brandTeal,
                          onPressed: _saveGoals,
                          child: Text(l10n.commonSaveButton,
                              style: TextStyle(color: ZebraColors.onColor)),
                        ),
                      ),
                    ],
                  ),
                ),
                SectionCard(
                  title: l10n.settingsTabLocationTitle,
                  caption: l10n.settingsTabLocationCaption,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: CupertinoTextField(
                              controller: _locationSearchController,
                              placeholder: l10n.settingsTabLocationSearchPlaceholder,
                            ),
                          ),
                          const SizedBox(width: 8),
                          CupertinoButton(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            color: ZebraColors.brandTeal,
                            onPressed: _geocoding ? null : _searchLocation,
                            child: _geocoding
                                ? const CupertinoActivityIndicator()
                                : Text(l10n.settingsTabLocationSearchButton,
                                    style: TextStyle(color: ZebraColors.onColor)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(l10n.settingsTabLocationManualHint,
                          style: TextStyle(fontSize: 11.5, color: ZebraColors.secondaryText)),
                      const SizedBox(height: 6),
                      _LabeledField(l10n.settingsTabLocationNameLabel, _locationNameController,
                          numeric: false),
                      _LabeledField(l10n.settingsTabLatitudeLabel, _latController),
                      _LabeledField(l10n.settingsTabLongitudeLabel, _lonController),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: CupertinoButton(
                          color: ZebraColors.teal,
                          onPressed: _saveLocation,
                          child: Text(l10n.settingsTabSaveLocationButton,
                              style: TextStyle(color: ZebraColors.onColor)),
                        ),
                      ),
                    ],
                  ),
                ),
                const _HealthKitSection(),
                const RemindersSection(),
                const ShareZebraUpSection(),
                const _CloudSyncSection(),
                const PlusSection(),
                const _AboutSection(),
                SectionCard(
                  title: l10n.settingsTabAppLockTitle,
                  child: SizedBox(
                    width: double.infinity,
                    child: CupertinoButton(
                      color: ZebraColors.cardBorder,
                      // Settings is pushed above the auth gate, so pop back
                      // to it first or the lock screen stays hidden behind.
                      onPressed: () {
                        Navigator.of(context).popUntil((route) => route.isFirst);
                        ref.read(authProvider.notifier).lock();
                      },
                      child: Text(l10n.settingsTabLockNowButton,
                          style: TextStyle(color: ZebraColors.black)),
                    ),
                  ),
                ),
                SectionCard(
                  title: l10n.settingsTabDataOwnershipTitle,
                  caption: l10n.settingsTabDataOwnershipCaption,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: CupertinoButton(
                          color: ZebraColors.brandTeal,
                          onPressed: _exportJson,
                          child: Text(l10n.settingsTabExportJsonButton,
                              style: TextStyle(color: ZebraColors.onColor)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _replaceOnImport
                                  ? l10n.settingsTabImportModeReplace
                                  : l10n.settingsTabImportModeMerge,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                          CupertinoSwitch(
                            value: _replaceOnImport,
                            onChanged: (v) => setState(() => _replaceOnImport = v),
                          ),
                        ],
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: CupertinoButton(
                          color: ZebraColors.teal,
                          onPressed: _importJson,
                          child: Text(l10n.settingsTabImportJsonButton,
                              style: TextStyle(color: ZebraColors.onColor)),
                        ),
                      ),
                      if (_statusMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(_statusMessage!,
                            style: TextStyle(fontSize: 12, color: ZebraColors.secondaryText)),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.settingsTabDeleteLoggedDataLabel,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                          CupertinoSwitch(
                            value: _confirmDelete,
                            onChanged: (v) => setState(() => _confirmDelete = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: CupertinoButton(
                          color: _confirmDelete
                              ? ZebraColors.danger
                              : ZebraColors.cardBorder,
                          onPressed: _confirmDelete ? _deleteAll : null,
                          child: Text(l10n.settingsTabDeleteAllButton,
                              style: TextStyle(color: ZebraColors.textOn(_confirmDelete ? ZebraColors.danger : ZebraColors.cardBorder))),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _saveGoals() async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.set(SettingsKeys.growthGoalPct, _growthGoalController.text);
    await repo.set(SettingsKeys.cautionPct, _cautionController.text);
    await repo.set(SettingsKeys.comfortThreshold, _comfortController.text);
    await repo.set(SettingsKeys.waterGoalMl, _waterGoalController.text);
    await repo.set(SettingsKeys.proteinGoalG, _proteinGoalController.text);
    await repo.set(SettingsKeys.sleepGoalHours, _sleepGoalController.text);
  }

  Future<void> _saveLocation() async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.set(SettingsKeys.locationName, _locationNameController.text);
    await repo.set(SettingsKeys.locationLat, _latController.text);
    await repo.set(SettingsKeys.locationLon, _lonController.text);
  }

  Future<void> _searchLocation() async {
    final l10n = AppLocalizations.of(context);
    final query = _locationSearchController.text.trim();
    if (query.isEmpty) return;
    setState(() => _geocoding = true);
    final result = await ref.read(weatherServiceProvider).geocode(query);
    setState(() {
      _geocoding = false;
      if (result != null) {
        _locationNameController.text = result.displayName;
        _latController.text = result.lat.toString();
        _lonController.text = result.lon.toString();
      } else {
        _statusMessage = l10n.settingsTabLocationNotFound;
      }
    });
  }

  Future<void> _exportJson() async {
    final json = await ref.read(exportImportServiceProvider).exportAllDataJson();
    // Share from in-memory bytes rather than a written temp file — dart:io's
    // File and path_provider's temp directory don't exist on web, and
    // XFile.fromData works identically on every platform share_plus supports.
    final file = XFile.fromData(
      utf8.encode(json),
      name: 'zebrapace_export.json',
      mimeType: 'application/json',
    );
    await SharePlus.instance.share(ShareParams(files: [file]));
  }

  Future<void> _importJson() async {
    final l10n = AppLocalizations.of(context);
    // readAsBytes, not a filesystem path — web never exposes a real path.
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();

    try {
      final content = utf8.decode(bytes);
      // Validate it's parseable JSON before handing it to the import service.
      jsonDecode(content);
      await ref
          .read(exportImportServiceProvider)
          .importAllDataJson(content, replace: _replaceOnImport);
      setState(() => _statusMessage = l10n.settingsTabImportComplete);
    } catch (e) {
      setState(() => _statusMessage = l10n.settingsTabImportFailed(e.toString()));
    }
  }

  Future<void> _deleteAll() async {
    await ref.read(exportImportServiceProvider).deleteAllDataExceptSettings();
    setState(() => _confirmDelete = false);
  }
}

/// If permission was already hard-denied, iOS won't let requestAuthorization
/// re-prompt — the only way back in is the Settings app, so this deep-links
/// there rather than silently doing nothing on a second tap. Android's
/// equivalent is Health Connect's own settings screen.
class _HealthKitSection extends ConsumerWidget {
  const _HealthKitSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Apple Health / Health Connect don't exist on web.
    if (kIsWeb) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final android = usesHealthConnect;
    final enabledAsync = ref.watch(healthKitEnabledProvider);
    final enabled = enabledAsync.valueOrNull ?? false;

    return SectionCard(
      title: android ? l10n.settingsTabHealthConnectTitle : l10n.settingsTabHealthKitTitle,
      caption: enabled
          ? l10n.settingsTabHealthKitConnectedCaption
          : l10n.settingsTabHealthKitDisconnectedCaption,
      child: Column(
        children: [
          // Installs that connected before resting HR/HRV were read get a
          // one-time button that asks for just those.
          if (enabled && !(ref.watch(healthReadinessRequestedProvider).valueOrNull ?? true)) ...[
            Text(l10n.settingsTabHealthReadinessCaption, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: CupertinoButton(
                color: ZebraColors.brandTeal,
                onPressed: () async {
                  await connectHealthKit(ref);
                  ref.invalidate(healthReadinessRequestedProvider);
                },
                child: Text(l10n.settingsTabHealthReadinessButton,
                    style: TextStyle(color: ZebraColors.onColor)),
              ),
            ),
            const SizedBox(height: 8),
          ] else if (enabled && !(ref.watch(healthSleepRequestedProvider).valueOrNull ?? true)) ...[
            // Same one-time ask for installs that connected before sleep
            // was read (shown after the readiness one, never both at once).
            Text(l10n.settingsTabHealthSleepCaption, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: CupertinoButton(
                color: ZebraColors.brandTeal,
                onPressed: () async {
                  await connectHealthKit(ref);
                  ref.invalidate(healthSleepRequestedProvider);
                },
                child: Text(l10n.settingsTabHealthSleepButton,
                    style: TextStyle(color: ZebraColors.onColor)),
              ),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            child: CupertinoButton(
              color: enabled ? ZebraColors.cardBorder : ZebraColors.brandTeal,
              onPressed: () async {
                if (enabled && android) {
                  await ref.read(healthKitServiceProvider).openHealthConnectSettings();
                  ref.invalidate(healthKitEnabledProvider);
                } else if (enabled) {
                  await launchUrl(Uri.parse('app-settings:'));
                } else {
                  await connectHealthKit(ref);
                }
              },
              child: Text(
                switch ((enabled, android)) {
                  (true, true) => l10n.settingsTabHealthConnectOpenSettingsButton,
                  (true, false) => l10n.settingsTabHealthKitOpenSettingsButton,
                  (false, true) => l10n.settingsTabHealthConnectConnectButton,
                  (false, false) => l10n.settingsTabHealthKitConnectButton,
                },
                style: TextStyle(color: ZebraColors.onColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cloud account identity only (Supabase email/magic-link sign-in) — not
/// the local device lock (see `_HealthKitSection`'s sibling `authProvider`
/// usage elsewhere in this file for that). Signing in here doesn't move any
/// data yet; it just connects the account sync will eventually use.
class _CloudSyncSection extends ConsumerStatefulWidget {
  const _CloudSyncSection();

  @override
  ConsumerState<_CloudSyncSection> createState() => _CloudSyncSectionState();
}

class _CloudSyncSectionState extends ConsumerState<_CloudSyncSection> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(cloudUserProvider);
    final authState = ref.watch(cloudAuthControllerProvider);

    if (user != null) {
      final deleting = authState.action == CloudAuthAction.deleting;
      return SectionCard(
        title: l10n.settingsTabCloudSyncTitle,
        caption: l10n.settingsTabCloudSyncSignedInAs(user.email ?? ''),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: CupertinoButton(
                color: ZebraColors.cardBorder,
                onPressed: deleting
                    ? null
                    : () => ref.read(cloudAuthControllerProvider.notifier).signOut(),
                child: Text(l10n.settingsTabCloudSyncSignOutButton,
                    style: TextStyle(color: ZebraColors.black)),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: CupertinoButton(
                onPressed: deleting ? null : _confirmDeleteAccount,
                child: deleting
                    ? const CupertinoActivityIndicator()
                    : Text(l10n.settingsTabDeleteAccountButton,
                        style: TextStyle(color: ZebraColors.danger)),
              ),
            ),
            if (authState.action == CloudAuthAction.error) ...[
              const SizedBox(height: 8),
              Text(l10n.settingsTabDeleteAccountFailed(authState.error ?? ''),
                  style: TextStyle(fontSize: 12, color: ZebraColors.danger)),
            ],
          ],
        ),
      );
    }

    final sending = authState.action == CloudAuthAction.sending;
    final verifying = authState.action == CloudAuthAction.verifying;
    final codeStageReached =
        authState.action == CloudAuthAction.linkSent || verifying;
    return SectionCard(
      title: l10n.settingsTabCloudSyncTitle,
      caption: l10n.settingsTabCloudSyncCaption,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CupertinoTextField(
            controller: _emailController,
            placeholder: l10n.settingsTabCloudSyncEmailPlaceholder,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: CupertinoButton(
              color: ZebraColors.brandTeal,
              onPressed: sending
                  ? null
                  : () => ref
                      .read(cloudAuthControllerProvider.notifier)
                      .sendMagicLink(_emailController.text.trim()),
              child: sending
                  ? const CupertinoActivityIndicator()
                  : Text(l10n.settingsTabCloudSyncSendLinkButton,
                      style: TextStyle(color: ZebraColors.onColor)),
            ),
          ),
          if (codeStageReached) ...[
            const SizedBox(height: 8),
            Text(l10n.settingsTabCloudSyncLinkSent,
                style: TextStyle(fontSize: 12, color: ZebraColors.secondaryText)),
            const SizedBox(height: 10),
            // Typing the code in finishes sign-in without ever leaving the
            // app — unlike the link, which always opens in the regular
            // browser and, on an installed home-screen app, can't hand the
            // session back to it (see verifyCode's doc comment).
            Text(l10n.settingsTabCloudSyncCodeLabel,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            CupertinoTextField(
              controller: _codeController,
              placeholder: l10n.settingsTabCloudSyncCodePlaceholder,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: CupertinoButton(
                color: ZebraColors.teal,
                onPressed: verifying
                    ? null
                    : () => ref
                        .read(cloudAuthControllerProvider.notifier)
                        .verifyCode(_codeController.text.trim()),
                child: verifying
                    ? const CupertinoActivityIndicator()
                    : Text(l10n.settingsTabCloudSyncVerifyCodeButton,
                        style: TextStyle(color: ZebraColors.onColor)),
              ),
            ),
          ],
          if (authState.action == CloudAuthAction.error) ...[
            const SizedBox(height: 8),
            Text(authState.error ?? '',
                style: TextStyle(fontSize: 12, color: ZebraColors.danger)),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.settingsTabDeleteAccountConfirmTitle),
        content: Text(l10n.settingsTabDeleteAccountConfirmMessage),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancelButton),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.settingsTabDeleteAccountConfirmButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final deleted = await ref.read(cloudAuthControllerProvider.notifier).deleteAccount();
    if (!deleted || !mounted) return;
    await showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        content: Text(l10n.settingsTabDeleteAccountDone),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonOkButton),
          ),
        ],
      ),
    );
  }
}

/// Revisits the welcome/disclaimer screen (welcome_screen.dart) that
/// otherwise only shows once, on first launch.
class _AboutSection extends StatelessWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SectionCard(
      title: l10n.settingsTabAboutTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: CupertinoButton(
              color: ZebraColors.cardBorder,
              onPressed: () => Navigator.of(context).push(
                CupertinoPageRoute(builder: (_) => const WelcomeScreen()),
              ),
              child: Text(l10n.settingsTabAboutViewWelcomeButton,
                  style: TextStyle(color: ZebraColors.black)),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: CupertinoButton(
              color: ZebraColors.cardBorder,
              onPressed: () => Navigator.of(context).push(
                CupertinoPageRoute(builder: (_) => const SourcesScreen()),
              ),
              child: Text(l10n.sourcesScreenTitle,
                  style: TextStyle(color: ZebraColors.black)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Feeds AppShell's personalized greeting ("Hi, {name} 🦓") — see
/// userNameProvider in app_providers.dart.
class _NameSection extends ConsumerStatefulWidget {
  const _NameSection();

  @override
  ConsumerState<_NameSection> createState() => _NameSectionState();
}

class _NameSectionState extends ConsumerState<_NameSection> {
  final _controller = TextEditingController();
  bool _loaded = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nameAsync = ref.watch(userNameProvider);
    if (!_loaded && nameAsync.hasValue) {
      _loaded = true;
      _controller.text = nameAsync.value!;
    }

    return SectionCard(
      title: l10n.settingsTabNameTitle,
      child: Row(
        children: [
          Expanded(
            child: CupertinoTextField(
              controller: _controller,
              placeholder: l10n.settingsTabNamePlaceholder,
              onSubmitted: (_) => _save(),
            ),
          ),
          const SizedBox(width: 8),
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            color: ZebraColors.brandTeal,
            onPressed: _save,
            child: Text(l10n.commonSaveButton, style: TextStyle(color: ZebraColors.onColor)),
          ),
        ],
      ),
    );
  }

  void _save() {
    ref.read(settingsRepositoryProvider).set(SettingsKeys.userName, _controller.text.trim());
  }
}

class _LanguageSection extends ConsumerWidget {
  const _LanguageSection();

  static const _codes = supportedAppLanguageCodes;

  String _labelFor(AppLocalizations l10n, String code) => switch (code) {
        'en' => l10n.settingsTabLanguageEnglish,
        'es' => l10n.settingsTabLanguageSpanish,
        'zh' => l10n.settingsTabLanguageChineseTraditional,
        _ => l10n.settingsTabLanguageSystem,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currentCode = ref.watch(languageCodeProvider).valueOrNull ?? 'system';

    return SectionCard(
      title: l10n.settingsTabLanguageTitle,
      child: SizedBox(
        width: double.infinity,
        child: CupertinoButton(
          color: ZebraColors.cardBorder,
          onPressed: () => _showPicker(context, ref, l10n, currentCode),
          child: Text(_labelFor(l10n, currentCode),
              style: TextStyle(color: ZebraColors.black)),
        ),
      ),
    );
  }

  Future<void> _showPicker(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    String currentCode,
  ) async {
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(l10n.settingsTabLanguageTitle),
        actions: [
          for (final code in _codes)
            CupertinoActionSheetAction(
              onPressed: () {
                ref.read(settingsRepositoryProvider).set(SettingsKeys.languageCode, code);
                Navigator.pop(context);
              },
              isDefaultAction: code == currentCode,
              child: Text(_labelFor(l10n, code)),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancelButton),
        ),
      ),
    );
  }
}

/// Discrete "A" glyphs scaled to each step's relative size — self-explanatory
/// without needing a translated label per step, per WCAG 1.4.4 (resize
/// text). Multiplies on top of the OS/browser's own text-scale setting
/// rather than replacing it — see text_scale_providers.dart.
/// Appearance: Light / Dark / Match phone, and High contrast (pure white or
/// black background, strongest text and edges). The phone's own Increase
/// Contrast setting turns high contrast on too, whatever the switch says.
class _ContrastSection extends ConsumerWidget {
  const _ContrastSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final on = ref.watch(highContrastSettingProvider).valueOrNull ?? false;
    final system = MediaQuery.maybeHighContrastOf(context) ?? false;
    final appearance = ref.watch(appearanceProvider).valueOrNull ?? Appearance.light;
    Widget segment(String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(text, style: const TextStyle(fontSize: 13)),
        );
    return SectionCard(
      title: l10n.settingsTabAppearanceTitle,
      caption: l10n.settingsTabContrastCaption,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CupertinoSlidingSegmentedControl<Appearance>(
            groupValue: appearance,
            children: {
              Appearance.light: segment(l10n.settingsTabAppearanceLight),
              Appearance.dark: segment(l10n.settingsTabAppearanceDark),
              Appearance.system: segment(l10n.settingsTabAppearanceSystem),
            },
            onValueChanged: (v) {
              if (v != null) setAppearance(ref, v);
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(l10n.settingsTabContrastToggle,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              CupertinoSwitch(value: on, onChanged: (v) => setHighContrast(ref, v)),
            ],
          ),
          if (system && !on)
            Text(l10n.settingsTabContrastSystemOn,
                style: TextStyle(fontSize: 12.5, color: ZebraColors.secondaryText)),
        ],
      ),
    );
  }
}

class _TextSizeSection extends ConsumerWidget {
  const _TextSizeSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current =
        ref.watch(textScaleFactorProvider).valueOrNull ?? DefaultSettings.textScaleFactor;

    return SectionCard(
      title: l10n.settingsTabTextSizeTitle,
      caption: l10n.settingsTabTextSizeCaption,
      child: CupertinoSlidingSegmentedControl<double>(
        groupValue: textScaleSteps.contains(current) ? current : DefaultSettings.textScaleFactor,
        children: {
          for (final step in textScaleSteps)
            step: Semantics(
              label: l10n.settingsTabTextSizeSemanticLabel((step * 100).round()),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text('A', style: TextStyle(fontSize: 14 * step)),
              ),
            ),
        },
        onValueChanged: (value) {
          if (value == null) return;
          ref
              .read(settingsRepositoryProvider)
              .set(SettingsKeys.textScaleFactor, value.toString());
        },
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField(this.label, this.controller, {this.numeric = true});

  final String label;
  final TextEditingController controller;
  final bool numeric;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: ZebraColors.secondaryText)),
          const SizedBox(height: 4),
          CupertinoTextField(
            controller: controller,
            keyboardType: numeric
                ? const TextInputType.numberWithOptions(decimal: true, signed: true)
                : TextInputType.text,
          ),
        ],
      ),
    );
  }
}
