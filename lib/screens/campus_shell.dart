import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/demo_data.dart';
import '../models/campus_models.dart';
import '../services/supabase_campus_provider.dart';
import '../widgets/supabase_account_panel.dart';

const _pageNames = [
  'Dashboard',
  'Tasks',
  'Resources',
  'Study groups',
  'Music',
  'Membership',
  'Profile',
  'More',
];

const _pageIcons = [
  Icons.space_dashboard_rounded,
  Icons.checklist_rounded,
  Icons.menu_book_rounded,
  Icons.groups_rounded,
  Icons.headphones_rounded,
  Icons.workspace_premium_outlined,
  Icons.person_outline_rounded,
  Icons.grid_view_rounded,
];

class CampusShell extends StatefulWidget {
  const CampusShell({this.backend, this.backendInitializationError, super.key});

  final SupabaseCampusProvider? backend;
  final String? backendInitializationError;

  @override
  State<CampusShell> createState() => _CampusShellState();
}

class _CampusShellState extends State<CampusShell> {
  int _selectedPage = 0;
  late List<StudyTask> _tasks;
  StreamSubscription<AuthState>? _authSubscription;
  String? _observedUserId;
  String? _syncError;
  bool _isCloudSynced = false;

  @override
  void initState() {
    super.initState();
    _tasks = List.of(demoTasks);
    final backend = widget.backend;
    if (backend != null) {
      _observedUserId = backend.currentUserId;
      if (_observedUserId != null) {
        _tasks = [];
        _loadAccountTasks();
      }
      _authSubscription = backend.authChanges.listen(_onAuthChanged);
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  void _onAuthChanged(AuthState state) {
    final userId = state.session?.user.id;
    if (userId == _observedUserId) return;
    _observedUserId = userId;
    if (userId == null) {
      setState(() {
        _tasks = List.of(demoTasks);
        _isCloudSynced = false;
        _syncError = null;
      });
    } else {
      setState(() {
        _tasks = [];
        _isCloudSynced = false;
        _syncError = null;
      });
      _loadAccountTasks();
    }
  }

  Future<void> _loadAccountTasks() async {
    final backend = widget.backend;
    final userId = backend?.currentUserId;
    if (backend == null || userId == null) return;
    try {
      var tasks = await backend.loadTasks();
      if (tasks.isEmpty) {
        if (backend.currentUserId != userId) return;
        await backend.seedStarterTasks();
        tasks = await backend.loadTasks();
      }
      if (backend.currentUserId != userId) return;
      if (!mounted) return;
      setState(() {
        _tasks = tasks;
        _isCloudSynced = true;
        _syncError = null;
      });
    } catch (error) {
      if (backend.currentUserId != userId) return;
      if (!mounted) return;
      setState(() {
        _isCloudSynced = false;
        _syncError = 'Could not load your cloud tasks: $error';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_syncError!),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _navigate(int index) => setState(() => _selectedPage = index);

  Future<void> _toggleTask(StudyTask task, bool isComplete) async {
    final updatedTask = task.copyWith(isComplete: isComplete);
    setState(() {
      _tasks = _tasks
          .map((item) => item.id == task.id ? updatedTask : item)
          .toList();
    });
    final backend = widget.backend;
    final userId = backend?.currentUserId;
    if (backend == null || userId == null) return;
    try {
      await backend.saveTask(updatedTask);
      if (mounted && backend.currentUserId == userId) {
        setState(() {
          _syncError = null;
          _isCloudSynced = true;
        });
      }
    } catch (error) {
      if (backend.currentUserId != userId) return;
      if (!mounted) return;
      setState(() {
        _tasks = _tasks
            .map((item) => item.id == task.id ? task : item)
            .toList();
        _isCloudSynced = false;
        _syncError = 'Could not save this task to your account: $error';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_syncError!),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardScreen(
        tasks: _tasks,
        onToggleTask: _toggleTask,
        onNavigate: _navigate,
        isCloudSynced: _isCloudSynced,
      ),
      TasksScreen(tasks: _tasks, onToggleTask: _toggleTask),
      const ResourcesScreen(),
      const StudyGroupsScreen(),
      const MusicScreen(),
      const MembershipScreen(),
      ProfileScreen(
        backend: widget.backend,
        email: widget.backend?.currentUserEmail,
        isCloudSynced: _isCloudSynced,
        initializationError:
            widget.backendInitializationError ??
            SupabaseCampusProvider.configurationError ??
            _syncError,
      ),
      MoreScreen(
        onNavigate: _navigate,
        isCloudSynced: _isCloudSynced,
        isSignedIn: widget.backend?.currentUserId != null,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        return Scaffold(
          appBar: isWide
              ? null
              : AppBar(
                  titleSpacing: 20,
                  title: const Row(
                    children: [
                      _BrandMark(size: 34),
                      SizedBox(width: 10),
                      Text(
                        'CampusChart',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      tooltip: 'Notifications',
                      onPressed: () =>
                          _showDemoMessage(context, 'Notifications'),
                      icon: const Icon(Icons.notifications_none_rounded),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
          body: isWide
              ? Row(
                  children: [
                    _DesktopNavigation(
                      selectedPage: _selectedPage,
                      onSelect: _navigate,
                      isCloudSynced: _isCloudSynced,
                    ),
                    const VerticalDivider(width: 1, thickness: 1),
                    Expanded(child: pages[_selectedPage]),
                  ],
                )
              : pages[_selectedPage],
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _mobileSelectedIndex,
                  onDestinationSelected: (index) =>
                      _navigate(const [0, 1, 2, 7][index]),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.space_dashboard_outlined),
                      selectedIcon: Icon(Icons.space_dashboard_rounded),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.checklist_outlined),
                      selectedIcon: Icon(Icons.checklist_rounded),
                      label: 'Tasks',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(Icons.menu_book_rounded),
                      label: 'Explore',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.grid_view_outlined),
                      selectedIcon: Icon(Icons.grid_view_rounded),
                      label: 'More',
                    ),
                  ],
                ),
        );
      },
    );
  }

  int get _mobileSelectedIndex {
    if (_selectedPage == 0) {
      return 0;
    }
    if (_selectedPage == 1) {
      return 1;
    }
    if (_selectedPage == 2) {
      return 2;
    }
    return 3;
  }
}

class _DesktopNavigation extends StatelessWidget {
  const _DesktopNavigation({
    required this.selectedPage,
    required this.onSelect,
    required this.isCloudSynced,
  });

  final int selectedPage;
  final ValueChanged<int> onSelect;
  final bool isCloudSynced;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 248,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 16, 36),
              child: Row(
                children: [
                  _BrandMark(size: 40),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'CampusChart',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.7,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 16, 12),
              child: Text(
                'YOUR CAMPUS',
                style: TextStyle(
                  color: Color(0xFF9298AA),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (var index = 0; index < 7; index++)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 2,
                        ),
                        child: _NavigationRow(
                          icon: _pageIcons[index],
                          label: _pageNames[index],
                          selected: selectedPage == index,
                          onTap: () => onSelect(index),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: _DemoBadge(isCloudSynced: isCloudSynced),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavigationRow extends StatelessWidget {
  const _NavigationRow({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? const Color(0xFF5267E8)
        : const Color(0xFF70778B);
    return Material(
      color: selected ? const Color(0xFFEEF0FF) : Colors.transparent,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Icon(icon, size: 20, color: foreground),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: selected ? const Color(0xFF3446BB) : foreground,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7586FF), Color(0xFF5267E8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.31),
      ),
      child: Icon(
        Icons.auto_graph_rounded,
        size: size * 0.56,
        color: Colors.white,
      ),
    );
  }
}

class _DemoBadge extends StatelessWidget {
  const _DemoBadge({this.isCloudSynced = false});

  final bool isCloudSynced;

  @override
  Widget build(BuildContext context) {
    final color = isCloudSynced
        ? const Color(0xFF227A62)
        : const Color(0xFF9C6811);
    final background = isCloudSynced
        ? const Color(0xFFE8F6F1)
        : const Color(0xFFFFF4DF);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCloudSynced ? Icons.cloud_done_outlined : Icons.science_outlined,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            isCloudSynced ? 'CLOUD SYNC' : 'DEMO MODE',
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.tasks,
    required this.onToggleTask,
    required this.onNavigate,
    this.isCloudSynced = false,
    super.key,
  });

  final List<StudyTask> tasks;
  final void Function(StudyTask task, bool isComplete) onToggleTask;
  final ValueChanged<int> onNavigate;
  final bool isCloudSynced;

  @override
  Widget build(BuildContext context) {
    final completed = tasks.where((task) => task.isComplete).length;
    final remaining = tasks.where((task) => !task.isComplete).length;
    return _PageFrame(
      title: 'Good afternoon, Alex',
      subtitle: 'A little progress today goes a long way.',
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: _DemoBadge(isCloudSynced: isCloudSynced),
        ),
        const SizedBox(height: 14),
        _WelcomeCard(remainingTasks: remaining, onTap: () => onNavigate(1)),
        const SizedBox(height: 22),
        _ResponsiveCards(
          children: [
            const _StatCard(
              icon: Icons.track_changes_rounded,
              iconColor: Color(0xFF5267E8),
              label: 'Study goal',
              value: '2.5 hrs',
              detail: 'of 3 hours this week',
              progress: 0.83,
            ),
            _StatCard(
              icon: Icons.task_alt_rounded,
              iconColor: const Color(0xFF28A989),
              label: 'Tasks done',
              value: '$completed / ${tasks.length}',
              detail: 'Keep your momentum going',
              progress: tasks.isEmpty ? 0 : completed / tasks.length,
            ),
            const _StatCard(
              icon: Icons.local_fire_department_rounded,
              iconColor: Color(0xFFF39A52),
              label: 'Study streak',
              value: '4 days',
              detail: 'Your best is 9 days',
              progress: 0.44,
            ),
          ],
        ),
        const SizedBox(height: 28),
        const _SectionHeading(
          title: 'Your week at a glance',
          trailing: 'Study hours',
        ),
        const SizedBox(height: 12),
        const _StudyChartCard(),
        const SizedBox(height: 28),
        _SectionHeading(
          title: 'Your courses',
          actionLabel: 'View resources',
          onAction: () => onNavigate(2),
        ),
        const SizedBox(height: 12),
        _ResponsiveCards(
          children: [
            for (final course in demoCourses) _CourseCard(course: course),
          ],
        ),
        const SizedBox(height: 28),
        _SectionHeading(
          title: 'Coming up',
          actionLabel: 'All tasks',
          onAction: () => onNavigate(1),
        ),
        const SizedBox(height: 12),
        _Panel(
          child: Column(
            children: [
              for (final task
                  in tasks.where((task) => !task.isComplete).take(3))
                _TaskRow(
                  task: task,
                  onChanged: (value) => onToggleTask(task, value),
                ),
              if (remaining == 0)
                const Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('All caught up. Nice work!'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        _SectionHeading(
          title: 'Study with others',
          actionLabel: 'Explore groups',
          onAction: () => onNavigate(3),
        ),
        const SizedBox(height: 12),
        const _StudyTogetherCard(),
      ],
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.remainingTasks, required this.onTap});

  final int remainingTasks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF596EEB), Color(0xFF7888F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 550;
          final greeting = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YOUR STUDY PLAN',
                style: TextStyle(
                  color: Color(0xFFDDE2FF),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                remainingTasks == 0
                    ? 'You’re all caught up!'
                    : 'You’ve got this.',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                remainingTasks == 1
                    ? 'One task left on your list.'
                    : '$remainingTasks tasks on your list. Let’s make today count.',
                style: const TextStyle(color: Color(0xFFE3E7FF), fontSize: 13),
              ),
            ],
          );
          final button = FilledButton.tonal(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF475BD2),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            ),
            child: const Text(
              'View my tasks',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          );
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [greeting, const SizedBox(height: 18), button],
            );
          }
          return Row(
            children: [
              Expanded(child: greeting),
              const SizedBox(width: 18),
              button,
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.detail,
    required this.progress,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String detail;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: iconColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF747B8F),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            detail,
            style: const TextStyle(color: Color(0xFF9298AA), fontSize: 11),
          ),
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 5,
              backgroundColor: const Color(0xFFF0F1F6),
              color: iconColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResponsiveCards extends StatelessWidget {
  const _ResponsiveCards({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 920
            ? 3
            : constraints.maxWidth >= 570
            ? 2
            : 1;
        const gap = 12.0;
        final width = (constraints.maxWidth - (gap * (columns - 1))) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

class _StudyChartCard extends StatelessWidget {
  const _StudyChartCard();

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '8.5',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: 6, bottom: 4),
                child: Text(
                  'hours',
                  style: TextStyle(color: Color(0xFF858B9C), fontSize: 12),
                ),
              ),
              Spacer(),
              Icon(Icons.circle, size: 8, color: Color(0xFF5267E8)),
              SizedBox(width: 6),
              Text(
                'This week',
                style: TextStyle(color: Color(0xFF858B9C), fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 132,
            width: double.infinity,
            child: CustomPaint(painter: _StudyChartPainter()),
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ChartDay('Mon'),
              _ChartDay('Tue'),
              _ChartDay('Wed'),
              _ChartDay('Thu'),
              _ChartDay('Fri'),
              _ChartDay('Sat'),
              _ChartDay('Sun'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartDay extends StatelessWidget {
  const _ChartDay(this.day);

  final String day;

  @override
  Widget build(BuildContext context) =>
      Text(day, style: const TextStyle(color: Color(0xFF969BAD), fontSize: 10));
}

class _StudyChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFF0F1F6)
      ..strokeWidth = 1;
    for (var line = 0; line < 4; line++) {
      final y = size.height * line / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    const values = [0.63, 0.40, 0.72, 0.32, 0.52, 0.20, 0.46];
    final points = List<Offset>.generate(
      values.length,
      (index) => Offset(
        size.width * index / (values.length - 1),
        size.height * (1 - values[index]),
      ),
    );
    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (var index = 1; index < points.length; index++) {
      final previous = points[index - 1];
      final current = points[index];
      final middle = (previous.dx + current.dx) / 2;
      line.cubicTo(
        middle,
        previous.dy,
        middle,
        current.dy,
        current.dx,
        current.dy,
      );
    }

    final fill = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x335267E8), Color(0x005267E8)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = const Color(0xFF5267E8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    final marker = points[4];
    canvas.drawCircle(marker, 6, Paint()..color = Colors.white);
    canvas.drawCircle(marker, 4, Paint()..color = const Color(0xFF5267E8));
  }

  @override
  bool shouldRepaint(covariant _StudyChartPainter oldDelegate) => false;
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: course.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(course.icon, size: 20, color: course.color),
              ),
              const Spacer(),
              Text(
                course.code,
                style: const TextStyle(
                  color: Color(0xFF9298AA),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            course.name,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: course.progress,
                    minHeight: 6,
                    color: course.color,
                    backgroundColor: const Color(0xFFF0F1F6),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Text(
                '${(course.progress * 100).round()}%',
                style: const TextStyle(
                  color: Color(0xFF747B8F),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TasksScreen extends StatelessWidget {
  const TasksScreen({
    required this.tasks,
    required this.onToggleTask,
    super.key,
  });

  final List<StudyTask> tasks;
  final void Function(StudyTask task, bool isComplete) onToggleTask;

  @override
  Widget build(BuildContext context) {
    final pending = tasks.where((task) => !task.isComplete).toList();
    final complete = tasks.where((task) => task.isComplete).toList();
    return _PageFrame(
      title: 'Your tasks',
      subtitle: 'Keep track of what’s next, one step at a time.',
      children: [
        _ResponsiveCards(
          children: [
            _StatCard(
              icon: Icons.pending_actions_rounded,
              iconColor: const Color(0xFF5267E8),
              label: 'To do',
              value: '${pending.length}',
              detail: 'Across all your courses',
              progress: pending.isEmpty ? 1 : 0.55,
            ),
            _StatCard(
              icon: Icons.task_alt_rounded,
              iconColor: const Color(0xFF28A989),
              label: 'Completed',
              value: '${complete.length}',
              detail: 'You’re making progress',
              progress: tasks.isEmpty ? 0 : complete.length / tasks.length,
            ),
          ],
        ),
        const SizedBox(height: 26),
        const _SectionHeading(title: 'Upcoming'),
        const SizedBox(height: 12),
        _Panel(
          child: pending.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Nothing due. Enjoy the breathing room!'),
                )
              : Column(
                  children: [
                    for (final task in pending)
                      _TaskRow(
                        task: task,
                        onChanged: (value) => onToggleTask(task, value),
                      ),
                  ],
                ),
        ),
        if (complete.isNotEmpty) ...[
          const SizedBox(height: 26),
          const _SectionHeading(title: 'Completed'),
          const SizedBox(height: 12),
          _Panel(
            child: Column(
              children: [
                for (final task in complete)
                  _TaskRow(
                    task: task,
                    onChanged: (value) => onToggleTask(task, value),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.task, required this.onChanged});

  final StudyTask task;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final priorityColor = switch (task.priority) {
      TaskPriority.high => const Color(0xFFD9655C),
      TaskPriority.medium => const Color(0xFFD69A35),
      TaskPriority.low => const Color(0xFF7B8499),
    };
    final priorityLabel = switch (task.priority) {
      TaskPriority.high => 'High',
      TaskPriority.medium => 'Medium',
      TaskPriority.low => 'Low',
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Checkbox(
            key: ValueKey('task-toggle-${task.id}'),
            value: task.isComplete,
            onChanged: (value) => onChanged(value ?? false),
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    decoration: task.isComplete
                        ? TextDecoration.lineThrough
                        : null,
                    color: task.isComplete
                        ? const Color(0xFF9298AA)
                        : const Color(0xFF292F42),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${task.course}  ·  Due ${task.dueLabel}',
                  style: const TextStyle(
                    color: Color(0xFF9298AA),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (!task.isComplete)
            _Tag(
              label: priorityLabel,
              color: priorityColor,
              background: priorityColor.withValues(alpha: 0.1),
            ),
        ],
      ),
    );
  }
}

class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'Study resources',
      subtitle: 'A starting point for free and openly shared learning.',
      children: [
        const _InfoBanner(
          icon: Icons.verified_outlined,
          title: 'Find the original source',
          message:
              'These are independent providers. Availability and reuse rights vary; always review the license on the original item.',
          color: Color(0xFFEAF5F1),
          iconColor: Color(0xFF25866E),
        ),
        const SizedBox(height: 18),
        for (final resource in demoResources) ...[
          _ResourceCard(resource: resource),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 18),
        const _SectionHeading(title: 'Also in your study toolkit'),
        const SizedBox(height: 12),
        const _InfoBanner(
          icon: Icons.library_music_outlined,
          title: 'Focus music',
          message:
              'Browse licensed music and ambient sounds in the Music section. Playback is not connected in this demo.',
          color: Color(0xFFF0F1FF),
          iconColor: Color(0xFF5267E8),
        ),
      ],
    );
  }
}

class _ResourceCard extends StatelessWidget {
  const _ResourceCard({required this.resource});

  final StudyResource resource;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF0FF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: Color(0xFF5267E8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resource.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      resource.provider,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF858B9C),
                      ),
                    ),
                  ],
                ),
              ),
              _Tag(
                label: resource.category,
                color: const Color(0xFF5267E8),
                background: const Color(0xFFEEF0FF),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            resource.description,
            style: const TextStyle(
              color: Color(0xFF697087),
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _openExternalLink(context, resource.url),
              icon: const Icon(Icons.open_in_new_rounded, size: 15),
              label: Text(resource.url),
            ),
          ),
          const SizedBox(height: 9),
          Text(
            resource.licenseNote,
            style: const TextStyle(
              color: Color(0xFF9298AA),
              fontSize: 10,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class StudyGroupsScreen extends StatelessWidget {
  const StudyGroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'Study groups',
      subtitle: 'Make studying a little more social.',
      children: [
        const _InfoBanner(
          icon: Icons.people_alt_outlined,
          title: 'Groups are a local preview',
          message:
              'Joining, chat, and calls are not connected yet. Live sessions need a secure, configured provider.',
          color: Color(0xFFF0F1FF),
          iconColor: Color(0xFF5267E8),
        ),
        const SizedBox(height: 18),
        for (final group in demoGroups) ...[
          _GroupCard(group: group),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group});

  final StudyGroup group;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: group.color.withValues(alpha: 0.12),
                child: Icon(Icons.groups_rounded, color: group.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${group.course}  ·  ${group.members} students',
                      style: const TextStyle(
                        color: Color(0xFF858B9C),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              _Tag(
                label: 'Preview',
                color: group.color,
                background: group.color.withValues(alpha: 0.1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final sessionLabel = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: Color(0xFF858B9C),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    group.nextSession,
                    style: const TextStyle(
                      color: Color(0xFF697087),
                      fontSize: 11,
                    ),
                  ),
                ],
              );
              final buttons = Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _showDemoMessage(context, 'Group chat'),
                    icon: const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 16,
                    ),
                    label: const Text('Chat'),
                  ),
                  FilledButton.icon(
                    onPressed: () => _showDemoMessage(context, 'Group call'),
                    icon: const Icon(Icons.video_call_outlined, size: 17),
                    label: const Text('Call'),
                  ),
                ],
              );
              if (constraints.maxWidth < 500) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [sessionLabel, const SizedBox(height: 12), buttons],
                );
              }
              return Row(children: [sessionLabel, const Spacer(), buttons]);
            },
          ),
        ],
      ),
    );
  }
}

