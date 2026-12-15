# Linuxbrewでbrew “docker”を動かしてみる

## brewでdockerを入れてみる
まずはubuntuにdockerを入れる。
Brewfile に`brew "docker"`と記述し`bootstrap.sh`をうごかした

## 早速dockerをうごかしてみる
`sudo systemctl start docker`をしたがうまくいかなかった
エラーログ：
`Failed to start docker.service: Unit docker.service not found.`

`sudo docker run -d -p 8080:80 --name my-nginx nginx`もちろん上も上手くいかなかった
エラーログ：
`sudo: 'docker': command not found`

## 解決策
Brewではリモコン(cliクライアント)しか入らず、エンジン本体が入っていないのが問題であった

`Sudo apt install docker.io`を試してみる。→エラーも出ず導入できた。
導入後`sudo systemctl start docker`を試しエラーが出ないことを確認した。
続けて`sudo docker run -d -p 8080:80 --name my-nginx nginx`を実行したらしっかりとwebが起動した。

## dockerコマンドの新たな気づき
`sudo systemctl stop docker`をし、dockerを止めてみた

以下のログが出た
`Stopping 'docker.service', but its triggering units are still active: docker.socket`

上記はDocker本体は止めたが、次また docker コマンドが呼ばれたときにすぐ起動できるように、受付窓口（docker.socket）だけは開けておくというログである。

本来は`sudo docker stop hoge`とするのがベターだががDocker本体を先に止めたことによりこのログが出た。

その後`sudo systemctl start docker`をしたらmy-nginxまで起動していた

つまり、コンテナを動かしたままdocker本体を止めるとdockerがコンテナ稼働中と記憶し、次dckerを立ち上げるとコンテナも自動で起動するしかしコンテナから順に止めると次回起動する際もコンテナを起動しなければならない。

## 追加情報
docker.socket が稼働しているため、systemctl start docker を手動実行せずとも、sudo docker ps 等のコマンド実行をトリガーとして Docker デーモンおよび my-nginx コンテナがバックグラウンドで自動起動する。
