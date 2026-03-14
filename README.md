# MoodScape AI

**Transform your emotions into art and discover places that match your mood.**

MoodScape AI is a gamified location-discovery iOS app that replaces the traditional search bar with creative expression. By combining sketch-based input with AI-powered user intent analysis, the app translates a user’s drawing into hyper-personalized place recommendations. Venue data is dynamically managed via Storyblok CMS and a mock API.

---

<img src="images/1.png" alt="Alt text" width="200"/> <img src="images/2.png" alt="Alt text" width="200"/> <img src="images/3.png" alt="Alt text" width="200"/>

<img src="images/4.png" alt="Alt text" width="200"/> <img src="images/6.png" alt="Alt text" width="200"/> <img src="images/9.png" alt="Alt text" width="200"/>

## Core Features

*   **Sketch-to-Search Canvas**: An intuitive interface with advanced freeform drawing tools that lets users sketch their current vibe or desired atmosphere instead of typing keywords.
*   **AI User Intent Analysis**: The app evaluates drawings to recognize 14 distinct user states (e.g., Energetic, Chill, Creative). [Note: The underlying LLM architecture includes strict brand-safety guardrails to gracefully handle edge-case inputs without generating PR liabilities.]
*   **Smart Venue Recommendations**: Delivers highly personalized, context-aware suggestions for cafes, parks, arcades, and libraries, dynamically fetched from Storyblok.
*   **Favorites & Offline Support**: Save favorite venues for later and access localized recommendations even without a network connection.
*   **Activity History**: Gamifies the user experience by tracking discovery journeys over time.

---

## How to Use

MoodScape AI is designed to guide you from a blank canvas to a real-world destination in seconds.

1.  **Sketch Your Vibe** (`Draw` Tab)
    *   Navigate to the **Draw** tab, which features a blank canvas.
    *   Use the intuitive toolbar to select colors and brush sizes, and draw whatever comes to mind.
    *   Once your creation is complete, tap the analyze button (magnifying glass) to submit it to the AI for analysis.

2.  **View Your Analysis & Recommendations**
    *   Instantly after analysis, your current mood (e.g., "Creative") will appear on the **Draw** screen, along with a few initial "Places to Visit" tailored to that specific vibe.
    *   For a deeper dive, tap "View Details" to explore your "Lifestyle Breakdown" which replaces standard search filters with a fun, engaging aesthetic profile and suggested activity types.
    *   Tap "View All" to explore a comprehensive, filterable list of recommended venues.

3.  **Explore Your City** (`Explore` Tab)
    *   Switch to the **Explore** tab for a broader discovery experience.
    *   Here, you can browse all places on an interactive map or filter by different vibes ("Excited," "Stressed," etc.) or by categories like Cafe, Park, or Library.

4.  **Track Your History** (`History` & `Me` Tabs)
    *   Visit the **History** tab to view a calendar of your past sketches and venue discoveries, acting as a visual diary of your city explorations.
    *   Tap on any entry to view the drawing details.
    *   Go to the **Me** tab to manage your profile, view engagement stats, and organize your saved locations.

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

