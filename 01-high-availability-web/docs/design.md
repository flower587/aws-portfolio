# 高可用性Webシステム 設計書

## 1. システム概要

AWS上に高可用性・拡張性・セキュリティを考慮したWebシステム基盤を構築する。

複数のAvailability Zone（以下、AZ）を使用し、Webサーバーおよびデータベースを冗長化することで、単一障害点を削減する。

また、アクセス負荷に応じたWebサーバーの自動増減、および障害発生時の自動復旧が可能な構成とする。

本環境はインフラ基盤の設計・構築・検証を目的とした学習用環境とする。

## 2. 基本情報

| 項目 | 設定値 |
|---|---|
| プロジェクト名 | 高可用性Webシステム |
| クラウドサービス | AWS |
| リージョン | ap-southeast-2（シドニー） |
| Availability Zone | ap-southeast-2a、ap-southeast-2b |
| VPC CIDR | 10.0.0.0/16 |
| 環境区分 | 検証環境 |

## 3. システム構成図

![高可用性Webシステム構成図](diagram/high-availability-web_diagram.png)

## 4. ネットワーク設計

### 4.1 設計方針

- 単一AZ障害の影響を軽減するため、2つのAZを使用する。
- ALBおよびNAT GatewayはPublic Subnetに配置する。
- EC2およびRDSはPrivate Subnetに配置する。
- Webサーバー用とデータベース用のサブネットを分離する。
- 各AZのEC2は、同一AZに配置されたNAT Gatewayを経由して外部通信を行う。
- RDS用サブネットにはインターネット向けのデフォルトルートを設定しない。

### 4.2 VPC設計

| 設計項目 | 設定値 |
|---|---|
| VPC名 | ha-web-vpc |
| IPv4 CIDR | 10.0.0.0/16 |
| DNS解決 | 有効 |
| DNSホスト名 | 有効 |
| 使用AZ数 | 2 |
| Internet Gateway | ha-web-igw |

### 4.3 サブネット設計

| 名前 | CIDR | AZ | 用途 |
|---|---|---|---|
| public-a | 10.0.11.0/24 | ap-southeast-2a | ALB、NAT Gateway |
| public-b | 10.0.12.0/24 | ap-southeast-2b | ALB、NAT Gateway |
| private-a | 10.0.21.0/24 | ap-southeast-2a | EC2 |
| private-b | 10.0.22.0/24 | ap-southeast-2a | RDS |
| private-c | 10.0.23.0/24 | ap-southeast-2b | EC2 |
| private-d | 10.0.24.0/24 | ap-southeast-2b | RDS |

用途ごとにサブネットを分離し、ルーティングおよび通信制御を個別に管理できる構成とする。

### 4.4 Internet Gateway設計

| 設計項目 | 設定値 |
|---|---|
| 名前 | ha-web-igw |
| 接続先 | ha-web-vpc |
| 用途 | VPCとインターネット間の通信 |

### 4.5 NAT Gateway設計

| 設計項目 | NAT Gateway A | NAT Gateway B |
|---|---|---|
| 名前 | ha-web-nat-public-a | ha-web-nat-public-b |
| 配置サブネット | public-a | public-b |
| Availability Zone | ap-southeast-2a | ap-southeast-2b |
| 接続タイプ | Public | Public |
| Elastic IP | 割り当てあり | 割り当てあり |
| 利用サブネット | private-a | private-c |

各AZにNAT Gatewayを配置し、EC2からの外部通信は同一AZのNAT Gatewayを経由する構成とする。

NAT Gatewayを1台に集約する場合と比較してコストは増加するが、AZ間の依存関係を減らし、単一AZ障害による外部通信への影響を軽減する。

### 4.6 ルーティング設計

| ルートテーブル | 関連付けサブネット | 宛先 | ターゲット |
|---|---|---|---|
| Public | public-a、public-b | 10.0.0.0/16 | local |
| Public | public-a、public-b | 0.0.0.0/0 | Internet Gateway |
| Private for EC2-a | private-a | 10.0.0.0/16 | local |
| Private for EC2-a | private-a | 0.0.0.0/0 | NAT Gateway A |
| Private for EC2-b | private-c | 10.0.0.0/16 | local |
| Private for EC2-b | private-c | 0.0.0.0/0 | NAT Gateway B |
| Private for RDS | private-b、private-d | 10.0.0.0/16 | local |

RDS用サブネットにはインターネット向けのデフォルトルートを設定せず、VPC内の通信経路のみを保持する。

## 5. セキュリティ設計

