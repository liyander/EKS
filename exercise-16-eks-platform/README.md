Exercise 16

Deploy

```powershell
cd exercise-16-eks-platform/live/prod
terragrunt init
terragrunt apply
aws eks update-kubeconfig --region ap-south-1 --name exercise-16-prod-eks
```

Validate

```powershell
kubectl get nodes
kubectl top nodes
kubectl get ns
```
