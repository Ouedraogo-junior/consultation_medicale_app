import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../../../models/consultation.dart';

class VitalSignsSection extends StatelessWidget {
  final Consultation? derniereConsultation;
  final String derniereMAJ;

  const VitalSignsSection({
    super.key,
    required this.derniereConsultation,
    required this.derniereMAJ,
  });

  double? _vital(String cle) =>
      derniereConsultation?.signesVitaux[cle];

  @override
  Widget build(BuildContext context) {
    final frequence  = _vital('frequence');
    final tensionSys = _vital('tension_sys');
    final tensionDia = _vital('tension_dia');
    final glycemie   = _vital('glycemie');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04),
              blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('SIGNES VITAUX',
                  style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.primary, letterSpacing: 1.2)),
              Text('Dernière mise à jour : $derniereMAJ',
                  style: AppTextStyles.labelSm.copyWith(letterSpacing: 0)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Fréquence cardiaque
              Expanded(
                child: _VitalCard(
                  icon: Icons.favorite,
                  iconColor: AppColors.error,
                  label: 'Fréquence Card.',
                  value: frequence != null
                      ? '${frequence.toInt()}'
                      : '--',
                  unit: 'bpm',
                  showSparkline: false,
                ),
              ),
              const SizedBox(width: 12),
              // Tension artérielle
              Expanded(
                child: _VitalCard(
                  icon: Icons.monitor_heart_outlined,
                  iconColor: AppColors.primary,
                  label: 'Tension Art.',
                  value: (tensionSys != null && tensionDia != null)
                      ? '${tensionSys.toInt()}/${tensionDia.toInt()}'
                      : '--/--',
                  unit: 'mmHg',
                  showSparkline: true,
                ),
              ),
            ],
          ),
          if (glycemie != null) ...[
            const SizedBox(height: 12),
            _VitalCard(
              icon: Icons.water_drop_outlined,
              iconColor: AppColors.secondary,
              label: 'Glycémie',
              value: glycemie.toStringAsFixed(1),
              unit: 'g/L',
              showSparkline: false,
            ),
          ],
        ],
      ),
    );
  }
}

// ── Card individuelle signe vital ────────────────────────────
class _VitalCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String unit;
  final bool showSparkline;

  const _VitalCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.unit,
    required this.showSparkline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 6),
              Text(label,
                  style: AppTextStyles.labelSm.copyWith(letterSpacing: 0.3)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value,
                  style: AppTextStyles.headlineMd.copyWith(height: 1)),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(unit, style: AppTextStyles.labelSm),
              ),
            ],
          ),
          if (showSparkline) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 32,
              child: CustomPaint(painter: _SparklinePainter()),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Sparkline ────────────────────────────────────────────────
class _SparklinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryContainer
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    // Points simulés (représentation tension)
    final points = [0.75, 0.25, 0.6, 0.4, 0.75, 0.5, 0.6];
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final x = size.width * i / (points.length - 1);
      final y = size.height * points[i];
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        final prevX = size.width * (i - 1) / (points.length - 1);
        final prevY = size.height * points[i - 1];
        final cpX = (prevX + x) / 2;
        path.cubicTo(cpX, prevY, cpX, y, x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}