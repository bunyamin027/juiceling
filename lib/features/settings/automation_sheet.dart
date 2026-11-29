import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/automation.dart';
import '../../core/prefs.dart';
import '../../l10n/app_localizations.dart';
import '../onboarding/setup_wizard.dart';

/// Automation, setup wizard and Live Activity settings (opened from Settings).
class AutomationSheet extends StatefulWidget {
  const AutomationSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF111418),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => const AutomationSheet(),
  );

  @override
  State<AutomationSheet> createState() => _AutomationSheetState();
}

class _AutomationSheetState extends State<AutomationSheet> with WidgetsBindingObserver {
  bool _overlay = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final o = await Automation.canDrawOverlays();
    if (mounted) setState(() => _overlay = o);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              Text(l.settings, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (Platform.isAndroid) ...[
                ValueListenableBuilder<bool>(
                  valueListenable: AppPrefs.autoStart,
                  builder: (context, on, _) => SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.autoOpen),
                    subtitle: Text(l.autoOpenHint),
                    value: on,
                    onChanged: (v) {
                      AppPrefs.autoStart.value = v;
                      Automation.setAutoStart(v);
                    },
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.overlayPermission),
                  subtitle: Text(l.overlayHint),
                  trailing: _overlay
                      ? Chip(label: Text(l.granted))
                      : FilledButton.tonal(onPressed: Automation.requestOverlay, child: Text(l.allow)),
                ),
              ] else ...[
                Text(l.iosAutomationTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 8),
                for (final (i, step) in [l.iosStep1, l.iosStep2, l.iosStep3, l.iosStep4, l.iosStep5].indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 11,
                          backgroundColor: const Color(0xFF39E6A0),
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.black),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(step, style: const TextStyle(color: Colors.white70, height: 1.35)),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 4),
                FilledButton.tonalIcon(
                  onPressed: () => launchUrl(Uri.parse('shortcuts://')),
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: Text(l.openShortcuts),
                ),
              ],
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.auto_fix_high_rounded),
                title: Text(l.setupAgain),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SetupWizard()));
                },
              ),
              if (Platform.isIOS)
                ValueListenableBuilder<bool>(
                  valueListenable: AppPrefs.liveActivity,
                  builder: (context, on, _) => SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.liveActivity),
                    subtitle: Text(l.liveActivityHint),
                    value: on,
                    onChanged: (v) => AppPrefs.liveActivity.value = v,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
