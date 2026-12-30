import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/progress_repository_impl.dart';
import 'data/repositories/word_repository_impl.dart';
import 'domain/repositories/progress_repository.dart';
import 'domain/repositories/word_repository.dart';
import 'presentation/controllers/oppora_controller.dart';
import 'presentation/screens/home_shell_screen.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/widgets/oppora_scope.dart';

class OpporaApp extends StatefulWidget {
  const OpporaApp({
    super.key,
    this.wordRepository,
    this.progressRepository,
    this.controller,
    this.showSplash = true,
  });

  final WordRepository? wordRepository;
  final ProgressRepository? progressRepository;
  final OpporaController? controller;
  final bool showSplash;

  @override
  State<OpporaApp> createState() => _OpporaAppState();
}

class _OpporaAppState extends State<OpporaApp> {
  late final OpporaController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
      _ownsController = false;
    } else {
      _controller = OpporaController(
        wordRepository: widget.wordRepository ?? WordRepositoryImpl(),
        progressRepository: widget.progressRepository ?? ProgressRepositoryImpl(),
      );
      _ownsController = true;
    }
    _controller.init();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OpporaScope(
      controller: _controller,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _controller.themeMode,
            home: widget.showSplash
                ? const SplashScreen()
                : const HomeShellScreen(),
          );
        },
      ),
    );
  }
}
