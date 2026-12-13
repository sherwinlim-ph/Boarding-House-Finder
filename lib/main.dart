import 'package:material_ui/material_ui.dart';

import 'package:boarding_house_finder/app.dart';
import 'package:boarding_house_finder/core/utils/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();
  runApp(const BoardingHouseFinderApp());
}
