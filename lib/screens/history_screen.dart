import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'results_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<dynamic> _readings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('es');
    _fetchReadings();
  }

  Future<void> _fetchReadings() async {
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final profileId = auth.profileId;

    if (profileId.isEmpty) {
      setState(() => _loading = false);
      return;
    }

    try {
      final res = await ApiService.getReadings(profileId);
      if (res['success'] == true) {
        setState(() {
          _readings = res['data']['readings'] ?? [];
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Color _riskColor(String level) {
    switch (level) {
      case 'high':
        return const Color(0xFFEF4444);
      case 'moderate':
        return const Color(0xFFF97316);
      default:
        return const Color(0xFF22C55E);
    }
  }

  String _riskLabel(String level) {
    switch (level) {
      case 'high':
        return 'Alto';
      case 'moderate':
        return 'Moderado';
      default:
        return 'Bajo';
    }
  }

  String _formatDate(String? timestamp) {
    if (timestamp == null) return '—';
    final date = DateTime.tryParse(timestamp);
    if (date == null) return '—';
    return DateFormat('dd MMM yyyy, HH:mm', 'es').format(date.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Historial',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _readings.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child:
                            Icon(Icons.history, size: 48, color: Colors.grey[400]),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'No hay evaluaciones registradas',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Realiza tu primera evaluación metabólica',
                        style: TextStyle(color: Colors.grey[400], fontSize: 14),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchReadings,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _readings.length,
                    itemBuilder: (ctx, i) {
                      final r = _readings[i];
                      final riskScore = r['riskScore'] ?? {};
                      final riskLevel = riskScore['riskLevel'] ?? 'low';
                      final detected =
                          riskScore['metabolicSyndromeDetected'] == true;
                      final criteria = List<String>.from(
                          riskScore['criteriaTriggered'] ?? []);
                      final color = _riskColor(riskLevel);
                      final dateStr = _formatDate(r['timestamp']);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ResultsScreen(
                                    riskScore: riskScore,
                                    measurements: Map<String, dynamic>.from(
                                        r['measurements'] ?? {}),
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      detected
                                          ? Icons.warning_rounded
                                          : Icons.check_circle_rounded,
                                      color: color,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Riesgo ${_riskLabel(riskLevel)}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: color,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          dateStr,
                                          style: TextStyle(
                                            color: Colors.grey[500],
                                            fontSize: 12,
                                          ),
                                        ),
                                        if (criteria.isNotEmpty) ...[
                                          const SizedBox(height: 6),
                                          Text(
                                            '${criteria.length} criterio${criteria.length > 1 ? 's' : ''} alterado${criteria.length > 1 ? 's' : ''}',
                                            style: TextStyle(
                                              color: Colors.orange[700],
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.chevron_right,
                                      color: Colors.grey[400]),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
