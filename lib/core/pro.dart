import 'dart:io';

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';

enum PurchaseOutcome { success, cancelled, failed, unavailable }

/// RevenueCat wrapper: entitlement state, offerings, purchase and restore.
class Pro extends ChangeNotifier {
  Pro._();
  static final instance = Pro._();

  bool isPro = false;
  bool configured = false;
  Offering? offering;

  /// Debug builds can unlock to test gated screens without a store account.
  bool _debugUnlocked = false;

  /// Android only: Pro unlocked on this device with an access code (app review, gifts).
  /// Not offered on iOS (App Store guideline 3.1.1).
  bool codeUnlocked = false;
  static const _codeKey = 'pro_code_unlocked';

  bool get unlocked => isPro || _debugUnlocked || codeUnlocked;

  static bool get codesSupported => Platform.isAndroid;

  /// Returns true and unlocks Pro on this device if [code] is a valid access code.
  Future<bool> redeemCode(String code) async {
    if (!codesSupported) return false;
    final c = code.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
    final h = sha256.convert(utf8.encode('juiceling:$c')).toString();
    if (!AppConfig.accessCodeHashes.contains(h)) return false;
    codeUnlocked = true;
    (await SharedPreferences.getInstance()).setBool(_codeKey, true);
    notifyListeners();
    return true;
  }

  Future<void> init() async {
    if (codesSupported) {
      codeUnlocked = (await SharedPreferences.getInstance()).getBool(_codeKey) ?? false;
    }
    final key = Platform.isIOS ? AppConfig.revenueCatAppleKey : AppConfig.revenueCatGoogleKey;
    if (key.contains('REPLACE')) {
      debugPrint('Pro: RevenueCat key missing; store disabled.');
      return;
    }
    try {
      await Purchases.configure(PurchasesConfiguration(key));
      configured = true;
      Purchases.addCustomerInfoUpdateListener(_apply);
      _apply(await Purchases.getCustomerInfo());
      await loadOfferings();
    } catch (e) {
      debugPrint('Pro: configure failed: $e');
    }
  }

  void _apply(CustomerInfo info) {
    final now = info.entitlements.active.containsKey(AppConfig.entitlement);
    if (now != isPro) {
      isPro = now;
      notifyListeners();
    }
  }

  Future<void> loadOfferings() async {
    if (!configured) return;
    try {
      final o = await Purchases.getOfferings();
      offering = o.current ?? o.getOffering('default');
      notifyListeners();
    } catch (e) {
      debugPrint('Pro: offerings failed: $e');
    }
  }

  Future<PurchaseOutcome> buy(Package p) async {
    if (!configured) return PurchaseOutcome.unavailable;
    try {
      final r = await Purchases.purchase(PurchaseParams.package(p));
      _apply(r.customerInfo);
      return isPro ? PurchaseOutcome.success : PurchaseOutcome.failed;
    } on PlatformException catch (e) {
      return PurchasesErrorHelper.getErrorCode(e) == PurchasesErrorCode.purchaseCancelledError
          ? PurchaseOutcome.cancelled
          : PurchaseOutcome.failed;
    } catch (_) {
      return PurchaseOutcome.failed;
    }
  }

  /// Returns whether the entitlement is active after restoring.
  Future<bool?> restore() async {
    if (!configured) return null;
    try {
      _apply(await Purchases.restorePurchases());
      return isPro;
    } catch (_) {
      return null;
    }
  }

  void debugUnlock() {
    if (!kDebugMode) return;
    _debugUnlocked = true;
    notifyListeners();
  }
}
