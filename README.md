# MoodScape AI

**Transform your emotions into art and discover places that match your mood.**

MoodScape AI is an innovative iOS app that combines creative expression through drawing with AI-powered mood analysis. It provides personalized place recommendations using dynamic content mappings managed by Storyblok CMS and a mock API for place data.

---

<img src="images/1.png" alt="Alt text" width="200"/> <img src="images/2.png" alt="Alt text" width="200"/> <img src="images/3.png" alt="Alt text" width="200"/>

<img src="images/4.png" alt="Alt text" width="200"/> <img src="images/6.png" alt="Alt text" width="200"/> <img src="images/9.png" alt="Alt text" width="200"/>

## Core Features

*   **Mood Drawing Canvas**: An intuitive interface with advanced tools for freeform drawing to express your emotions.
*   **AI-Powered Mood Analysis**: The app recognizes 14 moods (like Happy, Calm, and Creative) from your drawings, complete with confidence scores and visual indicators.
*   **Smart Place Recommendations**: Get mood-based suggestions for cafes, parks, libraries, and more, with categories dynamically fetched from Storyblok.
*   **Favorites & Offline Support**: Save your favorite places for later and get recommendations even when you're offline, thanks to a local data fallback.
*   **Comprehensive History & Profile**: Track your mood journey over time and customize your experience with multi-language support and theme settings.

---

## How to Use

MoodScape AI is designed to guide you from creative expression to personalized discovery in a few simple steps.

1.  **Express Your Mood** (`Draw` Tab)
    *   Navigate to the **Draw** tab, which features a blank canvas.
    *   Use the intuitive toolbar to select colors and brush sizes, and draw whatever comes to mind.
    *   Once your creation is complete, tap the analyze button (magnifying glass) to submit it to the AI for analysis.

2.  **View Your Analysis & Recommendations**
    *   Instantly after analysis, your current mood (e.g., "Creative") will appear on the **Draw** screen, along with a few initial "Places to Visit" tailored to that feeling.
    *   For a deeper dive, tap "View Details" to explore your "Mood Journey," which includes your emotional fingerprint, triggers, and suggested actions.
    *   Tap "View All" to see a comprehensive list of all recommended places for your current mood, which you can then filter and sort.

3.  **Explore Your City** (`Explore` Tab)
    *   Switch to the **Explore** tab for a broader discovery experience.
    *   Here, you can browse all places on an interactive map or filter by different moods ("Excited," "Stressed," etc.) or by place types like Cafe, Park, or Library.

4.  **Reflect on Your Journey** (`History` & `Me` Tabs)
    *   Visit the **History** tab to see a calendar and a chronological list of your past drawings and their associated moods.
    *   Tap on any entry to view the drawing details.
    *   Go to the **Me** tab to see your profile, view your stats (like total mood records), and access your saved creations and places.

---

## Technical Architecture

*   **Frontend**: Built entirely with SwiftUI and the Combine framework, following an MVVM architecture.
*   **Content Management**: Integrates with **Storyblok CMS** via a live API to dynamically fetch mood-to-category mappings. This allows content to be updated without changing the app code.
*   **Data & Services**: Uses a **mock API** for place data (simulating Google Places) and mock coordinates for location services to ensure a consistent demo experience.
*   **AI Engine**: A custom `MoodAnalysisEngine` analyzes drawing patterns, colors, and stroke characteristics to determine the user's emotional state.

---

## Getting Started

### Prerequisites

*   iOS 17.0+
*   Xcode 15.0+
*   A Storyblok account and space token.

### Installation

1.  **Clone the repository**:
    ```
    git clone https://github.com/your-username/moodscape-ai.git
    cd moodscape-ai
    ```
2.  **Open the project in Xcode**:
    ```
    open MoodScape.xcodeproj
    ```
3.  **Configure your API token**:
    *   In the project navigator, find and open the `Secrets.swift` file.
    *   Add your Storyblok access token to the `storyblokAccessToken` constant.
4.  **Build and run** the project on a simulator or a physical device.

---

## License

This project is licensed under the MIT License. See the `LICENSE` file for details.

