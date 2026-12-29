import "package:flutter_riverpod/flutter_riverpod.dart";

import "../models/user_profile.dart";
import "../services/profile_store.dart";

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
    Future<void>.microtask(_restore);
    return const ProfileState(ready: false, profile: UserProfile.empty);
  }

  Future<void> _restore() async {
    final profile = await ref.read(profileStoreProvider).load();
    state = ProfileState(ready: true, profile: profile);
  }

  Future<void> save(UserProfile profile) async {
    state = ProfileState(ready: true, profile: profile);
    await ref.read(profileStoreProvider).save(profile);
  }
}
