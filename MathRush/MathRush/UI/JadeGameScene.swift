import SpriteKit

final class JadeGameScene: SKScene {
    var onPathChanged: (([JadePoint]) -> Void)?
    private(set) var path: [JadePoint] = []
    private var tileNodes: [JadePoint: SKShapeNode] = [:]
    private var tileIds: [JadePoint: UUID] = [:]
    private let liveTrail = SKShapeNode()
    private var rows = 8
    private var cols = 6
    private let feverGlow = SKShapeNode(rectOf: .zero, cornerRadius: 16)

    override func didMove(to view: SKView) {
        scaleMode = .resizeFill
        backgroundColor = .clear
        setupFeverLayer()
        setupTrailLayer()
    }

    func render(state: JadeBoardState) {
        rows = state.rows
        cols = state.cols
        if tileNodes.isEmpty { drawGrid() }
        feverGlow.alpha = CGFloat(min(0.45, state.feverLeft * 0.08))
        for row in 0..<rows {
            for col in 0..<cols {
                let point = JadePoint(row: row, col: col)
                guard let node = tileNodes[point] else { continue }
                node.removeAllChildren()
                if let tile = state.grid[row][col] {
                    node.alpha = 1
                    node.fillColor = color(for: tile)
                    node.strokeColor = borderColor(for: tile)
                    node.lineWidth = 2.4

                    let face = SKShapeNode(rectOf: CGSize(width: rectWidth(node) * 0.84, height: rectHeight(node) * 0.84), cornerRadius: 8)
                    face.fillColor = faceColor(for: tile)
                    face.strokeColor = SKColor.white.withAlphaComponent(0.18)
                    face.lineWidth = 1
                    face.position = faceCenter(in: node)
                    node.addChild(face)

                    let grain = SKShapeNode(rectOf: CGSize(width: rectWidth(node) * 0.72, height: 1.2), cornerRadius: 0.6)
                    grain.fillColor = SKColor.black.withAlphaComponent(0.06)
                    grain.strokeColor = .clear
                    grain.position = CGPoint(x: faceCenter(in: node).x, y: rectHeight(node) * 0.44)
                    node.addChild(grain)

                    drawFaceGlyph(tile: tile, in: node)

                    animateSpawnIfNeeded(node: node, point: point, tileId: tile.id)
                } else {
                    node.alpha = 0.15
                    node.fillColor = .darkGray
                    node.strokeColor = .white.withAlphaComponent(0.2)
                    tileIds[point] = nil
                }
            }
        }
    }

    private func drawGrid() {
        removeAllChildren()
        tileNodes.removeAll()

        let cell = min(size.width / CGFloat(cols), size.height / CGFloat(rows))
        let boardW = cell * CGFloat(cols)
        let boardH = cell * CGFloat(rows)
        let left = (size.width - boardW) * 0.5
        let bottom = (size.height - boardH) * 0.5

        for row in 0..<rows {
            for col in 0..<cols {
                let rect = CGRect(x: 0, y: 0, width: cell - 6, height: cell - 6)
                let node = SKShapeNode(rect: rect, cornerRadius: 10)
                node.position = CGPoint(x: left + CGFloat(col) * cell + 3, y: bottom + CGFloat(rows - row - 1) * cell + 3)
                node.lineWidth = 2
                node.strokeColor = .white.withAlphaComponent(0.2)
                addChild(node)
                tileNodes[JadePoint(row: row, col: col)] = node
            }
        }
        addChild(feverGlow)
        feverGlow.zPosition = 200
        feverGlow.position = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
        feverGlow.path = CGPath(roundedRect: CGRect(x: -boardW * 0.48, y: -boardH * 0.48, width: boardW * 0.96, height: boardH * 0.96), cornerWidth: 18, cornerHeight: 18, transform: nil)
        addChild(liveTrail)
        liveTrail.zPosition = 240
    }