class MusicScreen extends StatelessWidget {
  const MusicScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'Focus music',
      subtitle: 'Discover sounds from providers and creators.',
      children: [
        const _InfoBanner(
          icon: Icons.gpp_good_outlined,
          title: 'Respect the license',
          message:
              'CampusChart does not download or redistribute music. Open and play tracks only through their authorized providers.',
          color: Color(0xFFEAF5F1),
          iconColor: Color(0xFF25866E),
        ),
        const SizedBox(height: 18),
        for (final station in demoMusicStations) ...[
          _MusicCard(station: station),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        const Text(
          'Provider names are suggestions, not endorsements. Catalog access and track permissions may change.',
          style: TextStyle(color: Color(0xFF9298AA), fontSize: 10, height: 1.5),
        ),
      ],
    );
  }
}

class _MusicCard extends StatelessWidget {
  const _MusicCard({required this.station});

  final MusicStation station;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: station.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(station.icon, color: station.color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  station.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  station.description,
                  style: const TextStyle(
                    color: Color(0xFF697087),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${station.provider} · ${station.licenseNote}',
                  style: const TextStyle(
                    color: Color(0xFF9298AA),
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _openExternalLink(context, station.url),
                    icon: const Icon(Icons.open_in_new_rounded, size: 14),
                    label: Text('Open ${station.provider}'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconButton.filledTonal(
            tooltip: 'Playback not connected in demo',
            onPressed: () => _showDemoMessage(context, 'Music playback'),
            icon: const Icon(Icons.play_arrow_rounded),
          ),
        ],
      ),
    );
  }
}

