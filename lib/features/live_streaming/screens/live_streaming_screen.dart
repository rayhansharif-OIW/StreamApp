import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/loading_overlay.dart';
import '../../../core/utils/snackbar_helper.dart';
import '../providers/streaming_provider.dart';
import '../widgets/camera_controls.dart';
import '../widgets/draggable_overlay.dart';
import '../widgets/live_indicator.dart';
import '../widgets/rtmp_url_dialog.dart';

class LiveStreamingScreen extends ConsumerStatefulWidget {
  const LiveStreamingScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<LiveStreamingScreen> createState() =>
      _LiveStreamingScreenState();
}

class _LiveStreamingScreenState extends ConsumerState<LiveStreamingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeCamera();
    });
  }

  Future<void> _initializeCamera() async {
    try {
      await ref.read(streamingProvider).initializeCamera();
    } catch (e) {
      if (mounted) {
        SnackbarHelper.showError(
          context,
          '${AppStrings.failedToInitialize}: $e',
        );
      }
    }
  }

  Future<void> _handleGoLive() async {
    final provider = ref.read(streamingProvider);

    if (provider.rtmpUrl.isEmpty) {
      final url = await showDialog<String>(
        context: context,
        builder: (context) => RtmpUrlDialog(
          initialUrl: provider.rtmpUrl,
        ),
      );

      if (url != null && url.isNotEmpty) {
        provider.setRtmpUrl(url);
      } else {
        return;
      }
    }

    try {
      await provider.startStreaming();
      if (mounted) {
        SnackbarHelper.showSuccess(context, 'Stream started successfully!');
      }
    } catch (e) {
      if (mounted) {
        SnackbarHelper.showError(
          context,
          '${AppStrings.failedToStartStream}: $e',
        );
      }
    }
  }

  Future<void> _handleStopLive() async {
    try {
      await ref.read(streamingProvider).stopStreaming();
      if (mounted) {
        SnackbarHelper.showSuccess(context, 'Stream stopped successfully!');
      }
    } catch (e) {
      if (mounted) {
        SnackbarHelper.showError(
          context,
          '${AppStrings.failedToStopStream}: $e',
        );
      }
    }
  }

  Future<void> _handleAddOverlay() async {
    try {
      await ref.read(streamingProvider).pickOverlayImage();
    } catch (e) {
      if (mounted) {
        SnackbarHelper.showError(context, 'Failed to pick overlay: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = ref.watch(streamingProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LoadingOverlay(
        isLoading: provider.isLoading,
        message: 'Please wait...',
        child: SafeArea(
          child: Stack(
            children: [
              // Camera Preview
              _buildCameraPreview(provider),

              // Overlay Image (if exists and confirmed)
              if (provider.hasOverlay && provider.isOverlayConfirmed)
                DraggableOverlay(
                  imageFile: provider.overlay!.imageFile,
                  position: provider.overlay!.position,
                  isConfirmed: provider.overlay!.isConfirmed,
                  onPositionChanged: (position) {
                    provider.updateOverlayPosition(position);
                  },
                ),

              // UI Controls
              Column(
                children: [
                  // Top Bar
                  _buildTopBar(provider),

                  const Spacer(),

                  // Camera Controls (only show when streaming)
                  if (provider.isStreaming) ...[
                    CameraControls(
                      onSwitchCamera: () async {
                        try {
                          await provider.switchCamera();
                        } catch (e) {
                          SnackbarHelper.showError(
                            context,
                            'Failed to switch camera: $e',
                          );
                        }
                      },
                      onToggleAudio: () => provider.toggleAudio(),
                      onToggleVideo: () => provider.toggleVideo(),
                      isAudioMuted: provider.isAudioMuted,
                      isVideoPaused: provider.isVideoPaused,
                      isStreaming: provider.isStreaming,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Bottom Controls
                  _buildBottomControls(provider),
                  const SizedBox(height: 20),
                ],
              ),

              // Overlay Confirmation (if overlay exists but not confirmed)
              if (provider.hasOverlay && !provider.isOverlayConfirmed)
                _buildOverlayConfirmation(provider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCameraPreview(StreamingProvider provider) {
    if (!provider.isCameraInitialized || provider.cameraController == null) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
        ),
      );
    }

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: provider.cameraController!.value.previewSize!.height,
          height: provider.cameraController!.value.previewSize!.width,
          child: CameraPreview(provider.cameraController!),
        ),
      ),
    );
  }

  Widget _buildTopBar(StreamingProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          if (provider.isStreaming) const LiveIndicator(),
          const Spacer(),
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => RtmpUrlDialog(
                  initialUrl: provider.rtmpUrl,
                ),
              ).then((url) {
                if (url != null && url.isNotEmpty) {
                  provider.setRtmpUrl(url);
                  SnackbarHelper.showSuccess(context, 'RTMP URL updated');
                }
              });
            },
            icon: const Icon(Icons.settings, color: AppColors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls(StreamingProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Add Overlay Button
          if (!provider.isStreaming)
            Expanded(
              child: CustomButton(
                text: AppStrings.addOverlay,
                icon: Icons.add_photo_alternate,
                onPressed: _handleAddOverlay,
                backgroundColor: AppColors.secondary,
              ),
            ),

          if (!provider.isStreaming) const SizedBox(width: 16),

          // Go Live / Stop Live Button
          Expanded(
            child: CustomButton(
              text: provider.isStreaming
                  ? AppStrings.stopLive
                  : AppStrings.goLive,
              icon: provider.isStreaming ? Icons.stop : Icons.play_arrow,
              onPressed: provider.isStreaming ? _handleStopLive : _handleGoLive,
              backgroundColor:
                  provider.isStreaming ? AppColors.error : AppColors.liveRed,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverlayConfirmation(StreamingProvider provider) {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Column(
          children: [
            const Spacer(),
            DraggableOverlay(
              imageFile: provider.overlay!.imageFile,
              position: provider.overlay!.position,
              isConfirmed: false,
              onPositionChanged: (position) {
                provider.updateOverlayPosition(position);
              },
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: AppStrings.cancelOverlay,
                      onPressed: () => provider.cancelOverlay(),
                      backgroundColor: Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomButton(
                      text: AppStrings.confirmOverlay,
                      onPressed: () {
                        provider.confirmOverlay();
                        SnackbarHelper.showSuccess(
                          context,
                          'Overlay confirmed!',
                        );
                      },
                      backgroundColor: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
