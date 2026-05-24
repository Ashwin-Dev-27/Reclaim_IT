# ReclaimIt

**ReclaimIt** is a comprehensive, mobile-first Lost & Found application built with Flutter. Our mission is to connect people who have lost their belongings with the kind individuals who have found them, making the recovery process as seamless as possible.

## Features

- **User Authentication:** Secure authentication using Firebase Auth (supports Email/Password and Google Sign-In).
- **Post Lost/Found Items:** Users can report lost items or list items they've found.
- **Real-Time Chat:** A built-in messaging system to allow finders and losers to communicate directly to coordinate returning the item.
- **Location Based:** Integrates with `geolocator` to tag where an item was lost or found.
- **Notifications:** Real-time push notifications so you never miss an update on your lost item.
- **State Management & Routing:** Powered by **GetX** for blazing fast, reliable state management, dependency injection, and routing.
- **Backend Infrastructure:** Uses Supabase as the primary database for fast, reliable, and scalable data storage.

## How It Works

1. **Sign Up / Login:** Authenticate using your email or Google account.
2. **Report an Item:** If you lost something, provide a description, image, and location. If you found something, do the same.
3. **Match & Communicate:** Browse through listings. If you recognize your item, use the built-in chat to contact the finder safely.

## Getting Started

To run the project locally:

1. Make sure you have [Flutter](https://flutter.dev/docs/get-started/install) installed.
2. Clone this repository.
3. Run `flutter pub get` to install all necessary dependencies.
4. Set up your Firebase and Supabase projects, and ensure your configuration files are placed in the correct directories (e.g., `google-services.json` for Android).
5. Run the app: `flutter run`.

## Future Enhancements

We are constantly looking to improve **ReclaimIt**. Here are some features planned for the future:

1. **AI Image Matching (Auto-Match):** When a user uploads a picture of a lost item, run an image similarity algorithm to automatically suggest matching "found" items in the database.
2. **Identity Verification & Security:** Implement a feature where the "Finder" can set a secret question that the "Loser" must answer before the chat is unlocked, preventing fraudulent claims.
3. **Map Clustering:** Create a Map View where users can see pins of where items were lost/found, with clustering to cleanly display high-density areas.
4. **Social Media "Share" Button:** A feature to generate a beautiful image of the lost item with a deep-link to the app to easily share on local community groups or social media.
