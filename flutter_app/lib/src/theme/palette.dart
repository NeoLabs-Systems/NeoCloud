import 'package:flutter/widgets.dart';
import 'package:neolabs_flutter/neolabs_flutter.dart' as neolabs;

/// Resolves the active [NeoCloudPalette] for the given [brightness].
NeoCloudPalette paletteFor(Brightness brightness) =>
    neolabs.paletteFor(brightness);

/// Canonical NeoLabs color tokens shared directly from `neolabs_flutter`.
typedef NeoCloudPalette = neolabs.NeoLabsPalette;

const NeoCloudPalette darkPalette = neolabs.darkPalette;
const NeoCloudPalette lightPalette = neolabs.lightPalette;
