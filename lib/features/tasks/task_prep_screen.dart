import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../../core/theme.dart";
import "../rmv/link_opener.dart";
import "task_copy.dart";

class TaskPrepScreen extends StatefulWidget {
  const TaskPrepScreen({
    super.key,
    required this.language,
    required this.storageKey,
    required this.title,
    required this.intro,
    required this.officialUrl,
    required this.packetSteps,
  });

  final String language;
  final String storageKey;
  final String title;
  final String intro;
  final String officialUrl;
  final List<String> Function(String name, String city, String detail)
  packetSteps;

  @override
  State<TaskPrepScreen> createState() => _TaskPrepScreenState();
}

class _TaskPrepScreenState extends State<TaskPrepScreen> {
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _detail = TextEditingController();
  bool _ready = false;
  bool _showPacket = false;

  TaskCopy get copy => TaskCopy.of(widget.language);

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    _name.text = prefs.getString("${widget.storageKey}.name") ?? "";
    _city.text = prefs.getString("${widget.storageKey}.city") ?? "";
    _detail.text = prefs.getString("${widget.storageKey}.detail") ?? "";
    setState(() => _ready = true);
  }

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _detail.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("${widget.storageKey}.name", _name.text.trim());
    await prefs.setString("${widget.storageKey}.city", _city.text.trim());
    await prefs.setString("${widget.storageKey}.detail", _detail.text.trim());
    setState(() => _showPacket = true);
  }

  Future<void> _openOfficial() async {
    final opened = await const LinkOpener().open(widget.officialUrl);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${copy.cannotOpen} ${widget.officialUrl}"),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConductorColors.ivory,
      appBar: AppBar(title: Text(widget.title)),
      body: !_ready
          ? const Center(
              child: CircularProgressIndicator(color: ConductorColors.sage),
            )
          : _showPacket
          ? _packet()
          : _form(),
    );
  }

  Widget _form() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(widget.intro, style: const TextStyle(height: 1.45, fontSize: 16)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF3EBE0),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(copy.privacyNote, style: const TextStyle(height: 1.4)),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _name,
          decoration: InputDecoration(
            labelText: copy.fullName,
            filled: true,
            fillColor: ConductorColors.paper,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _city,
          decoration: InputDecoration(
            labelText: copy.city,
            filled: true,
            fillColor: ConductorColors.paper,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _detail,
          decoration: InputDecoration(
            labelText: copy.detail,
            filled: true,
            fillColor: ConductorColors.paper,
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(
            backgroundColor: ConductorColors.sage,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: Text(copy.savePacket),
        ),
      ],
    );
  }

  Widget _packet() {
    final steps = widget.packetSteps(
      _name.text.trim(),
      _city.text.trim(),
      _detail.text.trim(),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          copy.packetTitle,
          style: const TextStyle(
            fontFamily: "Fraunces",
            fontSize: 28,
            color: ConductorColors.deep,
          ),
        ),
        const SizedBox(height: 8),
        Text(copy.packetIntro, style: const TextStyle(height: 1.45)),
        const SizedBox(height: 16),
        ...steps.map(
          (step) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "•  ",
                  style: TextStyle(
                    color: ConductorColors.clay,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Expanded(
                  child: Text(step, style: const TextStyle(height: 1.4)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _openOfficial,
          style: FilledButton.styleFrom(
            backgroundColor: ConductorColors.sage,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: Text(copy.openOfficial),
        ),
        TextButton(
          onPressed: () => setState(() => _showPacket = false),
          child: Text(copy.back),
        ),
      ],
    );
  }
}
