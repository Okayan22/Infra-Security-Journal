# macOSのOrbStackでDockerを動かしてみる

## OrbStackでDocker自体を起動・停止する
macOSにOrbStackを入れている環境で、Docker自体（OrbStackのバックグラウンドエンジン）の起動・停止方法を調べて動かしてみる。

ターミナルから操作する場合は以下の通り。

```bash
# 起動
orb start

# 停止
orb stop

# 状態確認
orb status
```

※ OrbStackアプリは起動したまま **Dockerエンジンだけ** を操作したい場合は、`orb start docker` / `orb stop docker` も使える。GUIからは、メニューバーのOrbStackアイコン → `Quit OrbStack` で停止できる。

## コンテナを動かしてみる（エラー発生）
`docker ps` や `docker ps -a` でコンテナ一覧を確認し、`docker start <コンテナ名またはID>` でコンテナを動かせる（停止は `docker stop`、再起動は `docker restart`、強制停止は `docker kill`）。

Composeを使っている場合はプロジェクトディレクトリで `docker compose up -d` / `docker compose stop` / `docker compose down`。

実際に `nginx-test2` を起動しようとしたところ、以下のエラーが出た。

```text
Error response from daemon: No such container: nginx-test2
failed to start containers: nginx-test2
```

## 解決策
`docker start` は**すでに作成済みのコンテナ**しか動かせず、`nginx-test2` というコンテナが存在しないのが原因だった。

実際に `docker ps -a` で一覧を確認してみたところ、コンテナ名は `nginx-test2` ではなく **`my-web`** だった。

```text
docker ps -a
CONTAINER ID   IMAGE     COMMAND                   CREATED       STATUS                     PORTS     NAMES
6ddf803afd2b   nginx     "/docker-entrypoint.…"   5 hours ago   Exited (0) 3 minutes ago             my-web
```

正しい名前を指定して起動したところ、コンテナ名がそのまま返ってきて正常に起動できた。

```text
docker start my-web
my-web
```

※ `docker ps` で `STATUS` が `Up ...` になっていれば稼働中。止めるときは `docker stop my-web`。
※ 一覧にそもそも存在しない（まだ作っていない／削除済み）場合は、`docker run -d --name <名前> -p 8080:80 nginx` のように新規作成して起動する（8080番ポートが使用中なら `-p 8081:80` などに変更）。

## orbって結局なんなのか
**OrbStack（オーブスタック）** は、macOS上でDockerやLinux仮想マシンを軽快に動かすためのアプリ。よく使われるDocker Desktopの軽量・高速な代替ソフトで、`orb` コマンドはそれを操作するためのもの。

* 起動が一瞬で、メモリやバッテリー消費が少ない
* UbuntuなどのLinux環境も手軽に作れる
* 自動で `.orb.local` ドメインが割り当てられ、ブラウザからアクセスしやすい
* 普段の `docker` コマンドがそのまま使える

## 追加情報（マイクラで例えると）
関係性はだいたいこんな感じ。

* **Mac（macOS）** ＝ マイクラ本体
* **OrbStack / Docker Desktop** ＝ **Fabric / Forge / NeoForge**（土台・ランチャー）
* **コンテナ（nginxなど）** ＝ **MOD**（その上で動かす機能）

マイクラと違って「Forge用MODはFabricで動かない」みたいな互換性の問題はなく、動かしている中身（Docker）は同じなので、**同じMOD（コンテナ）がそのまま動く、軽くて速い別バージョンの土台**というイメージでOK。
