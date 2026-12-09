import 'dart:async';

import 'package:google_fonts/google_fonts.dart';

/// Runs before every test file: like the app (lib/main.dart), fonts used
/// through GoogleFonts come from the bundled assets, never the network.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  await testMain();
}
