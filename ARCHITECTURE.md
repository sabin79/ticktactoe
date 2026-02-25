# Tic Tac Toe - Complete Architecture & Flow Explanation

## 📦 Dependencies Explained

### 1. **firebase_core (^3.9.0)**
- **Purpose**: Initializes Firebase SDK in your Flutter app
- **How it works**: 
  - `Firebase.initializeApp()` connects your app to Firebase project
  - Reads configuration from `google-services.json` (Android) or `GoogleService-Info.plist` (iOS)
  - Must be called before any other Firebase services
- **Usage in code**: Called in `main()` and `FirebaseService.init()`

### 2. **firebase_database (^11.1.5)**
- **Purpose**: Real-time database for storing game state
- **How it works**:
  - Stores data as JSON tree structure
  - Provides real-time listeners (`onValue`) that automatically update when data changes
  - Uses `DatabaseReference` to read/write data at specific paths
  - `ServerValue.timestamp` ensures consistent timestamps across all clients
- **Key Methods**:
  - `.set()` - Write/overwrite data
  - `.update()` - Partial update (merge)
  - `.get()` - One-time read
  - `.onValue` - Stream that emits on every change

### 3. **provider (^6.1.2)**
- **Purpose**: State management (currently added but not actively used - reserved for future features)
- **How it works**: Provides dependency injection and state management pattern
- **Note**: Could be used for managing global game state, user preferences, etc.

### 4. **flutter_launcher_icons (^0.13.1)**
- **Purpose**: Generates app icons for all platforms
- **How it works**: Reads `image_path` from pubspec.yaml and generates platform-specific icon files

---

## 🏗️ Code Architecture

