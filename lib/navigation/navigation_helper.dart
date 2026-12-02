import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

PageRoute<void> _pageRoute(BuildContext context, Widget page,
    {RouteSettings? settings}) {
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
      _pageRoute(
        context,
        page,
        settings: RouteSettings(name: routeName),
      ),
    );
  }
}

// Show details page
void showDetailsPage(BuildContext context, Widget page) {
  HapticFeedback.mediumImpact();
  Navigator.of(context).push(
    _pageRoute(context, page),
  );
}
