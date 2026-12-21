#!/usr/bin/env bash
# Ensure Sober exists, and force minimum graphics via FFlags (best effort; Roblox may ignore some).
if ! flatpak info org.vinegarhq.Sober >/dev/null 2>&1; then
  flatpak --user remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
  flatpak --user install -y --noninteractive flathub org.vinegarhq.Sober
fi
C=~/.var/app/org.vinegarhq.Sober/config/sober
if [ ! -f "$C/config.json" ]; then
  mkdir -p "$C"
  cat > "$C/config.json" <<'J'
{
  "use_opengl": true,
  "fflags": {
    "DFIntDebugFRMQualityLevelOverride": 1,
    "FIntRomarkStartWithGraphicQualityLevel": 1,
    "DFFlagTextureQualityOverrideEnabled": true,
    "DFIntTextureQualityOverride": 0,
    "FFlagDisablePostFx": true,
    "FIntRenderShadowIntensity": 0,
    "FIntFRMMinGrassDistance": 0,
    "FIntFRMMaxGrassDistance": 0,
    "DFIntTaskSchedulerTargetFps": 30
  }
}
J
fi
