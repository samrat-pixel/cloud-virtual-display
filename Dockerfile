FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:1

RUN apt-get update && apt-get install -y \
    xvfb \
    x11vnc \
    fluxbox \
    novnc \
    websockify \
    supervisor \
    wget \
    bzip2 \
    libgtk-3-0 \
    libdbus-glib-1-2 \
    libasound2 \
    libx11-xcb1 \
    && wget -qO- "https://mozilla.org" | tar -xj -C /opt/ \
    && ln -s /opt/firefox/firefox /usr/local/bin/firefox \
    && rm -rf /var/lib/apt/lists/*

# কম RAM-এ ট্যাব ক্র্যাশ বন্ধ করার কনফিগারেশন
RUN mkdir -p /opt/firefox/defaults/pref && echo 'pref("dom.ipc.processCount", 1); \
pref("fission.autostart", false); \
pref("layers.acceleration.disabled", true); \
pref("gfx.webrender.software", true); \
pref("browser.cache.disk.enable", false);' > /opt/firefox/defaults/pref/autoconfig.js

RUN ln -sf /usr/share/novnc/vnc.html /usr/share/novnc/index.html

COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

EXPOSE 10000

CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
