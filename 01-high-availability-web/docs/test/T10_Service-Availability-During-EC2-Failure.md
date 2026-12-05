### 試験ID
T10
### 試験項目
EC2障害時のサービス継続試験
### 試験目的
片系のWebサーバーで障害が発生した際に、正常なWebサーバーによってサービスが継続されることを確認する。
### 試験方法
1. どちらかのEC2で以下のコマンドを実行する。
```
sudo systemctl stop httpd  
sudo systemctl is-active httpd
```
2. AWSマネジメントコンソールでALBのターゲットグループのヘルスステータスを確認する。
3. 操作端末で以下のコマンドを実行する。
```
curl -i "http://$(terraform output -raw alb_dns_name)"
```
### 想定結果
1. 対象EC2のhttpdサービスがinactiveとなること。
2. 対象EC2がUnhealthyとなること。
3. HTTP200が返されること。
### 実施結果
1. OK
2. OK
2. OK
### 証跡
1. 
![](<evidence/T10/T10-01.png>)

2. 
![](<evidence/T10/T10-02.png>)

3. 
![](<evidence/T10/T10-03.png>)