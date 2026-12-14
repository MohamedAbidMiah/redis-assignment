#!/bin/bash

set -e

cd "$(dirname "$0")/.."

echo "Deploying Kubernetes resources..."

kubectl apply -f k8s/redis-configmap.yaml
kubectl apply -f k8s/redis-secret.yaml
kubectl apply -f k8s/redis-pvc.yaml
kubectl apply -f k8s/redis-deployment.yaml
kubectl apply -f k8s/redis-service.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/ingress.yaml

echo "Waiting for deployments..."

kubectl rollout status deployment/redis
kubectl rollout status deployment/python-api

echo "Deployment complete!"

kubectl get pods
kubectl get services
kubectl get ingress
