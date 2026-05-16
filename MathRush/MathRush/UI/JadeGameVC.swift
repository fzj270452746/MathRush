import UIKit
import SpriteKit

final class JadeGameVC: JadeBaseVC {
    var onExit: (() -> Void)?
    private let mode: JadeMode
    private let store: JadeStore
    private let audio: JadeAudio
    private var prefs: JadePrefs
    private var record: JadeRecordBook
    private let engine: JadeEngine

    private let targetLabel = UILabel()
    private let scoreLabel = UILabel()
    private let comboLabel = UILabel()
    private let timeLabel = UILabel()
    private let opControl = UISegmentedControl(items: ["+", "-", "×", "÷"])
    private let modeLabel = UILabel()
    private let topCard = UIView()
    private let bottomCard = UIView()
    private let stageView = SKView()
    private let scene = JadeGameScene()
    private var displayLink: CADisplayLink?
    private var lastTick: CFTimeInterval = 0
    private var worldSpeed: Double = 1

    init(mode: JadeMode, store: JadeStore, audio: JadeAudio) {
        self.mode = mode
        self.store = store
        self.audio = audio
        prefs = store.loadPrefs()
        record = store.loadRecord()
        engine = JadeEngine(mode: mode)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        layoutUI()
        setupScene()
        showTutorialHint()
        startLoop()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        stopLoop()
    }

