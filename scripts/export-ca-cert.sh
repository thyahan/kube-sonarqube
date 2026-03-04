#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CERT_FILE="$SCRIPT_DIR/sonarqube-ca.crt"

echo "Extracting CA certificate from k8s secret..."

kubectl get secret sonarqube-ca-secret -n sonarqube -o jsonpath='{.data.tls\.crt}' | base64 -d > "$CERT_FILE"

echo "CA certificate saved to: $CERT_FILE"
echo ""
echo "To trust this certificate on macOS:"
echo "  1. Copy the cert to your MacBook Air:"
echo "     scp $(hostname):$CERT_FILE ~/sonarqube-ca.crt"
echo ""
echo "  2. Add it to the macOS trust store:"
echo "     sudo security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain ~/sonarqube-ca.crt"
echo ""
echo "  3. Restart your browser, then visit https://sonarqube.home"
