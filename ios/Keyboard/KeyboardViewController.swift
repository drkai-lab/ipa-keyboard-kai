// Copyright 2026 AppWizz Kai
// Licensed under the Apache License, Version 2.0.
import UIKit

/// IPAキーボード改 for iOS: same Japanese-first arrangement as Android,
/// long-press neighbours with small hints, symbols page, globe key.
final class KeyboardViewController: UIInputViewController {
    private var page = 0 // 0 main, 1 symbols, 2 symbols2 (full chart)
    private var rowsStack: UIStackView!
    private var popup: UIView?
    private var deleteTimer: Timer?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.13, green: 0.13, blue: 0.15, alpha: 1)
        rowsStack = UIStackView()
        rowsStack.axis = .vertical
        rowsStack.spacing = 6
        rowsStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(rowsStack)
        NSLayoutConstraint.activate([
            rowsStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            rowsStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            rowsStack.topAnchor.constraint(equalTo: view.topAnchor, constant: 6),
            rowsStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -4),
            view.heightAnchor.constraint(equalToConstant: 260),
        ])
        rebuild()
    }

    private func rebuild() {
        rowsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let page = [IPALayout.main, IPALayout.symbols, IPALayout.symbols2][self.page]
        for (index, row) in page.enumerated() {
            let stack = UIStackView()
            stack.axis = .horizontal
            stack.spacing = 4
            stack.distribution = .fillEqually
            // Vowel row gets a delete key at the end, like Android.
            let isVowelRow = self.page == 0 && index == 2
            for key in row { stack.addArrangedSubview(makeKey(key)) }
            if isVowelRow { stack.addArrangedSubview(makeDeleteKey()) }
            rowsStack.addArrangedSubview(stack)
        }
        if self.page > 0 {
            // Symbols page still needs delete within reach.
            let stack = UIStackView()
            stack.axis = .horizontal
            stack.spacing = 4
            stack.distribution = .fillEqually
            stack.addArrangedSubview(makeDeleteKey())
            rowsStack.addArrangedSubview(stack)
        }
        rowsStack.addArrangedSubview(makeBottomRow())
    }

    private func styledButton(_ title: String) -> UIButton {
        let button = UIButton(type: .custom)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 20)
        button.backgroundColor = UIColor(red: 0.25, green: 0.25, blue: 0.28, alpha: 1)
        button.layer.cornerRadius = 6
        button.heightAnchor.constraint(equalToConstant: 44).isActive = true
        return button
    }

    private func makeKey(_ key: IPAKey) -> UIButton {
        let button = styledButton(key.label)
        if !key.neighbours.isEmpty {
            // Gboard-style hint: neighbours, small, top-right.
            let hint = UILabel()
            hint.text = key.neighbours.joined()
            hint.font = .systemFont(ofSize: 9)
            hint.textColor = UIColor(white: 0.75, alpha: 1)
            hint.translatesAutoresizingMaskIntoConstraints = false
            button.addSubview(hint)
            NSLayoutConstraint.activate([
                hint.topAnchor.constraint(equalTo: button.topAnchor, constant: 2),
                hint.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -3),
            ])
            let longPress = UILongPressGestureRecognizer(
                target: self, action: #selector(longPressed(_:)))
            longPress.minimumPressDuration = 0.35
            button.addGestureRecognizer(longPress)
        }
        button.accessibilityValue = key.output
        button.accessibilityHint = key.neighbours.joined(separator: " ")
        button.addTarget(self, action: #selector(keyTapped(_:)), for: .touchUpInside)
        return button
    }

    private func makeDeleteKey() -> UIButton {
        let button = styledButton("⌫")
        button.backgroundColor = UIColor(red: 0.35, green: 0.35, blue: 0.38, alpha: 1)
        button.addTarget(self, action: #selector(deleteDown), for: .touchDown)
        button.addTarget(self, action: #selector(deleteUp),
                         for: [.touchUpInside, .touchUpOutside, .touchCancel])
        return button
    }

    private func makeBottomRow() -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 4
        let pageButton = styledButton(["?123", "=\\<", "IPA"][page])
        pageButton.titleLabel?.font = .systemFont(ofSize: 15)
        pageButton.addTarget(self, action: #selector(togglePage), for: .touchUpInside)
        let globe = styledButton("🌐")
        globe.addTarget(self, action: #selector(nextKeyboard), for: .touchUpInside)
        let space = styledButton("space")
        space.titleLabel?.font = .systemFont(ofSize: 15)
        space.accessibilityValue = " "
        space.addTarget(self, action: #selector(keyTapped(_:)), for: .touchUpInside)
        let enter = styledButton("⏎")
        enter.accessibilityValue = "\n"
        enter.addTarget(self, action: #selector(keyTapped(_:)), for: .touchUpInside)
        for b in [pageButton, globe, space, enter] { stack.addArrangedSubview(b) }
        space.widthAnchor.constraint(equalTo: stack.widthAnchor, multiplier: 0.45).isActive = true
        return stack
    }

    @objc private func keyTapped(_ sender: UIButton) {
        dismissPopup()
        if let output = sender.accessibilityValue {
            textDocumentProxy.insertText(output)
        }
    }

    @objc private func togglePage() {
        page = (page + 1) % 3
        rebuild()
    }

    @objc private func nextKeyboard() {
        advanceToNextInputMode()
    }

    @objc private func deleteDown() {
        textDocumentProxy.deleteBackward()
        deleteTimer?.invalidate()
        deleteTimer = Timer.scheduledTimer(withTimeInterval: 0.45, repeats: false) { [weak self] _ in
            self?.deleteTimer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in
                self?.textDocumentProxy.deleteBackward()
            }
        }
    }

    @objc private func deleteUp() {
        deleteTimer?.invalidate()
        deleteTimer = nil
    }

    @objc private func longPressed(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began,
              let button = gesture.view as? UIButton else { return }
        let neighbours = (button.accessibilityHint ?? "")
            .split(separator: " ").map(String.init)
        guard !neighbours.isEmpty else { return }
        showPopup(above: button, options: neighbours)
    }

    private func showPopup(above button: UIButton, options: [String]) {
        dismissPopup()
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 4
        stack.backgroundColor = UIColor(red: 0.2, green: 0.2, blue: 0.23, alpha: 1)
        stack.layer.cornerRadius = 8
        stack.layoutMargins = UIEdgeInsets(top: 4, left: 4, bottom: 4, right: 4)
        stack.isLayoutMarginsRelativeArrangement = true
        for option in options {
            let b = styledButton(option)
            b.backgroundColor = UIColor(red: 0.77, green: 0, blue: 0, alpha: 1) // scarlet
            b.widthAnchor.constraint(equalToConstant: 44).isActive = true
            b.accessibilityValue = option
            b.addTarget(self, action: #selector(keyTapped(_:)), for: .touchUpInside)
            stack.addArrangedSubview(b)
        }
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        let width = CGFloat(options.count) * 48 + 8
        NSLayoutConstraint.activate([
            stack.bottomAnchor.constraint(equalTo: button.topAnchor, constant: -4),
            stack.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 4),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -4),
            stack.widthAnchor.constraint(equalToConstant: width),
        ])
        popup = stack
    }

    private func dismissPopup() {
        popup?.removeFromSuperview()
        popup = nil
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        if let touch = touches.first, let popup,
           !popup.frame.contains(touch.location(in: view)) {
            dismissPopup()
        }
    }
}
