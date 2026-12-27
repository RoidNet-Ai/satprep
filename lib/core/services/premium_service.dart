import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/iap_config.dart';

/// RevenueCat-backed premium service.
///
/// Until the RevenueCat API keys are ingested (IAPConfig.iapEnabled) every
/// call is a safe no-op and [isPremiumProvider] falls back to the locally
/// persisted flag, so the paywall UI can ship before the store products.
class PremiumService {
  PremiumService._();

  static bool _configured = false;

  static bool get isConfigured => _configured;

  static Future<void> init() async {
    if (!IAPConfig.iapEnabled || _configured) return;
    try {
      await Purchases.configure(
        PurchasesConfiguration(
          Platform.isAndroid
              ? IAPConfig.revenueCatApiKeyAndroid
              : IAPConfig.revenueCatApiKeyIos,
        ),
      );
      _configured = true;
    } catch (e) {
      debugPrint('RevenueCat configure failed: $e');
    }
  }

  static Future<bool> checkEntitlement() async {
    if (!_configured) return false;
    try {
      final info = await Purchases.getCustomerInfo();
      return info.entitlements.all[IAPConfig.entitlementId]?.isActive ?? false;
    } catch (e) {
      debugPrint('RevenueCat entitlement check failed: $e');
      return false;
    }
  }

  static Future<List<StoreProduct>> loadProducts() async {
    await init();
    if (!_configured) return [];
    try {
      return await Purchases.getProducts(IAPConfig.allStoreProductIds);
    } catch (e) {
      debugPrint('RevenueCat product load failed: $e');
      return [];
    }
  }

  /// Returns true when the purchase unlocked premium.
  static Future<bool> purchase(StoreProduct product) async {
    if (!_configured) return false;
    try {
      final result =
          await Purchases.purchase(PurchaseParams.storeProduct(product));
      final active = result.customerInfo.entitlements
              .all[IAPConfig.entitlementId]?.isActive ??
          false;
      if (active) await _persist(true);
      return active;
    } catch (e) {
      debugPrint('RevenueCat purchase failed/cancelled: $e');
      return false;
    }
  }

  static Future<bool> restore() async {
    if (!_configured) return false;
    try {
      final info = await Purchases.restorePurchases();
      final active =
          info.entitlements.all[IAPConfig.entitlementId]?.isActive ?? false;
      await _persist(active);
      return active;
    } catch (e) {
      debugPrint('RevenueCat restore failed: $e');
      return false;
    }
  }

  static Future<void> _persist(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(IAPConfig.premiumStatusKey, value);
  }
}

/// Premium flag: persisted locally, refreshed from RevenueCat when the
/// SDK is configured.
class PremiumState extends Notifier<bool> {
  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final local = prefs.getBool(IAPConfig.premiumStatusKey) ?? false;
    state = local;
    // Fail-closed but cache-safe: with no RevenueCat key (or a failed
    // configure) a cached Pro entitlement is never cleared, and paid
    // content stays locked for everyone else.
    await PremiumService.init();
    if (!PremiumService.isConfigured) return;
    final remote = await PremiumService.checkEntitlement();
    if (remote != local) {
      state = remote;
      await prefs.setBool(IAPConfig.premiumStatusKey, remote);
    }
  }

  Future<void> setPremium(bool value) async {
    state = value;
    await PremiumService._persist(value);
  }
}

final premiumStateProvider = NotifierProvider<PremiumState, bool>(
  PremiumState.new,
);
