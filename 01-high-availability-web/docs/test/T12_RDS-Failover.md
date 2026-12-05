### 試験ID
T12
### 試験項目
RDSフェイルオーバー試験
### 試験目的
RDSのフェイルオーバー後も、同一エンドポイントで再接続でき、データが保持されていることを確認する。

### 試験方法
1. 操作端末で以下のコマンドを実行する。
```
aws rds describe-db-instances \
  --db-instance-identifier ha-web-db \
  --query 'DBInstances[0].{AZ:AvailabilityZone,StandbyAZ:SecondaryAvailabilityZone,Status:DBInstanceStatus,Endpoint:Endpoint.Address}' \
  --profile portfolio \
  --region ap-southeast-2 \
  --output table
```
2. AWSマネジメントコンソールで対象のRDSを選択し、フェイルオーバーを伴う再起動を実施する。
3. フェイルオーバー後、操作端末で以下のコマンドを実行する。
```
aws rds describe-db-instances \
  --db-instance-identifier ha-web-db \
  --query 'DBInstances[0].{AZ:AvailabilityZone,StandbyAZ:SecondaryAvailabilityZone,Status:DBInstanceStatus,Endpoint:Endpoint.Address}' \
  --profile portfolio \
  --region ap-southeast-2 \
  --output table
```
4. EC2で以下のコマンドを実行する。
```
mysql -h <RDSのエンドポイント> \
  -P 3306 \
  -u admin \
  -p \
  --ssl-ca=/tmp/global-bundle.pem \
  --ssl-verify-server-cert
```

5. RDSで以下のコマンドを実行する。
```
SELECT * FROM portfolio_test.test_data;
```
### 想定結果
1. RDSの稼働AZが確認できること。
2. エラーなく実行できること。
3. RDSの稼働AZが切り替わること。
4. RDSへ接続できること。
5. フェイルオーバー前と同じデータが取得できること。
### 試験結果
1. OK
2. OK
3. OK
4. OK
5. OK
### 証跡
1. 
![](<evidence/T12/T12-01.png>)

2. 
![](<evidence/T12/T12-02.png>)

3. 
![](<evidence/T12/T12-03.png>)

4. 
![](<evidence/T12/T12-04.png>)

5. 
![](<evidence/T12/T12-05.png>)