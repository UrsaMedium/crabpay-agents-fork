import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Pops the current route when history exists, otherwise navigates to
/// [fallbackPath] so direct deep links and browser refreshes never dead-end.
void safePopOrGo(BuildContext context, String fallbackPath) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallbackPath);
  }
}
