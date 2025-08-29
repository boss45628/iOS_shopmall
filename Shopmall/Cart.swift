//
//  Cart.swift
//  Shopmall
//
//  Created by hwgroup on 2025/8/26.
//

import Foundation

struct CartItem {
    let product: Product
    var qty: Int
}

final class Cart {
    static let shared = Cart()
    private(set) var items: [CartItem] = []

    func add(_ product: Product) {
        if let i = items.firstIndex(where: { $0.product.id == product.id }) {
            items[i].qty += 1
        } else {
            items.append(CartItem(product: product, qty: 1))
        }
    }

    func decrement(_ product: Product) {
        guard let i = items.firstIndex(where: { $0.product.id == product.id }) else { return }
        items[i].qty -= 1
        if items[i].qty <= 0 { items.remove(at: i) }
    }

    func delete(_ product: Product) {
        items.removeAll { $0.product.id == product.id }
    }

    var totalCount: Int { items.reduce(0) { $0 + $1.qty } }
    var totalPrice: Double { items.reduce(0) { $0 + Double($1.qty) * $1.product.price } }
}

