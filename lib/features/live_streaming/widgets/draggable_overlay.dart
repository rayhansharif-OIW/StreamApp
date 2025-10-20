import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class DraggableOverlay extends StatelessWidget {
  final File imageFile;
  final Offset position;
  final bool isConfirmed;
  final Function(Offset) onPositionChanged;

  const DraggableOverlay({
    Key? key,
    required this.imageFile,
    required this.position,
    required this.isConfirmed,
    required this.onPositionChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.dx,
      top: position.dy,
      child: Draggable(
        feedback: _buildOverlayImage(isDragging: true),
        childWhenDragging: Container(),
        onDragEnd: (details) {
          onPositionChanged(details.offset);
        },
        child: _buildOverlayImage(isDragging: false),
      ),
    );
  }

  Widget _buildOverlayImage({required bool isDragging}) {
    return Container(
      decoration: BoxDecoration(
        border: isConfirmed
            ? null
            : Border.all(
                color: AppColors.overlayBorder,
                width: 2,
              ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          imageFile,
          width: 120,
          height: 120,
          fit: BoxFit.contain,
          opacity: isDragging
              ? const AlwaysStoppedAnimation(0.7)
              : const AlwaysStoppedAnimation(1.0),
        ),
      ),
    );
  }
}
