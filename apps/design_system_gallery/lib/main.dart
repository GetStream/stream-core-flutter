import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:marionette_flutter/marionette_flutter.dart';

import 'app/gallery_app.dart';
import 'core/gallery_title.dart';

void main() {
  // MarionetteBinding can't be combined with GalleryBinding, so debug builds may
  // still show Widgetbook's title.
  if (kDebugMode) {
    MarionetteBinding.ensureInitialized();
  } else {
    GalleryBinding.ensureInitialized();
  }
  runApp(const StreamDesignSystemGallery());
}
