import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../core/app_colors.dart';
import '../../core/responsive.dart';
import '../../models/recipe.dart';
import '../../services/dummy_data.dart';
import '../../widgets/pill_button.dart';

/// Cooking mode, opened by "Start Cooking" on a recipe. One page at a time, in big text:
///   1. "Before you start": tick the ingredients you have ready.
///   2. Each cooking step. A step that says a time ("leave for 10 minutes") gets a timer button.
///      Timers keep running when you go to another step; the running ones are shown at the top.
///      When a timer ends, the phone vibrates and a "Time's up!" message opens.
///   3. "All done – enjoy your meal!"
/// Swipe, the Back / Next buttons, or (website) the left / right arrow keys move between pages.
/// The screen stays on while this page is open (wakelock_plus).
///
/// Open it with: Navigator.of(context, rootNavigator: true).pushNamed(Routes.cookingMode, arguments: recipe)
/// (the full recipe, with its steps).
class CookingModeScreen extends StatefulWidget {
  const CookingModeScreen({super.key});

  /// The time a step mentions: "leave for 10 minutes" -> 10 min. For a range ("8-10 minutes") the
  /// shorter time, so the cook checks the food before it can burn. Null when the step has no time.
  static Duration? timeIn(String step) {
    final m = RegExp(
      r'(\d+)(?:\s*(?:-|–|to)\s*\d+)?\s*(hours?|hrs?|minutes?|mins?|seconds?|secs?)\b',
      caseSensitive: false,
    ).firstMatch(step);
    if (m == null) return null;
    final n = int.parse(m.group(1)!);
    if (n <= 0) return null;
    final unit = m.group(2)!.toLowerCase();
    if (unit.startsWith('h')) return Duration(hours: n);
    if (unit.startsWith('m')) return Duration(minutes: n);
    return Duration(seconds: n);
  }

  /// 10:00, or 1:30:00 when it is an hour or more.
  static String clock(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(d.inMinutes)}:${two(s)}';
  }

  @override
  State<CookingModeScreen> createState() => _CookingModeScreenState();
}

/// A step's timer.
class _StepTimer {
  _StepTimer(this.total) : left = total;
  final Duration total;
  Duration left;
  bool running = true;
  bool get done => left == Duration.zero;
}

class _CookingModeScreenState extends State<CookingModeScreen> {
  final _pages = PageController();
  int _page = 0;
  Recipe? _recipe;
  final Set<int> _ready = {}; // ingredients ticked on the first page
  final Map<int, _StepTimer> _timers = {}; // step number (0 = first step) -> its timer
  Timer? _ticker;

  Recipe get recipe => _recipe!;
  int get _stepCount => recipe.steps.length;
  int get _lastPage => _stepCount + 1; // 0 ingredients, 1..n steps, n+1 done

  @override
  void initState() {
    super.initState();
    _keepScreenOn(true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _recipe ??= ModalRoute.of(context)?.settings.arguments as Recipe? ?? DummyData.recipes[6];
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _pages.dispose();
    _keepScreenOn(false);
    super.dispose();
  }

  /// Not every device or browser allows it; cooking mode works the same without it.
  void _keepScreenOn(bool on) {
    try {
      (on ? WakelockPlus.enable() : WakelockPlus.disable()).catchError((_) {});
    } catch (_) {}
  }

  void _goTo(int page) {
    final target = page.clamp(0, _lastPage);
    _pages.animateToPage(target, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  // ---------- Timers ----------

  bool get _anyRunning => _timers.values.any((t) => t.running && !t.done);

  void _startTimer(int step, Duration d) {
    setState(() => _timers[step] = _StepTimer(d));
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final finished = <int>[];
    setState(() {
      for (final e in _timers.entries) {
        final t = e.value;
        if (!t.running || t.done) continue;
        t.left -= const Duration(seconds: 1);
        if (t.left <= Duration.zero) {
          t.left = Duration.zero;
          t.running = false;
          finished.add(e.key);
        }
      }
    });
    if (!_anyRunning) {
      _ticker?.cancel();
      _ticker = null;
    }
    for (final step in finished) {
      _timeUp(step);
    }
  }

  void _togglePause(int step) {
    final t = _timers[step]!;
    setState(() => t.running = !t.running);
    if (t.running) _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _stopTimer(int step) => setState(() => _timers.remove(step));

  Future<void> _timeUp(int step) async {
    HapticFeedback.vibrate();
    HapticFeedback.heavyImpact();
    SystemSound.play(SystemSoundType.alert);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(Icons.alarm_on, size: 40, color: kGreenText),
        title: const Text("Time's up!"),
        content: Text('Step ${step + 1}: ${recipe.steps[step]}'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _goTo(step + 1);
            },
            child: const Text('Show step'),
          ),
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  // ---------- Leaving ----------

  Future<void> _close() async {
    if (_anyRunning) {
      final stop = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Stop cooking?'),
          content: const Text('Your timers will stop.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep cooking')),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: kRed),
              child: const Text('Stop'),
            ),
          ],
        ),
      );
      if (stop != true) return;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final title = switch (_page) {
      0 => 'Before you start',
      _ when _page == _lastPage => 'All done',
      _ => 'Step $_page of $_stepCount',
    };

