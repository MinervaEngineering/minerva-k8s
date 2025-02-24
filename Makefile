SHELL := /bin/bash

.PHONY: install-helm
install: ## Install the Helm chart for superset
	helm repo add bitnami https://charts.bitnami.com/bitnami
	helm repo update

.PHONY: helm-values
helm-values: ## Get the values for the Helm chart
	helm show values bitnami/superset > superset-values.yaml

.PHONY: install-superset
install-superset: ## Install the Helm chart for superset
	kubectl create namespace superset
	helm install superset bitnami/superset --namespace superset -f superset-values.yaml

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
