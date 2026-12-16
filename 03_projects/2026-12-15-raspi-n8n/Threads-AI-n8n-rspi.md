# Dev Journal: 自律型Threads運用システム構築

## 1. やりたいこと（システム全体像）
Threadsのアルゴリズムをハックする完全自律型アカウント運用マシンを作る。
- **トレンド波乗り**：Web検索APIで最新トレンドを常時クロール → マス層向けに切り口を変えて企画・投稿生成
- **自動投稿管理**：1投稿目に強いフック → 1分後にツリー本編を自動連結して滞在時間稼ぎ
- **勝ちパターン言語化**：インサイトを定期回収 → バズった投稿の要因をAIが言語化してDB蓄積 → 次回生成プロンプトに自動注入
- **高速横展開**：初速バズ検知時、切り口を変えたスピンオフ投稿を即座に複数生成して投下

---

## 2. インフラ・技術スタック
- **サーバー**：Raspberry Pi 5
- **リモート環境**：Tailscale + VS Code Remote-SSH
- **オーケストレーター**：Docker版 n8n
- **SNS連携**：Meta Graph API（Threads API）
- **トレンド検索**：Tavily API（無料枠 月1,000回）
- **AI（LLM）**：OpenAI / Claude / Gemini のいずれか
- **DB・ストレージ**：Pi 5 ローカルマウント領域（`./data` にJSON/CSV保存してVS Codeで直接覗けるようにする）

---

## 3. 作業ログ

### ディレクトリ構成
```text
Threads-AI/
├── n8n/
│   ├── docker-compose.yml
│   └── n8n_data/          # n8n本体データ（自動生成）
└── data/                  # 投稿ストック・分析ログ・勝ちパターンDB
```

### `Threads-AI/n8n/docker-compose.yml` 作成
タイムゾーン日本固定 ＋ ローカルファイルアクセス許可（`/data`）を入れて構築。

```yaml
services:
  n8n:
    image: docker.io/n8nio/n8n:latest
    container_name: n8n
    restart: always
    ports:
      - "5678:5678"
    environment:
      - TZ=Asia/Tokyo
      - GENERIC_TIMEZONE=Asia/Tokyo
      - N8N_SECURE_COOKIE=false
      - N8N_RESTRICT_FILE_ACCESS_TO=/data
    volumes:
      - ./n8n_data:/home/node/.n8n
      - ../data:/data
```

### コンテナ起動コマンド
```bash
cd ~/Threads-AI/n8n && docker compose up -d
```
Dockerが入ってなかったのでsudo apt install docker.io

そのあと実行したら
unknown shorthand flag: 'd' in -d

Usage:  docker [OPTIONS] COMMAND [ARG...]

Run 'docker --help' for more information
こんなエラーが。。。
このエラーはdocker compose（Composeプラグイン）がまだインストールされていないために起きているエラーです。

`sudo apt update && sudo apt install -y docker-compose-plugin`
`docker compose up -d`
上記を順番に実行

### Docker Compose 導入 & コンテナ起動ログ（Ubuntu / ARM64）

#### 発生したエラーと原因メモ
1. **`docker compose` サブコマンド未認識**
   - OSは**Ubuntu** でComposeプラグイン未導入のため `-d` が認識されず。
   ```text
   admin@pi5server:~/Threads-AI/n8n$ docker compose up -d
   unknown shorthand flag: 'd' in -d
   ```

2. **`apt` でのプラグインインストール失敗**
   - Ubuntu標準リポジトリに `docker-compose-plugin` が無かった。
   ```text
   $ sudo apt update && sudo apt install -y docker-compose-plugin
   2 packages can be upgraded. Run 'apt list --upgradable' to see them.
   Error: Unable to locate package docker-compose-plugin
   ```

