import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../providers/onboarding_provider.dart';

class QuestionScreen extends ConsumerStatefulWidget {
  const QuestionScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends ConsumerState<QuestionScreen>
    with TickerProviderStateMixin {
  late AudioRecorder _audioRecorder;
  late RecorderController _recorderController;
  late PlayerController _playerController;
  CameraController? _cameraController;
  VideoPlayerController? _videoPlayerController;
  List<CameraDescription>? _cameras;
  bool _isRecordingAudio = false;
  bool _isRecordingVideo = false;
  bool _isPlayingAudio = false;
  bool _isPlayingVideo = false;

  late AnimationController _waveController;
  late AnimationController _headerController;
  late Animation<double> _headerSlideAnimation;
  late Animation<double> _headerFadeAnimation;

  @override
  void initState() {
    super.initState();
    _audioRecorder = AudioRecorder();
    _recorderController = RecorderController();
    _playerController = PlayerController();
    _initializeCamera();

    // Wave animation controller
    _waveController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    // Header animation controller
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _headerSlideAnimation = Tween<double>(begin: -50, end: 0).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeOutCubic),
    );

    _headerFadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeIn),
    );

    _headerController.forward();

    // Listen to player state changes
    _playerController.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlayingAudio = state == PlayerState.playing;
        });
      }
    });
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _recorderController.dispose();
    _playerController.dispose();
    _cameraController?.dispose();
    _videoPlayerController?.dispose();
    _waveController.dispose();
    _headerController.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras!.isNotEmpty) {
        _cameraController = CameraController(
          _cameras![0],
          ResolutionPreset.medium,
        );
        await _cameraController!.initialize();
        if (mounted) setState(() {});
      }
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }

  Future<void> _startAudioRecording() async {
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Microphone permission required')),
      );
      return;
    }

    try {
      final directory = await getApplicationDocumentsDirectory();
      final filePath =
          '${directory.path}/audio_${DateTime.now().millisecondsSinceEpoch}.wav';

      await _recorderController.record(path: filePath);
      setState(() {
        _isRecordingAudio = true;
      });
    } catch (e) {
      print('Error starting audio recording: $e');
    }
  }

  Future<void> _stopAudioRecording() async {
    try {
      final path = await _recorderController.stop();
      if (path != null) {
        setState(() {
          _isRecordingAudio = false;
        });

        await _playerController.preparePlayer(
          path: path,
          shouldExtractWaveform: true,
        );

        final onboardingNotifier = ref.read(onboardingProvider.notifier);
        onboardingNotifier.setAudio(File(path));
      }
    } catch (e) {
      print('Error stopping audio recording: $e');
      setState(() {
        _isRecordingAudio = false;
      });
    }
  }

  Future<void> _startVideoRecording() async {
    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();

    if (cameraStatus != PermissionStatus.granted ||
        micStatus != PermissionStatus.granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Camera and microphone permissions required')),
      );
      return;
    }

    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      await _cameraController!.startVideoRecording();
      setState(() {
        _isRecordingVideo = true;
      });
    } catch (e) {
      print('Error starting video recording: $e');
    }
  }

  Future<void> _stopVideoRecording() async {
    if (_cameraController == null ||
        !_cameraController!.value.isRecordingVideo) {
      return;
    }

    try {
      final videoFile = await _cameraController!.stopVideoRecording();

      setState(() {
        _isRecordingVideo = false;
      });

      _videoPlayerController = VideoPlayerController.file(File(videoFile.path));
      await _videoPlayerController!.initialize();

      _videoPlayerController!.addListener(() {
        if (mounted) {
          setState(() {
            _isPlayingVideo = _videoPlayerController!.value.isPlaying;
          });
        }
      });

      final onboardingNotifier = ref.read(onboardingProvider.notifier);
      onboardingNotifier.setVideo(File(videoFile.path));
    } catch (e) {
      print('Error stopping video recording: $e');
      setState(() {
        _isRecordingVideo = false;
      });
    }
  }

  Future<void> _toggleAudioPlayback() async {
    try {
      if (_isPlayingAudio) {
        await _playerController.pausePlayer();
      } else {
        await _playerController.startPlayer();
      }
      setState(() {
        _isPlayingAudio = !_isPlayingAudio;
      });
    } catch (e) {
      print('Error toggling audio playback: $e');
      setState(() {
        _isPlayingAudio = false;
      });
    }
  }

  Future<void> _toggleVideoPlayback() async {
    try {
      if (_videoPlayerController == null) return;

      if (_isPlayingVideo) {
        await _videoPlayerController!.pause();
      } else {
        await _videoPlayerController!.play();
      }
    } catch (e) {
      print('Error toggling video playback: $e');
      setState(() {
        _isPlayingVideo = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final onboardingState = ref.watch(onboardingProvider);
    final onboardingNotifier = ref.read(onboardingProvider.notifier);

    final audioFilePath = onboardingState.audioFile?.path;
    final videoFilePath = onboardingState.videoFile?.path;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        children: [
          // Animated diagonal waves background
          AnimatedBuilder(
            animation: _waveController,
            builder: (context, child) {
              return CustomPaint(
                painter: DiagonalWavesPainter(
                  animationValue: _waveController.value,
                  hasSelection: audioFilePath != null || videoFilePath != null,
                ),
                size: Size.infinite,
              );
            },
          ),

          // Radial gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topRight,
                radius: 1.2,
                colors: [
                  const Color(0xFF00D9FF).withOpacity(0.03),
                  Colors.transparent,
                  Colors.transparent,
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                _buildCustomAppBar(),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        _buildHeader(),
                        const SizedBox(height: 24),
                        _buildTextField(onboardingNotifier),
                        const SizedBox(height: 32),
                        _buildRecordingSection(audioFilePath, videoFilePath),
                        const SizedBox(height: 40),
                        _buildCompleteButton(onboardingState),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomAppBar() {
    return AnimatedBuilder(
      animation: _headerController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _headerSlideAnimation.value),
          child: Opacity(
            opacity: _headerFadeAnimation.value,
            child: Container(
              height: 100,
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF00D9FF).withOpacity(0.12),
                    const Color(0xFF0099FF).withOpacity(0.06),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: const Color(0xFF00D9FF).withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF00D9FF),
                          Color(0xFF0099FF),
                        ],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00D9FF).withOpacity(0.6),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              Color(0xFF00D9FF),
                              Color(0xFFFFFFFF),
                            ],
                          ).createShader(bounds),
                          child: const Text(
                            'Question & Recording',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              width: 4,
                              height: 4,
                              decoration: const BoxDecoration(
                                color: Color(0xFF00D9FF),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'STEP 2 OF 3',
                              style: TextStyle(
                                color: const Color(0xFF00D9FF).withOpacity(0.7),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2.0,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return AnimatedBuilder(
      animation: _headerController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _headerSlideAnimation.value * 0.5),
          child: Opacity(
            opacity: _headerFadeAnimation.value,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white,
                      Color(0xFFCCCCCC),
                      Color(0xFF00D9FF),
                    ],
                    stops: [0.0, 0.7, 1.0],
                  ).createShader(bounds),
                  child: const Text(
                    'Share your thoughts',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                      letterSpacing: -0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Type your answer or record audio/video response',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 15,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      height: 4,
                      width: 50,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF00D9FF),
                            Color(0xFF0099FF),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00D9FF).withOpacity(0.5),
                            blurRadius: 8,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      height: 4,
                      width: 20,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00D9FF).withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField(dynamic onboardingNotifier) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 600),
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF00D9FF).withOpacity(0.08),
                    const Color(0xFF0099FF).withOpacity(0.04),
                  ],
                ),
                border: Border.all(
                  color: const Color(0xFF00D9FF).withOpacity(0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                maxLines: 4,
                maxLength: 600,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  height: 1.6,
                  letterSpacing: 0.3,
                ),
                decoration: InputDecoration(
                  hintText: 'Type your detailed answer here...',
                  hintStyle: TextStyle(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 14,
                    letterSpacing: 0.5,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: Color(0xFF00D9FF),
                      width: 2.5,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  counterStyle: TextStyle(
                    color: const Color(0xFF00D9FF).withOpacity(0.5),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  fillColor: Colors.transparent,
                  filled: true,
                  contentPadding: const EdgeInsets.all(20),
                ),
                onChanged: (val) {
                  onboardingNotifier.updateQuestionText(val);
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecordingSection(String? audioFilePath, String? videoFilePath) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Or record your response',
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Audio Recording Section
            if (!_isRecordingAudio && audioFilePath == null)
              _RecordButton(
                icon: Icons.mic_rounded,
                label: 'Record Audio',
                onPressed: _startAudioRecording,
              ),
            // Video Recording Section
            if (!_isRecordingVideo && videoFilePath == null)
              _RecordButton(
                icon: Icons.videocam_rounded,
                label: 'Record Video',
                onPressed: _startVideoRecording,
              ),
          ],
        ),
        const SizedBox(height: 20),
        if (_isRecordingAudio) _buildAudioRecordingWidget(),
        if (audioFilePath != null)
          _WaveformWidget(
            filePath: audioFilePath,
            playerController: _playerController,
            isPlaying: _isPlayingAudio,
            onPlay: _toggleAudioPlayback,
            onDelete: () {
              final onboardingNotifier = ref.read(onboardingProvider.notifier);
              onboardingNotifier.clearAudio();
              _playerController.stopPlayer();
              setState(() {
                _isPlayingAudio = false;
              });
            },
          ),
        if (_isRecordingVideo && _cameraController != null)
          _buildVideoRecordingWidget(),
        if (videoFilePath != null)
          _VideoPlayerWidget(
            filePath: videoFilePath,
            videoPlayerController: _videoPlayerController,
            isPlaying: _isPlayingVideo,
            onPlay: _toggleVideoPlayback,
            onDelete: () {
              final onboardingNotifier = ref.read(onboardingProvider.notifier);
              onboardingNotifier.clearVideo();
              _videoPlayerController?.dispose();
              _videoPlayerController = null;
              setState(() {
                _isPlayingVideo = false;
              });
            },
          ),
      ],
    );
  }

  Widget _buildAudioRecordingWidget() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF00D9FF).withOpacity(0.08),
            const Color(0xFF0099FF).withOpacity(0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFFF3D71).withOpacity(0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF3D71).withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF3D71),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF3D71).withOpacity(0.6),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Recording Audio...',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 60,
            child: AudioWaveforms(
              enableGesture: true,
              size: Size(MediaQuery.of(context).size.width - 80, 60),
              recorderController: _recorderController,
              waveStyle: const WaveStyle(
                waveColor: Color(0xFF00D9FF),
                extendWaveform: true,
                showMiddleLine: false,
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF00D9FF),
                    Color(0xFF0099FF),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF00D9FF).withOpacity(0.6),
                  width: 2,
                ),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _stopAudioRecording,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.stop_rounded, color: Colors.black, size: 24),
                    SizedBox(width: 8),
                    Text(
                      'STOP RECORDING',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoRecordingWidget() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF00D9FF).withOpacity(0.08),
            const Color(0xFF0099FF).withOpacity(0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFFF3D71).withOpacity(0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF3D71).withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF3D71),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF3D71).withOpacity(0.6),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Recording Video...',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF00D9FF).withOpacity(0.3),
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: CameraPreview(_cameraController!),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF00D9FF),
                    Color(0xFF0099FF),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF00D9FF).withOpacity(0.6),
                  width: 2,
                ),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _stopVideoRecording,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.stop_rounded, color: Colors.black, size: 24),
                    SizedBox(width: 8),
                    Text(
                      'STOP RECORDING',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompleteButton(dynamic onboardingState) {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF00D9FF),
              Color(0xFF0099FF),
              Color(0xFF0077DD),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF00D9FF).withOpacity(0.6),
            width: 2,
          ),
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          onPressed: () {
            final completeData = {
              'selected_experiences': onboardingState.selectedIds.toList(),
              'experience_note': onboardingState.experienceNote,
              'text_answer': onboardingState.questionText,
              'audio_file': onboardingState.audioFile?.path,
              'video_file': onboardingState.videoFile?.path,
            };
            print('Complete Onboarding Data: $completeData');

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Onboarding completed successfully!',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                backgroundColor: const Color(0xFF00D9FF),
                duration: const Duration(seconds: 4),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                margin: const EdgeInsets.all(16),
              ),
            );
          },
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'COMPLETE',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  letterSpacing: 2.0,
                ),
              ),
              SizedBox(width: 12),
              Icon(
                Icons.check_rounded,
                color: Colors.black,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _RecordButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF00D9FF).withOpacity(0.15),
                const Color(0xFF0099FF).withOpacity(0.08),
              ],
            ),
            border: Border.all(
              color: const Color(0xFF00D9FF).withOpacity(0.4),
              width: 2,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              customBorder: const CircleBorder(),
              splashColor: const Color(0xFF00D9FF).withOpacity(0.2),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Icon(
                  icon,
                  color: const Color(0xFF00D9FF),
                  size: 36,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _WaveformWidget extends StatefulWidget {
  final String filePath;
  final PlayerController playerController;
  final bool isPlaying;
  final VoidCallback onPlay;
  final VoidCallback onDelete;

  const _WaveformWidget({
    required this.filePath,
    required this.playerController,
    required this.isPlaying,
    required this.onPlay,
    required this.onDelete,
  });

  @override
  State<_WaveformWidget> createState() => _WaveformWidgetState();
}

class _WaveformWidgetState extends State<_WaveformWidget> {
  bool _isPlayerReady = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      if (widget.playerController.playerState == PlayerState.stopped) {
        await widget.playerController.preparePlayer(
          path: widget.filePath,
          shouldExtractWaveform: true,
        );
      }
      if (mounted) {
        setState(() {
          _isPlayerReady = true;
        });
      }
    } catch (e) {
      print('Error initializing player: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF00D9FF).withOpacity(0.08),
            const Color(0xFF0099FF).withOpacity(0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF00D9FF).withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF00D9FF).withOpacity(0.2),
                    const Color(0xFF0099FF).withOpacity(0.1),
                  ],
                ),
              ),
              child: IconButton(
                icon: Icon(
                  widget.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: const Color(0xFF00D9FF),
                  size: 30,
                ),
                onPressed: _isPlayerReady ? widget.onPlay : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 60,
                child: _isPlayerReady
                    ? AudioFileWaveforms(
                        size: Size(MediaQuery.of(context).size.width - 140, 60),
                        playerController: widget.playerController,
                        waveformType: WaveformType.fitWidth,
                        playerWaveStyle: PlayerWaveStyle(
                          fixedWaveColor: Colors.white.withOpacity(0.3),
                          liveWaveColor: const Color(0xFF00D9FF),
                          spacing: 6,
                        ),
                      )
                    : const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00D9FF)),
                          strokeWidth: 2,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Colors.red.withOpacity(0.2),
                    Colors.red.withOpacity(0.1),
                  ],
                ),
              ),
              child: IconButton(
                icon: const Icon(Icons.delete_rounded, color: Colors.red),
                onPressed: widget.onDelete,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoPlayerWidget extends StatefulWidget {
  final String filePath;
  final VideoPlayerController? videoPlayerController;
  final bool isPlaying;
  final VoidCallback onPlay;
  final VoidCallback onDelete;

  const _VideoPlayerWidget({
    required this.filePath,
    required this.videoPlayerController,
    required this.isPlaying,
    required this.onPlay,
    required this.onDelete,
  });

  @override
  State<_VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<_VideoPlayerWidget> {
  bool _isPlayerReady = false;

  @override
  void initState() {
    super.initState();
    _checkPlayerReady();
  }

  void _checkPlayerReady() {
    if (widget.videoPlayerController?.value.isInitialized == true) {
      setState(() {
        _isPlayerReady = true;
      });
    }
  }

  @override
  void didUpdateWidget(_VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkPlayerReady();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF00D9FF).withOpacity(0.08),
            const Color(0xFF0099FF).withOpacity(0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF00D9FF).withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF00D9FF).withOpacity(0.2),
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: _isPlayerReady && widget.videoPlayerController != null
                  ? AspectRatio(
                      aspectRatio: widget.videoPlayerController!.value.aspectRatio,
                      child: VideoPlayer(widget.videoPlayerController!),
                    )
                  : Container(
                      color: const Color(0xFF0A0A0A),
                      child: const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00D9FF)),
                          strokeWidth: 2,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF00D9FF).withOpacity(0.2),
                      const Color(0xFF0099FF).withOpacity(0.1),
                    ],
                  ),
                ),
                child: IconButton(
                  icon: Icon(
                    widget.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: const Color(0xFF00D9FF),
                    size: 32,
                  ),
                  onPressed: _isPlayerReady ? widget.onPlay : null,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Colors.red.withOpacity(0.2),
                      Colors.red.withOpacity(0.1),
                    ],
                  ),
                ),
                child: IconButton(
                  icon: const Icon(Icons.delete_rounded, color: Colors.red, size: 32),
                  onPressed: widget.onDelete,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Custom painter for animated diagonal waves (same as ExperienceScreen)
class DiagonalWavesPainter extends CustomPainter {
  final double animationValue;
  final bool hasSelection;

  DiagonalWavesPainter({
    required this.animationValue,
    required this.hasSelection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _drawDiagonalWave(
      canvas,
      size,
      animationValue * 2 * pi,
      const Color(0xFF00D9FF).withOpacity(hasSelection ? 0.06 : 0.04),
      0.8,
      30.0,
    );

    _drawDiagonalWave(
      canvas,
      size,
      animationValue * 1.5 * pi,
      const Color(0xFF0099FF).withOpacity(hasSelection ? 0.05 : 0.03),
      1.2,
      40.0,
    );

    _drawDiagonalWave(
      canvas,
      size,
      animationValue * 1.0 * pi,
      const Color(0xFF0077DD).withOpacity(hasSelection ? 0.04 : 0.02),
      1.5,
      50.0,
    );
  }

  void _drawDiagonalWave(
    Canvas canvas,
    Size size,
    double phase,
    Color color,
    double frequency,
    double amplitude,
  ) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);

    final path = Path();
    path.moveTo(-size.width * 0.2, 0);

    for (double i = -size.width * 0.2; i <= size.width * 1.2; i++) {
      final waveHeight = sin((i * 0.01 * frequency) + phase) * amplitude;
      final diagonalOffset = (i / size.width) * size.height * 0.3;
      final y = (size.height * 0.3) + diagonalOffset + waveHeight;

      path.lineTo(i, y);
    }

    path.lineTo(size.width * 1.2, size.height);
    path.lineTo(-size.width * 0.2, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(DiagonalWavesPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.hasSelection != hasSelection;
  }
}
