FROM --platform=linux/amd64 ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Asia/Jakarta \
    USER=root \
    VNC_PW=vncpass123

# Install semua paket sekaligus untuk efisiensi layer
RUN apt-get update && apt-get install --no-install-recommends -y \
    xfce4 xfce4-goodies tigervnc-standalone-server novnc websockify sudo \
    xterm dbus-x11 x11-utils x11-xserver-utils x11-apps vim net-tools curl \
    wget git tzdata software-properties-common snapd systemd \
    xubuntu-icon-theme ca-certificates gnupg lsb-release && \
    # Setup Firefox dari Mozilla PPA
    add-apt-repository ppa:mozillateam/ppa -y && \
    echo 'Package: *' > /etc/apt/preferences.d/mozilla-firefox && \
    echo 'Pin: release o=LP-PPA-mozillateam' >> /etc/apt/preferences.d/mozilla-firefox && \
    echo 'Pin-Priority: 1001' >> /etc/apt/preferences.d/mozilla-firefox && \
    echo 'Unattended-Upgrade::Allowed-Origins:: "LP-PPA-mozillateam:noble";' | \
    tee /etc/apt/apt.conf.d/51unattended-upgrades-firefox && \
    apt-get update && apt-get install -y firefox && \
    apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Setup VNC password dan Xauthority
RUN mkdir -p /root/.vnc && \
    echo "$VNC_PW" | vncpasswd -f > /root/.vnc/passwd && \
    chmod 600 /root/.vnc/passwd && \
    touch /root/.Xauthority

# Copy noVNC assets jika belum ada
RUN mkdir -p /usr/share/novnc && \
    ln -s /usr/share/novnc/vnc.html /usr/share/novnc/index.html

EXPOSE 5901 6080

# Script entrypoint yang lebih robust
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

CMD ["/entrypoint.sh"]
