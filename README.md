# 🛡️ Security Journal

ネットワーク、Linux、Webセキュリティの実験記録およびCTFのWriteup（攻略メモ）をまとめた学習リポジトリです。

## 🎯 学習の軸
- **「動く」から「仕組みがわかる」へ：** ツールをブラックボックスのまま使わず、OSI参照モデル・TCP/IPのどの階層で何が起きているかを自分の言葉で言語化する。
- **攻撃と防御の両輪：** 「どう突かれるか（攻撃視点）」と「どう防ぐか（防御・設計視点）」を必ずセットで記録する。

## 📂 ディレクトリ構成

```text
security-journal/
├── README.md
├── .gitignore
├── notes/          # 仕組みの解説・勉強メモ（proxy-and-session.md など）
├── practice/       # Wireshark・Burp・Dockerで試した実験ログ
└── ctf/            # 解いたCTFの問題と解説（picoctf, tryhackme など）
