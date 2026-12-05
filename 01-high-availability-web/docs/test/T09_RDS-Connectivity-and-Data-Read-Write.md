### 試験ID
T09
### 試験項目
RDS接続・データ操作試験
### 試験目的
EC2からRDSに接続し、データの書き込みおよび読み取りが正常に行えることを確認する。

### 試験方法
1. 操作端末で以下のコマンドを実行する。
```
terraform output rds_endpoint
```
2. どちらかのEC2で以下のコマンドを実行する。
```
curl -o /tmp/global-bundle.pem \
  https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem
```
3. 手順2のEC2で以下のコマンドを実行する。
```
mysql -h <RDSのエンドポイント> \
  -P 3306 \
  -u admin \
  -p \
  --ssl-ca=/tmp/global-bundle.pem \
  --ssl-verify-server-cert
```
4. RDSで以下のコマンドを実行する。
```
CREATE DATABASE portfolio_test;

USE portfolio_test;

CREATE TABLE test_data (  
    id INT PRIMARY KEY,  
    message VARCHAR(100)  
);
```
5. RDSで以下のコマンドを実行する。
```
INSERT INTO test_data VALUES (1, 'AWS RDS test');
```
6. RDSで以下のコマンドを実行する。
```
SELECT * FROM test_data;
```
### 想定結果
1. RDSのエンドポイントが確認できること。
2. RDSのCA証明書を取得できること。
3. RDSへ接続できること。
4. エラーなくコマンドを実行できること。
5. エラーなくコマンドを実行できること。
6. 登録したデータを取得できること。

### 実施結果
1. OK
2. OK
3. OK
4. OK
5. OK
6. OK

### 証跡
1. 
![](<evidence/T09/T09-01.png>)

2. 
![](<evidence/T09/T09-02.png>)

3. 
![](<evidence/T09/T09-03.png>)

4. 
![](<evidence/T09/T09-04.png>)

5. 
![](<evidence/T09/T09-05.png>)

6. 
![](<evidence/T09/T09-06.png>)
