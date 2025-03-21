# Xcode Project Setup Guide

This guide will help you set up the HauteVision project in Xcode after the reorganization of the folder structure.

## Project Structure

The project has been reorganized into a more modular structure:

```
HauteVision/
├── ContentView.swift           # Main app view
├── HauteVisionApp.swift        # App entry point
├── GoogleService-Info.plist    # Firebase configuration
├── Models/                     # Data models
├── Views/                      # UI components organized by feature
│   ├── Auth/                   # Authentication-related views
│   ├── Admin/                  # Doctor/admin dashboard views
│   ├── Patient/                # Patient-facing views
│   └── Conditions/             # Eye condition-specific views
├── ViewModels/                 # Business logic and data handling
├── Components/                 # Reusable UI components
└── Utils/                      # Helper functions and utilities
```

## Setup Instructions

### 1. Open the Project in Xcode

Open `HauteVision.xcodeproj` in Xcode.

### 2. Add the New Folder Structure

1. In the Project Navigator (left sidebar), right-click on the HauteVision folder
2. Select "Add Files to 'HauteVision'..."
3. Navigate to the HauteVision folder
4. Select the following folders:
   - Models
   - Views
   - ViewModels
   - Components
   - Utils
5. Make sure "Create groups" is selected (NOT "Create folder references")
6. Make sure "Add to targets: HauteVision" is checked
7. Click "Add"

### 3. Remove References to Original Files (Optional)

If you see duplicate files in your project (the original files and the ones in the new folder structure), you can remove the references to the original files:

1. Select the original file in the Project Navigator
2. Press Delete
3. In the dialog that appears, select "Remove Reference" (NOT "Move to Trash")

### 4. Update Build Settings

1. Select the HauteVision project in the Project Navigator
2. Select the HauteVision target
3. Go to the "Build Settings" tab
4. Search for "Import Paths"
5. Add the following paths:
   - $(SRCROOT)/HauteVision

### 5. Build and Test

1. Build the project (Cmd+B) to check for any errors
2. Fix any import errors by updating import statements in files
3. Run the app to make sure everything works correctly

## Common Issues and Solutions

### Import Errors

If you encounter import errors, make sure the file is included in the target:

1. Select the file in the Project Navigator
2. Open the File Inspector (right sidebar)
3. Under "Target Membership", make sure "HauteVision" is checked

### File Not Found Errors

If you encounter "file not found" errors, try updating the import statement:

```swift
// Instead of
import Models.User

// Use
import Foundation
```

### Build Errors

If you encounter build errors, try cleaning the build folder:

1. Hold Option (⌥) and click on the "Product" menu
2. Select "Clean Build Folder..."
3. Build the project again 