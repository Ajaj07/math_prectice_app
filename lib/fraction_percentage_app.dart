import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const FractionPercentageApp());
}

class FractionPercentageApp extends StatelessWidget {
  const FractionPercentageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fraction to %',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4ECDC4),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const FractionHomeScreen(),
    );
  }
}

// ─────────────────────────────────────────────
// DATA & CONSTANTS
// ─────────────────────────────────────────────

const List<Color> _fractionColors = [
  Color(0xFF4ECDC4),
  Color(0xFFFF6B35),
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

Color _colorForDenominator(int n) =>
    _fractionColors[(n - 1) % _fractionColors.length];

String formatPercentage(double percent) {
  // Round to two decimals, but drop trailing .00 if integer
  double rounded = (percent * 100).roundToDouble() / 100;
  if (rounded == rounded.truncateToDouble()) {
    return '${rounded.truncate()}%';
  } else {
    return '${rounded.toStringAsFixed(2)}%';
  }
}

String fractionString(int numerator, int denominator) {
  if (numerator == denominator) return '1';
  return '$numerator/$denominator';
}

// ─────────────────────────────────────────────
// PROPER FRACTION DISPLAY WIDGET (stacked)
// ─────────────────────────────────────────────

class FractionDisplay extends StatelessWidget {
  final int numerator;
  final int denominator;
  final Color color;
  final double fontSize;

  const FractionDisplay({
    super.key,
    required this.numerator,
    required this.denominator,
    required this.color,
    this.fontSize = 22,
  });

  @override
  Widget build(BuildContext context) {
    if (numerator == denominator) {
      return Text(
        '1',
        style: TextStyle(
          color: color,
          fontSize: fontSize * 1.2,
          fontWeight: FontWeight.w900,
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$numerator',
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            height: 1.1,
          ),
        ),
        Container(
          width: fontSize * 1.6,
          height: 2.5,
          margin: const EdgeInsets.symmetric(vertical: 3),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Text(
          '$denominator',
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            height: 1.1,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// IMP NOTES MODEL
// ─────────────────────────────────────────────

class ImpNote {
  int numerator;
  int denominator;
  String note;

  ImpNote({
    required this.numerator,
    required this.denominator,
    required this.note,
  });
}

// ─────────────────────────────────────────────
// SCREEN 1 — Home / Range Selector
// ─────────────────────────────────────────────

class FractionHomeScreen extends StatefulWidget {
  const FractionHomeScreen({super.key});

  @override
  State<FractionHomeScreen> createState() => _FractionHomeScreenState();
}

class _FractionHomeScreenState extends State<FractionHomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  int _minDen = 1;
  int _maxDen = 15;
  String _mode = 'practice'; // 'practice' or 'quiz'
  final Set<int> _selectedDenominators = {};

  final List<ImpNote> _impNotes = [
    ImpNote(numerator: 1, denominator: 9, note: '11.11% – remember this!'),
    ImpNote(numerator: 1, denominator: 3, note: '33.33% – one-third'),
  ];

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
    super.dispose();
  }

  void _startSession() {
    final denominators = _selectedDenominators.isEmpty
        ? List.generate(_maxDen - _minDen + 1, (i) => _minDen + i)
        : _selectedDenominators.toList();
    denominators.sort();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, a, __) => _mode == 'quiz'
            ? FractionQuizScreen(denominators: denominators)
            : FractionPracticeScreen(denominators: denominators),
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
                    const SizedBox(height: 28),
                    _buildRangeSection(),
                    const SizedBox(height: 28),
                    _buildDenominatorSection(),
                    const SizedBox(height: 28),
                    _buildImpSection(),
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
                    colors: [Color(0xFF4ECDC4), Color(0xFFFFE66D)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4ECDC4).withOpacity(0.5),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.percent_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Fraction → %',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -1,
                    ),
                  ),
                  Text(
                    'Master fraction to percentage',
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

  Widget _buildRangeSection() {
    return _SectionCard(
      title: 'Denominator Range',
      icon: Icons.swap_horiz_rounded,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$_minDen to $_maxDen',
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
                  '${_maxDen - _minDen + 1} values',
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
            values: RangeValues(_minDen.toDouble(), _maxDen.toDouble()),
            min: 1,
            max: 50,
            divisions: 49,
            activeColor: const Color(0xFFFF6B35),
            inactiveColor: Colors.white12,
            labels: RangeLabels(_minDen.toString(), _maxDen.toString()),
            onChanged: (v) => setState(() {
              _minDen = v.start.round();
              _maxDen = v.end.round();
            }),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '1',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.3),
                  fontSize: 12,
                ),
              ),
              Text(
                '50',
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

  void _showDenominatorModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DenominatorModal(
        selected: _selectedDenominators,
        onChanged: (updated) => setState(() {
          _selectedDenominators
            ..clear()
            ..addAll(updated);
        }),
      ),
    );
  }

  Widget _buildDenominatorSection() {
    final sorted = _selectedDenominators.toList()..sort();
    return _SectionCard(
      title:
          'DENOMINATORS  •  ${_selectedDenominators.isEmpty ? 'default 1–15' : '${_selectedDenominators.length} selected'}',
      icon: Icons.grid_view_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Preview chips
          if (_selectedDenominators.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: sorted.map((n) {
                final col = _colorForDenominator(n);
                return Chip(
                  label: Text(
                    '$n',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  backgroundColor: col.withOpacity(0.18),
                  deleteIcon: const Icon(
                    Icons.close,
                    size: 16,
                    color: Colors.white54,
                  ),
                  onDeleted: () =>
                      setState(() => _selectedDenominators.remove(n)),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: col.withOpacity(0.4)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
          ] else ...[
            // Default preview 1–15 as a compact row
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 15,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (_, i) {
                  final n = i + 1;
                  final col = _colorForDenominator(n);
                  return Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: col.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: col.withOpacity(0.35)),
                    ),
                    child: Center(
                      child: Text(
                        '$n',
                        style: TextStyle(
                          color: col,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Tap below to customise your selection',
              style: TextStyle(color: Colors.white38, fontSize: 11),
            ),
            const SizedBox(height: 10),
          ],
          // Open modal button
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _showDenominatorModal,
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4ECDC4), Color(0xFF6C63FF)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF4ECDC4).withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.tune_rounded, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Select Denominators',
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
              if (_selectedDenominators.isNotEmpty) ...[
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => setState(() => _selectedDenominators.clear()),
                  child: Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: const Icon(
                      Icons.clear_all_rounded,
                      color: Colors.white54,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImpSection() {
    return _SectionCard(
      title: 'IMP  •  MY IMPORTANT FRACTIONS',
      icon: Icons.star_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pin fractions you want to remember',
            style: TextStyle(color: Colors.white38, fontSize: 11),
          ),
          const SizedBox(height: 14),
          // List of saved notes
          if (_impNotes.isNotEmpty) ...[
            ..._impNotes.asMap().entries.map((entry) {
              final i = entry.key;
              final note = entry.value;
              final col = _colorForDenominator(note.denominator);
              final pct = (note.numerator / note.denominator) * 100;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: col.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: col.withOpacity(0.25)),
                  ),
                  child: Row(
                    children: [
                      FractionDisplay(
                        numerator: note.numerator,
                        denominator: note.denominator,
                        color: col,
                        fontSize: 18,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '= ${formatPercentage(pct)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            if (note.note.isNotEmpty)
                              Text(
                                note.note,
                                style: TextStyle(
                                  color: col.withOpacity(0.8),
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _impNotes.removeAt(i)),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.white24,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 6),
          ],
          // Add new IMP note button
          GestureDetector(
            onTap: _showAddImpNoteDialog,
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700).withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFFFD700).withOpacity(0.35),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_rounded, color: Color(0xFFFFD700), size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Add Important Fraction',
                    style: TextStyle(
                      color: Color(0xFFFFD700),
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddImpNoteDialog() {
    final numCtrl = TextEditingController();
    final denCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.star_rounded, color: Color(0xFFFFD700), size: 20),
            SizedBox(width: 8),
            Text(
              'Add IMP Fraction',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: _ImpTextField(
                    ctrl: numCtrl,
                    hint: 'Numerator',
                    label: 'e.g. 1',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      Container(width: 18, height: 2.5, color: Colors.white54),
                    ],
                  ),
                ),
                Expanded(
                  child: _ImpTextField(
                    ctrl: denCtrl,
                    hint: 'Denominator',
                    label: 'e.g. 9',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _ImpTextField(
              ctrl: noteCtrl,
              hint: 'Note (optional)',
              label: 'e.g. remember this!',
              isNote: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white38),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD700),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              final num = int.tryParse(numCtrl.text.trim());
              final den = int.tryParse(denCtrl.text.trim());
              if (num == null ||
                  den == null ||
                  den == 0 ||
                  num < 1 ||
                  den < 1) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Enter valid numerator and denominator'),
                  ),
                );
                return;
              }
              setState(() {
                _impNotes.add(
                  ImpNote(
                    numerator: num,
                    denominator: den,
                    note: noteCtrl.text.trim(),
                  ),
                );
              });
              Navigator.pop(ctx);
              HapticFeedback.lightImpact();
            },
            child: const Text(
              'Save',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w800,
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

class FractionPracticeScreen extends StatefulWidget {
  final List<int> denominators;

  const FractionPracticeScreen({super.key, required this.denominators});

  @override
  State<FractionPracticeScreen> createState() => _FractionPracticeScreenState();
}

class _FractionPracticeScreenState extends State<FractionPracticeScreen>
    with SingleTickerProviderStateMixin {
  int _currentDenIdx = 0;
  late AnimationController _slideCtrl;
  late Animation<Offset> _slideAnim;

  int get _currentDen => widget.denominators[_currentDenIdx];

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
    setState(() => _currentDenIdx = idx);
    _slideCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorForDenominator(_currentDen);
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
                      child: _DenTabBar(
                        denominators: widget.denominators,
                        currentIdx: _currentDenIdx,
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
                        _FractionHeader(denominator: _currentDen, color: color),
                        const SizedBox(height: 20),
                        // For each denominator we show the unit fraction and its percentage
                        _FractionRow(
                          numerator: 1,
                          denominator: _currentDen,
                          color: color,
                          delay: Duration.zero,
                        ),
                        // Additional fractions? For now only unit fraction. Could add 2/3 etc. but keep simple.
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (_currentDenIdx > 0)
                              _NavArrowButton(
                                label:
                                    '← ${widget.denominators[_currentDenIdx - 1]}',
                                color: _colorForDenominator(
                                  widget.denominators[_currentDenIdx - 1],
                                ),
                                onTap: () => _goTo(_currentDenIdx - 1),
                              )
                            else
                              const SizedBox.shrink(),
                            if (_currentDenIdx < widget.denominators.length - 1)
                              _NavArrowButton(
                                label:
                                    '${widget.denominators[_currentDenIdx + 1]} →',
                                color: _colorForDenominator(
                                  widget.denominators[_currentDenIdx + 1],
                                ),
                                onTap: () => _goTo(_currentDenIdx + 1),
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
// SCREEN 3 — Quiz Mode
// ─────────────────────────────────────────────

class FractionQuizScreen extends StatefulWidget {
  final List<int> denominators;

  const FractionQuizScreen({super.key, required this.denominators});

  @override
  State<FractionQuizScreen> createState() => _FractionQuizScreenState();
}

class _FractionQuizScreenState extends State<FractionQuizScreen>
    with TickerProviderStateMixin {
  final _rand = Random();
  final _ansCtrl = TextEditingController();
  final _focus = FocusNode();

  late int _denominator;
  String? _feedback;
  bool? _isCorrect;
  bool _answered = false;
  int _score = 0, _total = 0, _streak = 0, _bestStreak = 0;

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
    _shakeCtrl.dispose();
    _popCtrl.dispose();
    _cardCtrl.dispose();
    _streakCtrl.dispose();
    _ansCtrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _nextQuestion() {
    _denominator =
        widget.denominators[_rand.nextInt(widget.denominators.length)];
    _ansCtrl.clear();
    _feedback = null;
    _isCorrect = null;
    _answered = false;
    _cardCtrl.forward(from: 0);
    Future.delayed(
      const Duration(milliseconds: 180),
      () => _focus.requestFocus(),
    );
  }

  void _checkAnswer() {
    if (_answered) return;
    final input = _ansCtrl.text.trim();
    if (input.isEmpty) return;

    final userPercent = double.tryParse(input);
    final correctPercent = 100.0 / _denominator; // for unit fraction 1/den

    setState(() {
      _answered = true;
      _total++;
      // Allow a small tolerance for rounding
      const tolerance = 0.01;
      if (userPercent != null &&
          (userPercent - correctPercent).abs() <= tolerance) {
        _isCorrect = true;
        _score++;
        _streak++;
        if (_streak > _bestStreak) _bestStreak = _streak;
        _feedback =
            'Correct! 🎉 1/$_denominator = ${formatPercentage(correctPercent)}';
        _popCtrl.forward(from: 0);
        _streakCtrl.forward(from: 0);
        HapticFeedback.lightImpact();
      } else {
        _isCorrect = false;
        _streak = 0;
        _feedback =
            'Wrong! 1/$_denominator = ${formatPercentage(correctPercent)}';
        _shakeCtrl.forward(from: 0);
        HapticFeedback.heavyImpact();
      }
    });
  }

  Color get _fractionColor => _colorForDenominator(_denominator);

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
              _fractionColor.withOpacity(0.1),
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
                            child: _FractionQuestionCard(
                              denominator: _denominator,
                              color: _fractionColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _AnswerInputCard(
                        controller: _ansCtrl,
                        focusNode: _focus,
                        enabled: !_answered,
                        color: _fractionColor,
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
                                  denominator: _denominator,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 20),
                      if (_answered)
                        _NextButton(
                          color: _fractionColor,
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
                          color: _fractionColor,
                          decimalAllowed: true,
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
// DENOMINATOR MODAL (ListView style)
// ─────────────────────────────────────────────

class _DenominatorModal extends StatefulWidget {
  final Set<int> selected;
  final void Function(Set<int>) onChanged;

  const _DenominatorModal({required this.selected, required this.onChanged});

  @override
  State<_DenominatorModal> createState() => _DenominatorModalState();
}

class _DenominatorModalState extends State<_DenominatorModal> {
  late Set<int> _local;
  final _customCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _local = Set.from(widget.selected);
  }

  @override
  void dispose() {
    _customCtrl.dispose();
    super.dispose();
  }

  void _addCustom() {
    final val = int.tryParse(_customCtrl.text.trim());
    if (val == null || val < 1 || val > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a number between 1 and 100')),
      );
      return;
    }
    setState(() {
      _local.add(val);
      _customCtrl.clear();
    });
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.93,
      minChildSize: 0.45,
      expand: false,
      builder: (_, scrollCtrl) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF16213E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.grid_view_rounded,
                      color: Color(0xFF4ECDC4),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Select Denominators',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (_local.isNotEmpty)
                      TextButton(
                        onPressed: () => setState(() => _local.clear()),
                        child: const Text(
                          'Clear',
                          style: TextStyle(
                            color: Color(0xFFFF6584),
                            fontSize: 13,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Custom input
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Add custom (1–100)',
                          hintStyle: const TextStyle(
                            color: Colors.white30,
                            fontSize: 13,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.white.withOpacity(0.15),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.white.withOpacity(0.15),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFF4ECDC4),
                            ),
                          ),
                        ),
                        onSubmitted: (_) => _addCustom(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: _addCustom,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4ECDC4).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF4ECDC4).withOpacity(0.5),
                          ),
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: Color(0xFF4ECDC4),
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // List 1–15 default denominators + any custom
              Expanded(
                child: ListView.builder(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  itemCount: (() {
                    final extras = _local.where((n) => n > 15).toList()..sort();
                    return 15 + extras.length;
                  })(),
                  itemBuilder: (ctx, i) {
                    final extras = _local.where((n) => n > 15).toList()..sort();
                    final n = i < 15 ? (i + 1) : extras[i - 15];
                    final sel = _local.contains(n);
                    final col = _colorForDenominator(n);
                    final pct = formatPercentage(100.0 / n);

                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          if (sel)
                            _local.remove(n);
                          else
                            _local.add(n);
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: sel
                              ? col.withOpacity(0.18)
                              : Colors.white.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: sel
                                ? col.withOpacity(0.6)
                                : Colors.white.withOpacity(0.08),
                            width: sel ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Proper fraction display
                            SizedBox(
                              width: 48,
                              child: Center(
                                child: FractionDisplay(
                                  numerator: 1,
                                  denominator: n,
                                  color: sel ? col : col.withOpacity(0.5),
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '= $pct',
                                    style: TextStyle(
                                      color: sel
                                          ? Colors.white
                                          : Colors.white54,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '1 out of $n parts',
                                    style: TextStyle(
                                      color: sel
                                          ? col.withOpacity(0.7)
                                          : Colors.white24,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: sel
                                    ? col
                                    : Colors.white.withOpacity(0.06),
                                border: Border.all(
                                  color: sel ? col : Colors.white24,
                                  width: 1.5,
                                ),
                              ),
                              child: sel
                                  ? const Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 15,
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Done button
              Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                child: GestureDetector(
                  onTap: () {
                    widget.onChanged(_local);
                    Navigator.pop(context);
                  },
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4ECDC4), Color(0xFF6C63FF)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF4ECDC4).withOpacity(0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        _local.isEmpty
                            ? 'Use default (1–15)'
                            : 'Confirm ${_local.length} selected',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
// IMP TEXT FIELD HELPER
// ─────────────────────────────────────────────

class _ImpTextField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final String label;
  final bool isNote;

  const _ImpTextField({
    required this.ctrl,
    required this.hint,
    required this.label,
    this.isNote = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: ctrl,
      keyboardType: isNote ? TextInputType.text : TextInputType.number,
      inputFormatters: isNote ? [] : [FilteringTextInputFormatter.digitsOnly],
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: const TextStyle(color: Colors.white38, fontSize: 12),
        hintText: label,
        hintStyle: const TextStyle(color: Colors.white24, fontSize: 12),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFFFD700)),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// REUSABLE SUB-WIDGETS (adapted from tables app)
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

class _DenTabBar extends StatelessWidget {
  final List<int> denominators;
  final int currentIdx;
  final void Function(int) onTap;

  const _DenTabBar({
    required this.denominators,
    required this.currentIdx,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: denominators.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final d = denominators[i];
          final sel = i == currentIdx;
          final col = _colorForDenominator(d);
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
                '$d',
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

class _FractionHeader extends StatelessWidget {
  final int denominator;
  final Color color;

  const _FractionHeader({required this.denominator, required this.color});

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
              child: FractionDisplay(
                numerator: 1,
                denominator: denominator,
                color: color,
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  FractionDisplay(
                    numerator: 1,
                    denominator: denominator,
                    color: Colors.white,
                    fontSize: 16,
                  ),
                  const Text(
                    '  as %',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              Text(
                '= ${formatPercentage(100.0 / denominator)}',
                style: TextStyle(color: color.withOpacity(0.8), fontSize: 15),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FractionRow extends StatefulWidget {
  final int numerator, denominator;
  final Color color;
  final Duration delay;

  const _FractionRow({
    required this.numerator,
    required this.denominator,
    required this.color,
    required this.delay,
  });

  @override
  State<_FractionRow> createState() => _FractionRowState();
}

class _FractionRowState extends State<_FractionRow>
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
    final percent = (widget.numerator / widget.denominator) * 100;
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
                // Stacked fraction display
                SizedBox(
                  width: 56,
                  child: Center(
                    child: FractionDisplay(
                      numerator: widget.numerator,
                      denominator: widget.denominator,
                      color: widget.color,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        '=  ',
                        style: TextStyle(
                          fontSize: 17,
                          color: Colors.white.withOpacity(0.5),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        formatPercentage(percent),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                        ),
                      ),
                    ],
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

class _FractionQuestionCard extends StatelessWidget {
  final int denominator;
  final Color color;

  const _FractionQuestionCard({required this.denominator, required this.color});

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
            'What is the percentage?',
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
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color.withOpacity(0.4)),
                ),
                child: Center(
                  child: FractionDisplay(
                    numerator: 1,
                    denominator: denominator,
                    color: color,
                    fontSize: 26,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '=',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 36,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color.withOpacity(0.5), width: 2),
                ),
                child: Center(
                  child: Text(
                    '?%',
                    style: TextStyle(
                      color: color,
                      fontSize: 28,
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
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*')),
              ],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
              decoration: InputDecoration(
                hintText: 'Type percentage…',
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.18),
                  fontSize: 22,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
              onSubmitted: (_) => onSubmit(),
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
  final bool decimalAllowed;

  const _NumberPad({
    required this.onNumber,
    required this.onDelete,
    required this.onSubmit,
    required this.color,
    this.decimalAllowed = false,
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
              if (decimalAllowed)
                Expanded(
                  child: GestureDetector(
                    onTap: () => onNumber('.'),
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          '.',
                          style: TextStyle(color: Colors.white54, fontSize: 24),
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 10),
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
  final int denominator;

  const _QuizFeedbackCard({
    required this.message,
    required this.isCorrect,
    required this.denominator,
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
    final color = widget.isCorrect
        ? const Color(0xFF43E97B)
        : const Color(0xFFFF6584);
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
                  widget.isCorrect
                      ? Icons.check_circle_rounded
                      : Icons.highlight_off_rounded,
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
                      widget.isCorrect ? 'Correct!' : 'Not quite!',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.message,
                      style: TextStyle(
                        color: color.withOpacity(0.8),
                        fontSize: 14,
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
