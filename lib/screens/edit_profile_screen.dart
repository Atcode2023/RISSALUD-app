import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameCtrl;
  late TextEditingController _lastNameCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _heightCtrl;
  late TextEditingController _waistCtrl;
  String? _sex;
  DateTime? _birthDate;
  bool _hasDiabetes = false;
  bool _hasHypertension = false;
  bool _physicalActivity = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    final p = auth.profile;

    _firstNameCtrl = TextEditingController(text: p?['firstName'] ?? '');
    _lastNameCtrl = TextEditingController(text: p?['lastName'] ?? '');
    _weightCtrl = TextEditingController(
        text: p?['weight_kg']?.toString() ?? '');
    _heightCtrl = TextEditingController(
        text: p?['height_cm']?.toString() ?? '');
    _waistCtrl = TextEditingController(
        text: p?['waistCircumference_cm']?.toString() ?? '');
    _sex = p?['sex'];
    _hasDiabetes = p?['medicalHistory']?['hasDiabetes'] == true;
    _hasHypertension = p?['medicalHistory']?['hasHypertension'] == true;
    _physicalActivity = p?['physicalActivity'] == true;

    if (p?['birthDate'] != null) {
      _birthDate = DateTime.tryParse(p!['birthDate']);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(1990),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final auth = context.read<AuthProvider>();
    final profileId = auth.profileId;

    final weightKg = double.tryParse(_weightCtrl.text);
    final heightCm = double.tryParse(_heightCtrl.text);
    final heightM = (heightCm ?? 0) / 100;
    final computedBmi = (weightKg ?? 0) > 0 && heightM > 0
        ? double.parse((weightKg! / (heightM * heightM)).toStringAsFixed(1))
        : null;

    final data = {
      'firstName': _firstNameCtrl.text.trim(),
      'lastName': _lastNameCtrl.text.trim(),
      'sex': _sex,
      if (_birthDate != null) 'birthDate': _birthDate!.toIso8601String(),
      if (_birthDate != null)
        'age': DateTime.now().difference(_birthDate!).inDays ~/ 365,
      'weight_kg': weightKg,
      'height_cm': heightCm,
      'bmi_kgm2': computedBmi,
      'waistCircumference_cm': double.tryParse(_waistCtrl.text),
      'physicalActivity': _physicalActivity,
      'medicalHistory': {
        'hasDiabetes': _hasDiabetes,
        'hasHypertension': _hasHypertension,
      },
    };

    try {
      final res = await ApiService.updateProfile(profileId, data);

      if (res['success'] == true && mounted) {
        await auth.tryAutoLogin();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text('Perfil actualizado exitosamente'),
                ],
              ),
              backgroundColor: Color(0xFF22C55E),
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pop(context);
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? 'Error al guardar'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error de conexión'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Editar Perfil',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF64748B)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white),
                    )
                  : const Text('Guardar Cambios',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Datos personales
              _SectionTitle(
                icon: Icons.person_outline,
                title: 'Datos Personales',
                color: const Color(0xFF2563EB),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _StyledField(
                      controller: _firstNameCtrl,
                      label: 'Nombre',
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Obligatorio' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StyledField(
                      controller: _lastNameCtrl,
                      label: 'Apellido',
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Obligatorio' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Sexo
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: DropdownButtonFormField<String>(
                  value: _sex,
                  decoration: const InputDecoration(
                    labelText: 'Sexo',
                    border: InputBorder.none,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'male', child: Text('Masculino')),
                    DropdownMenuItem(
                        value: 'female', child: Text('Femenino')),
                  ],
                  onChanged: (v) => setState(() => _sex = v),
                ),
              ),
              const SizedBox(height: 14),
              // Fecha de nacimiento
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today,
                          size: 20, color: Colors.grey[500]),
                      const SizedBox(width: 12),
                      Text(
                        _birthDate != null
                            ? '${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}'
                            : 'Fecha de nacimiento',
                        style: TextStyle(
                          color: _birthDate != null
                              ? const Color(0xFF1E293B)
                              : Colors.grey[500],
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Datos clínicos
              _SectionTitle(
                icon: Icons.medical_information_outlined,
                title: 'Datos Clínicos',
                color: const Color(0xFF8B5CF6),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _StyledField(
                      controller: _weightCtrl,
                      label: 'Peso (kg)',
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StyledField(
                      controller: _heightCtrl,
                      label: 'Altura (cm)',
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _BmiDisplay(weightCtrl: _weightCtrl, heightCtrl: _heightCtrl),
              const SizedBox(height: 14),
              _StyledField(
                controller: _waistCtrl,
                label: 'Cintura (cm)',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 14),
              _ToggleCard(
                icon: Icons.bloodtype,
                label: '¿Antecedentes de diabetes?',
                value: _hasDiabetes,
                onChanged: (v) => setState(() => _hasDiabetes = v),
              ),
              const SizedBox(height: 10),
              _ToggleCard(
                icon: Icons.monitor_heart,
                label: '¿Antecedentes de hipertensión?',
                value: _hasHypertension,
                onChanged: (v) => setState(() => _hasHypertension = v),
              ),
              const SizedBox(height: 10),
              _ToggleCard(
                icon: Icons.directions_run,
                label: '¿Actividad física ≥150 min/semana?',
                value: _physicalActivity,
                onChanged: (v) => setState(() => _physicalActivity = v),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _waistCtrl.dispose();
    super.dispose();
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _SectionTitle(
      {required this.icon, required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }
}

class _StyledField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _StyledField({
    required this.controller,
    required this.label,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
        ),
      ),
    );
  }
}

class _BmiDisplay extends StatefulWidget {
  final TextEditingController weightCtrl;
  final TextEditingController heightCtrl;

  const _BmiDisplay({required this.weightCtrl, required this.heightCtrl});

  @override
  State<_BmiDisplay> createState() => _BmiDisplayState();
}

class _BmiDisplayState extends State<_BmiDisplay> {
  @override
  void initState() {
    super.initState();
    widget.weightCtrl.addListener(_update);
    widget.heightCtrl.addListener(_update);
  }

  void _update() => setState(() {});

  String _calcBmi() {
    final w = double.tryParse(widget.weightCtrl.text);
    final h = double.tryParse(widget.heightCtrl.text);
    if (w == null || h == null || w <= 0 || h <= 0) return '—';
    final hm = h / 100;
    return (w / (hm * hm)).toStringAsFixed(1);
  }

  @override
  void dispose() {
    widget.weightCtrl.removeListener(_update);
    widget.heightCtrl.removeListener(_update);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bmi = _calcBmi();
    final bmiVal = double.tryParse(bmi);
    final isRisk = bmiVal != null && bmiVal >= 25;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isRisk
            ? const Color(0xFFFEF2F2)
            : const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isRisk
              ? const Color(0xFFFCA5A5)
              : const Color(0xFFBBF7D0),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.calculate,
              size: 20,
              color: isRisk ? const Color(0xFFEF4444) : const Color(0xFF22C55E)),
          const SizedBox(width: 10),
          Text('IMC: ',
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                  fontSize: 14)),
          Text('$bmi kg/m²',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isRisk ? const Color(0xFFEF4444) : const Color(0xFF22C55E))),
          if (bmiVal != null) ...[
            const Spacer(),
            Text(
              bmiVal < 18.5
                  ? 'Bajo peso'
                  : bmiVal < 25
                      ? 'Normal'
                      : bmiVal < 30
                          ? 'Sobrepeso'
                          : 'Obesidad',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isRisk ? const Color(0xFFEF4444) : const Color(0xFF22C55E)),
            ),
          ],
        ],
      ),
    );
  }
}

class _ToggleCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: value
              ? const Color(0xFF2563EB).withValues(alpha: 0.3)
              : Colors.grey[200]!,
        ),
      ),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14),
        secondary: Icon(icon, color: Colors.grey[600], size: 22),
        title: Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF2563EB),
      ),
    );
  }
}
