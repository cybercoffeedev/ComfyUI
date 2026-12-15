# ComfyUI devcontainer for Intel GPUs using the PyTorch XPU backend. The host
# kernel driver owns the GPU; this image only carries the user-space Level
# Zero / OpenCL compute stack for Ubuntu 24.04, where recent Intel GPUs get
# their drivers from the intel-graphics PPA.
FROM mcr.microsoft.com/devcontainers/base:ubuntu24.04

RUN apt-get update && export DEBIAN_FRONTEND=noninteractive \
    && apt-get install -y --no-install-recommends software-properties-common \
    && add-apt-repository -y ppa:kobuk-team/intel-graphics \
    && apt-get install -y --no-install-recommends \
        clinfo \
        intel-gsc \
        intel-metrics-discovery \
        intel-opencl-icd \
        libze-intel-gpu1 \
        libze1 \
        python3 \
        python3-venv \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

RUN id -u vscode >/dev/null 2>&1 \
    || (groupadd --gid 1000 vscode && useradd --uid 1000 --gid 1000 --create-home --shell /bin/bash vscode)

# torch/torchvision XPU wheels for Intel GPUs plus the project requirements.
# requirements.txt is copied from the build context (repo root) so the same
# image serves the devcontainer and plain podman/Quadlet runs.
COPY requirements.txt /tmp/requirements.txt
ENV VIRTUAL_ENV=/opt/venv
ENV PATH="/opt/venv/bin:${PATH}"
RUN python3 -m venv "$VIRTUAL_ENV" \
    && pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir torch torchvision --index-url https://download.pytorch.org/whl/xpu \
    && pip install --no-cache-dir -r /tmp/requirements.txt \
    && chown -R vscode:vscode "$VIRTUAL_ENV"

# Persistent SYCL kernel cache so XPU JIT compilation is only paid once per
# kernel instead of on every container start.
RUN mkdir -p /home/vscode/.cache/sycl && chown -R vscode:vscode /home/vscode/.cache