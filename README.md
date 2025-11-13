# Tic-Tac-Toe iMessage Game

A simple tic-tac-toe game that can be played within iMessage conversations. This project demonstrates how to create an iMessage extension that allows users to play turn-based games through Messages.

## Project Structure

```
.
├── TicTacToeApp/                          # Container iOS app
│   ├── TicTacToeApp.swift                # App entry point
│   ├── ContentView.swift                  # Main view
│   └── Info.plist                         # App configuration
│
└── TicTacToeMessagesExtension/            # iMessage extension
    ├── MessagesViewController.swift       # Main extension view controller
    ├── GameModel.swift                    # Game logic
    ├── MainInterface.storyboard          # UI storyboard
    └── Info.plist                         # Extension configuration
```

## Features

- **Turn-based gameplay**: Players alternate turns in an iMessage conversation
- **Game state persistence**: Game state is encoded in message URLs and restored when tapped
- **Visual game board**: Messages show a rendered image of the current game state
- **Win detection**: Automatically detects wins and draws
- **New game**: Start a fresh game at any time

## Setup Instructions

### Prerequisites

- macOS with Xcode 15.0 or later
- iOS Simulator or physical iOS device (iOS 12.0+)

### Creating the Xcode Project

Since this repository contains the source files but not the Xcode project file, you'll need to create it manually:

1. **Open Xcode** and select **"Create a new Xcode project"**

2. **Create the Container App:**
   - Choose **iOS** > **App**
   - Product Name: `TicTacToeApp`
   - Team: Select your team (or leave as None for simulator testing)
   - Organization Identifier: `com.yourname` (or any identifier)
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Save it in this repository folder

3. **Delete the default ContentView.swift and TicTacToeApp.swift** created by Xcode

4. **Add existing files to the app target:**
   - Right-click on the `TicTacToeApp` folder in Xcode
   - Select **"Add Files to TicTacToeApp..."**
   - Navigate to the `TicTacToeApp` folder in this repo
   - Select `TicTacToeApp.swift` and `ContentView.swift`
   - Make sure **"Copy items if needed"** is UNCHECKED
   - Make sure the TicTacToeApp target is checked
   - Click Add

5. **Replace Info.plist:**
   - In Xcode, select the TicTacToeApp target
   - Go to **Build Settings** tab
   - Search for "Info.plist"
   - Update the path to point to `TicTacToeApp/Info.plist`

6. **Add the iMessage Extension:**
   - Click **File** > **New** > **Target**
   - Choose **iOS** > **iMessage Extension**
   - Product Name: `TicTacToeMessagesExtension`
   - Team: Same as app
   - Language: **Swift**
   - Project: Select your project
   - Embed in Application: **TicTacToeApp**
   - Click **Finish**
   - When prompted about activating the scheme, click **Activate**

7. **Delete the default extension files** created by Xcode:
   - Delete `MessagesViewController.swift` (the default one)
   - Delete `Assets.xcassets` if not needed
   - Keep `MainInterface.storyboard` or delete if you want to use the one from repo

8. **Add your extension files:**
   - Right-click on the `TicTacToeMessagesExtension` folder in Xcode
   - Select **"Add Files to TicTacToeMessagesExtension..."**
   - Navigate to the `TicTacToeMessagesExtension` folder in this repo
   - Select all `.swift` and `.storyboard` files
   - Make sure **"Copy items if needed"** is UNCHECKED
   - Make sure the TicTacToeMessagesExtension target is checked
   - Click Add

9. **Update Extension Info.plist:**
   - Select the `TicTacToeMessagesExtension` target
   - Go to **Build Settings**
   - Search for "Info.plist"
   - Update the path to `TicTacToeMessagesExtension/Info.plist`

10. **Configure Bundle Identifiers:**
    - Select the project in Xcode
    - For **TicTacToeApp** target:
      - Set Bundle Identifier: `com.yourname.TicTacToeApp`
    - For **TicTacToeMessagesExtension** target:
      - Set Bundle Identifier: `com.yourname.TicTacToeApp.TicTacToeMessagesExtension`
      - (Must be the app identifier + `.TicTacToeMessagesExtension`)

