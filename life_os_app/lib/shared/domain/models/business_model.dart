import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'user_model.dart';

part 'business_model.freezed.dart';
part 'business_model.g.dart';

@freezed
class WeeklyKPI with _$WeeklyKPI {
  const WeeklyKPI._();

  const factory WeeklyKPI({
    required String id, // format: yyyy-Wxx (e.g., 2024-W01)
    required String userId,
    required String weekStart, // yyyy-MM-dd
    required String weekEnd,   // yyyy-MM-dd

    // Revenue Actions
    @Default(0) int salesCalls,
    @Default(0) int salesCallsTarget,
    @Default(0) int outreachMessages,
    @Default(0) int outreachTarget,
    @Default(0) int contentPosts,
    @Default(0) int contentTarget,
    @Default(0) int shippedFeatures,
    @Default(0) int shippedTarget,
    @Default(0) int meetingsHeld,
    @Default(0) int meetingsTarget,

    // KPI Inputs
    @Default(0.0) double revenue,
    @Default(0.0) double revenueTarget,
    @Default(0) int newLeads,
    @Default(0) int leadsTarget,
    @Default(0) int conversions,
    @Default(0) int conversionsTarget,
    @Default(0) int customersAcquired,
    @Default(0) int customersTarget,

    // Custom KPIs
    @Default([]) List<CustomKPI> customKPIs,

    // Calculated
    @Default(0.0) double executionScore, // 0-100
    String? notes,

    @TimestampConverter() DateTime? createdAt,
    @TimestampConverter() DateTime? updatedAt,
  }) = _WeeklyKPI;

  factory WeeklyKPI.fromJson(Map<String, dynamic> json) =>
      _$WeeklyKPIFromJson(json);

  factory WeeklyKPI.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WeeklyKPI.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }

  double calculateExecutionScore() {
    final scores = <double>[];

    if (salesCallsTarget > 0) {
      scores.add((salesCalls / salesCallsTarget).clamp(0.0, 1.0));
    }
    if (outreachTarget > 0) {
      scores.add((outreachMessages / outreachTarget).clamp(0.0, 1.0));
    }
    if (contentTarget > 0) {
      scores.add((contentPosts / contentTarget).clamp(0.0, 1.0));
    }
    if (shippedTarget > 0) {
      scores.add((shippedFeatures / shippedTarget).clamp(0.0, 1.0));
    }
    if (meetingsTarget > 0) {
      scores.add((meetingsHeld / meetingsTarget).clamp(0.0, 1.0));
    }
    if (revenueTarget > 0) {
      scores.add((revenue / revenueTarget).clamp(0.0, 1.5));
    }
    if (leadsTarget > 0) {
      scores.add((newLeads / leadsTarget).clamp(0.0, 1.0));
    }

    if (scores.isEmpty) return 0;
    return (scores.reduce((a, b) => a + b) / scores.length * 100);
  }
}

@freezed
class CustomKPI with _$CustomKPI {
  const factory CustomKPI({
    required String name,
    required double value,
    required double target,
    String? unit,
  }) = _CustomKPI;

  factory CustomKPI.fromJson(Map<String, dynamic> json) =>
      _$CustomKPIFromJson(json);
}

@freezed
class Lead with _$Lead {
  const Lead._();

  const factory Lead({
    required String id,
    required String userId,
    required String name,
    String? company,
    String? email,
    String? phone,
    String? source, // Where the lead came from
    @Default('new') String status, // new, contacted, qualified, proposal, closed, lost
    @Default(0.0) double dealValue,
    String? notes,
    @Default([]) List<String> tags,
    @TimestampConverter() DateTime? nextFollowUp,
    @TimestampConverter() DateTime? lastContacted,
    @TimestampConverter() DateTime? createdAt,
    @TimestampConverter() DateTime? updatedAt,
  }) = _Lead;

  factory Lead.fromJson(Map<String, dynamic> json) => _$LeadFromJson(json);

  factory Lead.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Lead.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }

  bool get needsFollowUp {
    if (nextFollowUp == null) return false;
    return DateTime.now().isAfter(nextFollowUp!);
  }
}

@freezed
class FollowUpTask with _$FollowUpTask {
  const FollowUpTask._();

  const factory FollowUpTask({
    required String id,
    required String userId,
    required String leadId,
    required String leadName,
    required String action, // call, email, meeting, etc.
    String? notes,
    @Default(false) bool isCompleted,
    @TimestampConverter() DateTime? dueDate,
    @TimestampConverter() DateTime? completedAt,
    @TimestampConverter() DateTime? createdAt,
  }) = _FollowUpTask;

  factory FollowUpTask.fromJson(Map<String, dynamic> json) =>
      _$FollowUpTaskFromJson(json);

  factory FollowUpTask.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FollowUpTask.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }
}

@freezed
class BusinessStats with _$BusinessStats {
  const factory BusinessStats({
    @Default(0.0) double totalRevenue,
    @Default(0.0) double monthlyRevenue,
    @Default(0.0) double weeklyRevenue,
    @Default(0) int totalLeads,
    @Default(0) int activeLeads,
    @Default(0.0) double avgExecutionScore,
    @Default([]) List<double> weeklyExecutionHistory, // Last 12 weeks
    @Default([]) List<double> revenueHistory, // Last 12 weeks
  }) = _BusinessStats;

  factory BusinessStats.fromJson(Map<String, dynamic> json) =>
      _$BusinessStatsFromJson(json);
}