class MembershipScreen extends StatelessWidget {
  const MembershipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'Student membership',
      subtitle: 'A simple look at plans for your study life.',
      children: [
        const _InfoBanner(
          icon: Icons.info_outline_rounded,
          title: 'Demo plans — no payments',
          message:
              'Prices and benefits below are examples only. No purchase is available in this build.',
          color: Color(0xFFFFF4DF),
          iconColor: Color(0xFF9C6811),
        ),
        const SizedBox(height: 18),
        const _PlanCard(
          title: 'CampusChart Free',
          price: '\$0',
          description: 'A helpful home base for your semester.',
          features: [
            'Study dashboard and course progress',
            'Task lists and study reminders',
            'Open resource discovery',
          ],
          isCurrent: true,
          buttonLabel: 'Current demo plan',
          onPressed: null,
        ),
        const SizedBox(height: 14),
        _PlanCard(
          title: 'CampusChart Plus',
          price: '\$4.99',
          description: 'Illustrative student plan · monthly',
          features: const [
            'Example: deeper study insights',
            'Example: expanded group tools',
            'Cancel anytime (not active in demo)',
          ],
          isCurrent: false,
          buttonLabel: 'Billing setup required',
          onPressed: () => _showDemoMessage(context, 'Student billing'),
        ),
        const SizedBox(height: 16),
        const Text(
          'Real subscriptions require Apple App Store and Google Play billing plus server-side purchase verification. This demo never processes a payment.',
          style: TextStyle(color: Color(0xFF858B9C), fontSize: 11, height: 1.5),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    required this.description,
    required this.features,
    required this.isCurrent,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;
  final String price;
  final String description;
  final List<String> features;
  final bool isCurrent;
  final String buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Color(0xFF858B9C),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                price,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final feature in features)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: isCurrent
                        ? const Color(0xFF28A989)
                        : const Color(0xFF5267E8),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      feature,
                      style: const TextStyle(
                        color: Color(0xFF535A6E),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 5),
          SizedBox(
            width: double.infinity,
            child: isCurrent
                ? OutlinedButton(onPressed: null, child: Text(buttonLabel))
                : FilledButton(onPressed: onPressed, child: Text(buttonLabel)),
          ),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    this.backend,
    this.email,
    this.isCloudSynced = false,
    this.initializationError,
    super.key,
  });

  final SupabaseCampusProvider? backend;
  final String? email;
  final bool isCloudSynced;
  final String? initializationError;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _shareProgress = false;
  bool _studyReminders = true;

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'Profile & privacy',
      subtitle: 'Choose what works for your study routine.',
      children: [
        _Panel(
          child: Row(
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: Color(0xFFEEF0FF),
                child: Text(
                  'AJ',
                  style: TextStyle(
                    color: Color(0xFF5267E8),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.email ?? 'Alex Johnson',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.email == null
                          ? 'Student profile · local demo'
                          : 'Student account · Supabase',
                      style: const TextStyle(
                        color: Color(0xFF858B9C),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: () => _showDemoMessage(context, 'Profile editing'),
                child: const Text('Edit'),
              ),
            ],
          ),
        ),
        SupabaseAccountPanel(
          backend: widget.backend,
          email: widget.email,
          isCloudSynced: widget.isCloudSynced,
          initializationError: widget.initializationError,
        ),
        const SizedBox(height: 22),
        const _SectionHeading(title: 'Privacy controls'),
        const SizedBox(height: 10),
        _Panel(
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _shareProgress,
                onChanged: (value) => setState(() => _shareProgress = value),
                title: const Text(
                  'Share progress with study groups',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Off by default. This preference is only local in the demo.',
                  style: TextStyle(fontSize: 11),
                ),
              ),
              const Divider(height: 18),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _studyReminders,
                onChanged: (value) => setState(() => _studyReminders = value),
                title: const Text(
                  'Study reminders',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Notifications are not configured in this demo.',
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _InfoBanner(
          icon: Icons.lock_outline_rounded,
          title: widget.email == null
              ? 'Demo data stays on this device'
              : widget.isCloudSynced
              ? 'Study tasks are synced'
              : 'Cloud sync needs attention',
          message: widget.email == null
              ? 'No account or cloud sync is active until Supabase is configured and you sign in.'
              : widget.isCloudSynced
              ? 'Your tasks are saved to your Supabase account and protected by row-level security.'
              : widget.initializationError ??
                    'Signed in, but task sync is still loading.',
          color: widget.isCloudSynced
              ? const Color(0xFFE8F6F1)
              : const Color(0xFFF0F1FF),
          iconColor: widget.isCloudSynced
              ? const Color(0xFF227A62)
              : const Color(0xFF5267E8),
        ),
      ],
    );
  }
}