### **1. main.dart - Application Entry Point**

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();  // Required for async operations
  await FirebaseService.instance.init();      // Initialize Firebase
  runApp(const TicTacToeApp());               // Start Flutter app
}
```

**Flow**:
1. Ensures Flutter binding is ready (needed for async operations)
2. Initializes Firebase connection
3. Launches the app with `HomeScreen` as the starting point

---

### **2. FirebaseService (lib/services/firebase_service.dart)**

**Singleton Pattern**: Only one instance exists (`FirebaseService.instance`)

#### **Key Methods**:

**`init()`**:
- Initializes Firebase if not already done
- Called once at app startup

**`generateGameCode()`**:
- Creates random 6-character code (A-Z, 0-9)
- Uses `Random.secure()` for cryptographically secure randomness
- Example: "ABC123", "XY9Z2M"

**`createGame(userId, playerName)`**:
- Generates unique game code
- Creates database entry at `/games/{code}` with:
  ```json
  {
    "gameCode": "ABC123",
    "board": ["", "", "", "", "", "", "", "", ""],
    "currentPlayer": "X",
    "players": {
      "playerX": "userId1",
      "playerO": null,
      "playerXName": "Sabin",
      "playerOName": ""
    },
    "winner": "",
    "status": "waiting",
    "updatedAt": 1234567890
  }
  ```
- Retries up to 5 times if code collision occurs
- Returns the game code

**`joinGame(code, userId, playerName)`**:
- Validates game exists
- Checks if game already has 2 players
- Updates database:
  - Sets `playerO` and `playerOName`
  - Changes `status` from "waiting" to "playing"

**`gameStream(code)`**:
- Returns a Stream that emits `DatabaseEvent` whenever game data changes
- Used for real-time synchronization

---

## 📱 Screen-by-Screen Explanation

### **Screen 1: HomeScreen (lib/screens/home_screen.dart)**

**Purpose**: Main menu to choose between offline and online play

**UI Components**:
- Two buttons: "Play Offline" and "Play Online"
- Dark theme with custom colors

**User Flow**:
- Tap "Play Offline" → Navigate to `OfflineGameScreen`
- Tap "Play Online" → Navigate to `OnlineLobbyScreen`

**Code Structure**:
- StatelessWidget (no state management needed)
- Uses `_MenuButton` helper widget for consistent button styling

---

### **Screen 2: OnlineLobbyScreen (lib/screens/online_lobby_screen.dart)**

**Purpose**: Choose to create or join an online game

**UI Components**:
- "Create Game" button
- "Join Game" button

**User Flow**:
- Tap "Create Game" → Navigate to `CreateGameScreen`
- Tap "Join Game" → Navigate to `JoinGameScreen`

---

### **Screen 3: CreateGameScreen (lib/screens/create_game_screen.dart)**

**Purpose**: Create a new online game room

**State Management**:
- `_nameCtrl`: Text field controller for player name
- `code`: Generated game code (null initially)
- `loading`: Shows loading spinner
- `error`: Error message if creation fails
- `_created`: Tracks if game was created successfully
- `userId`: Unique ID generated from timestamp

**Flow**:

1. **Initial State**: Shows name input field and "Create Game" button

2. **User enters name and taps "Create Game"**:
   ```dart
   _create() {
     - Validates name is not empty
     - Sets loading = true
     - Calls FirebaseService.createGame(userId, name)
     - On success: Sets code, shows game code
     - On error: Shows error message with retry button
   }
   ```

3. **After Creation**:
   - Displays 6-character game code (e.g., "ABC123")
   - Shows "Waiting for opponent..." with spinner
   - Listens to Firebase stream for status change

4. **When Opponent Joins**:
   - Firebase `status` changes from "waiting" to "playing"
   - Stream listener detects change
   - Automatically navigates to `OnlineGameScreen` with:
     - `isX: true` (creator is always X)
     - `playerName`: Creator's name
     - `gameCode`: The game code

**Key Code**:
```dart
FirebaseService.instance.gameStream(c).listen((event) {
  if (map['status'] == 'playing') {
    // Opponent joined! Navigate to game
    Navigator.pushReplacement(...);
  }
});
```

---

### **Screen 4: JoinGameScreen (lib/screens/join_game_screen.dart)**

**Purpose**: Join an existing game using a code

**State Management**:
- `nameController`: Player name input
- `controller`: Game code input
- `loading`: Loading state
- `error`: Error messages
- `userId`: Unique player ID

**Flow**:

1. **User enters name and game code**

2. **User taps "Join"**:
   ```dart
   _join() {
     - Validates name is not empty
     - Converts code to uppercase
     - Calls FirebaseService.joinGame(code, userId, name)
     - On success: Navigate to OnlineGameScreen
     - On error: Show error message
   }
   ```

3. **Navigation**:
   - Goes to `OnlineGameScreen` with:
     - `isX: false` (joiner is always O)
     - `playerName`: Joiner's name
     - `gameCode`: The entered code

**Error Handling**:
- "Game code not found" - Invalid code
- "Game already has two players" - Room is full
- "Please enter your name" - Validation error

---

### **Screen 5: OnlineGameScreen (lib/screens/online_game_screen.dart)**

**Purpose**: The actual game board with real-time multiplayer

**State Variables**:
- `board`: Array of 9 strings representing game cells
- `currentPlayer`: 'X' or 'O' (whose turn it is)
- `winner`: '' (empty), 'X', 'O', or 'draw'
- `status`: 'waiting', 'playing', or 'finished'
- `xName`, `oName`: Player names from Firebase

**Real-Time Synchronization**:

```dart
ref.onValue.listen((event) {
  // This listener fires EVERY TIME Firebase data changes
  // Both players receive updates instantly
  setState(() {
    board = ...;           // Update board
    currentPlayer = ...;   // Update turn
    winner = ...;          // Update winner
    status = ...;          // Update status
    xName = ...;           // Update names
    oName = ...;
  });
});
```

**Making a Move**:

```dart
_makeMove(index) {
  1. Validates:
     - Game not finished
     - Status is 'playing'
     - It's my turn (isMyTurn)
     - Cell is empty
  
  2. Creates new board state with move
  
  3. Checks for winner or draw
  
  4. Updates Firebase:
     - New board state
     - Switch currentPlayer
     - Set winner if game over
     - Set status to 'finished' if done
  
  5. Firebase automatically syncs to opponent
     - Opponent's listener fires
     - Opponent's UI updates instantly
}
```

**Turn Management**:
- `isMyTurn`: Computed property
  ```dart
  bool get isMyTurn => (widget.isX ? 'X' : 'O') == currentPlayer;
  ```
- AppBar shows: "Your Turn" or "{Opponent}'s Turn"
- Cells are only clickable when `isMyTurn == true`

**Win Detection**:
- Checks 8 winning combinations (3 rows, 3 columns, 2 diagonals)
- Updates `winner` field in Firebase
- Both players see result simultaneously

**Play Again**:
- Resets board to empty
- Sets `currentPlayer` back to 'X'
- Clears `winner`
- Sets `status` to 'playing'
- Both players can continue playing

**UI Features**:
- AppBar title: "{Your Name} vs {Opponent Name}"
- Turn indicator in AppBar actions
- Winner message: "{Name} Wins! 🎉"
- Bottom result row: "{Winner} wins" | "{Loser} loses"
- Animated cell updates using `AnimatedSwitcher`

---

## 🔄 Complete Online Game Flow Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                         APP STARTUP                             │
│  main() → FirebaseService.init() → HomeScreen                  │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
                    ┌─────────────────┐
                    │   HomeScreen    │
                    │                 │
                    │ [Play Offline]  │
                    │ [Play Online]  │
                    └─────────────────┘
                              │
                    ┌─────────┴─────────┐
                    │                   │
                    ▼                   ▼
         ┌──────────────────┐  ┌──────────────────┐
         │ OfflineGameScreen│  │OnlineLobbyScreen │
         │ (Local Game)     │  │                  │
         └──────────────────┘  │ [Create Game]    │
                               │ [Join Game]      │
                               └──────────────────┘
                                        │
                        ┌───────────────┴───────────────┐
                        │                               │
                        ▼                               ▼
            ┌──────────────────────┐      ┌──────────────────────┐
            │ CreateGameScreen    │      │  JoinGameScreen       │
            │                      │      │                      │
            │ 1. Enter Name        │      │ 1. Enter Name       │
            │ 2. Tap "Create"      │      │ 2. Enter Code       │
            │                      │      │ 3. Tap "Join"       │
            │ 3. Generate Code     │      │                      │
            │    (e.g., "ABC123") │      │ 4. Validate Code    │
            │                      │      │ 5. Join as Player O │
            │ 4. Show Code         │      │                      │
            │ 5. Wait for Opponent │      │                      │
            │                      │      │                      │
            │ Firebase:            │      │ Firebase:           │
            │ /games/ABC123        │      │ /games/ABC123       │
            │   status: "waiting"  │      │   status: "waiting" │
            │   playerX: "user1"   │      │   → Update:         │
            │   playerO: null      │      │   playerO: "user2" │
            │                      │      │   status: "playing" │
            │                      │      │                      │
            │ 6. Listen for status │      │                      │
            │    change            │      │                      │
            └──────────────────────┘      └──────────────────────┘
                        │                               │
                        │                               │
                        └───────────────┬───────────────┘
                                        │
                                        ▼
                            ┌──────────────────────┐
                            │  OnlineGameScreen    │
                            │                      │
                            │  Player X (Creator)  │
                            │  Player O (Joiner)   │
                            │                      │
                            │  Real-Time Sync:     │
                            │  ┌────────────────┐ │
                            │  │ 3x3 Game Board │ │
                            │  └────────────────┘ │
                            │                      │
                            │  Firebase Stream:   │
                            │  /games/ABC123      │
                            │    board: [...]     │
                            │    currentPlayer: X │
                            │    winner: ""       │
                            │    status: "playing"│
                            │                      │
                            │  Gameplay Loop:     │
                            │  1. Player X moves │
                            │  2. Update Firebase│
                            │  3. Stream fires   │
                            │  4. Player O sees  │
                            │  5. Player O moves │
                            │  6. Update Firebase│
                            │  7. Stream fires   │
                            │  8. Player X sees  │
                            │  ...repeat...       │
                            │                      │
                            │  Win/Draw Detection:│
                            │  - Check 8 combos   │
                            │  - Update winner    │
                            │  - Set status:      │
                            │    "finished"       │
                            │                      │
                            │  Both players see:  │
                            │  "{Name} Wins! 🎉"  │
                            │  "{Winner} wins"     │
                            │  "{Loser} loses"    │
                            │                      │
                            │  [Play Again]       │
                            │  [Leave Game]       │
                            └──────────────────────┘
```

