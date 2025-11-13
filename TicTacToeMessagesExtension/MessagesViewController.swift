import UIKit
import Messages

class MessagesViewController: MSMessagesAppViewController {

    private var game = GameModel()
    private var gridButtons: [UIButton] = []
    private var statusLabel: UILabel!
    private var newGameButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        updateUI()
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        // Status label
        statusLabel = UILabel()
        statusLabel.textAlignment = .center
        statusLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statusLabel)

        // Game grid
        let gridStackView = UIStackView()
        gridStackView.axis = .vertical
        gridStackView.distribution = .fillEqually
        gridStackView.spacing = 8
        gridStackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gridStackView)

        // Create 3x3 grid
        for row in 0..<3 {
            let rowStackView = UIStackView()
            rowStackView.axis = .horizontal
            rowStackView.distribution = .fillEqually
            rowStackView.spacing = 8

            for col in 0..<3 {
                let button = UIButton(type: .system)
                let index = row * 3 + col
                button.tag = index
                button.titleLabel?.font = .systemFont(ofSize: 40, weight: .bold)
                button.backgroundColor = .systemGray5
                button.layer.cornerRadius = 8
                button.addTarget(self, action: #selector(cellTapped(_:)), for: .touchUpInside)
                rowStackView.addArrangedSubview(button)
                gridButtons.append(button)
            }

            gridStackView.addArrangedSubview(rowStackView)
        }

        // New Game button
        newGameButton = UIButton(type: .system)
        newGameButton.setTitle("New Game", for: .normal)
        newGameButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        newGameButton.backgroundColor = .systemBlue
        newGameButton.setTitleColor(.white, for: .normal)
        newGameButton.layer.cornerRadius = 12
        newGameButton.addTarget(self, action: #selector(newGameTapped), for: .touchUpInside)
        newGameButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(newGameButton)

        // Layout constraints
        NSLayoutConstraint.activate([
            statusLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            gridStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            gridStackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            gridStackView.widthAnchor.constraint(equalToConstant: 300),
            gridStackView.heightAnchor.constraint(equalToConstant: 300),

            newGameButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            newGameButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            newGameButton.widthAnchor.constraint(equalToConstant: 200),
            newGameButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    @objc private func cellTapped(_ sender: UIButton) {
        let index = sender.tag
        if game.makeMove(at: index) {
            updateUI()
            sendMessage()
        }
    }

    @objc private func newGameTapped() {
        game.reset()
        updateUI()
        sendMessage()
    }

    private func updateUI() {
        // Update grid buttons
        for (index, button) in gridButtons.enumerated() {
            if let player = game.board[index] {
                button.setTitle(player.rawValue, for: .normal)
                button.setTitleColor(player == .x ? .systemBlue : .systemRed, for: .normal)
                button.isEnabled = false
            } else {
                button.setTitle("", for: .normal)
                button.isEnabled = game.state == .active
            }
        }

        // Update status label
        switch game.state {
        case .active:
            statusLabel.text = "Player \(game.currentPlayer.rawValue)'s Turn"
            statusLabel.textColor = game.currentPlayer == .x ? .systemBlue : .systemRed
        case .winner(let player):
            statusLabel.text = "Player \(player.rawValue) Wins!"
            statusLabel.textColor = player == .x ? .systemBlue : .systemRed
        case .draw:
            statusLabel.text = "It's a Draw!"
            statusLabel.textColor = .systemGray
        }
    }

    private func sendMessage() {
        guard let conversation = activeConversation else { return }

        let message = composeMessage()
        conversation.insert(message) { error in
            if let error = error {
                print("Error sending message: \(error.localizedDescription)")
            }
        }
    }

    private func composeMessage() -> MSMessage {
        let message = MSMessage()

        // Create URL components
        var components = URLComponents()
        components.queryItems = game.toQueryItems()

        message.url = components.url

        // Create message layout
        let layout = MSMessageTemplateLayout()
        layout.caption = getCaption()
        layout.subcaption = getSubcaption()
        layout.image = renderGameBoard()

        message.layout = layout

        return message
    }

    private func getCaption() -> String {
        switch game.state {
        case .active:
            return "Tic-Tac-Toe"
        case .winner(let player):
            return "Player \(player.rawValue) Wins!"
        case .draw:
            return "Draw!"
        }
    }

    private func getSubcaption() -> String {
        switch game.state {
        case .active:
            return "Player \(game.currentPlayer.rawValue)'s turn"
        case .winner:
            return "Game Over"
        case .draw:
            return "Game Over"
        }
    }

    private func renderGameBoard() -> UIImage? {
        let size = CGSize(width: 300, height: 300)
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { context in
            // Background
            UIColor.systemGray6.setFill()
            context.fill(CGRect(origin: .zero, size: size))

            let cellSize: CGFloat = 100
            let lineWidth: CGFloat = 2

            // Draw grid lines
            UIColor.label.setStroke()
            let path = UIBezierPath()
            path.lineWidth = lineWidth

            // Vertical lines
            path.move(to: CGPoint(x: cellSize, y: 0))
            path.addLine(to: CGPoint(x: cellSize, y: size.height))
            path.move(to: CGPoint(x: cellSize * 2, y: 0))
            path.addLine(to: CGPoint(x: cellSize * 2, y: size.height))

            // Horizontal lines
            path.move(to: CGPoint(x: 0, y: cellSize))
            path.addLine(to: CGPoint(x: size.width, y: cellSize))
            path.move(to: CGPoint(x: 0, y: cellSize * 2))
            path.addLine(to: CGPoint(x: size.width, y: cellSize * 2))

            path.stroke()

            // Draw X's and O's
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 60, weight: .bold),
                .foregroundColor: UIColor.label
            ]

            for (index, player) in game.board.enumerated() {
                guard let player = player else { continue }

                let row = index / 3
                let col = index % 3
                let x = CGFloat(col) * cellSize
                let y = CGFloat(row) * cellSize

                let text = player.rawValue as NSString
                let textSize = text.size(withAttributes: attributes)
                let textRect = CGRect(
                    x: x + (cellSize - textSize.width) / 2,
                    y: y + (cellSize - textSize.height) / 2,
                    width: textSize.width,
                    height: textSize.height
                )

                // Color code the players
                var coloredAttributes = attributes
                coloredAttributes[.foregroundColor] = player == .x ? UIColor.systemBlue : UIColor.systemRed

                text.draw(in: textRect, withAttributes: coloredAttributes)
            }
        }
    }

    // MARK: - MSMessagesAppViewController Overrides

    override func willBecomeActive(with conversation: MSConversation) {
        super.willBecomeActive(with: conversation)

        // Load game state from selected message
        if let message = conversation.selectedMessage,
           let url = message.url,
           let components = URLComponents(url: url, resolvingAgainstBaseURL: false) {
            game = GameModel(from: components.queryItems)
            updateUI()
        }
    }

    override func didReceive(_ message: MSMessage, conversation: MSConversation) {
        super.didReceive(message, conversation: conversation)

        // Load game state from received message
        if let url = message.url,
           let components = URLComponents(url: url, resolvingAgainstBaseURL: false) {
            game = GameModel(from: components.queryItems)
            updateUI()
        }
    }
}
