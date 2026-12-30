class TaskStep {
  const TaskStep({
    required this.id,
    required this.title,
    this.detail = "",
    this.where = "",
    this.deadline = "",
  });

  final String id;
  final String title;
  final String detail;
  final String where;
  final String deadline;

  factory TaskStep.fromJson(Map<String, dynamic> json) {
    return TaskStep(
      id: (json["id"] as String?)?.trim().isNotEmpty == true
          ? json["id"] as String
          : "s",
      title: json["title"] as String? ?? "",
      detail: json["detail"] as String? ?? "",
      where: json["where"] as String? ?? "",
      deadline: json["deadline"] as String? ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "detail": detail,
    "where": where,
    "deadline": deadline,
  };
}

class OfficialLink {
  const OfficialLink({required this.label, required this.url});

  final String label;
  final String url;

  factory OfficialLink.fromJson(Map<String, dynamic> json) {
    return OfficialLink(
      label: json["label"] as String? ?? "",
      url: json["url"] as String? ?? "",
    );
  }

  Map<String, dynamic> toJson() => {"label": label, "url": url};
}

class TaskPlan {
  const TaskPlan({
    required this.id,
    required this.goal,
    required this.language,
    required this.title,
    required this.summary,
    required this.topic,
    required this.steps,
    required this.documents,
    required this.officialLinks,
    required this.deadlines,
    required this.locations,
    required this.checkedStepIds,
    required this.updatedAt,
    this.conversationId,
    this.source = "local",
  });

  final String id;
  final String? conversationId;
  final String goal;
  final String language;
  final String title;
  final String summary;
  final String topic;
  final List<TaskStep> steps;
  final List<String> documents;
  final List<OfficialLink> officialLinks;
  final List<String> deadlines;
  final List<String> locations;
  final List<String> checkedStepIds;
  final DateTime updatedAt;
  final String source;

  bool get isImmigration => topic == "immigration";

  int get doneCount =>
      steps.where((step) => checkedStepIds.contains(step.id)).length;

  TaskPlan copyWith({
    List<String>? checkedStepIds,
    DateTime? updatedAt,
    String? conversationId,
  }) {
    return TaskPlan(
      id: id,
      conversationId: conversationId ?? this.conversationId,
      goal: goal,
      language: language,
      title: title,
      summary: summary,
      topic: topic,
      steps: steps,
      documents: documents,
      officialLinks: officialLinks,
      deadlines: deadlines,
      locations: locations,
      checkedStepIds: checkedStepIds ?? this.checkedStepIds,
      updatedAt: updatedAt ?? this.updatedAt,
      source: source,
    );
  }

  factory TaskPlan.fromJson(Map<String, dynamic> json) {
    return TaskPlan(
      id: json["id"] as String? ?? "",
      conversationId: json["conversationId"] as String? ??
          json["conversation_id"] as String?,
      goal: json["goal"] as String? ?? "",
      language: json["language"] as String? ?? "pt",
      title: json["title"] as String? ?? "",
      summary: json["summary"] as String? ?? "",
      topic: json["topic"] as String? ?? "general",
      steps: _maps(json["steps"] ?? json["checklist"])
          .map(TaskStep.fromJson)
          .toList(),
      documents: _strings(json["documents"]),
      officialLinks: _maps(json["officialLinks"] ?? json["official_links"])
          .map(OfficialLink.fromJson)
          .where((link) => link.url.startsWith("https://"))
          .toList(),
      deadlines: _strings(json["deadlines"]),
      locations: _strings(json["locations"]),
      checkedStepIds: _strings(json["checkedStepIds"] ?? json["checked_step_ids"]),
      updatedAt:
          DateTime.tryParse(
            (json["updatedAt"] ?? json["updated_at"])?.toString() ?? "",
          ) ??
          DateTime.now(),
      source: json["source"] as String? ?? "local",
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "conversationId": conversationId,
    "goal": goal,
    "language": language,
    "title": title,
    "summary": summary,
    "topic": topic,
    "steps": steps.map((step) => step.toJson()).toList(),
    "documents": documents,
    "officialLinks": officialLinks.map((link) => link.toJson()).toList(),
    "deadlines": deadlines,
    "locations": locations,
    "checkedStepIds": checkedStepIds,
    "updatedAt": updatedAt.toIso8601String(),
    "source": source,
  };

  static List<Map<String, dynamic>> _maps(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static List<String> _strings(Object? value) {
    if (value is! List) return const [];
    return value.map((item) => item.toString()).toList();
  }
}
