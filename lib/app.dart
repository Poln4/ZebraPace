import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthChangeEvent;

import 'core/constants/defaults.dart';
import 'core/theme/zebra_theme.dart';
import 'l10n/app_localizations.dart';
import 'presentation/screens/invite/invite_code_screen.dart';
import 'presentation/screens/lock/lock_screen.dart';
import 'presentation/screens/shell/app_shell.dart';
import 'presentation/screens/welcome/welcome_screen.dart';
import 'providers/app_providers.dart';
import 'providers/reminder_providers.dart';
import 'providers/shared_container_providers.dart';
import 'providers/auth_providers.dart';
import 'providers/cloud_sync_providers.dart';
import 'providers/invite_code_providers.dart';
import 'providers/locale_providers.dart';
import 'providers/text_scale_providers.dart';
import 'providers/welcome_providers.dart';
import 'providers/widget_providers.dart';

/// Switches the colour palette when Settings → High contrast / Appearance
/// or the phone's Increase Contrast / dark mode change. Colours are read
/// when widgets build, and constant subtrees don't rebuild on their own, so
/// after a change the whole tree is rebuilt in place (no state or
/// navigation lost).
@visibleForTesting
void applyLook({required bool highContrast, required bool dark}) {
  if (ZebraColors.highContrast == highContrast && ZebraColors.dark == dark) return;
  ZebraColors.use(highContrast: highContrast, dark: dark);
  WidgetsBinding.instance
    ..addPostFrameCallback((_) => WidgetsBinding.instance.reassembleApplication())
    ..scheduleFrame(); // in case no frame is underway to run the callback
}

/// High contrast from Settings or the phone, light look.
@visibleForTesting
void applyHighContrast({required bool setting, required bool system}) =>
    applyLook(highContrast: setting || system, dark: ZebraColors.dark);

class ZebraPaceApp extends ConsumerWidget {
  const ZebraPaceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final textScaleFactor =
        ref.watch(textScaleFactorProvider).valueOrNull ?? DefaultSettings.textScaleFactor;
    final dispatcher = View.of(context).platformDispatcher;
    final appearance = ref.watch(appearanceProvider).valueOrNull ?? Appearance.light;
    final phoneDark = (MediaQuery.maybePlatformBrightnessOf(context) ?? dispatcher.platformBrightness) ==
        Brightness.dark;
    applyLook(
      highContrast: (ref.watch(highContrastSettingProvider).valueOrNull ?? false) ||
          (MediaQuery.maybeHighContrastOf(context) ?? dispatcher.accessibilityFeatures.highContrast),
      dark: appearance == Appearance.dark || (appearance == Appearance.system && phoneDark),
    );
    return CupertinoApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: ZebraTheme.cupertino,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        // Multiplies on top of whatever text scale the OS/browser already
        // applies (MediaQuery.textScaler) rather than replacing it — see
        // text_scale_providers.dart.
        final mediaQuery = MediaQuery.of(context);
        final baseScale = mediaQuery.textScaler.scale(1.0);
        // On wide (desktop web) windows, cap the whole app — every route
        // and modal, not just AppShell — to a centered phone/tablet-width
        // column instead of stretching cards and fields edge to edge.
        // MediaQuery.size is narrowed to match so anything sizing itself
        // off the screen width sees the column, not the window.
        final width = mediaQuery.size.width > ZebraLayout.maxContentWidth
            ? ZebraLayout.maxContentWidth
            : mediaQuery.size.width;
        return ColoredBox(
          color: ZebraColors.bg,
          child: Center(
            child: SizedBox(
              width: width,
              child: MediaQuery(
                data: mediaQuery.copyWith(
                  size: Size(width, mediaQuery.size.height),
                  textScaler: TextScaler.linear(baseScale * textScaleFactor),
                ),
                child: child!,
              ),
            ),
          ),
        );
      },
      home: const _AuthGate(),
    );
  }
}

/// Gate order: invite code (invite_code_providers.dart; web only) first — whether the
/// app is usable at all — then the welcome/disclaimer screen (once ever),
/// then the Face ID/password gate. That last one re-locks after being
/// backgrounded for AuthConstants.reLockGraceMinutes — see
/// AuthNotifier/SecureAuthStorage. This widget is the WidgetsBindingObserver
/// that stamps "last seen unlocked" whenever the app actually backgrounds
/// (not just on cold start), so the grace window measures real time away.
class _AuthGate extends ConsumerStatefulWidget {
  const _AuthGate();

  @override
  ConsumerState<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<_AuthGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      ref.read(authProvider.notifier).recordBackgrounding();
    }
    // Coming back from the Health app (or a night's sleep) should show
    // what's new there: everything read from Health hangs off this one.
    if (state == AppLifecycleState.resumed) {
      // A check-in logged from a reminder button while the app was closed
      // was written by another isolate, which this one's live queries
      // don't see: tell them to re-read.
      final db = ref.read(appDatabaseProvider);
      db.markTablesUpdated({db.checkins, db.dailyLogs});
      ref.invalidate(healthKitEnabledProvider);
      // A new day, or a check-in logged from a notification, re-plans.
      ref.invalidate(reminderSyncProvider);
      ref.invalidate(sharedOutboxSyncProvider);
      ref.invalidate(todayWidgetSyncProvider); // a new day, or steps synced
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watched from the very root, ahead of every gate below, so a magic
    // link completing sign-in is caught regardless of which screen is
    // currently showing (invite/welcome/lock/app) — AppShell consumes this
    // once to auto-navigate to Settings' Cloud Sync section.
    ref.listen(cloudAuthStateChangeProvider, (previous, next) {
      if (next.valueOrNull?.event == AuthChangeEvent.signedIn) {
        ref.read(pendingCloudSyncNavigationProvider.notifier).state = true;
      }
    });

    final inviteVerified = ref.watch(inviteCodeVerifiedProvider);
    return inviteVerified.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (verified) {
        if (!verified) return const InviteCodeScreen();

        final welcomeSeen = ref.watch(welcomeAcknowledgedProvider);
        return welcomeSeen.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (seen) {
            if (!seen) {
              return WelcomeScreen(
                onContinue: () async {
                  // Welcome only shows on a fresh database, but the iOS
                  // Keychain survives uninstalling — a reinstall would
                  // otherwise ask for a forgotten old password guarding
                  // nothing.
                  await ref.read(secureAuthStorageProvider).clear();
                  ref.invalidate(authProvider);
                  await ref
                      .read(settingsRepositoryProvider)
                      .set(SettingsKeys.welcomeAcknowledged, 'true');
                },
              );
            }
            final status = ref.watch(authProvider.select((s) => s.status));
            return status == AuthStatus.unlocked ? const AppShell() : const LockScreen();
          },
        );
      },
    );
  }
}
