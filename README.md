# SSHRD checkm8 设备工具箱

本项目由 **SwiftUI** 编写，支持 **Apple Silicon（arm64）** 与 **Intel（x86_64）** 架构，最低系统要求为 **macOS 12.0**。

本项目基于 [iPh0ne4s/SSHRD_Script](https://github.com/iPh0ne4s/SSHRD_Script) 的 SSHRD_Script 501 版本开发，并通过图形界面整合设备维护功能。

## 更新日志
2026/12/28
- 同步 SSHRD_Script 505 实用工具：移除 Setup.app、禁用温控 (Thermalmonitord)、移除 iCloud 账户、跳过激活向导、同步设备时间、清除 NVRAM
- 新增隐藏与恢复「软件更新」入口（修改 `General.plist`，自动双备份至设备端与 `userdata/general_plist/<系统版本>/`）
- 新增隐藏与恢复「抹掉所有内容和设置」入口（修改 `Reset.plist`，移除 `fullErase` 及 `PSGroupCell`，自动双备份至设备端与 `userdata/reset_plist/<系统版本>/`）
- 支持备份自动同步至桌面 `SSHRD_Backups/`

2026/11/26
- 重构gui页面
- 修复大量bug
- 新增部分功能

2026/9/16
- 更新项目为 SSHRD_Script 501 版本，修复高系统ipad无法生成ibss/ibec的问题，修复iOS15和17使用ioreg获取序列号会panic的问题
- 新增正常模式的关机与重启选项
- 修改了通过Openssh备份激活文件的命名方式
- 修复部分bug

2026/8/31
- 更新项目为 SSHRD_Script 500 版本，修改了sshrd.sh和ssh.tar.gz
- 新增功能：OpenSSH插件注入，通过OpenSSH备份激活文件与还原激活文件
- 修复英文映射不完全
- 修复部分bug

## 功能说明

### 正常模式可用

设备保持正常模式并已越狱、安装相应服务时，可以使用：

- **OpenSSH**：通过 USB 转发连接设备 SSH，默认端口为 `2222`。
- **Hacktivate**：使用 OpenSSH 完成支持系统的伪激活操作。
- --backup-activation-openssh:通过 OpenSSH 完成激活文件的备份。
- --restore-activation-openssh:通过 OpenSSH 完成激活文件的还原。

### 需要 SSH Ramdisk

以下功能需要先制作并启动 SSH Ramdisk，设备进入 Ramdisk SSH 环境后再使用：

- 激活文件备份与还原
- FactoryData 提取与还原
- 磁盘分区 Dump / Restore
- NAND 全盘镜像与还原
- SHSH Blob 提取
- TrollStore 安装
- kok3shi9越狱 注入
- Openssh 注入
- 移除 Setup.app
- 隐藏/恢复「软件更新」入口（`General.plist`）与「抹掉所有内容和设置」入口（`Reset.plist`）
- 禁用温控 (Thermalmonitord)
- 移除 iCloud 账户
- 跳过激活向导
- 同步设备时间 / 清除 NVRAM


## 项目改动与整合

本项目在上游 SSHRD_Script 的基础上完成了以下工作：

- FactoryData 相关功能
- kok3shi9 越狱工具注入流程整合
- OpenSSH 连接
- Hacktivate伪激活
- SwiftUI 图形界面
- OpenSSH 注入
- OpenSSH 提取/还原激活文件


## 鸣谢

- [Nathan / verygenericname](https://github.com/verygenericname)：原始 [SSHRD_Script](https://github.com/verygenericname/SSHRD_Script) 及相关工具链；
- [iPh0ne4s / Setup.app](https://github.com/iPh0ne4s)：[SSHRD_Script](https://github.com/iPh0ne4s/SSHRD_Script) 改版与 SSHRD_Script 501 基础；
- [LukeZGD](https://github.com/LukeZGD)：[Legacy-iOS-Kit](https://github.com/LukeZGD/Legacy-iOS-Kit)、OpenSSH 和设备处理相关参考；
- [libimobiledevice](https://github.com/libimobiledevice)：ideviceinfo、afcclient、idevicediagnostics 等设备工具；
- [OpenSSL](https://github.com/openssl)：内置工具使用的加密库；
- [kok3shidoll](https://github.com/kok3shidoll)：[kok3shi9](https://github.com/kok3shidoll/kok3shi9) 越狱工具；
- [0x7ff](https://github.com/0x7ff)：[gaster](https://github.com/0x7ff/gaster) 与 checkm8 相关工具；
- [dayt0n](https://github.com/dayt0n)：[kairos](https://github.com/dayt0n/kairos)；
- [tihmstar](https://github.com/tihmstar)：[img4tool](https://github.com/tihmstar/img4tool)、iBoot64Patcher、pzb；
- [xerub](https://github.com/xerub)：[img4](https://github.com/xerub/img4)；
- [axi0mX](https://github.com/axi0mX)：[ipwndfu](https://github.com/axi0mX/ipwndfu) 与 checkm8 漏洞利用研究。

如果对你有帮助，请给一个Star！万分感谢！
本项目兴趣使然，Enjoy it
