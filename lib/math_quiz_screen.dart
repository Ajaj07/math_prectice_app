import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MathQuizApp());
}

class MathQuizApp extends StatelessWidget {
  const MathQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Math Quiz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const RangeSetupScreen(),
    );
  }
}

// ─────────────────────────────────────────────
// SCREEN 1 — Range Setup
// ─────────────────────────────────────────────
class RangeSetupScreen extends StatefulWidget {
  const RangeSetupScreen({super.key});

  @override
  State<RangeSetupScreen> createState() => _RangeSetupScreenState();
}

enum QuizModeSelection { squareOnly, cubeOnly, both }

class _RangeSetupScreenState extends State<RangeSetupScreen>
    with SingleTickerProviderStateMixin {
  final _minCtrl = TextEditingController(text: '1');
  final _maxCtrl = TextEditingController(text: '30');
  final _formKey = GlobalKey<FormState>();
  QuizModeSelection _selectedMode = QuizModeSelection.both;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
            begin: const Offset(0, 0.18), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  void _startQuiz() {
    if (!_formKey.currentState!.validate()) return;
    final min = int.parse(_minCtrl.text.trim());
    final max = int.parse(_maxCtrl.text.trim());
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, a, __) => QuizScreen(minVal: min, maxVal: max, modeSelection: _selectedMode),
        transitionsBuilder: (_, a, __, child) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position:
                Tween<Offset>(begin: const Offset(0.06, 0), end: Offset.zero)
                    .animate(a),
            child: child,
          ),
        ),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
                horizontal: size.width > 600 ? size.width * 0.2 : 28,
                vertical: 32),
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      // Header icon
                      Center(
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6C63FF).withOpacity(0.5),
                                blurRadius: 30,
                                spreadRadius: 4,
                              )
                            ],
                          ),
                          child: const Icon(Icons.calculate_rounded,
                              size: 44, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 32),
                      const Center(
                        child: Text(
                          'Math Quiz',
                          style: TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: -1,
                          ),
                        ),
                      ),
                      const Center(
                        child: Text(
                          'Squares & Cubes Challenge',
                          style: TextStyle(
                              fontSize: 15,
                              color: Color(0xFFB0AAFF),
                              letterSpacing: 0.3),
                        ),
                      ),
                      const SizedBox(height: 48),

                      // Card
                      _GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Set Number Range',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Questions will be picked randomly within this range.',
                              style: TextStyle(
                                  color: Color(0xFF9E99CC), fontSize: 13),
                            ),
                            const SizedBox(height: 28),
                            Row(
                              children: [
                                Expanded(
                                  child: _RangeField(
                                    controller: _minCtrl,
                                    label: 'Min',
                                    hint: '1',
                                    validator: (v) {
                                      if (v == null || v.isEmpty)
                                        return 'Required';
                                      final n = int.tryParse(v);
                                      if (n == null) return 'Invalid';
                                      if (n < 1) return '≥ 1';
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 16),
                                const Text('—',
                                    style: TextStyle(
                                        color: Colors.white54, fontSize: 22)),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _RangeField(
                                    controller: _maxCtrl,
                                    label: 'Max',
                                    hint: '30',
                                    validator: (v) {
                                      if (v == null || v.isEmpty)
                                        return 'Required';
                                      final n = int.tryParse(v);
                                      if (n == null) return 'Invalid';
                                      final min =
                                          int.tryParse(_minCtrl.text) ?? 0;
                                      if (n <= min) return '> Min';
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Mode selector
                      const Text(
                        'QUIZ MODE',
                        style: TextStyle(
                          color: Color(0xFF9E99CC),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _ModeChip(
                            icon: Icons.square_foot,
                            label: 'Squares',
                            color: const Color(0xFF6C63FF),
                            selected: _selectedMode == QuizModeSelection.squareOnly,
                            onTap: () => setState(() => _selectedMode = QuizModeSelection.squareOnly),
                          ),
                          const SizedBox(width: 10),
                          _ModeChip(
                            icon: Icons.view_in_ar_rounded,
                            label: 'Cubes',
                            color: const Color(0xFFFF6584),
                            selected: _selectedMode == QuizModeSelection.cubeOnly,
                            onTap: () => setState(() => _selectedMode = QuizModeSelection.cubeOnly),
                          ),
                          const SizedBox(width: 10),
                          _ModeChip(
                            icon: Icons.shuffle_rounded,
                            label: 'Both',
                            color: const Color(0xFF43E97B),
                            selected: _selectedMode == QuizModeSelection.both,
                            onTap: () => setState(() => _selectedMode = QuizModeSelection.both),
                          ),
                        ],
                      ),

                      const SizedBox(height: 44),

                      // Start button
                      SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6C63FF).withOpacity(0.4),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              )
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: _startQuiz,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                            ),
                            child: const Text(
                              'Start Quiz',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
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
}

// ─────────────────────────────────────────────
// SCREEN 2 — Quiz
// ─────────────────────────────────────────────
enum QuizMode { square, cube }

class QuizScreen extends StatefulWidget {
  final int minVal, maxVal;
  final QuizModeSelection modeSelection;
  const QuizScreen({super.key, required this.minVal, required this.maxVal, required this.modeSelection});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen>
    with TickerProviderStateMixin {
  final _rand = Random();
  final _answerCtrl = TextEditingController();
  final _focusNode = FocusNode();

  late int _currentNumber;
  late QuizMode _mode;
  String? _feedback;
  bool? _isCorrect;
  int _score = 0;
  int _total = 0;
  bool _answered = false;

  late AnimationController _shakeCtrl;
  late Animation<double> _shakeAnim;
  late AnimationController _popCtrl;
  late Animation<double> _popAnim;
  late AnimationController _cardCtrl;
  late Animation<Offset> _cardSlide;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticOut));

    _popCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _popAnim = CurvedAnimation(parent: _popCtrl, curve: Curves.elasticOut);

    _cardCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 450));
    _cardSlide = Tween<Offset>(
            begin: const Offset(1.2, 0), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _cardCtrl, curve: Curves.easeOutCubic));

    _generateQuestion();
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    _popCtrl.dispose();
    _cardCtrl.dispose();
    _answerCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _generateQuestion() {
    _currentNumber =
        widget.minVal + _rand.nextInt(widget.maxVal - widget.minVal + 1);
    _mode = widget.modeSelection == QuizModeSelection.squareOnly
        ? QuizMode.square
        : widget.modeSelection == QuizModeSelection.cubeOnly
            ? QuizMode.cube
            : (_rand.nextBool() ? QuizMode.square : QuizMode.cube);
    _answerCtrl.clear();
    _feedback = null;
    _isCorrect = null;
    _answered = false;
    _cardCtrl.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _focusNode.requestFocus();
    });
  }

  double get _correctAnswer {
    if (_mode == QuizMode.square) return (_currentNumber * _currentNumber).toDouble();
    return (_currentNumber * _currentNumber * _currentNumber).toDouble();
  }

  String _formatAnswer(double val) {
    if ((val - val.roundToDouble()).abs() < 0.001) {
      return val.round().toString();
    }
    return val.toStringAsFixed(4);
  }

  void _checkAnswer() {
    if (_answered) return;
    final input = _answerCtrl.text.trim();
    if (input.isEmpty) return;

    final userVal = double.tryParse(input);
    final correct = _correctAnswer;

    setState(() {
      _answered = true;
      _total++;

      if (userVal != null && (userVal - correct).abs() < 0.01) {
        _isCorrect = true;
        _score++;
        _feedback = '🎉 Correct! The answer is ${_formatAnswer(correct)}';
        _popCtrl.forward(from: 0);
        HapticFeedback.lightImpact();
      } else {
        _isCorrect = false;
        _feedback = '❌ Wrong! The correct answer is ${_formatAnswer(correct)}';
        _shakeCtrl.forward(from: 0);
        HapticFeedback.heavyImpact();
      }
    });
  }

  void _nextQuestion() {
    setState(() => _generateQuestion());
  }

  String get _questionText {
    if (_mode == QuizMode.square) return '$_currentNumber² = ?';
    return '$_currentNumber³ = ?';
  }

  String get _questionLabel {
    if (_mode == QuizMode.square)
      return 'What is the Square of $_currentNumber?';
    return 'What is the Cube of $_currentNumber?';
  }

  Color get _modeColor =>
      _mode == QuizMode.square
          ? const Color(0xFF6C63FF)
          : const Color(0xFFFF6584);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final hPad = size.width > 600 ? size.width * 0.2 : 24.0;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding:
                    EdgeInsets.symmetric(horizontal: hPad, vertical: 16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white, size: 18),
                      ),
                    ),
                    const Spacer(),
                    _ScoreBadge(score: _score, total: _total),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: hPad),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),

                      // Mode badge
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 7),
                        decoration: BoxDecoration(
                          color: _modeColor.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                              color: _modeColor.withOpacity(0.5), width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _mode == QuizMode.square
                                  ? Icons.square_foot
                                  : Icons.view_in_ar_rounded,
                              color: _modeColor,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _mode == QuizMode.square
                                  ? 'Square'
                                  : 'Cube',
                              style: TextStyle(
                                  color: _modeColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Question card
                      SlideTransition(
                        position: _cardSlide,
                        child: AnimatedBuilder(
                          animation: _shakeAnim,
                          builder: (_, child) {
                            final offset = _answered && !(_isCorrect ?? true)
                                ? sin(_shakeAnim.value * pi * 6) * 10
                                : 0.0;
                            return Transform.translate(
                              offset: Offset(offset, 0),
                              child: child,
                            );
                          },
                          child: ScaleTransition(
                            scale: _isCorrect == true
                                ? Tween<double>(begin: 1, end: 1.03)
                                    .animate(_popAnim)
                                : const AlwaysStoppedAnimation(1.0),
                            child: _GlassCard(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 28, vertical: 36),
                              child: Column(
                                children: [
                                  Text(
                                    _questionLabel,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFFB0AAFF),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  ShaderMask(
                                    shaderCallback: (bounds) =>
                                        LinearGradient(
                                          colors: [
                                            _modeColor,
                                            const Color(0xFFFFFFFF)
                                          ],
                                        ).createShader(bounds),
                                    child: Text(
                                      _questionText,
                                      style: const TextStyle(
                                        fontSize: 60,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        letterSpacing: -2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Range: ${widget.minVal} – ${widget.maxVal}',
                                    style: const TextStyle(
                                        color: Colors.white38, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Input field
                      _GlassCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Your Answer',
                              style: TextStyle(
                                  color: Color(0xFF9E99CC), fontSize: 13),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _answerCtrl,
                                    focusNode: _focusNode,
                                    enabled: !_answered,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true, signed: false),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Enter value…',
                                      hintStyle: TextStyle(
                                          color: Colors.white.withOpacity(0.2),
                                          fontSize: 20),
                                      border: InputBorder.none,
                                    ),
                                    onSubmitted: (_) => _checkAnswer(),
                                  ),
                                ),
                                if (!_answered)
                                  GestureDetector(
                                    onTap: _checkAnswer,
                                    child: Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            _modeColor,
                                            _modeColor.withOpacity(0.7)
                                          ],
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(14),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                _modeColor.withOpacity(0.4),
                                            blurRadius: 14,
                                            offset: const Offset(0, 4),
                                          )
                                        ],
                                      ),
                                      child: const Icon(
                                          Icons.check_rounded,
                                          color: Colors.white,
                                          size: 26),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Feedback
                      AnimatedSize(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOutCubic,
                        child: _feedback != null
                            ? Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: _FeedbackCard(
                                  message: _feedback!,
                                  isCorrect: _isCorrect!,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),

                      const SizedBox(height: 24),

                      // Next button
                      if (_answered)
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF6C63FF),
                                  Color(0xFFFF6584)
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF6C63FF)
                                      .withOpacity(0.35),
                                  blurRadius: 18,
                                  offset: const Offset(0, 7),
                                )
                              ],
                            ),
                            child: ElevatedButton.icon(
                              onPressed: _nextQuestion,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                              ),
                              icon: const Icon(Icons.arrow_forward_rounded,
                                  color: Colors.white),
                              label: const Text(
                                'Next Question',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),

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
// REUSABLE WIDGETS
// ─────────────────────────────────────────────

