### 試験ID
T11
### 試験項目
EC2自動復旧試験
### 試験目的
異常なEC2インスタンスがAuto Scalingによって自動的に置換され、正常な冗長構成に復旧することを確認する。
### 試験方法
1. どちらかのEC2で以下のコマンドを実行する。
```
sudo systemctl stop httpd  
sudo systemctl is-active httpd
```
2. AWSマネジメントコンソールでターゲットグループを確認する。
3. AWSマネジメントコンソールでAuto Scalingグループのアクティビティ履歴を確認する。
### 想定結果
1. 対象のhttpdサービスが停止すること。
2. ヘルスステータスがHealthyになっているEC2インスタンスが2台になっていること。
3. Auto Scalingによって異常なEC2が終了され、新しいEC2が起動しHealthyとなること。
### 実施結果
1. OK
2. OK
3. OK
### 証跡
1. 
![](<evidence/T11/T11-01.png>)

2. 
![](<evidence/T11/T11-02.png>)

3. 
![](<evidence/T11/T11-03.png>)