# HauteVision

HauteVision is an iOS application for eye health monitoring and management.

## Project Structure

The project follows a modular architecture to improve maintainability and scalability:

```
HauteVision/
├── Models/              # Data models
├── Views/               # UI components organized by feature
│   ├── Auth/            # Authentication-related views
│   ├── Admin/           # Doctor/admin dashboard views
│   ├── Patient/         # Patient-facing views
│   └── Conditions/      # Eye condition-specific views
├── ViewModels/          # Business logic and data handling
├── Components/          # Reusable UI components
└── Utils/               # Helper functions and utilities
```

## Features

- User authentication (patients and doctors)
- Patient eye health tracking
- Doctor dashboard for patient management
- Access code generation for secure patient registration
- Multiple eye condition monitoring:
  - Keratoconus
  - Fuchs Dystrophy
  - Corneal Transplants

## Getting Started

1. Clone the repository
2. Open the project in Xcode
3. Install dependencies (if using CocoaPods or Swift Package Manager)
4. Build and run the application

## Firebase Configuration

The app uses Firebase for authentication and data storage. Make sure to:

1. Create a Firebase project
2. Add your iOS app to the Firebase project
3. Download the GoogleService-Info.plist file and add it to the project
4. Enable Authentication and Firestore in the Firebase console

## License

[Your license information here] 