class MoreScreen extends StatelessWidget {
  const MoreScreen({
    required this.onNavigate,
    this.isCloudSynced = false,
    this.isSignedIn = false,
    super.key,
  });

  final ValueChanged<int> onNavigate;
  final bool isCloudSynced;
  final bool isSignedIn;

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'Explore CampusChart',
      subtitle: 'More tools to support your semester.',
      children: [
        for (final item in const [
          (
            3,
            Icons.groups_rounded,
            'Study groups',
            'Find classmates and shared study sessions.',
          ),
          (
            4,
            Icons.headphones_rounded,
            'Focus music',
            'Discover music through authorized providers.',
          ),
          (
            5,
            Icons.workspace_premium_outlined,
            'Membership',
            'View illustrative student plan information.',
          ),
          (
            6,
            Icons.person_outline_rounded,
            'Profile & privacy',
            'Manage your account and privacy preferences.',
          ),
        ]) ...[
          _MoreTile(
            icon: item.$2,
            title: item.$3,
            subtitle: item.$4,
            onTap: () => onNavigate(item.$1),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 14),
        _InfoBanner(
          icon: Icons.science_outlined,
          title: isCloudSynced
              ? 'Supabase connected'
              : isSignedIn
              ? 'Supabase sign-in active'
              : 'You are using the MVP demo',
          message: isCloudSynced
              ? 'Supabase account and task sync are connected. Calls, music playback, and payments remain demos.'
              : isSignedIn
              ? 'You are signed in, but task sync needs attention. Check Profile & privacy. Calls, music playback, and payments remain demos.'
              : 'Supabase accounts, cloud sync, calls, music playback, and payments are not connected.',
          color: isCloudSynced
              ? const Color(0xFFE8F6F1)
              : const Color(0xFFFFF4DF),
          iconColor: isCloudSynced
              ? const Color(0xFF227A62)
              : const Color(0xFF9C6811),
        ),
      ],
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF5267E8)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF858B9C),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF9298AA)),
          ],
        ),
      ),
    );
  }
}

