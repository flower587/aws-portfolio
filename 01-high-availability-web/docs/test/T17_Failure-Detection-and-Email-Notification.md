### 試験ID
T17
### 試験項目
障害検知・メール通知試験
### 試験目的
Webサーバー1台でhttpdサービスが停止した際に、CloudWatchアラームが異常を検知し、SNSからメールが届くことを確認する。正常な冗長構成への復旧後のアラーム解除により、SNSからメールが届くことを確認する。

### 試験方法
1. AWSマネジメントコンソールで、ALBのターゲットグループ `ha-web-tg`、CloudWatchアラーム `ha-web-alb-unhealthy-target`、SNSトピック `ha-web-alerts` のメール購読の状態を確認する。
2. どちらかのEC2で以下のコマンドを実行する。対象のインスタンスIDと停止時刻を記録する。
```
sudo systemctl stop httpd  
sudo systemctl is-active httpd
```
3. ターゲットグループで対象EC2のヘルスステータスを確認する。CloudWatchのアラーム履歴で `ALARM` への遷移時刻を確認し、障害通知メールの受信時刻を記録する。
4. CloudWatchのアラーム履歴で `ALARM` から `OK` への遷移を確認する。アラーム解除時刻と、解除通知メールの受信時刻を記録する。
5. AWSマネジメントコンソールでターゲットグループとAuto Scalingグループのアクティビティ履歴を確認する。新しいEC2のインスタンスIDと、正常なターゲットが2台に戻った時刻を記録する。

### 想定結果
1. ターゲットが2台とも `Healthy` で、CloudWatchアラームが `OK`、SNSのメール購読が確認済みであること。
2. 対象EC2の `httpd` が `inactive` となること。
3. 対象EC2が `Unhealthy` となり、CloudWatchアラームが `ALARM` に遷移して、障害通知メールが届くこと。
4. CloudWatchアラームが `ALARM` から `OK` に遷移し、解除通知メールが届くこと。
5. Auto Scalingによって異常なEC2が置換され、新しいEC2を含むターゲット2台が `Healthy` となること。

### 実施結果
1. OK
2. OK（httpd停止時刻 16:58）
3. OK（受信時刻 17:01）
4. OK（アラーム解除時刻 17:02、受信時刻 17:02）
5. OK

### 証跡
1. 
![](<evidence/T17/T17-01.png>)
![](<evidence/T17/T17-02.png>)
![](<evidence/T17/T17-03.png>)

2. 
![](<evidence/T17/T17-04.png>)

3. 
![](<evidence/T17/T17-05.png>)
![](<evidence/T17/T17-06.png>)
![](<evidence/T17/T17-07.png>)

4. 
![](<evidence/T17/T17-08.png>)
![](<evidence/T17/T17-09.png>)

5. 
![](<evidence/T17/T17-10.png>)
![](<evidence/T17/T17-11.png>)

### 備考
EC2 1台の httpd を停止した結果、Auto ScalingによるEC2の置換は1回だったが、CloudWatchアラームは ALARM → OK → ALARM → OK と遷移し、障害通知と解除通知のメールが各2通届いた。
再発報の直接の原因は、CloudWatchが監視する異常ターゲット数（UnHealthyHostCount）が 1 → 0 → 1 と変動したことである。停止したEC2がALBのターゲットから外れて異常台数が一時的に0となり、その後、置換先のEC2が起動直後のヘルスチェックに失敗した可能性がある。
現行の方式では、異常台数が0になると、正常なターゲットが2台に戻る前でも解除通知が送られ得る。1回の障害対応中に通知が繰り返されると、運用者が別の障害と受け取る可能性がある。今後は、CloudWatchの監視対象に正常ターゲット数（HealthyHostCount）を使い、正常台数が2台を下回ったときに発報し、2台以上に戻ったときに解除する方式を検討する。