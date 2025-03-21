# HauteVision Project Setup Instructions

This document provides instructions for setting up the HauteVision project after the reorganization of the folder structure.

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

## Setup Process

Follow these steps to set up the project:

### 1. Run the Update Project Script

This script will create a backup of your Xcode project file and provide instructions for updating the project structure in Xcode.

```bash
./update_project.sh
```

### 2. Follow the Manual Steps in Xcode

After running the script, follow the manual steps provided in the output to update your Xcode project structure.

### 3. Fix Import Errors (if needed)

If you encounter import errors after updating the project structure, you can run the fix imports script:

```bash
./fix_imports.sh
```

### 4. Build and Test

Build the project in Xcode (Cmd+B) to check for any remaining errors. Fix any errors manually if needed.

## Detailed Xcode Setup Guide

For more detailed instructions on setting up the project in Xcode, see the [Xcode Setup Guide](XCODE_SETUP.md).

## Troubleshooting

If you encounter any issues during the setup process, try the following:

1. Clean the build folder in Xcode (Option+Cmd+Shift+K)
2. Close and reopen Xcode
3. Delete the derived data folder:
   ```bash
   rm -rf ~/Library/Developer/Xcode/DerivedData/HauteVision-*
   ```
4. Build the project again

## Original Files Backup

The original files have been moved to the `HauteVision/Backup` folder. You can reference them if needed, but they should not be included in the build. 