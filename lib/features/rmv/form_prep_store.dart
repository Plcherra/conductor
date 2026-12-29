import "dart:convert";

import "package:shared_preferences/shared_preferences.dart";

import "../../services/conductor_supabase.dart";
import "../../services/local_keys.dart";

class FormPrepDraft {
  const FormPrepDraft({
    this.fullName = "",
    this.city = "",
    this.expires = "",
    this.account = "unsure",
    this.realId = false,
    this.hasId = false,
    this.hasAddress = false,
    this.hasLicense = false,
  });

  final String fullName;
  final String city;
  final String expires;
  final String account;
  final bool realId;
  final bool hasId;
  final bool hasAddress;
  final bool hasLicense;

  Map<String, dynamic> toJson() => {
    "fullName": fullName,
    "city": city,
    "expires": expires,
    "account": account,
    "realId": realId,
    "hasId": hasId,
    "hasAddress": hasAddress,
    "hasLicense": hasLicense,
  };

  factory FormPrepDraft.fromJson(Map<String, dynamic> json) {
    return FormPrepDraft(
      fullName: json["fullName"] as String? ?? "",
      city: json["city"] as String? ?? "",
      expires: json["expires"] as String? ?? "",
      account: json["account"] as String? ?? "unsure",
      realId: json["realId"] == true,
      hasId: json["hasId"] == true,
      hasAddress: json["hasAddress"] == true,
      hasLicense: json["hasLicense"] == true,
    );
  }
}

class FormPrepStore {
  Future<FormPrepDraft> load() async {
    await ConductorSupabase.claimLocalKeys(LocalKeys.userScoped);
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(ConductorSupabase.localKey(LocalKeys.formPrep));
    if (raw == null || raw.isEmpty) return const FormPrepDraft();
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return const FormPrepDraft();
    return FormPrepDraft.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> save(FormPrepDraft draft) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      ConductorSupabase.localKey(LocalKeys.formPrep),
      jsonEncode(draft.toJson()),
    );
  }
}
