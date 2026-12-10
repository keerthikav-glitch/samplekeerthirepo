import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/database_setup.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDatabaseFactory();
  runApp(const CommunityLinkApp());
}
