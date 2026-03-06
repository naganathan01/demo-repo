# 1. Clean up
kubectl delete namespace scn-demo --ignore-not-found
Start-Sleep 10

# 2. Create namespace
kubectl create namespace scn-demo
kubectl config set-context --current --namespace=scn-demo

# 3. Deploy Redis
kubectl apply -f redis.yaml
kubectl apply -f redis-service.yaml
kubectl wait --for=condition=Ready pod -l app=redis -n scn-demo --timeout=60s

# 4. Create ConfigMaps
kubectl create configmap scn-app-scripts --from-file=app.py -n scn-demo --dry-run=client -o yaml | kubectl apply -f -
kubectl create configmap scn-monitor-scripts --from-file=scn_monitor.py -n scn-demo --dry-run=client -o yaml | kubectl apply -f -

# 5. Deploy RBAC
kubectl apply -f rbac.yaml

# 6. Deploy app (will crash)
kubectl apply -f app.yaml
Start-Sleep 20
kubectl logs deployment/scn-app --tail=20

# 7. Deploy monitor (will fix)
kubectl apply -f monitor.yaml
Start-Sleep 40
kubectl logs deployment/scn-monitor --tail=30
kubectl logs deployment/scn-app --tail=20

# 8. Check Redis
# kubectl exec deploy/redis -- redis-cli HGET metadata:debezium:offsets connector1
kubectl exec pod/redis -- redis-cli HGET metadata:debezium:offsets connector1

