# メールアドレスは TF_VAR_alert_email 環境変数で渡す。
variable "alert_email" {
  description = "障害通知を受信するメールアドレス"
  type        = string
  sensitive   = true
}

# CloudWatchからの通知を受け取るSNSトピック。
resource "aws_sns_topic" "alerts" {
  name = "${var.project_name}-alerts"
}

# SNSトピックにメールアドレスを登録する。
# apply後、受信した確認メールで購読を承認する。
resource "aws_sns_topic_subscription" "alert_email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_cloudwatch_metric_alarm" "alb_unhealthy_target" {
  alarm_name        = "${var.project_name}-alb-unhealthy-target"
  alarm_description = "ALBの異常ターゲット数が1以上になった場合に通知する"

  # 監視するメトリクス。
  # UnHealthyHostCountは、ALBが異常と判定したターゲットの数。
  namespace   = "AWS/ApplicationELB"
  metric_name = "UnHealthyHostCount"

  # 対象を既存のALBとターゲットグループに限定する。
  # ディメンションにはARNの末尾部分（arn_suffix）を指定する。
  dimensions = {
    LoadBalancer = aws_lb.main.arn_suffix
    TargetGroup  = aws_lb_target_group.main.arn_suffix
  }

  # 60秒ごとに区切り、その期間内の最大値を使う。
  statistic = "Maximum"
  period    = 60

  # 直近1期間のうち1期間が条件を満たせばALARMにする。
  # 自動置換で異常が短時間で解消する場合も拾いやすくする。
  evaluation_periods  = 1
  datapoints_to_alarm = 1

  # 異常ターゲット数の最大値が1以上なら、しきい値超過とする。
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"

  # メトリクスの欠損を正常とみなさない。
  # 評価に必要なデータがなく、評価範囲がすべて欠損なら
  # INSUFFICIENT_DATA（データ不足）になる。
  treat_missing_data = "missing"

  # ALARMに遷移したとき、SNS経由で異常通知を送る。
  alarm_actions = [aws_sns_topic.alerts.arn]

  # OKに遷移したとき、SNS経由で状態変更を通知する。
  # 正常なターゲットが2台に戻ったかは、ALB側で別途確認する。
  ok_actions = [aws_sns_topic.alerts.arn]
}