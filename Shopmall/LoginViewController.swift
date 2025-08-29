//
//  LoginViewController.swift
//  Shopmall
//
//  Created by hwgroup on 2025/8/28.
//

import UIKit

final class LoginViewController: UIViewController {
    @IBOutlet weak var emailField: UITextField!
    @IBOutlet weak var passwordField: UITextField!
    var onLoginSuccess: (() -> Void)?   // 給外面指定登入成功後要做什麼

    @IBAction func loginTapped(_ sender: UIButton) {
        let email = emailField?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let pwd = passwordField?.text ?? ""
        guard !email.isEmpty, !pwd.isEmpty else {
            let a = UIAlertController(title: "提醒", message: "請輸入 Email 與密碼", preferredStyle: .alert)
            a.addAction(.init(title: "確定", style: .default)); present(a, animated: true); return
        }
        onLoginSuccess?()
    }
}
