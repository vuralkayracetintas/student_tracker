import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> loadAppFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  for (final family in ['Fraunces', 'DM Sans']) {
    final file = family.replaceAll(' ', '');
    await (FontLoader(
      family,
    )..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
  }
}