    func showFormulaTrail(text: String, success: Bool) {
        let label = SKLabelNode(text: text)
        label.fontName = "AvenirNext-Bold"
        label.fontSize = 24
        label.fontColor = success ? SKColor(red: 0.95, green: 0.94, blue: 0.44, alpha: 1) : SKColor(red: 0.97, green: 0.54, blue: 0.56, alpha: 1)
        label.position = CGPoint(x: size.width * 0.5, y: size.height * 0.55)
        label.zPosition = 300
        addChild(label)

        let move = SKAction.moveBy(x: 0, y: 48, duration: 0.55)
        let fade = SKAction.fadeOut(withDuration: 0.55)
        label.run(.sequence([.group([move, fade]), .removeFromParent()]))
    }

    func playClearBurst(points: [JadePoint]) {
        for point in points {
            guard let node = tileNodes[point] else { continue }
            let center = CGPoint(x: node.position.x + node.frame.width * 0.5, y: node.position.y + node.frame.height * 0.5)
            for _ in 0..<8 {
                let dot = SKShapeNode(circleOfRadius: CGFloat.random(in: 1.8...3.1))
                dot.fillColor = SKColor(red: 0.97, green: 0.86, blue: 0.47, alpha: 1)
                dot.strokeColor = .clear
                dot.position = center
                dot.zPosition = 260
                addChild(dot)

                let dx = CGFloat.random(in: -26...26)
                let dy = CGFloat.random(in: -26...26)
                let move = SKAction.moveBy(x: dx, y: dy, duration: 0.28)
                let fade = SKAction.fadeOut(withDuration: 0.28)
                dot.run(.sequence([.group([move, fade]), .removeFromParent()]))
            }
        }
    }

    func playPathSweep(path: [JadePoint]) {
        guard path.count >= 2 else { return }
        let points = path.compactMap(centerForPoint(_:))
        guard points.count >= 2 else { return }

        let route = CGMutablePath()
        route.move(to: points[0])
        for point in points.dropFirst() {
            route.addLine(to: point)
        }

        let sweep = SKShapeNode(path: route)
        sweep.lineWidth = 6
        sweep.strokeColor = SKColor(red: 0.99, green: 0.93, blue: 0.60, alpha: 1)
        sweep.glowWidth = 11
        sweep.lineCap = .round
        sweep.zPosition = 280
        addChild(sweep)

        let appear = SKAction.fadeAlpha(to: 1, duration: 0.05)
        let vanish = SKAction.fadeOut(withDuration: 0.22)
        sweep.alpha = 0
        sweep.run(.sequence([appear, vanish, .removeFromParent()]))
    }

    private func setupFeverLayer() {
        feverGlow.fillColor = SKColor(red: 0.97, green: 0.83, blue: 0.33, alpha: 0.2)
        feverGlow.strokeColor = SKColor(red: 0.99, green: 0.93, blue: 0.56, alpha: 0.9)
        feverGlow.lineWidth = 2.4
        feverGlow.alpha = 0
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        path.removeAll()
        handleTouch(touches)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        handleTouch(touches)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        onPathChanged?(path)
        path.removeAll()
        highlightPath()
    }

