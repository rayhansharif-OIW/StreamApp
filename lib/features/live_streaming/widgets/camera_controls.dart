import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class CameraControls extends StatelessWidget {
  final VoidCallback onSwitchCamera;
  final VoidCallback onToggleAudio;
  final VoidCallback onToggleVideo;
  final bool isAudioMuted;
  final bool isVideoPaused;
  final bool isStreaming;

  const CameraControls({
    Key? key,
    required this.onSwitchCamera,
    required this.onToggleAudio,
    required this.onToggleVideo,
    required this.isAudioMuted,
    required this.isVideoPaused,
    required this.isStreaming,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.controlBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildControlButton(
            icon: Icons.cameraswitch,
            onPressed: onSwitchCamera,
            tooltip: 'Switch Camera',
          ),
          const SizedBox(width: 16),
          _buildControlButton(
            icon: isAudioMuted ? Icons.mic_off : Icons.mic,
            onPressed: onToggleAudio,
            tooltip: isAudioMuted ? 'Unmute' : 'Mute',
            isActive: !isAudioMuted,
          ),
          const SizedBox(width: 16),
          _buildControlButton(
            icon: isVideoPaused ? Icons.videocam_off : Icons.videocam,
            onPressed: onToggleVideo,
            tooltip: isVideoPaused ? 'Resume Video' : 'Pause Video',
            isActive: !isVideoPaused,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
    bool isActive = true,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(25),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color:
                isActive ? AppColors.white.withOpacity(0.2) : AppColors.error,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: AppColors.white,
            size: 24,
          ),
        ),
      ),
    );
  }
}
