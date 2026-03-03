# syntax=docker/dockerfile:1
FROM debian:jessie

# Jessie is EOL — use archive mirrors
RUN echo "deb http://archive.debian.org/debian jessie main"                  > /etc/apt/sources.list && \
    echo "deb http://archive.debian.org/debian-security jessie/updates main" >> /etc/apt/sources.list && \
    echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/10no-check-valid-until

ENV DEBIAN_FRONTEND=noninteractive DISPLAY=:1

# Runtime dependencies
RUN apt-get update && apt-get install -y --force-yes \
    ca-certificates \
    xvfb x11vnc fluxbox novnc websockify dbus-x11 xclip xsel \
    libnss3 libgconf-2-4 libasound2 libatk1.0-0 libc6 libcairo2 libcups2 \
    libdbus-1-3 libexpat1 libfontconfig1 libgcc1 libgdk-pixbuf2.0-0 \
    libglib2.0-0 libgtk2.0-0 libnspr4 libpango-1.0-0 libpangocairo-1.0-0 \
    libstdc++6 libx11-6 libx11-xcb1 libxcb1 libxcomposite1 libxcursor1 \
    libxdamage1 libxext6 libxfixes3 libxi6 libxrandr2 libxrender1 \
    libxss1 libxtst6 fonts-liberation \
    && rm -rf /var/lib/apt/lists/* \
    && dbus-uuidgen > /var/lib/dbus/machine-id

# Download Chromium; install+purge build-only tools in one layer
ARG CHROMIUM_SNAPSHOT=413346
RUN apt-get update && apt-get install -y --force-yes --no-install-recommends wget unzip \
    && wget -q "https://www.googleapis.com/download/storage/v1/b/chromium-browser-snapshots/o/Linux_x64%2F${CHROMIUM_SNAPSHOT}%2Fchrome-linux.zip?alt=media" \
        -O /tmp/chrome.zip \
    && unzip -q /tmp/chrome.zip -d /opt/ \
    && rm /tmp/chrome.zip \
    && ln -s /opt/chrome-linux/chrome /usr/bin/google-chrome \
    && apt-get purge -y --force-yes wget unzip \
    && rm -rf /var/lib/apt/lists/*

EXPOSE 5900 6080

COPY --chmod=755 entrypoint.sh /entrypoint.sh

CMD ["/entrypoint.sh"]