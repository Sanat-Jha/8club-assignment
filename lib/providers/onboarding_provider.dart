import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OnboardingState {
  final Set<int> selectedIds;
  final String experienceNote;
  final String questionText;
  final File? audioFile;
  final File? videoFile;

  OnboardingState({
    this.selectedIds = const {},
    this.experienceNote = '',
    this.questionText = '',
    this.audioFile,
    this.videoFile,
  });

  OnboardingState copyWith({
    Set<int>? selectedIds,
    String? experienceNote,
    String? questionText,
    File? audioFile,
    File? videoFile,
    bool clearAudio = false,
    bool clearVideo = false,
  }) {
    return OnboardingState(
      selectedIds: selectedIds ?? this.selectedIds,
      experienceNote: experienceNote ?? this.experienceNote,
      questionText: questionText ?? this.questionText,
      audioFile: clearAudio ? null : (audioFile ?? this.audioFile),
      videoFile: clearVideo ? null : (videoFile ?? this.videoFile),
    );
  }
}

class OnboardingNotifier extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => OnboardingState();

  void toggleExperience(int id) {
    final newSelectedIds = Set<int>.from(state.selectedIds);
    if (newSelectedIds.contains(id)) {
      newSelectedIds.remove(id);
    } else {
      newSelectedIds.add(id);
    }
    state = state.copyWith(selectedIds: newSelectedIds);
  }

  void updateExperienceNote(String text) {
    state = state.copyWith(experienceNote: text);
  }

  void updateQuestionText(String text) {
    state = state.copyWith(questionText: text);
  }

  void setAudio(File file) {
    state = state.copyWith(audioFile: file);
  }

  void setVideo(File file) {
    state = state.copyWith(videoFile: file);
  }

  void clearAudio() {
    state = state.copyWith(clearAudio: true);
  }

  void clearVideo() {
    state = state.copyWith(clearVideo: true);
  }
}

final onboardingProvider = NotifierProvider<OnboardingNotifier, OnboardingState>(() {
  return OnboardingNotifier();
});
