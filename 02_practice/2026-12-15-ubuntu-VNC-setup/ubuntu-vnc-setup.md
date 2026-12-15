# 自宅にある Ubuntu Desktp をMacからVNCを使ってGUIでリモートアクセスをする

## 前回の最終結論と実装

最終結論：`xrdp` に切り替え
- Ubuntu標準の GNOME Remote Desktop だと、二重ログインがが出たり出なかったリト不安定だったのと、繋がっても真っ暗な画面のままであった。
- 標準機能をオフにして **`xrdp`** を導入し、本体側はログアウト運用にすることで解決したい。

### xrdpのインストール手順

1. まず3389番ポートがぶつからないように、Ubuntu標準の機能を停止・無効化する。
`systemctl --user disable --now gnome-remote-desktop.service`

2. xrdpをインストールする
`sudo apt update && sudo apt install -y xrdp`

3. 暗号化通信の権限を与える
`sudo adduser xrdp ssl-cert`

4. xrdpを起動する
`sudo systemctl enable --now xrdp`

5. GUI画面をログアウトさせる
`loginctl list-sessions`
実行結果：
```
SESSION  UID USER  SEAT  LEADER CLASS   TTY  IDLE SINCE
      1 1000 <username> seat0 7111   user    tty2 no   -
      2 1000 <username> -     7130   manager -    no   -
     20 1000 <username> -     29576  user    -    no   -

3 sessions listed.
```
`sudo loginctl terminate-session 1`
今回は1だったが`loginctl list-sessions`の結果によっては1ではない場合がある。
SEATの部分にseat0とあるのもがそれである。

## Windows Appを利用しデスクトップを表示したかったがうまく行かなかった

100.x.x.x(TailscareのサーバーIP)にアクセスしてみたがUbuntu標準と変わらなかった。

### 解決策
1. 環境変数クリア用のシェルスクリプトを追加してみる
`sudo sed -i '1a unset DBUS_SESSION_BUS_ADDRESS\nunset XDG_RUNTIME_DIR' /etc/xrdp/startwm.sh`
xrdpの再起動
`sudo systemctl restart xrdp`
特に変化無し

これを確認したあと、SSHが受け付けなくなり、Tailscareを確認したところ、VPNも切れていた

2. 軽量デスクトップXfceを導入してみる
`sudo apt update && sudo apt install -y xfce4 xfce4-goodies`
