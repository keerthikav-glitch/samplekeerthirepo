import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'features/shell/main_shell.dart';
import 'state/app_state.dart';

class CommunityLinkApp extends StatelessWidget {
  const CommunityLinkApp({super.key, this.state});

  /// Optional pre-loaded state, used by widget tests.
  final AppState? state;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => state ?? (AppState()..load()),
        ),
      ],
      child: MaterialApp(
        title: 'CommunityLink',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: const MainShell(),
      ),
    );
  }
}
