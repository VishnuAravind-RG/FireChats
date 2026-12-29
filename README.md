# FireChats 🔥💬  

## Direct messages in the Flutter client

Start here for the implementation under `lib/`. The FastAPI sections below describe the original server design. The direct-message screen reads its conversation from Firestore and can optionally notify a WebSocket relay.

### Run the offline delivery check

From the repository root with Dart 3 installed, run the standalone script. It uses only the Dart standard library and a fake writer. No Firebase project or Flutter package resolution is needed.

```sh
dart message_delivery_check.dart
```

Expected output

```text
Write IDs: [1, 1, 2]. Confirmed sends: 2.
```

The first send fails after a second tap is ignored. Retrying the same text reuses the first document ID and timestamp. Sending the same text intentionally after confirmation creates a new document. The simulated relay fails on each successful write without triggering a second save.

### Find a direct message

With Dart 3 on PATH, run this independent fixture from the repository root. It uses no packages or network.

```sh
dart history_search_check.dart
```

Expected output is `Matches [0, 2, 4] | refreshed 4 | cleared 5`. The indices are zero-based. The check covers duplicates, literal brackets, mixed case, malformed fields, a new snapshot and out-of-range dates.

In a direct chat, type a draft, open **Search conversation** and enter `meet`. Matching messages stay in conversation order. New snapshots update the results. Clear the field or close search to restore all rows and keep the draft. Invalid legacy times display **Time unavailable**. Search uses literal case-insensitive substrings on the current Firestore snapshot. It keeps lowercase text in memory and scans it per query. The existing subscription still loads the full conversation.

### How to check the screen

The supplied checkout lacks a root Flutter manifest and the referenced background and profile PNGs. For a full build restore your original Flutter project dependencies, platform configuration and assets first. The direct screen imports Flutter Material, Firebase Auth, Cloud Firestore and web_socket_channel (use a version exposing WebSocketChannel.ready, such as 3.x). Configure Firebase Core for your own isolated test project. Do not commit credentials. The group screen has a separate socket implementation.

From an authenticated test account, open a direct chat and send with the keyboard. While the progress bar is visible, type a second draft. Confirmation must preserve that draft. An unsuccessful write leaves the draft available. With Firestore offline, confirmation may stay pending until connectivity returns. Retry history loading separately if the message stream fails.

Firestore is the authoritative history. Configure an optional trusted relay with `--dart-define=FIRECHATS_RELAY=wss://your-relay.example` only when your environment provides one. Use a base origin without a trailing slash. The client appends the user path and sends the message after Firestore confirms it. Incoming relay echoes no longer create documents. An unavailable relay has a manual retry action. Both peers need Firestore access. This workflow does not support relay-only peers or guarantee exactly-once delivery across app restarts. Retry identity is scoped to the current composer.

## Original project overview

**A Scalable Real-Time Chat Application**

FireChats is a real-time chat application built using **FastAPI WebSockets** and **Firebase**, designed to support secure one-to-one and group messaging with media sharing. The project focuses on real-time communication, scalability, and clean backend architecture.

---

## 📌 Tech Stack

| Layer            | Technology |
|------------------|------------|
| Backend API      | FastAPI |
| Real-Time Layer  | WebSockets |
| Authentication   | Firebase Auth |
| Database         | Firebase Firestore |
| File Storage     | Firebase Storage |
| Language         | Python 3.8+ |

---

## ✨ Key Features

### 🔐 Authentication & Security
- Firebase Authentication for user login/signup
- JWT-based session handling
- Supports Email/Password and Google OAuth
- Secure WebSocket connections

---

### 💬 Messaging System
- **One-to-One Chats** – Private real-time conversations
- **Group Chats** – Multi-user chat rooms
- **Instant Delivery** – Low-latency messaging using WebSockets
- **Typing Indicators** – Live typing status
- **Read Receipts** – Seen / Unseen message tracking

---

### 📁 Media & File Sharing
- Upload images, PDFs, and documents
- Firebase Storage integration
- Inline image preview support
- Configurable file size limits

---

### 👥 Group Management
- Create and manage chat groups
- Add / remove members
- Group admin privileges
- Leave group functionality

---

### 🔔 Notifications & Presence
- Online / Offline status tracking
- Real-time presence updates
- Push notification hooks (extendable)

---

## 🏗️ System Architecture

```
Client
  |
  |  WebSocket / REST
  v
FastAPI Backend
  |
  |-- WebSocket Manager
  |-- Auth Middleware
  |-- Chat Controller
  |
  v
Firebase Services
  |-- Authentication
  |-- Firestore (Messages, Users, Groups)
  |-- Storage (Media Files)
```


## 📂 Project Structure

```
FireChats/
│
├── app/
│   ├── main.py        # FastAPI entry point
│   ├── websocket.py   # WebSocket connection manager
│   ├── auth.py        # Firebase authentication logic
│   ├── chat.py        # Chat & group operations
│   ├── models.py     # Data models
│   └── config.py     # Environment & Firebase config
│
├── requirements.txt
├── .env.example
└── README.md
```


## ⚙️ Setup & Installation

### 1️⃣ Clone the repository
```bash
git clone https://github.com/VishnuAravind-RG/FireChats.git
cd FireChats
```

### 2️⃣ Create virtual environment
```bash
python -m venv venv
source venv/bin/activate   # Linux / Mac
venv\Scripts\activate      # Windows
```

### 3️⃣ Install dependencies
```bash
pip install -r requirements.txt
```

### 4️⃣ Firebase Configuration
- Create a Firebase project  
- Enable **Authentication**, **Firestore**, and **Storage**  
- Download the service account key  
- Configure environment variables  

```env
FIREBASE_PROJECT_ID=your_project_id
FIREBASE_PRIVATE_KEY=your_private_key
FIREBASE_CLIENT_EMAIL=your_client_email
```

### 5️⃣ Run the server
```bash
uvicorn app.main:app --reload
```

Server runs at:
```
http://127.0.0.1:8000
```

---

## 🔌 API Highlights

| Endpoint | Description |
|--------|-------------|
| `/ws/chat` | WebSocket chat endpoint |
| `/auth/login` | User authentication |
| `/chat/send` | Send message |
| `/chat/history` | Fetch chat history |

---

## 🚀 Future Enhancements
- End-to-end encryption  
- Message reactions & replies  
- Voice & video calling  
- Message search  
- Rate limiting & abuse prevention  
- Horizontal scaling with Redis  


