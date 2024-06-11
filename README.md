# Minerva App

## Minikube Installation

A Kubernetes and Helm deployment

## Stand Up Kubernetes Cluster

To start the kubeadm and remove the taint so you can get the cni network up.
On the master node, run:

```bash
sudo kubeadm init --pod-network-cidr=10.24.0.0/16
```

- Copy the output to copy over the ~/.kube/config files
	- Without the config files, kubectl will not know the hash required to run
- Copy the kubeadm join command that follows

```bash
kubectl taint nodes --all node-role.kubernetes.io/control-plane-
kubectl apply -f https://github.com/weaveworks/weave/releases/download/v2.8.1/weave-daemonset-k8s.yaml
```

Go to each child node and run the `kubeadm join ....` command

## Troubleshooting

If you see `NotReady` when you run `kubectl get nodes` in any of the nodes.
```bash
ssh <user>@<node-ip>
sudo systemctl restart containerd
```

Be sure that you have added the `/etc/containerd/config.toml` file. If that file does not exist, you will
have perpetual failures in the deployment of pods because you will not be able to run containers in the
container runtime.

```bash
sudo mkdir -p /etc/containerd/
containerd config default | sudo tee /etc/containerd/config.toml
sudo sed -i 's/SystemdCgroup \= false/SystemdCgroup \= true/g' /etc/containerd/config.toml
```

## Run base applications
```bash
cd templates
kubectl apply -f istio-init.yaml
kubectl apply -f istio-minikube.yaml
kubectl apply -f label-default-namespace.yaml
```
should get a warning here, ignore it

```bash
kubectl apply -f core-istio.yaml  # doesn't do much at the moment
kubectl apply -f core.yaml
```

## Run Airflow Application

from the root of minerva-app

```bash
helm install minerva-airflow ./minerva-airflow/
```
