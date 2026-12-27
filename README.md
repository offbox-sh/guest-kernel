# guest-kernel

The Linux kernel that [Offbox](https://offbox.sh) machines boot. They are
Firecracker microVMs.

It is Amazon Linux's 6.18 source with Firecracker's guest config, plus the
networking features in [`offbox.config`](offbox.config): WireGuard, traffic
control with `netem`, ipset, IPVS, and the nftables and iptables extensions
that VPNs and Kubernetes rely on.

## Releases

Each [release](https://github.com/offbox-sh/guest-kernel/releases) has:

| File | |
|---|---|
| `vmlinux-<version>-x86_64`, `vmlinux-<version>-aarch64` | The kernel |
| `vmlinux-<version>-<machine>.config` | The config it was built with |
| `SHA256SUMS` | Checksums of both kernels |
| `linux-source.tar.xz` | The complete source |

Releases are built by [GitHub Actions](.github/workflows/build.yml), with
build provenance:

```sh
gh attestation verify vmlinux-<version>-x86_64 --repo offbox-sh/guest-kernel
```

## Build

With Docker, on Linux:

```sh
./build.sh x86_64    # or aarch64, or source
sha256sum out/vmlinux-*
```

The source, config and compilers are pinned, so the result matches
[`SHA256SUMS`](SHA256SUMS).

## Update

1. Set the new source in [`kernel.env`](kernel.env), or change
   `offbox.config` and raise `REVISION`.
2. Build both kernels, write their checksums to `SHA256SUMS`, and open a pull
   request. The build there must reproduce them.
3. Merge, then push the tag `<LINUX_VERSION>-offbox.<REVISION>`.

## License

GPL-2.0, as the kernel.
