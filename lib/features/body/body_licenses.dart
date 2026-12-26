import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Credit line for the 3D bodies (CC BY 4.0 asks for the source, the licence and the changes).
const anatomyCredit =
    'Anatomy: BodyParts3D © The Database Center for Life Science (CC BY 4.0); '
    'female organs: Human Reference Atlas 3D Reference Organs, HuBMAP (CC BY 4.0); '
    'female body: MakeHuman (CC0). Modified by open-anatomy-3d (CC BY 4.0). '
    'Simplified for mobile, and a thyroid gland added, by Health Keeper.';

const anatomyLicenceUrl = 'https://creativecommons.org/licenses/by/4.0/';

/// Adds Body Insights' bundled models and libraries to the app's licences page.
void registerBodyLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(
      ['Body Insights 3D anatomy'],
      '$anatomyCredit\n\nCreative Commons Attribution 4.0 International: '
      '$anatomyLicenceUrl\n\nThe models show typical anatomy for learning and '
      'orientation. They are not a medical device.',
    );
    for (final (name, file) in const [
      ('three.js', 'three.txt'),
      ('meshoptimizer', 'meshoptimizer.txt'),
      ('PDF.js', 'pdfjs.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks(
          [name], await rootBundle.loadString('assets/licenses/$file'));
    }
  });
}
