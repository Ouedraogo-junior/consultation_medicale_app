import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/app_theme.dart';

class InfosPersonnellesSection extends StatelessWidget {
  final TextEditingController nomController;
  final TextEditingController prenomController;
  final TextEditingController telephoneController;
  final DateTime? dateNaissance;
  final String sexe;
  final ValueChanged<DateTime?> onDateChanged;
  final ValueChanged<String> onSexeChanged;

  const InfosPersonnellesSection({
    super.key,
    required this.nomController,
    required this.prenomController,
    required this.telephoneController,
    required this.dateNaissance,
    required this.sexe,
    required this.onDateChanged,
    required this.onSexeChanged,
  });

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: dateNaissance ?? DateTime(now.year - 30),
      firstDate: DateTime(now.year - 120),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) onDateChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(label: 'Informations Personnelles'),
        const SizedBox(height: 12),

        // Nom
        _FieldLabel(label: 'Nom'),
        const SizedBox(height: 6),
        TextFormField(
          controller: nomController,
          style: AppTextStyles.bodyLg,
          textCapitalization: TextCapitalization.words,
          decoration: AppStyles.inputDecoration('Ex: Kaboré'),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Nom requis';
            if (!RegExp(r"^[a-zA-ZÀ-ÿ\s\-']+$").hasMatch(v.trim())) {
              return 'Lettres uniquement';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Prénom
        _FieldLabel(label: 'Prénom'),
        const SizedBox(height: 6),
        TextFormField(
          controller: prenomController,
          style: AppTextStyles.bodyLg,
          textCapitalization: TextCapitalization.words,
          decoration: AppStyles.inputDecoration('Ex: Aminata'),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Prénom requis';
            if (!RegExp(r"^[a-zA-ZÀ-ÿ\s\-']+$").hasMatch(v.trim())) {
              return 'Lettres uniquement';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Date de naissance
        _FieldLabel(label: 'Date de naissance'),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () => _pickDate(context),
          child: AbsorbPointer(
            child: TextFormField(
              style: AppTextStyles.bodyLg,
              decoration: AppStyles.inputDecoration(
                dateNaissance == null
                    ? 'JJ / MM / AAAA'
                    : DateFormat('dd / MM / yyyy').format(dateNaissance!),
              ).copyWith(
                suffixIcon: const Icon(
                  Icons.calendar_today_outlined,
                  color: AppColors.onSurfaceVariant,
                  size: 20,
                ),
              ),
              validator: (_) {
                if (dateNaissance == null) return 'Date de naissance requise';
                final age = DateTime.now().year - dateNaissance!.year;
                if (age < 0 || age > 120) return 'Âge invalide';
                return null;
              },
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Sexe
        _FieldLabel(label: 'Sexe'),
        const SizedBox(height: 6),
        _SegmentedSexe(value: sexe, onChanged: onSexeChanged),
        const SizedBox(height: 16),

        // Téléphone
        _FieldLabel(label: 'Téléphone'),
        const SizedBox(height: 6),
        TextFormField(
          controller: telephoneController,
          style: AppTextStyles.bodyLg,
          keyboardType: TextInputType.phone,
          decoration: AppStyles.inputDecoration('+226 00 00 00 00').copyWith(
            suffixIcon: const Icon(
              Icons.phone_outlined,
              color: AppColors.onSurfaceVariant,
              size: 20,
            ),
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Téléphone requis';
            if (!RegExp(r'^\+?[\d\s\-]{8,}$').hasMatch(v.trim())) {
              return 'Format invalide';
            }
            return null;
          },
        ),
      ],
    );
  }
}

// ── Segmented control Sexe ───────────────────────────────────
class _SegmentedSexe extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _SegmentedSexe({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _SegItem(label: 'Masculin', code: 'M', selected: value == 'M', onTap: () => onChanged('M')),
          const SizedBox(width: 4),
          _SegItem(label: 'Féminin',  code: 'F', selected: value == 'F', onTap: () => onChanged('F')),
        ],
      ),
    );
  }
}

class _SegItem extends StatelessWidget {
  final String label;
  final String code;
  final bool selected;
  final VoidCallback onTap;

  const _SegItem({
    required this.label,
    required this.code,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTextStyles.labelLg.copyWith(
              color: selected ? Colors.white : AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Helpers internes ─────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: AppTextStyles.labelLg.copyWith(
        color: AppColors.primary,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant),
      ),
    );
  }
}