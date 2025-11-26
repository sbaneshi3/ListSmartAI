# ListSmartAI - Smart Grocery Shopping App

ListSmartAI is a modern iOS grocery list management app built with SwiftUI that helps users track purchases, compare item prices across multiple stores, and visualize historical spending data. The app encourages cost-saving habits and brings community-driven price comparison insights.

## Features

### Core Features

1. **User Authentication**
   - Apple Sign In integration
   - Secure user data management

2. **Grocery List Management**
   - Create, edit, and delete multiple grocery lists
   - Separate "My List" and "Future Buy" tabs
   - Autocomplete suggestions for common grocery items
   - Real-time collaboration with multiple users

3. **Store Management**
   - Create and manage store profiles
   - Store-specific favorite items
   - Location-based store organization

4. **Shopping Sessions**
   - Start/stop shopping sessions with timer
   - Multiple item completion methods:
     - Manual price entry
     - Photo capture
     - Vision framework recognition
   - Session summary and statistics

5. **Price Comparison**
   - Historical price tracking
   - Community price sharing (anonymous)
   - Store-specific price comparisons
   - Price per unit calculations

6. **Post-Shopping Features**
   - Session summaries with spending analysis
   - Move pending items to future lists
   - Historical shopping data
   - Export functionality

## Technical Architecture

### Framework & Dependencies
- **SwiftUI** - Modern declarative UI framework
- **Firebase** - Backend services (Authentication, Firestore, Storage)
- **Combine** - Reactive programming
- **Vision Framework** - Image recognition for items
- **PhotosUI** - Image picker integration
- **AuthenticationServices** - Apple Sign In

### Project Structure
```
ListSmartAI/
├── Models/                 # Data models
│   ├── User.swift
│   ├── GroceryItem.swift
│   ├── GroceryList.swift
│   ├── Store.swift
│   ├── ShoppingSession.swift
│   └── PriceHistory.swift
├── Views/                  # SwiftUI views
│   ├── AuthenticationView.swift
│   ├── HomeView.swift
│   ├── GroceryListView.swift
│   ├── StoreListView.swift
│   ├── ShoppingSessionView.swift
│   ├── HistoryView.swift
│   └── SettingsView.swift
├── ViewModels/            # MVVM view models
│   ├── AuthViewModel.swift
│   ├── GroceryListViewModel.swift
│   ├── StoreViewModel.swift
│   ├── SessionViewModel.swift
│   └── HistoryViewModel.swift
├── Utilities/             # Helper files
│   └── Constants.swift
└── Resources/             # Assets and localization
```

## Installation & Setup

### Prerequisites
- Xcode 15.0+
- iOS 17.0+
- Firebase project setup
- Apple Developer Account (for Apple Sign In)

### Setup Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/ListSmartAI.git
   cd ListSmartAI
   ```

2. **Firebase Configuration**
   - Create a new Firebase project
   - Enable Authentication (Apple provider)
   - Enable Firestore Database
   - Enable Storage (for images)
   - Download `GoogleService-Info.plist` and add to project

3. **Apple Sign In Setup**
   - Configure Apple Sign In capability in Xcode
   - Add your app's bundle identifier to Firebase

4. **Build and Run**
   - Open `ListSmartAI.xcodeproj` in Xcode
   - Select your development team
   - Build and run on device or simulator

## Usage Guide

### Getting Started
1. **Sign In**: Use Apple Sign In to create your account
2. **Add Stores**: Create your favorite grocery stores
3. **Create Lists**: Start your first grocery list
4. **Add Items**: Use autocomplete for quick item entry
5. **Start Shopping**: Begin a shopping session when at the store

### Shopping Workflow
1. **Prepare List**: Add items to "My List" or "Future Buy"
2. **Start Session**: Tap "Start Shopping" when at the store
3. **Complete Items**: Use photo, manual entry, or vision recognition
4. **Finish Shopping**: End session and review summary
5. **Move Pending**: Move unpurchased items to future lists

### Advanced Features
- **Price Tracking**: Enter prices to build historical data
- **Community Sharing**: Share anonymous price data with other users
- **Store Favorites**: Save frequently purchased items per store
- **Session History**: Review past shopping sessions and spending

## Data Privacy

- User data is stored securely in Firebase
- Price sharing is anonymous and opt-in
- Apple Sign In ensures user privacy
- No personal data is shared without consent

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Future Enhancements

- AI-powered item suggestions
- Real-time collaborative shopping
- Budget tracking integration
- Push notifications for deals
- Barcode scanning
- Recipe integration
- Meal planning features

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For support, email support@listsmartai.com or create an issue in this repository.

## Acknowledgments

- Firebase for backend services
- Apple for SwiftUI and Vision frameworks
- Community contributors and beta testers 