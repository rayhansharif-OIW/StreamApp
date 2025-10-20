import 'dart:io';
import 'dart:ui';

class OverlayModel {
  final File imageFile;
  Offset position;
  double scale;
  bool isConfirmed;

  OverlayModel({
    required this.imageFile,
    this.position = const Offset(50, 50),
    this.scale = 1.0,
    this.isConfirmed = false,
  });

  OverlayModel copyWith({
    File? imageFile,
    Offset? position,
    double? scale,
    bool? isConfirmed,
  }) {
    return OverlayModel(
      imageFile: imageFile ?? this.imageFile,
      position: position ?? this.position,
      scale: scale ?? this.scale,
      isConfirmed: isConfirmed ?? this.isConfirmed,
    );
  }
}