class _StudyTogetherCard extends StatelessWidget {
  const _StudyTogetherCard();

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5F1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.groups_rounded, color: Color(0xFF28A989)),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Find your study people',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 4),
                Text(
                  'Browse groups for your courses',
                  style: TextStyle(color: Color(0xFF858B9C), fontSize: 11),
                ),
              ],
            ),
          ),
          FilledButton.tonal(
            onPressed: () => _showDemoMessage(context, 'Study groups'),
            child: const Text('Explore'),
          ),
        ],
      ),
    );
  }
}

class _PageFrame extends StatelessWidget {
  const _PageFrame({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF858B9C),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 22),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE9ECF4)),
      ),
      child: Padding(padding: const EdgeInsets.all(17), child: child),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    this.trailing,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? trailing;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: const TextStyle(color: Color(0xFF858B9C), fontSize: 11),
          ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel!,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({
    required this.icon,
    required this.title,
    required this.message,
    required this.color,
    required this.iconColor,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: iconColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(
                    color: Color(0xFF697087),
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _showDemoMessage(BuildContext context, String feature) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('$feature is a preview; the provider is not connected.'),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

Future<void> _openExternalLink(BuildContext context, String value) async {
  final uri = Uri.tryParse(value);
  if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
    _showDemoMessage(context, 'This link');
    return;
  }

  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not open the provider link on this device.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
