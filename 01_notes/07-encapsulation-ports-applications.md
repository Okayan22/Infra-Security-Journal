# 3. カプセル化・ポート・アプリの通信

添付PDF全58ページの会話を、実際の通信の流れに沿って4分野にまとめた学習ノートです。たとえ話は理解の入口として残しつつ、混同しやすい用語や断定しすぎていた説明は補正しています。

- **カテゴリ:** Network / Protocol Stack / Transport / Application
- **キーワード:** OSI, TCP/IP, Ethernet, IP, MAC, Port, TCP, UDP, DNS, HTTP Proxy, MPTCP

## 層ごとの役割

| 層の目安 | 主な役割 | 例 |
|---|---|---|
| L1 物理 | 信号を運ぶ | 電波、光、電気 |
| L2 データリンク | 同じリンク上でフレームを届ける | Wi-Fi、Ethernet、MAC、ARP |
| L3 ネットワーク | IPネットワーク間をルーティングする | IPv4、IPv6、ICMP |
| L4 トランスポート | ホスト内の通信をポートで区別する | TCP、UDP |
| L5〜L7の目安 | アプリケーションの意味や会話を扱う | DNS、HTTP、DHCP、SSH |

OSIは整理用のモデルです。実装上のTCP/IPでは複数のOSI層がまとめて扱われることがあります。

## 送信時は包み、受信時は開く

送信側ではアプリのデータにTCP/UDP、IP、L2の情報が順に加わり、最後に電波やケーブルの信号になります。受信側は外側から順に確認します。

- **MACアドレス:** そのリンク上の次の相手。ルーターを越えるたびにL2フレームを作り直す
- **IPアドレス:** ネットワーク間の配送先。ルーターはルーティングテーブルで次ホップを決める
- **ポート番号:** 到着したホストのどのTCP/UDPサービスへ渡すかを示す

ルーターは出力リンクに合わせて新しいL2フレームを作り、IPv4のTTL（IPv6ではHop Limit）を減らして転送します。家庭のNATなどはIPやポートも変換する場合があります。

同じサブネットの相手に `ping` した場合もIP（L3）は使っています。端末が同じサブネットと判断し、ARPで相手のMACを調べ、スイッチがL2フレームを届けるので、途中のルーターを通らないだけです。

## ポートとサービス

TCP/UDPのポート番号は16ビットなので、範囲は0〜65535です。よく使われる範囲の区分は0〜1023（System）、1024〜49151（User）、49152〜65535（Dynamic/Private）です。実際の一時ポート範囲はOSや設定で異なることがあります。

| ポート | よくある用途 |
|---:|---|
| 22/TCP | SSH |
| 53/UDP・TCP | DNS |
| 67/UDP、68/UDP | DHCPv4 server/client |
| 80/TCP | HTTP |
| 443/TCP、UDP | HTTPS。HTTP/3はQUIC/UDPを使う |
| 5353/UDP | mDNS |
| 8080 | HTTP系の代替ポートとしてよく使われるが、HTTP専用と決まっているわけではない |

ポートはL4のヘッダーにありますが、番号とサービスの慣習が対応するのでL7と結びついて見えます。クライアント側は一時ポート、サーバー側は公開サービス用のポートを使うことが多いです。

## Wi-Fi接続後、Webを開くまで

```mermaid
sequenceDiagram
    participant D as 端末
    participant AP as Wi-Fi AP
    participant DHCP as DHCPサーバー
    participant DNS as DNSリゾルバー
    participant WEB as Webサーバー
    D->>AP: 無線の認証・接続
    D->>DHCP: DHCPでIP・ゲートウェイ・DNSを要求
    DHCP-->>D: ネットワーク設定を応答
    D->>AP: ARP/NDPで次ホップを解決
    D->>DNS: ドメイン名を問い合わせ
    DNS-->>D: IPアドレスを応答
    D->>WEB: TCP接続（SYN）
    WEB-->>D: SYN-ACK
    D->>WEB: ACK、その後TLS/HTTPなど
```

この順番は学習用の概略です。キャッシュ、既存接続、IPv6、VPN、プロキシなどで実際のパケット列は変わります。

## 発展テーマ：HTTPプロキシとMPTCP

- **HTTPプロキシ:** クライアントとWebサーバーの間でHTTP通信を受け取り、代わりに転送する中継役。IPルーターのようにL3だけを見る機器とは役割が違い、HTTPを理解するプロキシはアプリケーション層の情報を扱う
- **MPTCP:** TCPを拡張して、複数の経路やインターフェースを1つのTCP接続として扱えるようにする仕組み。利用には両端や経路の対応条件があるため、常にWi-Fiとモバイル回線が自動で束ねられるわけではない

## 参考仕様

- [RFC 6335: IANA Procedures for the Management of the Service Name and Transport Protocol Port Number Registry](https://www.rfc-editor.org/rfc/rfc6335.html)
- [RFC 9110: HTTP Semantics](https://www.rfc-editor.org/rfc/rfc9110.html)
- [RFC 8684: TCP Extensions for Multipath Operation with Multiple Addresses](https://www.rfc-editor.org/rfc/rfc8684.html)
