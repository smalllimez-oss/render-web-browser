FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:99

RUN apt-get update && apt-get install -y --no-install-recommends \
    chromium \
    xvfb \
    fluxbox \
    x11vnc \
    novnc \
    websockify \
    ca-certificates \
    fonts-liberation \
    && rm -rf /var/lib/apt/lists/*

RUN printf '<!DOCTYPE html><html><head><meta http-equiv="refresh" content="0;url=vnc.html?autoconnect=1&resize=scale"></head><body></body></html>\n' > /usr/share/novnc/index.html

CMD sh -c "\
  Xvfb :99 -screen 0 1280x720x16 & \
  sleep 1 && \
  fluxbox & \
  if [ -n \"$VNC_PASSWORD\" ]; then \
    x11vnc -display :99 -passwd \"$VNC_PASSWORD\" -listen localhost -xkb -forever -shared & \
  else \
    x11vnc -display :99 -nopw -listen localhost -xkb -forever -shared & \
  fi && \
  chromium --no-sandbox --disable-dev-shm-usage --disable-gpu --renderer-process-limit=2 --window-size=1280,720 https://www.google.com & \
  websockify --web=/usr/share/novnc 0.0.0.0:${PORT:-10000} localhost:5900"
