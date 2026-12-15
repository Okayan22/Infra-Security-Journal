# ==========================================
# Docker 導入・操作コマンドまとめ
# ==========================================
# --- 1. 導入・セットアップ ---
# Brewfile反映用スクリプトの実行
./bootstrap.sh

# Dockerエンジンのインストール
sudo apt install -y docker.io


# --- 2. Dockerサービス操作（systemd） ---
# Dockerデーモンの起動
sudo systemctl start docker

# Dockerデーモンの停止
sudo systemctl stop docker


# --- 3. コンテナ操作（Docker CLI） ---
# Nginxコンテナの作成・バックグラウンド起動（ホスト8080番ポート -> コンテナ80番ポート）, (barの部分はお好みの名前でいい)
sudo docker run -d -p 8080:80 --name bar nginx

# コンテナの停止（bar部分は対象コンテナ名に置き換えて使用）
sudo docker stop bar

# 稼働中コンテナ一覧の確認（docker.socket有効時は自動起動のトリガーにもなる）
sudo docker ps
