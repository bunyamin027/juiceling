import 'dart:io';

import '../../core/analytics.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../../core/notifications.dart';
import '../../core/prefs.dart';
import '../../core/pro.dart';
import '../../l10n/app_localizations.dart';
import '../paywall/paywall_page.dart';
import 'automation_sheet.dart';

const _accent = Color(0xFF39E6A0);

const _languages = {'en': 'English', 'de': 'Deutsch', 'fr': 'Français', 'tr': 'Türkçe', 'ar': 'العربية'};

/// Full settings screen (roadmap phase 7).
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _version = '';
  bool _restoring = false;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((i) {
      if (mounted) setState(() => _version = '${i.version} (${i.buildNumber})');
    });
  }

  Future<void> _restore() async {
    final l = AppLocalizations.of(context);
    setState(() => _restoring = true);
    final ok = await Pro.instance.restore();
    Analytics.restore(ok == true);
    if (!mounted) return;
    setState(() => _restoring = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(ok == null ? l.storeUnavailable : (ok ? l.restoreDone : l.restoreNone))));
  }

  void _manage() => launchUrl(
    Uri.parse(
      Platform.isIOS
          ? 'https://apps.apple.com/account/subscriptions'
          : 'https://play.google.com/store/account/subscriptions?package=com.kahramanapp.juiceling',
    ),
    mode: LaunchMode.externalApplication,
  );

  void _support() => launchUrl(
    Uri(
      scheme: 'mailto',
      path: AppConfig.supportEmail,
      query: 'subject=${Uri.encodeComponent('Juiceling $_version (${Platform.operatingSystem})')}',
    ),
  );

  void _open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  Future<void> _pickLanguage() async {
    final l = AppLocalizations.of(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF111418),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            for (final e in {'': l.systemDefault, ..._languages}.entries)
              ListTile(
                title: Text(e.value),
                trailing: AppPrefs.locale.value == e.key ? const Icon(Icons.check_rounded, color: _accent) : null,
                onTap: () => Navigator.of(c).pop(e.key),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked != null) AppPrefs.locale.value = picked;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.settings), backgroundColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          ListenableBuilder(
            listenable: Pro.instance,
            builder: (context, _) => _ProCard(
              active: Pro.instance.unlocked,
              label: Pro.instance.unlocked ? l.proActive : l.getPro,
              onTap: Pro.instance.unlocked
                  ? null
                  : () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PaywallPage(canClose: true))),
            ),
          ),
          _Section(l.sectionGeneral, [
            ValueListenableBuilder<String>(
              valueListenable: AppPrefs.locale,
              builder: (context, code, _) => ListTile(
                leading: const Icon(Icons.translate_rounded),
                title: Text(l.language),
                trailing: Text(code.isEmpty ? l.systemDefault : _languages[code]!, style: const TextStyle(color: Colors.white54)),
                onTap: _pickLanguage,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.bolt_rounded),
              title: Text(l.automationSetup),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => AutomationSheet.show(context),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.nightlight_round, color: Colors.white70),
                      const SizedBox(width: 16),
                      Text(l.nightDim, style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ValueListenableBuilder<int>(
                    valueListenable: AppPrefs.dimMinutes,
                    builder: (context, m, _) => SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<int>(
                        showSelectedIcon: false,
                        segments: [
                          for (final v in const [1, 3, 5, 10]) ButtonSegment(value: v, label: Text(l.durM(v))),
                        ],
                        selected: {m},
                        onSelectionChanged: (s) => AppPrefs.dimMinutes.value = s.first,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ]),
          _Section(l.notificationsLabel, [
            _Toggle(AppPrefs.alert80, Icons.battery_charging_full_rounded, l.alert80Toggle),
            _Toggle(AppPrefs.weeklySummary, Icons.insights_rounded, l.weeklyToggle),
          ]),
          _Section(l.sectionPurchases, [
            ListTile(
              leading: const Icon(Icons.restore_rounded),
              title: Text(l.restorePurchases),
              trailing: _restoring ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)) : null,
              onTap: _restoring ? null : _restore,
            ),
            ListTile(
              leading: const Icon(Icons.credit_card_rounded),
              title: Text(l.manageSubscription),
              trailing: const Icon(Icons.open_in_new_rounded, size: 18),
              onTap: _manage,
            ),
          ]),
          _Section(l.sectionAbout, [
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(l.privacyPolicy),
              trailing: const Icon(Icons.open_in_new_rounded, size: 18),
              onTap: () => _open(AppConfig.privacyUrl),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(l.termsOfUse),
              trailing: const Icon(Icons.open_in_new_rounded, size: 18),
              onTap: () => _open(AppConfig.eulaUrl),
            ),
            ListTile(
              leading: const Icon(Icons.mail_outline_rounded),
              title: Text(l.supportFeedback),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _support,
            ),
            ListTile(
              leading: const Icon(Icons.code_rounded),
              title: Text(l.developer),
              trailing: const Text('Kahramanapp', style: TextStyle(color: Colors.white54)),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(l.appVersion),
              trailing: Text(_version, style: const TextStyle(color: Colors.white54)),
            ),
          ]),
        ],
      ),
    );
  }
}

class _ProCard extends StatelessWidget {
  const _ProCard({required this.active, required this.label, this.onTap});

  final bool active;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0F3B2C), Color(0xFF142033)])),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Icon(active ? Icons.verified_rounded : Icons.bolt_rounded, color: active ? _accent : const Color(0xFFFFD23F), size: 30),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  ),
                  if (onTap != null) const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(8, 20, 8, 8),
          child: Text(
            title,
            style: const TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.4),
          ),
        ),
        Container(
          decoration: BoxDecoration(color: const Color(0xFF111418), borderRadius: BorderRadius.circular(18)),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle(this.value, this.icon, this.title);

  final ValueNotifier<bool> value;
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: value,
      builder: (context, on, _) => SwitchListTile(
        secondary: Icon(icon),
        title: Text(title),
        value: on,
        onChanged: (v) async {
          if (v && !await Notifications.requestPermission()) return;
          value.value = v;
        },
      ),
    );
  }
}
