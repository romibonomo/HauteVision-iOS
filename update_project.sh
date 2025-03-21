#!/bin/bash

# Script to update Xcode project structure for HauteVision

echo "Updating Xcode project structure for HauteVision..."

# Navigate to the project directory
cd "$(dirname "$0")"

# Create a backup of the project file
echo "Creating backup of project file..."
cp -r HauteVision.xcodeproj HauteVision.xcodeproj.backup

# Instructions for manual steps
echo ""
echo "=== MANUAL STEPS REQUIRED ==="
echo ""
echo "Please follow these steps in Xcode:"
echo ""
echo "1. Open HauteVision.xcodeproj in Xcode"
echo "2. In the Project Navigator (left sidebar), right-click on the HauteVision folder"
echo "3. Select 'Add Files to \"HauteVision\"...'"
echo "4. Navigate to the HauteVision folder"
echo "5. Select the following folders:"
echo "   - Models"
echo "   - Views"
echo "   - ViewModels"
echo "   - Components"
echo "   - Utils"
echo "6. Make sure 'Create groups' is selected (NOT 'Create folder references')"
echo "7. Make sure 'Add to targets: HauteVision' is checked"
echo "8. Click 'Add'"
echo "9. Build the project (Cmd+B) to check for any errors"
echo "10. Fix any import errors by updating import statements in files"
echo ""
echo "Note: You may need to remove references to the original files that are now in the Backup folder."
echo ""
echo "=== END OF MANUAL STEPS ==="

echo ""
echo "Script completed. Please follow the manual steps above to complete the process." 