# 📱 **Hotspot Host Onboarding App - User Guide**

Welcome to the **Hotspot Host Onboarding** Flutter app! This guide will walk you through how to use the application step by step.

---

## 🚀 **Getting Started**

### **What is this app?**
This app is designed for onboarding hotspot hosts through a simple two-screen process where you can:
- Select experiences you're interested in
- Add personal notes
- Answer questions with text, audio, or video responses

### **Requirements**
- Android device with SDK 23+ or iOS device
- Internet connection for loading experience images
- Microphone permission (for audio recording)
- Camera permission (for video recording)

---

## 📋 **Step-by-Step Usage**

### **Screen 1: Experience Selection**

When you open the app, you'll see the **"Select Experiences"** screen with:

#### **🎯 Experience Grid**
- A **2-column grid** displaying different experience options
- Each card shows:
  - **Background image** of the experience
  - **Experience name** at the bottom
  - **Purple border** when selected

#### **📱 How to Select Experiences:**
1. **Tap any card** to select/deselect it
2. **Selected cards** will have:
   - Colored image (no grayscale filter)
   - Purple border (`#7C5CFF`)
3. **Unselected cards** will appear:
   - Grayscaled out
   - No border
4. You can select **multiple experiences** at once

#### **📝 Add Notes (Optional)**
- Below the grid, there's a **text field** with placeholder "Add a note (optional)"
- **Character limit:** 250 characters
- **Lines:** Up to 3 lines
- Use this to add any additional thoughts about your experience preferences

#### **➡️ Continue**
- Tap the **"Next"** button to proceed
- The app will log your selections to the console
- You'll be navigated to the Question screen

---

### **Screen 2: Question Response**

The second screen allows you to provide detailed responses using multiple formats:

#### **✏️ Text Response**
- **Large text field** at the top of the screen
- **Character limit:** 600 characters
- **Lines:** Up to 4 lines
- Type your detailed answer or thoughts

#### **🎙️ Audio Recording**
1. **Tap the microphone button** (circular purple button with mic icon)
2. **Recording starts** - you'll see:
   - A red recording interface with live waveform
   - Real-time audio visualization while recording
   - A "Stop Recording" button
3. **Tap "Stop Recording"** when finished
4. **After recording:**
   - Microphone button disappears
   - **Interactive waveform widget** appears with:
     - Visual waveform of your recording
     - **Play/Pause button** to listen to your recording
     - **Delete button** to remove the recording
5. **To play audio:** Tap the play button in the waveform widget
6. **To delete:** Tap the red delete icon
   - Waveform disappears
   - Microphone button returns

#### **🎥 Video Recording**
1. **Tap the video camera button** (circular purple button with camera icon)
2. **Recording starts** immediately
3. **After recording:**
   - Camera button disappears
   - **Thumbnail widget** appears showing "Thumbnail"
   - **Red delete button** appears next to it
4. **To delete:** Tap the red delete icon
   - Thumbnail disappears
   - Camera button returns

#### **🎯 Recording Tips:**
- You can record **both audio AND video** for the same question
- **Delete and re-record** as many times as needed
- Only the **latest recordings** are saved

#### **✅ Submit Response**
- Tap the **"Next"** button when finished
- The app will log all your data:
  - Text answer
  - Audio file path (if recorded)
  - Video file path (if recorded)

---

## 🎨 **App Design Features**

### **Visual Theme**
- **Dark theme** with modern, minimal design
- **Deep black background** (`#0E0E0E`)
- **Purple accent color** (`#7C5CFF`)
- **White text** for readability

### **Typography**
- **Headings:** Poppins font, 18-20sp, Semi-bold
- **Body text:** Inter font, 14-16sp, Regular
- **Buttons:** Inter font, 14sp, Semi-bold

### **Interactive Elements**
- **Cards:** Sharp edges with image backgrounds
- **Text fields:** Rectangular with white borders and character counters
- **Buttons:** Full-width with rounded corners and purple background
- **Record buttons:** Circular with white icons on purple background

---

## 🔧 **Troubleshooting**

### **Images Not Loading**
- **Check internet connection**
- **Wait for loading** - circular progress indicator will show
- **Error icon** appears if image fails to load completely

### **Recording Issues**
- **Grant permissions** for microphone and camera when prompted
- **Ensure device has sufficient storage** for media files
- **Try recording again** if the first attempt fails

### **Navigation Issues**
- Use **device back button** to return to previous screen
- **Restart app** if navigation becomes unresponsive

---

## 📊 **Data Collection**

### **What Data is Collected?**
The app logs the following information to the console:

**Experience Screen:**
```
{
  'selected_experiences': [1, 3, 5],  // IDs of selected experiences
  'experience_note': 'Your note text here'
}
```

**Question Screen:**
```
{
  'text_answer': 'Your text response here',
  'audio_file': '/path/to/audio.m4a',
  'video_file': '/path/to/video.mp4'
}
```

### **Privacy Note**
- All data is currently **logged locally** to the app console
- **No data is sent to external servers** in this MVP version
- Media files are stored **locally on your device**

---

## ✨ **Features Summary**

### **✅ What You Can Do:**
- ✅ Browse and select multiple experiences from a visual grid
- ✅ Add personal notes about your preferences
- ✅ Provide text responses to questions
- ✅ Record audio responses with visual feedback
- ✅ Record video responses with visual feedback
- ✅ Delete and re-record media as needed
- ✅ Navigate between screens seamlessly

### **🔮 Future Enhancements:**
- Real-time audio waveform visualization
- Video thumbnail preview
- Data synchronization with backend
- Additional question types
- Progress tracking across sessions

---

## 🆘 **Need Help?**

If you encounter any issues:
1. **Check your internet connection**
2. **Restart the application**
3. **Ensure all permissions are granted**
4. **Check device storage availability**

---

**📱 Enjoy using the Hotspot Host Onboarding app!**