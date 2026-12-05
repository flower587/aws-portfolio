### 試験ID
T02

### 試験項目
ルーティング設定確認試験

### 試験目的
各サブネットのルーティングが設計通りに設定されていることを確認する。

### 試験方法
1. AWSマネジメントコンソールで構築したルートテーブルを確認する。

### 想定結果
1. 以下の想定した設定になっていること。

| サブネット | 宛先 | ターゲット |
|---|---|---|
| EC2 Private-A | 0.0.0.0/0 | NAT Gateway A |
| EC2 Private-A | 16.0.0.0/16 | local |
| EC2 Private-B | 0.0.0.0/0 | NAT Gateway B |
| EC2 Private-B | 16.0.0.0/16 | local |
| Public-A | 0.0.0.0/0 | Internet Gateway |
| Public-A | 16.0.0.0/16 | local |
| Public-B | 0.0.0.0/0 | Internet Gateway |
| Public-B | 16.0.0.0/16 | local |
| RDS Private-A | 10.0.0.0/16 | local |
| RDS Private-B | 10.0.0.0/16 | local |


### 実施結果
1. OK

### 証跡
1. 
![](<evidence/T02/T02-01.png>)
![](<evidence/T02/T02-02.png>)
![](<evidence/T02/T02-03.png>)
![](<evidence/T02/T02-04.png>)
![](<evidence/T02/T02-05.png>)
![](<evidence/T02/T02-06.png>)
![](<evidence/T02/T02-07.png>)
![](<evidence/T02/T02-08.png>)