# TikTok Clone Blueprint

## Overview

This document outlines the architecture and features of a TikTok clone app built with Flutter and Firebase. The app allows users to watch, upload, and interact with short videos, as well as chat with other users.

### Core Features

*   **Explore Page**: The main view of the app, where users can browse and search for long-form videos.
*   **Reels**: A dedicated section for watching short-form videos in a vertical, swipeable feed.
*   **Video Upload**: Users can upload their own videos with a preview and type selection (short/long).
*   **User Authentication**: Sign in with Google or email/password, with a clear sign-out option.
*   **User Profiles**: View user profiles with their uploaded videos and a message for when no videos are present.
*   **Likes and Comments**: Interact with videos by liking and commenting.
*   **Share**: Share videos with others.
*   **Real-time Chat**: Chat with other users in real time.
*   **Search**: Debounced search for long-form videos by title on the Explore page.

## Project Structure

```
lib
├── api
├── models
│   ├── comment.dart
│   ├── message.dart
│   ├── user_profile.dart
│   └── video.dart
├── pages
│   ├── auth
│   │   ├── login_page.dart
│   │   └── signup_page.dart
│   ├── chat_list_page.dart
│   ├── chat_page.dart
│   ├── explore_page.dart
│   ├── profile_page.dart
│   ├── reels_page.dart
│   └── video_upload_page.dart
├── services
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   └── storage_service.dart
├── utils
└── widgets
    ├── video_player_widget.dart
    └── video_thumbnail_widget.dart
```

## Authentication

*   **Firebase Authentication**: Handles user sign-up and sign-in.
*   **Google Sign-in**: Allows users to sign in with their Google accounts.
*   **Email/Password**: Traditional email and password authentication.

## Firestore Database

*   **`users`**: Stores user profile information.
*   **`videos`**: Contains video metadata, including URLs, titles, likes, and comments.
*   **`chats`**: Manages real-time chat messages between users.

## Video Handling

*   **`short`**: For short-form videos (e.g., < 60 seconds).
*   **`long`**: For long-form videos (e.g., > 60 seconds).

## Search Functionality

The Explore page features a debounced search functionality that filters long-form videos by title. This prevents excessive API calls and provides a smoother user experience. The search bar UI has been improved with a clear button and a more modern look.

## Real-time Chat

The chat feature is built with Firestore and allows for real-time messaging between users. The `sendMessage` and `getMessages` methods in `FirestoreService` handle the chat logic.

## User Experience (UX)

*   **Explore Page**: An enhanced UI with a dynamic grid, loading placeholders, a refined "no videos" message, and a debounced search bar for a more responsive and user-friendly experience.
*   **Reels**: A dedicated, full-screen, vertical-scrolling feed for short-form videos, providing an engaging and seamless viewing experience.
*   **Video Player**: Tap-to-play/pause functionality with a play/pause icon overlay.
*   **Video Upload**: An improved interface for uploading videos, including a video preview and type selection.
*   **Navigation**: An intuitive bottom navigation bar for easy access to different sections of the app.

## Bug Fixes

*   **`home_page.dart`**: Fixed a bug where the `userId` was static, causing issues when switching accounts.
*   **Like Functionality**: Improved error handling to prevent crashes and provide better user feedback.

## Code Style and Conventions

*   **Riverpod**: For state management, ensuring a clean and scalable architecture.
*   **Clean Architecture**: Separation of concerns with distinct layers for UI, services, and models.
*   **Linting**: Strict linting rules to maintain code quality.

## Future Enhancements

*   **Video Editing**: Add basic video editing features like trimming and filters.
*   **Push Notifications**: Notify users of new messages, likes, and comments.
*   **Improved Search**: Implement a more advanced search algorithm.
*   **User Following**: Allow users to follow each other and see their videos in a dedicated feed.
