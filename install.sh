#!/bin/sh
set -e

REPO="maxihometube/keenetic-CPU-RAM-monitor"
BRANCH="main"
BASE_URL="https://raw.githubusercontent.com/${REPO}/${BRANCH}"
TS=$(date +%s)

WWW_DIR="/opt/share/www/entware-top"
CONF_FILE="/opt/etc/lighttpd/entware-top.conf"
INIT_FILE="/opt/etc/init.d/S99entware-top-web"

if [ "$1" = "uninstall" ]; then
    echo "Удаление Keenetic CPU/RAM Monitor..."
    [ -x "$INIT_FILE" ] && "$INIT_FILE" stop || true
    rm -rf "$WWW_DIR" "$CONF_FILE" "$INIT_FILE" /opt/etc/entware-top-tg.conf /opt/sbin/etop-httpd /opt/var/run/entware-top-web.pid /opt/var/run/entware-top-mon.pid /opt/var/run/entware-top.conf /opt/var/log/entware-top-events.log /tmp/entware-top-events.log /opt/var/log/entware-top-events.ack /tmp/entware-top-events.ack /tmp/entware-top-error.log /tmp/.etop_pkg_map /tmp/entware_pkg_map /tmp/.etop_prev /tmp/.etop_env /tmp/.etop_exp /tmp/.etop_ev_cnt /tmp/.etop_mon_state /tmp/.etop_mon_boot
    echo "Готово."
    exit 0
fi

echo "==> Проверка зависимостей..."
if ! command -v lighttpd >/dev/null 2>&1 || [ ! -f /opt/lib/lighttpd/mod_cgi.so ] || ! command -v curl >/dev/null 2>&1; then
    opkg update
    opkg install lighttpd lighttpd-mod-cgi curl
fi

echo "==> Загрузка файлов из GitHub (${REPO})..."
mkdir -p "${WWW_DIR}/cgi-bin" /opt/etc/lighttpd /opt/etc/init.d

curl -fsSL -H "Cache-Control: no-cache" "${BASE_URL}/www/index.html?t=${TS}" -o "${WWW_DIR}/index.html"
curl -fsSL -H "Cache-Control: no-cache" "${BASE_URL}/www/cgi-bin/stats?t=${TS}" -o "${WWW_DIR}/cgi-bin/stats"
curl -fsSL -H "Cache-Control: no-cache" "${BASE_URL}/www/cgi-bin/update?t=${TS}" -o "${WWW_DIR}/cgi-bin/update"
curl -fsSL -H "Cache-Control: no-cache" "${BASE_URL}/init.d/S99entware-top-web?t=${TS}" -o "${INIT_FILE}"

if [ ! -f "$CONF_FILE" ]; then
    curl -fsSL -H "Cache-Control: no-cache" "${BASE_URL}/config/entware-top.conf?t=${TS}" -o "${CONF_FILE}"
else
    sed -i 's|"/var/run/entware-top-web.pid"|"/opt/var/run/entware-top-web.pid"|g' "$CONF_FILE" 2>/dev/null || true
    if ! grep -q 'server.errorlog' "$CONF_FILE" 2>/dev/null; then
        printf '\nserver.errorlog = "/tmp/entware-top-error.log"\n' >> "$CONF_FILE"
    fi
    echo "==> Конфиг ${CONF_FILE} обновлён — порт сохранён без изменений."
fi

chmod +x "${WWW_DIR}/cgi-bin/stats" "${WWW_DIR}/cgi-bin/update" "$INIT_FILE"
rm -f /tmp/.etop_prev /tmp/.etop_env /tmp/.etop_exp /tmp/.etop_pkg_map /tmp/entware_pkg_map /tmp/.etop_ev_cnt

echo "==> Запуск сервиса..."
"$INIT_FILE" restart

PORT=$(awk -F'=' '/^server\.port/ { gsub(/[^0-9]/, "", $2); print $2 }' "$CONF_FILE")
echo ""
echo "Готово! Откройте в браузере: http://<IP_роутера>:${PORT:-8091}"
