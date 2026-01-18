import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../../domain/models/models.dart';
import 'auth_repository.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return SubscriptionRepository(FirebaseFirestore.instance, authRepo);
});

final entitlementProvider = StreamProvider<Entitlement>((ref) {
  return ref.watch(subscriptionRepositoryProvider).watchEntitlement();
});

final isPremiumProvider = Provider<bool>((ref) {
  final entitlement = ref.watch(entitlementProvider);
  return entitlement.when(
    data: (e) => e.isPremium,
    loading: () => false,
    error: (_, __) => false,
  );
});

class SubscriptionRepository {
  final FirebaseFirestore _firestore;
  final AuthRepository _authRepo;

  SubscriptionRepository(this._firestore, this._authRepo);

  String? get _userId => _authRepo.currentUserId;

  CollectionReference<Map<String, dynamic>> get _entitlementsCollection =>
      _firestore.collection('entitlements');

  // RevenueCat API keys (replace with your own)
  static const String _revenueCatApiKeyIOS = 'YOUR_REVENUECAT_IOS_API_KEY';
  static const String _revenueCatApiKeyAndroid = 'YOUR_REVENUECAT_ANDROID_API_KEY';

  // Product identifiers
  static const String monthlyProductId = 'lifeos_premium_monthly';
  static const String yearlyProductId = 'lifeos_premium_yearly';

  /// Initialize RevenueCat SDK
  Future<void> initialize() async {
    if (_userId == null) return;

    final apiKey = Platform.isIOS ? _revenueCatApiKeyIOS : _revenueCatApiKeyAndroid;

    await Purchases.configure(
      PurchasesConfiguration(apiKey)..appUserID = _userId,
    );

    // Listen to customer info changes
    Purchases.addCustomerInfoUpdateListener((customerInfo) {
      _syncEntitlement(customerInfo);
    });
  }

  /// Get available packages
  Future<List<SubscriptionPackage>> getPackages() async {
    try {
      final offerings = await Purchases.getOfferings();
      final currentOffering = offerings.current;

      if (currentOffering == null) {
        return _getDefaultPackages();
      }

      return currentOffering.availablePackages.map((package) {
        final product = package.storeProduct;
        final isYearly = package.packageType == PackageType.annual;

        String pricePerMonth = product.priceString;
        if (isYearly) {
          final monthlyPrice = product.price / 12;
          pricePerMonth = '\$${monthlyPrice.toStringAsFixed(2)}/mo';
        }

        return SubscriptionPackage(
          id: package.identifier,
          title: isYearly ? 'Yearly' : 'Monthly',
          description: isYearly
              ? 'Best value - Save 50%'
              : 'Flexible monthly billing',
          period: isYearly ? SubscriptionPeriod.yearly : SubscriptionPeriod.monthly,
          price: product.priceString,
          pricePerMonth: pricePerMonth,
          hasTrial: isYearly,
          trialDays: isYearly ? 7 : 0,
          isMostPopular: isYearly,
          discountPercent: isYearly ? 50 : 0,
        );
      }).toList();
    } catch (e) {
      return _getDefaultPackages();
    }
  }

  List<SubscriptionPackage> _getDefaultPackages() {
    return const [
      SubscriptionPackage(
        id: yearlyProductId,
        title: 'Yearly',
        description: 'Best value - Save 50%',
        period: SubscriptionPeriod.yearly,
        price: '\$49.99/year',
        pricePerMonth: '\$4.17/mo',
        originalPrice: '\$99.99/year',
        hasTrial: true,
        trialDays: 7,
        isMostPopular: true,
        discountPercent: 50,
      ),
      SubscriptionPackage(
        id: monthlyProductId,
        title: 'Monthly',
        description: 'Flexible monthly billing',
        period: SubscriptionPeriod.monthly,
        price: '\$9.99/month',
        pricePerMonth: '\$9.99/mo',
      ),
    ];
  }

  /// Purchase a package
  Future<bool> purchase(String packageId) async {
    try {
      final offerings = await Purchases.getOfferings();
      final package = offerings.current?.availablePackages
          .firstWhere((p) => p.identifier == packageId);

      if (package == null) {
        throw Exception('Package not found');
      }

      final customerInfo = await Purchases.purchasePackage(package);
      await _syncEntitlement(customerInfo);

      return customerInfo.entitlements.all['premium']?.isActive ?? false;
    } catch (e) {
      if (e is PurchasesErrorCode) {
        if (e == PurchasesErrorCode.purchaseCancelledError) {
          return false; // User cancelled
        }
      }
      rethrow;
    }
  }

