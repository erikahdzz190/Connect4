//
//  ContentView.swift
//  Connect4
//
//  Created by Erika Hernandez on 9/19/25.
//

import SwiftUI

enum Player {
    case purple, cyan
    
    var color: Color {
        switch self {
        case .purple: return .purple
        case .cyan: return .cyan
        }
    }
    
    var name: String {
        self == .purple ? "Player 1" : "Player 2"
    }
}

enum Slot {
    case empty, purple, cyan
}

struct ContentView: View {
    private let rows = 6
    private let cols = 7
    
    @State private var board: [[Slot]]
    @State private var currentPlayer: Player = .purple
    @State private var winner: Player? = nil
    @State private var isDraw: Bool = false
    @State private var showAlert = false
    
    init() {
        _board = State(initialValue: Array(
            repeating: Array(repeating: .empty, count: 7),
            count: 6
        ))
    }
    
    var body: some View {
        VStack {
            Text("☘️ C O N N E C T 4 ☘️")
                .font(.largeTitle).bold()
                .padding(.bottom)
            
            // Show current player
            Text("\(currentPlayer.name)'s Turn")
                .font(.title2)
                .bold() // make it bold
                .foregroundColor(currentPlayer.color)
                .padding(.bottom)
            
            // Game board
            VStack(spacing: 4) {
                ForEach((0..<rows).reversed(), id: \.self) { row in
                    HStack(spacing: 4) {
                        ForEach(0..<cols, id: \.self) { col in
                            ZStack {
                                Circle()
                                    .foregroundColor(.pink) // Board background
                                    .frame(width: 50, height: 50)
                                
                                if board[row][col] != .empty {
                                    Circle()
                                        .fill(board[row][col] == .purple ? Color.purple : Color.cyan)
                                        .frame(width: 45, height: 45)
                                        .transition(.move(edge: .top))
                                        .animation(.easeIn(duration: 0.4), value: board)
                                }
                            }
                            .onTapGesture {
                                dropDisc(in: col)
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .alert(isPresented: $showAlert) {
            if isDraw {
                return Alert(
                    title: Text("🤝 It's a Draw!"),
                    message: Text("No more moves left."),
                    dismissButton: .default(Text("Play Again")) {
                        resetBoard()
                    }
                )
            } else {
                return Alert(
                    title: Text("Winner Winner Chicken Dinner! 🐔"),
                    message: Text("\(winner?.name ?? "") wins the game!"),
                    dismissButton: .default(Text("Play Again 🥳")) {
                        resetBoard()
                    }
                )
            }
        }
    }
    
    private func dropDisc(in col: Int) {
        guard winner == nil, !isDraw else { return }
        
        if let row = (0..<rows).first(where: { board[$0][col] == .empty }) {
            withAnimation {
                board[row][col] = currentPlayer == .purple ? .purple : .cyan
            }
            
            if checkWinner(for: currentPlayer) {
                winner = currentPlayer
                isDraw = false
                showAlert = true
            } else if boardJoinedFlat().allSatisfy({ $0 != .empty }) {
                // Board full = draw
                isDraw = true
                showAlert = true
            } else {
                // Switch turns
                currentPlayer = currentPlayer == .purple ? .cyan : .purple
            }
        }
    }
    
    private func boardJoinedFlat() -> [Slot] {
        return board.flatMap { $0 }
    }
    
    private func checkWinner(for player: Player) -> Bool {
        let slot: Slot = (player == .purple) ? .purple : .cyan
        
        for row in 0..<rows {
            for col in 0..<cols {
                if checkDirection(row: row, col: col, dRow: 1, dCol: 0, slot: slot) || // vertical
                   checkDirection(row: row, col: col, dRow: 0, dCol: 1, slot: slot) || // horizontal
                   checkDirection(row: row, col: col, dRow: 1, dCol: 1, slot: slot) || // diagonal down-right
                   checkDirection(row: row, col: col, dRow: 1, dCol: -1, slot: slot) { // diagonal down-left
                    return true
                }
            }
        }
        return false
    }
    
    private func checkDirection(row: Int, col: Int, dRow: Int, dCol: Int, slot: Slot) -> Bool {
        var count = 0
        var r = row
        var c = col
        for _ in 0..<4 {
            if r >= 0 && r < rows && c >= 0 && c < cols && board[r][c] == slot {
                count += 1
                r += dRow
                c += dCol
            } else {
                break
            }
        }
        return count == 4
    }
    
    private func resetBoard() {
        board = Array(repeating: Array(repeating: .empty, count: cols), count: rows)
        currentPlayer = .purple
        winner = nil
        isDraw = false
    }
}

#Preview {
    ContentView()
}
