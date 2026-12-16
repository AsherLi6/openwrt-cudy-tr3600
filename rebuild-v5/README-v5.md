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
