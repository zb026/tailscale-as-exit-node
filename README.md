# Tailscale Exit Node Skill

一个完整的 OpenClaw skill，帮助你快速配置 Linux 系统作为 Tailscale exit node。

## 包含内容

- **SKILL.md** - 详细的配置指南（中文 + English）
- **scripts/setup_exit_node.sh** - 全自动一键设置脚本
- **references/quick-reference.md** - 快速命令参考卡
- **references/troubleshooting.md** - 常见问题和解决方案

## 快速开始

### 方式 1：使用自动化脚本（推荐）

```bash
sudo bash scripts/setup_exit_node.sh
```

脚本会自动处理：
1. 安装 Tailscale
2. 启动登入流程（你需要在浏览器中批准）
3. 启用 IP 转发（IPv4 和 IPv6）
4. 配置为 exit node
5. 显示设备 IP 和后续步骤

### 方式 2：手动配置

按照 SKILL.md 中的工作流程手动执行：

1. 安装 Tailscale
2. 启动登入（`sudo tailscale up`）
3. 启用 IP 转发
4. 配置为 exit node（`sudo tailscale set --advertise-exit-node`）
5. 在管理后台批准

## 使用场景

此 skill 适用于：

- 🖥️ 在 AWS EC2、DigitalOcean 等云主机上配置 exit node
- 🏠 在家庭网络中设置 VPN 入口
- 🔒 为移动设备提供 VPN 接入
- 🌐 建立跨地域设备互联
- 📡 ARM64 / armv8 Linux 系统（如树莓派、Rockchip 等）

## 系统要求

- **OS:** Linux (Ubuntu, Debian, CentOS, etc.)
- **架构:** x86_64, ARM64 (armv8), ARM (armv7)
- **权限:** root / sudo 访问
- **网络:** 互联网连接（TCP 443）
- **内核特性:** 支持 IP forwarding

## 配置后的步骤

### 在管理后台批准

1. 访问 https://login.tailscale.com/
2. 找到你的设备（例如 `your-device-name`）
3. 打开"Exit Node"设置
4. 批准此设备

### 其他设备使用

**macOS/Linux/Windows:**
```bash
sudo tailscale set --exit-node=100.xx.xx.xx
```

**移动设备（iOS/Android）:**
- 打开 Tailscale 应用
- 进入 Settings → Exit Node
- 选择这台设备

## 验证

确认 exit node 正常工作：

```bash
# 在 exit node 主机上
sudo tailscale status

# 在客户端上
sudo tailscale status | grep exit-node

# 访问 https://whatismyipaddress.com 验证流量是否通过 exit node
```

## 故障排查

常见问题请见 `references/troubleshooting.md`：

- 设备无法连接
- IP 转发失败
- Exit node 不显示
- 防火墙配置

快速命令参考见 `references/quick-reference.md`

## 文件结构

```
tailscale-as-exit-node/
├── SKILL.md                          # 主要文档
├── scripts/
│   └── setup_exit_node.sh           # 自动化安装脚本
└── references/
    ├── quick-reference.md           # 命令参考卡
    └── troubleshooting.md           # 常见问题
```

## 许可证

MIT / Open Source

## 更新记录

### v1.0 (2026-03-06)
- 初始版本
- 支持 arm64 架构
- 包含完整的安装脚本
- 中英文双语文档
