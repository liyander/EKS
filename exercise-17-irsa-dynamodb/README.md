Exercise 17

Deploy

```powershell
cd exercise-17-irsa-dynamodb/live/prod
terragrunt init
terragrunt apply
```

Validate

```powershell
kubectl logs job/dynamodb-irsa-check -n prod
aws dynamodb get-item --region ap-south-1 --table-name exercise-17-prod-items --key '{"id":{"S":"item-1"}}'
```
