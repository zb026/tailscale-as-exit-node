#!/bin/bash
# Tailscale Exit Node Setup Script
# 完整配置一台机器作为 Tailscale exit node

set -e

echo "=== Tailscale Exit Node Setup ==="
echo

# 检查是否为 root
if [[ $EUID -ne 0 ]]; then
   echo "❌ 错误：此脚本必须以 root 权限运行"
   echo "请使用: sudo bash $0"
   exit 1
fi

# 1. 安装 Tailscale
echo "📦 Step 1: 安装 Tailscale..."
if command -v tailscale &> /dev/null; then
    echo "✅ Tailscale 已安装，跳过安装"
else
    echo "⏳ 正在下载和安装 Tailscale..."
    curl -fsSL https://tailscale.com/install.sh | sh
    echo "✅ Tailscale 安装完成"
fi

echo

# 2. 启用 IP 转发
echo "🔄 Step 2: 启用 IP 转发..."

# IPv4 转发
sysctl -w net.ipv4.ip_forward=1 > /dev/null
if ! grep -q "^net.ipv4.ip_forward = 1" /etc/sysctl.conf; then
    echo "net.ipv4.ip_forward = 1" >> /etc/sysctl.conf
fi

# IPv6 转发
sysctl -w net.ipv6.conf.all.forwarding=1 > /dev/null
if ! grep -q "^net.ipv6.conf.all.forwarding = 1" /etc/sysctl.conf; then
    echo "net.ipv6.conf.all.forwarding = 1" >> /etc/sysctl.conf
fi

# 应用配置
sysctl -p > /dev/null

echo "✅ IP 转发已启用"
echo "  - IPv4: $(sysctl -n net.ipv4.ip_forward)"
echo "  - IPv6: $(sysctl -n net.ipv6.conf.all.forwarding)"

echo

# 3. 启动 tailscaled 服务
echo "🚀 Step 3: 启动 Tailscale 服务..."
systemctl restart tailscaled
systemctl enable tailscaled > /dev/null
echo "✅ Tailscale 服务已启动"

echo

# 4. 检查现有登入状态
echo "🔐 Step 4: 检查登入状态..."
if sudo tailscale status &> /dev/null && sudo tailscale status | grep -q "100\."; then
    echo "✅ 已登入 Tailscale"
    echo
    echo "现有设备："
    sudo tailscale status | head -5
else
    echo "⚠️  未登入，执行登入..."
    echo
    tailscale up
    
    # 等待用户登入
    echo
    echo "📱 请在上面的 URL 中登入，然后返回这里按 Enter 继续..."
    read -p "按 Enter 继续: "
fi

echo

# 5. 配置为 exit node
echo "🌐 Step 5: 配置为 Exit Node..."
tailscale set --advertise-exit-node
echo "✅ Exit Node 已配置"

echo

# 6. 显示设备信息
echo "📊 Step 6: 设备信息"
echo
echo "你的设备状态："
tailscale status | head -3
echo

DEVICE_IP=$(tailscale status | head -1 | awk '{print $1}')
DEVICE_NAME=$(tailscale status | head -1 | awk '{print $2}')

echo "╔════════════════════════════════════════════════╗"
echo "║         ✅ 设置完成！                          ║"
echo "╚════════════════════════════════════════════════╝"
echo
echo "📌 重要信息："
echo "  设备 IP:    $DEVICE_IP"
echo "  设备名称:   $DEVICE_NAME"
echo
echo "🔧 后续步骤："
echo "  1. 访问 https://login.tailscale.com/"
echo "  2. 找到这台设备 ($DEVICE_NAME)"
echo "  3. 在 'Exit Node' 设置中批准它"
echo
echo "📱 其他设备使用本 exit node:"
echo "  macOS/Linux:  sudo tailscale set --exit-node=$DEVICE_IP"
echo "  Windows:      tailscale set --exit-node=$DEVICE_IP"
echo "  移动设备:     在 Tailscale 应用中选择 Exit Node"
echo

echo "🎉 所有步骤已完成！"
