import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const TablesQuizApp());
}

class TablesQuizApp extends StatelessWidget {
  const TablesQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tables Quiz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6B35),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const TablesHomeScreen(),
    );
  }
}

// ─────────────────────────────────────────────
// DATA & CONSTANTS
// ─────────────────────────────────────────────

const List<Color> _tableColors = [
  Color(0xFFFF6B35),
  Color(0xFF4ECDC4),
  Color(0xFFFFE66D),
  Color(0xFFA8E6CF),
  Color(0xFFFF8B94),
  Color(0xFF6C63FF),
  Color(0xFFFFD700),
  Color(0xFF43E97B),
  Color(0xFFFF6584),
  Color(0xFF38B6FF),
  Color(0xFFFF9A3C),
  Color(0xFFCC5DE8),
];

Color _colorForTable(int n) => _tableColors[(n - 1) % _tableColors.length];

// ─────────────────────────────────────────────
// SCREEN 1 — Home / Table Selector
// ─────────────────────────────────────────────

class TablesHomeScreen extends StatefulWidget {
  const TablesHomeScreen({super.key});

  @override
  State<TablesHomeScreen> createState() => _TablesHomeScreenState();
}

class _TablesHomeScreenState extends State<TablesHomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final Set<int> _selected = {};
  int _minMultiplier = 1;
  int _maxMultiplier = 10;
  String _mode = 'practice'; // 'practice' or 'quiz'

  // New Time Variables
  bool _isTimed = false;
  int _selectedTime = 30; // Default spinner time in seconds

  final TextEditingController _customTableController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _customTableController.dispose();
    super.dispose();
  }

  void _addCustomTable() {
    final text = _customTableController.text.trim();
    if (text.isEmpty) return;
    final int? value = int.tryParse(text);
    if (value == null || value < 1 || value > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a number between 1 and 100'),
        ),
      );
      return;
    }
    if (_selected.contains(value)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Table $value is already selected')),
      );
      return;
    }
    setState(() {
      _selected.add(value);
      _customTableController.clear();
    });
    HapticFeedback.lightImpact();
  }

  void _startSession() {
    final tables = _selected.isEmpty
        ? List.generate(12, (i) => i + 1)
        : _selected.toList();
    tables.sort();

    // Calculate time limit based on selection
    final timeLimit = _isTimed ? _selectedTime : 0;

    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, a, __) => _mode == 'quiz'
            ? TablesQuizScreen(
                tables: tables,
                minMul: _minMultiplier,
                maxMul: _maxMultiplier,
                timeLimit: timeLimit, // Pass time limit
              )
            : TablesPracticeScreen(
                tables: tables,
                minMul: _minMultiplier,
                maxMul: _maxMultiplier,
              ),
        transitionsBuilder: (_, a, __, child) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
            child: child,
          ),
        ),
        transitionDuration: const Duration(milliseconds: 450),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final hPad = size.width > 600 ? size.width * 0.15 : 20.0;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 12),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 12),
                    _buildHeader(),
                    const SizedBox(height: 32),
                    _buildModeToggle(),
                    _buildTimeSection(), // NEW: Time spinner section
                    const SizedBox(height: 28),
                    _buildRangeSection(),
                    const SizedBox(height: 28),
                    _buildTableGrid(),
                    const SizedBox(height: 28),
                    _buildStartButton(),
                    const SizedBox(height: 32),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0, 0.5, curve: Curves.easeOut),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6B35), Color(0xFFFFE66D)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF6B35).withOpacity(0.5),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.grid_on_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tables Quiz',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -1,
                    ),
                  ),
                  Text(
                    'Master multiplication tables',
                    style: TextStyle(color: Color(0xFF8899BB), fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModeToggle() {
    return _SectionCard(
      title: 'Mode',
      icon: Icons.tune_rounded,
      child: Row(
        children: [
          Expanded(
            child: _ModeChip(
              label: 'Practice',
              icon: Icons.school_rounded,
              subtitle: 'See & learn',
              selected: _mode == 'practice',
              color: const Color(0xFF4ECDC4),
              onTap: () => setState(() => _mode = 'practice'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ModeChip(
              label: 'Quiz',
              icon: Icons.quiz_rounded,
              subtitle: 'Test yourself',
              selected: _mode == 'quiz',
              color: const Color(0xFFFF6B35),
              onTap: () => setState(() => _mode = 'quiz'),
            ),
          ),
        ],
      ),
    );
  }

  // NEW: Time Spinner Widget
  Widget _buildTimeSection() {
    if (_mode != 'quiz') return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: _SectionCard(
        title: 'Time Limit',
        icon: Icons.timer_outlined,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _ModeChip(
                    label: 'No Time',
                    icon: Icons.timer_off_outlined,
                    subtitle: 'Relaxed mode',
                    selected: !_isTimed,
                    color: const Color(0xFF4ECDC4),
                    onTap: () => setState(() => _isTimed = false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ModeChip(
                    label: 'Timed',
                    icon: Icons.timer_outlined,
                    subtitle: '5–60 sec · drag',
                    selected: _isTimed,
                    color: const Color(0xFFFF6B35),
                    onTap: () => setState(() => _isTimed = true),
                  ),
                ),
              ],
            ),
            if (_isTimed) ...[
              const SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.15),
                        ),
                      ),
                      child: Text(
                        '$_selectedTime s',
                        style: const TextStyle(
                          fontSize: 22,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 12,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 20,
                      ),
                    ),
                    child: Slider(
                      value: _selectedTime.toDouble(),
                      min: 5,
                      max: 60,
                      divisions: 11,
                      label: '$_selectedTime s',
                      activeColor: const Color(0xFFFF6B35),
                      inactiveColor: Colors.white12,
                      onChanged: (v) =>
                          setState(() => _selectedTime = v.round()),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '5s',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '60s',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRangeSection() {
    return _SectionCard(
      title: 'Multiplier Range',
      icon: Icons.swap_horiz_rounded,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$_minMultiplier × to $_maxMultiplier ×',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFFF6B35).withOpacity(0.4),
                  ),
                ),
                child: Text(
                  '${_maxMultiplier - _minMultiplier + 1} steps',
                  style: const TextStyle(
                    color: Color(0xFFFF6B35),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          RangeSlider(
            values: RangeValues(
              _minMultiplier.toDouble(),
              _maxMultiplier.toDouble(),
            ),
            min: 1,
            max: 20,
            divisions: 19,
            activeColor: const Color(0xFFFF6B35),
            inactiveColor: Colors.white12,
            labels: RangeLabels(
              _minMultiplier.toString(),
              _maxMultiplier.toString(),
            ),
            onChanged: (v) => setState(() {
              _minMultiplier = v.start.round();
              _maxMultiplier = v.end.round();
            }),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '1×',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.3),
                  fontSize: 12,
                ),
              ),
              Text(
                '20×',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.3),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTableGrid() {
    return _SectionCard(
      title: 'Tables  •  ${_selected.length} selected',
      icon: Icons.grid_view_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add custom table number (1‑100)',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customTableController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'e.g., 15, 27',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFFF6B35)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _addCustomTable,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B35),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_selected.isNotEmpty) ...[
            const Text(
              'Selected tables',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _selected.map((n) {
                return Chip(
                  label: Text(
                    '$n',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  backgroundColor: _colorForTable(n).withOpacity(0.2),
                  deleteIcon: const Icon(
                    Icons.close,
                    size: 18,
                    color: Colors.white70,
                  ),
                  onDeleted: () => setState(() => _selected.remove(n)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: _colorForTable(n).withOpacity(0.4)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
          ],
          const Text(
            'Quick select 1‑12',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 6,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1,
            ),
            itemCount: 12,
            itemBuilder: (_, i) {
              final n = i + 1;
              final sel = _selected.contains(n);
              final col = _colorForTable(n);
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    if (sel)
                      _selected.remove(n);
                    else
                      _selected.add(n);
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: sel ? col : col.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: sel ? col : col.withOpacity(0.3),
                      width: sel ? 2 : 1,
                    ),
                    boxShadow: sel
                        ? [
                            BoxShadow(
                              color: col.withOpacity(0.4),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      '$n',
                      style: TextStyle(
                        color: sel ? Colors.white : col,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          if (_selected.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: TextButton(
                onPressed: () => setState(() => _selected.clear()),
                child: const Text(
                  'Clear all selection',
                  style: TextStyle(color: Color(0xFF8899BB), fontSize: 13),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStartButton() {
    final label = _mode == 'quiz' ? 'Start Quiz' : 'Start Practice';
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF6B35), Color(0xFFFFE66D)],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF6B35).withOpacity(0.45),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: _startSession,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          icon: Icon(
            _mode == 'quiz'
                ? Icons.rocket_launch_rounded
                : Icons.auto_stories_rounded,
            color: Colors.white,
            size: 22,
          ),
          label: Text(
            label,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SCREEN 2 — Practice Mode
// ─────────────────────────────────────────────

class TablesPracticeScreen extends StatefulWidget {
  final List<int> tables;
  final int minMul, maxMul;

  const TablesPracticeScreen({
    super.key,
    required this.tables,
    required this.minMul,
    required this.maxMul,
  });

  @override
  State<TablesPracticeScreen> createState() => _TablesPracticeScreenState();
}

class _TablesPracticeScreenState extends State<TablesPracticeScreen>
    with SingleTickerProviderStateMixin {
  int _currentTableIdx = 0;
  late AnimationController _slideCtrl;
  late Animation<Offset> _slideAnim;

  int get _currentTable => widget.tables[_currentTableIdx];

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic));
    _slideCtrl.forward();
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    super.dispose();
  }

  void _goTo(int idx) {
    setState(() => _currentTableIdx = idx);
    _slideCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorForTable(_currentTable);
    final size = MediaQuery.of(context).size;
    final hPad = size.width > 600 ? size.width * 0.15 : 20.0;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF1A1A2E),
              color.withOpacity(0.12),
              const Color(0xFF0F3460),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 14),
                child: Row(
                  children: [
                    _NavButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TableTabBar(
                        tables: widget.tables,
                        currentIdx: _currentTableIdx,
                        onTap: _goTo,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SlideTransition(
                  position: _slideAnim,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    child: Column(
                      children: [
                        _TableHeader(tableNum: _currentTable, color: color),
                        const SizedBox(height: 20),
                        ...List.generate(widget.maxMul - widget.minMul + 1, (
                          i,
                        ) {
                          final mul = widget.minMul + i;
                          final result = _currentTable * mul;
                          return _TableRow(
                            tableNum: _currentTable,
                            multiplier: mul,
                            result: result,
                            color: color,
                            delay: Duration(milliseconds: i * 40),
                          );
                        }),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (_currentTableIdx > 0)
                              _NavArrowButton(
                                label:
                                    '← Table ${widget.tables[_currentTableIdx - 1]}',
                                color: _colorForTable(
                                  widget.tables[_currentTableIdx - 1],
                                ),
                                onTap: () => _goTo(_currentTableIdx - 1),
                              )
                            else
                              const SizedBox.shrink(),
                            if (_currentTableIdx < widget.tables.length - 1)
                              _NavArrowButton(
                                label:
                                    'Table ${widget.tables[_currentTableIdx + 1]} →',
                                color: _colorForTable(
                                  widget.tables[_currentTableIdx + 1],
                                ),
                                onTap: () => _goTo(_currentTableIdx + 1),
                              )
                            else
                              const SizedBox.shrink(),
                          ],
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SCREEN 3 — Quiz Mode (WITH TIMER ADDED)
// ─────────────────────────────────────────────

class TablesQuizScreen extends StatefulWidget {
  final List<int> tables;
  final int minMul, maxMul, timeLimit; // Time limit added

  const TablesQuizScreen({
    super.key,
    required this.tables,
    required this.minMul,
    required this.maxMul,
    required this.timeLimit,
  });

  @override
  State<TablesQuizScreen> createState() => _TablesQuizScreenState();
}

class _TablesQuizScreenState extends State<TablesQuizScreen>
    with TickerProviderStateMixin {
  final _rand = Random();
  final _ansCtrl = TextEditingController();
  final _focus = FocusNode();

  late int _tableNum, _multiplier;
  String? _feedback;
  bool? _isCorrect;
  bool _answered = false;
  bool _isTimeOut = false; // Track timeout state
  int _score = 0, _total = 0, _streak = 0, _bestStreak = 0;

  // Timer Variables
  Timer? _timer;
  int _timeLeft = 0;

  late AnimationController _shakeCtrl, _popCtrl, _cardCtrl, _streakCtrl;
  late Animation<double> _shakeAnim, _popAnim, _streakAnim;
  late Animation<Offset> _cardSlide;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _shakeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticOut));

    _popCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _popAnim = CurvedAnimation(parent: _popCtrl, curve: Curves.elasticOut);

    _cardCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0.8, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _cardCtrl, curve: Curves.easeOutCubic));

    _streakCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _streakAnim = CurvedAnimation(
      parent: _streakCtrl,
      curve: Curves.elasticOut,
    );

    _nextQuestion();
  }

  @override
  void dispose() {
    _timer?.cancel(); // Cancel timer
    _shakeCtrl.dispose();
    _popCtrl.dispose();
    _cardCtrl.dispose();
    _streakCtrl.dispose();
    _ansCtrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    if (widget.timeLimit > 0) {
      _timeLeft = widget.timeLimit;
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_timeLeft > 0) {
          setState(() {
            _timeLeft--;
          });
        } else {
          _timer?.cancel();
          _handleTimeOut();
        }
      });
    }
  }

  void _handleTimeOut() {
    if (_answered) return;

    final correct = _tableNum * _multiplier;
    setState(() {
      _answered = true;
      _isTimeOut = true;
      _isCorrect = false;
      _total++;
      _streak = 0;
      _feedback = 'Time Out!';
      _shakeCtrl.forward(from: 0);
      HapticFeedback.heavyImpact();
    });
  }

  void _nextQuestion() {
    _tableNum = widget.tables[_rand.nextInt(widget.tables.length)];
    _multiplier =
        widget.minMul + _rand.nextInt(widget.maxMul - widget.minMul + 1);
    _ansCtrl.clear();
    _feedback = null;
    _isCorrect = null;
    _answered = false;
    _isTimeOut = false;
    _cardCtrl.forward(from: 0);
    Future.delayed(
      const Duration(milliseconds: 180),
      () => _focus.requestFocus(),
    );

    // Restart timer for next question
    _startTimer();
  }

  void _checkAnswer() {
    if (_answered) return;
    final input = _ansCtrl.text.trim();
    if (input.isEmpty) return;

    final userAns = int.tryParse(input);
    final correct = _tableNum * _multiplier;

    _timer?.cancel(); // Stop timer when answered

    setState(() {
      _answered = true;
      _isTimeOut = false;
      _total++;
      if (userAns == correct) {
        _isCorrect = true;
        _score++;
        _streak++;
        if (_streak > _bestStreak) _bestStreak = _streak;
        _feedback = 'Correct! 🎉';
        _popCtrl.forward(from: 0);
        _streakCtrl.forward(from: 0);
        HapticFeedback.lightImpact();
      } else {
        _isCorrect = false;
        _streak = 0;
        _feedback = 'Not quite!';
        _shakeCtrl.forward(from: 0);
        HapticFeedback.heavyImpact();
      }
    });
  }

  Color get _tableColor => _colorForTable(_tableNum);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final hPad = size.width > 600 ? size.width * 0.2 : 22.0;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF1A1A2E),
              _tableColor.withOpacity(0.1),
              const Color(0xFF0F3460),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header with Timer
              Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 14),
                child: Row(
                  children: [
                    _NavButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    if (widget.timeLimit > 0)
                      Expanded(
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _timeLeft <= 5
                                  ? Colors.redAccent.withOpacity(0.2)
                                  : Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _timeLeft <= 5
                                    ? Colors.redAccent.withOpacity(0.5)
                                    : Colors.transparent,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.timer_outlined,
                                  color: _timeLeft <= 5
                                      ? Colors.redAccent
                                      : Colors.white70,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '00:${_timeLeft.toString().padLeft(2, '0')}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: _timeLeft <= 5
                                        ? Colors.redAccent
                                        : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    _QuizStats(
                      score: _score,
                      total: _total,
                      streak: _streak,
                      best: _bestStreak,
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: hPad),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),

                      if (_streak >= 3)
                        _StreakBanner(streak: _streak, anim: _streakAnim),
                      const SizedBox(height: 16),

                      SlideTransition(
                        position: _cardSlide,
                        child: AnimatedBuilder(
                          animation: _shakeAnim,
                          builder: (_, child) {
                            final offset = _answered && !(_isCorrect ?? true)
                                ? sin(_shakeAnim.value * pi * 7) * 12
                                : 0.0;
                            return Transform.translate(
                              offset: Offset(offset, 0),
                              child: child,
                            );
                          },
                          child: ScaleTransition(
                            scale: _isCorrect == true
                                ? Tween<double>(
                                    begin: 1,
                                    end: 1.025,
                                  ).animate(_popAnim)
                                : const AlwaysStoppedAnimation(1),
                            child: _QuestionCard(
                              tableNum: _tableNum,
                              multiplier: _multiplier,
                              color: _tableColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Keyboard disabled inside this widget
                      _AnswerInputCard(
                        controller: _ansCtrl,
                        focusNode: _focus,
                        enabled: !_answered,
                        color: _tableColor,
                        onSubmit: _checkAnswer,
                      ),

                      AnimatedSize(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOutCubic,
                        child: _feedback != null
                            ? Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: _QuizFeedbackCard(
                                  message: _feedback!,
                                  isCorrect: _isCorrect!,
                                  isTimeOut: _isTimeOut, // Pass timeout state
                                  tableNum: _tableNum,
                                  multiplier: _multiplier,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 20),

                      if (_answered)
                        _NextButton(
                          color: _tableColor,
                          onTap: () => setState(() => _nextQuestion()),
                        ),

                      if (!_answered) ...[
                        const SizedBox(height: 16),
                        _NumberPad(
                          onNumber: (n) {
                            _ansCtrl.text += n;
                            _ansCtrl.selection = TextSelection.fromPosition(
                              TextPosition(offset: _ansCtrl.text.length),
                            );
                          },
                          onDelete: () {
                            if (_ansCtrl.text.isNotEmpty) {
                              _ansCtrl.text = _ansCtrl.text.substring(
                                0,
                                _ansCtrl.text.length - 1,
                              );
                              _ansCtrl.selection = TextSelection.fromPosition(
                                TextPosition(offset: _ansCtrl.text.length),
                              );
                            }
                          },
                          onSubmit: _checkAnswer,
                          color: _tableColor,
                        ),
                      ],
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SUB-WIDGETS
// ─────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white54, size: 16),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label, subtitle;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: selected
              ? color.withOpacity(0.2)
              : Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : Colors.white.withOpacity(0.1),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? color : Colors.white38, size: 20),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? color : Colors.white54,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: selected ? color.withOpacity(0.7) : Colors.white30,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TableTabBar extends StatelessWidget {
  final List<int> tables;
  final int currentIdx;
  final void Function(int) onTap;

  const _TableTabBar({
    required this.tables,
    required this.currentIdx,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tables.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final t = tables[i];
          final sel = i == currentIdx;
          final col = _colorForTable(t);
          return GestureDetector(
            onTap: () => onTap(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: sel ? col : col.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: sel ? col : col.withOpacity(0.3)),
              ),
              child: Text(
                'Table $t',
                style: TextStyle(
                  color: sel ? Colors.white : col,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  final int tableNum;
  final Color color;

  const _TableHeader({required this.tableNum, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.3), color.withOpacity(0.1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.5), width: 2),
            ),
            child: Center(
              child: Text(
                '$tableNum',
                style: TextStyle(
                  color: color,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Table of $tableNum',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '$tableNum × n = ?',
                style: TextStyle(color: color.withOpacity(0.8), fontSize: 15),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TableRow extends StatefulWidget {
  final int tableNum, multiplier, result;
  final Color color;
  final Duration delay;

  const _TableRow({
    required this.tableNum,
    required this.multiplier,
    required this.result,
    required this.color,
    required this.delay,
  });

  @override
  State<_TableRow> createState() => _TableRowState();
}

class _TableRowState extends State<_TableRow>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0.15, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.07)),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: widget.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${widget.multiplier}',
                      style: TextStyle(
                        color: widget.color,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 17,
                        color: Colors.white70,
                      ),
                      children: [
                        TextSpan(
                          text: '${widget.tableNum}',
                          style: TextStyle(
                            color: widget.color,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                        const TextSpan(text: '  ×  '),
                        TextSpan(
                          text: '${widget.multiplier}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                        const TextSpan(text: '  =  '),
                      ],
                    ),
                  ),
                ),
                Text(
                  '${widget.result}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _NavButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

class _NavArrowButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _NavArrowButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _QuizStats extends StatelessWidget {
  final int score, total, streak, best;

  const _QuizStats({
    required this.score,
    required this.total,
    required this.streak,
    required this.best,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatPill(
          icon: Icons.star_rounded,
          value: '$score/$total',
          color: const Color(0xFFFFD700),
        ),
        const SizedBox(width: 8),
        if (streak > 0)
          _StatPill(
            icon: Icons.local_fire_department_rounded,
            value: '×$streak',
            color: const Color(0xFFFF6B35),
          ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;

  const _StatPill({
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 15),
          const SizedBox(width: 5),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakBanner extends StatelessWidget {
  final int streak;
  final Animation<double> anim;

  const _StreakBanner({required this.streak, required this.anim});

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.7, end: 1).animate(anim),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF6B35), Color(0xFFFFE66D)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF6B35).withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.local_fire_department_rounded,
              color: Colors.white,
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              '$streak in a row! 🔥 Keep going!',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final int tableNum, multiplier;
  final Color color;

  const _QuestionCard({
    required this.tableNum,
    required this.multiplier,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.18), Colors.white.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: color.withOpacity(0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'What is the answer?',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _NumberBox(value: '$tableNum', color: color),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '×',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 36,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
              _NumberBox(value: '$multiplier', color: Colors.white),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '=',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 36,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color.withOpacity(0.5), width: 2),
                ),
                child: Center(
                  child: Text(
                    '?',
                    style: TextStyle(
                      color: color,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NumberBox extends StatelessWidget {
  final String value;
  final Color color;

  const _NumberBox({required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Center(
        child: Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 28,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _AnswerInputCard extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final Color color;
  final VoidCallback onSubmit;

  const _AnswerInputCard({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.color,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.edit_rounded, color: Colors.white38, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              enabled: enabled,
              readOnly: true, // NEW: Disables system keyboard
              showCursor:
                  true, // NEW: Keeps the cursor blinking so user knows it's active
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
              decoration: InputDecoration(
                hintText: 'Type answer…',
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.18),
                  fontSize: 22,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (enabled)
            GestureDetector(
              onTap: onSubmit,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.7)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NumberPad extends StatelessWidget {
  final void Function(String) onNumber;
  final VoidCallback onDelete;
  final VoidCallback onSubmit;
  final Color color;

  const _NumberPad({
    required this.onNumber,
    required this.onDelete,
    required this.onSubmit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.4,
            ),
            itemCount: 10,
            itemBuilder: (_, i) => _PadKey(
              label: keys[i],
              color: color,
              onTap: () => onNumber(keys[i]),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.backspace_outlined,
                        color: Colors.white54,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: onSubmit,
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color, color.withOpacity(0.7)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Submit',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PadKey extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _PadKey({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuizFeedbackCard extends StatefulWidget {
  final String message;
  final bool isCorrect;
  final bool isTimeOut; // NEW: Added Timeout flag
  final int tableNum, multiplier;

  const _QuizFeedbackCard({
    required this.message,
    required this.isCorrect,
    required this.isTimeOut,
    required this.tableNum,
    required this.multiplier,
  });

  @override
  State<_QuizFeedbackCard> createState() => _QuizFeedbackCardState();
}

class _QuizFeedbackCardState extends State<_QuizFeedbackCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade, _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _scale = Tween<double>(
      begin: 0.85,
      end: 1,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determine color based on outcome
    final color = widget.isTimeOut
        ? Colors.orangeAccent
        : (widget.isCorrect
              ? const Color(0xFF43E97B)
              : const Color(0xFFFF6584));

    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.4), width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.isTimeOut
                      ? Icons
                            .timer_off_rounded // Shows a clock icon on timeout
                      : (widget.isCorrect
                            ? Icons.check_circle_rounded
                            : Icons.highlight_off_rounded),
                  color: color,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.message,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.tableNum} × ${widget.multiplier} = ${widget.tableNum * widget.multiplier}',
                      style: TextStyle(
                        color: color.withOpacity(0.8),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  final Color color;
  final VoidCallback onTap;

  const _NextButton({required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(
            Icons.arrow_forward_rounded,
            color: Colors.white,
            size: 22,
          ),
          label: const Text(
            'Next Question',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
