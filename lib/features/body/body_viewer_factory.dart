import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/body/body_view_controller.dart';
import 'viewer/webview_body_controller.dart';

/// Makes the 3D viewer for a Body Insights screen; tests override it with a fake.
final bodyViewControllerFactoryProvider =
    Provider<BodyViewController Function()>((ref) => WebViewBodyController.new);
