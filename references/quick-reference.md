# Quick Reference - Tailscale Exit Node

## 一键安装脚本

```bash
sudo bash scripts/setup_exit_node.sh
```

此脚本会自动完成所有步骤。

---

## 手动命令速查表

### 安装与初始化

```bash
# 安装 Tailscale
curl -fsSL https://tailscale.com/install.sh | sh

# 启动登入流程
sudo tailscale up

# 重启服务
sudo systemctl restart tailscaled
```

### 配置 Exit Node

```bash
# 启用 IP 转发（临时）
sudo sysctl -w net.ipv4.ip_forward=1
sudo sysctl -w net.ipv6.conf.all.forwarding=1

# 启用 IP 转发（永久）
echo "net.ipv4.ip_forward = 1" | sudo tee -a /etc/sysctl.conf
echo "net.ipv6.conf.all.forwarding = 1" | sudo tee -a /etc/sysctl.conf
sudo sysctl -p

# 配置为 exit node
sudo tailscale set --advertise-exit-node

# 禁用 exit node
sudo tailscale set --advertise-exit-node=false
```

### 查看状态

```bash
# 查看设备状态
sudo tailscale status

# 查看 IP 转发状态
sysctl net.ipv4.ip_forward net.ipv6.conf.all.forwarding

# 查看 tailscaled 日志
sudo journalctl -u tailscaled -f
```

### 客户端连接

```bash
# 在客户端上，使用此 exit node
# 首先获取 exit node 的 Tailscale IP（例如 100.xx.xx.xx）
sudo tailscale set --exit-node=100.xx.xx.xx

# 取消使用 exit node
sudo tailscale set --exit-node=""
```

---

## 配置检查清单

- [ ] Tailscale 已安装
- [ ] `sudo tailscale up` 已执行，设备已加入网络
- [ ] IPv4 转发已启用（`sysctl net.ipv4.ip_forward` = 1）
- [ ] IPv6 转发已启用（`sysctl net.ipv6.conf.all.forwarding` = 1）
- [ ] `sudo tailscale set --advertise-exit-node` 已执行
- [ ] 在 https://login.tailscale.com/ 中批准此设备为 exit node
- [ ] tailscaled 服务自启动已启用（`sudo systemctl enable tailscaled`）

---

## 常见 Exit Node IP 范围

Tailscale 为所有设备分配 100.x.x.x 范围的 IP：

- 通常在 100.64.0.0 - 100.127.255.255 之间
- 具体 IP 在运行 `sudo tailscale status` 时显示

例如：
```
100.xx.xx.xx   mydevice    linux    -
```

其中 `100.xx.xx.xx` 就是这台设备的 Tailscale IP。

---

## 管理后台访问

所有配置和批准都在这里进行：

**https://login.tailscale.com/**

步骤：
1. 用 Tailscale 账户登入
2. 找到你的设备
3. 打开 "Exit Node" 设置
4. 批准此设备作为 exit node

---

## 注意事项

⚠️ **必须启用 IP 转发** - 没有它，exit node 无法工作
⚠️ **需要在管理后台批准** - 配置后还要后台确认
⚠️ **所有命令需要 sudo** - Tailscale 需要管理员权限
⚠️ **网络延迟** - 有时批准后需要 1-2 分钟才能生效

---

## 验证命令

快速验证 exit node 是否正常工作：

```bash
# 在 exit node 主机上
sudo tailscale status

# 在客户端上，设置后检查
sudo tailscale status | grep exit-node

# 测试流量是否真的通过 exit node
# 访问 https://whatismyipaddress.com 应该显示 exit node 的 IP
```
