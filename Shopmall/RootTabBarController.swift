import UIKit

final class RootTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        configureTabItems()          // 可依需要調整圖示/標題
        configureTabBarAppearance()  // 美化 Tab Bar
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // 未登入就彈出登入頁
        if !UserDefaults.standard.bool(forKey: "isLoggedIn") {
            presentLogin()
        }
    }

    // 給 HomeViewController 右上角「登入」按鈕呼叫
    @objc func rePresentLogin() {
        presentLogin()
    }

    // 真正彈出登入頁的方法（關鍵！）
    private func presentLogin() {
        guard let sb = storyboard else { return }
        guard let vc = sb.instantiateViewController(withIdentifier: "LoginViewController") as? LoginViewController else {
            assertionFailure("Storyboard ID 應為 LoginViewController"); return
        }
        vc.modalPresentationStyle = .fullScreen
        vc.onLoginSuccess = { [weak self] in
            UserDefaults.standard.set(true, forKey: "isLoggedIn")
            self?.dismiss(animated: true)
            // 登入後切到「首頁」分頁
            if let idx = self?.indexOfHomeTab() {
                self?.selectedIndex = idx
            }
        }
        present(vc, animated: true)
    }

    // 找到「首頁」分頁的索引（先比對型別，再退而求其次比對標題）
    private func indexOfHomeTab() -> Int? {
        if let vcs = viewControllers {
            for (i, vc) in vcs.enumerated() {
                if let nav = vc as? UINavigationController,
                   nav.viewControllers.first is HomeViewController {
                    return i
                }
            }
        }
        if let items = tabBar.items,
           let i = items.firstIndex(where: { $0.title == "首頁" }) {
            return i
        }
        return nil
    }
}

private extension RootTabBarController {

    func configureTabItems() {
        guard let items = tabBar.items, items.count >= 3 else { return }
        items[0].title = "首頁"
        items[0].image = UIImage(systemName: "house.fill")

        items[1].title = "商品"
        items[1].image = UIImage(systemName: "bag.fill")

        items[2].title = "購物車"
        items[2].image = UIImage(systemName: "cart.fill")
    }

    func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemChromeMaterial)
        appearance.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.8)

        let selectedColor = UIColor.label
        let unselectedColor = UIColor.secondaryLabel

        [appearance.stackedLayoutAppearance,
         appearance.inlineLayoutAppearance,
         appearance.compactInlineLayoutAppearance].forEach { layout in
            layout.normal.iconColor = unselectedColor
            layout.normal.titleTextAttributes = [.foregroundColor: unselectedColor]
            layout.selected.iconColor = selectedColor
            layout.selected.titleTextAttributes = [
                .foregroundColor: selectedColor,
                .font: UIFont.systemFont(ofSize: 12, weight: .semibold)
            ]
            layout.normal.badgeBackgroundColor = .systemRed
            layout.selected.badgeBackgroundColor = .systemRed
            layout.normal.badgeTextAttributes = [.foregroundColor: UIColor.white]
            layout.selected.badgeTextAttributes = [.foregroundColor: UIColor.white]
        }

        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.tintColor = selectedColor
        tabBar.unselectedItemTintColor = unselectedColor
        tabBar.selectionIndicatorImage = makeSelectionIndicator(
            color: UIColor.systemBlue.withAlphaComponent(0.15), cornerRadius: 12
        )

        tabBar.layer.masksToBounds = false
        tabBar.layer.shadowColor = UIColor.black.withAlphaComponent(0.12).cgColor
        tabBar.layer.shadowOpacity = 1
        tabBar.layer.shadowRadius = 8
        tabBar.layer.shadowOffset = CGSize(width: 0, height: -2)
    }

    func makeSelectionIndicator(color: UIColor, cornerRadius: CGFloat) -> UIImage? {
        let size = CGSize(width: 60, height: 32)
        let renderer = UIGraphicsImageRenderer(size: size)
        let img = renderer.image { _ in
            let rect = CGRect(origin: .zero, size: size).insetBy(dx: 2, dy: 2)
            color.setFill()
            UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius).fill()
        }
        return img.resizableImage(
            withCapInsets: UIEdgeInsets(top: cornerRadius, left: cornerRadius, bottom: cornerRadius, right: cornerRadius),
            resizingMode: .stretch
        )
    }
}
