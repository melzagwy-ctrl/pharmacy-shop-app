import 'app_router.dart';

enum AppFlavor { owner, user }

class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.appName,
    required this.homeRoute,
  });

  final AppFlavor flavor;
  final String appName;
  final String homeRoute;
}

const ownerConfig = AppConfig(
  flavor: AppFlavor.owner,
  appName: 'صيدلية - المالك',
  homeRoute: AppRoutes.ownerProducts,
);

const userConfig = AppConfig(
  flavor: AppFlavor.user,
  appName: 'صيدلية',
  homeRoute: AppRoutes.shop,
);
