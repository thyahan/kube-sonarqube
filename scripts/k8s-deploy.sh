#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
K8S_DIR="$ROOT_DIR/k8s"

echo "Deploying SonarQube to k3s..."
echo ""

# Check kubectl is available
if ! command -v kubectl &>/dev/null; then
    echo "Error: kubectl not found. Install k3s first."
    exit 1
fi

# Install cert-manager if not present
if ! kubectl get namespace cert-manager &>/dev/null; then
    echo "Installing cert-manager..."
    kubectl apply -f https://github.com/cert-manager/cert-manager/releases/latest/download/cert-manager.yaml
    echo "Waiting for cert-manager to be ready..."
    kubectl wait --for=condition=Available deployment/cert-manager -n cert-manager --timeout=120s
    kubectl wait --for=condition=Available deployment/cert-manager-cainjector -n cert-manager --timeout=120s
    kubectl wait --for=condition=Available deployment/cert-manager-webhook -n cert-manager --timeout=120s
    echo "Waiting for webhook to be fully ready..."
    sleep 10
    echo ""
fi

# Apply manifests in order
echo "Creating namespace..."
kubectl apply -f "$K8S_DIR/namespace.yaml"

echo "Creating secrets..."
kubectl apply -f "$K8S_DIR/secrets.yaml"

echo "Deploying PostgreSQL..."
kubectl apply -f "$K8S_DIR/postgres.yaml"

echo "Waiting for PostgreSQL to be ready..."
kubectl wait --for=condition=Ready pod -l app=postgres -n sonarqube --timeout=120s

echo "Deploying SonarQube..."
kubectl apply -f "$K8S_DIR/sonarqube.yaml"

echo "Setting up TLS certificates..."
kubectl apply -f "$K8S_DIR/cert-manager.yaml"

echo "Setting up ingress..."
kubectl apply -f "$K8S_DIR/ingress.yaml"

echo ""
echo "Deployment started! SonarQube takes 2-3 minutes to initialize."
echo ""
echo "Monitor progress:"
echo "  kubectl get pods -n sonarqube -w"
echo ""
echo "Once ready, access at:"
echo "  https://sonarqube.home"
echo ""
echo "Make sure your AdGuard DNS maps sonarqube.home -> your server IP"
echo ""
echo "Default credentials: admin / admin"
echo ""
echo "To access from other machines, export the CA certificate:"
echo "  $SCRIPT_DIR/export-ca-cert.sh"
