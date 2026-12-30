# ==========================================
# macOS OrbStack / Docker 操作コマンドまとめ
# ==========================================
# --- 1. OrbStack（Dockerエンジン）の起動・停止・確認 ---
# OrbStack全体の起動
orb start

# OrbStack全体の停止
orb stop

# 状態確認
orb status

# OrbStackアプリは起動したまま、Dockerエンジンのみ起動・停止
orb start docker
orb stop docker


# --- 2. コンテナの一覧確認・操作 ---
# 稼働中のコンテナ一覧を表示
docker ps

# 停止中も含めたすべてのコンテナ一覧を表示
docker ps -a

# 既存コンテナの起動・停止・再起動・強制停止（my-web の部分は対象名またはIDに置換）
docker start my-web
docker stop my-web
docker restart my-web
docker kill my-web

# 新規コンテナの作成・バックグラウンド起動（8080番が使用中なら -p 8081:80 などに変更）
docker run -d --name my-web -p 8080:80 nginx


# --- 3. Docker Compose 操作（プロジェクトディレクトリ内で実行） ---
# コンテナの起動（バックグラウンド）
docker compose up -d

# コンテナの停止
docker compose stop

# コンテナの停止・削除
docker compose down
