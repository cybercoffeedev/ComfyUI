# ComfyUI devcontainer

GPU-focused devcontainer currently supporting Intel GPUs via the PyTorch XPU backend. The image
carries the Level Zero / OpenCL compute stack and PyTorch XPU wheels.

## Host prerequisites

- GPU exposed through `/dev/dri` (`card*` and `renderD*` nodes) with a kernel
  new enough for the GPU model in use (recent Intel GPUs need ≥ 6.12).
- A container engine with device passthrough (Docker, Podman, ...).

## Engine notes

`runArgs` grant GPU access, and the exact flags differ per engine:

| Arg | Reason |
| --- | --- |
| `--device=/dev/dri` | passes the GPU device nodes |
| `--group-add=keep-groups` | rootless Podman (crun): carries the host supplementary groups (render/video) into the container. Docker uses `--group-add video --group-add render` instead — plain `--group-add render` fails rootless ("no matching entries in group file") |
| `--security-opt label=disable` | on SELinux hosts, without it the device nodes and the workspace bind mount are blocked |
