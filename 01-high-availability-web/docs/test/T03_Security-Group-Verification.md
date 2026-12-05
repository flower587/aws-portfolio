### 試験ID
T03

### 試験項目
セキュリティグループ設定確認試験

### 試験目的
設計で定義した通信のみが許可されていることを確認する。

### 試験方法
1. AWSマネジメントコンソールで構築したセキュリティグループを確認する。

### 想定結果
1. 以下の想定した設定になっていること。

| セキュリティグループ | 方向 | プロトコル | ポート | 送信元・宛先 |
|---|---|---|---|---|
| ALB-SG | Inbound | TCP | 443 | 0.0.0.0/0 |
| ALB-SG | Inbound | TCP | 80 | 0.0.0.0/0 |
| ALB-SG | Outbound | TCP | 80 | EC2-SG |
| RDS-SG | Inbound | TCP | 3306 | EC2-SG |
| RDS-SG | Outbound | - | - | 許可なし |
| EC2-SG | Inbound | TCP | 80 | ALB-SG |
| EC2-SG | Outbound | TCP | 443 | 0.0.0.0/0 |
| EC2-SG | Outbound | TCP | 3306 | RDS-SG |

### 実施結果
1. OK

### 証跡
1. 
![](<evidence/T03/T03-01.png>)
![](<evidence/T03/T03-02.png>)
![](<evidence/T03/T03-03.png>)
![](<evidence/T03/T03-04.png>)
![](<evidence/T03/T03-05.png>)
![](<evidence/T03/T03-06.png>)