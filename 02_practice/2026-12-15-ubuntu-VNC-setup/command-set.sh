# ==========================================
# Ubuntu xrdp（リモートデスクトップ）導入・操作コマンドまとめ
# ==========================================
# --- 1. Ubuntu標準リモートデスクトップの停止・無効化 ---
# 3389番ポートの競合を防ぐため GNOME Remote Desktop を停止・無効化
systemctl --user disable --now gnome-remote-desktop.service


# --- 2. xrdp の導入・起動 ---
# xrdp のインストール
sudo apt update && sudo apt install -y xrdp

# 暗号化通信用の権限を付与
sudo adduser xrdp ssl-cert

# xrdp の起動と自動起動の有効化
sudo systemctl enable --now xrdp


# --- 3. 本体側GUIセッションの確認・ログアウト ---
# セッション一覧を確認（SEAT列が seat0 の SESSION ID を探す）
loginctl list-sessions

# 該当セッションを強制終了（例: SESSION ID が 1 の場合）
sudo loginctl terminate-session 1


# --- 4. トラブルシュート用コマンド ---
# startwm.sh の先頭に環境変数クリア処理を追加
sudo sed -i '1a unset DBUS_SESSION_BUS_ADDRESS\nunset XDG_RUNTIME_DIR' /etc/xrdp/startwm.sh

# xrdp の再起動（設定反映）
sudo systemctl restart xrdp

# 軽量デスクトップ環境 Xfce のインストール
sudo apt update && sudo apt install -y xfce4 xfce4-goodies