## Testing on iOS Simulator

### Method 1: Test within Messages App (Recommended)

1. **Select the Extension Scheme:**
   - In Xcode, click the scheme selector (next to the Run button)
   - Select **TicTacToeMessagesExtension**
   - Choose an iOS simulator (iPhone 14 or later recommended)

2. **Run the Extension:**
   - Click the **Run** button (or press Cmd+R)
   - When prompted, select **Messages** as the app to run
   - The Messages app will launch in the simulator

3. **Start a Conversation:**
   - In Messages, tap the compose button (pencil icon) to start a new conversation
   - Enter any contact name or use an existing conversation
   - Tap the **App Store icon** (next to the camera icon)
   - You should see your Tic-Tac-Toe game icon
   - Tap it to open the game

4. **Play the Game:**
   - Tap on any empty cell to place your mark (X or O)
   - The game will send a message with the current board state
   - Tap on the message to continue playing
   - Players alternate turns

### Method 2: Test Two-Player in Simulator

To simulate a real two-player experience:

1. **Create two different iMessage conversations** in the simulator
2. **Send game messages between them:**
   - Play a move in conversation 1
   - The message appears in the conversation
   - Copy/simulate receiving it in conversation 2
   - Continue alternating

**Note:** The simulator has limitations - you can't actually send messages between two real contacts. To truly test multiplayer:

### Method 3: Test on Physical Devices (Best Experience)

1. **Connect two iOS devices**
2. **Install the app** on both devices (requires paid Apple Developer account)
3. **Start an iMessage conversation** between the two devices
4. **Play the game** by sending messages back and forth

## How It Works

### Game State Encoding

The game state is encoded in URL query parameters:
- `board`: 9-character string representing the board (X, O, or -)
- `player`: Current player (X or O)

Example: `?board=X-O-X-O-- &player=X`

### Message Flow

1. Player makes a move
2. Game state updates
3. New MSMessage is created with:
   - URL containing encoded game state
   - Template layout with game image and captions
4. Message is inserted into the conversation
5. Recipient taps the message
6. Game state is decoded and restored
7. Recipient makes their move
8. Process repeats

### Key Components

**GameModel.swift**
- Manages game state (board, current player, winner detection)
- Encodes/decodes game state to/from URL query parameters
- Handles game logic (valid moves, win conditions)

**MessagesViewController.swift**
- Main view controller for the iMessage extension
- Creates the game UI (3x3 grid of buttons)
- Handles user interactions
- Creates and sends MSMessage objects
- Renders game board as an image for message preview

## Troubleshooting

### Extension doesn't appear in Messages

- Make sure the extension target is embedded in the app
- Check that bundle identifiers are correct (extension ID must be app ID + extension name)
- Try resetting the simulator: Device > Erase All Content and Settings

### Game state not persisting

- Check that URL components are properly encoded/decoded
- Verify that the MSMessage URL is being set correctly
- Use breakpoints in `willBecomeActive` and `didReceive` methods

### Build errors

- Ensure all files are added to the correct targets
- Check that import statements are correct
- Verify deployment target is iOS 12.0 or later

## Extending This Project

Ideas for enhancements:

1. **Player names**: Add custom player names instead of X and O
2. **Themes**: Different color schemes and styles
3. **Game history**: Track wins/losses between players
4. **Animations**: Add smooth animations for moves
5. **Sound effects**: Play sounds for moves and game events
6. **Different board sizes**: Support 4x4 or 5x5 grids
7. **AI opponent**: Add single-player mode with computer opponent
8. **Stickers**: Create custom stickers for celebrations

## Additional Resources

- [Apple's Messages Framework Documentation](https://developer.apple.com/documentation/messages)
- [iMessage Apps Guide](https://developer.apple.com/imessage/)
- [MSMessagesAppViewController Reference](https://developer.apple.com/documentation/messages/msmessagesappviewcontroller)

## License

This project is provided as-is for educational and testing purposes.
