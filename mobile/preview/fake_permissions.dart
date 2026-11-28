import 'package:sayremind/core/permissions/app_permission.dart';
import 'package:sayremind/core/permissions/guide_store.dart';
import 'package:sayremind/core/permissions/permission_gateway.dart';

/// Quyền giả: mặc định thiếu hai mục, xin là bật.
class FakePermissionGateway implements PermissionGateway {
  FakePermissionGateway({
    Set<AppPermission> missing = const {
      AppPermission.fullScreen,
      AppPermission.battery,
    },
  }) : _missing = {...missing};

  final Set<AppPermission> _missing;
  final List<AppPermission> requested = [];

  /// Khác null thì mọi lời hỏi ném lỗi này.
  Exception? failure;

  @override
  Future<bool> isGranted(AppPermission permission) async {
    final error = failure;
    if (error != null) throw error;
    return !_missing.contains(permission);
  }

  @override
  Future<void> request(AppPermission permission) async {
    requested.add(permission);
    _missing.remove(permission);
  }
}

class MemoryGuideStore implements GuideStore {
  /// [usageSeen] bỏ trống thì giống [seen].
  MemoryGuideStore({this.seen = false, bool? usageSeen})
    : usageSeen = usageSeen ?? seen;

  bool seen;
  bool usageSeen;

  @override
  Future<bool> isUsageSeen() async => usageSeen;

  @override
  Future<void> markUsageSeen() async => usageSeen = true;

  @override
  Future<bool> isSeen() async => seen;

  @override
  Future<void> markSeen() async => seen = true;
}
