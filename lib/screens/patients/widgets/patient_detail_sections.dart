import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../../../models/patient.dart';
import '../../../models/consultation.dart';

// ================================================================
// ACCORDION SECTION — Widget réutilisable
// ================================================================
class AccordionSection extends StatefulWidget {
  final IconData icon;
  final String titre;
  final Widget child;
  final bool initiallyOpen;

  const AccordionSection({
    super.key,
    required this.icon,
    required this.titre,
    required this.child,
    this.initiallyOpen = false,
  });

  @override
  State<AccordionSection> createState() => _AccordionSectionState();
}

class _AccordionSectionState extends State<AccordionSection>
    with SingleTickerProviderStateMixin {
  late bool _isOpen;
  late AnimationController _controller;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _isOpen = widget.initiallyOpen;
    _controller = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
      value: widget.initiallyOpen ? 1.0 : 0.0,
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _isOpen = !_isOpen);
    _isOpen ? _controller.forward() : _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // En-tête cliquable
          InkWell(
            onTap: _toggle,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(widget.icon, color: AppColors.primary, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(widget.titre, style: AppTextStyles.titleMd),
                  ),
                  AnimatedRotation(
                    turns: _isOpen ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 250),
                    child: const Icon(Icons.expand_more,
                        color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          // Contenu animé
          SizeTransition(
            sizeFactor: _expandAnimation,
            child: Column(
              children: [
                const Divider(
                    height: 1, color: AppColors.outlineVariant, indent: 16, endIndent: 16),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: widget.child,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// SECTION IDENTITÉ
// ================================================================
class IdentiteSection extends StatelessWidget {
  final Patient patient;

  const IdentiteSection({super.key, required this.patient});

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _InfoGrid(items: [
          _InfoItem('Nom complet',       patient.nomComplet),
          _InfoItem('Date de naissance', _formatDate(patient.dateNaissance)),
          _InfoItem('Sexe',              patient.sexe == 'M' ? 'Masculin' : 'Féminin'),
          _InfoItem('Âge',               '${patient.age} ans'),
        ]),
        if (patient.allergies != null && patient.allergies!.isNotEmpty) ...[
          const SizedBox(height: 12),
          _InfoRow(label: 'Allergies', value: patient.allergies!,
              valueColor: AppColors.error),
        ],
      ],
    );
  }
}

// ================================================================
// SECTION CONTACT
// ================================================================
class ContactSection extends StatelessWidget {
  final Patient patient;

  const ContactSection({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Téléphone',
                    style: AppTextStyles.labelSm.copyWith(letterSpacing: 0.3)),
                const SizedBox(height: 2),
                Text(patient.telephone, style: AppTextStyles.bodyMd.copyWith(
                    fontWeight: FontWeight.w500)),
              ],
            ),
            Row(
              children: [
                _ContactIconBtn(icon: Icons.chat_outlined),
                const SizedBox(width: 8),
                _ContactIconBtn(icon: Icons.call_outlined),
              ],
            ),
          ],
        ),
        if (patient.adresse != null && patient.adresse!.isNotEmpty) ...[
          const SizedBox(height: 12),
          _InfoRow(label: 'Adresse', value: patient.adresse!),
        ],
        if (patient.contactUrgence != null && patient.contactUrgence!.isNotEmpty) ...[
          const SizedBox(height: 12),
          _InfoRow(label: 'Contact urgence', value: patient.contactUrgence!),
        ],
      ],
    );
  }
}

class _ContactIconBtn extends StatelessWidget {
  final IconData icon;
  const _ContactIconBtn({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36, height: 36,
      decoration: BoxDecoration(
        color: const Color(0xFFDCE1FF), // primary-fixed
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: AppColors.primary, size: 18),
    );
  }
}

// ================================================================
// SECTION ANTÉCÉDENTS — Chips pathologies
// ================================================================
class AntecedentsSection extends StatelessWidget {
  final Patient patient;