    private func handleTouch(_ touches: Set<UITouch>) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        guard let point = pointForLocation(location) else { return }
        if path.last == point { return }
        if path.contains(point) { return }
        if let last = path.last {
            let d = abs(last.row - point.row) + abs(last.col - point.col)
            guard d == 1 else { return }
        }
        path.append(point)
        highlightPath()
    }

    private func highlightPath() {
        for (point, node) in tileNodes {
            node.glowWidth = 0
            node.childNode(withName: "sel-ring")?.removeFromParent()
            node.removeAction(forKey: "sel-scale")

            if path.contains(point) {
                let ringRect = CGRect(x: 1.5, y: 1.5, width: rectWidth(node) - 3, height: rectHeight(node) - 3)
                let ring = SKShapeNode(rect: ringRect, cornerRadius: 10)
                ring.name = "sel-ring"
                ring.strokeColor = SKColor.white.withAlphaComponent(0.88)
                ring.lineWidth = 2
                ring.fillColor = .clear
                ring.zPosition = 120
                node.addChild(ring)

                let scale = SKAction.scale(to: 1.03, duration: 0.08)
                scale.timingMode = .easeOut
                node.run(scale, withKey: "sel-scale")
            } else {
                let reset = SKAction.scale(to: 1.0, duration: 0.08)
                reset.timingMode = .easeOut
                node.run(reset, withKey: "sel-scale")
            }
        }
        redrawLiveTrail()
    }

    private func redrawLiveTrail() {
        guard path.count >= 2 else {
            liveTrail.path = nil
            return
        }
        let points = path.compactMap(centerForPoint(_:))
        guard points.count >= 2 else {
            liveTrail.path = nil
            return
        }
        let route = CGMutablePath()
        route.move(to: points[0])
        for point in points.dropFirst() {
            route.addLine(to: point)
        }
        liveTrail.path = route
    }

    private func pointForLocation(_ location: CGPoint) -> JadePoint? {
        let cell = min(size.width / CGFloat(cols), size.height / CGFloat(rows))
        let boardW = cell * CGFloat(cols)
        let boardH = cell * CGFloat(rows)
        let left = (size.width - boardW) * 0.5
        let bottom = (size.height - boardH) * 0.5
        guard location.x >= left, location.x <= left + boardW, location.y >= bottom, location.y <= bottom + boardH else {
            return nil
        }
        let col = Int((location.x - left) / cell)
        let yIndex = Int((location.y - bottom) / cell)
        let row = rows - yIndex - 1
        guard row >= 0, row < rows, col >= 0, col < cols else { return nil }
        return JadePoint(row: row, col: col)
    }

    private func color(for tile: JadeTile) -> SKColor {
        switch tile.kind {
        case .number(_, _):
            switch suit(for: tile) {
            case .wan:
                return SKColor(red: 0.96, green: 0.94, blue: 0.86, alpha: 1)
            case .tiao:
                return SKColor(red: 0.93, green: 0.97, blue: 0.90, alpha: 1)
            case .tong:
                return SKColor(red: 0.92, green: 0.96, blue: 0.99, alpha: 1)
            }
        case .wild:
            return SKColor(red: 0.70, green: 0.92, blue: 0.55, alpha: 1)
        case .bomb:
            return SKColor(red: 0.95, green: 0.53, blue: 0.48, alpha: 1)
        case .time:
            return SKColor(red: 0.95, green: 0.80, blue: 0.45, alpha: 1)
        case .mulLock:
            return SKColor(red: 0.75, green: 0.72, blue: 0.98, alpha: 1)
        }
    }

    private func drawFaceGlyph(tile: JadeTile, in node: SKShapeNode) {
        switch tile.kind {
        case .number(let value, let suit):
            drawSuitPips(value: value, suit: suit, in: node)
        case .wild:
            drawSpecial(text: "中", color: SKColor(red: 0.13, green: 0.45, blue: 0.18, alpha: 1), in: node)
        case .bomb:
            drawSpecial(text: "爆", color: SKColor(red: 0.58, green: 0.14, blue: 0.10, alpha: 1), in: node)
        case .time:
            drawSpecial(text: "时", color: SKColor(red: 0.58, green: 0.41, blue: 0.10, alpha: 1), in: node)
        case .mulLock:
            drawSpecial(text: "×", color: SKColor(red: 0.25, green: 0.18, blue: 0.50, alpha: 1), in: node)
        }
    }

    private func drawSpecial(text: String, color: SKColor, in node: SKShapeNode) {
        let label = SKLabelNode(text: text)
        label.fontSize = 28
        label.fontColor = color
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.fontName = "PingFangSC-Semibold"
        label.position = faceCenter(in: node)
        node.addChild(label)
    }

    private func drawSuitPips(value: Int, suit: JadeSuit, in node: SKShapeNode) {
        if suit == .wan {
            drawWanGlyph(value: value, in: node)
            return
        }
        let layout = pipLayout(for: value)
        for point in layout {
            let pip = pipNode(suit: suit)
            pip.position = CGPoint(
                x: rectWidth(node) * point.x + faceOffsetX(),
                y: rectHeight(node) * point.y
            )
            node.addChild(pip)
        }
    }

    private func drawWanGlyph(value: Int, in node: SKShapeNode) {
        let container = SKNode()
        container.position = faceCenter(in: node)

        let top = SKLabelNode(text: "\(value)")
        top.fontSize = 24
        top.fontName = "PingFangSC-Semibold"
        top.fontColor = SKColor(red: 0.62, green: 0.14, blue: 0.13, alpha: 1)
        top.verticalAlignmentMode = .center
        top.position = CGPoint(x: 0, y: 13)

        let bottom = SKLabelNode(text: "萬")
        bottom.fontSize = 24
        bottom.fontName = "PingFangSC-Semibold"
        bottom.fontColor = SKColor(red: 0.62, green: 0.14, blue: 0.13, alpha: 1)
        bottom.verticalAlignmentMode = .center
        bottom.position = CGPoint(x: 0, y: -13)

        container.addChild(top)
        container.addChild(bottom)
        node.addChild(container)
    }

    private func pipNode(suit: JadeSuit) -> SKNode {
        switch suit {
        case .tong:
            let dot = SKShapeNode(circleOfRadius: 6.5)
            dot.fillColor = SKColor(red: 0.20, green: 0.43, blue: 0.76, alpha: 1)
            dot.strokeColor = SKColor(red: 0.11, green: 0.26, blue: 0.49, alpha: 1)
            dot.lineWidth = 1.2
            let core = SKShapeNode(circleOfRadius: 2)
            core.fillColor = .white
            core.strokeColor = .clear
            dot.addChild(core)
            return dot
        case .tiao:
            let bamboo = SKShapeNode(rectOf: CGSize(width: 8, height: 18), cornerRadius: 3.5)
            bamboo.fillColor = SKColor(red: 0.18, green: 0.57, blue: 0.24, alpha: 1)
            bamboo.strokeColor = SKColor(red: 0.11, green: 0.37, blue: 0.16, alpha: 1)
            bamboo.lineWidth = 1
            return bamboo
        case .wan:
            return SKNode()
        }
    }

    private func pipLayout(for value: Int) -> [CGPoint] {
        switch value {
        case 1: return [CGPoint(x: 0.5, y: 0.5)]
        case 2: return [CGPoint(x: 0.5, y: 0.68), CGPoint(x: 0.5, y: 0.32)]
        case 3: return [CGPoint(x: 0.5, y: 0.72), CGPoint(x: 0.5, y: 0.5), CGPoint(x: 0.5, y: 0.28)]
        case 4: return [CGPoint(x: 0.36, y: 0.68), CGPoint(x: 0.64, y: 0.68), CGPoint(x: 0.36, y: 0.32), CGPoint(x: 0.64, y: 0.32)]
        case 5: return [CGPoint(x: 0.36, y: 0.68), CGPoint(x: 0.64, y: 0.68), CGPoint(x: 0.5, y: 0.5), CGPoint(x: 0.36, y: 0.32), CGPoint(x: 0.64, y: 0.32)]
        case 6: return [CGPoint(x: 0.36, y: 0.74), CGPoint(x: 0.64, y: 0.74), CGPoint(x: 0.36, y: 0.5), CGPoint(x: 0.64, y: 0.5), CGPoint(x: 0.36, y: 0.26), CGPoint(x: 0.64, y: 0.26)]
        case 7: return [CGPoint(x: 0.5, y: 0.82), CGPoint(x: 0.36, y: 0.68), CGPoint(x: 0.64, y: 0.68), CGPoint(x: 0.5, y: 0.5), CGPoint(x: 0.36, y: 0.32), CGPoint(x: 0.64, y: 0.32), CGPoint(x: 0.5, y: 0.18)]
        case 8: return [CGPoint(x: 0.36, y: 0.78), CGPoint(x: 0.64, y: 0.78), CGPoint(x: 0.36, y: 0.6), CGPoint(x: 0.64, y: 0.6), CGPoint(x: 0.36, y: 0.4), CGPoint(x: 0.64, y: 0.4), CGPoint(x: 0.36, y: 0.22), CGPoint(x: 0.64, y: 0.22)]
        default: return [CGPoint(x: 0.36, y: 0.78), CGPoint(x: 0.5, y: 0.78), CGPoint(x: 0.64, y: 0.78), CGPoint(x: 0.36, y: 0.58), CGPoint(x: 0.5, y: 0.58), CGPoint(x: 0.64, y: 0.58), CGPoint(x: 0.36, y: 0.32), CGPoint(x: 0.5, y: 0.32), CGPoint(x: 0.64, y: 0.32)]
        }
    }

    private func stripeColor(for tile: JadeTile) -> SKColor {
        switch suit(for: tile) {
        case .wan: return SKColor(red: 0.88, green: 0.25, blue: 0.23, alpha: 1)
        case .tiao: return SKColor(red: 0.22, green: 0.66, blue: 0.29, alpha: 1)
        case .tong: return SKColor(red: 0.22, green: 0.49, blue: 0.81, alpha: 1)
        }
    }

    private func borderColor(for tile: JadeTile) -> SKColor {
        switch suit(for: tile) {
        case .wan: return SKColor(red: 0.76, green: 0.39, blue: 0.29, alpha: 1)
        case .tiao: return SKColor(red: 0.28, green: 0.60, blue: 0.30, alpha: 1)
        case .tong: return SKColor(red: 0.31, green: 0.49, blue: 0.70, alpha: 1)
        }
    }

    private func faceColor(for tile: JadeTile) -> SKColor {
        switch tile.kind {
        case .number:
            return SKColor.white.withAlphaComponent(0.24)
        case .wild:
            return SKColor.white.withAlphaComponent(0.20)
        case .bomb:
            return SKColor.white.withAlphaComponent(0.15)
        case .time:
            return SKColor.white.withAlphaComponent(0.18)
        case .mulLock:
            return SKColor.white.withAlphaComponent(0.20)
        }
    }

    private func suit(for tile: JadeTile) -> JadeSuit {
        if case .number(_, let suit) = tile.kind {
            return suit
        }
        return .wan
    }

    private func rectWidth(_ node: SKShapeNode) -> CGFloat {
        node.frame.width
    }

    private func rectHeight(_ node: SKShapeNode) -> CGFloat {
        node.frame.height
    }

    private func faceOffsetX() -> CGFloat {
        3
    }

    private func faceCenter(in node: SKShapeNode) -> CGPoint {
        CGPoint(x: rectWidth(node) * 0.5 + faceOffsetX(), y: rectHeight(node) * 0.5)
    }

    private func animateSpawnIfNeeded(node: SKShapeNode, point: JadePoint, tileId: UUID) {
        if tileIds[point] == tileId { return }
        tileIds[point] = tileId
        node.removeAllActions()
        node.setScale(0.72)
        node.zRotation = 0.08
        node.alpha = 0.0
        let fade = SKAction.fadeAlpha(to: 1, duration: 0.12)
        let pop = SKAction.scale(to: 1.03, duration: 0.10)
        let settle = SKAction.scale(to: 1.0, duration: 0.08)
        let unrotate = SKAction.rotate(toAngle: 0, duration: 0.16)
        let seq = SKAction.sequence([pop, settle])
        node.run(.group([fade, seq, unrotate]))
    }

    private func setupTrailLayer() {
        liveTrail.strokeColor = SKColor(red: 0.98, green: 0.91, blue: 0.46, alpha: 1)
        liveTrail.lineWidth = 5
        liveTrail.glowWidth = 8
        liveTrail.lineCap = .round
        liveTrail.fillColor = .clear
    }

    private func centerForPoint(_ point: JadePoint) -> CGPoint? {
        guard let node = tileNodes[point] else { return nil }
        return CGPoint(x: node.position.x + node.frame.width * 0.5, y: node.position.y + node.frame.height * 0.5)
    }
}
