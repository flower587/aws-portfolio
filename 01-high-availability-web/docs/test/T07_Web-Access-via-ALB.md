### 試験ID
T07
### 試験項目
ALB経由のWebアクセス試験

### 試験目的
インターネットからALBを経由して、プライベートサブネット上のWebサーバーにアクセスできることを確認する。

### 試験方法
1. 操作端末で以下のコマンドを実行する。
```
terraform output -raw alb_dns_name
```
2. 操作端末のブラウザで以下にアクセスする。
```
http://<ALBのDNS名>
```
3. 操作端末で以下のコマンドを実行する。
```
curl -i "http://$(terraform output -raw alb_dns_name)"
```
### 想定結果
1. ALBのDNS名が確認できること。
2. webページが表示されること。
3. HTTPステータスコード200が返されること。
### 実施結果
1. OK
2. OK
3. OK
### 証跡
1. 
![](<evidence/T07/T07-01.png>)

2. 
![](<evidence/T07/T07-02.png>)

3. 
![](<evidence/T07/T07-03.png>)