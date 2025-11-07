# 🎯 Eight Club - Hotspot Host Onboarding App

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-0175C2?style=for-the-badge&logo=flutter&logoColor=white)

**A sophisticated Flutter application for seamless hotspot host onboarding with multimedia recording capabilities**

[Features](#-features) • [User Journey](#-complete-user-journey) • [Architecture](#-app-architecture) • [Setup](#-getting-started) • [Tech Stack](#-technology-stack)

</div>

---

## 📱 Overview

Eight Club is a modern Flutter application designed to streamline the hotspot host onboarding process. The app features a beautiful dark-themed UI with electric blue accents, smooth animations, and comprehensive multimedia recording capabilities including real-time audio waveform visualization and video recording with live preview.

## ✨ Key Features

### 🎨 **Professional UI/UX Design**
- **Dark Theme with Electric Blue Accents** - Modern, eye-catching color scheme
- **Animated Background Waves** - Dynamic diagonal wave patterns that respond to user interactions
- **Smooth Page Transitions** - Fluid navigation with custom animations
- **Responsive Layout** - Optimized for various screen sizes
- **Glassmorphism Effects** - Modern UI elements with gradient overlays

### 🎵 **Advanced Audio Recording**
- **Real-time Waveform Visualization** - Live audio wave display during recording
- **Interactive Playback** - Visual waveform with play/pause controls
- **High-Quality Audio Capture** - Professional-grade audio recording
- **Intuitive Controls** - One-tap recording with visual feedback

### 📹 **Professional Video Recording**
- **Live Camera Preview** - Real-time video feed during recording
- **Video Playback Interface** - Built-in video player with controls
- **Multiple Camera Support** - Automatic camera detection and initialization
- **Quality Settings** - Optimized resolution presets

### 🔄 **State Management**
- **Riverpod Integration** - Robust state management across the app
- **Persistent Data** - User selections and inputs preserved throughout the flow
- **Real-time Updates** - Instant UI updates based on user interactions

---

## 🛤️ Complete User Journey

### 📍 **Step 1: Experience Selection Screen**

<details>
<summary>🎯 <strong>Experience Discovery & Selection</strong></summary>

#### **Visual Experience**
- **Animated Entry**: App opens with smooth wave animations and electric blue gradients
- **Header Animation**: "Host Onboarding - STEP 1 OF 3" with gradient text effects
- **Dynamic Background**: Diagonal wave patterns that pulse and respond to selections

#### **User Interactions**
1. **Browse Experiences**: 2-column grid layout displaying experience cards
2. **Card Details**: Each card shows:
   - High-quality image with smooth loading
   - Experience name with elegant typography
   - When selected: Expands to show tagline, description, and icon
   - Selection indicator with checkmark animation
3. **Multi-Selection**: Users can select multiple experiences
4. **Visual Feedback**: Selected cards get electric blue borders and gradient overlays

#### **Optional Note Section**
- **Enhanced Text Input**: Professional text field with:
  - Smooth border animations
  - Character counter (250 max)
  - Placeholder: "Add a note about your hosting experience (optional)"
  - Dark background with electric blue focus states

#### **Smart Navigation Button**
- **Dynamic State**: Button remains disabled until at least one experience is selected
- **Visual Evolution**: 
  - Disabled: Dark with muted text
  - Enabled: White glossy gradient with electric blue glow effects
- **Button Text**: "Next" with right arrow icon
- **Action**: Logs selection data and navigates to Question Screen

</details>

---

### 📍 **Step 2: Question & Recording Screen**

<details>
<summary>🎙️ <strong>Multimedia Response Collection</strong></summary>

#### **Visual Experience**
- **Consistent Theme**: Same electric blue and dark aesthetic
- **Header**: "Question & Recording - STEP 2 OF 3" with animated elements
- **Scrollable Layout**: Prevents overflow during recording interfaces

#### **Text Response Section**
1. **Prominent Heading**: "Share your thoughts"
2. **Subtitle**: "Type your answer or record audio/video response"
3. **Enhanced Text Area**:
   - 4-line height with 600 character limit
   - Dark background with electric blue focus borders
   - Real-time character counter
   - Smooth animations on focus/blur

#### **Audio Recording Interface**
**Before Recording:**
- Circular button with microphone icon
- Electric blue glow effects
- "Record Audio" label

**During Recording:**
- **Live Waveform Display**: Real-time audio visualization with white waves
- **Recording Container**: Dark container with red accent borders and glow
- **Visual Feedback**: Pulsing red indicators
- **Stop Button**: White glossy gradient with "Stop Recording" text

**After Recording:**
- **Interactive Waveform Widget**: 
  - Visual representation of recorded audio
  - Play/pause button with state indicators
  - Smooth waveform animations during playback
  - Delete option with confirmation
- **Playback Controls**: Professional audio player interface

#### **Video Recording Interface**
**Before Recording:**
- Circular button with camera icon
- Consistent styling with audio button

**During Recording:**
- **Live Camera Preview**: Real-time video feed in rounded container
- **Recording Overlay**: Red border with glow effects indicating active recording
- **Professional Layout**: Clean, modern camera interface
- **Stop Button**: Matching audio recording style

**After Recording:**
- **Video Playbook Widget**:
  - Embedded video player with aspect ratio preservation
  - Play/pause controls with visual state feedback
  - Professional video player interface
  - Delete functionality with state cleanup

#### **Completion Action**
- **Enhanced Complete Button**: 
  - White glossy gradient with shadow effects
  - "Complete" text with checkmark icon
  - Logs comprehensive data from both screens
  - Shows success notification with professional styling

</details>

---

## 📊 Data Flow & State Management

### 🔄 **Riverpod State Architecture**

```mermaid
graph TB
    A[App Launch] --> B[ProviderScope]
    B --> C[Experience Screen]
    C --> D[Experience Provider]
    D --> E[API Service]
    E --> F[Experience Models]
    
    C --> G[Onboarding Provider]
    G --> H[OnboardingState]
    H --> I[Selected IDs]
    H --> J[Experience Note]
    H --> K[Question Text]
    H --> L[Audio File]
    H --> M[Video File]
    
    C --> N[Question Screen]
    N --> G
    N --> O[Recording Controllers]
    O --> P[Audio/Video Files]
    P --> G
```

### 💾 **State Persistence**
- **Cross-Screen Data**: All user inputs persist when navigating between screens
- **Recording State**: Audio and video files maintained in provider state
- **Form Data**: Text inputs and selections automatically saved
- **Error Recovery**: Robust error handling with state cleanup

---

## 🏗️ App Architecture

### 📁 **Project Structure**
```
lib/
├── main.dart                 # App entry point
├── app_theme.dart           # Centralized theme configuration
├── models/
│   └── experience.dart      # Data models with JSON serialization
├── providers/
│   ├── experience_provider.dart    # API data management
│   └── onboarding_provider.dart   # User state management
├── services/
│   └── api_service.dart     # HTTP client and API integration
├── screens/
│   ├── experience_screen.dart      # Experience selection interface
│   └── question_screen.dart        # Recording and text input interface
└── widgets/
    └── experience_card.dart # Reusable experience card component
```

### 🔌 **API Integration**
- **Base URL**: `https://staging.chamberofsecrets.8club.co/v1/`
- **Endpoint**: `GET /experiences?active=true`
- **Response Format**: JSON with nested experience data
- **Error Handling**: Comprehensive error states with user feedback

### 🎨 **Custom UI Components**
- **DiagonalWavesPainter**: Custom painter for animated background waves
- **ExperienceCard**: Expandable cards with detailed information display
- **RecordButton**: Professional recording interface components
- **WaveformWidget**: Interactive audio visualization component
- **VideoPlayerWidget**: Professional video playback interface

---

## 🚀 Getting Started

### 📋 **Prerequisites**
- Flutter SDK 3.7.2 or higher
- Dart SDK compatible with Flutter version
- Android Studio / Xcode for mobile development
- Device with camera and microphone capabilities

### ⚙️ **Installation**

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd eight_club
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure permissions** (Already included)
   - Camera and microphone permissions configured for Android/iOS
   - Internet permissions for API calls

4. **Run the application**
   ```bash
   flutter run
   ```

### 🔧 **Platform-Specific Setup**

#### Android
- Minimum SDK: 21
- Target SDK: 34
- Permissions: CAMERA, RECORD_AUDIO, INTERNET

#### iOS
- Minimum iOS: 12.0
- Permissions: NSCameraUsageDescription, NSMicrophoneUsageDescription

---

## 🛠️ Technology Stack

### 🎯 **Core Framework**
- **Flutter 3.7.2**: Cross-platform UI framework
- **Dart**: Programming language

### 📦 **Key Dependencies**
| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_riverpod` | ^3.0.3 | State management |
| `dio` | ^5.3.3 | HTTP client for API calls |
| `audio_waveforms` | ^1.0.5 | Audio recording with waveform visualization |
| `record` | ^5.0.0 | Audio recording functionality |
| `camera` | ^0.10.5+2 | Video recording capabilities |
| `video_player` | ^2.7.2 | Video playback interface |
| `permission_handler` | ^11.3.0 | Runtime permissions management |
| `cached_network_image` | ^3.2.3 | Optimized image loading |
| `path_provider` | ^2.1.1 | File system access |

### 🎨 **UI/UX Features**
- **Custom Animations**: Smooth transitions and micro-interactions
- **Responsive Design**: Adaptive layouts for different screen sizes
- **Accessibility**: Screen reader support and semantic labels
- **Performance Optimized**: Efficient rendering and memory management

---

## 📊 Performance Features

### ⚡ **Optimization Techniques**
- **Lazy Loading**: Efficient image loading with caching
- **State Optimization**: Minimal rebuilds with Riverpod
- **Memory Management**: Proper disposal of controllers and resources
- **Smooth Animations**: 60fps animations with optimized painters

### 📱 **Platform Features**
- **Cross-Platform**: Single codebase for Android and iOS
- **Native Performance**: Platform-specific optimizations
- **Hardware Integration**: Camera, microphone, and storage access
- **Responsive UI**: Adaptive layouts and animations

---

## 🔒 Privacy & Security

### 🛡️ **Data Handling**
- **Local Storage**: Recordings stored locally on device
- **Secure API**: HTTPS endpoints with proper error handling
- **Permission Management**: Granular permission requests
- **Data Cleanup**: Proper resource disposal and cleanup

---

## 🎯 Future Enhancements

### 🚀 **Planned Features**
- [ ] Cloud storage integration for recordings
- [ ] Advanced video editing capabilities
- [ ] Multi-language support
- [ ] Offline functionality
- [ ] Advanced analytics dashboard
- [ ] Social sharing capabilities

---

<div align="center">

**Built with ❤️ using Flutter**

*Experience the future of host onboarding with Eight Club*

</div>
