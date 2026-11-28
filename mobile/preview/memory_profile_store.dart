import 'package:sayremind/core/profile/profile_store.dart';
import 'package:sayremind/core/profile/user_profile.dart';

/// Hồ sơ giả nằm trong bộ nhớ.
class MemoryProfileStore implements ProfileStore {
  MemoryProfileStore([this.value]);

  UserProfile? value;

  @override
  Future<UserProfile?> read() async => value;

  @override
  Future<void> write(UserProfile profile) async => value = profile;

  @override
  Future<void> clear() async => value = null;
}
