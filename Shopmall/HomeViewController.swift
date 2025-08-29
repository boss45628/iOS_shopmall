import UIKit

final class HomeViewController: UIViewController {

    // MARK: UI & State
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let greetingLabel = UILabel()

    private let bannerScroll = UIScrollView()
    private let pageControl = UIPageControl()
    private var bannerTimer: Timer?
    private let bannerImages = ["banner1", "banner2", "banner3"] // 可到 Assets 放同名圖片

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "首頁"
        view.backgroundColor = .systemBackground

        setupNav()
        buildLayout()
        buildBanners()
        buildCategories()
        buildFeatured()
        buildCTA()
        updateAuthUI()
    }

    deinit { bannerTimer?.invalidate() }

    // MARK: - Navigation Bar (登入/登出)
    private func setupNav() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "登入",
            style: .plain,
            target: self,
            action: #selector(authTapped)
        )
    }

    @objc private func authTapped() {
        if UserDefaults.standard.bool(forKey: "isLoggedIn") {
            // 登出
            UserDefaults.standard.set(false, forKey: "isLoggedIn")
            updateAuthUI()
        } else {
            // 叫 RootTabBarController 再呈現一次登入頁
            (tabBarController as? RootTabBarController)?.rePresentLogin()
        }
    }

    private func updateAuthUI() {
        let loggedIn = UserDefaults.standard.bool(forKey: "isLoggedIn")
        navigationItem.rightBarButtonItem?.title = loggedIn ? "登出" : "登入"
        greetingLabel.text = loggedIn
            ? "嗨，歡迎回來！今天想喝點什麼？"
            : "歡迎來到飲品小舖，登入可同步你的購物車。"
    }

    // MARK: - 基礎版面：ScrollView + 垂直 Stack
    private func buildLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.axis = .vertical
        contentStack.spacing = 16
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 16),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -16),

            // 讓 stack 寬度跟螢幕同寬（左右各 16 內距）
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32)
        ])

        // 問候文字
        greetingLabel.font = .systemFont(ofSize: 22, weight: .semibold)
        greetingLabel.numberOfLines = 0
        contentStack.addArrangedSubview(greetingLabel)
    }

    // MARK: - 區塊：Banner（可自動輪播）
    private func buildBanners() {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false

        bannerScroll.isPagingEnabled = true
        bannerScroll.showsHorizontalScrollIndicator = false
        bannerScroll.translatesAutoresizingMaskIntoConstraints = false
        bannerScroll.delegate = self

        pageControl.numberOfPages = bannerImages.count
        pageControl.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(bannerScroll)
        container.addSubview(pageControl)
        contentStack.addArrangedSubview(container)

        NSLayoutConstraint.activate([
            bannerScroll.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            bannerScroll.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            bannerScroll.topAnchor.constraint(equalTo: container.topAnchor),
            bannerScroll.heightAnchor.constraint(equalToConstant: 180),

            pageControl.topAnchor.constraint(equalTo: bannerScroll.bottomAnchor, constant: 8),
            pageControl.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            pageControl.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])

        var prev: UIView? = nil
        for name in bannerImages {
            let image = UIImage(named: name) ?? UIImage(systemName: "takeoutbag.and.cup.and.straw.fill")
            let iv = UIImageView(image: image)
            iv.contentMode = .scaleAspectFill
            iv.clipsToBounds = true
            iv.translatesAutoresizingMaskIntoConstraints = false
            bannerScroll.addSubview(iv)

            NSLayoutConstraint.activate([
                iv.widthAnchor.constraint(equalTo: view.widthAnchor),
                iv.heightAnchor.constraint(equalTo: bannerScroll.heightAnchor),
                iv.topAnchor.constraint(equalTo: bannerScroll.topAnchor),
                iv.bottomAnchor.constraint(equalTo: bannerScroll.bottomAnchor),
                iv.leadingAnchor.constraint(equalTo: prev?.trailingAnchor ?? bannerScroll.leadingAnchor)
            ])
            prev = iv
        }
        prev?.trailingAnchor.constraint(equalTo: bannerScroll.trailingAnchor).isActive = true

        // 自動輪播
        bannerTimer?.invalidate()
        bannerTimer = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { [weak self] _ in
            guard let self = self, self.bannerImages.count > 0 else { return }
            let page = Int(round(self.bannerScroll.contentOffset.x / max(1, self.bannerScroll.bounds.width)))
            let next = (page + 1) % self.bannerImages.count
            let x = CGFloat(next) * self.bannerScroll.bounds.width
            self.bannerScroll.setContentOffset(CGPoint(x: x, y: 0), animated: true)
            self.pageControl.currentPage = next
        }
    }

    // MARK: - 區塊：分類（兩排 6 顆）
    private func buildCategories() {
        contentStack.addArrangedSubview(sectionTitle("分類"))

        let grid = UIStackView(); grid.axis = .vertical; grid.spacing = 12; grid.translatesAutoresizingMaskIntoConstraints = false
        let row1 = UIStackView(); row1.axis = .horizontal; row1.spacing = 12; row1.distribution = .fillEqually
        let row2 = UIStackView(); row2.axis = .horizontal; row2.spacing = 12; row2.distribution = .fillEqually
        grid.addArrangedSubview(row1)
        grid.addArrangedSubview(row2)
        contentStack.addArrangedSubview(grid)

        let cats: [(String, String)] = [
            ("cup.and.saucer.fill", "咖啡"),
            ("bubble.tea", "手搖"),
            ("flame.fill", "熱飲"),
            ("snow", "冰沙"),
            ("leaf.fill", "果茶"),
            ("sparkles", "特調")
        ]

        for (i, c) in cats.enumerated() {
            let btn = UIButton(type: .system)
            var cfg = UIButton.Configuration.filled()
            cfg.title = c.1
            cfg.image = UIImage(systemName: c.0)
            cfg.imagePadding = 6
            cfg.baseBackgroundColor = .secondarySystemBackground
            cfg.baseForegroundColor = .label
            cfg.cornerStyle = .large
            btn.configuration = cfg
            btn.heightAnchor.constraint(equalToConstant: 56).isActive = true
            btn.tag = i
            btn.addTarget(self, action: #selector(goProducts), for: .touchUpInside)
            (i < 3 ? row1 : row2).addArrangedSubview(btn)
        }
    }

    // MARK: - 區塊：主打飲品（橫向滑動卡片）
    private func buildFeatured() {
        contentStack.addArrangedSubview(sectionTitle("主打飲品"))

        let sc = UIScrollView()
        sc.showsHorizontalScrollIndicator = false
        sc.translatesAutoresizingMaskIntoConstraints = false
        let hstack = UIStackView()
        hstack.axis = .horizontal
        hstack.spacing = 12
        hstack.translatesAutoresizingMaskIntoConstraints = false
        sc.addSubview(hstack)

        NSLayoutConstraint.activate([
            sc.heightAnchor.constraint(equalToConstant: 160),
            hstack.leadingAnchor.constraint(equalTo: sc.leadingAnchor),
            hstack.trailingAnchor.constraint(equalTo: sc.trailingAnchor),
            hstack.topAnchor.constraint(equalTo: sc.topAnchor),
            hstack.bottomAnchor.constraint(equalTo: sc.bottomAnchor),
            hstack.heightAnchor.constraint(equalTo: sc.heightAnchor)
        ])
        contentStack.addArrangedSubview(sc)

        let items = [
            ("珍珠奶茶", 60, "milk_tea"),
            ("檸檬綠", 55, "lemon"),
            ("拿鐵",    80, "latte")
        ]

        for it in items {
            hstack.addArrangedSubview(makeDrinkCard(name: it.0, price: it.1, imageName: it.2))
        }
    }

    private func makeDrinkCard(name: String, price: Int, imageName: String) -> UIView {
        let v = UIView(); v.translatesAutoresizingMaskIntoConstraints = false
        v.widthAnchor.constraint(equalToConstant: 140).isActive = true
        v.backgroundColor = .secondarySystemBackground
        v.layer.cornerRadius = 12

        let iv = UIImageView(image: UIImage(named: imageName) ?? UIImage(systemName:"cup.and.saucer.fill"))
        iv.contentMode = .scaleAspectFill; iv.clipsToBounds = true; iv.layer.cornerRadius = 12
        let title = UILabel(); title.text = name; title.font = .systemFont(ofSize: 15, weight: .semibold)
        let priceL = UILabel(); priceL.text = "$\(price)"; priceL.font = .systemFont(ofSize: 14)

        [iv, title, priceL].forEach { $0.translatesAutoresizingMaskIntoConstraints = false; v.addSubview($0) }

        NSLayoutConstraint.activate([
            iv.topAnchor.constraint(equalTo: v.topAnchor),
            iv.leadingAnchor.constraint(equalTo: v.leadingAnchor),
            iv.trailingAnchor.constraint(equalTo: v.trailingAnchor),
            iv.heightAnchor.constraint(equalToConstant: 96),

            title.topAnchor.constraint(equalTo: iv.bottomAnchor, constant: 6),
            title.leadingAnchor.constraint(equalTo: v.leadingAnchor, constant: 8),
            title.trailingAnchor.constraint(lessThanOrEqualTo: v.trailingAnchor, constant: -8),

            priceL.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 2),
            priceL.leadingAnchor.constraint(equalTo: v.leadingAnchor, constant: 8),
            priceL.bottomAnchor.constraint(lessThanOrEqualTo: v.bottomAnchor, constant: -8)
        ])

        // 點卡片 → 直接切到商品分頁
        v.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(goProducts)))
        return v
    }

    // MARK: - 區塊：CTA
    private func buildCTA() {
        let btn = UIButton(type: .system)
        btn.setTitle("開始逛逛", for: .normal)
        btn.heightAnchor.constraint(equalToConstant: 48).isActive = true
        btn.layer.cornerRadius = 12
        btn.backgroundColor = .systemBlue
        btn.tintColor = .white
        btn.addTarget(self, action: #selector(goProducts), for: .touchUpInside)
        contentStack.addArrangedSubview(btn)
    }

    // MARK: - Helpers
    private func sectionTitle(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = .systemFont(ofSize: 20, weight: .bold)
        return l
    }

    @objc private func goProducts(_ sender: Any? = nil) {
        if let tbc = tabBarController,
           let idx = tbc.tabBar.items?.firstIndex(where: { $0.title == "商品" }) {
            tbc.selectedIndex = idx
        }
    }
}

// Banner 分頁點同步
extension HomeViewController: UIScrollViewDelegate {
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        guard scrollView === bannerScroll else { return }
        let page = Int(round(scrollView.contentOffset.x / max(1, scrollView.bounds.width)))
        pageControl.currentPage = page
    }
}

