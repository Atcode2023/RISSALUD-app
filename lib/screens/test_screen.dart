import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import 'results_screen.dart';

class _Question {
  final int number;
  final String question;
  final String category;
  final String? unit;
  final String riskHint;
  final IconData icon;
  final Color color;

  const _Question({
    required this.number,
    required this.question,
    required this.category,
    this.unit,
    required this.riskHint,
    required this.icon,
    required this.color,
  });
}

const _questions = [
  _Question(
    number: 1,
    question: 'Índice de Masa Corporal',
    category: 'Índice corporal',
    riskHint: 'IMC = Peso / Altura². Riesgo: ≥25 kg/m²',
    icon: Icons.monitor_weight,
    color: Color(0xFFD946EF),
  ),
  _Question(
    number: 2,
    question: '¿Cuál es tu circunferencia abdominal?',
    category: 'Circunferencia abdominal',
    unit: 'cm',
    riskHint: 'Hombres >102 cm · Mujeres >88 cm',
    icon: Icons.straighten,
    color: Color(0xFFEF4444),
  ),
  _Question(
    number: 3,
    question: '¿Cuál es tu Presión Arterial Sistólica?',
    category: 'Presión arterial',
    unit: 'mmHg',
    riskHint: 'Riesgo: ≥130 mmHg',
    icon: Icons.favorite,
    color: Color(0xFFF97316),
  ),
  _Question(
    number: 4,
    question: '¿Cuál es tu Presión Arterial Diastólica?',
    category: 'Presión arterial',
    unit: 'mmHg',
    riskHint: 'Riesgo: ≥85 mmHg',
    icon: Icons.favorite_border,
    color: Color(0xFFF97316),
  ),
  _Question(
    number: 5,
    question: '¿Cuál es tu Glucosa en Ayuno?',
    category: 'Glucosa elevada',
    unit: 'mg/dL',
    riskHint: 'Riesgo: ≥110 mg/dL',
    icon: Icons.water_drop,
    color: Color(0xFF8B5CF6),
  ),
  _Question(
    number: 6,
    question: '¿Cuáles son tus Triglicéridos?',
    category: 'Triglicéridos',
    unit: 'mg/dL',
    riskHint: 'Riesgo: ≥150 mg/dL',
    icon: Icons.science,
    color: Color(0xFFEC4899),
  ),
  _Question(
    number: 7,
    question: '¿Cuál es tu Colesterol HDL?',
    category: 'HDL (Colesterol bueno)',
    unit: 'mg/dL',
    riskHint: 'Hombres <40 · Mujeres <50 mg/dL',
    icon: Icons.shield,
    color: Color(0xFF14B8A6),
  ),
];

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> with TickerProviderStateMixin {
  final _pageCtrl = PageController();
  int _current = 0;
  bool _submitting = false;

  // 6 controllers numéricos: Q2=cintura, Q3=sist, Q4=diast, Q5=gluc, Q6=trig, Q7=HDL
  final List<TextEditingController> _numCtrls =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes =
      List.generate(6, (_) => FocusNode());

  // Controllers para paso dual (peso + altura)
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightFocus = FocusNode();
  final _heightFocus = FocusNode();


  late AnimationController _progressAnim;
  late Animation<double> _progressTween;

  @override
  void initState() {
    super.initState();
    _progressAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _updateProgress();
    // Focus primer input después del build
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusCurrent());
  }

  // Mapea número de pregunta a índice del controller numérico
  // Q2=cintura, Q3=sistólica, Q4=diastólica, Q5=glucosa, Q6=triglicéridos, Q7=HDL
  int _numIdx(int qNumber) {
    const map = {2: 0, 3: 1, 4: 2, 5: 3, 6: 4, 7: 5};
    return map[qNumber]!;
  }


  void _updateProgress() {
    final target = (_current + 1) / _questions.length;
    _progressTween = Tween<double>(
      begin: _progressAnim.value,
      end: target,
    ).animate(CurvedAnimation(parent: _progressAnim, curve: Curves.easeInOut));
    _progressAnim.forward(from: 0);
  }

  void _focusCurrent() {
    final q = _questions[_current];
    if (q.number == 1) {
      // Paso dual: focus en peso
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) _weightFocus.requestFocus();
      });
    } else {
      final idx = _numIdx(q.number);
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) _focusNodes[idx].requestFocus();
      });
    }
  }

  void _goTo(int page) {
    _pageCtrl.animateToPage(page,
        duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
    setState(() => _current = page);
    _updateProgress();
    _focusCurrent();
  }

  void _next() {
    if (!_validateCurrent()) return;
    if (_current < _questions.length - 1) _goTo(_current + 1);
  }

  void _prev() {
    if (_current > 0) _goTo(_current - 1);
  }

  bool _validateCurrent() {
    final q = _questions[_current];
    if (q.number == 1) {
      final w = _weightCtrl.text.trim();
      final h = _heightCtrl.text.trim();
      if (w.isEmpty || h.isEmpty || double.tryParse(w) == null || double.tryParse(h) == null) {
        _showValidationError('Ingresa peso y altura');
        return false;
      }
      return true;
    }
    final text = _numCtrls[_numIdx(q.number)].text.trim();
    if (text.isEmpty) {
      _showValidationError('Ingresa un valor para continuar');
      return false;
    }
    if (double.tryParse(text) == null) {
      _showValidationError('Ingresa un número válido');
      return false;
    }
    return true;
  }

  void _showValidationError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.white),
          const SizedBox(width: 8),
          Expanded(child: Text(msg)),
        ]),
        backgroundColor: const Color(0xFFF97316),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_validateCurrent()) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF22C55E).withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.assessment_rounded,
              size: 40, color: Color(0xFF22C55E)),
        ),
        title: const Text('¿Evaluar ahora?',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text(
          'Se calculará tu riesgo metabólico y el resultado quedará guardado en tu historial.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, height: 1.4),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Revisar',
                style: TextStyle(color: Colors.grey[600], fontSize: 16)),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF22C55E),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Evaluar', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    setState(() => _submitting = true);

    final weightKg = double.tryParse(_weightCtrl.text) ?? 0;
    final heightCm = double.tryParse(_heightCtrl.text) ?? 0;
    final heightM = heightCm / 100;
    final computedBmi = weightKg > 0 && heightM > 0
        ? double.parse((weightKg / (heightM * heightM)).toStringAsFixed(1))
        : null;

    final payload = {
      'measurements': {
        'waistCircumference_cm': double.tryParse(_numCtrls[0].text) ?? 0,
        'systolicBP_mmHg': double.tryParse(_numCtrls[1].text) ?? 0,
        'diastolicBP_mmHg': double.tryParse(_numCtrls[2].text) ?? 0,
        'fastingGlucose_mgdL': double.tryParse(_numCtrls[3].text) ?? 0,
        'triglycerides_mgdL': double.tryParse(_numCtrls[4].text) ?? 0,
        'hdlCholesterol_mgdL': double.tryParse(_numCtrls[5].text) ?? 0,
      },
      'weight_kg': weightKg > 0 ? weightKg : null,
      'height_cm': heightCm > 0 ? heightCm : null,
      'bmi_kgm2': computedBmi,
    };

    try {
      final res = await ApiService.submitReading(payload);
      setState(() => _submitting = false);

      if (res['success'] == true && mounted) {
        await _showSuccessOverlay();
        if (mounted) {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => ResultsScreen(
                riskScore: res['data']['riskScore'],
                measurements:
                    payload['measurements'] as Map<String, dynamic>,
              ),
              transitionsBuilder: (_, anim, __, child) => SlideTransition(
                position: Tween<Offset>(
                        begin: const Offset(0, 0.3), end: Offset.zero)
                    .animate(CurvedAnimation(
                        parent: anim, curve: Curves.easeOut)),
                child: FadeTransition(opacity: anim, child: child),
              ),
              transitionDuration: const Duration(milliseconds: 500),
            ),
          );
        }
      } else if (mounted) {
        _showValidationError(res['message'] ?? 'Error al enviar evaluación');
      }
    } catch (e) {
      setState(() => _submitting = false);
      if (mounted) _showValidationError('Error de conexión al servidor');
    }
  }

  Future<void> _showSuccessOverlay() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (ctx.mounted) Navigator.pop(ctx);
        });
        return Center(
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 30),
              ],
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, size: 72, color: Color(0xFF22C55E)),
                SizedBox(height: 16),
                Text('Evaluación registrada',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.none,
                        color: Color(0xFF1E293B))),
                SizedBox(height: 4),
                Text('Calculando resultado...',
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        decoration: TextDecoration.none,
                        fontWeight: FontWeight.normal)),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_current];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF64748B)),
          onPressed: () {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                title: const Text('¿Salir de la evaluación?',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                content: const Text('Se perderán los datos ingresados.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Continuar')),
                  FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: Colors.red[400]),
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.pop(context);
                    },
                    child: const Text('Salir'),
                  ),
                ],
              ),
            );
          },
        ),
        title: Text(
          'Pregunta ${_current + 1} de ${_questions.length}',
          style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 14,
              fontWeight: FontWeight.w500),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: AnimatedBuilder(
              animation: _progressAnim,
              builder: (_, __) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: _progressTween.value,
                  backgroundColor: Colors.grey[200],
                  color: q.color,
                  minHeight: 6,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: PageView.builder(
              controller: _pageCtrl,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _questions.length,
              itemBuilder: (_, i) => _buildQuestion(_questions[i]),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Row(
                children: [
                  if (_current > 0)
                    SizedBox(
                      height: 56,
                      width: 56,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          side: BorderSide(color: Colors.grey[300]!),
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: _prev,
                        child:
                            const Icon(Icons.arrow_back_rounded, size: 22),
                      ),
                    ),
                  if (_current > 0) const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor:
                              _current < _questions.length - 1
                                  ? q.color
                                  : const Color(0xFF22C55E),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        onPressed: _submitting
                            ? null
                            : _current < _questions.length - 1
                                ? _next
                                : _submit,
                        child: _submitting
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white))
                            : Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _current < _questions.length - 1
                                        ? 'Siguiente'
                                        : 'Evaluar',
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    _current < _questions.length - 1
                                        ? Icons.arrow_forward_rounded
                                        : Icons.check_circle_rounded,
                                    size: 20,
                                  ),
                                ],
                              ),
                      ),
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

  Widget _buildQuestion(_Question q) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: q.color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(q.icon, size: 48, color: q.color),
          ),
          const SizedBox(height: 12),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: q.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(q.category,
                style: TextStyle(
                    color: q.color,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
          ),
          const SizedBox(height: 24),
          Text(q.question,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                  height: 1.3)),
          const SizedBox(height: 32),
          if (q.number == 1) _buildDualInput(q)
          else _buildNumericInput(q),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: Colors.amber.withValues(alpha: 0.2)),
            ),
            child: Row(children: [
              Icon(Icons.info_outline,
                  color: Colors.amber[700], size: 20),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(q.riskHint,
                      style: TextStyle(
                          color: Colors.amber[800], fontSize: 13))),
            ]),
          ),
        ],
      ),
    );
  }

  double? _calcBmi() {
    final w = double.tryParse(_weightCtrl.text);
    final h = double.tryParse(_heightCtrl.text);
    if (w == null || h == null || w <= 0 || h <= 0) return null;
    final hm = h / 100;
    return double.parse((w / (hm * hm)).toStringAsFixed(1));
  }

  Widget _buildDualInput(_Question q) {
    final bmi = _calcBmi();
    final isRisk = bmi != null && bmi >= 25;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: q.color.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, 8)),
                  ],
                ),
                child: TextField(
                  controller: _weightCtrl,
                  focusNode: _weightFocus,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: q.color),
                  decoration: InputDecoration(
                    labelText: 'Peso',
                    suffixText: 'kg',
                    suffixStyle: TextStyle(color: q.color.withValues(alpha: 0.5), fontSize: 16),
                    filled: true, fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: Colors.grey[200]!)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: Colors.grey[200]!)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: q.color, width: 2)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _heightFocus.requestFocus(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: q.color.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, 8)),
                  ],
                ),
                child: TextField(
                  controller: _heightCtrl,
                  focusNode: _heightFocus,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: q.color),
                  decoration: InputDecoration(
                    labelText: 'Altura',
                    suffixText: 'cm',
                    suffixStyle: TextStyle(color: q.color.withValues(alpha: 0.5), fontSize: 16),
                    filled: true, fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: Colors.grey[200]!)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: Colors.grey[200]!)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: q.color, width: 2)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) {
                    if (_current < _questions.length - 1) _next();
                  },
                ),
              ),
            ),
          ],
        ),
        if (bmi != null) ...[
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: BoxDecoration(
              color: isRisk ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isRisk ? const Color(0xFFFCA5A5) : const Color(0xFFBBF7D0), width: 1.5),
            ),
            child: Column(
              children: [
                Text('IMC CALCULADO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey[500], letterSpacing: 1.5)),
                const SizedBox(height: 6),
                Text('$bmi', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: isRisk ? const Color(0xFFEF4444) : const Color(0xFF22C55E))),
                Text('kg/m²', style: TextStyle(fontSize: 14, color: Colors.grey[500])),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: (bmi < 18.5 ? const Color(0xFF3B82F6) : bmi < 25 ? const Color(0xFF22C55E) : bmi < 30 ? const Color(0xFFF97316) : const Color(0xFFEF4444)).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    bmi < 18.5 ? 'Bajo peso' : bmi < 25 ? 'Normal' : bmi < 30 ? 'Sobrepeso' : 'Obesidad',
                    style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13,
                      color: bmi < 18.5 ? const Color(0xFF3B82F6) : bmi < 25 ? const Color(0xFF22C55E) : bmi < 30 ? const Color(0xFFF97316) : const Color(0xFFEF4444),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNumericInput(_Question q) {
    final idx = _numIdx(q.number);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: q.color.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 8)),
        ],
      ),
      child: TextField(
        controller: _numCtrls[idx],
        focusNode: _focusNodes[idx],
        keyboardType:
            const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
        ],
        textAlign: TextAlign.center,
        style: TextStyle(
            fontSize: 36, fontWeight: FontWeight.bold, color: q.color),
        decoration: InputDecoration(
          hintText: '0',
          hintStyle: TextStyle(color: Colors.grey[300], fontSize: 36),
          suffixText: q.unit,
          suffixStyle: TextStyle(
              color: q.color.withValues(alpha: 0.5),
              fontSize: 18,
              fontWeight: FontWeight.w500),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: Colors.grey[200]!)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: Colors.grey[200]!)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: q.color, width: 2)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        ),
        onSubmitted: (_) {
          if (_current < _questions.length - 1) _next();
        },
      ),
    );
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _progressAnim.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _weightFocus.dispose();
    _heightFocus.dispose();
    for (final c in _numCtrls) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }
}

