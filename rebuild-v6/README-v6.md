# TR3600 next-version preset (stage 1, local only)

Status: v6 preset per 2026-12-16 contract + nine-point alignment.
Locally validated with mihomo v1.19.35 (test successful, GeoSite cn 110177).
Stage-2 review fixes applied: zone by name, lan->wan forwarding only,
dnsmasq noresolv + router OUTPUT DNS block, preset self-check log,
UDP 3478/5349 via PROXY (voice), Ali DNS /32 DIRECT.

Layout mirrors firmware files/ overlay:
- files/etc/nikki/profiles/tr3600-v6.yaml — mihomo profile, placeholder node
- files/etc/nikki/mixin.yaml — safety-default lock (from v5, renamed)
- files/etc/uci-defaults/zz-tr3600-v6 — first-boot preset (newly written;
  v5 original was not in the local preset copy — UNVERIFIED on hardware)
- files/etc/tr3600-selfcheck.sh + files/etc/crontabs/root — exit-drift check

Policy: single SSID TR3600; Mac static lease 192.168.1.10 -> rule mode
(GEOSITE,cn DIRECT, overseas-priority pinned, MATCH,PROXY); every other
device global via node (QUIC REJECT, STUN via node, NTP via node, MATCH,PROXY).
No MAC allowlist, no admin-IP restriction. No GEOIP dependency.
Node filled via local paste-parse tool (no upload); placeholder only here.
GeoSite.dat downloaded at build time into files/etc/nikki/run/geosite.dat
(URL/bytes/sha256 recorded in build-info.txt; download failure fails build).
