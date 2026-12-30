import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../models/task_plan.dart";
import "../../services/guide_service.dart";
import "../../services/sync_failure.dart";
import "../../services/task_plan_store.dart";
import "../../state/chat_controller.dart";
import "../../state/profile_controller.dart";
import "../chat/chat_screen.dart";
import "../rmv/link_opener.dart";
import "guide_copy.dart";
import "legal_disclaimer.dart";

class TaskGuideScreen extends ConsumerStatefulWidget {
  const TaskGuideScreen({
    super.key,
    required this.language,
    required this.goal,
    this.conversationId,
    this.planId,
    this.guideService = const GuideService(),
    this.store = const TaskPlanStore(),
  });

  final String language;
  final String goal;
  final String? conversationId;
  final String? planId;
  final GuideService guideService;
  final TaskPlanStore store;

  @override
  ConsumerState<TaskGuideScreen> createState() => _TaskGuideScreenState();
}

class _TaskGuideScreenState extends ConsumerState<TaskGuideScreen> {
  final _followUp = TextEditingController();
  TaskPlan? _plan;
  String? _error;
  String? _saveNote;
  bool _loading = true;

  GuideCopy get copy => GuideCopy.of(widget.language);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _followUp.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final existing = await widget.store.matching(
        planId: widget.planId,
        conversationId: widget.conversationId,
        goal: widget.goal,
      );
      if (existing != null) {
        setState(() {
          _plan = existing;
          _loading = false;
        });
        return;
      }
      final profile = ref.read(profileControllerProvider).profile;
      final plan = await widget.guideService.buildTaskPlan(
        goal: widget.goal,
        language: widget.language,
        conversationId: widget.conversationId,
        planId: widget.planId,
        stateCode: profile.stateCode,
      );
      if (!mounted) return;
      setState(() {
        _plan = plan;
        _loading = false;
      });
      try {
        await widget.store.save(plan);
        if (!mounted) return;
        setState(() {
          _saveNote = widget.guideService.usesLive
              ? copy.progressSaved
              : copy.progressLocal;
        });
      } on SyncFailure {
        if (!mounted) return;
        setState(() => _saveNote = copy.progressLocal);
      }
    } on GuideFailure {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = copy.planFailed;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = copy.planFailed;
      });
    }
  }

  Future<void> _toggle(TaskStep step, bool checked) async {
    final plan = _plan;
    if (plan == null) return;
    final ids = [...plan.checkedStepIds];
    if (checked) {
      if (!ids.contains(step.id)) ids.add(step.id);
    } else {
      ids.remove(step.id);
    }
    final next = plan.copyWith(
      checkedStepIds: ids,
      updatedAt: DateTime.now(),
    );
    setState(() => _plan = next);
    try {
      await widget.store.save(next);
      if (!mounted) return;
      setState(() {
        _saveNote = widget.guideService.usesLive
            ? copy.progressSaved
            : copy.progressLocal;
      });
    } on SyncFailure {
      if (!mounted) return;
      setState(() => _saveNote = copy.progressLocal);
    }
  }

  Future<void> _open(String url) async {
    final opened = await const LinkOpener().open(url);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${copy.cannotOpen} $url")),
      );
    }
  }

  Future<void> _askElpis() async {
    final text = _followUp.text.trim();
    if (text.isEmpty) return;
    final chat = ref.read(chatControllerProvider.notifier);
    var plan = _plan;
    var conversationId = plan?.conversationId ?? widget.conversationId;
    if (conversationId != null) {
      await chat.openConversation(conversationId);
      if (ref.read(chatControllerProvider).activeId != conversationId) {
        conversationId = null;
      }
    }
    if (conversationId == null) {
      await chat.startNewChat();
    }
    if (!mounted) return;
    _followUp.clear();
    final opened = Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ChatScreen()),
    );
    await chat.send(text, taskPlanId: plan?.id);
    final activeId = ref.read(chatControllerProvider).activeId;
    if (plan != null && activeId != null && plan.conversationId != activeId) {
      plan = plan.copyWith(conversationId: activeId, updatedAt: DateTime.now());
      _plan = plan;
      try {
        await widget.store.save(plan);
      } on SyncFailure {
        // Local copy still keeps the conversation link.
      }
    }
    await opened;
  }

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      appBar: AppBar(title: Text(_plan?.title ?? copy.checklistTitle)),
      body: _loading
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: ElpisColors.sage),
                  const SizedBox(height: 12),
                  Text(copy.loadingPlan),
                ],
              ),
            )
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(onPressed: _load, child: Text(copy.retry)),
                  ],
                ),
              ),
            )
          : _body(_plan!),
    );
  }

  Widget _body(TaskPlan plan) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        LegalDisclaimer(
          language: widget.language,
          immigration: plan.isImmigration,
        ),
        const SizedBox(height: 16),
        Text(
          plan.summary,
          style: const TextStyle(height: 1.45, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Text(
          copy.progressLabel(plan.doneCount, plan.steps.length),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: ElpisColors.sage,
          ),
        ),
        if (_saveNote != null) ...[
          const SizedBox(height: 4),
          Text(_saveNote!, style: TextStyle(color: ElpisColors.muted)),
        ],
        const SizedBox(height: 16),
        ...plan.steps.map((step) {
          final checked = plan.checkedStepIds.contains(step.id);
          return CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: checked,
            onChanged: (value) => _toggle(step, value ?? false),
            title: Text(
              step.title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                decoration: checked ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (step.detail.isNotEmpty) Text(step.detail),
                if (step.where.isNotEmpty)
                  Text(
                    step.where,
                    style: TextStyle(color: ElpisColors.muted),
                  ),
                if (step.deadline.isNotEmpty)
                  Text(
                    step.deadline,
                    style: TextStyle(color: ElpisColors.muted),
                  ),
              ],
            ),
          );
        }),
        if (plan.documents.isNotEmpty) ...[
          const SizedBox(height: 12),
          _section(copy.documents, plan.documents),
        ],
        if (plan.deadlines.isNotEmpty) ...[
          const SizedBox(height: 12),
          _section(copy.deadlines, plan.deadlines),
        ],
        if (plan.locations.isNotEmpty) ...[
          const SizedBox(height: 12),
          _section(copy.locations, plan.locations),
        ],
        if (plan.officialLinks.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            copy.officialLinks,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(copy.officialHandoff, style: const TextStyle(height: 1.4)),
          const SizedBox(height: 8),
          ...plan.officialLinks.map(
            (link) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                onPressed: () => _open(link.url),
                child: Text(link.label),
              ),
            ),
          ),
        ],
        const SizedBox(height: 18),
        Text(
          copy.askFollowUp,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _followUp,
          decoration: InputDecoration(
            hintText: copy.followUpHint,
            filled: true,
            fillColor: ElpisColors.paper,
          ),
          onSubmitted: (_) => _askElpis(),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _askElpis,
          style: FilledButton.styleFrom(backgroundColor: ElpisColors.sage),
          child: Text(copy.askFollowUp),
        ),
      ],
    );
  }

  Widget _section(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text("• $item", style: const TextStyle(height: 1.4)),
          ),
        ),
      ],
    );
  }
}

class TaskStartScreen extends StatefulWidget {
  const TaskStartScreen({
    super.key,
    required this.language,
    this.initialGoal = "",
  });

  final String language;
  final String initialGoal;

  @override
  State<TaskStartScreen> createState() => _TaskStartScreenState();
}

class _TaskStartScreenState extends State<TaskStartScreen> {
  late final TextEditingController _goal;

  @override
  void initState() {
    super.initState();
    _goal = TextEditingController(text: widget.initialGoal);
  }

  @override
  void dispose() {
    _goal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final copy = GuideCopy.of(widget.language);
    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      appBar: AppBar(title: Text(copy.makeChecklist)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          LegalDisclaimer(language: widget.language),
          const SizedBox(height: 16),
          Text(copy.goalLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          TextField(
            controller: _goal,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              filled: true,
              fillColor: ElpisColors.paper,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              final goal = _goal.text.trim();
              if (goal.isEmpty) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => TaskGuideScreen(
                    language: widget.language,
                    goal: goal,
                  ),
                ),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: ElpisColors.sage),
            child: Text(copy.startChecklist),
          ),
        ],
      ),
    );
  }
}
