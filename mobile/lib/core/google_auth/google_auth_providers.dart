import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'google_auth_client.dart';
import 'google_sign_in_client.dart';

final googleAuthClientProvider = Provider<GoogleAuthClient>(
  (ref) => GoogleSignInClient(),
);
