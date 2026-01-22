# FireChats 🔥💬

A real-time chat application built with FastAPI WebSockets and Firebase for authentication and data storage. Supports both individual and group chats with file sharing capabilities.

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Python](https://img.shields.io/badge/python-3.8+-blue.svg)
![FastAPI](https://img.shields.io/badge/FastAPI-0.104+-green.svg)
![Firebase](https://img.shields.io/badge/Firebase-9.0+-orange.svg)

## ✨ Features

### 🔐 Authentication & Security
- Firebase Authentication for secure login/signup
- JWT token-based session management
- Email/password and Google OAuth support

### 💬 Chat Features
- **One-on-one chats** - Private conversations between two users
- **Group chats** - Multi-user conversations with admin controls
- **Real-time messaging** - Instant message delivery using WebSockets
- **Message status** - Seen/Unseen indicators for messages
- **Typing indicators** - Real-time typing notifications

### 📁 Media & Files
- **File sharing** - Upload and share PDFs, images, documents
- **Image preview** - Inline image display in chat
- **File size limits** - Configurable upload restrictions

### 👥 Group Management
- **Create groups** - Users can create new chat groups
- **Add/Remove members** - Group admins can manage participants
- **Exit groups** - Users can leave groups voluntarily
- **Admin controls** - Special permissions for group creators

### 🔔 Notifications
- **Push notifications** - For new messages when app is in background
- **Online status** - Real-time user presence indicators
- **Message receipts** - Delivery and read confirmations

