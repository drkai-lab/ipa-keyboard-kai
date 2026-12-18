# AltStore / SideStoreで配布・インストール

## 利用者向け

1. PCにAltServer、iPhoneにAltStoreを入れる（https://altstore.io）
2. AltStoreの Sources → ＋ で次のURLを追加:
   `https://raw.githubusercontent.com/drkai-lab/ipa-keyboard-kai/master/altstore/source.json`
3. 「IPAキーボード改」をインストールし、設定 → 一般 → キーボードで有効化

無料Apple IDでは7日ごとに再署名が必要です（AltServerと同じWi-Fiにいれば自動更新）。
同時に入れられるサイドロードアプリは3つまでです。

## 開発者向け（IPAの用意）

IPAはMacでしか作れません。

1. MacのXcodeで `ios/IPAKeyboardKai.xcodeproj` を開き、Teamを設定
2. Product → Archive → Distribute App → Custom → Development でIPAを書き出す
   （AltStoreは利用者のApple IDで再署名するので、開発用署名のIPAでよい）
3. GitHub Release `ios-v0.4.0` を作り `IPAKeyboardKai.ipa` を添付
4. `altstore/source.json` の `size` をIPAの実サイズに更新してpush

## SideStore

同じソースURLがSideStoreでも使えます。SideStoreは初回だけPCが必要で、
以降はiPhone単体で再署名できます（https://sidestore.io）。
