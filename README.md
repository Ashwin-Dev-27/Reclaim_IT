<div align="center">

# 🔎 ReclaimIt 
**A Next-Gen Lost & Found Ecosystem**

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![GetX](https://img.shields.io/badge/GetX-FF2D55?style=for-the-badge&logo=flutter&logoColor=white)](https://pub.dev/packages/get)
[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com/)
[![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)](https://supabase.com/)

*Connecting people who have lost their belongings with the kind individuals who have found them, making the recovery process as seamless as possible.*

</div>

---

## ✨ Features

- **🔐 User Authentication:** Secure authentication using Firebase Auth (supports Email/Password and Google Sign-In).
- **📝 Post Lost/Found Items:** Users can instantly report lost items or list items they've found with images and descriptions.
- **💬 Real-Time Chat:** A built-in messaging system to allow finders and losers to communicate directly to coordinate returning the item safely.
- **📍 Location Based:** Integrates with `geolocator` to precisely tag where an item was lost or found.
- **🔔 Push Notifications:** Real-time push notifications so you never miss a critical update on your lost item.
- **⚡ State Management & Routing:** Powered by **GetX** for blazing fast, reliable state management, dependency injection, and clean routing.
- **🗄️ Backend Infrastructure:** Uses **Supabase** as the primary database for fast, reliable, and scalable data storage.

---

## 🚀 How It Works

1. **Sign Up / Login:** Authenticate using your email or Google account.
2. **Report an Item:** If you lost something, provide a description, image, and location. If you found something, do the exact same!
3. **Match & Communicate:** Browse through listings. If you recognize your item, use the built-in encrypted chat to contact the finder safely.

---

## 🛠️ Getting Started

To run the project locally on your machine:

1. Make sure you have [Flutter](https://flutter.dev/docs/get-started/install) installed.
2. Clone this repository to your local machine.
3. Run `flutter pub get` in your terminal to install all necessary dependencies.
4. Set up your Firebase and Supabase projects, and ensure your configuration files are placed in the correct directories (e.g., `google-services.json` for Android).
5. Run the app: `flutter run`.

---

## 🔮 Future Enhancements (Roadmap)

We are constantly looking to improve **ReclaimIt**. Here are some features planned for the future:

- [ ] **AI Image Matching (Auto-Match):** When a user uploads a picture of a lost item, run an image similarity algorithm to automatically suggest matching "found" items in the database.
- [ ] **Identity Verification & Security:** Implement a feature where the "Finder" can set a secret question that the "Loser" must answer before the chat is unlocked, preventing fraudulent claims.
- [ ] **Map Clustering:** Create an interactive Map View where users can see pins of where items were lost/found, with clustering to cleanly display high-density areas.
- [ ] **Social Media "Share" Button:** A feature to generate a beautiful image of the lost item with a deep-link to the app to easily share on local community groups or social media.

---
<div align="center">
Made with ❤️ by Ashwin
</div>
