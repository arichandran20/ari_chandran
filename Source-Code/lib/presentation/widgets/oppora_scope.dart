import 'package:material_ui/material_ui.dart';

import '../controllers/oppora_controller.dart';

class OpporaScope extends InheritedNotifier<OpporaController> {
  const OpporaScope({
    super.key,
    required OpporaController controller,
    required super.child,
  }) : super(notifier: controller);

  static OpporaController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<OpporaScope>();
    assert(scope != null, 'No OpporaScope found in widget tree.');
    return scope!.notifier!;
  }
}
