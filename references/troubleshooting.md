# Troubleshooting - Tailscale Exit Node

## 常见问题及解决方案

### 🔴 设备无法连接到 exit node

**症状：** 设置了 exit node，但其他设备仍无法通过它上网。

**检查清单：**

1. **验证 IP 转发已启用**
   ```bash
   sysctl net.ipv4.ip_forward
   sysctl net.ipv6.conf.all.forwarding
   ```
   两个值都应该是 `1`。如果不是，重新运行：
   ```bash
   sudo sysctl -w net.ipv4.ip_forward=1
   sudo sysctl -w net.ipv6.conf.all.forwarding=1
   sudo sysctl -p
   ```

2. **验证 exit node 已在 Tailscale 管理后台批准**
   - 访问 https://login.tailscale.com/
   - 进入"Machines"或设备列表
   - 找到这台设备，确保 Exit Node 列中显示"✓"或"enabled"

3. **验证客户端已正确设置**
   - 在客户端运行 `tailscale status`，确保显示正确的 exit node

4. **检查防火墙**
   ```bash
   # 查看是否有 ufw 或其他防火墙限制
   sudo ufw status
   # 通常 Tailscale 自动处理路由，无需额外防火墙规则
   ```

---

### 🔴 收到错误：`Permission denied` 或 `sudo required`

**症状：** 运行 `tailscale` 命令时收到权限错误。

**解决方案：**

所有 Tailscale 命令都需要 sudo：
```bash
sudo tailscale up
sudo tailscale set --advertise-exit-node
sudo tailscale status
```

或者将当前用户加入 tailscale 组（仅在某些发行版上可用）：
```bash
sudo usermod -a -G tailscale $USER
# 然后重新登入 shell
```

---

### 🔴 Exit Node 在管理后台显示为 offline

**症状：** 设备连接到 Tailscale，但在管理后台显示为 offline。

**解决方案：**

1. **检查 tailscaled 服务是否运行**
   ```bash
   sudo systemctl status tailscaled
   ```
   如果不是 `active (running)`，运行：
   ```bash
   sudo systemctl restart tailscaled
   ```

2. **检查网络连接**
   ```bash
   ping 1.1.1.1
   curl -I https://login.tailscale.com/
   ```
   确保设备能访问互联网。

3. **查看 Tailscale 日志**
   ```bash
   sudo journalctl -u tailscaled -f
   ```
   寻找错误信息。

---

### 🔴 流量不通过 exit node 路由

**症状：** 设置了 exit node，但 IP 地址仍是本地的。

**解决方案：**

1. **验证客户端设置**
   ```bash
   # 在客户端上运行
   sudo tailscale status
   ```
   查看是否列出了 exit node。

2. **在客户端上设置 exit node**
   ```bash
   # 获取 exit node 的 IP（例如 100.xx.xx.xx）
   sudo tailscale set --exit-node=100.xx.xx.xx
   
   # 验证设置
   sudo tailscale status
   ```

3. **检查网络路由**
   ```bash
   ip route | grep 100.
   ```
   应该看到指向 Tailscale 的路由。

---

### 🔴 `tailscale set --advertise-exit-node` 失败

**症状：** 命令执行但没有输出，或返回错误。

**解决方案：**

1. **确保已登入**
   ```bash
   sudo tailscale status
   ```
   应该显示设备的 Tailscale IP（100.x.x.x）。

2. **重新登入**
   ```bash
   sudo tailscale logout
   sudo tailscale up
   # 在浏览器中完成登入
   ```

3. **检查 tailscaled 日志**
   ```bash
   sudo journalctl -u tailscaled -n 50
   ```

---

### 🔴 IPv6 转发无法启用

**症状：** `sysctl -w net.ipv6.conf.all.forwarding=1` 失败。

**原因：** 某些系统或容器环境可能不支持 IPv6。

**解决方案：**

1. **检查 IPv6 状态**
   ```bash
   cat /proc/sys/net/ipv6/conf/all/disable_ipv6
   ```
   如果输出 `1`，IPv6 被禁用（这是可以的，IPv4 转发就足够了）。

2. **强制启用 IPv6（可选）**
   ```bash
   sudo sysctl -w net.ipv6.conf.all.disable_ipv6=0
   sudo sysctl -w net.ipv6.conf.all.forwarding=1
   sudo sysctl -p
   ```

---

### 🟡 Tailscale 在重启后断开连接

**症状：** 重启系统后，Tailscale 离线。

**解决方案：**

确保 tailscaled 服务在启动时自动启用：
```bash
sudo systemctl enable tailscaled
sudo systemctl start tailscaled

# 验证
sudo systemctl status tailscaled
```

重启后检查：
```bash
sudo tailscale status
```

如果仍然离线，可能需要重新登入：
```bash
sudo tailscale logout
sudo tailscale up
```

---

### 🟡 Exit Node 选项不可用（灰显）

**症状：** 在 Tailscale 管理后台中，exit node 选项被禁用。

**原因：** 
- 通常是因为 IP 转发未启用
- 或设备未正确配置 `--advertise-exit-node`

**解决方案：**

1. 重新运行设置脚本，确保 IP 转发已启用
2. 执行 `sudo tailscale set --advertise-exit-node`
3. 等待 1-2 分钟让 Tailscale 同步
4. 刷新管理后台页面

---

### 📊 诊断命令

使用这些命令快速诊断问题：

```bash
# 检查 Tailscale 状态
sudo tailscale status

# 检查 IP 转发
sysctl net.ipv4.ip_forward net.ipv6.conf.all.forwarding

# 检查 tailscaled 服务
sudo systemctl status tailscaled

# 查看最近的日志
sudo journalctl -u tailscaled -n 30

# 测试网络连接
ping 1.1.1.1
curl -I https://login.tailscale.com/

# 验证 exit node 配置
sudo tailscale status | grep -i exit
```

---

## 联系支持

如果问题仍未解决，可以：

1. 访问 [Tailscale 文档](https://tailscale.com/kb/)
2. 查阅 [Tailscale 社区论坛](https://github.com/tailscale/tailscale/discussions)
3. 提交 issue 到 [Tailscale GitHub](https://github.com/tailscale/tailscale)
