import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tarjeta reutilizable de pregunta Sí/No con estilo RISSALUD.
///
/// Uso:
/// ```dart
/// BoolQuestionCard(
///   question: '¿Tienes antecedentes de Diabetes?',
///   category: 'Historia médica',
///   riskHint: 'Selecciona una opción',
///   icon: Icons.medical_information,
///   color: Color(0xFF6366F1),
///   value: _diabetes,
///   onChanged: (val) => setState(() => _diabetes = val),
/// )
/// ```
class BoolQuestionCard extends StatelessWidget {
  final String question;
  final String category;
  final String riskHint;
  final IconData icon;
  final Color color;
  final bool? value;
  final ValueChanged<bool> onChanged;
  final String yesLabel;
  final String noLabel;
  final bool autoAdvance;

  const BoolQuestionCard({
    super.key,
    required this.question,
    required this.category,
    required this.riskHint,
    required this.icon,
    required this.color,
    required this.value,
    required this.onChanged,
    this.yesLabel = 'Sí',
    this.noLabel = 'No',
    this.autoAdvance = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 48, color: color),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(category,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w600, fontSize: 13)),
        ),
        const SizedBox(height: 24),
        Text(question,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
                height: 1.3)),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: _BoolCard(
                label: yesLabel,
                icon: Icons.check_circle_outline,
                selected: value == true,
                color: const Color(0xFF22C55E),
                onTap: () {
                  onChanged(true);
                  HapticFeedback.lightImpact();
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _BoolCard(
                label: noLabel,
                icon: Icons.cancel_outlined,
                selected: value == false,
                color: const Color(0xFFEF4444),
                onTap: () {
                  onChanged(false);
                  HapticFeedback.lightImpact();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.amber.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.amber.withValues(alpha: 0.2)),
          ),
          child: Row(children: [
            Icon(Icons.info_outline, color: Colors.amber[700], size: 20),
            const SizedBox(width: 10),
            Expanded(
                child: Text(riskHint,
                    style:
                        TextStyle(color: Colors.amber[800], fontSize: 13))),
          ]),
        ),
      ],
    );
  }
}

class _BoolCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _BoolCard({
    required this.label,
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
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : Colors.grey[200]!,
            width: selected ? 2.5 : 1.5,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                      color: color.withValues(alpha: 0.15),
                      blurRadius: 16,
                      offset: const Offset(0, 6))
                ]
              : [],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: selected ? 1.1 : 1.0,
              duration: const Duration(milliseconds: 250),
              child: Icon(selected ? Icons.check_circle : icon,
                  size: 36, color: selected ? color : Colors.grey[400]),
            ),
            const SizedBox(height: 10),
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    color: selected ? color : Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}