3. **Dockerソケットの権限エラー（Permission Denied）**
   - GitHub公式から ARM64 バイナリを直置きして `docker compose` は通ったが、`admin` ユーザーが `docker` グループに入っていなかった。
   ```text
   admin@pi5server:~/Threads-AI/n8n$ cd ~/Threads-AI/n8n && docker compose up -d
   permission denied while trying to connect to the docker API at unix:///var/run/docker.sock
   ```

---

#### 解決コマンド & 起動成功ログ
```bash
# 1. Compose v2 プラグインをGitHubから直置き
mkdir -p ~/.docker/cli-plugins
curl -SL [https://github.com/docker/compose/releases/latest/download/docker-compose-linux-aarch64](https://github.com/docker/compose/releases/latest/download/docker-compose-linux-aarch64) -o ~/.docker/cli-plugins/docker-compose
chmod +x ~/.docker/cli-plugins/docker-compose

# 2. データ用ディレクトリ事前作成（権限ズレ防止）
mkdir -p ~/Threads-AI/n8n/n8n_data ~/Threads-AI/data

# 3. dockerグループにadmin追加してそのまま起動
sudo usermod -aG docker $USER
sg docker -c "docker compose up -d"
```

成功出力：
```text
[+] up 21/21
 ✔ Image docker.io/n8nio/n8n:latest Pulled  61.1s
 ✔ Network n8n_default              Created  0.4s
 ✔ Container n8n                    Started 25.7s
```

n8nにログインした
ダッシュボードが現れた

一通りのGmailアカウント作成とfacabookアカウント作成、instaglam,threadsアカウント作成までした
アカウントの公開設定と、各種名前の仮登録(test)をした。

geministudioAPIの取得
18歳未満は不可ということでローカルLLMも考えたが厳しいので諦めた

Dockerを止めたコマンド
cd ~/Threads-AI/n8n
docker compose stop


# 2027/09/13になったら再び開始する

n8n Docker起動コマンド

# そのまま再開する場合
cd ~/Threads-AI/n8n && docker compose start

# 最新版のn8nにアップデートして再開する場合
cd ~/Threads-AI/n8n && docker compose pull && docker compose up -d

---

## 4. Next Actions（TODO更新）

- [x] **Pi 5 インフラ構築 & n8n Docker 起動完了**
- [ ] **n8n 初期ログイン**
  - Macブラウザから `http://[Pi5のTailscale IP]:5678` を開いてオーナーアカウント作成
- [ ] **Threads API（Meta Graph API）長期トークン一発発行**
  - ※前提：Threadsアカウントは「公開アカウント」にしておく（非公開だと自動延長不可）
  - [ ] Meta for Developers でアプリ作成（「Threads APIにアクセス」）
  - [ ] ユースケース → カスタマイズ → 権限追加：`threads_basic`, `threads_content_publish`, `threads_manage_insights`, `threads_manage_replies`
  - [ ] アプリの役割 → 「Threadsテスター」に自分のアカウント追加
  - [ ] Threads側（設定 → アカウント → ウェブサイトのアクセス許可 → 招待）でテスター承認
  - [ ] カスタマイズ → 設定（Settings）内の **「ユーザートークン生成ツール（User Token Generator）」** から自分のアカウント横の「生成」を押して **60日有効の長期トークン** を直接取得（※URL入力欄が空で保存できない場合は仮で `https://localhost/` を入れて保存）
- [ ] **外部APIキー取得**
  - [ ] Tavily API キー取得（`tvly-...` / 無料枠月1,000回）
  - [ ] 使うLLMを決めてAPIキー取得（OpenAI / Claude / Gemini のどれか）
- [ ] **n8n ワークフロー実装（JSONコピペ）**
  - [ ] WF0：長期トークン定期自動リフレッシュ（`refresh_access_token` で60日期限を半永久延長）
  - [ ] WF1：トレンド検索 → 勝ちパターン参照 → 投稿案生成 → `/data` 保存
  - [ ] WF2：定時自動投稿（1投稿目フック ＋ 1分後ツリー本編連結）
  - [ ] WF3：インサイト自動回収 → バズ要因言語化 → スピンオフ高速生成
