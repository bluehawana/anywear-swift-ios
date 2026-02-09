# anywear - AI-Powered Photo Studio

## Transform Your Photos with AI

anywear is a comprehensive photo editing platform that leverages AI to help you create stunning visual content. Originally designed as a fashion styling app, anywear has been completely redesigned to compete with industry leaders like Fotor while adding unique product visualization capabilities.

## Key Features

### 🎨 Template-Based Editing
- Professionally designed templates for various use cases
- Categories: Fashion & Style, Social Media, Business, Creative, Product Visualization
- One-tap application for instant results

### 💬 Intelligent Prompts
- Create custom prompts for unique AI-generated images
- Access popular prompts inspired by the gpt4o-image-prompts repository
- Build upon community-shared ideas through the Nanobanana system

### 👥 Product Visualization
- **Unique Feature**: Visualize products from promotional emails on yourself
- Perfect for customers who receive marketing emails from brands like GANT
- See how downcoats, leisure suits, jeans, and other apparel would look on you

### 🌐 Nanobanana Community Hub
- Share your own creative prompts with the community
- Discover and try prompts created by other users
- Collaborative environment for creative inspiration

### 🔓 Free Advanced Features
- All core editing capabilities available without subscription
- Premium features with reasonable limits for free users
- No paywalls for essential functionality

## User Stories

### Story 1: Template-Based Creation
As a casual user who wants quick results, I want to select from professionally designed templates, so that I can create polished images without design expertise.

### Story 2: Popular Prompt Generation
As a creative user seeking inspiration, I want to explore trending prompts from community, so that I can discover new creative possibilities.

### Story 3: Custom Prompt Creation
As an experienced user with specific vision, I want to create images using my own prompts, so that I can achieve unique and personalized results.

### Story 4: Nanobanana Mutual Prompts
As a collaborative creator, I want to engage with the Nanobanana prompt system, so that I can contribute to and benefit from community creativity.

### Story 5: Advanced Features Without Pro Membership
As a budget-conscious user, I want to access advanced editing tools, so that I don't need to pay for premium features.

## Special Feature: Email Product Visualization

Have you ever received a promotional email from your favorite brand and wondered how their latest coat, suit, or pair of jeans would look on you? With anywear's unique product visualization feature:

1. Receive a promotional email (like from GANT)
2. Copy the product information from the email
3. Open anywear and paste the content
4. Take or upload a photo of yourself
5. See yourself wearing the promoted product in seconds!

This feature solves a common customer pain point and sets anywear apart from competitors.

## Getting Started

### Prerequisites
- iOS 14.0 or later
- Google Gemini API key (free from aistudio.google.com)

### Installation
1. Clone the repository
2. Run `pod install` to install dependencies
3. Open `anywear.xcworkspace` in Xcode
4. Add your Google Gemini API key in Settings
5. Build and run the app

### API Keys
- **Google Gemini**: Required for AI image generation (get free key at aistudio.google.com)
- **Open-Meteo**: For weather data (free, no API key required)

## Architecture

The app follows a clean MVVM architecture with the following key components:

### Models
- `Template`: Pre-designed editing templates
- `Prompt`: Custom and community-shared prompts
- `Product`: Product information parsed from promotional emails
- `CommunityPrompt`: Shared prompts in the Nanobanana system

### Services
- `TemplateService`: Manages template operations
- `PromptService`: Handles prompt creation and management
- `ProductVisualizationService`: Specialized service for product visualization
- `GeminiService`: Google Gemini API integration

### Repositories
- `TemplateRepository`: Template data storage
- `PromptRepository`: Prompt data storage

### Views
- `MainTabView`: Central navigation hub
- `HomeView`: Entry point with featured content
- `TemplateGalleryView`: Browse and select templates
- `PromptListView`: Manage custom and community prompts
- `CommunityHubView`: Nanobanana community interface
- `ProductVisualizationView`: Specialized product visualization interface

## Contributing

We welcome contributions to enhance the anywear platform. Whether it's adding new templates, improving the prompt system, or expanding product visualization capabilities, your input is valuable.

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Powered by Google Gemini AI
- Weather data provided by Open-Meteo
- UI components built with SwiftUI
- Image handling with Kingfisher
- Auto-layout with SnapKit

---

*Transform your photos, unlock your creativity, and visualize your next purchase with anywear.*