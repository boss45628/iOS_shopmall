import UIKit

class ProductsTableViewController: UITableViewController {

    private let products: [Product] = [
        .init(id: "p1", name: "拿鐵咖啡", price: 80),
        .init(id: "p2", name: "紅茶",     price: 35),
        .init(id: "p3", name: "可頌麵包", price: 55),
        .init(id: "p4", name: "沙拉",     price: 95)
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "商品"
        tableView.rowHeight = 72
        tableView.backgroundColor = .systemGroupedBackground
        tableView.separatorStyle = .none

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "購物車(0)", style: .plain, target: self, action: #selector(openCart)
        )
        updateBadges()
    }

    @objc private func addButtonTapped(_ sender: UIButton) {
        let row = sender.tag
        guard row >= 0 && row < products.count else { return }
        let p = products[row]
        print("✅ addButtonTapped row:", row, p.name)
        Cart.shared.add(p)
        updateBadges()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateBadges()
    }

    @objc private func openCart() {
        if let idx = cartTabIndex() {
            tabBarController?.selectedIndex = idx
        }
    }

    private func cartTabIndex() -> Int? {
        // 先用型別判斷
        if let vcs = tabBarController?.viewControllers {
            for (i, vc) in vcs.enumerated() {
                if let nav = vc as? UINavigationController,
                   nav.viewControllers.first is CartTableViewController {
                    return i
                }
            }
        }
        // 退而求其次：用標題（確保你的 Tab 標題真的是「購物車」）
        if let items = tabBarController?.tabBar.items,
           let idx = items.firstIndex(where: { $0.title == "購物車" }) {
            return idx
        }
        return nil
    }
    
    private func updateBadges() {
        let count = Cart.shared.totalCount
        if let tbc = tabBarController, let idx = cartTabIndex() {
            tbc.tabBar.items?[idx].badgeValue = (count > 0) ? "\(count)" : nil
        }
        navigationItem.rightBarButtonItem?.title = "購物車(\(count))"
    }

    // MARK: - Table DataSource
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        products.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let p = products[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "ProductCell", for: indexPath) as! ProductCell
        cell.nameLabel.text = p.name
        cell.priceLabel.text = String(format: "$ %.0f", p.price)

        // 先清掉舊目標，避免重複綁定
        cell.addButton.removeTarget(nil, action: nil, for: .allEvents)
        // 用「控制器」這邊的 selector 綁按鈕
        cell.addButton.addTarget(self, action: #selector(addButtonTapped(_:)), for: .touchUpInside)
        // 用 tag 記住第幾列
        cell.addButton.tag = indexPath.row

        // （可留可不留）如果你還想用 cell.onAdd 的寫法也可以保留
        cell.onAdd = { [weak self] in
            Cart.shared.add(p)
            self?.updateBadges()
        }
        return cell
    }


}
