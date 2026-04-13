import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _uploading = false;

  Future<void> _uploadFromSource(ImageSource source) async {
    final auth = context.read<AuthProvider>();
    final profileId = auth.profileId;
    if (profileId.isEmpty) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() => _uploading = true);

    try {
      final bytes = await picked.readAsBytes();
      final res = await ApiService.uploadPhoto(
        profileId,
        picked.path,
        bytes,
        picked.name,
      );

      if (res['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto actualizada exitosamente'),
            backgroundColor: Color(0xFF22C55E),
            behavior: SnackBarBehavior.floating,
          ),
        );
        await auth.tryAutoLogin();
      }
    } catch (_) {
      // ignore
    } finally {
      setState(() => _uploading = false);
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Elegir de galería'),
              onTap: () {
                Navigator.pop(ctx);
                _uploadFromSource(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tomar foto'),
              onTap: () {
                Navigator.pop(ctx);
                _uploadFromSource(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = auth.profile;
    final user = auth.user;

    final firstName = profile?['firstName'] ?? '—';
    final lastName = profile?['lastName'] ?? '';
    final email = user?['email'] ?? '—';
    final phone = user?['phone'] ?? '—';
    final sex = profile?['sex'] == 'male' ? 'Masculino' : 'Femenino';
    final photoUrl = profile?['profilePhoto'];
    final hasDiabetes = profile?['medicalHistory']?['hasDiabetes'] == true;
    final hasHypertension =
        profile?['medicalHistory']?['hasHypertension'] == true;
    final weightKg = profile?['weight_kg'];
    final heightCm = profile?['height_cm'];
    final bmi = profile?['bmi_kgm2'];
    final waist = profile?['waistCircumference_cm'];
    final activity = profile?['physicalActivity'];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Mi Perfil',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFF64748B)),
            onPressed: () => auth.logout(),
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Foto
            GestureDetector(
              onTap: _showPhotoOptions,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: const Color(0xFF2563EB),
                    backgroundImage: photoUrl != null
                        ? NetworkImage(
                            '${ApiService.baseUrl.replaceAll('/api', '')}$photoUrl')
                        : null,
                    child: photoUrl == null
                        ? Text(
                            '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}',
                            style: const TextStyle(
                              fontSize: 28,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: _uploading
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.camera_alt,
                              size: 16, color: Color(0xFF2563EB)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '$firstName $lastName',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            Text(email, style: TextStyle(color: Colors.grey[500])),
            const SizedBox(height: 20),

            // Botón editar
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  side: const BorderSide(color: Color(0xFF2563EB)),
                  foregroundColor: const Color(0xFF2563EB),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const EditProfileScreen()),
                  );
                },
                icon: const Icon(Icons.edit_rounded, size: 18),
                label: const Text('Editar Perfil',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 24),

            // Info personal
            _InfoSection(
              icon: Icons.person_outline,
              title: 'Información Personal',
              color: const Color(0xFF2563EB),
              items: [
                _InfoRow(
                    icon: Icons.badge, label: 'Nombre', value: '$firstName $lastName'),
                _InfoRow(icon: Icons.email, label: 'Correo', value: email),
                _InfoRow(icon: Icons.phone, label: 'Teléfono', value: phone),
                _InfoRow(icon: Icons.wc, label: 'Sexo', value: sex),
              ],
            ),
            const SizedBox(height: 16),

            // Datos clínicos
            _InfoSection(
              icon: Icons.medical_information_outlined,
              title: 'Datos Clínicos',
              color: const Color(0xFF8B5CF6),
              items: [
                _InfoRow(
                  icon: Icons.bloodtype,
                  label: 'Diabetes',
                  value: hasDiabetes ? 'Sí' : 'No',
                  valueColor: hasDiabetes
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF22C55E),
                ),
                _InfoRow(
                  icon: Icons.favorite,
                  label: 'Hipertensión',
                  value: hasHypertension ? 'Sí' : 'No',
                  valueColor: hasHypertension
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF22C55E),
                ),
                if (weightKg != null)
                  _InfoRow(
                    icon: Icons.monitor_weight,
                    label: 'Peso',
                    value: '$weightKg kg',
                  ),
                if (heightCm != null)
                  _InfoRow(
                    icon: Icons.height,
                    label: 'Altura',
                    value: '$heightCm cm',
                  ),
                if (bmi != null)
                  _InfoRow(
                    icon: Icons.calculate,
                    label: 'IMC',
                    value: '$bmi kg/m²',
                    valueColor: (bmi is num && bmi >= 25)
                        ? const Color(0xFFEF4444)
                        : const Color(0xFF22C55E),
                  ),
                if (waist != null)
                  _InfoRow(
                    icon: Icons.straighten,
                    label: 'Cintura',
                    value: '$waist cm',
                  ),
                _InfoRow(
                  icon: Icons.directions_run,
                  label: 'Actividad física',
                  value: activity == true ? 'Sí (≥150 min/sem)' : 'No',
                  valueColor: activity == true
                      ? const Color(0xFF22C55E)
                      : Colors.grey[600],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final List<_InfoRow> items;

  const _InfoSection({
    required this.icon,
    required this.title,
    required this.color,
    required this.items,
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
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 10),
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
          ...items,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[500]),
          const SizedBox(width: 10),
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: valueColor ?? const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }
}
