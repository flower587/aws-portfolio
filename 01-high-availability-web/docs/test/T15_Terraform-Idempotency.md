### 試験ID
T15
### 試験項目
Terraform構成差分確認試験
### 試験目的
Terraformの構成定義と実際のAWS環境に差分がなく、再実行時に不要なリソース変更が発生しないことを確認する。

### 試験方法
1. 操作端末で以下のコマンドを実行する。
```
terraform plan
```
### 想定結果
1. 以下の表示がされること。
```
No changes. Your infrastructure matches the configuration.
```
### 実施結果
1. OK

### 証跡
1. 
![](<evidence/T15/T15-01.png>)