import 'package:flutter/material.dart';

import '../models/education.dart';
import '../models/student.dart';
import '../services/photo_service.dart';
import '../theme/app_theme.dart';
import '../widgets/luxe.dart';
import '../widgets/person_avatar.dart';

/// Modifier le profil : photo (image_picker), identité, contact, liens,
/// texte de présentation et langues.
///
/// Les modifications sont faites sur des COPIES locales et ne sont écrites
/// dans l'objet Student qu'au clic sur "Enregistrer" : le retour annule tout.
class EditProfilePage extends StatefulWidget {
  final Student student;

  const EditProfilePage({super.key, required this.student});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final PhotoService _photoService = PhotoService();

  late final TextEditingController _name;
  late final TextEditingController _headline;
  late final TextEditingController _title;
  late final TextEditingController _location;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _linkedin;
  late final TextEditingController _website;
  late final TextEditingController _github;
  late final TextEditingController _cv;
  late final TextEditingController _intro;
  late final TextEditingController _tags;
  late final TextEditingController _profile;
  late final TextEditingController _languages;
  String? _photo; // copie locale de la photo (base64)

  /// Copie de l'étudiant utilisée uniquement pour l'aperçu de l'avatar.
  late final Student _preview = Student.fromJson(widget.student.toJson());

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    _name = TextEditingController(text: s.fullName);
    _headline = TextEditingController(text: s.headline);
    _title = TextEditingController(text: s.title);
    _location = TextEditingController(text: s.location);
    _email = TextEditingController(text: s.email);
    _phone = TextEditingController(text: s.phone);
    _linkedin = TextEditingController(text: s.linkedinUrl);
    _website = TextEditingController(text: s.websiteUrl);
    _github = TextEditingController(text: s.githubUsername);
    _cv = TextEditingController(text: s.cvUrl);
    _intro = TextEditingController(text: s.intro);
    _tags = TextEditingController(text: s.cardTags.join(', '));
    _profile = TextEditingController(text: s.profile);
    // "Français:B2, Anglais:C1" (le niveau est facultatif).
    _languages = TextEditingController(
      text: s.languages
          .map((l) => l.level.isEmpty ? l.name : '${l.name}:${l.level}')
          .join(', '),
    );
    _photo = s.photoBase64;
  }

  List<TextEditingController> get _all => [
        _name, _headline, _title, _location, _email, _phone, _linkedin,
        _website, _github, _cv, _intro, _tags, _profile, _languages,
      ];

  @override
  void dispose() {
    // Toujours libérer les controllers pour éviter les fuites mémoire.
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick({required bool fromCamera}) async {
    try {
      final photo = await _photoService.pickPhoto(fromCamera: fromCamera);
      if (photo == null || !mounted) return; // annulé
      setState(() => _photo = photo);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d’accéder aux photos')),
      );
    }
  }

  void _photoMenu() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Photo de profil', style: AppText.display(26)),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppColors.gold),
              title: const Text('Choisir dans la galerie'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pick(fromCamera: false);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: AppColors.gold),
              title: const Text('Prendre une photo'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pick(fromCamera: true);
              },
            ),
            if (_photo != null)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                title: const Text('Retirer la photo (initiales)'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  setState(() => _photo = null);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  List<String> _split(String text) =>
      text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  void _save() {
    // validate() exécute tous les validator du formulaire.
    if (!_formKey.currentState!.validate()) return;
    final s = widget.student;
    s.fullName = _name.text.trim();
    s.headline = _headline.text.trim();
    s.title = _title.text.trim();
    s.location = _location.text.trim();
    s.email = _email.text.trim();
    s.phone = _phone.text.trim();
    s.linkedinUrl = _linkedin.text.trim();
    s.websiteUrl = _website.text.trim();
    s.githubUsername = _github.text.trim();
    s.cvUrl = _cv.text.trim();
    s.intro = _intro.text.trim();
    s.cardTags = _split(_tags.text);
    s.profile = _profile.text.trim();
    s.languages = _split(_languages.text).map((entry) {
      final parts = entry.split(':');
      return SpokenLanguage(
        name: parts.first.trim(),
        level: parts.length > 1 ? parts.sublist(1).join(':').trim() : '',
      );
    }).toList();
    s.photoBase64 = _photo;
    // On revient au portfolio en renvoyant "true" (= enregistré).
    Navigator.pop(context, true);
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null;

  String? _url(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return null; // facultatif
    final ok = RegExp(r'^(https?://)?[\w-]+(\.[\w-]+)+(/\S*)?$').hasMatch(value);
    return ok ? null : 'Lien invalide';
  }

  @override
  Widget build(BuildContext context) {
    // Aperçu de l'avatar avec la photo et le nom en cours de modification.
    final preview = _preview
      ..photoBase64 = _photo
      ..fullName = _name.text.isEmpty ? '?' : _name.text;

    Widget section(String title) => Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 14),
          child: Row(children: [
            Text(title, style: AppText.display(24)),
            const SizedBox(width: 14),
            const Expanded(child: Divider()),
          ]),
        );

    Widget field(TextEditingController c, String label, IconData icon,
        {String? Function(String?)? validator,
        TextInputType? keyboard,
        int maxLines = 1,
        ValueChanged<String>? onChanged}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          controller: c,
          validator: validator,
          keyboardType: keyboard,
          maxLines: maxLines,
          onChanged: onChanged,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: maxLines == 1 ? Icon(icon) : null,
            alignLabelWithHint: maxLines > 1,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Row(
                    children: [
                      RoundIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Annuler',
                        onPressed: () => Navigator.pop(context, false),
                      ),
                      const SizedBox(width: 16),
                      Expanded(child: Text('Modifier le profil', style: AppText.display(34))),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Hoverable(
                      onTap: _photoMenu,
                      semanticLabel: 'Changer la photo',
                      builder: (context, hovered) => Stack(
                        children: [
                          PersonAvatar(student: preview, size: 128),
                          Positioned(
                            right: 2,
                            bottom: 2,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: hovered ? AppColors.gold : AppColors.surface,
                                border: Border.all(color: AppColors.gold),
                              ),
                              child: Icon(Icons.photo_camera_outlined,
                                  size: 19,
                                  color: hovered ? AppColors.background : AppColors.gold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: _photoMenu,
                      child: const Text('Changer la photo'),
                    ),
                  ),
                  section('Identité'),
                  field(_name, 'Nom complet', Icons.person_outline_rounded,
                      validator: _required, onChanged: (_) => setState(() {})),
                  field(_headline, 'Titre court (carte et bannière)', Icons.badge_outlined,
                      validator: _required),
                  field(_title, 'Titre complet (barre latérale)', Icons.school_outlined,
                      validator: _required),
                  field(_intro, 'Présentation courte (carte d’accueil)', Icons.notes,
                      maxLines: 2),
                  field(_tags, 'Compétences sur la carte (séparées par des virgules)',
                      Icons.sell_outlined),
                  field(_profile, 'Profil professionnel', Icons.notes, maxLines: 5,
                      validator: _required),
                  field(_languages, 'Langues (ex : Français:B2, Anglais:C1)',
                      Icons.translate_rounded),
                  section('Contact'),
                  field(_location, 'Localisation', Icons.location_on_outlined),
                  field(
                    _email,
                    'Email',
                    Icons.mail_outline_rounded,
                    keyboard: TextInputType.emailAddress,
                    validator: (value) {
                      final v = value?.trim() ?? '';
                      if (v.isEmpty) return null; // facultatif
                      final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
                      return ok ? null : 'Email invalide';
                    },
                  ),
                  field(_phone, 'Téléphone', Icons.phone_outlined, keyboard: TextInputType.phone),
                  section('Liens'),
                  field(
                    _github,
                    'Nom d’utilisateur GitHub',
                    Icons.code_rounded,
                    validator: (value) {
                      final v = value?.trim() ?? '';
                      if (v.isEmpty) return null;
                      final ok = RegExp(r'^[a-zA-Z0-9-]+$').hasMatch(v);
                      return ok ? null : 'Lettres, chiffres et tirets uniquement';
                    },
                  ),
                  field(_linkedin, 'Lien LinkedIn', Icons.work_outline_rounded,
                      keyboard: TextInputType.url, validator: _url),
                  field(_website, 'Site / portfolio en ligne', Icons.public_rounded,
                      keyboard: TextInputType.url, validator: _url),
                  field(_cv, 'Lien du CV (Google Drive, PDF en ligne…)',
                      Icons.description_outlined,
                      keyboard: TextInputType.url, validator: _url),
                  const SizedBox(height: 18),
                  LuxeButton(
                    label: 'Enregistrer les modifications',
                    icon: Icons.check_rounded,
                    filled: true,
                    expand: true,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
