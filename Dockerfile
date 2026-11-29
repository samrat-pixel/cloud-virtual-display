FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:1

RUN apt-get update && apt-get install -y \
    software-properties-common \
    xvfb \
    x11vnc \
    fluxbox \
    novnc \
    websockify \
    supervisor \
    && add-apt-repository -y ppa:mozillateam/ppa \
    && echo 'Package: *\nPin: release o=LP-PPA-mozillateam\nPin-Priority: 1001' > /etc/apt/preferences.d/mozilla-firefox \
    && apt-get update && apt-get install -y firefox \
    && rm -rf /var/lib/apt/lists/*

# কম RAM ও Docker-এ ট্যাব ক্র্যাশ বন্ধ করার কনফিগারেশন
RUN mkdir -p /etc/firefox && echo 'pref("dom.ipc.processCount", 1); \
pref("fission.autostart", false); \
pref("layers.acceleration.disabled", true); \
pref("gfx.webrender.software", true); \
pref("browser.cache.disk.enable", false); \
pref("browser.cache.memory.capacity", 32768);' > /etc/firefox/syspref.js

RUN ln -sf /usr/share/novnc/vnc.html /usr/share/novnc/index.html

COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

EXPOSE 10000

CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
