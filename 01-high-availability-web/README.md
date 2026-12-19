# AWS 高可用性Webシステム

## 概要
AWS上に高可用性・拡張性・セキュリティを考慮したWebシステム基盤をTerraformで設計・構築した。

本プロジェクトでは、要件定義、設計、構築、動作試験、障害試験、環境削除までを実施した。

## 構成図
![高可用性Webシステム構成図](docs/diagram/high-availability-web_diagram.png)

## 使用技術
- AWS
  - VPC
  - EC2
  - Application Load Balancer
  - Auto Scaling
  - RDS（MySQL）
  - NAT Gateway
  - Internet Gateway
  - IAM
  - Systems Manager
  - CloudWatch
  - Simple Notification Service
- Terraform
- Amazon Linux 2023
- Apache HTTP Server
- Git / GitHub

## 設計上のポイント

### 高可用性
- 2つのAvailability Zoneを使用
- ALBによるWebリクエストの負荷分散
- Auto ScalingによるEC2の自動置換
- RDS Multi-AZによるDBの冗長化
- 各AZへのNAT Gatewayの配置

### 拡張性
- Auto Scalingによる負荷に応じたEC2の増減
- ALBRequestCountPerTargetを利用したターゲット追跡スケーリング
- EC2の最小台数を2台、最大台数を4台に設定

### セキュリティ
- 用途別にサブネットを分離
- EC2およびRDSをPrivate Subnetに配置
- Security Groupによる必要最小限の通信許可
- Session ManagerによるSSH不要の管理接続
- EBSおよびRDSのストレージ暗号化
- Secrets ManagerによるRDS認証情報の管理
- IMDSv2の必須化

### 運用
- CloudWatch + SNSによる障害通知

### コスト管理
- Auto Scalingの最大インスタンス数を制限
- 検証終了後にTerraformで環境を削除

## 試験結果
以下の試験を実施した。

| 試験分類 | 結果 |
|---|---|
| 環境構築試験 | OK |
| 設定確認試験 | OK |
| 機能試験 | OK |
| 可用性試験 | OK |
| スケーリング試験 | OK |
| Terraform構成差分確認試験 | OK |
| 環境削除試験 | OK |
| 障害検知・メール通知試験 | OK |

詳細は[試験結果一覧](docs/test/_test-list.md)を参照。


## ドキュメント
- [設計書](docs/design.md)
- [試験結果一覧](docs/test/_test-list.md)
- [高可用性Webシステム構成図](docs/diagram/high-availability-web_diagram.png)
