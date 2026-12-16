# Shield BTC Miner Container

ARM64 Docker packaging for the experimental Stratum V2 CPU miner observed in the Firetraps Alpine VM on an NVIDIA SHIELD TV.

The inspected container used image `btcminer-sv2:0.1.1-7`, ran as an ARM64 Debian container, attached to a pre-created external Docker network, and persisted UI settings in a named volume. This repository reproduces the deployment shape without copying the live volume, pool endpoint, worker identity, container IP, Docker logs, or other runtime data.

## Related deployments

- [BTC Miner Raspberry Pi Container](https://github.com/svensons001/BTCMiner-Raspberry-Container) — ARM64 Docker deployment for Raspberry Pi.
- [BTC Miner x86_64 Container](https://github.com/svensons001/BTCMiner-x86_64-Container) — single-service Docker deployment for amd64.
- [Proxmox BTC Miner LXC Helper](https://github.com/svensons001/proxmox-btcminer-helper) — native Ubuntu LXC alternative; it does not install Docker.

## Included

- ARM64 Debian package `btcminer-sv2_0.1.1-7_arm64.deb` — associated project: [VirtusVerbis/BTC_Anrdoid_Miner](https://github.com/VirtusVerbis/BTC_Anrdoid_Miner)
- Dockerfile and entrypoint
- LAN-restricted dashboard/telemetry bridge
- Compose file using a pre-created external network and a new named settings volume
- MIT license

The package was recovered from the matching `btcminer-sv2:0.1.1-7` image layer. Its non-executable documentation examples and maintainer contact were sanitized before bundling; the miner binaries are unchanged. SHA-256:

```text
20cf84340ac78c9a369797f0fbcf30d856e0a3c1c459acd1aafc6250af8ac07a
```

## Requirements

- Docker Engine and Docker Compose on Linux ARM64
- An existing Docker network with IPAM that provides the layer-2 mining path
- A reserved, unused container IP on that network
- A reachable Stratum V2/JDC endpoint
- A unique worker identity

This repository does not create the Shield's VLAN/VXLAN network. Configure the external network for your own host and reserve its container address before deployment.

## Configure and run

1. Copy `.env.example` to `.env`.
2. Fill in the existing network name, a reserved container IP, your endpoint, a unique worker name, and the exact trusted dashboard CIDRs.
3. Review the settings. Mining autostart defaults to false.
4. Build and start only after verifying the network and endpoint:

```sh
docker compose config
docker compose up -d --build
docker compose ps
```

The dashboard listens on container port 8088. The Compose file does not publish that port on the Docker host; access it only through the trusted external network. The bridge has no password authentication, so do not add broad or public client ranges. Telemetry-only CIDRs can be configured separately.

## CPU limit observed on the SHIELD TV

The currently running `shield-firetraps-btcminer` container reports Docker `NanoCpus=2000000000`. This is a hard ceiling of `2.0` CPUs: up to **200% of one logical CPU core**, or the equivalent of two logical cores. It is a maximum, not reserved CPU time.

This repository's Compose example does not currently apply that limit automatically. To reproduce it for this service, add `cpus: 2.0` under `services.miner` before deployment.

## Persistent data and privacy

The named `miner-data` volume stores endpoint, worker, and autostart settings. Keep it local and do not commit or copy it into a repository. The active Shield volume was deliberately not included. No secrets, live environment values, private addresses, logs, container image archive, or mining history are included.

The example dashboard endpoint uses the documentation-only address `192.0.2.1`; replace it with your own value in the UI.

## License

The root [MIT license](LICENSE) applies only to original deployment and dashboard files authored for this repository by Sven Hotzkow, to the extent those rights are held by him. It does not relicense the included miner package or other third-party files. The package's embedded MIT notice identifies its own copyright holder; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). Debian base images and dependencies retain their respective licenses.