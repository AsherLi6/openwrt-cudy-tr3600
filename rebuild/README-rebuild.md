# TR3600 重编固件：GitHub Actions 路线

目标：一次刷机，LuCI + 简体中文 + HomeProxy/sing-box + 内核模块全部内置。

## 为什么不用本地 VM 编译
- VM 约 1.5–4 核、内存紧张（检查时可用内存约 262MB），工具链+内核+Go 版 sing-box 从零编译预计数小时且有 OOM 风险。
- 本地 openwrt 克隆内容刚触发系统执行风险检查，未经用户明确同意不运行其中的构建。
- GitHub Actions 免费 runner 4 核，单次构建预计约 1.5–3 小时，在 6 小时上限内。

## 仓库现状（已核实）
- hyqhyq3/openwrt-cudy-tr3600 无 .github/workflows，只有 build.sh、fixes patch、README、examples。
- build.sh 流程：clone openwrt-25.12 → fetch PR#24596 head → apply patch → feeds update/install -a → .config → make。
- 本目录文件就是往 fork 里新增的内容：
  - `.github/workflows/build-tr3600.yml`：手动触发的完整构建流水线，含 manifest 必备包校验，缺包直接失败。
  - `config.seed`：目标设备 + build.sh 原有包（WireGuard/GRE/TUN/ip-full）+ LuCI 全家桶 + 4 个 zh-cn 包 + HomeProxy/sing-box 全量 + kmod-nft-tproxy/nf-tproxy/inet-diag + dnsmasq-full(nftset)。
  - `files/etc/uci-defaults/99-zh-cn-lang`：首启默认 LuCI 简体中文。
- HomeProxy 来源：feeds.conf.default 追加 `src-git homeproxy https://github.com/immortalwrt/homeproxy.git;master`。该仓库无 tag，版本随 master 漂移，构建产物 manifest 里记录实际版本。
- dnsmasq-full 理由：HomeProxy 依赖表不含 dnsmasq-full，但其 GFWList 模式用 dnsmasq nftset 把域名写入 nft 集合，标准 dnsmasq 无 nftset 支持，故选 dnsmasq-full 并显式开 nftset，关标准 dnsmasq 避免冲突。

## 用户手动步骤（尽量少）
1. 打开 https://github.com/hyqhyq3/openwrt-cudy-tr3600 ，点右上角 Fork，Create fork（Muse 的 GitHub App 无 fork 权限，必须本人点）。
2. fork 完成后告诉 Muse；Muse 用 GitHub 连接器把本目录三个文件提交到 fork（workflow 放仓库根 `.github/workflows/`，config.seed 与 files/ 放 `rebuild/` 下，与 workflow 内路径一致）。
3. 在 fork 仓库点 Actions 标签，若提示启用，点启用 workflows。
4. Actions → Build TR3600 firmware → Run workflow → Run。
5. 等构建完成（预计 1.5–3 小时），在该 run 页面下载 artifact `tr3600-firmware`。
   若 Muse 能经连接器下载 artifact，则此步也免了。

## 产物验收（刷机前必须全过）
- 文件：`*cudy_tr3600-v1*squashfs-sysupgrade.bin`，记录大小与 sha256（artifact 内 sha256sums）。
- manifest 含全部必备包（workflow 已自动校验，缺包构建失败，不会产出半成品）。
- pr-head.txt 记录 PR#24596 实际构建 commit。

## 刷机与回退
- LuCI 系统→备份/升级，或 SSH：`sysupgrade -n -v /tmp/fw.bin`，不保留设置（旧配置含无线客户端残留，干净起步）。
- 首启 LAN 192.168.1.1，LuCI 默认中文，需重新设 root 密码、开 Wi-Fi（默认 wifi-iface disabled，5G 需 country CN）。
- 回退：Cudy 中间过渡固件 `cudy_tr3600-v1-sysupgrade_260715.bin`（本地已有）或 initramfs 救砖。

## 风险
- PR#24596 head 可能移动；workflow 记录实际 commit，patch 若 apply 失败构建直接报错，不会产出坏固件。
- homeproxy master 漂移；sing-box 版本随 25.12 packages feed。
- luci-i18n-homeproxy-zh-cn 符号依赖 homeproxy feed 的 po/zh_Hans 生成，workflow 配置校验会提前暴露缺失。
- 无线客户端模式驱动问题（-95 Not supported）与本次重编无关，仍不保证可用；最终拓扑走有线 WAN。
- 固件体积：sing-box 约 44MB 安装体积，sysupgrade 镜像预计 50MB 上下，设备 127MB 级 overlay/UBI 空间需在刷机前对照分区确认（当前固件约 10.5MB）。
