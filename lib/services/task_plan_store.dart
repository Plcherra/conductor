import "dart:convert";

import "package:shared_preferences/shared_preferences.dart";

import "../models/task_plan.dart";
import "elpis_supabase.dart";
import "sync_failure.dart";

class TaskPlanStore {
  const TaskPlanStore();

  static const _key = "elpis.task_plans.v1";

  Future<List<TaskPlan>> load() async {
    final local = await _loadLocal();
    final remote = await _loadRemote();
    if (remote == null) return local;
    final merged = <String, TaskPlan>{
      for (final plan in remote) plan.id: plan,
    };
    for (final plan in local) {
      final existing = merged[plan.id];
      if (existing == null || plan.updatedAt.isAfter(existing.updatedAt)) {
        merged[plan.id] = plan;
      }
    }
    final result = merged.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    await _saveLocal(result);
    return result;
  }

  Future<TaskPlan?> byId(String id) async {
    final plans = await load();
    for (final plan in plans) {
      if (plan.id == id) return plan;
    }
    return null;
  }

  Future<TaskPlan?> matching({
    String? planId,
    String? conversationId,
    required String goal,
  }) async {
    final plans = await load();
    if (planId != null) {
      for (final plan in plans) {
        if (plan.id == planId) return plan;
      }
    }
    final needle = goal.trim().toLowerCase();
    for (final plan in plans) {
      if (conversationId != null &&
          plan.conversationId == conversationId &&
          plan.goal.trim().toLowerCase() == needle) {
        return plan;
      }
    }
    for (final plan in plans) {
      if (plan.goal.trim().toLowerCase() == needle) return plan;
    }
    return null;
  }

  Future<void> save(TaskPlan plan) async {
    final plans = await _loadLocal();
    final next = [
      plan,
      ...plans.where((item) => item.id != plan.id),
    ];
    await _saveLocal(next);
    await _saveRemote(plan);
  }

  Future<List<TaskPlan>> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(ElpisSupabase.localKey(_key));
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((item) => TaskPlan.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> _saveLocal(List<TaskPlan> plans) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      ElpisSupabase.localKey(_key),
      jsonEncode(plans.map((plan) => plan.toJson()).toList()),
    );
  }

  Future<List<TaskPlan>?> _loadRemote() async {
    final client = ElpisSupabase.client;
    final userId = ElpisSupabase.userId;
    if (client == null || userId == null) return null;
    try {
      final rows = await client
          .from("task_plans")
          .select()
          .eq("user_id", userId)
          .order("updated_at", ascending: false);
      return rows
          .map((row) => TaskPlan.fromJson(Map<String, dynamic>.from(row)))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveRemote(TaskPlan plan) async {
    final client = ElpisSupabase.client;
    final userId = ElpisSupabase.userId;
    if (client == null || userId == null) return;
    try {
      await client.from("task_plans").upsert({
        "id": plan.id,
        "user_id": userId,
        "conversation_id": plan.conversationId,
        "goal": plan.goal,
        "language": plan.language,
        "title": plan.title,
        "summary": plan.summary,
        "topic": plan.topic,
        "checklist": plan.steps.map((step) => step.toJson()).toList(),
        "documents": plan.documents,
        "official_links": plan.officialLinks.map((link) => link.toJson()).toList(),
        "deadlines": plan.deadlines,
        "locations": plan.locations,
        "checked_step_ids": plan.checkedStepIds,
        "updated_at": plan.updatedAt.toUtc().toIso8601String(),
      });
    } catch (_) {
      throw const SyncFailure();
    }
  }
}
