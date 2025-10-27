class AppConstants {
  // App general constants
  static const String appName = 'My Study Life';
  static const String appTagline =
      'Create a unique emotional story that describes better than words';

  // Routes
  static const String loginRoute = '/login';
  static const String educationLevelRoute = '/education-level';
  static const String homeRoute = '/home';
  static const String agendaRoute = '/agenda';

  // Asset paths
  static const String logoPath = 'assets/images/logo.png';

  // Education levels
  static const List<Map<String, dynamic>> educationLevels = [
    {'id': 1, 'name': 'Year 7-9', 'icon': 'assets/images/junior_high.svg'},
    {'id': 2, 'name': 'Year 10-11', 'icon': 'assets/images/high_school.svg'},
    {'id': 3, 'name': 'Year 12-13', 'icon': 'assets/images/senior_high.svg'},
    {'id': 4, 'name': 'Bachelors', 'icon': 'assets/images/bachelors.svg'},
    {'id': 5, 'name': 'Masters', 'icon': 'assets/images/masters.svg'},
    
  ];
}
