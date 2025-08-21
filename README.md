My Data Manager
A simple yet robust Flutter application designed to help users manage their personal data entries with real-time synchronization and secure authentication using Firebase.

🌟 Features
User Authentication: Secure user registration and login using Firebase Authentication.

Real-time Data Management: Add, edit, and delete data entries with instant updates powered by Firebase Realtime Database.

Personalized Data: Each user has their own dedicated space for managing data.

Local Data Storage: Utilizes shared_preferences for local data persistence (e.g., user email).

State Management: Efficient state management using the provider package.

🚀 Technologies Used
Flutter: Google's UI toolkit for building natively compiled applications for mobile, web, and desktop from a single codebase.

Firebase Core: The foundational Firebase SDK for Flutter.

Firebase Authentication: For user registration, login, and session management.

Firebase Realtime Database: A cloud-hosted NoSQL database that lets you store and sync data between your users in real-time.

shared_preferences: A Flutter plugin for reading and writing simple key-value pairs to persistent storage.

provider: A wrapper around InheritedWidget to make it easier to use and more reusable for state management.

cupertino_icons: A set of iOS-style icons.

flutter_lints: A package providing recommended lints for Flutter projects.

🛠️ Setup Instructions
Follow these steps to get the project up and running on your local machine.

Prerequisites
Flutter SDK: Ensure you have Flutter installed. You can check your installation with flutter doctor.

Node.js & npm: Firebase CLI requires Node.js and npm. Download them from nodejs.org.

Firebase CLI: Installed globally using npm.

npm install -g firebase-tools

PowerShell Execution Policy (Windows only): If you encounter script execution errors in PowerShell, run this in an Administrator PowerShell:

Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

Installation Steps
Clone the Repository:

git clone [repository_url] # Replace with your repository URL if hosted
cd My_Data_Manager

Install Flutter Dependencies:

flutter pub upgrade --major-versions
flutter clean
flutter pub get

Firebase Project Setup:

Go to the Firebase Console and create a new Firebase project.

Log in to Firebase CLI:

firebase login

Configure your Flutter project with Firebase:

flutterfire configure

Follow the prompts to select your Firebase project and enable desired platforms (Android, iOS, Web, macOS, Windows). Ensure you select the correct bundle IDs (e.g., com.example.my_data_manager for Android, com.example.myDataManager for iOS). If flutterfire configure fails to create an app (e.g., for iOS), you might need to manually create the app in the Firebase Console first, then re-run flutterfire configure.

Update main.dart: Ensure your lib/main.dart file initializes Firebase using the generated firebase_options.dart.

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:my_data_manager/firebase_options.dart'; // Ensure this path is correct

void main() async {
WidgetsFlutterBinding.ensureInitialized();
await Firebase.initializeApp(
options: DefaultFirebaseOptions.currentPlatform,
);
runApp(MyApp()); // Replace MyApp with your root widget if different
}

Set Firebase Realtime Database Rules:
In your Firebase Console, navigate to Realtime Database -> Rules. For development, you can set the rules to allow public read/write access:

{
"rules": {
".read": true,
".write": true
}
}

🚨 WARNING: These rules are insecure for production. Update them for proper authentication and authorization before deploying.

🚀 Usage
To run the application:

Open your preferred IDE (e.g., VS Code, Android Studio).

Select your desired device (e.g., Chrome for web, Android emulator for Android).

Run the application using the IDE's run button or from the terminal:

flutter run -d chrome # Or -d emulator_name

The app will then launch, allowing you to register, log in, and manage your data entries.

🤝 Contributing
Contributions are welcome! If you have suggestions for improvements or find a bug, please open an issue or submit a pull request.

📄 License
This project is licensed under the MIT License - see the LICENSE file for details.