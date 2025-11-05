# TikTok Clone Blueprint

## Overview

This document outlines the architecture and features of a TikTok clone app built with Flutter and Firebase. The app allows users to watch, upload, and interact with short videos, as well as chat with other users.

### Core Features

*   **Explore Page**: A redesigned page for browsing and searching long-form videos with a modern UI.
*   **Reels Page**: An immersive, full-screen experience for watching short-form videos with a custom, overlayed tab bar.
*   **Profile Page**: A completely redesigned, modern, and on-brand user profile experience with an editable profile.
*   **Video Upload**: Users can upload their own videos with a preview and type selection (short/long).
*   **User Authentication**: A visually redesigned and user-friendly sign-in and sign-up flow.
*   **User Profiles**: View user profiles with their uploaded videos.
*   **Likes**: Interact with videos by liking them.
*   **Comments**: A dedicated page for viewing and adding comments and replies to videos.
*   **Real-time Chat**: Chat with other users in real time.
*   **Search**: Debounced search for long-form videos by title on the Explore page.
*   **Theming**: A 'Bold Definition' theme with light and dark mode support and a theme toggle.

## Conclusion

We have successfully built a full-featured TikTok clone application using Flutter and Firebase. The app features a modern, visually appealing "Bold Definition" theme and a comprehensive set of features, including video browsing, uploading, and social interaction. The project is now complete.

## Project Structure

```
lib
├── api
├── assets
│   └── images
│       ├── placeholder.png
│       └── noise_texture.png
├── models
│   ├── comment.dart
│   ├── comment_with_user.dart
│   ├── message.dart
│   ├── user_profile.dart
│   └── video.dart
├── pages
│   ├── login_page.dart
│   ├── signup_page.dart
│   ├── chat_list_page.dart
│   ├── chat_page.dart
│   ├── comment_page.dart
│   ├── explore_page.dart
│   ├── home_page.dart
│   ├── profile_page.dart
│   ├── reels_page.dart
│   ├── video_upload_page.dart
│   └── video_player_page.dart
├── providers
│   └── auth_provider.dart
├── services
│   ├── auth_service.dart
│   ├── comments_service.dart
│   ├── firestore_service.dart
│   └── storage_service.dart
├── theme.dart
├── utils
└── widgets
    ├── comment_tile.dart
    ├── like_button.dart
    ├── reel_player.dart
    ├── video_player_widget.dart
    └── video_thumbnail_widget.dart
```

## Theming

The application features a "Bold Definition" theme, designed to be vibrant, energetic, and modern. It supports both light and dark modes and can be toggled by the user.

*   **Theme Management**: A `ThemeProvider` (using the `provider` package) manages the current theme state.
*   **Color Palette**: The theme is built around a bold pink primary color (`#E91E63`) and a contrasting amber secondary color (`#FFC107`).
*   **Typography**: Expressive typography is implemented using `google_fonts`.
*   **Styled Components**: The theme includes custom styling for `AppBar`, `ElevatedButton`, `Card`, `InputDecoration`, and `BottomNavigationBar`.
*   **Background Texture**: A subtle noise texture is applied to the main background of the app for a premium feel.

## Assets

*   **Placeholder Image**: `assets/images/placeholder.png`
*   **Noise Texture**: `assets/images/noise_texture.png`

## Authentication

The authentication flow has been completely redesigned to align with the "Bold Definition" theme, providing a seamless and visually appealing user experience.

*   **Separation of Concerns**: The sign-in and sign-up processes are now handled in separate, dedicated pages (`LoginPage` and `SignUpPage`).
*   **`LoginPage`**: Features a welcoming design with styled text fields and buttons, a prominent "Sign in with Google" option (using `font_awesome_flutter` for the icon), and a clear link to the sign-up page.
*   **`SignUpPage`**: Mirrors the modern design of the login page, providing a consistent and intuitive registration form with a link to navigate back to the login page.

## Firestore Database

*   **`users`**: Stores user profile information.
*   **`videos`**: Contains video metadata.
*   **`comments`**: Stores comments and replies for videos.
*   **`chats`**: Manages real-time chat messages.

## Like Functionality

An improved liking system provides instant visual feedback.

*   **Optimistic UI**: The UI updates immediately on user interaction.
*   **`LikeButton` Widget**: A stateful widget that manages the local state of the like button.
*   **Background Synchronization**: Persists the like status to the database in the background.

## Comments Feature

A full-featured commenting system.

*   **Dedicated Comment Page**: For viewing comments and replies.
*   **Hierarchical View**: Displays nested comments.
*   **Add Comments & Replies**: Authenticated users can post comments and replies.

## Video Handling

*   **`short`**: For short-form videos.
*   **`long`**: For long-form videos.

## Search Functionality

The Explore page features a debounced search for long-form videos.

## Real-time Chat

The chat feature is built with Firestore and allows for real-time messaging.