  const AntecedentsSection({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    final maladies = patient.maladiesChroniques;
    final traitements = patient.traitements;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (maladies.isNotEmpty) ...[
          Text('Pathologies connues',
              style: AppTextStyles.labelSm.copyWith(letterSpacing: 0.3)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: maladies.map((m) => _Chip(label: m)).toList(),
          ),
        ],
        if (traitements != null && traitements.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Traitements en cours',
              style: AppTextStyles.labelSm.copyWith(letterSpacing: 0.3)),
          const SizedBox(height: 4),
          Text(traitements,
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant)),
        ],
        if (maladies.isEmpty && (traitements == null || traitements.isEmpty))
          Text('Aucun antécédent renseigné.',
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant)),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: AppTextStyles.labelSm.copyWith(
              color: const Color(0xFF241A00), letterSpacing: 0.3)),
    );
  }
}

// ================================================================
// SECTION CONSULTATIONS — Timeline
// ================================================================
class ConsultationsTimeline extends StatelessWidget {
  final List<Consultation> consultations;

  const ConsultationsTimeline({super.key, required this.consultations});

  String _formatDate(DateTime d) {
    const mois = ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun',
                   'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];
    return '${d.day} ${mois[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    if (consultations.isEmpty) {
      return Text('Aucune consultation enregistrée.',
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant));
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ligne verticale + points
          Column(
            children: consultations.asMap().entries.map((e) {
              final isFirst = e.key == 0;
              return Column(
                children: [
                  Container(
                    width: 12, height: 12,
                    decoration: BoxDecoration(
                      color: isFirst ? AppColors.primary : AppColors.outlineVariant,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                  if (e.key < consultations.length - 1)
                    Container(width: 2, height: 64, color: const Color(0xFFDCE1FF)),
                ],
              );
            }).toList(),
          ),
          const SizedBox(width: 16),
          // Contenu
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: consultations.map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_formatDate(c.dateHeure),
                        style: AppTextStyles.labelSm.copyWith(letterSpacing: 0.2)),
                    const SizedBox(height: 2),
                    Text(c.motif,
                        style: AppTextStyles.bodyLg.copyWith(fontWeight: FontWeight.w600)),
                    Text(c.notes,
                        style: AppTextStyles.bodyMd.copyWith(
                            color: AppColors.onSurfaceVariant)),
                  ],
                ),
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// SECTION RENDEZ-VOUS
// ================================================================
class RendezVousSection extends StatelessWidget {
  final Patient patient;

  const RendezVousSection({super.key, required this.patient});

  static const _mois = ['JAN','FÉV','MAR','AVR','MAI','JUN',
                         'JUL','AOÛ','SEP','OCT','NOV','DÉC'];

  @override
  Widget build(BuildContext context) {
    // TODO: brancher sur un vrai service RDV
    final now = DateTime.now().add(const Duration(days: 5));

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04),
              blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          // Mini calendrier
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFDCE1FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_mois[now.month - 1],
                    style: const TextStyle(fontFamily: 'Inter', fontSize: 11,
                        fontWeight: FontWeight.w700, color: AppColors.primary)),
                Text('${now.day}',
                    style: const TextStyle(fontFamily: 'Inter', fontSize: 18,
                        fontWeight: FontWeight.w800, color: AppColors.primary)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Suivi de contrôle',
                    style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w600)),
                Text('09:30 • Dr. Traoré',
                    style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant, letterSpacing: 0.2)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.outline),
        ],
      ),
    );
  }
}

// ================================================================
// HELPERS INTERNES
// ================================================================
class _InfoGrid extends StatelessWidget {
  final List<_InfoItem> items;
  const _InfoGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 3,
      mainAxisSpacing: 12,
      crossAxisSpacing: 8,
      children: items.map((item) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.label,
              style: AppTextStyles.labelSm.copyWith(letterSpacing: 0.3)),
          const SizedBox(height: 2),
          Text(item.value,
              style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w500)),
        ],
      )).toList(),
    );
  }
}

class _InfoItem {
  final String label;
  final String value;
  const _InfoItem(this.label, this.value);
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _InfoRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelSm.copyWith(letterSpacing: 0.3)),
        const SizedBox(height: 2),
        Text(value, style: AppTextStyles.bodyMd.copyWith(
            fontWeight: FontWeight.w500,
            color: valueColor ?? AppColors.onSurface)),
      ],
    );
  }
}