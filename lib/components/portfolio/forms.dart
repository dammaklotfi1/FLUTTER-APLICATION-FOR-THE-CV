import 'package:flutter/material.dart';

import '../../models/experience.dart';
import '../../models/skill.dart';
import '../../theme/app_theme.dart';
import '../../widgets/luxe.dart';

/// Petits formulaires ouverts dans un Modal Bottom Sheet (Atelier 6).
/// Ils ne sauvegardent rien eux-mêmes : ils RENVOIENT l'objet créé
/// avec Navigator.pop(context, objet), et la section décide quoi en faire.

/// Ouvre le formulaire de compétence. Renvoie la compétence, ou null si annulé.
Future<Skill?> showSkillForm(
  BuildContext context, {
  Skill? existing,
  String? category,
  required List<String> categories,
}) {
  return showModalBottomSheet<Skill>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _SkillForm(
      existing: existing,
      initialCategory: category,
      categories: categories,
    ),
  );
}

/// Ouvre le formulaire d'expérience. Renvoie l'expérience, ou null si annulé.
Future<Experience?> showExperienceForm(BuildContext context, {Experience? existing}) {
  return showModalBottomSheet<Experience>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ExperienceForm(existing: existing),
  );
}

/// Mise en page commune des formulaires en bottom sheet.
class _SheetFrame extends StatelessWidget {
  final String title;
  final Widget child;

  const _SheetFrame({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Remonte le formulaire au-dessus du clavier.
      padding: EdgeInsets.fromLTRB(
          24, 0, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: AppText.display(28)),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}

String? _required(String? v) =>
    (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null;

List<String> _splitComma(String text) =>
    text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

// ---------------------------------------------------------------------------
class _SkillForm extends StatefulWidget {
  final Skill? existing;
  final String? initialCategory;
  final List<String> categories;

  const _SkillForm({this.existing, this.initialCategory, required this.categories});

  @override
  State<_SkillForm> createState() => _SkillFormState();
}

class _SkillFormState extends State<_SkillForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _category;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _category = TextEditingController(
        text: widget.existing?.category ??
            widget.initialCategory ??
            (widget.categories.isEmpty ? '' : widget.categories.first));
  }

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    super.dispose();
  }

  void _submit() {
    // validate() exécute tous les validator du formulaire.
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Skill(
        // On garde le même id en modification, on en crée un en ajout.
        id: widget.existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: _name.text.trim(),
        category: _category.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: widget.existing == null ? 'Nouvelle compétence' : 'Modifier la compétence',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _name,
              autofocus: widget.existing == null,
              decoration: const InputDecoration(
                labelText: 'Compétence (ex : Flutter)',
                prefixIcon: Icon(Icons.auto_awesome_outlined),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Le nom est obligatoire';
                if (v.trim().length > 40) return '40 caractères maximum';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _category,
              decoration: const InputDecoration(
                labelText: 'Catégorie',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              validator: _required,
            ),
            if (widget.categories.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.categories
                    .map((c) => ActionChip(
                          label: Text(c),
                          backgroundColor: AppColors.background,
                          side: const BorderSide(color: AppColors.line),
                          onPressed: () => setState(() => _category.text = c),
                        ))
                    .toList(),
              ),
            ],
            const SizedBox(height: 22),
            LuxeButton(
              label: widget.existing == null ? 'Ajouter' : 'Enregistrer',
              icon: Icons.check_rounded,
              filled: true,
              expand: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class _ExperienceForm extends StatefulWidget {
  final Experience? existing;

  const _ExperienceForm({this.existing});

  @override
  State<_ExperienceForm> createState() => _ExperienceFormState();
}

class _ExperienceFormState extends State<_ExperienceForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _organization;
  late final TextEditingController _location;
  late final TextEditingController _period;
  late final TextEditingController _description;
  late final TextEditingController _technologies;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _organization = TextEditingController(text: e?.organization ?? '');
    _location = TextEditingController(text: e?.location ?? '');
    _period = TextEditingController(text: e?.period ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _technologies = TextEditingController(text: e?.technologies.join(', ') ?? '');
  }

  @override
  void dispose() {
    for (final c in [_title, _organization, _location, _period, _description, _technologies]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Experience(
        id: widget.existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: _title.text.trim(),
        organization: _organization.text.trim(),
        location: _location.text.trim(),
        period: _period.text.trim(),
        description: _description.text.trim(),
        technologies: _splitComma(_technologies.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget field(TextEditingController c, String label, IconData icon,
            {bool required = false, int maxLines = 1}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: TextFormField(
            controller: c,
            maxLines: maxLines,
            validator: required ? _required : null,
            decoration: InputDecoration(
              labelText: label,
              prefixIcon: maxLines == 1 ? Icon(icon) : null,
              alignLabelWithHint: maxLines > 1,
            ),
          ),
        );

    return _SheetFrame(
      title: widget.existing == null ? 'Nouvelle expérience' : 'Modifier l’expérience',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            field(_title, 'Intitulé du poste', Icons.work_outline_rounded, required: true),
            field(_organization, 'Entreprise / organisme', Icons.apartment_rounded,
                required: true),
            field(_location, 'Lieu (facultatif)', Icons.location_on_outlined),
            field(_period, 'Période (ex : Été 2026)', Icons.date_range_outlined,
                required: true),
            field(_description, 'Description (une ligne par point)', Icons.notes,
                maxLines: 4),
            field(_technologies, 'Technologies (séparées par des virgules)',
                Icons.build_outlined),
            const SizedBox(height: 8),
            LuxeButton(
              label: widget.existing == null ? 'Ajouter' : 'Enregistrer',
              icon: Icons.check_rounded,
              filled: true,
              expand: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
