FROM linuxserver/webtop:ubuntu-kde-86c6718f-ls201

# Fail the build if a security update has not reached the mirror.
# Restore the image launcher when Chromium reinstalls its own desktop file.
ARG PASSWD_MIN=1:4.17.4-2ubuntu3.2
ARG SUDO_MIN=1.9.17p2-1ubuntu3.4
ARG CHROMIUM_MIN=156.0.8078.159-1xtradeb1.2604.1
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --only-upgrade passwd login.defs sudo chromium chromium-common chromium-l10n \
 && rm -rf /var/lib/apt/lists/* \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' passwd)" ge "$PASSWD_MIN" \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' sudo)" ge "$SUDO_MIN" \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' chromium)" ge "$CHROMIUM_MIN" \
 && sed -i 's#^Exec=[^ ]*#Exec=/usr/local/bin/wrapped-chromium#g' /usr/share/applications/chromium.desktop

# MAX_RES capped the Xvfb screen on older X11 bases; this Wayland base ignores it.
# 15-small-plan-resolution locks the desktop at 1920x1080 instead: under 1600 MiB, since a 4K
# window ran KDE out of memory on the 1 GB Trial plan.
ENV MAX_RES=3840x2160 RESOLUTION_LOCK_BELOW_MIB=1600

# The Selkies 2.3 base has no nginx: Selkies serves the desktop itself, asking for
# CUSTOM_USER / PASSWORD (basic auth) on everything but its own GET /api/health, the template's
# healthcheck path. It listens on loopback :3002 here, behind railway-proxy on Railway's port, which
# relays it untouched and keeps answering the old /healthcheck path that services deployed from
# this repo still probe after an update.
ENV CUSTOM_PORT=3002 SELKIES_ADDR=127.0.0.1
COPY root/ /
RUN chmod +x /railway-gate.sh /custom-cont-init.d/15-small-plan-resolution /custom-services.d/drop-file-cache /custom-services.d/railway-proxy /usr/local/bin/drop-file-cache /usr/local/bin/railway-proxy /usr/local/bin/railway-gate-server

# Free plan (0.5 GB): serve a "needs 1 GB" page instead of starting the desktop (see railway-gate.sh).
ENTRYPOINT ["/railway-gate.sh"]
