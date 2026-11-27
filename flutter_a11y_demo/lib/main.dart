import 'package:material_ui/material_ui.dart';
import 'screens/focus_and_actions_tab.dart';
import 'screens/form_tab.dart';
import 'screens/metrics_tab.dart';
import 'screens/semantics_tab.dart';
import 'widgets/mode_banner.dart';

void main() {
  runApp(const A11yLabApp());
}

class A11yLabApp extends StatefulWidget {
  const A11yLabApp({
    super.key,
    this.initialAccessibleMode = true,
    this.initialTabIndex = 0,
  });

  final bool initialAccessibleMode;
  final int initialTabIndex;

  @override
  State<A11yLabApp> createState() => _A11yLabAppState();
}

class _A11yLabAppState extends State<A11yLabApp> {
  late bool _accessibleMode = widget.initialAccessibleMode;
  late int _currentIndex = widget.initialTabIndex;
  bool _showSemanticsDebugger = false;
  double _simulatedTextScale = 1.0;

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF155E75);
    const onSurfaceColor = Color(0xFF0F2942);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.light,
      primary: primaryColor,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: onSurfaceColor,
    );

    return MaterialApp(
      title: 'A11y Lab — Flutter',
      debugShowCheckedModeBanner: false,
      showSemanticsDebugger: _showSemanticsDebugger,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F2942),
          foregroundColor: Colors.white,
        ),
        focusColor: const Color(0x330284C7),
      ),
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        final effectiveScale = mediaQuery.textScaler.scale(1.0) * _simulatedTextScale;
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(effectiveScale),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: Scaffold(
        appBar: AppBar(
          title: const Text('A11y Lab — Flutter'),
          actions: [
            IconButton(
              key: const Key('appbar_semantics_debugger_button'),
              tooltip: _showSemanticsDebugger
                  ? 'Desactivar inspector semántico'
                  : 'Activar inspector semántico',
              icon: Icon(
                _showSemanticsDebugger
                    ? Icons.accessibility_new
                    : Icons.accessibility_outlined,
              ),
              onPressed: () {
                setState(
                  () => _showSemanticsDebugger = !_showSemanticsDebugger,
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            ModeBanner(
              accessibleMode: _accessibleMode,
              onModeChanged: (val) => setState(() => _accessibleMode = val),
            ),
            Expanded(
              child: IndexedStack(
                index: _currentIndex,
                children: [
                  SemanticsTab(accessibleMode: _accessibleMode),
                  FormTab(accessibleMode: _accessibleMode),
                  FocusAndActionsTab(accessibleMode: _accessibleMode),
                  MetricsTab(
                    accessibleMode: _accessibleMode,
                    showSemanticsDebugger: _showSemanticsDebugger,
                    onToggleSemanticsDebugger: (val) =>
                        setState(() => _showSemanticsDebugger = val),
                    simulatedTextScale: _simulatedTextScale,
                    onTextScaleChanged: (val) =>
                        setState(() => _simulatedTextScale = val),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) =>
              setState(() => _currentIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.record_voice_over_outlined),
              selectedIcon: Icon(Icons.record_voice_over),
              label: 'Semántica',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment),
              label: 'Formulario',
            ),
            NavigationDestination(
              icon: Icon(Icons.keyboard_outlined),
              selectedIcon: Icon(Icons.keyboard),
              label: 'Foco',
            ),
            NavigationDestination(
              icon: Icon(Icons.analytics_outlined),
              selectedIcon: Icon(Icons.analytics),
              label: 'Medición',
            ),
          ],
        ),
      ),
    );
  }
}
