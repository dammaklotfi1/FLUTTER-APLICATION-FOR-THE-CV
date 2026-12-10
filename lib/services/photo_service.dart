import 'dart:convert';

import 'package:image_picker/image_picker.dart';

/// Choix de la photo de profil avec le package image_picker.
class PhotoService {
  final ImagePicker _picker = ImagePicker();

  /// Ouvre la galerie (ou l'appareil photo) et renvoie l'image en base64,
  /// ou null si l'utilisateur annule.
  ///
  /// Pourquoi base64 ? SharedPreferences ne stocke que du texte : on convertit
  /// les octets de l'image en texte pour l'enregistrer dans le JSON du portfolio.
  /// L'image est réduite (512 px, qualité 80) pour rester légère (~50 Ko).
  Future<String?> pickPhoto({required bool fromCamera}) async {
    final XFile? file = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return base64Encode(bytes);
  }
}
