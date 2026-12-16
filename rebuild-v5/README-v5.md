# TR3600 v5 (Nikki + mihomo, single SSID, per-device policy)

Build only via .github/workflows/build-tr3600-v5.yml. v3/v4 untouched.

Preset: one SSID "TR3600" on both bands, temporary key
tr3600-change-me (change at first login). Per-device policy by DHCP
static lease + SRC-IP-CIDR: iPhone 192.168.1.20 and Watch
192.168.1.21 true global via node, Mac 192.168.1.10 rule mode
(CN direct, overseas via node), unknown devices all via node.
IPv6 off, DNS hijacked to mihomo FakeIP, QUIC rejected, DoT 853
blocked, fail-closed firewall (no lan->wan forwarding except
private destinations), router admin only from the Mac IP,
flow offloading off.

Claude-targeted hardening (from 2026-12-16 GitHub survey):
- Anthropic family pinned via node before any CN-direct rule on
  the Mac: anthropic.com, claude.ai, claude.com,
  claudeusercontent.com, claudemcpclient.com,
  claudemcpcontent.com, clau.de, hcaptcha.com, intercom.io,
  intercomcdn.com, datadog intake hosts, datadoghq.com,
  sentry.io, statsig.com, statsigapi.net, withpersona.com,
  googleapis.com, gstatic.com, plus Anthropic IP range
  160.79.104.0/21. Exact suffixes only, no keyword matching.
- DNS three-way separation: default-nameserver (bootstrap),
  proxy-server-nameserver (node domain only), business DNS via
  nameserver-policy with respect-rules; direct-nameserver for
  DIRECT domains; fake-ip-filter passes cn/private/lan.
- STUN (UDP 3478/5349) rejected on both device policies, NTP
  (UDP 123) pinned via node. Confirm voice still works in
  acceptance; remove the STUN rules if a needed call breaks.
- Exit-drift self-check: /etc/tr3600-selfcheck.sh via cron every
  10 min, measures exit IP through the local mihomo port against
  Cloudflare trace (only third party, sees only the exit IP).
  Owner writes the expected residential exit IP to
  /etc/tr3600-expected-exit after flashing; on mismatch the
  script stops Nikki first (fail-closed), then logs. No file =
  log only.

One-page self-check after flashing (spare device first):
1. Exit: sh /etc/tr3600-selfcheck.sh shows the residential IP.
2. DNS: a DNS leak test shows only overseas resolvers.
3. IPv6: an IPv6 test shows no IPv6 address.
4. WebRTC: a WebRTC leak test shows no real IP.
5. Stop Nikki: overseas sites must fail, never load direct.

No secrets in this repo: node, Wi-Fi key and root password are set
by the owner after flashing. Placeholder MACs in the DHCP leases
(00:00:00:00:00:10/20/21) and the placeholder proxy in
files/etc/nikki/profiles/tr3600-v5.yaml must be replaced after
flashing, and the wireless MAC allowlist enabled once the real
MACs are known. Nikki ships disabled until the node is imported.

Acceptance before account devices join: spare device first, exit
IP/ASN, DNS, IPv6, WebRTC, QUIC fallback, voice, App Store,
Mac-side CN direct, unknown-device global, stop-Nikki offline
(no direct leak), reboot recovery, connection log source IPs.
Rollback: golden config backup + previous sysupgrade image.
