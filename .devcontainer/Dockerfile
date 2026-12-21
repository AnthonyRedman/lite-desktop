# Small, fast-pulling base. Use Codespaces Prebuilds so this is built once, not per launch.
FROM debian:bookworm-slim
ARG KASM_VERSION=1.3.3
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl wget git sudo procps psmisc htop xterm kmod util-linux ssl-cert \
      openbox xdotool x11-xserver-utils x11-utils xclip xsel dbus-x11 \
      pulseaudio pulseaudio-utils ffmpeg python3 \
      chromium fonts-dejavu-core \
      libgl1-mesa-dri libglx-mesa0 mesa-vulkan-drivers \
      flatpak \
 && wget -q -O /tmp/kasm.deb \
      https://github.com/kasmtech/KasmVNC/releases/download/v${KASM_VERSION}/kasmvncserver_bookworm_${KASM_VERSION}_amd64.deb \
 && apt-get install -y --no-install-recommends /tmp/kasm.deb \
 && rm -rf /tmp/kasm.deb /var/lib/apt/lists/* /usr/share/doc/* /usr/share/man/*

# Sober (Roblox for Linux) - best effort at build time; install-sober.sh retries at runtime.
RUN flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo \
 && (flatpak install --system -y --noninteractive flathub org.vinegarhq.Sober \
     || echo "Sober deferred to first run")

RUN useradd -m -u 1000 -s /bin/bash desk \
 && usermod -aG ssl-cert,audio,video desk \
 && echo 'desk ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/desk && chmod 440 /etc/sudoers.d/desk

# Software rendering, fastest settings. 2 raster threads = 2 cores.
ENV DISPLAY=:1 \
    LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe \
    LP_NUM_THREADS=2 MESA_GLTHREAD=true MESA_NO_ERROR=1 vblank_mode=0 \
    VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.x86_64.json
USER desk
WORKDIR /home/desk
