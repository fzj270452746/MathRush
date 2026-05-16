import Foundation

enum JadeOp: String, CaseIterable, Codable {
    case add = "+"
    case sub = "-"
    case mul = "×"
    case div = "÷"
}

enum JadeSuit: String, CaseIterable, Codable {
    case wan
    case tiao
    case tong
}

enum JadeTileKind: Codable {
    case number(Int, JadeSuit)
    case wild
    case bomb
    case time
    case mulLock
}

struct JadePoint: Hashable, Codable {
    let row: Int
    let col: Int
}

struct JadeTile: Codable {
    let id: UUID
    var kind: JadeTileKind
}

enum JadeMode: String, Codable {
    case classic
    case timed
    case puzzle
    case formula
}

struct JadeBoardState: Codable {
    let rows: Int
    let cols: Int
    var grid: [[JadeTile?]]
    var target: Int
    var score: Int
    var combo: Int
    var timeLeft: TimeInterval
    var mode: JadeMode
    var feverLeft: TimeInterval
    var isOver: Bool
}

struct JadeRoundResult {
    let cleared: [JadePoint]
    let reachedTarget: Bool
    let expressionText: String
    let value: Int
}
