import UIKit

import UIKit

class ProductCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var addButton: UIButton!

    var onAdd: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        setupStyle()
    }

    private func setupStyle() {
        // 讓背景是群組色、去掉預設藍色選取
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        selectionStyle = .none

        // 做一個「卡片背景」疊在最下層（不需要改 storyboard）
        makeCardIfNeeded()

        // 字型/顏色
        nameLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        priceLabel.font = .monospacedDigitSystemFont(ofSize: 16, weight: .medium)
        priceLabel.textColor = .systemGreen

        // 加入按鈕美化（iOS 15+）
        var cfg = UIButton.Configuration.filled()
        cfg.title = "加入"
        cfg.image = UIImage(systemName: "cart.badge.plus")
        cfg.imagePadding = 6
        cfg.cornerStyle = .capsule
        cfg.baseBackgroundColor = .systemBlue
        cfg.baseForegroundColor = .white
        addButton.configuration = cfg
        addButton.addTarget(self, action: #selector(addTapped(_:)), for: .touchUpInside)
    }

    // 在 contentView 底下放一張卡片背景，不動你原本的 label/按鈕
    private func makeCardIfNeeded() {
        let tag = 999
        if contentView.viewWithTag(tag) != nil { return }

        let card = UIView()
        card.tag = tag
        card.translatesAutoresizingMaskIntoConstraints = false
        card.backgroundColor = .secondarySystemBackground
        card.layer.cornerRadius = 14
        card.layer.masksToBounds = false
        // 淺淺的陰影
        card.layer.shadowColor = UIColor.black.withAlphaComponent(0.1).cgColor
        card.layer.shadowOpacity = 1
        card.layer.shadowRadius = 8
        card.layer.shadowOffset = CGSize(width: 0, height: 4)

        contentView.insertSubview(card, at: 0)
        NSLayoutConstraint.activate([
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6)
        ])
    }

    @IBAction func addTapped(_ sender: UIButton) {
        onAdd?()
    }
}