---

## 🔥 Firebase Database Structure

```
/games/
  └── ABC123/                    (Game Code)
      ├── gameCode: "ABC123"
      ├── board: ["", "", "", "", "", "", "", "", ""]
      ├── currentPlayer: "X"    (or "O")
      ├── players/
      │   ├── playerX: "userId1"
      │   ├── playerO: "userId2"
      │   ├── playerXName: "Sabin"
      │   └── playerOName: "Nabin"
      ├── winner: ""              (or "X", "O", "draw")
      ├── status: "waiting"      (or "playing", "finished")
      └── updatedAt: 1234567890  (Server timestamp)
```

---

## 🎮 Game Logic Flow

### **Move Validation**:
```
User taps cell
    ↓
Is game finished? → YES → Ignore tap
    ↓ NO
Is status "playing"? → NO → Ignore tap
    ↓ YES
Is it my turn? → NO → Ignore tap
    ↓ YES
Is cell empty? → NO → Ignore tap
    ↓ YES
Make move!
```

### **Win Detection**:
```
After move:
    ↓
Check 8 winning combinations:
  - Rows: [0,1,2], [3,4,5], [6,7,8]
  - Columns: [0,3,6], [1,4,7], [2,5,8]
  - Diagonals: [0,4,8], [2,4,6]
    ↓
Found 3 in a row? → YES → Set winner, status="finished"
    ↓ NO
Is board full? → YES → Set winner="draw", status="finished"
    ↓ NO
Switch currentPlayer (X ↔ O)
```

