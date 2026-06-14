## Description

Dockerized setup for running a Grin node on mainnet, testnet or both. Caddy handles TLS and reverse proxy, so the API is reachable over HTTPS with no extra setup.

---

## Overview

```
            Host machine
            ┌──────────────────────────────────────────────────────────────────┐
            │          Docker compose                                          │
            │          ┌─────────────────────────────────────────────────────┐ │
            │          │  ┌──────────────────────┐                           │ │
            │ :80    ─►│──│        Caddy         │─── :3413  ─► grin_mainnet │ │
            │ :443   ─►│──│     (TLS + proxy)    │─── :13413 ─► grin_testnet │ │
Request ──► │          │  └──────────────────────┘                           │ │
            │ :3414  ─►│───────────────────────────── :3414  ─► grin_mainnet │ │
            │ :13414 ─►│───────────────────────────── :13414 ─► grin_testnet │ │
            │          └─────────────────────────────────────────────────────┘ │
            └──────────────────────────────────────────────────────────────────┘
```

---

## Configure

`grin-mainnet.toml` and `grin-testnet.toml` are bind-mounted. Edit on the host and restart to apply the changes, no rebuild needed.

The files are pre-configured as follows:

| Setting          | Mainnet                      | Testnet                    |
|------------------|------------------------------|----------------------------|
| API address      | `0.0.0.0:3413`               | `0.0.0.0:13413`            |
| Foreign API auth | `Disabled`                   | `Disabled`                 |
| Owner API auth   | `~/.grin/main/.api_secret`   | `~/.grin/test/.api_secret` |

To use Grin's auto-generated config instead, comment out the bind-mount in `docker-compose.yaml`.

```yaml
# - ./grin-mainnet.toml:/root/.grin/main/grin-server.toml:ro
```

### Caddy

Set your domain in `conf/Caddyfile`. Caddy handles TLS automatically via Let's Encrypt:

```
mainnet.example.com {
  reverse_proxy grin_mainnet:3413
}

testnet.example.com {
  reverse_proxy grin_testnet:13413
}
```

---

## Build and start

Grin is compiled from source on the first build, which can take a while depending on your machine.

```bash
# Build and start everything
docker compose up -d --build

# Start mainnet only, skip testnet (also starts Caddy)
docker compose up -d --build grin_mainnet caddy

# Start testnet only, skip mainnet (also starts Caddy)
docker compose up -d --build grin_testnet caddy
```

---

## Update and restart

```bash
# Full rebuild + redeploy (volumes preserved)
docker compose build --no-cache && docker compose up -d

# Single node only
docker compose build --no-cache grin_mainnet && docker compose up -d grin_mainnet

# Config change only, no rebuild
vim grin-mainnet.toml && docker compose restart grin_mainnet
```

---

## Shutdown

```bash
# Stop a single service without removing anything
docker compose stop grin_mainnet

# Stop all services, blockchain data is preserved
docker compose down

# Stop all services and wipe all data, the node will resync from scratch on next start
docker compose down -v
```

---

## Cheat sheet

```bash
# Follow live logs from the mainnet node
docker compose logs -f grin_mainnet

# Open a shell inside the running container
docker compose exec grin_mainnet bash

# Print the owner API secret (needed to authenticate owner API calls)
docker compose exec grin_mainnet cat /root/.grin/main/.api_secret
```
