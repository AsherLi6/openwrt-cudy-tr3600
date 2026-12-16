#!/bin/sh
# TR3600 v5 exit-drift self-check. Run by cron every 10 minutes
# (see /etc/crontabs/root) and manually: sh /etc/tr3600-selfcheck.sh
#
# What it does: asks Cloudflare's trace endpoint, THROUGH the local
# mihomo mixed port, what exit IP it sees. That is the only third
# party involved, and it only ever sees the exit IP itself (the
# same thing every website sees). No account data, no LAN info.
#
# Owner setup after flashing: write the expected exit IP (the
# residential exit) into /etc/tr3600-expected-exit, one line.
# Until that file exists the check only logs, never disconnects.
#
# Drift policy: if the measured exit differs from the expected one,
# stop Nikki first (fail-closed firewall then gives no internet
# instead of a wrong exit), then log. Manual restart after fixing:
#   /etc/init.d/nikki start
# A failed measurement (node down, timeout) only logs: the
# fail-closed firewall already prevents direct leakage then.

EXPECTED_FILE=/etc/tr3600-expected-exit
TRACE_URL=https://www.cloudflare.com/cdn-cgi/trace
PROXY=socks5h://127.0.0.1:7890

log() { logger -t tr3600-selfcheck "$1"; echo "$1"; }

# Nikki disabled or not running yet: nothing to check.
pgrep -f mihomo >/dev/null 2>&1 || { log "mihomo not running, skip"; exit 0; }

TRACE=$(curl -s --max-time 15 -x "$PROXY" "$TRACE_URL" 2>/dev/null)
IP=$(echo "$TRACE" | sed -n 's/^ip=//p')
LOC=$(echo "$TRACE" | sed -n 's/^loc=//p')

if [ -z "$IP" ]; then
	log "exit check failed (no answer via node), fail-closed firewall covers leakage"
	exit 0
fi

log "exit ip=$IP loc=$LOC"

[ -s "$EXPECTED_FILE" ] || { log "no expected-exit file yet, log only"; exit 0; }
EXPECTED=$(head -n1 "$EXPECTED_FILE" | tr -d ' \r\n')
[ -n "$EXPECTED" ] || exit 0

if [ "$IP" != "$EXPECTED" ]; then
	log "EXIT DRIFT: measured $IP != expected $EXPECTED, stopping Nikki (fail-closed)"
	/etc/init.d/nikki stop
	log "Nikki stopped. Fix the node/exit, then: /etc/init.d/nikki start"
fi
exit 0