### 5.1 設計方針

- インターネットからのWebアクセスはALBを経由する。
- EC2およびRDSにはパブリックIPアドレスを割り当てない。
- ALBからEC2への通信はHTTP（TCP 80）を使用する。
- EC2からRDSへの通信はMySQL（TCP 3306）を使用する。
- EC2から外部への通信はHTTPS（TCP 443）を許可する。
- EC2の管理接続にはSession Managerを使用し、SSH用ポートは開放しない。
- EBSおよびRDSのストレージ暗号化を有効とする。
- RDSのマスターパスワードはAWS Secrets Managerで管理する。
- EC2のインスタンスメタデータへのアクセスにはIMDSv2を必須とする。

### 5.2 HTTPS通信方針

本番環境を想定し、クライアントとALB間の通信にはHTTPSを使用する方針とする。

本検証環境ではHTTPによるインフラの動作確認を目的とするため、HTTPSリスナーおよびSSL/TLS証明書は実装対象外とする。

本番環境への拡張を想定し、ALBのセキュリティグループにはTCP 443のインバウンド許可ルールを残す。

本番環境への移行時には、以下を実施する。

- ACMによるSSL/TLS証明書の管理
- ALBへのHTTPSリスナーの追加
- HTTPからHTTPSへのリダイレクト設定

### 5.3 セキュリティグループ設計

| 名前 | 適用対象 |
|---|---|
| ha-web-alb-sg | ALB |
| ha-web-ec2-sg | EC2 |
| ha-web-rds-sg | RDS |

### 5.4 通信許可ルール

| SG | 方向 | プロトコル | ポート | 送信元・宛先 | 用途 |
|---|---|---|---|---|---|
| ALB-SG | Inbound | TCP | 80 | 0.0.0.0/0 | Webアクセス |
| ALB-SG | Inbound | TCP | 443 | 0.0.0.0/0 | 将来のHTTPS対応 |
| ALB-SG | Outbound | TCP | 80 | EC2-SG | Web通信・ヘルスチェック |
| EC2-SG | Inbound | TCP | 80 | ALB-SG | ALBからの通信 |
| EC2-SG | Outbound | TCP | 443 | 0.0.0.0/0 | SSM・パッケージ取得等 |
| EC2-SG | Outbound | TCP | 3306 | RDS-SG | DB接続 |
| RDS-SG | Inbound | TCP | 3306 | EC2-SG | MySQL接続 |
| RDS-SG | Outbound | - | - | 許可なし | - |

セキュリティグループは用途ごとに分離し、実装および将来の拡張に必要な通信のみを許可する。

セキュリティグループはステートフルであるため、許可された通信に対する応答通信について個別の許可ルールは設定しない。

## 6. ALB設計

ALBを使用して、複数AZに配置されたEC2へのWebリクエストの負荷分散を行う。

ヘルスチェックによって異常と判定されたEC2を負荷分散対象から除外し、正常なEC2への通信を継続する。

### 6.1 基本設定

| 設計項目 | 設定値 |
|---|---|
| ロードバランサー名 | ha-web-alb |
| 種別 | Application Load Balancer |
| スキーム | Internet-facing |
| 配置サブネット | public-a、public-b |
| セキュリティグループ | ha-web-alb-sg |

### 6.2 リスナー設計

| プロトコル | ポート | デフォルトアクション | 実装状況 |
|---|---|---|---|
| HTTP | 80 | ターゲットグループへ転送 | 実装済み |
| HTTPS | 443 | ターゲットグループへ転送 | 本番環境での実装を想定 |

### 6.3 ターゲットグループ設計

| 設計項目 | 設定値 |
|---|---|
| 名前 | ha-web-tg |
| ターゲットタイプ | Instance |
| プロトコル | HTTP |
| ポート | 80 |
| ターゲット登録 | Auto Scaling Groupによる自動登録 |

### 6.4 ヘルスチェック設計

| 設計項目 | 設定値 |
|---|---|
| プロトコル | HTTP |
| パス | / |
| ポート | Traffic port |
| チェック間隔 | 30秒 |
| タイムアウト | 5秒 |
| 正常判定しきい値 | 2回 |
| 異常判定しきい値 | 2回 |
| 成功コード | 200 |

## 7. EC2設計

EC2を複数AZに配置し、Webサーバーとして使用する。

EC2には永続的なアプリケーションデータを保持させず、障害発生時やスケーリング時に同一構成のインスタンスを再生成できる構成とする。

### 7.1 Launch Template

