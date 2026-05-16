import Foundation

actor JadeEngine {
    private var state: JadeBoardState
    private var dropAccumulator: TimeInterval = 0
    private var rushClock: TimeInterval = 0
    private var puzzleLeft = 8
    private var formulaOps: [JadeOp] = [.add]
    private var formulaIndex = 0

    init(mode: JadeMode, rows: Int = 8, cols: Int = 6) {
        let grid = Array(repeating: Array<JadeTile?>(repeating: nil, count: cols), count: rows)
        let baseTime: TimeInterval
        switch mode {
        case .classic: baseTime = 9999
        case .timed: baseTime = 90
        case .puzzle: baseTime = 120
        case .formula: baseTime = 110
        }

        state = JadeBoardState(
            rows: rows,
            cols: cols,
            grid: grid,
            target: Int.random(in: 6...18),
            score: 0,
            combo: 0,
            timeLeft: baseTime,
            mode: mode,
            feverLeft: 0,
            isOver: false
        )
        if mode == .formula {
            formulaOps = [.add, .sub, .mul, .add, .div]
        }
    }

    func snapshot() -> JadeBoardState { state }

    func tick(delta: TimeInterval) -> JadeBoardState {
        guard !state.isOver else { return state }
        dropAccumulator += delta

        if state.mode != .classic {
            state.timeLeft = max(0, state.timeLeft - delta)
            if state.timeLeft <= 0 {
                state.isOver = true
                return state
            }
        }

        if rushClock > 0 {
            rushClock -= delta
        }
        state.feverLeft = max(0, rushClock)

        let spawnGap = rushClock > 0 ? 0.95 : 1.45
        if dropAccumulator >= spawnGap {
            dropAccumulator = 0
            if !spawnTile() {
                state.isOver = true
            }
        }
        return state
    }

    func submit(path: [JadePoint], op: JadeOp) -> JadeRoundResult {
        guard !state.isOver, path.count >= 2 else {
            return JadeRoundResult(cleared: [], reachedTarget: false, expressionText: "", value: 0)
        }

        guard isPathValid(path) else {
            state.combo = 0
            return JadeRoundResult(cleared: [], reachedTarget: false, expressionText: "", value: 0)
        }

        var numbers: [Int] = []
        for point in path {
            guard let tile = tile(at: point) else { continue }
            switch tile.kind {
            case .number(let value, _):
                numbers.append(value)
            case .wild:
                numbers.append(max(1, state.target - numbers.reduce(0, +)))
            case .mulLock:
                numbers.append(2)
            case .time:
                numbers.append(1)
            case .bomb:
                numbers.append(0)
            }
        }

        guard !numbers.isEmpty else {
            return JadeRoundResult(cleared: [], reachedTarget: false, expressionText: "", value: 0)
        }

        var finalOp = path.contains(where: { point in
            if case .mulLock = tile(at: point)?.kind { return true }
            return false
        }) ? JadeOp.mul : op
        if state.mode == .formula {
            finalOp = formulaOps[formulaIndex]
        }

        let value = evaluate(numbers: numbers, op: finalOp)
        let expression = numbers.map(String.init).joined(separator: " \(finalOp.rawValue) ")

        guard value == state.target else {
            state.combo = 0
            return JadeRoundResult(cleared: [], reachedTarget: false, expressionText: expression, value: value)
        }

        var clearSet = Set(path)
        for point in path {
            if case .bomb = tile(at: point)?.kind {
                for row in max(0, point.row - 1)...min(state.rows - 1, point.row + 1) {
                    for col in max(0, point.col - 1)...min(state.cols - 1, point.col + 1) {
                        clearSet.insert(JadePoint(row: row, col: col))
                    }
                }
            }
            if case .time = tile(at: point)?.kind {
                state.timeLeft += 6
            }
        }

        for point in clearSet {
            state.grid[point.row][point.col] = nil
        }
        settleBoard()

        state.combo += 1
        if state.combo >= 4 {
            rushClock = 5
            state.feverLeft = rushClock
        }
        state.score += (100 + clearSet.count * 14) * max(1, state.combo)
        state.target = Int.random(in: 6...24)

        if state.mode == .puzzle {
            puzzleLeft -= 1
            if puzzleLeft <= 0 {
                state.isOver = true
            }
        }

        if state.mode == .formula {
            formulaIndex = min(formulaIndex + 1, formulaOps.count - 1)
        }

        if state.mode != .classic {
            state.timeLeft += 1.5
        }

        return JadeRoundResult(cleared: Array(clearSet), reachedTarget: true, expressionText: expression, value: value)
    }

    private func spawnTile() -> Bool {
        let col = Int.random(in: 0..<state.cols)
        guard state.grid[0][col] == nil else { return false }
        state.grid[0][col] = JadeTile(id: UUID(), kind: randomKind())
        settleBoard()
        return true
    }

    private func randomKind() -> JadeTileKind {
        let roll = Int.random(in: 0..<100)
        if roll < 75 {
            let value = Int.random(in: 1...9)
            let suit = JadeSuit.allCases.randomElement() ?? .wan
            return .number(value, suit)
        }
        if roll < 83 { return .wild }
        if roll < 89 { return .bomb }
        if roll < 95 { return .time }
        return .mulLock
    }

    private func settleBoard() {
        for col in 0..<state.cols {
            var stack: [JadeTile] = []
            for row in 0..<state.rows {
                if let tile = state.grid[row][col] {
                    stack.append(tile)
                }
            }
            for row in 0..<state.rows {
                state.grid[row][col] = nil
            }
            for (index, tile) in stack.reversed().enumerated() {
                let row = state.rows - 1 - index
                state.grid[row][col] = tile
            }
        }
    }

    private func tile(at point: JadePoint) -> JadeTile? {
        guard point.row >= 0, point.row < state.rows, point.col >= 0, point.col < state.cols else { return nil }
        return state.grid[point.row][point.col]
    }

    private func isPathValid(_ path: [JadePoint]) -> Bool {
        var visited = Set<JadePoint>()
        for (index, point) in path.enumerated() {
            guard tile(at: point) != nil else { return false }
            if visited.contains(point) { return false }
            visited.insert(point)
            if index == 0 { continue }
            let prev = path[index - 1]
            let rowGap = abs(prev.row - point.row)
            let colGap = abs(prev.col - point.col)
            if rowGap + colGap != 1 { return false }
        }
        return true
    }

    private func evaluate(numbers: [Int], op: JadeOp) -> Int {
        guard let first = numbers.first else { return 0 }
        return numbers.dropFirst().reduce(first) { partial, value in
            switch op {
            case .add:
                return partial + value
            case .sub:
                return partial - value
            case .mul:
                return partial * value
            case .div:
                guard value != 0 else { return partial }
                return partial / value
            }
        }
    }
}
