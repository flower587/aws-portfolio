### 試験ID
T06

### 試験項目
NAT Gateway経由の外部通信試験

### 試験目的
各AZのPrivate Subnetに配置されたEC2が、同一AZのNAT Gatewayを経由してインターネットへ接続できることを確認する。

### 試験方法
1. AWSマネジメントコンソールで各NAT GatewayのプライマリパブリックIPv4アドレスを確認する。

2. AZ-AのEC2で以下のコマンドを実行する。
```
curl -I https://aws.amazon.com
```
3. AZ-AのEC2で以下のコマンドを実行する。
```
curl https://checkip.amazonaws.com
```
4. AZ-BのEC2で以下のコマンドを実行する。
```
curl -I https://aws.amazon.com
```
5. AZ-BのEC2で以下のコマンドを実行する。
```
curl https://checkip.amazonaws.com
```

### 想定結果
1. 各NAT GatewayのプライマリパブリックIPv4アドレスを確認できること。
2. AZ-AのEC2から外部へのHTTP通信が可能であること。
3. AZ-AのEC2の外部通信時の送信元IPアドレスが確認できること。AZ-AのEC2の外部通信時の送信元IPアドレスがNAT Gateway AのプライマリパブリックIPv4アドレスと一致すること。
4. AZ-BのEC2から外部へのHTTP通信が可能であること。
5. AZ-BのEC2の外部通信時の送信元IPアドレスが確認できること。AZ-BのEC2の外部通信時の送信元IPアドレスがNAT Gateway BのプライマリパブリックIPv4アドレスと一致すること。

### 実施結果
1. OK
2. OK
3. OK
4. OK
5. OK

### 証跡
1.
![](<evidence/T06/T06-01.png>)
![](<evidence/T06/T06-02.png>)

2.
![](<evidence/T06/T06-03.png>)

3.
![](<evidence/T06/T06-04.png>)

4.
![](<evidence/T06/T06-05.png>)

5.
![](<evidence/T06/T06-06.png>)