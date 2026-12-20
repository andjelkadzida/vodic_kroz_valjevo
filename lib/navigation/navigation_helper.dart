import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

PageRoute<void> _pageRoute(
  BuildContext context,
  Widget page, {
  RouteSettings? settings,
}) {
  if (MediaQuery.disableAnimationsOf(context)) {
    return PageRouteBuilder<void>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    );
  }
  return CupertinoPageRoute<void>(
    builder: (context) => page,
    settings: settings,
  );
}

void navigateTo(BuildContext context, Widget page) {
  String routeName = page.runtimeType.toString();

  // Check if the current route is the same as the target route
  bool isCurrentRouteTarget = false;
  if (Navigator.canPop(context)) {
    final currentRoute = ModalRoute.of(context);
    if (currentRoute?.settings.name == routeName) {
      isCurrentRouteTarget = true;
    }
  }

  // Only navigate if the current route is not the target route
  if (!isCurrentRouteTarget) {
    HapticFeedback.mediumImpact();
    Navigator.push(
      context,
      _pageRoute(context, page, settings: RouteSettings(name: routeName)),
    );
  }
}

// Returns to the home page, the app's first route, closing every page above it, so bottom-bar navigation never piles up pages.
void navigateHome(BuildContext context) {
  final navigator = Navigator.of(context);
  if (!navigator.canPop()) return;
  HapticFeedback.mediumImpact();
  navigator.popUntil((route) => route.isFirst);
}

// Opens a bottom-bar destination without growing the history: it replaces every page above the home page, so Back from it leads home. Opening the destination that is already shown does nothing.
void navigateToTab(BuildContext context, Widget page) {
  final routeName = page.runtimeType.toString();
  if (ModalRoute.of(context)?.settings.name == routeName) return;
  HapticFeedback.mediumImpact();
  Navigator.of(context).pushAndRemoveUntil(
    _pageRoute(context, page, settings: RouteSettings(name: routeName)),
    (route) => route.isFirst,
  );
}

// Show details page
void showDetailsPage(BuildContext context, Widget page) {
  HapticFeedback.mediumImpact();
  Navigator.of(context).push(_pageRoute(context, page));
}
