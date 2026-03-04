#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
K8S_DIR="$ROOT_DIR/k8s"

echo "This will delete SonarQube from k3s."
echo "PersistentVolumeClaims will be DELETED (data lost)."
echo ""
read -p "Are you sure? (y/N) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

echo "Removing SonarQube..."
kubectl delete -f "$K8S_DIR/ingress.yaml" --ignore-not-found
kubectl delete -f "$K8S_DIR/cert-manager.yaml" --ignore-not-found
kubectl delete -f "$K8S_DIR/sonarqube.yaml" --ignore-not-found
kubectl delete -f "$K8S_DIR/postgres.yaml" --ignore-not-found
kubectl delete -f "$K8S_DIR/secrets.yaml" --ignore-not-found
kubectl delete -f "$K8S_DIR/namespace.yaml" --ignore-not-found

echo ""
echo "SonarQube removed from k3s."
