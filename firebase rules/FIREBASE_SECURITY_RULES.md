# Firebase Security Rules Deployment Guide

## Background
You received an email from Firebase warning that your Firestore database's test mode is expiring in 2 days. This means all client requests to your database will be denied unless you implement proper security rules.

## What Are These Rules?
The `firestore.rules` file contains security rules that:
1. Allow users to read, update, and delete only their own user documents
2. Prevent unauthorized access to your database
3. Validate the data structure of user documents

## How to Deploy the Rules

### Option 1: Using Firebase Console (Easiest)
1. Go to the [Firebase Console](https://console.firebase.google.com/)
2. Select your project "HauteVision"
3. In the left sidebar, click on "Firestore Database"
4. Click on the "Rules" tab
5. Copy and paste the entire contents of the `firestore.rules` file into the rules editor
6. Click "Publish"

### Option 2: Using Firebase CLI (Recommended for Development)
1. Install Firebase CLI if you haven't already:
   ```
   npm install -g firebase-tools
   ```

2. Login to Firebase:
   ```
   firebase login
   ```

3. Navigate to your project directory:
   ```
   cd /Users/romibonomo/Documents/HauteVision
   ```

4. Initialize Firebase (if not already initialized):
   ```
   firebase init firestore
   ```
   - Select your project when prompted
   - When asked about rules file, use the default `firestore.rules`

5. Deploy the rules:
   ```
   firebase deploy --only firestore:rules
   ```

## Testing Your Rules
After deploying, your app should continue to work as before, but now with proper security. The rules ensure:
- Users can only access their own data
- The data structure is validated
- Unauthorized access is prevented

## Need Help?
If you encounter any issues, refer to the [Firebase Security Rules documentation](https://firebase.google.com/docs/firestore/security/get-started) or reach out for assistance. 