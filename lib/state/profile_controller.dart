import "package:flutter_riverpod/flutter_riverpod.dart";

import "../models/user_profile.dart";
import "../services/account_auth.dart";
import "../services/profile_store.dart";
import "auth_controller.dart";

final profileStoreProvider = Provider<ProfileStore>((ref) => ProfileStore());

final profileControllerProvider =
    NotifierProvider<ProfileController, ProfileState>(ProfileController.new);

class ProfileState {
  const ProfileState({required this.ready, required this.profile});

  final bool ready;
  final UserProfile profile;
}

class ProfileController extends Notifier<ProfileState> {
  @override
  ProfileState build() {
    ref.listen(authControllerProvider, (previous, next) {
      if (previous?.signedIn != next.signedIn ||
          previous?.email != next.email) {
        Future<void>.microtask(_restore);
      }
    });
    Future<void>.microtask(_restore);
    return const ProfileState(ready: false, profile: UserProfile.empty);
  }

  Future<void> _restore() async {
    state = const ProfileState(ready: false, profile: UserProfile.empty);
    final auth = ref.read(authControllerProvider);
    if (auth.requiresAccount && !auth.signedIn) {
      final local = await ref.read(profileStoreProvider).loadLocal();
      state = ProfileState(ready: true, profile: local);
      return;
    }
    final profile = await ref.read(profileStoreProvider).load();
    state = ProfileState(ready: true, profile: profile);
  }

  Future<void> save(UserProfile profile) async {
    state = ProfileState(ready: true, profile: profile);
    await ref.read(profileStoreProvider).save(profile);
  }

  Future<void> setLanguage(String language) async {
    final next = LocaleConfig.normalize(language);
    final current = state.profile;
    final countries = LocaleConfig.countriesFor(next);
    final country = countries.any((item) => item.code == current.countryCode)
        ? LocaleConfig.country(current.countryCode, language: next)
        : LocaleConfig.country(
            LocaleConfig.defaultCountryFor(next),
            language: next,
          );
    await save(
      current.copyWith(
        language: next,
        countryCode: country.code,
        dialect: country.dialect,
        languageChosen: true,
      ),
    );
    await AccountAuth.updateLanguageMetadata(next);
  }
}
