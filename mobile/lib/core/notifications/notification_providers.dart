import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'local_notifier.dart';
import 'plugin_local_notifier.dart';

final localNotifierProvider = Provider<LocalNotifier>(
  (ref) => PluginLocalNotifier(),
);
