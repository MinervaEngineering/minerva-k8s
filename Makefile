SHELL := /bin/bash

.PHONY: install-helm
install: ## Install the Helm chart for superset
	helm repo add bitnami https://charts.bitnami.com/bitnami
	helm repo update

.PHONY: superset-values
superset-values: ## Get the values for the Helm chart
	helm show values bitnami/superset > superset-values.yaml

.PHONY: install-superset
install-superset: ## Install the Helm chart for superset
	helm install superset bitnami/superset --namespace superset -f superset-values.yaml --create-namespace

.PHONY: uninstall-superset
uninstall-superset: ## Uninstall the Helm chart for superset
	helm uninstall superset -n superset
	kubectl delete namespace superset

.PHONY: monitor-superset
monitor-superset: ## Monitor the status of the superset pod
	kubectl get pods -n superset

.PHONY: superset-creds
superset-creds: ## Get the credentials for the superset pod
	kubectl get secret --namespace superset superset -o jsonpath="{.data.superset-password}" | base64 --decode ; echo

.PHONY: install-spark
install-spark:
	helm install spark bitnami/spark --namespace spark -f spark-values.yaml --create-namespace

.PHONY: spark-values
spark-values: ## Get the values for the Helm chart
	helm show values bitnami/spark > spark-values.yaml

.PHONY: upgrade-spark
upgrade-spark:
	helm upgrade spark bitnami/spark --namespace spark -f spark-values.yaml

.PHONY: uninstall-spark
uninstall-spark:
	helm uninstall spark -n spark
	kubectl delete namespace spark

.PHONY: pull-jupyter
pull-jupyter:
	helm repo add jupyterhub https://jupyterhub.github.io/helm-chart/
	helm repo update

.PHONY: jupyter-values
jupyter-values:
	helm show values jupyterhub/jupyterhub > jupyter-values.yaml

.PHONY: install-jupyter
install-jupyter:
	helm install jupyter jupyterhub/jupyterhub --namespace jupyter -f jupyter-values.yaml --create-namespace

.PHONY: upgrade-jupyter
upgrade-jupyter:
	helm upgrade jupyter jupyterhub/jupyterhub --namespace jupyter -f jupyter-values.yaml

.PHONY: uninstall-jupyter
uninstall-jupyter:
	helm uninstall jupyter -n jupyter
	kubectl delete namespace jupyter

.PHONY: restart-julia-workers
restart-julia-workers:
	kubectl top pods -l app=ares-worker --no-headers | awk '$2=="1m" {print $1}' | xargs -r -n 1 kubectl delete pod