class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;

  const _GlassCard({required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.12), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 30,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: child,
    );
  }
}

class _RangeField extends StatelessWidget {
  final TextEditingController controller;
  final String label, hint;
  final String? Function(String?)? validator;

  const _RangeField(
      {required this.controller,
      required this.label,
      required this.hint,
      this.validator});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: Color(0xFF9E99CC),
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(
              color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 20),
            filled: true,
            fillColor: Colors.white.withOpacity(0.07),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide:
                  const BorderSide(color: Color(0xFF6C63FF), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide:
                  const BorderSide(color: Color(0xFFFF6584), width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.22) : color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? color : color.withOpacity(0.25),
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: selected ? color : color.withOpacity(0.5), size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? color : color.withOpacity(0.5),
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  final int score, total;

  const _ScoreBadge({required this.score, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFFFFD700), size: 18),
          const SizedBox(width: 6),
          Text(
            '$score / $total',
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _FeedbackCard extends StatefulWidget {
  final String message;
  final bool isCorrect;

  const _FeedbackCard({required this.message, required this.isCorrect});

  @override
  State<_FeedbackCard> createState() => _FeedbackCardState();
}

class _FeedbackCardState extends State<_FeedbackCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.isCorrect ? const Color(0xFF43E97B) : const Color(0xFFFF6584);
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.4), width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.isCorrect
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  widget.message,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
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