// Copyright 2026 AppWizz Kai
// Licensed under the Apache License, Version 2.0.
import SwiftUI

struct ContentView: View {
    @State private var testText = ""
    var body: some View {
        VStack(spacing: 16) {
            Text("IPAキーボード改")
                .font(.largeTitle).bold()
            Text("設定 → 一般 → キーボード → キーボード → 新しいキーボードを追加…\nで「IPAキーボード改」を有効にしてください。\n地球儀キーで切り替えられます。")
                .multilineTextAlignment(.center)
            TextField("ここで試し打ち /kʲoː/", text: $testText)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
            Spacer()
        }
        .padding()
    }
}
