import 'package:material_ui/material_ui.dart';

import 'constants/liceo_info.dart';
import 'constants/theme.dart';
import 'models/classroom_report.dart';
import 'screens/about_screen.dart';
import 'screens/history_screen.dart';
import 'screens/login_screen.dart';
import 'screens/report_detail_screen.dart';
import 'screens/report_form_screen.dart';
import 'services/report_repository.dart';
import 'widgets/liceo_logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ClassroomMonitorApp());
}

class ClassroomMonitorApp extends StatelessWidget {
  const ClassroomMonitorApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: '$applicationName — $universityName',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const AppRoot(),
      );
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  final _repository = ReportRepository();
  List<ClassroomReport> _reports = [];
  String? _inspector;
  ClassroomReport? _selectedReport;
  Object? _startupError;
  bool _loading = true;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final values = await Future.wait<Object?>([
        _repository.loadInspector(),
        _repository.loadReports(),
      ]);
      if (!mounted) return;
      final inspector = values[0] as String;
      setState(() {
        _inspector = inspector.isEmpty ? null : inspector;
        _reports = values[1] as List<ClassroomReport>;
        _startupError = null;
        _loading = false;
      });
    } catch (error, stackTrace) {
      debugPrint('Could not load Classroom Monitor data: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _startupError = error;
        _loading = false;
      });
    }
  }

  Future<void> _signIn(String name) async {
    await _repository.saveInspector(name);
    if (!mounted) return;
    setState(() {
      _inspector = name;
      _selectedTab = 0;
    });
  }

  Future<void> _signOut() async {
    try {
      await _repository.clearInspector();
      if (!mounted) return;
      setState(() {
        _inspector = null;
        _selectedReport = null;
        _selectedTab = 0;
      });
    } catch (error) {
      _showMessage('Could not sign out: $error');
    }
  }

  Future<void> _saveReport(ClassroomReport report) async {
    try {
      await _repository.submitReport(report);
      final updated = [report, ..._reports];
      await _repository.saveReports(updated);
      if (!mounted) return;
      setState(() {
        _reports = updated;
        _selectedTab = 1;
        _selectedReport = null;
      });
      _showMessage('Report submitted to the admin and saved on this device.');
    } catch (error) {
      _showMessage('The report could not be submitted: $error');
    }
  }

  Future<void> _exportBackup() async {
    try {
      final path = await _repository.exportBackup(_reports);
      if (path == null) {
        _showMessage('Backup export was cancelled.');
      } else {
        _showMessage('Backup saved successfully.');
      }
    } catch (error) {
      _showMessage('The backup could not be exported: $error');
    }
  }

  Future<void> _importBackup() async {
    try {
      final updated = await _repository.importBackup(_reports);
      if (updated == null) return;
      final added = updated.length - _reports.length;
      if (added == 0) {
        _showMessage('Those reports are already saved on this device.');
        return;
      }
      await _repository.saveReports(updated);
      if (!mounted) return;
      setState(() => _reports = updated);
      _showMessage('$added report${added == 1 ? '' : 's'} restored.');
    } catch (error) {
      _showMessage('The selected backup could not be imported: $error');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const _SplashScreen();
    if (_startupError != null) {
      return _StartupErrorScreen(
        error: _startupError!,
        onRetry: () {
          setState(() {
            _loading = true;
            _startupError = null;
          });
          _initialize();
        },
      );
    }
    if (_inspector == null) {
      return LoginScreen(onContinue: _signIn);
    }
    return _buildHome();
  }

  Widget _buildHome() {
    final title = _selectedReport != null
        ? 'Saved report'
        : switch (_selectedTab) {
            1 => 'Report history',
            2 => 'About Liceo',
            _ => applicationName,
          };
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 48,
        leading: const Padding(
          padding: EdgeInsets.only(left: 12),
          child: Center(child: LiceoLogo(size: LiceoLogoSize.small)),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Inspector options',
            onSelected: (value) {
              if (value == 'signOut') _signOut();
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                enabled: false,
                value: 'inspector',
                child: Text('Inspector: $_inspector'),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'signOut',
                child: Text('Sign out'),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.goldSoft,
                foregroundColor: AppColors.brandDark,
                child: Text(
                  _inspector!.substring(0, 1).toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedReport == null ? _selectedTab : 1,
        children: [
          ReportFormScreen(inspector: _inspector!, onSave: _saveReport),
          _selectedReport == null
              ? HistoryScreen(
                  reports: _reports,
                  onOpen: (report) => setState(() => _selectedReport = report),
                  onExport: _exportBackup,
                  onImport: _importBackup,
                  onNewReport: () => setState(() {
                    _selectedReport = null;
                    _selectedTab = 0;
                  }),
                )
              : ReportDetailScreen(
                  report: _selectedReport!,
                  onBack: () => setState(() => _selectedReport = null),
                ),
          const AboutScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() {
          _selectedTab = index;
          _selectedReport = null;
        }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'New report',
          ),
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            selectedIcon: Icon(Icons.info),
            label: 'About',
          ),
        ],
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.5),
              radius: 1.25,
              colors: [
                AppColors.brand,
                AppColors.brandDark,
                AppColors.brandDeep
              ],
              stops: [0, 0.6, 1],
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const LiceoLogo(size: LiceoLogoSize.large),
                const SizedBox(height: 17),
                Text(
                  applicationName,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppColors.surface,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 7),
                const Text(
                  universityName,
                  style: TextStyle(color: AppColors.inverseMuted),
                ),
                const SizedBox(height: 5),
                const Text(
                  motto,
                  style: TextStyle(
                    color: AppColors.goldSoft,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const Spacer(),
                const Padding(
                  padding: EdgeInsets.only(bottom: 18),
                  child: Text(
                    '© $universityName',
                    style:
                        TextStyle(color: AppColors.inverseFaint, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _StartupErrorScreen extends StatelessWidget {
  const _StartupErrorScreen({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 44, color: AppColors.no),
                const SizedBox(height: 12),
                const Text(
                  'Could not load saved app data.',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text('$error', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                    onPressed: onRetry, child: const Text('Try again')),
              ],
            ),
          ),
        ),
      );
}
