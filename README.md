# SonarQube Server

Standalone SonarQube server for code quality analysis. Runs SonarQube Community Edition + PostgreSQL. Supports both Docker Compose (local dev) and k3s (homeserver deployment).

## Deployment Options

- [Docker Compose](#docker-compose) — local development
- [k3s (Kubernetes)](#k3s-deployment) — homeserver

---

## Docker Compose

### Requirements

- Docker Desktop with 6GB+ RAM allocated
- Port 9000 available

### Setup

```bash
cp .env.example .env
bash scripts/start.sh
```

Wait 2-3 minutes, then open http://localhost:9000 (default: `admin` / `admin`).

### Commands

```bash
bash scripts/start.sh     # Start server
bash scripts/status.sh    # Check status
bash scripts/stop.sh      # Stop (data preserved)
docker compose down -v     # Remove all data
```

---

## k3s Deployment

Deploys SonarQube + PostgreSQL to k3s with:
- **Persistent storage** via `local-path` (data survives restarts)
- **Traefik ingress** for domain-based routing (`sonarqube.home`)
- **Self-signed TLS** via cert-manager (HTTPS)

### Requirements

- k3s installed on your homeserver
- `kubectl` configured to access the cluster
- At least 4GB RAM available for SonarQube

### Deploy

```bash
bash scripts/k8s-deploy.sh
```

This will:
1. Install cert-manager (if not present)
2. Create the `sonarqube` namespace
3. Deploy PostgreSQL + SonarQube
4. Set up self-signed TLS certificate for `sonarqube.home`
5. Configure Traefik ingress with HTTP->HTTPS redirect

### DNS Setup (AdGuard Home)

Add a DNS rewrite in AdGuard Home:

| Domain | Answer |
|---|---|
| `sonarqube.home` | `192.168.1.xxx` (your server IP) |

### First-Time Configuration

1. Open https://sonarqube.home (accept the self-signed cert warning)
2. Login with `admin` / `admin`
3. Change the password when prompted
4. Generate a token: **My Account > Security > Generate Token**

### Monitor

```bash
kubectl get pods -n sonarqube -w          # Watch pod status
kubectl logs -f deploy/sonarqube -n sonarqube  # SonarQube logs
kubectl logs -f statefulset/postgres -n sonarqube  # PostgreSQL logs
```

### Change Domain

Edit `k8s/cert-manager.yaml` and `k8s/ingress.yaml` — replace `sonarqube.home` with your domain, then re-apply:

```bash
kubectl apply -f k8s/cert-manager.yaml -f k8s/ingress.yaml
```

### Destroy

```bash
bash scripts/k8s-destroy.sh
```

---

## Scanning a Project

From any project directory with a `sonar-project.properties`:

```bash
export SONAR_HOST_URL=https://sonarqube.home   # or http://localhost:9000
export SONAR_TOKEN=<your-token>

docker run --rm \
  -e SONAR_HOST_URL="$SONAR_HOST_URL" \
  -e SONAR_TOKEN="$SONAR_TOKEN" \
  -v "$(pwd):/usr/src" \
  -w /usr/src \
  sonarsource/sonar-scanner-cli:latest
```

Each project needs a `sonar-project.properties` at its root:

```properties
sonar.projectKey=my-project
sonar.projectName=My Project
sonar.sources=src
```

## Troubleshooting

### k3s: SonarQube pod stuck in CrashLoopBackOff

Usually a `vm.max_map_count` issue. The init container handles this, but if running on a restricted node:

```bash
# On the server node
sudo sysctl -w vm.max_map_count=524288
echo "vm.max_map_count=524288" | sudo tee -a /etc/sysctl.conf
```

### k3s: Certificate not working

Check cert-manager issued the certificate:

```bash
kubectl get certificate -n sonarqube
kubectl describe certificate sonarqube-tls -n sonarqube
```

### Memory issues

SonarQube needs at least 2GB RAM. Check resource usage:

```bash
kubectl top pods -n sonarqube
```