| 設計項目 | 設定値 |
|---|---|
| 名前 | ha-web-lt |
| OS | Amazon Linux 2023 |
| AMI取得方法 | SSM Parameter Store |
| AMI選定方針 | 最新のAmazon Linux 2023 AMIを取得 |
| アーキテクチャ | x86_64 |
| インスタンスタイプ | t3.micro |
| 配置サブネット | private-a、private-c |
| パブリックIP | 割り当てなし |
| セキュリティグループ | ha-web-ec2-sg |
| IAMインスタンスプロファイル | ha-web-ec2-profile |
| IMDSv2 | 必須 |
| 管理接続方式 | Session Manager |

### 7.2 EBS設計

| 設計項目 | 設定値 |
|---|---|
| ボリュームタイプ | gp3 |
| 容量 | 8 GiB |
| 暗号化 | 有効 |
| インスタンス終了時の削除 | 有効 |

### 7.3 ソフトウェア設計

| ソフトウェア | 用途 |
|---|---|
| Apache HTTP Server | Webサーバー |
| MariaDB Client | RDS接続・データ操作試験 |
| SSM Agent | EC2の管理接続 |

User Dataを使用して、インスタンス起動時に以下の処理を自動実行する。

1. 必要なソフトウェアのインストール
2. インスタンスのホスト名を表示するWebページの作成
3. Apache HTTP Serverの起動
4. Apache HTTP Serverの自動起動設定

Webページにホスト名を表示することで、ALBによる負荷分散の動作を確認できるようにする。

## 8. Auto Scaling設計

アクセス負荷の増減に応じてEC2インスタンス数を自動調整する。

また、異常と判定されたEC2を自動的に置換することで、正常なWebサーバーの台数を維持する。

### 8.1 Auto Scaling Group

| 設計項目 | 設定値 |
|---|---|
| 名前 | ha-web-asg |
| 最小インスタンス数 | 2 |
| 初期希望インスタンス数 | 2 |
| 最大インスタンス数 | 4 |
| 配置サブネット | private-a、private-c |
| Launch Template | ha-web-lt |
| ターゲットグループ | ha-web-tg |
| ヘルスチェックタイプ | ELB |
| ヘルスチェック猶予期間 | 300秒 |

### 8.2 スケーリングポリシー

| 設計項目 | 設定値 |
|---|---|
| ポリシー名 | ha-web-policy |
| スケーリング方式 | Target Tracking |
| メトリクス | ALBRequestCountPerTarget |
| ターゲット値 | 100リクエスト/分/ターゲット |
| スケールアウト | 有効 |
| スケールイン | 有効 |

ターゲット当たりのリクエスト数が設定値に近づくよう、EC2インスタンス数を自動調整する。

本検証環境ではスケーリング動作を確認しやすくするため、ターゲット値を100に設定する。

本番環境では負荷試験結果やアプリケーションの処理能力を基に、適切なターゲット値を決定する。

## 9. RDS設計

RDS for MySQLを使用し、データベース基盤を構築する。

Multi-AZ構成を採用し、Primary DBに障害が発生した場合はStandby DBへのフェイルオーバーによって復旧する。

### 9.1 基本設定

| 設計項目 | 設定値 |
|---|---|
| DB識別子 | ha-web-db |
| データベースエンジン | MySQL |
| DBインスタンスクラス | db.t3.micro |
| ストレージタイプ | gp3 |
| ストレージ容量 | 20 GiB |
| ストレージ暗号化 | 有効 |
| Multi-AZ | 有効 |
| パブリックアクセス | 無効 |
| DBポート | TCP 3306 |
| DBサブネットグループ | ha-web-db-subnet-group |
| 配置サブネット | private-b、private-d |
| セキュリティグループ | ha-web-rds-sg |
| マスターユーザー名 | admin |
| パスワード管理 | AWS Secrets Manager |
| 削除保護 | 無効 |

### 9.2 接続方針

- EC2からのMySQL接続のみを許可する。
- RDSへの接続にはDNSエンドポイントを使用する。
- DBへの接続試験ではTLSによる暗号化およびサーバー証明書の検証を行う。
- データベースの認証情報はソースコードに直接記載しない。

### 9.3 障害復旧方針

Multi-AZ構成により、Primary DBの障害時にはStandby DBへの自動フェイルオーバーを行う。

フェイルオーバー後は同一のRDSエンドポイントを使用して再接続する。

なお、フェイルオーバー中には一時的なDB接続の中断が発生する可能性がある。

### 9.4 削除保護方針

本環境は検証用途であるため、環境削除を容易にする目的で削除保護を無効とする。

