import 'package:flutter/foundation.dart';
import 'prefs.dart';

enum ConsoleTool { home, projection, personal, revenue, investment, knowledge, productivity }

/// App-level navigation state persisted like the React app's `ew-nav` and
/// `ew-dashboard` localStorage keys.
class NavStore extends ChangeNotifier {
  static const _navKey = 'ew-nav';
  static const _dashKey = 'ew-dashboard';

  NavStore() {
    loggedIn = Prefs.readJson(_navKey)['loggedIn'] == true;
    final d = Prefs.readJson(_dashKey);
    activeTool = ConsoleTool.values.firstWhere(
        (t) => t.name == d['activeTool'], orElse: () => ConsoleTool.home);
    projectionOnboarded = d['projectionOnboarded'] == true;
    productivityOnboarded = d['productivityOnboarded'] == true;
  }

  bool loggedIn = false;
  ConsoleTool activeTool = ConsoleTool.home;
  bool projectionOnboarded = false;
  bool productivityOnboarded = false;
  bool sidebarExpanded = true;

  void saveNav(String? accountType) =>
      Prefs.writeJson(_navKey, {'loggedIn': loggedIn, 'accountType': accountType});

  void _saveDash() => Prefs.writeJson(_dashKey, {
        'activeTool': activeTool.name,
        'projectionOnboarded': projectionOnboarded,
        'productivityOnboarded': productivityOnboarded,
      });

  void login(String? accountType) {
    loggedIn = true;
    saveNav(accountType);
    notifyListeners();
  }

  void logout(String? accountType) {
    loggedIn = false;
    saveNav(accountType);
    notifyListeners();
  }

  void setActiveTool(ConsoleTool t) {
    activeTool = t;
    _saveDash();
    notifyListeners();
  }

  void setProjectionOnboarded(bool v) {
    projectionOnboarded = v;
    _saveDash();
    notifyListeners();
  }

  void setProductivityOnboarded(bool v) {
    productivityOnboarded = v;
    _saveDash();
    notifyListeners();
  }

  void toggleSidebar() {
    sidebarExpanded = !sidebarExpanded;
    notifyListeners();
  }
}
