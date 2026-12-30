import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../rmv/link_opener.dart";
import "state_dmvs.dart";
import "task_copy.dart";

class StatePickerScreen extends StatefulWidget {
  const StatePickerScreen({super.key, required this.language});

  final String language;

  @override
  State<StatePickerScreen> createState() => _StatePickerScreenState();
}

class _StatePickerScreenState extends State<StatePickerScreen> {
  String _query = "";

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final copy = TaskCopy.of(widget.language);
    final query = _query.trim().toLowerCase();
    final states = StateDmvs.all.where((state) {
      if (query.isEmpty) return true;
      return state.name.toLowerCase().contains(query) ||
          state.code.toLowerCase().contains(query) ||
          state.agency.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      appBar: AppBar(title: Text(copy.chooseState)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: copy.searchStates,
                filled: true,
                fillColor: ElpisColors.paper,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: states.length,
              itemBuilder: (context, index) {
                final state = states[index];
                return ListTile(
                  title: Text(state.name),
                  subtitle: Text(state.agency),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () async {
                    final opened = await const LinkOpener().open(state.url);
                    if (!opened && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("${copy.cannotOpen} ${state.url}"),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