    return PopScope(
      canPop: !_anyRunning,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => _goTo(_page + 1),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _goTo(_page - 1),
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            backgroundColor: kBackground,
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Close, recipe name, "Step 2 of 5", progress.
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
                        child: Row(children: [
                          IconButton(tooltip: 'Stop cooking', onPressed: _close, icon: const Icon(Icons.close)),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(recipe.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 13, color: kTextGrey)),
                                Text(title,
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kTextDark)),
                              ],
                            ),
                          ),
                        ]),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _page / _lastPage,
                            minHeight: 6,
                            color: kGreen,
                            backgroundColor: kStepInactive,
                          ),
                        ),
                      ),
                      _RunningTimers(
                        timers: {
                          for (final e in _timers.entries)
                            if (e.key != _page - 1) e.key: e.value
                        },
                        onTap: (step) => _goTo(step + 1),
                      ),
                      Expanded(
                        child: PageView(
                          controller: _pages,
                          onPageChanged: (p) => setState(() => _page = p),
                          children: [
                            _ingredientsPage(wide),
                            for (int i = 0; i < _stepCount; i++) _stepPage(i, wide),
                            _donePage(wide),
                          ],
                        ),
                      ),
                      if (_page != _lastPage)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          child: Row(children: [
                            Expanded(
                              child: _page == 0
                                  ? const SizedBox()
                                  : PillButton(
                                      label: 'Back',
                                      icon: Icons.arrow_back,
                                      style: PillStyle.outline,
                                      height: 48,
                                      onPressed: () => _goTo(_page - 1),
                                    ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: PillButton(
                                label: switch (_page) {
                                  0 => 'Start step 1',
                                  _ when _page == _stepCount => 'Finish',
                                  _ => 'Next step',
                                },
                                icon: _page == _stepCount ? Icons.check : Icons.arrow_forward,
                                style: PillStyle.green,
                                height: 48,
                                onPressed: () => _goTo(_page + 1),
                              ),
                            ),
                          ]),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ingredientsPage(bool wide) {
    final items = recipe.ingredients;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      children: [
        Text('Get your ingredients ready',
            style: TextStyle(fontSize: wide ? 26 : 22, fontWeight: FontWeight.w700, color: kTextDark)),
        const SizedBox(height: 4),
        Text('Tick each one you have. ${_ready.length} of ${items.length} ready.',
            style: TextStyle(fontSize: 14, color: kTextGrey)),
        const SizedBox(height: 12),
        for (int i = 0; i < items.length; i++)
          CheckboxListTile(
            value: _ready.contains(i),
            onChanged: (on) => setState(() => on == true ? _ready.add(i) : _ready.remove(i)),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            activeColor: kGreen,
            title: Text(
              items[i],
              style: TextStyle(
                fontSize: wide ? 19 : 17,
                color: _ready.contains(i) ? kHint : kTextDark,
                decoration: _ready.contains(i) ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
      ],
    );
  }

  Widget _stepPage(int i, bool wide) {
    final text = recipe.steps[i];
    final time = CookingModeScreen.timeIn(text);
    final timer = _timers[i];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: CircleAvatar(
            radius: 24,
            backgroundColor: kGreen,
            child: Text('${i + 1}',
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 20),
        Text(text,
            style: TextStyle(fontSize: wide ? 30 : 24, height: 1.35, fontWeight: FontWeight.w500, color: kTextDark)),
        if (time != null) ...[
          const SizedBox(height: 28),
          if (timer == null)
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: () => _startTimer(i, time),
                icon: const Icon(Icons.timer_outlined),
                label: Text('Start ${CookingModeScreen.clock(time)} timer'),
                style: FilledButton.styleFrom(
                  backgroundColor: kGreenDark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                  textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
            )
          else
            _TimerCard(
              timer: timer,
              onPause: () => _togglePause(i),
              onStop: () => _stopTimer(i),
              onRestart: () => _startTimer(i, timer.total),
            ),
        ],
      ],
    );
  }

  Widget _donePage(bool wide) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
      children: [
        Icon(Icons.check_circle, size: 88, color: kGreen),
        const SizedBox(height: 16),
        Text('All done – enjoy your meal!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: wide ? 30 : 24, fontWeight: FontWeight.w700, color: kTextDark)),
        const SizedBox(height: 8),
        Text(recipe.name, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: kTextGrey)),
        const SizedBox(height: 32),
        Center(
          child: Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              PillButton(
                label: 'Cook again',
                icon: Icons.replay,
                style: PillStyle.outline,
                height: 46,
                onPressed: () => _goTo(0),
              ),
              PillButton(label: 'Back to recipe', height: 46, onPressed: _close),
            ],
          ),
        ),
      ],
    );
  }
}

