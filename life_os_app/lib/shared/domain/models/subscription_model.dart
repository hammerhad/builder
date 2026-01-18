import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'user_model.dart';

part 'subscription_model.freezed.dart';
part 'subscription_model.g.dart';

enum SubscriptionTier {
  free,
  premium,
}

enum SubscriptionPeriod {
  monthly,
  yearly,
}

enum SubscriptionStatus {
  active,
  expired,
  cancelled,
  paused,
  trialing,
}

@freezed
class Entitlement with _$Entitlement {
  const Entitlement._();

  const factory Entitlement({
    required String userId,
    @Default(SubscriptionTier.free) SubscriptionTier tier,
    @Default(SubscriptionStatus.active) SubscriptionStatus status,
    SubscriptionPeriod? period,
    String? productId,
    String? originalTransactionId,
    @TimestampConverter() DateTime? purchaseDate,
    @TimestampConverter() DateTime? expirationDate,
    @TimestampConverter() DateTime? trialEndDate,
    @Default(false) bool isTrialing,
    @Default(false) bool willRenew,
    String? store, // app_store, play_store
    @TimestampConverter() DateTime? updatedAt,
  }) = _Entitlement;

  factory Entitlement.fromJson(Map<String, dynamic> json) =>
      _$EntitlementFromJson(json);

  factory Entitlement.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Entitlement.fromJson({...data, 'userId': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('userId');
    return json;
  }

  bool get isPremium =>
      tier == SubscriptionTier.premium &&
      (status == SubscriptionStatus.active || status == SubscriptionStatus.trialing);

  bool get isExpired =>
      expirationDate != null && DateTime.now().isAfter(expirationDate!);

  int get daysRemaining {
    if (expirationDate == null) return 0;
    return expirationDate!.difference(DateTime.now()).inDays;
  }
}

@freezed
class SubscriptionPackage with _$SubscriptionPackage {
  const factory SubscriptionPackage({
    required String id,
    required String title,
    required String description,
    required SubscriptionPeriod period,
    required String price,
    required String pricePerMonth,
    String? originalPrice, // For showing discount
    @Default(false) bool hasTrial,
    @Default(0) int trialDays,
    @Default(false) bool isMostPopular,
    @Default(0) int discountPercent,
  }) = _SubscriptionPackage;

  factory SubscriptionPackage.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionPackageFromJson(json);
}

/// Feature gates for premium
class FeatureGates {
  FeatureGates._();

  // Free tier limits
  static const int freeHabitsLimit = 5;
  static const int freeTasksPerMonth = 30;
  static const int freeGymTemplates = 1;

  // Feature checks
  static bool canCreateHabit(int currentCount, bool isPremium) {
    if (isPremium) return true;
    return currentCount < freeHabitsLimit;
  }

  static bool canCreateTask(int tasksThisMonth, bool isPremium) {
    if (isPremium) return true;
    return tasksThisMonth < freeTasksPerMonth;
  }

  static bool canCreateGymTemplate(int currentCount, bool isPremium) {
    if (isPremium) return true;
    return currentCount < freeGymTemplates;
  }

  static bool hasAdvancedAnalytics(bool isPremium) => isPremium;
  static bool hasStreakFreeze(bool isPremium) => isPremium;
  static bool hasCustomThemes(bool isPremium) => isPremium;
  static bool hasSmartReminders(bool isPremium) => isPremium;
  static bool hasBusinessKPIs(bool isPremium) => isPremium;
  static bool hasExport(bool isPremium) => isPremium;
  static bool hasUnlimitedBackups(bool isPremium) => isPremium;
}

/// Premium features list for paywall
class PremiumFeature {
  final String icon;
  final String title;
  final String description;

  const PremiumFeature({
    required this.icon,
    required this.title,
    required this.description,
  });

  static const List<PremiumFeature> allFeatures = [
    PremiumFeature(
      icon: '♾️',
      title: 'Unlimited Habits & Tasks',
      description: 'Track everything without limits',
    ),
    PremiumFeature(
      icon: '📊',
      title: 'Advanced Analytics',
      description: 'Deep insights, correlations, and trends',
    ),
    PremiumFeature(
      icon: '🔥',
      title: 'Streak Freeze',
      description: 'Protect your streaks on off days',
    ),
    PremiumFeature(
      icon: '🎨',
      title: 'Custom Themes',
      description: 'Personalize your experience',
    ),
    PremiumFeature(
      icon: '⏰',
      title: 'Smart Reminders',
      description: 'AI-powered reminder timing',
    ),
    PremiumFeature(
      icon: '💼',
      title: 'Business KPIs',
      description: 'Track revenue and execution',
    ),
    PremiumFeature(
      icon: '🏋️',
      title: 'Unlimited Gym Templates',
      description: 'Create as many workouts as you need',
    ),
    PremiumFeature(
      icon: '📤',
      title: 'Data Export',
      description: 'Export your data anytime',
    ),
  ];
}
