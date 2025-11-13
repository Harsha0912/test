import Foundation

enum Player: String {
    case x = "X"
    case o = "O"

    var opposite: Player {
        return self == .x ? .o : .x
    }
}

enum GameState {
    case active
    case winner(Player)
    case draw
}

struct GameModel {
    var board: [Player?] = Array(repeating: nil, count: 9)
    var currentPlayer: Player = .x
    var state: GameState = .active

    // Initialize from URL query parameters
    init(from queryItems: [URLQueryItem]? = nil) {
        guard let items = queryItems else { return }

        // Parse board state
        if let boardString = items.first(where: { $0.name == "board" })?.value {
            var newBoard: [Player?] = []
            for char in boardString {
                switch char {
                case "X": newBoard.append(.x)
                case "O": newBoard.append(.o)
                default: newBoard.append(nil)
                }
            }
            if newBoard.count == 9 {
                self.board = newBoard
            }
        }

        // Parse current player
        if let playerString = items.first(where: { $0.name == "player" })?.value {
            self.currentPlayer = playerString == "O" ? .o : .x
        }

        // Update game state
        self.state = checkGameState()
    }

    // Convert to URL query parameters
    func toQueryItems() -> [URLQueryItem] {
        let boardString = board.map { player in
            player?.rawValue ?? "-"
        }.joined()

        return [
            URLQueryItem(name: "board", value: boardString),
            URLQueryItem(name: "player", value: currentPlayer.rawValue)
        ]
    }

    // Make a move
    mutating func makeMove(at index: Int) -> Bool {
        guard state == .active,
              index >= 0,
              index < 9,
              board[index] == nil else {
            return false
        }

        board[index] = currentPlayer
        state = checkGameState()

        if state == .active {
            currentPlayer = currentPlayer.opposite
        }

        return true
    }

    // Check for winner or draw
    private func checkGameState() -> GameState {
        let winPatterns: [[Int]] = [
            [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
            [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
            [0, 4, 8], [2, 4, 6]              // Diagonals
        ]

        // Check for winner
        for pattern in winPatterns {
            let cells = pattern.map { board[$0] }
            if cells[0] != nil && cells[0] == cells[1] && cells[1] == cells[2] {
                return .winner(cells[0]!)
            }
        }

        // Check for draw
        if board.allSatisfy({ $0 != nil }) {
            return .draw
        }

        return .active
    }

    // Reset game
    mutating func reset() {
        board = Array(repeating: nil, count: 9)
        currentPlayer = .x
        state = .active
    }
}