本番環境では誤削除によるデータ消失を防止するため、削除保護の有効化および最終スナップショットの取得を検討する。

## 10. IAM設計

EC2の管理接続にSession Managerを使用するため、必要なIAMロールをインスタンスに割り当てる。

| 設計項目 | 設定値 |
|---|---|
| IAMロール名 | ha-web-ec2-role |
| 信頼されたサービス | ec2.amazonaws.com |
| 許可ポリシー | AmazonSSMManagedInstanceCore |
| インスタンスプロファイル | ha-web-ec2-profile |
| 適用対象 | EC2 |

EC2にはSession Managerの利用に必要な権限を付与し、長期的なAWSアクセスキーは配置しない。

## 11. 監視設計

AWSサービスの標準監視機能を利用し、各リソースの稼働状況および障害発生時の動作を確認する。

| 監視対象 | 監視方法 | 用途 |
|---|---|---|
| Webサービス | ALB Health Check | Webサービスの正常性確認 |
| 正常ターゲット数 | ALB Target Group | Webサーバーの稼働状況確認 |
| ターゲット当たりのリクエスト数 | CloudWatch RequestCountPerTarget | スケーリング判定 |
| EC2インスタンス数 | Auto Scaling Group | インスタンスの増減確認 |
| スケーリング動作 | Auto Scaling Activity History | 自動増減・置換履歴の確認 |
| RDS稼働状態 | RDSステータス・イベント | DB稼働状況の確認 |

スケーリング判定には、ターゲット追跡スケーリングポリシーに関連してAWSが管理するCloudWatchアラームを使用する。

障害発生時の自動通知およびログの集中管理は、今後の拡張対象とする。

## 12. バックアップ設計

### 12.1 RDSバックアップ

| 設計項目 | 設定値 |
|---|---|
| バックアップ対象 | RDS |
| 自動バックアップ | 有効 |
| バックアップ保持期間 | 7日 |
| 最終スナップショット | 作成しない |

本環境は検証用途のため、削除時の最終スナップショットは作成しない設定とする。

本番環境ではデータの重要度や復旧要件を基に、バックアップの保持期間および取得方法を決定する。

### 12.2 EC2復旧方針

EC2は永続的なアプリケーションデータを保持しない構成とする。

障害発生時にはLaunch TemplateおよびUser Dataを使用して、インスタンスを再生成する。

## 13. コスト管理設計

- 検証用途として必要最小限のインスタンスタイプを選定する。
- Auto Scaling Groupの最大インスタンス数を4台に制限する。
- RDSのストレージ容量は20 GiBとする。
- 不要な最終スナップショットを作成しない。
- 検証終了後は構築したAWSリソースを削除する。

NAT GatewayおよびRDS Multi-AZについては、コスト削減よりも可用性の検証を優先して採用する。

## 14. 設計上の判断

| 設計判断 | 採用理由 | トレードオフ・考慮事項 |
|---|---|---|
| 2AZ構成 | 単一AZ障害の影響を軽減する | 冗長化に伴うコスト増加 |
| NAT Gatewayを各AZに配置 | AZごとに外部通信経路を独立させる | NAT Gatewayの固定費増加 |
| ALBの採用 | 負荷分散および異常ターゲットの除外 | ALBの利用料金が発生する |
| Auto Scalingの採用 | 負荷変動への対応および障害時の自動置換 | 起動からサービス提供までに時間を要する |
| RDS Multi-AZ | DB障害時の自動復旧 | DBの運用コスト増加 |
| 用途別サブネット分離 | 通信経路およびアクセス制御の明確化 | 管理対象の増加 |
| Session Manager | SSHポートを開放せずに管理接続する | SSMへの通信経路が必要 |
| Secrets Manager | DB認証情報の安全な管理 | サービス利用料金が発生する |
| User Data | EC2構成の再現性向上 | 起動時の処理時間が増加する |
| EBS・RDS暗号化 | 保存データの保護 | 暗号化キーの管理が必要 |

## 15. 設計上の制約・対象外事項

本システムはAWSインフラの設計・構築技術を検証する個人学習用の環境とする。

以下は今回の実装・検証対象外とする。

- HTTPSリスナーおよびSSL/TLS証明書の実装
- Webアプリケーションとデータベースの連携
- 障害発生時の自動通知
- ログの集中管理
- バックアップからの復元検証
- リージョン障害を想定した災害復旧構成
- 本番環境における性能要件および可用性目標の策定

これらについては、本番環境への適用時または今後の機能拡張時に検討する。