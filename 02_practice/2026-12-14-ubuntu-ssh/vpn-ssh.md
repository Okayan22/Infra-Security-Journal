# ubuntu 26.04.1でmacからsshとvpnをつかってリモート接続

## ssh接続確認とtailscareの導入

ssh <username>@192.168.2.x
ssh: connect to host 192.168.2.x port 22: Connection refused
上記の結果が返ってきた

解決策
sudo apt update
sudo apt install -y openssh-server
sudo systemctl enable --now ssh

22番ポートまではいけたがそれ以降の接続ができないということでopenssh-serverをインストールしたことで解決した

### 時間をおいてもシステムが止まらないようにする
モードをハイパフォーマンスにし、自動画面ブランクと電源ボタンの動作を何もしないに設定。
自動サスペンドもオフにした

### Brewfileとbootstrap.shでアプリケーションを管理する
自分のmacのデータをベースにAIによってUbuntu用に書き直したものを使用した。※同ディレクトリ内に置いてある。

#### よく調べたらUbuntuではaptが管理してくれているためこのようなファイルは作らなくても良いことがわかった。


### tailscareの導入

課題：Homebrew版ではうまく導入できなかった

1. **権限不足（root権限が必要）**
   * `brew services` は一般ユーザー権限でサービスを起動する仕組み。
   * しかし Tailscale は仮想ネットワーク（TUNデバイス）を作るため、バックグラウンドの本体（`tailscaled`）に **root権限** が必須で起動に失敗した。
2. **サービスの未登録（`systemd`）**
   * Homebrewで入れた場合、OS標準のサービス管理（`systemctl`）には自動登録されないため `Unit not found` になった（※コマンドのスペルも `tailscared` とタイポしていた）。
3. **`sudo` 時の `PATH` リセット（`secure_path`）**
   * `sudo tailscale up` を実行すると、セキュリティ機能により一般ユーザーの `PATH`（`/home/linuxbrew/...`）が無視されるため `command not found` になった。

### 解決策
システム領域（`/usr/bin`）に入り、`systemd` に自動登録される **Ubuntu公式スクリプト（`apt`版）** で入れ直すことで解決。

### 実際に使ったコマンド
1. さっき作ったユーザー用サービスを停止
brew services stop tailscale

2. Homebrew版のtailscaleを削除
brew uninstall tailscale

3. Ubuntu公式のインストールスクリプトを実行（自動でsystemctlに登録される）
curl -fsSL https://tailscale.com/install.sh | sh

4. Tailscaleを起動してログインURLを表示
sudo tailscale up

ここまでで家の外からCLIにはアクセスできるようになった

## Ubuntu リモートデスクトップを試みる

課題：Ubuntuぼバージョンが新しくVNCには標準では対応しておらずRDPでの接続もできなかった

1. そもそもプロトコル違い（VNC vs RDP）
- Mac標準の「画面共有」アプリ（VNC / 5900番ポート）で繋ごうとしたがうまくいかなかった。
- Ubuntu 24.04以降は標準リモートデスクトップからVNCが廃止されて **RDP（3389番ポート）のみ** になっていた。
- 対策：Mac側に「Windows App（旧 Microsoft Remote Desktop）」を入れてRDPで接続することにした。

2. 認証情報の勘違い（ユーザー名が違う）
- Ubuntuのいつものログインユーザー名とパスワードを入れて何度も弾かれた。
- Ubuntu標準の「リモートデスクトップ」は、OSのログインアカウントとは**別の専用ユーザー名＆パスワード**が自動生成される仕様だった。
- しかも自動生成パスワードがキーリングと噛み合わずに弾かれることもあるので、手動で書き換えて設定し直す必要あり。

3. `Error code: 0x204`（接続自体が切れる）
- さっきまでパスワード画面まで行ってたのに突然繋がらなくなった。
- 原因：Ubuntu側が放置で自動スクリーンロック（スリープ）すると、標準リモートデスクトップの受付も裏で勝手に停止するため。

4. パスワード2回聞かれる＆無限ループ
- 1回目（リモートデスクトップ専用パス）を通過したあと、2回目（Ubuntu本体のログイン画面）が出てきて弾かれる。
- 「デスクトップ共有」と「リモートログイン」の両方がオンになっているとポート（3389）やセッションが競合して落ちる。

5. 繋がったけど画面が真っ暗（ブラックスクリーン）
- Ubuntu（GNOME）は「本体モニター側」と「リモート側」で同じユーザーの二重ログインを許してくれない。
- 本体側でログインしたままだとリモート側が真っ暗になる。
- 環境変数（`DBUS_SESSION_BUS_ADDRESS` など）が残っているとセッションがうまく立ち上がらない。

最終結論：`xrdp` に切り替え
- Ubuntu標準の GNOME Remote Desktop だと、二重ログインがが出たり出なかったリト不安定だったのと、繋がっても真っ暗な画面のままであった。
- 標準機能をオフにして **`xrdp`** を導入し、本体側はログアウト運用にすることで解決したい。

2026-12-15-ubuntu-vnc-setupに続く...
