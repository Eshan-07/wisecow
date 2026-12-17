
# Wisecow - Kubernetes Deployment

This project focuses on containerizing the Wisecow application, deploying it on Kubernetes, enabling HTTPS and automating the build and deployment testing process using GitHub Actions.

Original repository: https://github.com/nyrahul/wisecow

## Tech Stack

- Docker
- Kubernetes (kind)
- Helm
- Traefik
- Kubernetes Gateway API
- OpenSSL
- GitHub Actions
- GitHub Container Registry (GHCR)

## Prerequisites

- Git
- Docker
- kind
- kubectl
- Helm
- OpenSSL

## Docker Setup

Clone the repository:

```bash
git clone https://github.com/Eshan-07/wisecow.git
cd wisecow
```

Build and run the Docker container:

```bash
docker build -t wisecow:v1 .
docker run -d --name wisecow-container -p 4499:4499 wisecow:v1
```

The application can be accessed at http://localhost:4499.

Remove the container after testing:

```bash
docker rm -f wisecow-container
```

## Kubernetes Deployment

Create a local Kubernetes cluster using kind:

```bash
kind create cluster --name wisecow --config kind-config.yaml --wait 5m
kubectl get nodes
```

Deploy the application and service:

```bash
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml
kubectl rollout status deployment/wisecow-deployment
```

Verify the deployment:

```bash
kubectl get pods
kubectl get deployments
kubectl get svc
```

The deployment uses the Docker image from GHCR and runs two replicas with readiness and liveness probes.

## Gateway API and Traefik Setup

Install the Gateway API CRDs:

```bash
kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml
```

Install Traefik using Helm:

```bash
helm repo add traefik https://traefik.github.io/charts
helm repo update

helm install traefik traefik/traefik \
  --version 43.3.0 \
  --namespace traefik \
  --create-namespace \
  -f traefik-values.yaml \
  --wait
```

## TLS Configuration

Generate a self-signed certificate using OpenSSL:

```bash
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout tls.key \
  -out tls.crt \
  -subj "/CN=localhost" \
  -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"
```

Create the Kubernetes TLS secret:

```bash
kubectl create secret tls wisecow-tls \
  --cert=tls.crt \
  --key=tls.key
```

Apply the Gateway and routing configurations:

```bash
kubectl apply -f gatewayclass.yaml
kubectl apply -f gateway.yaml
kubectl apply -f httproute.yaml
kubectl apply -f http-redirect.yaml
```

Verify the resources:

```bash
kubectl get gatewayclass
kubectl get gateway
kubectl get httproute
```

The certificate and private key are excluded from the repository using `.gitignore`.

## Application Access

- HTTP: http://localhost:8080
- HTTPS: https://localhost:8443

HTTP requests are redirected to HTTPS.

Test the application:

```bash
curl -I http://localhost:8080
curl -k https://localhost:8443
curl -k -L http://localhost:8080
```

A self-signed certificate is used for local testing, so the browser may display a certificate warning.

## GitHub Actions

The workflow is defined in `.github/workflows/docker-build-push.yml` and runs automatically whenever changes are pushed to the main branch.

The workflow consists of two jobs:

### Build and Push

- Build the Docker image.
- Tag the image with `latest` and the commit SHA.
- Push the image to GitHub Container Registry.

### Deploy and Test

- Create a temporary kind cluster.
- Deploy the commit-specific image to Kubernetes.
- Verify the deployment rollout.
- Test the application using curl.

The automated deployment and testing job runs on a temporary Kubernetes cluster in GitHub Actions. The HTTPS configuration is tested separately on the local kind cluster.

## Container Registry

The Docker image is publicly available on GHCR.

```bash
docker pull ghcr.io/eshan-07/wisecow:latest
```

## Cleanup

To delete the local Kubernetes cluster:

```bash
kind delete cluster --name wisecow
```
