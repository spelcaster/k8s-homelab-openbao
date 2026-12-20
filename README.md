# homelab-openbao

[OpenBao](https://openbao.org/) server for the homelab, running in Docker Compose with TLS and a Raft storage backend. Reachable from the `k3d` cluster via `host.k3d.internal`.

## Setup

1. Copy the example environment file and set the cluster address:

   ```sh
   cp .env.example .env
   ```

   `OPENBAO_BIND_IP` must be set to the address your `k3d` cluster can reach the host on, so pods can resolve `host.k3d.internal` to it. This is the Docker network gateway IP of the `k3d` cluster's network, e.g.:

   ```sh
   docker network inspect k3d-<cluster-name> --format '{{(index .IPAM.Config 0).Gateway}}'
   ```

2. Generate the self-signed CA and TLS certificate:

   ```sh
   ./scripts/generate-tls.sh
   ```

   This creates a CA and a server certificate (valid for `localhost`, `openbao`, `host.k3d.internal`, `127.0.0.1`) under `~/.local/share/homelab-openbao/{ca,tls}`.

3. Fix the certificate/key ownership to match the container's `openbao` user (uid `100`, gid `1000`), since the container runs with `SKIP_CHOWN=true`:

   ```sh
   sudo chown -R 100:1000 ~/.local/share/homelab-openbao/tls
   ```

4. Start the service:

   ```sh
   docker compose up -d
   ```

## 1) Initialize OpenBao

```sh
docker compose exec openbao \
  bao operator init \
  -key-shares=3 \
  -key-threshold=2
```

**Important: sensitive credentials.** Store the unseal keys and root token in a password manager or secure offline storage. Do not commit them, put them in Docker environment variables, or create Kubernetes Secrets containing them.

## 2) Unseal OpenBao

```sh
docker compose exec openbao bao operator unseal
```

Check OpenBao status:

```sh
docker compose exec openbao bao status
```

## 3) Authenticate as root

```sh
docker compose exec openbao bao login
```

## 4) Enable KV v2

```sh
docker compose exec openbao \
  bao secrets enable -path=secret kv-v2
```

## 5) Verifications

```sh
docker compose exec openbao bao secrets list

docker compose exec openbao bao audit list

docker compose exec openbao \
  bao operator raft list-peers
```

## 6) Test disposable key

```sh
docker compose exec openbao \
  bao kv put -mount=secret homelab/local/test \
  username=homelab \
  password=example-test-password
```

Retrieve it:

```sh
docker compose exec openbao \
  bao kv get -mount=secret homelab/local/test
```
