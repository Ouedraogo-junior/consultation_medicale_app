import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';

// Maladies prédéfinies
const _maladiesPredefinies = [
  'Diabète',
  'Hypertension',
  'Asthme',
  'Insuffisance rénale',
  'VIH/SIDA',
];

class AntecedentsSection extends StatefulWidget {
  final TextEditingController allergiesController;
  final List<String> maladiesSelectionnees;
  final ValueChanged<List<String>> onMaladiesChanged;

  const AntecedentsSection({
    super.key,
    required this.allergiesController,
    required this.maladiesSelectionnees,
    required this.onMaladiesChanged,
  });

  @override
  State<AntecedentsSection> createState() => _AntecedentsSectionState();
}

class _AntecedentsSectionState extends State<AntecedentsSection> {
  final _autreController = TextEditingController();
  // Maladies personnalisées ajoutées par le médecin
  final List<String> _maladiesPersonnalisees = [];

  @override
  void dispose() {
    _autreController.dispose();
    super.dispose();
  }

  void _toggleMaladie(String maladie) {
    final liste = List<String>.from(widget.maladiesSelectionnees);
    if (liste.contains(maladie)) {
      liste.remove(maladie);
    } else {
      liste.add(maladie);
    }
    widget.onMaladiesChanged(liste);
  }

  void _ajouterMaladiePerso() {
    final valeur = _autreController.text.trim();
    if (valeur.isEmpty) return;
    if (_maladiesPersonnalisees.contains(valeur) ||
        _maladiesPredefinies.contains(valeur)) return;

    setState(() => _maladiesPersonnalisees.add(valeur));
    _autreController.clear();

    // Auto-cocher la maladie ajoutée
    final liste = List<String>.from(widget.maladiesSelectionnees)..add(valeur);
    widget.onMaladiesChanged(liste);
  }

  @override
  Widget build(BuildContext context) {
    final toutesLesMaladies = [..._maladiesPredefinies, ..._maladiesPersonnalisees];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ANTÉCÉDENTS MÉDICAUX',
          style: AppTextStyles.labelLg.copyWith(
            color: AppColors.primary,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 12),

        // Allergies
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            'Allergies',
            style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: widget.allergiesController,
          style: AppTextStyles.bodyLg,
          maxLines: 3,
          minLines: 3,
          decoration: AppStyles.inputDecoration(
            'Énumérez les allergies connues (médicaments, aliments...)',
          ),
        ),
        const SizedBox(height: 16),

        // Maladies chroniques
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHigh.withOpacity(0.4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Maladies chroniques',
                style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant),
              ),
              const SizedBox(height: 12),

              // Grille de checkboxes
              _buildCheckboxGrid(toutesLesMaladies),

              // Séparateur
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: AppColors.outlineVariant, height: 1),
              ),

              // Champ ajout maladie libre
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _autreController,
                      style: AppTextStyles.bodyMd.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                      decoration: InputDecoration(
                        hintText: '+ Ajouter une maladie',
                        hintStyle: AppTextStyles.bodyMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onSubmitted: (_) => _ajouterMaladiePerso(),
                    ),
                  ),
                  if (_autreController.text.isNotEmpty)
                    GestureDetector(
                      onTap: _ajouterMaladiePerso,
                      child: const Icon(
                        Icons.add_circle_outline,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCheckboxGrid(List<String> maladies) {
    // Grille 2 colonnes, dernière ligne pleine largeur si impair
    final rows = <Widget>[];
    for (int i = 0; i < maladies.length; i += 2) {
      final hasSecond = i + 1 < maladies.length;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Expanded(child: _MaladieCheckbox(
                label: maladies[i],
                isPersonnalisee: i >= _maladiesPredefinies.length,
                checked: widget.maladiesSelectionnees.contains(maladies[i]),
                onChanged: (_) => _toggleMaladie(maladies[i]),
              )),
              if (hasSecond) ...[
                const SizedBox(width: 8),
                Expanded(child: _MaladieCheckbox(
                  label: maladies[i + 1],
                  isPersonnalisee: (i + 1) >= _maladiesPredefinies.length,
                  checked: widget.maladiesSelectionnees.contains(maladies[i + 1]),
                  onChanged: (_) => _toggleMaladie(maladies[i + 1]),
                )),
              ] else
                const Expanded(child: SizedBox()),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _MaladieCheckbox extends StatelessWidget {
  final String label;
  final bool isPersonnalisee;
  final bool checked;
  final ValueChanged<bool?> onChanged;

  const _MaladieCheckbox({
    required this.label,
    required this.isPersonnalisee,
    required this.checked,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!checked),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: Checkbox(
              value: checked,
              onChanged: onChanged,
              activeColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              side: const BorderSide(color: AppColors.outlineVariant, width: 1.5),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.bodyMd.copyWith(
                color: checked ? AppColors.primary : AppColors.onSurface,
                fontWeight: checked ? FontWeight.w600 : FontWeight.w400,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isPersonnalisee) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'perso',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.primary,
                  fontSize: 9,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}