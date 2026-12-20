import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../layout/dimensions.dart';
import '../../localization/language.dart';
import '../../localization/supported_languages.dart';
import '../../features/map/map_page.dart';
import '../../features/bug_report/bug_report_page.dart';
import '../../features/menu/menu_page.dart';
import 'navigation_helper.dart';
import 'app_routes.dart';

class NavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String Function(BuildContext) title;
  final String Function(BuildContext) tooltip;

  NavItem(this.icon, this.selectedIcon, this.title, this.tooltip);
}

class CustomBottomNavigationBar extends StatefulWidget {
  final Color unselectedColor;
  const CustomBottomNavigationBar({super.key, required this.unselectedColor});

  @override
  CustomBottomNavigationBarState createState() =>
      CustomBottomNavigationBarState();
}

class CustomBottomNavigationBarState extends State<CustomBottomNavigationBar> {
  late final Color unselectedColor;
  bool _compactMenuOpen = false;

  /// The bar is shown on the map, the bug report, the menu and every page
  /// opened from the menu. The home page has no bar, and the language item
  /// opens a sheet rather than a page, so neither is ever the current item.
  int _currentIndex(BuildContext context) {
    switch (ModalRoute.of(context)?.settings.name) {
      case AppRoutes.map:
        return 1;
      case AppRoutes.bugReport:
        return 4;
      default:
        return 2;
    }
  }

  @override
  void initState() {
    super.initState();
    unselectedColor = widget.unselectedColor;
  }

  void _onNavItemTapped(int index) {
    switch (index) {
      case 0:
        navigateHome(context);
        break;
      case 1:
        navigateToTab(context, const MapPage(), route: AppRoutes.map);
        break;
      case 2:
        navigateToTab(context, const MenuPage(), route: AppRoutes.menu);
        break;
      case 3:
        showLanguageMenu(context, calledFromNavBar: true);
        break;
      case 4:
        navigateToTab(
          context,
          const BugReportPage(),
          route: AppRoutes.bugReport,
        );
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<NavItem> navItems = [
      NavItem(
        Icons.home,
        Icons.home_filled,
        (context) => context.l10n.homePage,
        (context) => context.l10n.homePage,
      ),
      NavItem(
        Icons.map,
        Icons.map_outlined,
        (context) => context.l10n.mapPage,
        (context) => context.l10n.mapPage,
      ),
      NavItem(
        Icons.menu,
        Icons.menu_open,
        (context) => context.l10n.menu,
        (context) => context.l10n.menu,
      ),
      NavItem(
        Icons.language,
        Icons.language_outlined,
        (context) => context.l10n.languageMenu,
        (context) => context.l10n.languageMenu,
      ),
      NavItem(
        Icons.bug_report,
        Icons.bug_report_outlined,
        (context) => context.l10n.bugReport,
        (context) => context.l10n.bugReport,
      ),
    ];

    final navColor = adaptiveAccentColor(context, unselectedColor);
    final currentIndex = _currentIndex(context);
    return ColoredBox(
      color: surfaceColor(context),
      child: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (_compactMenuOpen ||
                constraints.maxWidth < navItems.length * 48) {
              return Container(
                height:
                    kBottomNavigationBarHeight +
                    MediaQuery.viewPaddingOf(context).bottom,
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewPaddingOf(context).bottom,
                ),
                child: Center(
                  child: PopupMenuButton<int>(
                    tooltip: MaterialLocalizations.of(context).showMenuTooltip,
                    color: surfaceColor(context),
                    icon: Icon(Icons.more_horiz, color: navColor),
                    onOpened: () => setState(() => _compactMenuOpen = true),
                    onCanceled: () => setState(() => _compactMenuOpen = false),
                    onSelected: (index) {
                      setState(() => _compactMenuOpen = false);
                      _onNavItemTapped(index);
                    },
                    itemBuilder: (context) => [
                      for (var index = 0; index < navItems.length; index++)
                        PopupMenuItem<int>(
                          value: index,
                          child: Text(navItems[index].title(context)),
                        ),
                    ],
                  ),
                ),
              );
            }
            return BottomNavigationBar(
              backgroundColor: surfaceColor(context),
              items: navItems.map((NavItem navItem) {
                return BottomNavigationBarItem(
                  icon: SizedBox(
                    width: AppDimensions.minTapTarget,
                    height: AppDimensions.minTapTarget,
                    child: Icon(
                      navItems.indexOf(navItem) == currentIndex
                          ? navItem.selectedIcon
                          : navItem.icon,
                      size: 28,
                    ),
                  ),
                  label: navItem.title(context),
                  tooltip: navItem.tooltip(context),
                );
              }).toList(),
              currentIndex: currentIndex,
              selectedItemColor: navColor,
              unselectedItemColor: navColor,
              showUnselectedLabels: false,
              showSelectedLabels: false,
              onTap: _onNavItemTapped,
              type: BottomNavigationBarType.fixed,
            );
          },
        ),
      ),
    );
  }
}
