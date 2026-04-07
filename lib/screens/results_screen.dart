import 'package:flutter/material.dart';

class ResultsScreen extends StatefulWidget {
  final Map<String, dynamic> riskScore;
  final Map<String, dynamic>? measurements;

  const ResultsScreen({
    super.key,
    required this.riskScore,
    this.measurements,
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.elasticOut),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animCtrl,
        curve: const Interval(0.3, 1.0, curve: Curves.easeIn),
      ),
    );
    _animCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    final detected = widget.riskScore['metabolicSyndromeDetected'] == true;
    final riskLevel = widget.riskScore['riskLevel'] ?? 'low';
    final criteria =
        List<String>.from(widget.riskScore['criteriaTriggered'] ?? []);
    final m = widget.measurements;

    Color mainColor;
    String riskText;
    IconData riskIcon;
    String subtitle;

    switch (riskLevel) {
      case 'high':
        mainColor = const Color(0xFFEF4444);
        riskText = 'ALTO';
        riskIcon = Icons.warning_rounded;
        subtitle =
            'Se detectó síndrome metabólico.\nConsulte a un especialista.';
        break;
      case 'moderate':
        mainColor = const Color(0xFFF97316);
        riskText = 'MODERADO';
        riskIcon = Icons.shield_outlined;
        subtitle =
            'Algunos indicadores están elevados.\nSe recomienda seguimiento.';
        break;
      default:
        mainColor = const Color(0xFF22C55E);
        riskText = 'BAJO';
        riskIcon = Icons.verified_rounded;
        subtitle = 'Sus indicadores están dentro\nde los rangos normales.';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      // Botones fijos al fondo
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () =>
                      Navigator.popUntil(context, (route) => route.isFirst),
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('Volver al Inicio',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    side: BorderSide(color: Colors.grey[300]!),
                  ),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  label: const Text('Volver',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 12),

              // Icono animado
              AnimatedBuilder(
                animation: _animCtrl,
                builder: (_, __) => Transform.scale(
                  scale: _scaleAnim.value,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: mainColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: mainColor.withValues(alpha: 0.15),
                          blurRadius: 40,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                    child: Icon(riskIcon, size: 64, color: mainColor),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Nivel de riesgo
              FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [
                    Text(
                      'Nivel de Riesgo',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 10),
                      decoration: BoxDecoration(
                        color: mainColor,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: mainColor.withValues(alpha: 0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Text(
                        riskText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      detected
                          ? 'Síndrome Metabólico Detectado'
                          : 'Sin Síndrome Metabólico',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: mainColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              // Criterios alterados
              if (criteria.isNotEmpty) ...[
                const SizedBox(height: 24),
                _SectionCard(
                  icon: Icons.flag_rounded,
                  iconColor: Colors.orange[700]!,
                  title: 'Criterios alterados (${criteria.length})',
                  child: Column(
                    children: criteria.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.orange.withValues(alpha: 0.15)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color:
                                      Colors.orange.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    '${entry.key + 1}',
                                    style: TextStyle(
                                      color: Colors.orange[800],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  entry.value,
                                  style: TextStyle(
                                    color: Colors.orange[900],
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],

              // Sin criterios
              if (!detected && criteria.isEmpty) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: Colors.green.withValues(alpha: 0.15)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.eco,
                          size: 36, color: Color(0xFF22C55E)),
                      const SizedBox(height: 10),
                      Text(
                        'Todos sus indicadores están dentro de los rangos normales. '
                        'Continúe con hábitos saludables.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.green[800],
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Tabla de mediciones
              if (m != null) ...[
                const SizedBox(height: 24),
                _SectionCard(
                  icon: Icons.analytics_rounded,
                  iconColor: const Color(0xFF2563EB),
                  title: 'Resumen de Mediciones',
                  child: Column(
                    children: [
                      _MeasurementRow(
                        label: 'Cintura',
                        value: '${_fmt(m['waistCircumference_cm'])} cm',
                        icon: Icons.straighten,
                        isRisk: criteria.any((c) => c.contains('cintura')),
                      ),
                      _MeasurementRow(
                        label: 'Presión arterial',
                        value:
                            '${_fmt(m['systolicBP_mmHg'])}/${_fmt(m['diastolicBP_mmHg'])} mmHg',
                        icon: Icons.favorite,
                        isRisk: criteria.any((c) => c.contains('arterial')),
                      ),
                      _MeasurementRow(
                        label: 'Glucosa en ayunas',
                        value: '${_fmt(m['fastingGlucose_mgdL'])} mg/dL',
                        icon: Icons.water_drop,
                        isRisk: criteria.any((c) => c.contains('lucosa')),
                      ),
                      _MeasurementRow(
                        label: 'Triglicéridos',
                        value: '${_fmt(m['triglycerides_mgdL'])} mg/dL',
                        icon: Icons.science,
                        isRisk:
                            criteria.any((c) => c.contains('riglicéridos')),
                      ),
                      _MeasurementRow(
                        label: 'Colesterol HDL',
                        value: '${_fmt(m['hdlCholesterol_mgdL'])} mg/dL',
                        icon: Icons.shield,
                        isRisk: criteria.any((c) => c.contains('HDL')),
                        isLast: true,
                      ),
                    ],
                  ),
                ),
              ],

              // Recomendaciones
              const SizedBox(height: 24),
              _SectionCard(
                icon: Icons.lightbulb_rounded,
                iconColor: const Color(0xFF8B5CF6),
                title: 'Recomendaciones',
                child: Column(
                  children: _getRecommendations(riskLevel, criteria)
                      .map((rec) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(top: 2),
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF8B5CF6)
                                        .withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(rec.icon,
                                      size: 14,
                                      color: const Color(0xFF8B5CF6)),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    rec.text,
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),

              // Referencia IDF
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: Colors.blue.withValues(alpha: 0.1)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 20, color: Colors.blue[400]),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Evaluación basada en criterios IDF 2005 para '
                        'síndrome metabólico. Esta herramienta es orientativa '
                        'y no sustituye la consulta médica.',
                        style: TextStyle(
                          color: Colors.blue[700],
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  String _fmt(dynamic value) {
    if (value == null) return '—';
    if (value is double) {
      return value == value.roundToDouble()
          ? value.toInt().toString()
          : value.toStringAsFixed(1);
    }
    return value.toString();
  }

  List<_Recommendation> _getRecommendations(
      String riskLevel, List<String> criteria) {
    final recs = <_Recommendation>[];

    if (criteria.any((c) => c.contains('cintura'))) {
      recs.add(const _Recommendation(
        icon: Icons.directions_walk,
        text:
            'Incorpore al menos 30 minutos de caminata diaria para reducir la circunferencia abdominal.',
      ));
    }

    if (criteria.any((c) => c.contains('arterial'))) {
      recs.add(const _Recommendation(
        icon: Icons.restaurant,
        text:
            'Reduzca el consumo de sal y alimentos procesados. Monitoree su presión regularmente.',
      ));
    }

    if (criteria.any((c) => c.contains('lucosa'))) {
      recs.add(const _Recommendation(
        icon: Icons.no_food,
        text:
            'Limite el consumo de azúcares refinados y carbohidratos simples. Consulte sobre pruebas de hemoglobina glicosilada.',
      ));
    }

    if (criteria.any((c) => c.contains('riglicéridos'))) {
      recs.add(const _Recommendation(
        icon: Icons.set_meal,
        text:
            'Aumente el consumo de omega-3 (pescado, nueces). Evite frituras y grasas saturadas.',
      ));
    }

    if (criteria.any((c) => c.contains('HDL'))) {
      recs.add(const _Recommendation(
        icon: Icons.fitness_center,
        text:
            'El ejercicio aeróbico regular ayuda a elevar el colesterol HDL. Considere al menos 150 min/semana.',
      ));
    }

    if (recs.isEmpty) {
      recs.add(const _Recommendation(
        icon: Icons.favorite,
        text:
            'Mantenga una alimentación balanceada rica en frutas, vegetales y proteínas magras.',
      ));
      recs.add(const _Recommendation(
        icon: Icons.directions_run,
        text:
            'Continue realizando actividad física regular, al menos 150 minutos por semana.',
      ));
      recs.add(const _Recommendation(
        icon: Icons.calendar_month,
        text:
            'Realice esta evaluación cada 6 meses para monitorear su salud metabólica.',
      ));
    }

    // Siempre agregar consulta médica si hay riesgo
    if (riskLevel == 'high' || riskLevel == 'moderate') {
      recs.add(const _Recommendation(
        icon: Icons.local_hospital,
        text:
            'Consulte a su médico para una evaluación completa y plan de tratamiento personalizado.',
      ));
    }

    return recs;
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }
}

class _Recommendation {
  final IconData icon;
  final String text;
  const _Recommendation({required this.icon, required this.text});
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _MeasurementRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isRisk;
  final bool isLast;

  const _MeasurementRow({
    required this.label,
    required this.value,
    required this.icon,
    this.isRisk = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(color: Colors.grey[100]!, width: 1),
              ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isRisk
                  ? Colors.red.withValues(alpha: 0.1)
                  : Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 18,
              color: isRisk ? const Color(0xFFEF4444) : const Color(0xFF22C55E),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 14,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: isRisk ? const Color(0xFFEF4444) : const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            isRisk ? Icons.arrow_upward_rounded : Icons.check_rounded,
            size: 16,
            color: isRisk ? const Color(0xFFEF4444) : const Color(0xFF22C55E),
          ),
        ],
      ),
    );
  }
}