  /// Restore purchases
  Future<bool> restorePurchases() async {
    try {
      final customerInfo = await Purchases.restorePurchases();
      await _syncEntitlement(customerInfo);

      return customerInfo.entitlements.all['premium']?.isActive ?? false;
    } catch (e) {
      rethrow;
    }
  }

  /// Watch entitlement from Firestore
  Stream<Entitlement> watchEntitlement() {
    if (_userId == null) {
      return Stream.value(Entitlement(userId: ''));
    }

    return _entitlementsCollection.doc(_userId).snapshots().map((doc) {
      if (!doc.exists) {
        return Entitlement(userId: _userId!);
      }
      return Entitlement.fromFirestore(doc);
    });
  }

  /// Get current entitlement
  Future<Entitlement> getEntitlement() async {
    if (_userId == null) return Entitlement(userId: '');

    final doc = await _entitlementsCollection.doc(_userId).get();
    if (!doc.exists) {
      return Entitlement(userId: _userId!);
    }
    return Entitlement.fromFirestore(doc);
  }

  /// Check if user is premium
  Future<bool> isPremium() async {
    final entitlement = await getEntitlement();
    return entitlement.isPremium;
  }

  /// Sync entitlement from RevenueCat to Firestore
  Future<void> _syncEntitlement(CustomerInfo customerInfo) async {
    if (_userId == null) return;

    final premiumEntitlement = customerInfo.entitlements.all['premium'];
    final isActive = premiumEntitlement?.isActive ?? false;

    final entitlement = Entitlement(
      userId: _userId!,
      tier: isActive ? SubscriptionTier.premium : SubscriptionTier.free,
      status: _mapStatus(premiumEntitlement),
      period: premiumEntitlement?.productIdentifier.contains('yearly') == true
          ? SubscriptionPeriod.yearly
          : SubscriptionPeriod.monthly,
      productId: premiumEntitlement?.productIdentifier,
      originalTransactionId: premiumEntitlement?.originalPurchaseDate,
      purchaseDate: premiumEntitlement?.latestPurchaseDate != null
          ? DateTime.parse(premiumEntitlement!.latestPurchaseDate!)
          : null,
      expirationDate: premiumEntitlement?.expirationDate != null
          ? DateTime.parse(premiumEntitlement!.expirationDate!)
          : null,
      isTrialing: premiumEntitlement?.periodType == PeriodType.trial,
      willRenew: premiumEntitlement?.willRenew ?? false,
      store: customerInfo.originalAppUserId.contains('$RCBillingUser')
          ? 'play_store'
          : 'app_store',
      updatedAt: DateTime.now(),
    );

    await _entitlementsCollection.doc(_userId).set(entitlement.toFirestore());
  }

  SubscriptionStatus _mapStatus(EntitlementInfo? entitlement) {
    if (entitlement == null) return SubscriptionStatus.expired;

    if (entitlement.isActive) {
      if (entitlement.periodType == PeriodType.trial) {
        return SubscriptionStatus.trialing;
      }
      return SubscriptionStatus.active;
    }

    if (entitlement.unsubscribeDetectedAt != null) {
      return SubscriptionStatus.cancelled;
    }

    return SubscriptionStatus.expired;
  }

  /// Manual entitlement update (for server-side validation webhook)
  Future<void> updateEntitlement(Entitlement entitlement) async {
    await _entitlementsCollection.doc(entitlement.userId).set(
          entitlement.toFirestore(),
        );
  }

  /// Check feature access
  Future<bool> canAccessFeature(String feature) async {
    final entitlement = await getEntitlement();

    switch (feature) {
      case 'unlimited_habits':
        return entitlement.isPremium;
      case 'advanced_analytics':
        return entitlement.isPremium;
      case 'streak_freeze':
        return entitlement.isPremium;
      case 'custom_themes':
        return entitlement.isPremium;
      case 'smart_reminders':
        return entitlement.isPremium;
      case 'business_kpis':
        return entitlement.isPremium;
      case 'unlimited_gym_templates':
        return entitlement.isPremium;
      case 'export':
        return entitlement.isPremium;
      default:
        return true; // Free feature
    }
  }
}
