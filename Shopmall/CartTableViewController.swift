import UIKit

class CartTableViewController: UITableViewController {

    // 持有一顆共用 footerLabel：每次資料變動直接改字串
    private let footerLabel = UILabel()
    // 底部總金額工具列
    private let totalBar = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterial))
    private let totalStack = UIStackView()
    private let totalTitle = UILabel()
    private let totalAmount = UILabel()
    private let totalButton = UIButton(type: .system)
    private let totalBarHeight: CGFloat = 72


    override func viewDidLoad() {
        super.viewDidLoad()
        title = "購物車"

        // 風格
        tableView.rowHeight = 76
        tableView.backgroundColor = .systemGroupedBackground
        tableView.separatorStyle = .none

        // 右上結帳
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "結帳", style: .done, target: self, action: #selector(checkout)
        )
       
        // Footer 樣式
        footerLabel.textAlignment = .right
        footerLabel.font = .systemFont(ofSize: 17)
        setupTotalBar()
        updateFooter()
    }

    private func setupTotalBar() {
        // 1) 佈局 totalBar 貼齊底部安全區
        totalBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(totalBar)
        NSLayoutConstraint.activate([
            totalBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            totalBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            totalBar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            totalBar.heightAnchor.constraint(equalToConstant: totalBarHeight)
        ])

        // 2) 內容 Stack：標題 | 空白 | 金額 | 按鈕
        totalStack.axis = .horizontal
        totalStack.alignment = .center
        totalStack.spacing = 12
        totalStack.translatesAutoresizingMaskIntoConstraints = false
        totalBar.contentView.addSubview(totalStack)

        NSLayoutConstraint.activate([
            totalStack.leadingAnchor.constraint(equalTo: totalBar.leadingAnchor, constant: 16),
            totalStack.trailingAnchor.constraint(equalTo: totalBar.trailingAnchor, constant: -16),
            totalStack.topAnchor.constraint(equalTo: totalBar.topAnchor),
            totalStack.bottomAnchor.constraint(equalTo: totalBar.bottomAnchor)
        ])

        totalTitle.text = "總金額"
        totalTitle.font = .systemFont(ofSize: 16, weight: .semibold)

        totalAmount.font = .monospacedDigitSystemFont(ofSize: 18, weight: .bold)
        totalAmount.textAlignment = .right
        totalAmount.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        totalAmount.setContentCompressionResistancePriority(.required, for: .horizontal)

        // 右側主要按鈕
        var cfg = UIButton.Configuration.filled()
        cfg.title = "去結帳"
        cfg.cornerStyle = .capsule
        cfg.baseBackgroundColor = .systemBlue
        cfg.baseForegroundColor = .white
        cfg.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 18, bottom: 10, trailing: 18)
        totalButton.configuration = cfg
        totalButton.addTarget(self, action: #selector(bottomCheckoutTapped), for: .touchUpInside)

        let spacer = UIView()
        totalStack.addArrangedSubview(totalTitle)
        totalStack.addArrangedSubview(spacer)
        totalStack.addArrangedSubview(totalAmount)
        totalStack.addArrangedSubview(totalButton)

        // 3) 上緣細線
        let topLine = UIView()
        topLine.backgroundColor = UIColor.separator.withAlphaComponent(0.35)
        topLine.translatesAutoresizingMaskIntoConstraints = false
        totalBar.contentView.addSubview(topLine)
        NSLayoutConstraint.activate([
            topLine.heightAnchor.constraint(equalToConstant: 0.5),
            topLine.leadingAnchor.constraint(equalTo: totalBar.leadingAnchor),
            topLine.trailingAnchor.constraint(equalTo: totalBar.trailingAnchor),
            topLine.topAnchor.constraint(equalTo: totalBar.topAnchor)
        ])

        // 4) 讓表格內容不被底部擋住
        tableView.contentInset.bottom = totalBarHeight + 8
        tableView.scrollIndicatorInsets.bottom = totalBarHeight + 8
    }

    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
        updateBadge()
        updateFooter()
    }

    // MARK: - Badge / Footer
    private func updateBadge() {
        let c = Cart.shared.totalCount
        tabBarController?.tabBar.items?.first { $0.title == "購物車" }?.badgeValue = (c > 0) ? "\(c)" : nil
    }

    private func updateFooter() {
        let fmt = NumberFormatter()
        fmt.numberStyle = .currency
        fmt.currencySymbol = "$ "
        fmt.maximumFractionDigits = 0

        let total = Cart.shared.totalPrice
        totalAmount.text = fmt.string(from: NSNumber(value: total)) ?? String(format: "$ %.0f", total)

        let isEmpty = Cart.shared.items.isEmpty
        totalBar.isHidden = isEmpty
        totalButton.isEnabled = !isEmpty
        totalButton.alpha = isEmpty ? 0.5 : 1.0

        // 依顯示狀態調整底部 inset
        let inset = isEmpty ? 0 : (totalBarHeight + 8)
        tableView.contentInset.bottom = inset
        tableView.scrollIndicatorInsets.bottom = inset
    }


    // MARK: - Actions
    @objc private func checkout() {
        let total = Cart.shared.totalPrice
        let a = UIAlertController(title: "結帳",
                                  message: String(format: "總金額：$ %.0f", total),
                                  preferredStyle: .alert)
        a.addAction(.init(title: "確定", style: .default))
        present(a, animated: true)
    }

    // MARK: - DataSource
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        Cart.shared.items.count
    }

    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let item = Cart.shared.items[indexPath.row]

        let cell = tableView.dequeueReusableCell(withIdentifier: "CartCell")
            ?? UITableViewCell(style: .subtitle, reuseIdentifier: "CartCell")

        // 卡片風格
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        if cell.contentView.viewWithTag(999) == nil {
            let card = UIView()
            card.tag = 999
            card.translatesAutoresizingMaskIntoConstraints = false
            card.backgroundColor = .secondarySystemBackground
            card.layer.cornerRadius = 14
            card.layer.shadowColor = UIColor.black.withAlphaComponent(0.1).cgColor
            card.layer.shadowOpacity = 1
            card.layer.shadowRadius = 8
            card.layer.shadowOffset = CGSize(width: 0, height: 4)
            cell.contentView.insertSubview(card, at: 0)
            NSLayoutConstraint.activate([
                card.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 12),
                card.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -12),
                card.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 6),
                card.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -6)
            ])
        }

        // 文字
        cell.textLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        cell.textLabel?.text = item.product.name

        let subtotal = Double(item.qty) * item.product.price
        cell.detailTextLabel?.text = String(format: "數量：%d   小計：$ %.0f（單價 $ %.0f）",
                                            item.qty, subtotal, item.product.price)
        cell.detailTextLabel?.textColor = .secondaryLabel

        // 右側 – 數量 + 控制
        cell.accessoryView = makeStepper(for: indexPath.row, qty: item.qty)

        return cell
    }

    // 左滑刪除整項
    override func tableView(_ tableView: UITableView,
                            commit editingStyle: UITableViewCell.EditingStyle,
                            forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let product = Cart.shared.items[indexPath.row].product
            Cart.shared.delete(product)
            tableView.performBatchUpdates({
                tableView.deleteRows(at: [indexPath], with: .automatic)
            }, completion: { _ in
                if Cart.shared.items.isEmpty { tableView.reloadData() }
                self.updateBadge()
                self.updateFooter()
            })
        }
    }

    // 右滑 +1 / -1
    override func tableView(_ tableView: UITableView,
                            trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {

        let item = Cart.shared.items[indexPath.row]
        let product = item.product

        let plus = UIContextualAction(style: .normal, title: "+1") { _,_,done in
            Cart.shared.add(product)
            tableView.reloadRows(at: [indexPath], with: .none)
            self.updateBadge()
            self.updateFooter()
            done(true)
        }

        let minus = UIContextualAction(style: .destructive, title: "-1") { _,_,done in
            Cart.shared.decrement(product)
            let stillExists = Cart.shared.items.contains { $0.product.id == product.id }

            if stillExists {
                tableView.reloadRows(at: [indexPath], with: .none)
            } else {
                tableView.performBatchUpdates({
                    tableView.deleteRows(at: [indexPath], with: .automatic)
                }, completion: { _ in
                    if Cart.shared.items.isEmpty { tableView.reloadData() }
                })
            }
            self.updateBadge()
            self.updateFooter()
            done(true)
        }

        return UISwipeActionsConfiguration(actions: [minus, plus])
    }

    // MARK: - Footer
    override func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        footerLabel
    }
    override func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        44
    }

    // MARK: - Stepper（右側 – / +）
    private func makeStepper(for row: Int, qty: Int) -> UIView {
        let minus = UIButton(type: .system)
        var mcfg = UIButton.Configuration.tinted()
        mcfg.title = "–"; mcfg.cornerStyle = .capsule
        minus.configuration = mcfg
        minus.tag = row
        minus.addTarget(self, action: #selector(minusTapped(_:)), for: .touchUpInside)

        let plus = UIButton(type: .system)
        var pcfg = UIButton.Configuration.tinted()
        pcfg.title = "+"; pcfg.cornerStyle = .capsule
        plus.configuration = pcfg
        plus.tag = row
        plus.addTarget(self, action: #selector(plusTapped(_:)), for: .touchUpInside)

        let qtyLabel = UILabel()
        qtyLabel.text = "\(qty)"
        qtyLabel.font = .monospacedDigitSystemFont(ofSize: 16, weight: .medium)
        qtyLabel.textAlignment = .center
        qtyLabel.widthAnchor.constraint(equalToConstant: 36).isActive = true

        let stack = UIStackView(arrangedSubviews: [minus, qtyLabel, plus])
        stack.axis = .horizontal
        stack.spacing = 6
        return stack
    }

    @objc private func plusTapped(_ sender: UIButton) {
        let row = sender.tag
        guard row >= 0 && row < Cart.shared.items.count else { return }
        let p = Cart.shared.items[row].product
        Cart.shared.add(p)
        tableView.reloadRows(at: [IndexPath(row: row, section: 0)], with: .none)
        updateBadge()
        updateFooter()
    }

    @objc private func minusTapped(_ sender: UIButton) {
        let row = sender.tag
        guard row >= 0 && row < Cart.shared.items.count else { return }
        let p = Cart.shared.items[row].product

        Cart.shared.decrement(p)
        if let idx = Cart.shared.items.firstIndex(where: { $0.product.id == p.id }) {
            tableView.reloadRows(at: [IndexPath(row: idx, section: 0)], with: .none)
        } else {
            tableView.performBatchUpdates({
                tableView.deleteRows(at: [IndexPath(row: row, section: 0)], with: .automatic)
            }, completion: { _ in
                if Cart.shared.items.isEmpty { self.tableView.reloadData() }
            })
        }
        updateBadge()
        updateFooter()
    }
    
    @objc private func bottomCheckoutTapped() {
        checkout() // 呼叫你原來的 @objc private func checkout()
    }

}
