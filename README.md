# FireChats 🔥💬  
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


