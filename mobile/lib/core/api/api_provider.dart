import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'lifelink_api.dart';

final lifeLinkApiProvider = Provider<LifeLinkApi>((ref) {
  return const MockLifeLinkApi();
});
