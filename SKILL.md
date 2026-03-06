---
name: tailscale-as-exit-node
description: "Set up a Linux system as a Tailscale exit node. Use when you need to configure a machine to act as a gateway for other devices on your Tailscale network. This skill handles: (1) Installing Tailscale, (2) Logging in and retrieving the OAuth URL for user approval, (3) Enabling IP forwarding (IPv4 and IPv6), (4) Configuring the device as an exit node, and (5) Providing instructions for other devices to use this exit node."
---

# Tailscale Exit Node Setup

此 skill 协助你将一台 Linux 系统配置为 Tailscale exit node，使其他设备可以通过它上网。

## 工作流程

### 1. 安装 Tailscale

使用官方安装脚本在 ARM64 / armv8 Linux 系统上安装 Tailscale：

```bash
curl -fsSL https://tailscale.com/install.sh | sh
```

### 2. 启动 Tailscale 并获取登入 URL

执行：

```bash
sudo tailscale up
```

命令会输出一个 OAuth 登入 URL，格式如：

```
https://login.tailscale.com/a/xxxxxxxxxxxxxxxx
```

**使用者操作：** 点击这个 URL，用浏览器登入你的 Tailscale 账户。系统会自动配对这台设备。

### 3. 启用 IP 转发

Exit node 必须启用 IP 转发，才能将其他设备的流量转发出去。

**临时启用（重启后失效）：**

```bash
sudo sysctl -w net.ipv4.ip_forward=1
sudo sysctl -w net.ipv6.conf.all.forwarding=1
```

**永久启用（写入系统配置）：**

```bash
echo "net.ipv4.ip_forward = 1" | sudo tee -a /etc/sysctl.conf
echo "net.ipv6.conf.all.forwarding = 1" | sudo tee -a /etc/sysctl.conf
sudo sysctl -p
```

### 4. 配置为 Exit Node

执行：

```bash
sudo tailscale set --advertise-exit-node
```

验证配置：

```bash
sudo tailscale status
```

输出中应该看到当前设备标记为可用 exit node。

### 5. 在 Tailscale 管理后台批准

访问 https://login.tailscale.com/ 并进行以下操作：

1. 找到这台设备（例如 `your-device-name`）
2. 打开"Exit Node"设置
3. 批准它作为 exit node

### 6. 其他设备连接

要让其他设备（如手机、笔记本）通过这个 exit node 上网：

**在 macOS/Linux/Windows 上：**

```bash
sudo tailscale set --exit-node=<exit-node-ip>
```

例如，如果 exit node 的 Tailscale IP 是 `100.xx.xx.xx`：

```bash
sudo tailscale set --exit-node=100.xx.xx.xx
```

**在移动设备上：**

- 打开 Tailscale 应用
- 进入"Settings"（设置）
- 找到"Exit Node"选项
- 选择这台设备作为 exit node

设置完成后，流量会通过这台机器路由。

## 验证状态

查看 exit node 的连接状态：

```bash
sudo tailscale status
```

查看系统是否已正确转发流量：

```bash
sysctl net.ipv4.ip_forward net.ipv6.conf.all.forwarding
```

两个值都应该是 `1`。

## 常见问题

**Q: 设置后其他设备无法连接？**  
A: 确保：
1. IP 转发已启用（`sysctl net.ipv4.ip_forward` = 1）
2. Exit node 在 Tailscale 管理后台已批准
3. 防火墙未阻止 Tailscale 流量（通常不需要额外配置）

**Q: 如何关闭 exit node 功能？**  
A: 执行：
```bash
sudo tailscale set --advertise-exit-node=false
```

**Q: 设备在 Tailscale 网络中的 IP 是什么？**  
A: 运行 `sudo tailscale status` 查看，格式通常是 `100.x.x.x`