---

## 🔐 Security & Error Handling

### **Firebase Rules** (Current - Development):
```json
{
  "rules": {
    "games": {
      ".read": true,
      ".write": true
    }
  }
}
```
**Note**: This allows anyone to read/write. For production, add authentication.

### **Error Handling**:
- **Timeout**: 8-second timeout on database operations
- **Code Collision**: Retries up to 5 times
- **Invalid Code**: Shows "Game code not found"
- **Full Room**: Shows "Game already has two players"
- **Network Errors**: Caught and displayed to user

---

## 📊 Data Flow Summary

1. **Game Creation**: 
   - User → CreateGameScreen → FirebaseService → Firebase Database
   
2. **Game Joining**: 
   - User → JoinGameScreen → FirebaseService → Firebase Database
   
3. **Real-Time Updates**: 
   - Firebase Database → Stream → OnlineGameScreen → UI Update
   
4. **Move Making**: 
   - User Tap → OnlineGameScreen → Firebase Database → Stream → Both Players

---

## 🎯 Key Design Patterns

1. **Singleton**: FirebaseService (one instance)
2. **Stream-based**: Real-time updates using Firebase streams
3. **StatefulWidget**: Screens that need to react to changes
4. **StatelessWidget**: Static screens (Home, Lobby)
5. **Observer Pattern**: Stream listeners observe Firebase changes

---

This architecture ensures:
- ✅ Real-time synchronization
- ✅ Scalable Firebase structure
- ✅ Clean separation of concerns
- ✅ Error handling
- ✅ User-friendly flow

