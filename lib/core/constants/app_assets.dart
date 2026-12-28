/// Centralized asset paths used across the portfolio.
abstract final class AppAssets {
  const AppAssets._();

  // Brand & Portrait
  static const String portraitFormal = 'assets/portrait_formal.webp';
  static const String defaultProjectCover = 'assets/default_project_cover.webp';

  // AMizan
  static const String amizanCover = 'assets/amizan_cover.webp';
  static const String amizanHome = 'assets/amizan/home.webp';
  static const String amizanAnalytics = 'assets/amizan/analytics.webp';
  static const String amizanProjects = 'assets/amizan/projects.webp';
  static const String amizanAddTransaction =
      'assets/amizan/add_transaction.webp';

  // Discover Islam
  static const String discoverIslamCover = 'assets/discover_islam_cover.webp';
  static const String discoverIslamHome = 'assets/discover_islam/home.webp';
  static const String discoverIslamAiAssistant =
      'assets/discover_islam/ai_assistant.webp';
  static const String discoverIslamQuran = 'assets/discover_islam/quran.webp';
  static const String discoverIslamJourney =
      'assets/discover_islam/journey.webp';

  // Serv5 Hub
  static const String serv5HubCover = 'assets/serv5_hub_cover.webp';
  static const String serv5HubHome = 'assets/serv5_hub/home.webp';
  static const String serv5HubAttendanceDetails =
      'assets/serv5_hub/attendance_details.webp';
  static const String serv5HubAttendanceHistory =
      'assets/serv5_hub/attendance_history.webp';
  static const String serv5HubTasks = 'assets/serv5_hub/tasks.webp';
  static const String serv5HubLogin = 'assets/serv5_hub/login.webp';

  // Primo TV
  static const String primoCover = 'assets/primo_cover.webp';
  static const String primoHome = 'assets/primo/home.webp';
  static const String primoLiveTv = 'assets/primo/live_tv.webp';
  static const String primoMovies = 'assets/primo/movies.webp';
  static const String primoKids = 'assets/primo/kids.webp';

  // Etihad Bus
  static const String etihadBusCover = 'assets/etihad_bus_cover.webp';
  static const String etihadBusAdminDashboard =
      'assets/etihad_bus/admin_dashboard.webp';
  static const String etihadBusStudentPlans =
      'assets/etihad_bus/student_plans.webp';
  static const String etihadBusStudentTicket =
      'assets/etihad_bus/student_ticket.webp';
  static const String etihadBusSupervisorHome =
      'assets/etihad_bus/supervisor_home.webp';
  static const String etihadBusSupervisorScanner =
      'assets/etihad_bus/supervisor_scanner.webp';
  static const String etihadBusSupervisorBluetooth =
      'assets/etihad_bus/supervisor_bluetooth.webp';

  // WorkWise & Rental Hub
  static const String workwiseCover = 'assets/workwise.webp';
  static const String rentalHubCover = 'assets/rental_hub.webp';

  /// Covers warmed during [StudioIntroOverlay] after the hero portrait.
  static const List<String> introPrecacheCovers = [
    defaultProjectCover,
    etihadBusCover,
    amizanCover,
    discoverIslamCover,
    serv5HubCover,
    primoCover,
  ];
}
