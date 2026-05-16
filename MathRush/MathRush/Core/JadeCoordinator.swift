import UIKit

final class JadeCoordinator {
    let nav: UINavigationController
    private let store = JadeStore()
    private let audio = JadeAudio()

    init(window: UIWindow) {
        nav = UINavigationController()
        nav.isNavigationBarHidden = true
        window.rootViewController = nav
        window.makeKeyAndVisible()
    }

    func start() {
        let vc = JadeHomeVC()
        vc.onStart = { [weak self] in self?.showMode() }
        vc.onSettings = { [weak self] in self?.showSettings() }
        vc.onRecord = { [weak self] in self?.showRecord() }
        vc.onTutorial = { [weak self] in self?.showTutorial() }
        nav.setViewControllers([vc], animated: false)
    }

    private func showMode() {
        let vc = JadeModeVC()
        vc.onPick = { [weak self] mode in self?.showGame(mode: mode) }
        vc.onBack = { [weak self] in self?.nav.popViewController(animated: true) }
        nav.pushViewController(vc, animated: true)
    }

    private func showGame(mode: JadeMode) {
        let vc = JadeGameVC(mode: mode, store: store, audio: audio)
        vc.onExit = { [weak self] in self?.nav.popToRootViewController(animated: true) }
        nav.pushViewController(vc, animated: true)
    }

    private func showSettings() {
        let vc = JadeSettingsVC(store: store)
        vc.onBack = { [weak self] in self?.nav.popViewController(animated: true) }
        nav.pushViewController(vc, animated: true)
    }

    private func showRecord() {
        let vc = JadeRecordVC(store: store)
        vc.onBack = { [weak self] in self?.nav.popViewController(animated: true) }
        nav.pushViewController(vc, animated: true)
    }

    private func showTutorial() {
        let vc = JadeTutorialVC()
        vc.onBack = { [weak self] in self?.nav.popViewController(animated: true) }
        nav.pushViewController(vc, animated: true)
    }
}

