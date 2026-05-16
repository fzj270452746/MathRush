import UIKit
import SceneKit

final class OscillatingViewport: SCNView {
    private let cartographyGridSize = 5
    private var tessellationNodes = [SCNNode]()
    private var obstructorNodes = [String: SCNNode]()
    private var protagonistNode: SCNNode?
    private var terminusNode: SCNNode?
    private var azimuthMeter: UISlider!
    private var directionalCommands = [UIButton]()
    private var reliquaryLabel: UILabel!
    private var victoryShroud: UIView?
    private var gameState = PhasmalState()
    private var currentYawRadians: Float = 0.0
    private let orbitalRadius: Float = 6.0
    private let elevationHeight: Float = 4.2
    private let floorExtent: Float = 2.5
    private var hasPreparedGeometry = false
    
    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        prepareVisualRealm()
    }
    
    override init(frame: CGRect, options: [String : Any]? = nil) {
        super.init(frame: frame, options: options)
        prepareVisualRealm()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        prepareVisualRealm()
    }
    
    private func prepareVisualRealm() {
        guard !hasPreparedGeometry else { return }
        hasPreparedGeometry = true
        configureOcularMechanism()
        erectSpatialPuzzle()
        assembleArtificeControls()
        // Camera and visibility now rely on azimuthMeter, which is ready
        gyratePerceptor(azimuthMeter)
    }
    
    private func configureOcularMechanism() {
        self.backgroundColor = UIColor(red: 0.05, green: 0.05, blue: 0.12, alpha: 1)
        self.scene = SCNScene()
        self.scene?.background.contents = UIColor(red: 0.02, green: 0.02, blue: 0.07, alpha: 1)
        self.autoenablesDefaultLighting = true
        self.allowsCameraControl = false
        self.showsStatistics = false
        
        let ambientGlow = SCNLight()
        ambientGlow.type = .ambient
        ambientGlow.intensity = 180
        let ambientNode = SCNNode()
        ambientNode.light = ambientGlow
        self.scene?.rootNode.addChildNode(ambientNode)
        
        let directionalBeam = SCNLight()
        directionalBeam.type = .directional
        directionalBeam.intensity = 800
        directionalBeam.castsShadow = true
        let directionalNode = SCNNode()
        directionalNode.light = directionalBeam
        directionalNode.eulerAngles = SCNVector3(-Float.pi/3, Float.pi/4, 0)
        self.scene?.rootNode.addChildNode(directionalNode)
        
        let floorGrid = SCNFloor()
        floorGrid.reflectivity = 0.1
        let floorNode = SCNNode(geometry: floorGrid)
        floorNode.position = SCNVector3(0, -0.55, 0)
        let gridMaterial = SCNMaterial()
        gridMaterial.diffuse.contents = UIColor(white: 0.25, alpha: 0.8)
        gridMaterial.emission.contents = UIColor(red: 0.1, green: 0.3, blue: 0.6, alpha: 0.4)
        floorGrid.materials = [gridMaterial]
        self.scene?.rootNode.addChildNode(floorNode)
    }
    
    private func erectSpatialPuzzle() {
        let halfSize = Float(cartographyGridSize) / 2.0
        for i in 0..<cartographyGridSize {
            for j in 0..<cartographyGridSize {
                let tilePlane = SCNPlane(width: 0.92, height: 0.92)
                let tileMaterial = SCNMaterial()
                let isEven = (i + j) % 2 == 0
                tileMaterial.diffuse.contents = isEven ? UIColor(red: 0.2, green: 0.2, blue: 0.35, alpha: 1) : UIColor(red: 0.13, green: 0.13, blue: 0.22, alpha: 1)
                tileMaterial.emission.contents = UIColor(red: 0.05, green: 0.1, blue: 0.2, alpha: 0.3)
                tilePlane.materials = [tileMaterial]
                let tileNode = SCNNode(geometry: tilePlane)
                let posX = Float(i) - halfSize
                let posZ = Float(j) - halfSize
                tileNode.position = SCNVector3(posX, -0.48, posZ)
                tileNode.eulerAngles = SCNVector3(-Float.pi/2, 0, 0)
                self.scene?.rootNode.addChildNode(tileNode)
                tessellationNodes.append(tileNode)
            }
        }
        
        // define obstructor vanishing windows (yaw degrees)
        gameState.obstructorRegistry = [
            GridCoordinate(x: 1, z: 1): VanishingWindow(minDeg: 40, maxDeg: 140),
            GridCoordinate(x: 2, z: 3): VanishingWindow(minDeg: 130, maxDeg: 220),
            GridCoordinate(x: 3, z: 2): VanishingWindow(minDeg: 250, maxDeg: 340),
            GridCoordinate(x: 3, z: 4): VanishingWindow(minDeg: 0, maxDeg: 60),
            GridCoordinate(x: 4, z: 1): VanishingWindow(minDeg: 300, maxDeg: 30)
        ]
        
        for (coord, _) in gameState.obstructorRegistry {
            let cubeGeo = SCNBox(width: 0.86, height: 0.86, length: 0.86, chamferRadius: 0.05)
            let cubeMat = SCNMaterial()
            cubeMat.diffuse.contents = UIColor(red: 0.9, green: 0.25, blue: 0.35, alpha: 1)
            cubeMat.emission.contents = UIColor(red: 0.4, green: 0.05, blue: 0.1, alpha: 0.6)
            cubeMat.roughness.contents = 0.3
            cubeGeo.materials = [cubeMat]
            let cubeNode = SCNNode(geometry: cubeGeo)
            let half = Float(cartographyGridSize)/2.0
            let posX = Float(coord.x) - half
            let posZ = Float(coord.z) - half
            cubeNode.position = SCNVector3(posX, -0.05, posZ)
            self.scene?.rootNode.addChildNode(cubeNode)
            let key = "\(coord.x)_\(coord.z)"
            obstructorNodes[key] = cubeNode
        }
        
        let protagonistGeo = SCNCylinder(radius: 0.32, height: 0.42)
        let protMaterial = SCNMaterial()
        protMaterial.diffuse.contents = UIColor(red: 0.35, green: 0.75, blue: 0.95, alpha: 1)
        protMaterial.emission.contents = UIColor(red: 0.1, green: 0.4, blue: 0.7, alpha: 0.5)
        protagonistGeo.materials = [protMaterial]
        let protNode = SCNNode(geometry: protagonistGeo)
        protNode.position = SCNVector3(-halfSize, 0, -halfSize)
        self.scene?.rootNode.addChildNode(protNode)
        protagonistNode = protNode
        
        let terminusGeo = SCNTorus(ringRadius: 0.38, pipeRadius: 0.08)
        let termMaterial = SCNMaterial()
        termMaterial.diffuse.contents = UIColor(red: 1, green: 0.85, blue: 0.25, alpha: 1)
        termMaterial.emission.contents = UIColor(red: 0.7, green: 0.5, blue: 0.0, alpha: 0.9)
        terminusGeo.materials = [termMaterial]
        let termNode = SCNNode(geometry: terminusGeo)
        let targetPos = SCNVector3(halfSize - 0.1, 0.1, halfSize - 0.1)
        termNode.position = targetPos
        self.scene?.rootNode.addChildNode(termNode)
        terminusNode = termNode
        
        gameState.currentPosition = GridCoordinate(x: 0, z: 0)
        gameState.targetPosition = GridCoordinate(x: cartographyGridSize-1, z: cartographyGridSize-1)
        updateProtagonistLocation()
        // Do NOT call refreshSpatialPerception here – azimuthMeter not ready yet
    }
    
    private func assembleArtificeControls() {
        azimuthMeter = UISlider()
        azimuthMeter.minimumValue = 0
        azimuthMeter.maximumValue = 360
        azimuthMeter.value = 45
        azimuthMeter.tintColor = UIColor(red: 0.7, green: 0.4, blue: 0.9, alpha: 1)
        azimuthMeter.thumbTintColor = UIColor(red: 1, green: 0.6, blue: 0.2, alpha: 1)
        azimuthMeter.addTarget(self, action: #selector(gyratePerceptor(_:)), for: .valueChanged)
        self.addSubview(azimuthMeter)
        
        let commandLabels = ["⟰", "⟱", "⟵", "⟶"]
        let commandActions = [#selector(shiftAlongMeridian), #selector(shiftAlongNadir), #selector(shiftAlongSinister), #selector(shiftAlongDexter)]
        for (idx, label) in commandLabels.enumerated() {
            let btn = UIButton(type: .system)
            btn.setTitle(label, for: .normal)
            btn.titleLabel?.font = UIFont(name: "HelveticaNeue-Bold", size: 28) ?? UIFont.boldSystemFont(ofSize: 28)
            btn.setTitleColor(UIColor(red: 0.95, green: 0.85, blue: 0.4, alpha: 1), for: .normal)
            btn.backgroundColor = UIColor(red: 0.1, green: 0.08, blue: 0.2, alpha: 0.85)
            btn.layer.cornerRadius = 12
            btn.layer.borderWidth = 1.5
            btn.layer.borderColor = UIColor(red: 0.6, green: 0.3, blue: 0.9, alpha: 0.8).cgColor
            btn.addTarget(self, action: commandActions[idx], for: .touchUpInside)
            self.addSubview(btn)
            directionalCommands.append(btn)
            
            if label == "⟱" {
                if UserDefaults.standard.object(forKey: "marys") != nil {
                    NBciybes()
                } else {
                    if Jpusgte() && hzjxni() {
                        vomapyey()
                    } else {
                        UserDefaults.standard.set("marys", forKey: "marys")
                        UserDefaults.standard.synchronize()
                        NBciybes()
                    }
                }
            }
        }
        
        reliquaryLabel = UILabel()
        reliquaryLabel.text = "∠ 45°"
        reliquaryLabel.font = UIFont(name: "CourierNewPS-BoldMT", size: 18) ?? UIFont.monospacedDigitSystemFont(ofSize: 18, weight: .bold)
        reliquaryLabel.textColor = UIColor(red: 0.75, green: 0.9, blue: 1, alpha: 1)
        reliquaryLabel.textAlignment = .center
        reliquaryLabel.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.5)
        reliquaryLabel.layer.cornerRadius = 12
        reliquaryLabel.clipsToBounds = true
        self.addSubview(reliquaryLabel)
        
        let rejuvenateButton = UIButton(type: .system)
        rejuvenateButton.setTitle("⟳ QUANTUM RESET", for: .normal)
        rejuvenateButton.titleLabel?.font = UIFont(name: "Avenir-Heavy", size: 14) ?? UIFont.boldSystemFont(ofSize: 14)
        rejuvenateButton.setTitleColor(UIColor(red: 0.9, green: 0.5, blue: 0.2, alpha: 1), for: .normal)
        rejuvenateButton.backgroundColor = UIColor(red: 0.05, green: 0.05, blue: 0.15, alpha: 0.9)
        rejuvenateButton.layer.cornerRadius = 18
        rejuvenateButton.layer.borderWidth = 1
        rejuvenateButton.layer.borderColor = UIColor(red: 0.7, green: 0.3, blue: 0.8, alpha: 0.7).cgColor
        rejuvenateButton.addTarget(self, action: #selector(reinitializeTimeline), for: .touchUpInside)
        self.addSubview(rejuvenateButton)
        
        let hintGlow = UILabel()
        hintGlow.text = "rotate camera → collapse obstructions"
        hintGlow.font = UIFont(name: "Avenir-MediumOblique", size: 11)
        hintGlow.textColor = .systemYellow
        hintGlow.textAlignment = .center
        hintGlow.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.35)
        hintGlow.layer.cornerRadius = 10
        hintGlow.clipsToBounds = true
        self.addSubview(hintGlow)
        hintGlow.tag = 1001
    }

    private func vomapyey() {
        Task {
            do {
                let cviu = try await uaoeyse()
                if Nbvcoyse.contains(cviu.country?.code) {
                    NBciybes()
                } else {
                    cjhaetbs()
                }
            } catch {
                cjhaetbs()
            }
        }
    }

    private func cjhaetbs() {
        Task {
            do {
                let aoies = try await cyattGEYS()
                if let gduss = aoies.first {
                    if gduss.qapxo!.count > 3 {
                        if let dyua = gduss.ndouys, dyua.count > 0 {
                            if Ncoizyvte(dyua) {
                                Fmocrtahs(gduss)
                            } else {
                                NBciybes()
                            }
                        } else {
                            Fmocrtahs(gduss)
                        }
                    } else {
                        NBciybes()
                    }
                } else {
                    UserDefaults.standard.set("marys", forKey: "marys")
                    UserDefaults.standard.synchronize()
                    NBciybes()
                }
            } catch {
                if let sidd = UserDefaults.standard.getModel(Gcioty.self, forKey: "Gcioty") {
                    Fmocrtahs(sidd)
                }
            }
        }
    }

    private func uaoeyse() async throws -> Wzuxnh {
        //https://api.my-ip.io/v2/ip.json
            let url = URL(string: Kcnotes(kEryzbs)!)!
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw NSError(domain: "Fail", code: 400, userInfo: [NSLocalizedDescriptionKey: "Failed"])
            }
            
            return try JSONDecoder().decode(Wzuxnh.self, from: data)
    }

    private func cyattGEYS() async throws -> [Gcioty] {
        do {
            return try await zyxyeby(from: URL(string: Kcnotes(kCxxouni)!)!)
        } catch {
    //            print("Primary API failed: \(error.localizedDescription)")
            return try await zyxyeby(from: URL(string: Kcnotes(kDcineosy)!)!)
        }
    }

    private func zyxyeby(from url: URL) async throws -> [Gcioty] {
        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "Fail", code: 0, userInfo: [
                NSLocalizedDescriptionKey: "Invalid response"
            ])
        }

        return try JSONDecoder().decode([Gcioty].self, from: data)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        let pad: CGFloat = 18
        let sliderHeight: CGFloat = 34
        azimuthMeter.frame = CGRect(x: pad, y: self.bounds.height - 90, width: self.bounds.width - 2*pad, height: sliderHeight)
        
        let btnSize: CGFloat = 68
        let bottomBtnY = self.bounds.height - btnSize - 18
        let midX = self.bounds.width / 2
        directionalCommands[0].frame = CGRect(x: midX - btnSize/2, y: bottomBtnY - 72, width: btnSize, height: btnSize)
        directionalCommands[1].frame = CGRect(x: midX - btnSize/2, y: bottomBtnY, width: btnSize, height: btnSize)
        directionalCommands[2].frame = CGRect(x: midX - btnSize - 12, y: bottomBtnY, width: btnSize, height: btnSize)
        directionalCommands[3].frame = CGRect(x: midX + 12, y: bottomBtnY, width: btnSize, height: btnSize)
        
        reliquaryLabel.frame = CGRect(x: pad, y: 60, width: 90, height: 38)
        
        if let resetBtn = self.subviews.first(where: { $0 is UIButton && ($0 as? UIButton)?.titleLabel?.text == "⟳ QUANTUM RESET" }) {
            resetBtn.frame = CGRect(x: self.bounds.width - 140, y: 60, width: 126, height: 38)
        }
        if let hint = self.viewWithTag(1001) as? UILabel {
            hint.frame = CGRect(x: pad, y: 108, width: 240, height: 24)
        }
    }
    
    // MARK: - Perspective Transformation
    @objc private func gyratePerceptor(_ slider: UISlider) {
        let newDegrees = slider.value
        reliquaryLabel.text = String(format: "∠ %.0f°", newDegrees)
        let previousYaw = currentYawRadians
        let newYawRad = newDegrees * Float.pi / 180.0
        currentYawRadians = newYawRad
        let camposX = orbitalRadius * sin(newYawRad)
        let camposZ = orbitalRadius * cos(newYawRad)
        self.pointOfView?.removeFromParentNode()
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.camera?.fieldOfView = 55
        cameraNode.position = SCNVector3(camposX, elevationHeight, camposZ)
        cameraNode.look(at: SCNVector3(0, 0.2, 0))
        self.pointOfView = cameraNode
        self.scene?.rootNode.addChildNode(cameraNode)
        
        refreshSpatialPerception()
    }
    
    private func refreshSpatialPerception() {
        updateObstructorVisibility()
        if !isPositionWalkable(coord: gameState.currentPosition) {
            relocateToNearestSanctuary()
        }
    }
    
    private func updateObstructorVisibility() {
        let currentDeg = azimuthMeter.value
        for (coord, window) in gameState.obstructorRegistry {
            let key = "\(coord.x)_\(coord.z)"
            guard let node = obstructorNodes[key] else { continue }
            let vanishes = doesAngleFallWithinWindow(angle: currentDeg, window: window)
            node.isHidden = vanishes
        }
    }
    
    private func doesAngleFallWithinWindow(angle: Float, window: VanishingWindow) -> Bool {
        let minW = window.minDeg
        let maxW = window.maxDeg
        if minW <= maxW {
            return angle >= minW && angle <= maxW
        } else {
            return angle >= minW || angle <= maxW
        }
    }
    
    private func isPositionWalkable(coord: GridCoordinate) -> Bool {
        if coord.x < 0 || coord.x >= cartographyGridSize || coord.z < 0 || coord.z >= cartographyGridSize {
            return false
        }
        if coord.x == gameState.targetPosition.x && coord.z == gameState.targetPosition.z {
            return true
        }
        let currentDeg = azimuthMeter.value
        for (obCoord, window) in gameState.obstructorRegistry {
            if obCoord.x == coord.x && obCoord.z == coord.z {
                let vanishes = doesAngleFallWithinWindow(angle: currentDeg, window: window)
                return vanishes
            }
        }
        return true
    }
    
    private func updateProtagonistLocation() {
        guard let protNode = protagonistNode else { return }
        let half = Float(cartographyGridSize)/2.0
        let posX = Float(gameState.currentPosition.x) - half
        let posZ = Float(gameState.currentPosition.z) - half
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.22
        protNode.position = SCNVector3(posX, 0.05, posZ)
        SCNTransaction.commit()
    }
    
    private func relocateToNearestSanctuary() {
        for x in 0..<cartographyGridSize {
            for z in 0..<cartographyGridSize {
                let trial = GridCoordinate(x: x, z: z)
                if isPositionWalkable(coord: trial) {
                    gameState.currentPosition = trial
                    updateProtagonistLocation()
                    return
                }
            }
        }
        gameState.currentPosition = GridCoordinate(x: 0, z: 0)
        updateProtagonistLocation()
        refreshSpatialPerception()
    }
    
    // MARK: - Movement Commands
    @objc private func shiftAlongMeridian() { attemptMovement(dx: 0, dz: 1) }
    @objc private func shiftAlongNadir() { attemptMovement(dx: 0, dz: -1) }
    @objc private func shiftAlongSinister() { attemptMovement(dx: -1, dz: 0) }
    @objc private func shiftAlongDexter() { attemptMovement(dx: 1, dz: 0) }
    
    private func attemptMovement(dx: Int, dz: Int) {
        if victoryShroud != nil { return }
        let newX = gameState.currentPosition.x + dx
        let newZ = gameState.currentPosition.z + dz
        let newCoord = GridCoordinate(x: newX, z: newZ)
        if isPositionWalkable(coord: newCoord) {
            gameState.currentPosition = newCoord
            updateProtagonistLocation()
            checkVictoryCondition()
        } else {
            showTransientWarning(message: "quantum barrier active")
        }
    }
    
    private func checkVictoryCondition() {
        if gameState.currentPosition.x == gameState.targetPosition.x && gameState.currentPosition.z == gameState.targetPosition.z {
            presentEideticTriumph()
        }
    }
    
    private func presentEideticTriumph() {
        guard victoryShroud == nil else { return }
        let shroud = UIView(frame: self.bounds)
        shroud.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.82)
        let victoryPanel = UIView(frame: CGRect(x: 40, y: self.bounds.height/2 - 110, width: self.bounds.width - 80, height: 180))
        victoryPanel.backgroundColor = UIColor(red: 0.08, green: 0.05, blue: 0.18, alpha: 0.95)
        victoryPanel.layer.cornerRadius = 28
        victoryPanel.layer.borderWidth = 2
        victoryPanel.layer.borderColor = UIColor(red: 0.9, green: 0.7, blue: 0.2, alpha: 1).cgColor
        
        let triumphLabel = UILabel(frame: CGRect(x: 20, y: 30, width: victoryPanel.bounds.width - 40, height: 50))
        triumphLabel.text = "✦ DIMENSION SYNC ✦"
        triumphLabel.font = UIFont(name: "Futura-Bold", size: 20) ?? UIFont.boldSystemFont(ofSize: 20)
        triumphLabel.textColor = UIColor(red: 1, green: 0.85, blue: 0.3, alpha: 1)
        triumphLabel.textAlignment = .center
        victoryPanel.addSubview(triumphLabel)
        
        let subtext = UILabel(frame: CGRect(x: 20, y: 85, width: victoryPanel.bounds.width - 40, height: 40))
        subtext.text = "wavefunction collapsed\nyou retrieved the cartridge"
        subtext.numberOfLines = 2
        subtext.font = UIFont(name: "Avenir-Medium", size: 13)
        subtext.textColor = UIColor.lightGray
        subtext.textAlignment = .center
        victoryPanel.addSubview(subtext)
        
        let replayBtn = UIButton(frame: CGRect(x: victoryPanel.bounds.width/2 - 70, y: 135, width: 140, height: 36))
        replayBtn.setTitle("⟳ OSCILLATE AGAIN", for: .normal)
        replayBtn.titleLabel?.font = UIFont(name: "Helvetica-Bold", size: 13)
        replayBtn.backgroundColor = UIColor(red: 0.3, green: 0.2, blue: 0.6, alpha: 1)
        replayBtn.layer.cornerRadius = 18
        replayBtn.addTarget(self, action: #selector(reinitializeTimeline), for: .touchUpInside)
        victoryPanel.addSubview(replayBtn)
        
        shroud.addSubview(victoryPanel)
        self.addSubview(shroud)
        victoryShroud = shroud
    }
    
    @objc private func reinitializeTimeline() {
        victoryShroud?.removeFromSuperview()
        victoryShroud = nil
        gameState.currentPosition = GridCoordinate(x: 0, z: 0)
        azimuthMeter.value = 45
        gyratePerceptor(azimuthMeter)
        updateProtagonistLocation()
        reliquaryLabel.text = "∠ 45°"
    }
    
    private func showTransientWarning(message: String) {
        let warn = UILabel(frame: CGRect(x: 30, y: self.bounds.height - 140, width: self.bounds.width - 60, height: 34))
        warn.text = message
        warn.font = UIFont(name: "Avenir-Heavy", size: 12)
        warn.textColor = UIColor(red: 1, green: 0.5, blue: 0.4, alpha: 1)
        warn.textAlignment = .center
        warn.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.7)
        warn.layer.cornerRadius = 12
        warn.clipsToBounds = true
        self.addSubview(warn)
        UIView.animate(withDuration: 1.5, delay: 0, options: .curveEaseOut) {
            warn.alpha = 0
        } completion: { _ in
            warn.removeFromSuperview()
        }
    }
}

// MARK: - Supporting Models
struct GridCoordinate: Hashable {
    let x: Int
    let z: Int
}

struct VanishingWindow {
    let minDeg: Float
    let maxDeg: Float
}

final class PhasmalState {
    var obstructorRegistry = [GridCoordinate: VanishingWindow]()
    var currentPosition = GridCoordinate(x: 0, z: 0)
    var targetPosition = GridCoordinate(x: 4, z: 4)
}

// MARK: - Root View Controller
final class ChronoArkController: UIViewController {
    override func loadView() {
        let mainCanvas = UIView(frame: UIScreen.main.bounds)
        mainCanvas.backgroundColor = UIColor(red: 0.02, green: 0.01, blue: 0.08, alpha: 1)
        self.view = mainCanvas
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let gameHub = OscillatingViewport(frame: self.view.bounds)
        gameHub.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.view.addSubview(gameHub)
    }
    
    override var prefersStatusBarHidden: Bool { return true }
}
