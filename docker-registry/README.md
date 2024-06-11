# Docker Registry Setup for Helm

1. Run Persistent Volume files

```bash
kubectl create namespace docker-registry
kubectl apply -f ./docker-registry/registry-pv.yaml
kubectl apply -f ./docker-registry/registry-pvc.yaml
```

2. Verify the persistent volume claim was successfully created

```bash
kubectl get pvc docker-registry-pv-claim -n docker-registry
```

3. The password is stored in ./docker-registry/registry-creds/htpasswd
This is already set up in the registry-chart.yaml file, but if you want to
run a new password, you will have to run the `gen-user-password.sh` file
from a different shell. The `minerva` cluster does not have docker
installed on any of the nodes.

```bash
cd docker-registry
sh gen-user-password.sh
```

4. Install Docker Registry Using Helm

```bash
helm repo add twuni https://helm.twun.io
helm repo update
```

5. Confirm helm has the repository

```bash
helm search repo docker-registry
```

6. Run the helm chart

```bash
helm install -f ./registry-chart.yaml docker-registry --namespace docker-registry twuni/docker-registry
```

7. To change the replica count, the htpasswd, or the storage, you can do so by adjusting the `registry-chart.yaml` by reapplying it by executing:

```bash
helm upgrade -f ./registry-chart.yaml docker-registry --namespace docker-registry twuni/docker-registry
```

8. How to Uninstall?

```bash
helm uninstall docker-registry --namespace docker-registry
kubectl delete namespace docker-registry
```

9. Add ingress

```bash
cd ./docker-registry
kubectl apply -f ingress-route.yaml
```

Verify

```bash
kubectl describe ingressroute docker-registry -n docker-registry
```