    private func layoutUI() {
        topCard.translatesAutoresizingMaskIntoConstraints = false
        topCard.backgroundColor = palette.background.panel
        topCard.layer.cornerRadius = 16
        topCard.layer.borderWidth = 1
        topCard.layer.borderColor = palette.accent.gold.withAlphaComponent(0.23).cgColor
        shell.addSubview(topCard)

        bottomCard.translatesAutoresizingMaskIntoConstraints = false
        bottomCard.backgroundColor = palette.background.panel
        bottomCard.layer.cornerRadius = 16
        bottomCard.layer.borderWidth = 1
        bottomCard.layer.borderColor = palette.accent.jade.withAlphaComponent(0.22).cgColor
        shell.addSubview(bottomCard)

        [targetLabel, scoreLabel, comboLabel, timeLabel, modeLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            $0.font = fonts.body()
            $0.textColor = palette.ink.primary
            topCard.addSubview($0)
        }
        modeLabel.font = fonts.caption()
        modeLabel.textColor = palette.ink.secondary

        opControl.translatesAutoresizingMaskIntoConstraints = false
        opControl.selectedSegmentIndex = 0
        bottomCard.addSubview(opControl)

        stageView.translatesAutoresizingMaskIntoConstraints = false
        stageView.layer.cornerRadius = metrics.panelRadius
        stageView.layer.borderWidth = 1.2
        stageView.layer.borderColor = palette.accent.gold.withAlphaComponent(0.25).cgColor
        stageView.clipsToBounds = true
        shell.addSubview(stageView)

        let pause = makeButton("Pause")
        pause.translatesAutoresizingMaskIntoConstraints = false
        pause.heightAnchor.constraint(equalToConstant: 46).isActive = true
        pause.addTarget(self, action: #selector(pauseTap), for: .touchUpInside)
        bottomCard.addSubview(pause)

        NSLayoutConstraint.activate([
            topCard.topAnchor.constraint(equalTo: shell.topAnchor, constant: 6),
            topCard.leadingAnchor.constraint(equalTo: shell.leadingAnchor),
            topCard.trailingAnchor.constraint(equalTo: shell.trailingAnchor),
            topCard.heightAnchor.constraint(equalToConstant: 92),

            targetLabel.topAnchor.constraint(equalTo: topCard.topAnchor, constant: 12),
            targetLabel.leadingAnchor.constraint(equalTo: topCard.leadingAnchor, constant: 14),

            scoreLabel.topAnchor.constraint(equalTo: targetLabel.bottomAnchor, constant: 6),
            scoreLabel.leadingAnchor.constraint(equalTo: targetLabel.leadingAnchor),

            comboLabel.topAnchor.constraint(equalTo: scoreLabel.bottomAnchor, constant: 6),
            comboLabel.leadingAnchor.constraint(equalTo: targetLabel.leadingAnchor),

            timeLabel.centerYAnchor.constraint(equalTo: targetLabel.centerYAnchor),
            timeLabel.trailingAnchor.constraint(equalTo: topCard.trailingAnchor, constant: -12),

            modeLabel.topAnchor.constraint(equalTo: timeLabel.bottomAnchor, constant: 4),
            modeLabel.trailingAnchor.constraint(equalTo: timeLabel.trailingAnchor),

            stageView.topAnchor.constraint(equalTo: topCard.bottomAnchor, constant: 12),
            stageView.leadingAnchor.constraint(equalTo: shell.leadingAnchor),
            stageView.trailingAnchor.constraint(equalTo: shell.trailingAnchor),
            {
                let c = stageView.heightAnchor.constraint(equalTo: stageView.widthAnchor, multiplier: 8.0 / 6.0)
                c.priority = .defaultHigh
                return c
            }(),

            bottomCard.topAnchor.constraint(equalTo: stageView.bottomAnchor, constant: 12),
            bottomCard.leadingAnchor.constraint(equalTo: shell.leadingAnchor),
            bottomCard.trailingAnchor.constraint(equalTo: shell.trailingAnchor),
            bottomCard.bottomAnchor.constraint(equalTo: shell.bottomAnchor),
            bottomCard.heightAnchor.constraint(equalToConstant: 62),

            opControl.centerYAnchor.constraint(equalTo: bottomCard.centerYAnchor),
            opControl.leadingAnchor.constraint(equalTo: bottomCard.leadingAnchor, constant: 12),
            opControl.heightAnchor.constraint(equalToConstant: 38),
            opControl.trailingAnchor.constraint(equalTo: pause.leadingAnchor, constant: -10),

            pause.centerYAnchor.constraint(equalTo: bottomCard.centerYAnchor),
            pause.trailingAnchor.constraint(equalTo: bottomCard.trailingAnchor, constant: -12),
            pause.widthAnchor.constraint(equalToConstant: 108)
        ])
    }

    private func setupScene() {
        scene.size = CGSize(width: 300, height: 400)
        scene.onPathChanged = { [weak self] path in
            self?.submit(path: path)
        }
        stageView.presentScene(scene)
    }

    private func showTutorialHint() {
        let text = "Drag on adjacent tiles, pick operator, match target value."
        let popup = JadePopupVC(title: "How to Play", body: text, primary: "Go", secondary: nil, primaryAction: {}, secondaryAction: nil)
        present(popup, animated: false)
    }

    private func startLoop() {
        let link = CADisplayLink(target: self, selector: #selector(frameTick(_:)))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    private func stopLoop() {
        displayLink?.invalidate()
        displayLink = nil
    }

    @objc private func frameTick(_ link: CADisplayLink) {
        if lastTick == 0 { lastTick = link.timestamp }
        let delta = (link.timestamp - lastTick) * worldSpeed
        lastTick = link.timestamp

        Task { [weak self] in
            guard let self else { return }
            let snap = await self.engine.tick(delta: delta)
            await MainActor.run {
                self.render(state: snap)
                self.worldSpeed = snap.feverLeft > 0 ? 0.72 : 1
                if snap.isOver {
                    self.gameOver(score: snap.score)
                }
            }
        }
    }

    private func render(state: JadeBoardState) {
        targetLabel.text = "Target: \(state.target)"
        scoreLabel.text = "Score: \(state.score)"
        comboLabel.text = "Combo: x\(max(1, state.combo))"
        timeLabel.text = mode == .classic ? "Classic" : String(format: "Time %.0f", state.timeLeft)
        modeLabel.text = modeText()
        opControl.isEnabled = mode != .formula
        scene.render(state: state)
    }

    private func submit(path: [JadePoint]) {
        guard !path.isEmpty else { return }
        let op = pickedOp()
        Task { [weak self] in
            guard let self else { return }
            let result = await self.engine.submit(path: path, op: op)
            let snap = await self.engine.snapshot()
            await MainActor.run {
                self.render(state: snap)
                self.scene.showFormulaTrail(text: "\(result.expressionText) = \(result.value)", success: result.reachedTarget)
                if result.reachedTarget {
                    self.scene.playPathSweep(path: path)
                    self.scene.playClearBurst(points: result.cleared)
                    self.audio.play(.clear, enabled: self.prefs.soundOn)
                } else {
                    self.audio.play(.fail, enabled: self.prefs.soundOn)
                }
            }
        }
    }

    private func pickedOp() -> JadeOp {
        switch opControl.selectedSegmentIndex {
        case 1: return .sub
        case 2: return .mul
        case 3: return .div
        default: return .add
        }
    }

    @objc private func pauseTap() {
        let popup = JadePopupVC(
            title: "Paused",
            body: "Take a breath. Continue or exit.",
            primary: "Continue",
            secondary: "Exit",
            primaryAction: {},
            secondaryAction: { [weak self] in self?.onExit?() }
        )
        present(popup, animated: true)
    }

    private func gameOver(score: Int) {
        stopLoop()
        record.runs += 1
        if mode == .classic || mode == .puzzle || mode == .formula {
            record.bestClassic = max(record.bestClassic, score)
        } else {
            record.bestTimed = max(record.bestTimed, score)
        }
        store.saveRecord(record)
        audio.play(.over, enabled: prefs.soundOn)

        let popup = JadePopupVC(
            title: "Game Over",
            body: "Final score: \(score)",
            primary: "Play Again",
            secondary: "Home",
            primaryAction: { [weak self] in
                guard let self else { return }
                let next = JadeGameVC(mode: self.mode, store: self.store, audio: self.audio)
                next.onExit = self.onExit
                var stack = self.navigationController?.viewControllers ?? []
                if !stack.isEmpty {
                    stack.removeLast()
                }
                stack.append(next)
                self.navigationController?.setViewControllers(stack, animated: false)
            },
            secondaryAction: { [weak self] in self?.onExit?() }
        )
        present(popup, animated: true)
    }

    private func modeText() -> String {
        switch mode {
        case .classic: return "Mode: Classic Rush"
        case .timed: return "Mode: Timed Rush"
        case .puzzle: return "Mode: Puzzle Math"
        case .formula: return "Mode: Formula Challenge"
        }
    }
}
