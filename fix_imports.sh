#!/bin/bash

# Script to fix import errors in HauteVision project

echo "Fixing import errors in HauteVision project..."

# Navigate to the project directory
cd "$(dirname "$0")"

# Function to update imports in a file
update_imports() {
    local file=$1
    echo "Updating imports in $file..."
    
    # Remove module-style imports
    sed -i '' 's/import Models\.[A-Za-z0-9]*//g' "$file"
    sed -i '' 's/import Views\.[A-Za-z0-9]*//g' "$file"
    sed -i '' 's/import ViewModels\.[A-Za-z0-9]*//g' "$file"
    sed -i '' 's/import Components\.[A-Za-z0-9]*//g' "$file"
    sed -i '' 's/import Utils\.[A-Za-z0-9]*//g' "$file"
    
    # Add necessary imports
    if grep -q "AuthViewModel" "$file" && ! grep -q "import AuthViewModel" "$file"; then
        sed -i '' '1s/^/import Foundation\n/' "$file"
    fi
    
    # Clean up empty lines
    sed -i '' '/^$/d' "$file"
}

# Find all Swift files and update imports
find HauteVision -name "*.swift" -type f | while read file; do
    update_imports "$file"
done

echo "Import fixes completed. Please build the project in Xcode to check for any remaining errors." 