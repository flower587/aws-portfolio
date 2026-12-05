### 試験ID
T01
### 試験項目
Terraform構築試験

### 試験目的
Terraformを使用して、設計通りにAWSリソースを構築できることを確認する。

### 試験方法
1. 操作端末で以下のコマンドを実行する。
```
terraform validate
terraform plan
terraform apply
```
2. AWSマネジメントコンソールでVPCのリソースマップを確認する。
3. AWSマネジメントコンソールで構築したEC2のインスタンスの状態を確認する。
4. AWSマネジメントコンソールで構築したRDSのステータスを確認する。
5. AWSマネジメントコンソールで構築したALBの状態を確認する。
6. AWSマネジメントコンソールでターゲットグループからインスタンスのヘルスステータスを確認する。
### 想定結果
1. 以下の表示がされること。
```
Apply complete!
```
2. 以下のリソースが構築されていること。
- VPC(ha-web-vpc)
- サブネット(ha-web-public-a, ha-web-public-b, ha-web-private-a, ha-web-private-b, ha-web-private-c, ha-web-private-d)
- ルートテーブル(ha-web-public-rt, ha-web-private-for_ec2_rt-public-a, ha-web-private-for_ec2_rt-public-b, ha-web-private-for_RDS-rt, メインルートテーブル)
- インターネットゲートウェイ(ha-web-igw)
- NATゲートウェイ(ha-web-nat-public-a, ha-web-nat-public-b)

3. 構築したEC2２台のインスタンスの状態が実行中となっていること。
4. 構築したRDSのステータスが利用可能となっていること。
5. 構築したALBの状態がアクティブとなっていること。
6. インスタンスのヘルスステータスがどちらもHealthyとなっていること。
### 実施結果
1. OK
2. OK
3. OK
4. OK
5. OK
6. OK
### 証跡
1. 
![](<evidence/T01/T01-01.png>)

2. 
![](<evidence/T01/T01-02.png>)

3. 
![](<evidence/T01/T01-03.png>)

4. 
![](<evidence/T01/T01-04.png>)

5. 
![](<evidence/T01/T01-05.png>)

6. 
![](<evidence/T01/T01-06.png>)