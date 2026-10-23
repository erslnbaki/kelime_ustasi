import 'dart:io';
import 'package:purchases_flutter/purchases_flutter.dart';

class RevenueCatService {
  static final RevenueCatService _instance = RevenueCatService._internal();
  factory RevenueCatService() => _instance;
  RevenueCatService._internal();

  // RevenueCat API keys — RevenueCat Dashboard'dan al
  static const String _googleApiKey = 'goog_aciygxTnQjzxzelnOcPkMrgYhtA';
  static const String _appleApiKey = 'YOUR_APPLE_API_KEY';

  static const String entitlementId = 'vip';
  static const String monthlyProductId = 'vip_monthly';

  // Elmas paket ürün kimlikleri (consumable)
  static const Map<String, int> gemProducts = {
    'gems-50': 50,
    'gems-120': 120,
    'gems-300': 300,
    'gems-800': 800,
  };

  // Bonus miktarları
  static const Map<String, int> gemBonuses = {
    'gems-50': 0,
    'gems-120': 24,
    'gems-300': 150,
    'gems-800': 300,
  };

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    final apiKey = Platform.isIOS ? _appleApiKey : _googleApiKey;
    final config = PurchasesConfiguration(apiKey);
    await Purchases.configure(config);

    _isInitialized = true;
  }

  Future<bool> purchaseMonthlyVip() async {
    try {
      final offerings = await Purchases.getOfferings();
      final offering = offerings.current;
      if (offering == null) return false;

      final monthly = offering.monthly;
      if (monthly == null) return false;

      final result = await Purchases.purchasePackage(monthly);
      return result.customerInfo.entitlements.all[entitlementId]?.isActive ?? false;
    } on PurchasesErrorCode {
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> isVipActive() async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      return customerInfo.entitlements.all[entitlementId]?.isActive ?? false;
    } catch (e) {
      return false;
    }
  }

  Future<DateTime?> getVipExpiryDate() async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      final entitlement = customerInfo.entitlements.all[entitlementId];
      if (entitlement != null && entitlement.isActive) {
        final expirationDate = entitlement.expirationDate;
        if (expirationDate != null) {
          return DateTime.parse(expirationDate);
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> restorePurchases() async {
    try {
      final customerInfo = await Purchases.restorePurchases();
      return customerInfo.entitlements.all[entitlementId]?.isActive ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Elmas paketi satın al (consumable).
  /// Başarılıysa toplam elmas miktarını (base + bonus) döner, başarısızsa null.
  Future<int?> purchaseGems(String productId) async {
    try {
      final products = await Purchases.getProducts(
        [productId],
        productCategory: ProductCategory.nonSubscription,
      );
      if (products.isEmpty) return null;

      final product = products.first;
      await Purchases.purchaseStoreProduct(product);

      // Satın alma başarılı
      final baseGems = gemProducts[productId] ?? 0;
      final bonus = gemBonuses[productId] ?? 0;
      return baseGems + bonus;
    } on PurchasesErrorCode catch (e) {
      if (e == PurchasesErrorCode.purchaseCancelledError) {
        return null; // Kullanıcı iptal etti
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  void addCustomerInfoListener(void Function(CustomerInfo) listener) {
    Purchases.addCustomerInfoUpdateListener(listener);
  }
}
