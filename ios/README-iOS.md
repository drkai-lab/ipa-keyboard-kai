# IPAキーボード改 iOS版

Android版と同じ日本語優先配列のiOSキーボード拡張です。記号ページ2枚＋長押し近傍でIPA表の全記号を網羅しています。

## MacでビルドしてiPhoneに入れる

1. このリポジトリをMacにcloneし、`ios/IPAKeyboardKai.xcodeproj` をXcodeで開く
2. 両ターゲット（IPAKeyboardKai / Keyboard）の Signing & Capabilities で自分のTeamを選ぶ（無料Apple ID可）
3. iPhoneを接続し、実機を選んで Run
4. iPhoneの設定 → 一般 → キーボード → キーボード → 新しいキーボードを追加… で「IPAキーボード改」を有効化

無料Apple IDでの実機インストールは7日で期限切れになります（再Runで更新）。
全世界配布はApp Store公開（Apple Developer Program 年99ドル＋審査）が必要です。