/// The big countdown on a step: 09:41, Pause / Resume and Stop. When it ends: "Time's up!" and Restart.
class _TimerCard extends StatelessWidget {
  const _TimerCard({required this.timer, required this.onPause, required this.onStop, required this.onRestart});

  final _StepTimer timer;
  final VoidCallback onPause;
  final VoidCallback onStop;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final done = timer.done;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: done ? kMint.withValues(alpha: 0.5) : kSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: done ? kGreen : kFieldBorder, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(done ? Icons.alarm_on : Icons.timer_outlined, color: done ? kGreenText : kTextGrey),
            const SizedBox(width: 8),
            Text(done ? "Time's up!" : (timer.running ? 'Timer running' : 'Paused'),
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: done ? kGreenText : kTextGrey)),
          ]),
          const SizedBox(height: 6),
          Text(
            CookingModeScreen.clock(timer.left),
            style: TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.w700,
              color: kTextDark,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 12, runSpacing: 8, children: [
            if (done)
              PillButton(label: 'Restart', icon: Icons.replay, style: PillStyle.outline, onPressed: onRestart)
            else
              PillButton(
                label: timer.running ? 'Pause' : 'Resume',
                icon: timer.running ? Icons.pause : Icons.play_arrow,
                style: PillStyle.outline,
                onPressed: onPause,
              ),
            PillButton(label: done ? 'Close' : 'Stop', icon: Icons.stop, style: PillStyle.grey, onPressed: onStop),
          ]),
        ],
      ),
    );
  }
}

/// Timers of the other steps, under the progress bar: "Step 2 · 07:43". Tap one to go to its step.
class _RunningTimers extends StatelessWidget {
  const _RunningTimers({required this.timers, required this.onTap});

  final Map<int, _StepTimer> timers;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    if (timers.isEmpty) return const SizedBox(height: 4);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final e in timers.entries)
            ActionChip(
              avatar: Icon(e.value.done ? Icons.alarm_on : Icons.timer_outlined,
                  size: 18, color: e.value.done ? kGreenText : kTextDark),
              label: Text(
                'Step ${e.key + 1} · ${e.value.done ? "Time's up" : CookingModeScreen.clock(e.value.left)}'
                '${!e.value.done && !e.value.running ? ' (paused)' : ''}',
              ),
              backgroundColor: e.value.done ? kMint : kSurface,
              side: BorderSide(color: e.value.done ? kGreen : kFieldBorder),
              onPressed: () => onTap(e.key),
            ),
        ],
      ),
    );
  }
}
