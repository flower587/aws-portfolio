### 試験ID
T16
### 試験項目
Terraform環境削除試験
### 試験目的
Terraformを使用して、管理対象のAWSリソースを正常に削除できることを確認する。

### 試験方法
1. 操作端末で以下のコマンドを実行する。
```
terraform plan -destroy  
terraform destroy
```
2. 操作端末で以下のコマンドを実行する。
```
terraform state list
```
### 想定結果
1. 以下の表示がされること。
```
Destroy complete! 
```
2. リソースがリストに何も表示されないこと。
### 実施結果
1. OK
2. OK
### 証跡
1. 
![](<evidence/T16/T16-01.png>)
![](<evidence/T16/T16-02.png>)

2. 
![](<evidence/T16/T16-03.png>)