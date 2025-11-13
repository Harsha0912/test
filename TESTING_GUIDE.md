# iMessage Extension Testing Guide

## Understanding the Testing Limitations

iMessage extensions are tricky to test because they require the Messages app ecosystem. Here's what's possible and what's not.

## ❌ What You CANNOT Do

- Connect a simulator to a physical device for iMessage
- Test true two-player iMessage without two physical devices
- Send real iMessages from the simulator

## ✅ What You CAN Do

### Method 1: Single Simulator Testing (Easiest)

**Best for:** UI testing, game logic verification, debugging

**Setup:**
1. Run the extension scheme in Xcode
2. Select Messages as host app
3. Simulator opens Messages app

**Testing Process:**
1. In Messages, start a new conversation (use any fake contact)
2. Tap the App Store icon (gray icon next to camera)
3. Tap your Tic-Tac-Toe game icon
4. Make a move (tap a cell)
5. Game creates a message in the conversation
6. **TAP THE MESSAGE YOU JUST SENT**
7. This reopens the game with updated state
8. Make another move
9. Tap that message again
10. Continue this process

**What this tests:**
- ✅ UI renders correctly
- ✅ Game logic works (moves, win detection)
- ✅ Messages are created with proper layout
- ✅ Game state encodes/decodes correctly
- ❌ Actual multi-device message sending

### Method 2: Two Physical Devices (True Multi-Player)

**Best for:** Testing the real user experience

**Requirements:**
- Two iPhones or iPads
- Two different Apple IDs with iMessage enabled
- Paid Apple Developer account ($99/year)
- USB cable to connect devices to Mac

**Setup:**

1. **Get Apple Developer Account:**
   - Go to developer.apple.com
   - Enroll in Apple Developer Program ($99/year)
   - Wait for approval (usually 24-48 hours)

2. **Configure Xcode Project:**
   ```
   In Xcode:
   - Select project root
   - Select TicTacToeApp target
   - Go to "Signing & Capabilities" tab
   - Check "Automatically manage signing"
   - Select your Team from dropdown

   Repeat for TicTacToeMessagesExtension target
   ```

3. **Install on Device 1:**
   - Connect iPhone 1 via USB
   - Select it in Xcode's device dropdown
   - Select the extension scheme
   - Click Run (▶️)
   - On first run, you may need to trust the developer:
     - iPhone Settings > General > VPN & Device Management
     - Tap your developer account
     - Tap "Trust"

4. **Install on Device 2:**
   - Disconnect iPhone 1
   - Connect iPhone 2 via USB
   - Click Run again
   - Trust developer if needed

5. **Test Multi-Player:**
   - On iPhone 1: Open Messages
   - Start conversation with iPhone 2's phone number
   - Tap App Store icon in Messages
   - Tap Tic-Tac-Toe
   - Make a move
   - Message sends to iPhone 2

   - On iPhone 2: Receive the message
   - Tap the game message
   - Game opens with current state
   - Make your move
   - Sends back to iPhone 1

   - Continue playing back and forth!

### Method 3: TestFlight (Alternative Distribution)

**Best for:** Testing with friends/beta testers without direct USB connection

**Requirements:**
- Apple Developer account ($99/year)
- Archive and upload to App Store Connect
- Invite testers via email

**Setup:**
1. In Xcode: Product > Archive
2. Upload to App Store Connect
3. Configure TestFlight
4. Invite testers (up to 100 external testers)
5. Testers install via TestFlight app
6. Test iMessage between TestFlight users

## Debugging Tips

### Viewing Console Logs

**In Simulator:**
1. While app is running, open Console.app on Mac
2. Filter by device name
3. See print statements and errors

**On Physical Device:**
1. Connect device via USB
2. Xcode > Window > Devices and Simulators
3. Select your device
4. Click "Open Console"
5. Filter by your app name

### Common Issues

**Issue: Extension doesn't appear in Messages**
- Solution: Make sure bundle IDs are correct
- App: `com.yourname.TicTacToeApp`
- Extension: `com.yourname.TicTacToeApp.TicTacToeMessagesExtension`
- Try: Delete app from device/simulator and reinstall

**Issue: Game state doesn't persist**
- Solution: Check that URL encoding/decoding works
- Add breakpoints in `willBecomeActive` and `didReceive` methods
- Print the URL components to verify format

**Issue: Messages don't send**
- In Simulator: This is expected - you tap your own messages
- On Device: Check iMessage is enabled in Settings
- Verify both devices are signed into iMessage

**Issue: Can't install on physical device**
- Check: Developer account is active
- Check: Device is added to provisioning profile
- Try: Clean build folder (Cmd+Shift+K) and rebuild

## Recommended Testing Workflow

### Phase 1: Simulator Development
1. Develop and debug in simulator
2. Test all game logic
3. Verify UI looks correct
4. Test win/draw scenarios
5. Ensure messages render properly

### Phase 2: Physical Device Testing
1. Install on your own device first
2. Test that it launches and works
3. Get a second device or ask a friend/family member
4. Test real message sending
5. Verify experience on different devices/iOS versions

### Phase 3: TestFlight Beta (Optional)
1. Upload to TestFlight
2. Invite a few testers
3. Get feedback on real-world usage
4. Iterate and improve

## Cost Breakdown

**Free Testing:**
- ✅ Unlimited simulator testing
- ✅ Install on your own device (with free Apple ID, limited features)
- ❌ Can't test on multiple devices without paid account

**Paid Testing ($99/year Apple Developer):**
- ✅ Install on unlimited devices
- ✅ Full iMessage testing
- ✅ TestFlight distribution
- ✅ App Store submission capability

## Quick Start: Test Right Now (Free)

If you just want to see it work immediately:

1. Open Xcode
2. Create the project as described in README.md
3. Select simulator (iPhone 15 Pro)
4. Run the extension scheme
5. Choose Messages as host app
6. Create a fake conversation
7. Tap the game, make moves, tap your messages

This gives you 80% of what you need to understand how it works!

## Next Steps

Want to integrate this into your existing iOS app? You would:

1. Add an iMessage Extension target to your existing Xcode project
2. Copy the game logic files (GameModel.swift, MessagesViewController.swift)
3. Customize the UI to match your app's design
4. Share code between your app and extension if needed (using frameworks)
5. Test in simulator, then on devices

Let me know if you want help with any of these steps!
