import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PremiumPlan { monthly, yearly }

enum PremiumRestoreResult { restored, relocked, unavailable }

class PremiumService extends ChangeNotifier {
  static const _premiumKey = 'premium_enabled';
  static const _planKey = 'premium_plan';
  static const _purchaseDateKey = 'premium_purchase_date';
  static const _restorableKey = 'premium_restorable_purchase';

  bool _isPremium = false;
  PremiumPlan? _currentPlan;
  DateTime? _purchaseDate;
  bool _hasRestorablePurchase = false;

  bool get isPremium => _isPremium;
  PremiumPlan? get currentPlan => _currentPlan;
  DateTime? get purchaseDate => _purchaseDate;
  bool get hasRestorablePurchase => _hasRestorablePurchase;
  bool get hasPremiumHistory => _currentPlan != null || _purchaseDate != null;

  String get currentPlanLabel {
    switch (_currentPlan) {
      case PremiumPlan.monthly:
        return 'Aylik Premium';
      case PremiumPlan.yearly:
        return 'Yillik Premium';
      case null:
        return 'Premium';
    }
  }

  String get purchaseDateLabel {
    final value = _purchaseDate;
    if (value == null) return '-';

    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final year = value.year.toString();
    return '$day.$month.$year';
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isPremium = prefs.getBool(_premiumKey) ?? false;
    _hasRestorablePurchase = prefs.getBool(_restorableKey) ?? false;

    final rawPlan = prefs.getString(_planKey);
    if (rawPlan == 'monthly') {
      _currentPlan = PremiumPlan.monthly;
    } else if (rawPlan == 'yearly') {
      _currentPlan = PremiumPlan.yearly;
    } else {
      _currentPlan = null;
    }

    final rawDate = prefs.getString(_purchaseDateKey);
    _purchaseDate = rawDate == null ? null : DateTime.tryParse(rawDate);
    notifyListeners();
  }

  Future<void> purchase(PremiumPlan plan) async {
    _isPremium = true;
    _currentPlan = plan;
    _purchaseDate = DateTime.now();
    _hasRestorablePurchase = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_premiumKey, true);
    await prefs.setBool(_restorableKey, true);
    await prefs.setString(
      _planKey,
      plan == PremiumPlan.monthly ? 'monthly' : 'yearly',
    );
    await prefs.setString(_purchaseDateKey, _purchaseDate!.toIso8601String());
  }

  Future<PremiumRestoreResult> restorePurchases() async {
    if (!_hasRestorablePurchase || _currentPlan == null) {
      return PremiumRestoreResult.unavailable;
    }

    if (_isPremium) {
      _isPremium = false;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_premiumKey, false);
      return PremiumRestoreResult.relocked;
    }

    _isPremium = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_premiumKey, true);
    return PremiumRestoreResult.restored;
  }

  Future<void> cancelSubscription() async {
    _isPremium = false;
    _hasRestorablePurchase = false;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_premiumKey, false);
    await prefs.setBool(_restorableKey, false);
  }

  Future<void> deactivatePremiumForDebug() async {
    _isPremium = false;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_premiumKey, false);
  }

  Future<void> clearPurchaseHistoryForDebug() async {
    _isPremium = false;
    _currentPlan = null;
    _purchaseDate = null;
    _hasRestorablePurchase = false;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_premiumKey);
    await prefs.remove(_planKey);
    await prefs.remove(_purchaseDateKey);
    await prefs.remove(_restorableKey);
  }
}
