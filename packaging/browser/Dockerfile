# Runs Historia on a server and streams it to a browser tab.
# Build from the repo root, after `make`:
#   docker build -f packaging/browser/Dockerfile --build-context content="$HOME/.config/openra/Content" -t historia-browser .
FROM mcr.microsoft.com/dotnet/runtime:10.0-noble AS dotnet

FROM ghcr.io/linuxserver/baseimage-selkies:ubuntunoble
COPY --from=dotnet /usr/share/dotnet /usr/share/dotnet
RUN ln -s /usr/share/dotnet/dotnet /usr/bin/dotnet

COPY bin /opt/historia/bin
COPY glsl /opt/historia/glsl
COPY mods /opt/historia/mods
COPY ["global mix database.dat", "VERSION", "/opt/historia/"]
COPY --from=content . /opt/historia-content
COPY packaging/browser/autostart /defaults/autostart

# The game draws on the CPU here: keep the picture size and thread count modest.
ENV TITLE=Historia \
	SELKIES_MANUAL_WIDTH=1600 \
	SELKIES_MANUAL_HEIGHT=900 \
	LP_NUM_THREADS=4 \
	HARDEN_DESKTOP=true

# Keep the stream near 3 Mbit/s so ordinary Wi-Fi can keep up.
ENV SELKIES_FRAMERATE=30 \
	SELKIES_ENABLE_RATE_CONTROL="true|locked" \
	SELKIES_RATE_CONTROL_MODE=cbr \
	SELKIES_VIDEO_BITRATE=3 \
	SELKIES_USE_PAINT_OVER_QUALITY="false|locked" \
	SELKIES_AUDIO_BITRATE=64000
