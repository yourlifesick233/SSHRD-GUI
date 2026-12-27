import SwiftUI
import AppKit
import Darwin

final class LanguageManager: ObservableObject {
    @Published var language: String {
        didSet { UserDefaults.standard.set(language, forKey: "AppLanguage") }
    }

    init() {
        language = UserDefaults.standard.string(forKey: "AppLanguage") ?? "zh"
    }

    var isEnglish: Bool { language == "en" }

    static var isEnglish: Bool {
        UserDefaults.standard.string(forKey: "AppLanguage") == "en"
    }

    func tr(_ zh: String) -> String {
        isEnglish ? (Self.en[zh] ?? zh) : zh
    }

    static func tr(_ zh: String) -> String {
        isEnglish ? (en[zh] ?? zh) : zh
    }

    static let en: [String: String] = [
        "设备状态": "DEVICE STATUS",
        "等待设备与指令": "Waiting for a device or command",
        "正在执行指令": "Command in progress",
        "SSHRD checkm8设备工具箱": "SSHRD checkm8 Device Toolbox",
        "基于Nathan的SSHRD_Script制作": "Based on Nathan's SSHRD_Script",
        "关于": "About",
        "设备信息": "Device Info",
        "工具箱": "Toolbox",
        "核心工具": "Core Tools",
        "基础与引导指令": "Basic & Boot",
        "连接 SSH": "Connect SSH",
        "OpenSSH": "OpenSSH",
        "注入 OpenSSH": "Inject OpenSSH",
        "Hacktivate 伪激活（需要openssh）": "Hacktivate (requires openssh)",
        "退出恢复模式": "Exit Recovery Mode",
        "重启设备": "Restart Device",
        "抹掉设备(ios9+)": "Erase Device (iOS 9+)",
        "激活文件管理": "Activation Files",
        "激活文件备份/还原": "Backup / Restore Activation",
        "备份激活文件": "Backup Activation",
        "还原激活文件": "Restore Activation",
        "备份激活文件 (OpenSSH)": "Backup Activation (OpenSSH)",
        "还原激活文件 (OpenSSH)": "Restore Activation (OpenSSH)",
        "备份激活文件 (HFS)": "Backup Activation (HFS)",
        "还原激活文件 (HFS)": "Restore Activation (HFS)",
        "FactoryData 管理": "FactoryData Management",
        "提取 FactoryData": "Extract FactoryData",
        "还原 FactoryData(HFS)": "Restore FactoryData (HFS)",
        "备份/恢复": "Backup / Restore",
        "磁盘分区 Dump / Restore": "Partition Dump / Restore",
        "NAND 全盘镜像 (过程较慢)": "NAND Full-Disk Image (slow)",
        "Dump NAND 全盘": "Dump Full NAND",
        "Restore NAND 全盘": "Restore Full NAND",
        "SHSH 管理": "SHSH Management",
        "高级 & 实用": "Advanced & Utilities",
        "实用功能": "Utilities",
        "破解锁屏密码": "Brute-force Passcode",
        "安装 TrollStore": "Install TrollStore",
        "清理缓存": "Clean Cache",
        "内置越狱工具": "Bundled Jailbreak",
        "是 (y)": "Yes (y)",
        "否 (n)": "No (n)",
        "确认 (yes)": "Confirm (yes)",
        "取消": "Cancel",
        "停止": "Stop",
        "继续": "Continue",
        "确定": "OK",
        "无法启动脚本，请查看控制台输出。": "Could not launch the script. Check the console output.",
        "脚本执行失败，请查看控制台输出。": "The script failed. Check the console output.",
        "找不到内置的 sshrd.sh 文件。": "Could not find the bundled sshrd.sh script.",
        "找不到内置的 idevicediagnostics 工具。": "Could not find the bundled idevicediagnostics tool.",
        "操作成功": "Operation Succeeded",
        "操作失败": "Operation Failed",
        "操作已停止": "Operation Stopped",
        "操作已取消": "Operation Cancelled",
        "已停止当前操作：「%@」。": "Stopped current operation: \"%@\".",
        "已取消当前操作：「%@」。": "Cancelled current operation: \"%@\".",
        "%@ 成功": "%@ Succeeded",
        "%@ 失败": "%@ Failed",
        "%@ 已启动": "%@ Launched",
        "操作已完成。": "The operation completed successfully.",
        "请查看控制台输出获取详细信息。": "Check the console output for details.",
        "退出状态码：%d": "Exit status: %d",
        "未检测到 /mnt1/.cydia_no_stash，请先完成越狱后再注入 OpenSSH。": "The /mnt1/.cydia_no_stash marker was not found. Jailbreak the device before injecting OpenSSH.",
        "OpenSSH 已成功注入设备。": "OpenSSH has been injected into the device.",
        "Hacktivate 伪激活已完成。": "Hacktivation completed successfully.",
        "已发送退出恢复模式指令，设备将正常启动。": "Exit recovery command sent. The device will boot normally.",
        "重启指令已发送，设备正在重启。": "Reboot command sent. The device is restarting.",
        "关机指令已发送，设备正在关机。": "Shutdown command sent. The device is shutting down.",
        "抹掉指令已写入设备 NVRAM，重启后将抹掉所有数据。": "Erase command written to NVRAM. All data will be erased after reboot.",
        "确认抹掉设备？": "Erase Device?",
        "此操作将抹掉设备上的所有数据，且无法撤销。是否继续？": "This will erase all data on the device and cannot be undone. Continue?",
        "确认恢复分区镜像？": "Restore Partition Image?",
        "此操作将把镜像直接写入设备存储分区，可能覆盖现有数据。是否继续？": "This will overwrite the target partition on the device with the backup image. Continue?",
        "确认恢复 NAND 全盘镜像？": "Restore Full NAND Image?",
        "此操作将覆盖整个设备 NAND 存储，过程耗时且不可撤销。是否继续？": "This will overwrite the entire device NAND storage. This is slow and irreversible. Continue?",
        "Ramdisk 引导指令已发送，等待设备屏幕出现文字后即可连接 SSH。": "Ramdisk boot commands sent. Wait for text on screen, then connect via SSH.",
        "iOS %@ Ramdisk 已制作完成，现在可以点击 Boot Ramdisk 引导设备。": "Ramdisk for iOS %@ has been built. Click Boot Ramdisk to boot the device.",
        "iOS 版本格式无效，请输入如 10.0.1 或 15.6 的版本号。": "Invalid iOS version format. Enter a version like 10.0.1 or 15.6.",
        "临时文件与缓存已清理完成。": "Temporary files and caches have been cleaned.",
        "越狱已完成，Cydia 将出现在主屏幕上。": "Jailbreak completed. Cydia should now appear on your device.",
        "越狱文件已安装": "Jailbreak Files Installed",
        "越狱文件已写入设备，已跳过重启。请重启设备后再次运行此功能以完成越狱。": "Jailbreak files are installed but reboot was skipped. Reboot and run this again to finish.",
        "kok3shi9 仅支持 iOS 9.2 - 9.3.4。": "kok3shi9 only supports iOS 9.2 - 9.3.4.",
        "破解锁屏密码仅支持 iOS 7 - 8。": "Passcode brute-force is only supported on iOS 7 - 8.",
        "设备现在已启用无限次密码尝试。": "Unlimited passcode attempts are now enabled on the device.",
        "TrollStore 安装流程已执行完成。": "TrollStore installation completed.",
        "激活文件已成功还原到设备。": "Activation files have been restored to the device.",
        "FactoryData 已成功还原到设备。": "FactoryData has been restored to the device.",
        "磁盘镜像已成功还原到设备。": "Disk image has been restored to the device.",
        "激活文件已移至设备 /private/var/mobile/Media，请在正常模式下导出。": "Activation files were moved to /private/var/mobile/Media on the device and can be exported in normal mode.",
        "脚本已结束，但未找到有效的备份文件或同步到桌面失败，请查看控制台输出。": "The script finished, but no valid backup files were found or syncing to Desktop failed. Check the console output.",
        "已在 macOS 终端中启动：./sshrd.sh %@": "Started in macOS Terminal: ./sshrd.sh %@",
        "无法唤起终端，请检查系统自动化权限设置。": "Could not launch Terminal. Check macOS Automation permissions.",
        "操作超时，请检查设备连接状态。": "Operation timed out. Check the device connection.",
        "读取设备信息成功": "Device Info Read Succeeded",
        "读取设备信息部分成功": "Device Info Partially Read",
        "读取设备信息失败": "Device Info Read Failed",
        "已读取设备：%@": "Detected device: %@",
        "输入 iOS 版本生成 Ramdisk": "Enter iOS version to build ramdisk",
        "💡 iOS 7-9 → 使用 10.0.1  |  iOS 10+ → 使用本机版本": "💡 iOS 7-9 → use 10.0.1  |  iOS 10+ → use the device version",
        "制作 Ramdisk": "Build Ramdisk",
        "设备信息读取": "Device Info",
        "通过 ideviceinfo 读取连接设备的信息（正常模式）": "Reads device info via ideviceinfo (normal mode)",
        "刷新": "Refresh",
        "关机": "Shut Down",
        "正在读取设备信息…": "Reading device info…",
        "暂无设备信息": "No device info",
        "连接设备后自动刷新（也可点「刷新」）": "Auto-refreshes when a device is connected (or tap Refresh)",
        "终端实时输出面板": "Console (real-time output)",
        "清空控制台": "Clear",
        "> 等待指令中...": "> Waiting for command...",
        "尚未读取": "Not read yet",
        "未知": "Unknown",
        "未知型号": "Unknown Model",
        "已激活 ✅": "Activated ✅",
        "未激活 ⚠️": "Not activated ⚠️",
        "未找到 ideviceinfo，请先安装 libimobiledevice": "ideviceinfo not found. Install libimobiledevice first",
        "未检测到设备，请连接设备并信任此电脑（恢复/DFU 模式无法读取）": "No device detected. Connect a device and trust this computer (cannot read in recovery/DFU)",
        "读取成功": "Read OK",
        "部分字段未读到：请在设备上点击「信任此电脑」后重新刷新": "Some fields unavailable: tap Trust on the device and refresh",
        "激活状态": "Activation State",
        "设备名称": "Device Name",
        "设备型号": "Model",
        "型号名称": "Model Name",
        "硬件型号": "Hardware Model",
        "型号号码": "Model Number",
        "系统版本": "iOS Version",
        "构建版本": "Build",
        "SN 序列号": "Serial Number",
        "ECID": "ECID",
        "UDID": "UDID",
        "芯片架构": "CPU Architecture",
        "未检测到设备": "No Device",
        "正常模式": "Normal Mode",
        "恢复模式": "Recovery Mode",
        "DFU模式": "DFU Mode",
        "PwnDFU模式": "PwnDFU Mode",
        "T2 PwnDFU模式": "T2 PwnDFU Mode",
        "PongoOS模式": "PongoOS Mode",
        "Ramdisk模式": "Ramdisk Mode",
        "Apple USB设备": "Apple USB Device",
        "SSH就绪": "SSH Ready",
        "关于 SSHRD": "About SSHRD",
        "关闭": "Close",
        "致谢": "Credits",
        "感谢以下开发者对本软件的支持": "Thanks to all the developers who made this possible",
        "SSHRD_Script 原作者": "Original author of SSHRD_Script",
        "SSHRD_Script 改版作者，提供大量思路与技术支持": "SSHRD_Script fork author, ideas & tech support",
        "Legacy-iOS-Kit：OpenSSH / 设备信息参考": "Legacy-iOS-Kit: OpenSSH / device info reference",
        "内置 ideviceinfo / afcclient / idevicediagnostics": "Bundled ideviceinfo / afcclient / idevicediagnostics",
        "内置工具静态链接的加密库": "Crypto lib statically linked into bundled tools",
        "kok3shi9 越狱 (iOS 9.2 - 9.3.4)": "kok3shi9 jailbreak (iOS 9.2 - 9.3.4)",
        "gaster：checkm8 利用工具": "gaster: checkm8 exploit tool",
        "kairos：64 位引导镜像补丁工具": "kairos: 64-bit boot image patcher",
        "img4tool / iBoot64Patcher / pzb": "img4tool / iBoot64Patcher / pzb",
        "img4 工具": "img4 tool",
        "checkm8 / ipwndfu 漏洞利用": "checkm8 / ipwndfu exploit",
        "本软件基于 SSHRD_Script 项目开发": "This app is based on the SSHRD_Script project",
        "仅供学习和研究使用": "For learning and research only",
        "SSH 密码": "SSH Password",
        "请输入设备的 SSH 密码": "Enter the device's SSH password",
        "使用默认密码？": "Use the default password?",
        "是否使用默认密码 alpine？\n选「否」会再弹出密码输入框。": "Use the default password alpine?\nChoosing No will ask for a password.",
        "是否继续？": "Continue?",
        "确认安装 kok3shi9 越狱？": "Install the kok3shi9 jailbreak?",
        "是否重启设备？": "Restart the device?",
        "是否现在重启设备以生效？": "Restart now to apply changes?",
        "越狱文件已安装完成。是否现在重启设备以继续？": "Jailbreak files are installed. Restart now to continue?",
        "确认关机？": "Shut down the device?",
        "确认重启设备？": "Restart the device?",
        "继续确认": "Confirm to Continue",
        "点击「继续」执行下一步，或点击「取消」中止操作。": "Click Continue to proceed, or Cancel to abort.",
        "TrollStore 兼容性提示": "TrollStore Compatibility Notice",
        "TrollStore 仅支持 iOS 14.0-16.6.1、16.7 (20H18) 和 17.0。是否继续？": "TrollStore only supports iOS 14.0-16.6.1, 16.7 (20H18), and 17.0. Continue?",
        "破解锁屏密码兼容性提示": "Passcode Brute-force Notice",
        "破解锁屏密码仅支持 iOS 7-8。是否继续？": "Passcode brute-force only supports iOS 7-8. Continue?",
        "覆盖备份确认": "Overwrite Existing Backup",
        "检测到已有激活文件备份，继续操作将覆盖原有备份。是否继续？": "Existing activation backup files were found and will be overwritten. Continue?",
        "iOS 16+ SHSH 提示": "iOS 16+ SHSH Notice",
        "iOS 16.0+ 设备建议使用 Legacy iOS Kit 导出完整 SHSH。是否仍继续导出？": "For iOS 16.0+, Legacy iOS Kit is recommended for fully usable SHSH blobs. Continue anyway?",
        "iOS 7.0-8.2 兼容性提示": "iOS 7.0-8.2 Notice",
        "64 位 iOS 7.0-8.2 无法通过 Ramdisk 还原 activation_record.plist（会导致白苹果），仅能处理其余激活文件。是否继续？": "On 64-bit iOS 7.0-8.2, activation_record.plist cannot be restored via SSH ramdisk (causes bootloop). Continue?",
        "iOS 9.3.x 兼容性提示": "iOS 9.3.x Notice",
        "iOS 9.3.x 不会直接识别还原的 activation_record.plist，后续需要配合 Hacktivate 使用。是否继续？": "On iOS 9.3.x, activation_record.plist won't be recognized directly and requires Hacktivate later. Continue?",
        "Ramdisk 版本回退提示": "Ramdisk Fallback Notice",
        "当前机型所选版本无法直接修补引导，脚本将自动改用兼容版本制作 Ramdisk。是否继续？": "The selected iOS version cannot be patched directly for this model; a compatible version will be used automatically. Continue?",
        "Hacktivate 已完成。是否现在重启设备以使更改生效？": "Hacktivate is complete. Restart now to apply the changes?",
        "确认设备状态": "Confirm Device State",
        "设备是否已回到锁屏/主屏幕？\n确认后继续完成越狱。": "Is the device back at the lock/home screen?\nConfirm to continue the jailbreak.",
        "按回车返回": "Press Enter to Return",
        "当前系统版本不受支持，点击继续返回。": "The current iOS version is unsupported. Click Continue to go back.",
        "输入 iOS 版本": "Enter iOS Version",
        "请输入 iOS 版本号": "Please enter the iOS version number",
        "需要确认": "Confirmation Needed",
        "请选择是或否": "Please choose yes or no",
        "备份文件已保存到您的桌面：\n%@": "Backup saved to your desktop:\n%@",
        "在 Finder 中查看": "Show in Finder",
        "备份在桌面的文件": "Desktop Backups",
        "用户数据": "User Data",
        "阻止爱思助手": "Block i4Tools",
        "阻止 Finder 弹窗": "Block Finder Popup",
        "系统维护 & OTA/还原": "OTA & Reset Utilities",
        "移除 Setup.app": "Remove Setup.app",
        "确认移除 Setup.app？": "Remove Setup.app?",
        "仅适用于 Hello 界面设备；iOS 10+ 会触发抹掉，iOS 11.3+ 会重命名系统快照为 orig-fs。是否继续？": "Only for Hello screen devices. On iOS 10+ this erases the device, and on iOS 11.3+ renames the system snapshot to orig-fs. Continue?",
        "隐藏软件更新入口": "Hide OTA Entry",
        "恢复软件更新入口": "Restore OTA Entry",
        "隐藏抹掉入口": "Hide Reset Entry",
        "恢复抹掉入口": "Restore Reset Entry",
        "杂项工具": "Miscellaneous",
        "禁用温控 (Thermalmonitord)": "Disable Thermalmonitord",
        "移除 iCloud 账户": "Remove iCloud Account",
        "确认移除 iCloud 账户？": "Remove iCloud Account?",
        "将删除设备上的 /mnt2/mobile/Library/Accounts 目录，无法撤销。是否继续？": "This deletes /mnt2/mobile/Library/Accounts on the device and cannot be undone. Continue?",
        "跳过激活向导": "Skip Setup Steps",
        "同步设备时间": "Update Device Time",
        "清除 NVRAM": "Clear NVRAM",
        "确认清除 NVRAM？": "Clear NVRAM?",
        "将执行 /usr/sbin/nvram -c 清除所有 NVRAM 变量。是否继续？": "This runs /usr/sbin/nvram -c and clears all NVRAM variables. Continue?",
    ]
}

struct ConsoleTextView: NSViewRepresentable {
    @Binding var text: String
    let placeholder: String

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = true
        scrollView.backgroundColor = .white
        scrollView.translatesAutoresizingMaskIntoConstraints = false

        let textView = NSTextView()
        textView.isEditable = false
        textView.isSelectable = true
        textView.backgroundColor = .white
        textView.textColor = .textColor
        textView.font = NSFont.monospacedSystemFont(ofSize: 11, weight: .regular)
        textView.string = text.isEmpty ? placeholder : text
        textView.autoresizingMask = [.width]
        textView.isHorizontallyResizable = false
        textView.textContainer?.containerSize = NSSize(width: scrollView.bounds.width, height: CGFloat.greatestFiniteMagnitude)
        textView.textContainer?.widthTracksTextView = true
        textView.textContainerInset = NSSize(width: 10, height: 10)

        scrollView.documentView = textView
        return scrollView
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        guard let textView = nsView.documentView as? NSTextView else { return }
        let newText = text.isEmpty ? placeholder : text
        guard textView.string != newText else { return }

        if newText.hasPrefix(textView.string), newText.count > textView.string.count {
            let start = textView.string.endIndex
            let appended = String(newText[start...])
            textView.textStorage?.append(NSAttributedString(
                string: appended,
                attributes: [
                    .foregroundColor: NSColor.textColor,
                    .font: NSFont.monospacedSystemFont(ofSize: 11, weight: .regular)
                ]
            ))
        } else {
            textView.string = newText
        }
        textView.scrollRangeToVisible(NSRange(location: textView.string.count, length: 0))
    }
}

private struct ToolAction: Identifiable {
    var id: String { arg + title }
    let title: String
    let icon: String
    let color: Color
    let arg: String
    var syncTarget: String? = nil
    var openInTerminal: Bool = false
    var localAction: String? = nil
    var confirmationTitle: String? = nil
    var confirmationMessage: String? = nil
}

private struct ToolSection: Identifiable {
    var id: String { title }
    let title: String
    let tools: [ToolAction]
}

struct ContentView: View {
    @StateObject private var runner = ScriptRunner()
    @StateObject private var lang = LanguageManager()
    @State private var iosVersion: String = ""
    @State private var selectedTab: Int = 0
    @State private var userInput: String = ""
    @State private var showAbout: Bool = false
    @AppStorage("sshrd.blockAisiAssistant") private var blockAisiAssistant = false
    @AppStorage("sshrd.blockFinder") private var blockFinder = false
    @StateObject private var deviceInfoReader = DeviceInfoReader()
    @State private var selectedToolCategory: Int = 0
    @State private var isNavigatingForward: Bool = true
    @State private var trafficLightsHovering: Bool = false
    @State private var refreshRotation: Double = 0
    @State private var aboutHovering: Bool = false
    @Namespace private var sidebarNamespace
    private let deviceInfoTabIndex = 0
    private let toolboxTabIndex = 1

    private var currentNavIndex: Int {
        selectedTab == deviceInfoTabIndex ? 0 : (1 + selectedToolCategory)
    }

    private var directionalPageTransition: AnyTransition {
        AnyTransition.asymmetric(
            insertion: .opacity.combined(with: .offset(y: isNavigatingForward ? 14 : -14)),
            removal: .opacity.combined(with: .offset(y: isNavigatingForward ? -8 : 8))
        )
    }

    private func selectNavigation(tab: Int, category: Int? = nil) {
        let targetIndex = tab == deviceInfoTabIndex ? 0 : (1 + (category ?? selectedToolCategory))
        guard targetIndex != currentNavIndex else { return }
        isNavigatingForward = targetIndex >= currentNavIndex
        withAnimation(AppMotion.navSpring) {
            if let category {
                selectedToolCategory = category
            }
            selectedTab = tab
        }
    }

    private var tabs: [(title: String, sections: [ToolSection])] { [
        (lang.tr("核心工具"), [
            ToolSection(title: lang.tr("基础与引导指令"), tools: [
                ToolAction(title: lang.tr("连接 SSH"), icon: "terminal.fill", color: .purple, arg: "ssh", openInTerminal: true),
                ToolAction(title: lang.tr("OpenSSH"), icon: "cable.connector", color: .teal, arg: "openssh", openInTerminal: true),
                ToolAction(title: lang.tr("注入 OpenSSH"), icon: "shippingbox.fill", color: .orange, arg: "--inject-openssh"),
                ToolAction(title: lang.tr("Hacktivate 伪激活（需要openssh）"), icon: "bolt.shield.fill", color: .orange, arg: "hacktivate"),
                ToolAction(title: lang.tr("退出恢复模式"), icon: "arrow.triangle.pull", color: .yellow, arg: "--exit-recovery"),
                ToolAction(title: lang.tr("重启设备"), icon: "restart.circle.fill", color: .indigo, arg: "reboot"),
                ToolAction(
                    title: lang.tr("抹掉设备(ios9+)"),
                    icon: "exclamationmark.triangle.fill",
                    color: .red,
                    arg: "reset",
                    confirmationTitle: lang.tr("确认抹掉设备？"),
                    confirmationMessage: lang.tr("此操作将抹掉设备上的所有数据，且无法撤销。是否继续？")
                ),
            ])
        ]),
        (lang.tr("激活文件管理"), [
            ToolSection(title: lang.tr("激活文件备份/还原"), tools: [
                ToolAction(title: lang.tr("备份激活文件"), icon: "arrow.down.doc.fill", color: .green, arg: "--backup-activation", syncTarget: "activation_records"),
                ToolAction(title: lang.tr("还原激活文件"), icon: "arrow.up.doc.fill", color: .blue, arg: "--restore-activation"),
                ToolAction(title: lang.tr("备份激活文件 (OpenSSH)"), icon: "arrow.down.circle.fill", color: .teal, arg: "--backup-activation-openssh", syncTarget: "activation_records"),
                ToolAction(title: lang.tr("还原激活文件 (OpenSSH)"), icon: "arrow.up.circle.fill", color: .orange, arg: "--restore-activation-openssh"),
                ToolAction(title: lang.tr("备份激活文件 (HFS)"), icon: "arrow.down.doc", color: .mint, arg: "--backup-activation-hfs", syncTarget: "activation_records"),
                ToolAction(title: lang.tr("还原激活文件 (HFS)"), icon: "arrow.up.doc", color: .cyan, arg: "--restore-activation-hfs"),
            ]),
            ToolSection(title: lang.tr("FactoryData 管理"), tools: [
                ToolAction(title: lang.tr("提取 FactoryData"), icon: "tray.and.arrow.down.fill", color: .brown, arg: "--dump-factorydata", syncTarget: "factorydata"),
                ToolAction(title: lang.tr("还原 FactoryData(HFS)"), icon: "tray.and.arrow.up.fill", color: .gray, arg: "--restore-factorydata-hfs"),
            ])
        ]),
        (lang.tr("备份/恢复"), [
            ToolSection(title: lang.tr("磁盘分区 Dump / Restore"), tools: [
                ToolAction(title: "Dump disk0s1s1", icon: "internaldrive.fill", color: .blue, arg: "--dump-disk0s1s1", syncTarget: "disk"),
                ToolAction(
                    title: "Restore disk0s1s1",
                    icon: "internaldrive",
                    color: .blue,
                    arg: "--restore-disk0s1s1",
                    confirmationTitle: lang.tr("确认恢复分区镜像？"),
                    confirmationMessage: lang.tr("此操作将把镜像直接写入设备存储分区，可能覆盖现有数据。是否继续？")
                ),
                ToolAction(title: "Dump disk0s1s2", icon: "internaldrive.fill", color: .purple, arg: "--dump-disk0s1s2", syncTarget: "disk"),
                ToolAction(
                    title: "Restore disk0s1s2",
                    icon: "internaldrive",
                    color: .purple,
                    arg: "--restore-disk0s1s2",
                    confirmationTitle: lang.tr("确认恢复分区镜像？"),
                    confirmationMessage: lang.tr("此操作将把镜像直接写入设备存储分区，可能覆盖现有数据。是否继续？")
                ),
            ]),
            ToolSection(title: lang.tr("NAND 全盘镜像 (过程较慢)"), tools: [
                ToolAction(title: lang.tr("Dump NAND 全盘"), icon: "memorychip.fill", color: .red, arg: "--dump-nand", syncTarget: "disk"),
                ToolAction(
                    title: lang.tr("Restore NAND 全盘"),
                    icon: "memorychip",
                    color: .orange,
                    arg: "--restore-nand",
                    confirmationTitle: lang.tr("确认恢复 NAND 全盘镜像？"),
                    confirmationMessage: lang.tr("此操作将覆盖整个设备 NAND 存储，过程耗时且不可撤销。是否继续？")
                ),
            ]),
            ToolSection(title: lang.tr("SHSH 管理"), tools: [
                ToolAction(title: "Dump SHSH Blobs", icon: "doc.badge.arrow.up.fill", color: .green, arg: "dump-blobs", syncTarget: "shsh2"),
            ])
        ]),
        (lang.tr("高级 & 实用"), [
            ToolSection(title: lang.tr("实用功能"), tools: [
                ToolAction(title: lang.tr("破解锁屏密码"), icon: "key.fill", color: .orange, arg: "--brute-force"),
                ToolAction(title: lang.tr("安装 TrollStore"), icon: "app.badge.checkmark.fill", color: .blue, arg: "--install-trollstore"),
                ToolAction(title: lang.tr("清理缓存"), icon: "trash.fill", color: .gray, arg: "clean"),
            ]),
            ToolSection(title: lang.tr("内置越狱工具"), tools: [
                ToolAction(title: "kok3shi9 (iOS 9.2-9.3.4)", icon: "wand.and.stars", color: .indigo, arg: "--jailbreak-kok3shi9"),
            ]),
            ToolSection(title: lang.tr("系统维护 & OTA/还原"), tools: [
                ToolAction(
                    title: lang.tr("移除 Setup.app"),
                    icon: "trash.slash.fill",
                    color: .red,
                    arg: "--remove-setup",
                    confirmationTitle: lang.tr("确认移除 Setup.app？"),
                    confirmationMessage: lang.tr("仅适用于 Hello 界面设备；iOS 10+ 会触发抹掉，iOS 11.3+ 会重命名系统快照为 orig-fs。是否继续？")
                ),
                ToolAction(title: lang.tr("隐藏软件更新入口"), icon: "eye.slash.fill", color: .blue, arg: "--hide-ota-entry", syncTarget: "general_plist"),
                ToolAction(title: lang.tr("恢复软件更新入口"), icon: "eye.fill", color: .green, arg: "--restore-ota-entry"),
                ToolAction(title: lang.tr("隐藏抹掉入口"), icon: "eye.slash.circle.fill", color: .purple, arg: "--hide-reset-entry", syncTarget: "reset_plist"),
                ToolAction(title: lang.tr("恢复抹掉入口"), icon: "eye.circle.fill", color: .teal, arg: "--restore-reset-entry"),
            ]),
            ToolSection(title: lang.tr("杂项工具"), tools: [
                ToolAction(title: lang.tr("禁用温控 (Thermalmonitord)"), icon: "thermometer.snowflake", color: .cyan, arg: "--disable-thermalmonitord"),
                ToolAction(
                    title: lang.tr("移除 iCloud 账户"),
                    icon: "person.crop.circle.badge.xmark",
                    color: .red,
                    arg: "--remove-icloud",
                    confirmationTitle: lang.tr("确认移除 iCloud 账户？"),
                    confirmationMessage: lang.tr("将删除设备上的 /mnt2/mobile/Library/Accounts 目录，无法撤销。是否继续？")
                ),
                ToolAction(title: lang.tr("跳过激活向导"), icon: "forward.fill", color: .mint, arg: "--skip-setup"),
                ToolAction(title: lang.tr("同步设备时间"), icon: "clock.arrow.circlepath", color: .indigo, arg: "--update-time"),
                ToolAction(
                    title: lang.tr("清除 NVRAM"),
                    icon: "memorychip",
                    color: .gray,
                    arg: "--clear-nvram",
                    confirmationTitle: lang.tr("确认清除 NVRAM？"),
                    confirmationMessage: lang.tr("将执行 /usr/sbin/nvram -c 清除所有 NVRAM 变量。是否继续？")
                ),
            ])
        ])
    ] }

    var body: some View {
        VStack(spacing: 0) {
            headerView

            HStack(spacing: 0) {
                sidebarView
                    .frame(width: 216)

                Rectangle()
                    .fill(AppTheme.border)
                    .frame(width: 1)

                VStack(spacing: 0) {
                    mainPanelHeader

                    ZStack {
                        if selectedTab == deviceInfoTabIndex {
                            deviceInfoPage
                                .padding(.horizontal, 22)
                                .padding(.top, 10)
                                .padding(.bottom, 16)
                                .transition(directionalPageTransition)
                        } else {
                            toolboxPage
                                .transition(directionalPageTransition)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
                    .animation(AppMotion.pageSpring, value: selectedTab)

                    Rectangle()
                        .fill(AppTheme.border)
                        .frame(height: 1)

                    consoleView
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(minWidth: 980, minHeight: 618)
        .background {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.98, green: 0.88, blue: 0.92),
                        Color(red: 1.00, green: 0.96, blue: 0.98),
                        Color(red: 0.94, green: 0.98, blue: 0.97)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [Color(red: 1.00, green: 0.72, blue: 0.82).opacity(0.26), .clear],
                    center: .bottomLeading,
                    startRadius: 30,
                    endRadius: 520
                )
            }
            .ignoresSafeArea()
        }
        .background(WindowConfigurator())
        .preferredColorScheme(.light)
        .environmentObject(lang)
        .alert(
            runner.activeDialog?.title ?? "",
            isPresented: Binding(
                get: { runner.activeDialog != nil },
                set: { presented in
                    guard !presented else { return }
                    let closingID = runner.activeDialog?.id
                    DispatchQueue.main.async {
                        runner.dismissActiveDialog(matching: closingID)
                    }
                }
            ),
            presenting: runner.activeDialog
        ) { dialog in
            dialogButtons(for: dialog)
        } message: { dialog in
            Text(dialog.message)
        }
        .onChange(of: runner.activeDialog?.id) { _ in
            userInput = ""
        }
        .onChange(of: runner.requestCloseAuxiliarySheet) { shouldClose in
            if shouldClose && showAbout {
                showAbout = false
            }
        }
        .onChange(of: showAbout) { presented in
            runner.setAuxiliarySheetPresented(presented)
        }
        .onChange(of: runner.isRunning) { running in
            deviceInfoReader.setPaused(running)
        }
        .sheet(isPresented: $showAbout) {
            AboutView().environmentObject(lang)
        }
        .overlayPreferenceValue(HoverTooltipPreferenceKey.self) { payload in
            GeometryReader { rootGeo in
                if let payload, !runner.isModalBusy, !showAbout {
                    HoverTooltipOverlay(
                        text: payload.text,
                        targetRect: rootGeo[payload.anchor],
                        containerSize: rootGeo.size
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
                }
            }
            .allowsHitTesting(false)
            .animation(AppMotion.hoverSpring, value: payload?.id)
        }
    }

    private var mainPanelHeader: some View {
        let headerTitle = selectedTab == deviceInfoTabIndex ? lang.tr("设备信息") : tabs[selectedToolCategory].title
        return HStack(alignment: .center, spacing: 12) {
            Text(headerTitle)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(Color(red: 0.10, green: 0.13, blue: 0.22))
                .id(headerTitle)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .offset(y: isNavigatingForward ? 6 : -6)),
                    removal: .opacity.combined(with: .offset(y: isNavigatingForward ? -4 : 4))
                ))

            if selectedTab == deviceInfoTabIndex {
                HStack(spacing: 8) {
                    Button {
                        confirmPowerAction(arg: "shutdown", title: lang.tr("确认关机？"), actionTitle: lang.tr("关机"))
                    } label: {
                        Label(lang.tr("关机"), systemImage: "power.circle")
                    }
                    .buttonStyle(.bordered)
                    .disabled(runner.isActionBlocked || deviceInfoReader.isLoading)

                    Button {
                        confirmPowerAction(arg: "restart", title: lang.tr("确认重启设备？"), actionTitle: lang.tr("重启设备"))
                    } label: {
                        Label(lang.tr("重启设备"), systemImage: "restart.circle")
                    }
                    .buttonStyle(.bordered)
                    .disabled(runner.isActionBlocked || deviceInfoReader.isLoading)
                }
                .padding(.leading, 8)
                .transition(.opacity.combined(with: .scale(scale: 0.94)))
            }

            Spacer()
            StatusBadge(title: lang.tr(runner.deviceState.title), color: runner.deviceState.color)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 10)
        .animation(AppMotion.navSpring, value: currentNavIndex)
    }

    private var sidebarView: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 9) {
                Image("SidebarLogo")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 44, height: 44)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(AppTheme.border, lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text("SSHRD")
                        .font(.system(size: 21, weight: .bold))
                    Text(lang.tr("基于Nathan的SSHRD_Script制作"))
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 22)

            VStack(spacing: 5) {
                SidebarNavigationButton(
                    title: lang.tr("设备信息"),
                    icon: "iphone",
                    isSelected: selectedTab == deviceInfoTabIndex,
                    namespace: sidebarNamespace
                ) {
                    selectNavigation(tab: deviceInfoTabIndex)
                }

                ForEach(tabs.indices, id: \.self) { index in
                    SidebarNavigationButton(
                        title: tabs[index].title,
                        icon: Self.categoryIcons[index],
                        isSelected: selectedTab == toolboxTabIndex && selectedToolCategory == index,
                        namespace: sidebarNamespace
                    ) {
                        selectNavigation(tab: toolboxTabIndex, category: index)
                    }
                }
            }
            .padding(.horizontal, 9)

            Spacer()
        }
        .frame(maxHeight: .infinity)
        .background(AppTheme.sidebar)
        .shadow(color: .black.opacity(0.08), radius: 10, x: 3, y: 0)
    }

    @ViewBuilder
    private func dialogButtons(for dialog: AppDialog) -> some View {
        switch dialog.kind {
        case .notice:
            Button(lang.tr(dialog.confirmTitle)) {
                runner.finishDialog(primary: true)
            }
            if let secondary = dialog.secondaryTitle {
                Button(lang.tr(secondary), role: .cancel) {
                    runner.finishDialog(primary: false)
                }
            }
        case .confirmYN:
            Button(lang.tr("是 (y)")) { runner.finishDialog(primary: true) }
            Button(lang.tr("否 (n)"), role: .cancel) { runner.finishDialog(primary: false) }
        case .confirmYes:
            Button(lang.tr("确认 (yes)")) { runner.finishDialog(primary: true) }
            Button(lang.tr("取消"), role: .cancel) { runner.finishDialog(primary: false) }
        case .pressEnter:
            Button(lang.tr("继续")) { runner.finishDialog(primary: true) }
            Button(lang.tr("取消"), role: .cancel) { runner.finishDialog(primary: false) }
        case .password:
            SecureField(dialog.prompt, text: $userInput)
            Button(lang.tr("确定")) { runner.finishDialog(primary: true, text: userInput) }
            Button(lang.tr("取消"), role: .cancel) { runner.finishDialog(primary: false) }
        case .text:
            TextField(dialog.prompt, text: $userInput)
            Button(lang.tr("确定")) { runner.finishDialog(primary: true, text: userInput) }
            Button(lang.tr("取消"), role: .cancel) { runner.finishDialog(primary: false) }
        }
    }

    private var headerView: some View {
        HStack(spacing: 14) {
            HStack(spacing: 8) {
                WindowControlButton(action: .close, showSymbol: trafficLightsHovering)
                WindowControlButton(action: .minimize, showSymbol: trafficLightsHovering)
                WindowControlButton(action: .zoom, showSymbol: trafficLightsHovering)
            }
            .padding(.trailing, 8)
            .onHover { hovering in
                withAnimation(AppMotion.hoverSpring) {
                    trafficLightsHovering = hovering
                }
            }

            Spacer(minLength: 10)

            HStack(spacing: 12) {
                Toggle(lang.tr("阻止爱思助手"), isOn: $blockAisiAssistant)
                    .toggleStyle(.switch)
                    .controlSize(.mini)
                    .onChange(of: blockAisiAssistant) { value in
                        runner.setProcessBlock(.aisiAssistant, enabled: value)
                    }

                Toggle(lang.tr("阻止 Finder 弹窗"), isOn: $blockFinder)
                    .toggleStyle(.switch)
                    .controlSize(.mini)
                    .onChange(of: blockFinder) { value in
                        runner.setProcessBlock(.finder, enabled: value)
                    }
            }
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(.secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.55))
                    .overlay(Capsule().stroke(AppTheme.border, lineWidth: 1))
            )

            Picker("", selection: Binding(
                get: { lang.language },
                set: { newValue in
                    withAnimation(AppMotion.navSpring) {
                        lang.language = newValue
                    }
                }
            )) {
                Text("简体中文").tag("zh")
                Text("English").tag("en")
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(width: 132)

            Button {
                guard !runner.isModalBusy else { return }
                showAbout = true
            } label: {
                Image(systemName: "info.circle")
                    .font(.system(size: 15))
                    .foregroundColor(aboutHovering ? AppTheme.accent : .secondary)
                    .scaleEffect(aboutHovering ? 1.12 : 1.0)
                    .animation(AppMotion.hoverSpring, value: aboutHovering)
            }
            .buttonStyle(SmoothPressButtonStyle(pressedScale: 0.9))
            .disabled(runner.isModalBusy)
            .onHover { aboutHovering = $0 }
            .help(lang.tr("关于"))
        }
        .padding(.horizontal, 20)
        .frame(height: 54)
        .background(Color.white.opacity(0.42))
        .overlay(alignment: .bottom) {
            Rectangle().fill(AppTheme.border).frame(height: 1)
        }
    }

    private var versionInputCard: some View {
        HStack(alignment: .top) {
            Image(systemName: "iphone")
                .foregroundColor(.secondary)
                .padding(.top, 6)

            VStack(alignment: .leading, spacing: 4) {
                TextField(lang.tr("输入 iOS 版本生成 Ramdisk"), text: $iosVersion)
                    .textFieldStyle(.roundedBorder)

                Text(lang.tr("💡 iOS 7-9 → 使用 10.0.1  |  iOS 10+ → 使用本机版本"))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            VStack(spacing: 6) {
                Button {
                    runner.buildRamdisk(version: iosVersion, actionTitle: lang.tr("制作 Ramdisk"))
                } label: {
                    Label(lang.tr("制作 Ramdisk"), systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(iosVersion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || runner.isActionBlocked)

                Button {
                    runner.runInternalScript(arg: "boot", actionTitle: "Boot Ramdisk", syncTarget: nil)
                } label: {
                    Label("Boot Ramdisk", systemImage: "play.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(runner.isActionBlocked)
            }
            .frame(width: 140)
        }
        .appCard(padding: 12)
        .padding(.horizontal)
    }

    private func toolSectionsView(_ sections: [ToolSection]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(sections) { section in
                HStack(spacing: 8) {
                    Text(section.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                    if section.title == lang.tr("激活文件备份/还原") {
                        Spacer()
                        CompactFolderButton(title: lang.tr("备份在桌面的文件"), icon: "desktopcomputer", color: .orange) {
                            runner.openLocalFolder("backup")
                        }
                        CompactFolderButton(title: lang.tr("用户数据"), icon: "folder.fill", color: .blue) {
                            runner.openLocalFolder("userdata")
                        }
                    }
                }

                let columns = section.title == lang.tr("激活文件备份/还原")
                    ? [GridItem(.flexible()), GridItem(.flexible())]
                    : [GridItem(.adaptive(minimum: 160))]
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(section.tools) { tool in
                        ActionButton(
                            title: tool.title,
                            icon: tool.icon,
                            color: tool.arg == "reset" ? .red : AppTheme.accent
                        ) {
                            triggerToolAction(tool)
                        }
                    }
                }
            }
        }
        .disabled(runner.isActionBlocked)
    }

    private func triggerToolAction(_ tool: ToolAction) {
        if let confirmTitle = tool.confirmationTitle, let confirmMessage = tool.confirmationMessage {
            runner.requestConfirmation(title: confirmTitle, message: confirmMessage) {
                executeToolAction(tool)
            }
        } else {
            executeToolAction(tool)
        }
    }

    private func executeToolAction(_ tool: ToolAction) {
        if let localAction = tool.localAction {
            runner.openLocalFolder(localAction)
        } else if tool.openInTerminal {
            runner.runInTerminal(arg: tool.arg, actionTitle: tool.title)
        } else {
            runner.runInternalScript(arg: tool.arg, actionTitle: tool.title, syncTarget: tool.syncTarget)
        }
    }

    private var toolboxPage: some View {
        VStack(spacing: 12) {
            versionInputCard

            ScrollView {
                VStack(spacing: 15) {
                    toolSectionsView(tabs[selectedToolCategory].sections)
                }
                .padding(.horizontal, 22)
                .padding(.top, 4)
                .padding(.bottom, 10)
                .id(selectedToolCategory)
                .transition(directionalPageTransition)
            }
            .clipped()
            .animation(AppMotion.pageSpring, value: selectedToolCategory)
        }
    }

    private var deviceInfoPage: some View {
        deviceCardContent
    }

    private var deviceCardContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    TruncatedHoverText(
                        text: deviceInfoReader.fields.first(where: { $0.id == "ProductTypeName" }).map { displayValue(for: $0) } ?? lang.tr("设备信息读取"),
                        font: .system(size: 14, weight: .semibold),
                        color: .primary,
                        idPrefix: "device_title"
                    )
                    Text(lang.tr("设备信息"))
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
                Spacer(minLength: 4)
                Button {
                    withAnimation(.easeInOut(duration: 0.55)) {
                        refreshRotation += 360
                    }
                    refreshDeviceInfoManually()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .rotationEffect(.degrees(refreshRotation))
                }
                .buttonStyle(SmoothPressButtonStyle(pressedScale: 0.88))
                .disabled(deviceInfoReader.isLoading || runner.isActionBlocked)
                .help(lang.tr("刷新"))
            }

            HStack(spacing: 6) {
                if deviceInfoReader.isLoading {
                    ProgressView().controlSize(.small)
                        .transition(.opacity.combined(with: .scale(scale: 0.7)))
                } else {
                    Circle()
                        .fill(deviceInfoReader.fields.isEmpty ? Color.gray : Color.green)
                        .frame(width: 7, height: 7)
                        .transition(.opacity.combined(with: .scale(scale: 0.7)))
                }
                TruncatedHoverText(
                    text: lang.tr(deviceInfoReader.status),
                    font: .system(size: 11),
                    color: .secondary,
                    idPrefix: "device_status"
                )
            }
            .animation(AppMotion.statusSpring, value: deviceInfoReader.isLoading)
            .animation(AppMotion.statusSpring, value: deviceInfoReader.fields.isEmpty)

            Rectangle().fill(AppTheme.border).frame(height: 1)

            ZStack(alignment: .topLeading) {
                if deviceInfoReader.fields.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(lang.tr("暂无设备信息"))
                            .font(.system(size: 12, weight: .medium))
                        Text(lang.tr("连接设备后自动刷新（也可点「刷新」）"))
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.top, 5)
                    .transition(.opacity.combined(with: .offset(y: 6)))
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(deviceInfoReader.fields) { field in
                                DeviceInfoRow(label: lang.tr(field.label), value: displayValue(for: field))
                            }
                        }
                    }
                    .transition(.opacity.combined(with: .offset(y: 6)))
                }
            }
            .animation(AppMotion.pageSpring, value: deviceInfoReader.fields.isEmpty)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AppTheme.cardFill)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.cornerRadius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
        .shadow(color: AppTheme.cardShadow, radius: 10)
        .onAppear {
            deviceInfoReader.setPaused(runner.isRunning)
            deviceInfoReader.startAutoRefresh()
            deviceInfoReader.readAll(quiet: true)
        }
        .onDisappear {
            deviceInfoReader.stopAutoRefresh()
        }
    }

    private func refreshDeviceInfoManually() {
        guard !runner.isActionBlocked else { return }
        deviceInfoReader.readAll(quiet: false) { outcome in
            switch outcome {
            case .success(let summary):
                runner.enqueueResult(
                    runID: nil,
                    title: LanguageManager.tr("读取设备信息成功"),
                    message: LanguageManager.tr("已读取设备：%@").replacingOccurrences(of: "%@", with: summary),
                    severity: .informational
                )
            case .partial(let summary):
                let detail = "\(LanguageManager.tr("已读取设备：%@").replacingOccurrences(of: "%@", with: summary))\n\(LanguageManager.tr("部分字段未读到：请在设备上点击「信任此电脑」后重新刷新"))"
                runner.enqueueResult(
                    runID: nil,
                    title: LanguageManager.tr("读取设备信息部分成功"),
                    message: detail,
                    severity: .warning
                )
            case .failure(let reasonKey):
                runner.enqueueResult(
                    runID: nil,
                    title: LanguageManager.tr("读取设备信息失败"),
                    message: LanguageManager.tr(reasonKey),
                    severity: .critical
                )
            }
        }
    }

    private func confirmPowerAction(arg: String, title: String, actionTitle: String) {
        guard !runner.isActionBlocked else { return }
        runner.requestConfirmation(title: title, message: lang.tr("是否继续？")) {
            runner.runPowerAction(arg, actionTitle: actionTitle)
        }
    }

    private func displayValue(for field: DeviceInfoField) -> String {
        if lang.isEnglish && field.id == "ProductTypeName",
           let model = deviceInfoReader.fields.first(where: { $0.id == "ProductType" }) {
            return lang.tr(model.value)
        }
        return lang.tr(field.value)
    }

    private var consoleView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "terminal")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                Text(lang.tr("终端实时输出面板"))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)

                Spacer()

                if runner.isRunning {
                    HStack(spacing: 8) {
                        ProgressView().scaleEffect(0.5).frame(width: 12, height: 12)

                        Button {
                            runner.stopCurrentProcess()
                        } label: {
                            Label(lang.tr("停止"), systemImage: "stop.circle.fill")
                        }
                        .font(.caption)
                        .buttonStyle(SmoothPressButtonStyle(pressedScale: 0.94))
                        .help(lang.tr("停止"))
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
                }

                Button(lang.tr("清空控制台")) {
                    runner.clearOutput()
                }
                .font(.caption)
                .buttonStyle(.borderless)
            }
            .animation(AppMotion.navSpring, value: runner.isRunning)
            .padding(.horizontal, 18)
            .padding(.top, 11)

            ConsoleTextView(text: $runner.displayText, placeholder: lang.tr("> 等待指令中..."))
                .frame(height: 118)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(AppTheme.border, lineWidth: 1)
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 13)
        }
        .frame(height: 154)
    }
}

private enum AppMotion {
    static let navSpring = Animation.spring(response: 0.34, dampingFraction: 0.84, blendDuration: 0.12)
    static let pageSpring = Animation.spring(response: 0.38, dampingFraction: 0.88, blendDuration: 0.12)
    static let hoverSpring = Animation.spring(response: 0.22, dampingFraction: 0.82)
    static let pressSpring = Animation.spring(response: 0.16, dampingFraction: 0.72)
    static let statusSpring = Animation.spring(response: 0.36, dampingFraction: 0.82)
}

private struct SmoothPressButtonStyle: ButtonStyle {
    var pressedScale: CGFloat = 0.97

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? pressedScale : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(AppMotion.pressSpring, value: configuration.isPressed)
    }
}

private struct HoverTooltipPayload {
    let id: String
    let text: String
    let anchor: Anchor<CGRect>
}

private struct HoverTooltipPreferenceKey: PreferenceKey {
    static var defaultValue: HoverTooltipPayload? = nil

    static func reduce(value: inout HoverTooltipPayload?, nextValue: () -> HoverTooltipPayload?) {
        if let next = nextValue() {
            value = next
        }
    }
}

private struct TruncationDetectorModifier: ViewModifier {
    let text: String
    let font: Font
    @Binding var isTruncated: Bool

    func body(content: Content) -> some View {
        content
            .background(
                GeometryReader { visibleGeo in
                    Text(text)
                        .font(font)
                        .fixedSize(horizontal: true, vertical: false)
                        .hidden()
                        .background(
                            GeometryReader { fullGeo in
                                Color.clear
                                    .onAppear {
                                        update(full: fullGeo.size.width, visible: visibleGeo.size.width)
                                    }
                                    .onChange(of: visibleGeo.size.width) { newVisible in
                                        update(full: fullGeo.size.width, visible: newVisible)
                                    }
                                    .onChange(of: fullGeo.size.width) { newFull in
                                        update(full: newFull, visible: visibleGeo.size.width)
                                    }
                                    .onChange(of: text) { _ in
                                        update(full: fullGeo.size.width, visible: visibleGeo.size.width)
                                    }
                            }
                        )
                }
            )
    }

    private func update(full: CGFloat, visible: CGFloat) {
        let truncated = full > visible + 0.5
        if isTruncated != truncated {
            DispatchQueue.main.async {
                isTruncated = truncated
            }
        }
    }
}

private struct HoverTooltipOverlay: View {
    let text: String
    let targetRect: CGRect
    let containerSize: CGSize

    @State private var bubbleSize: CGSize = .zero

    var body: some View {
        let halfW = bubbleSize.width / 2
        let margin: CGFloat = 12
        let clampedX = min(
            max(targetRect.midX, halfW + margin),
            max(halfW + margin, containerSize.width - halfW - margin)
        )
        let showAbove = targetRect.minY - bubbleSize.height - 10 >= 8
        let posY = showAbove
            ? (targetRect.minY - bubbleSize.height / 2 - 8)
            : (targetRect.maxY + bubbleSize.height / 2 + 8)

        Text(text)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(Color(red: 0.12, green: 0.15, blue: 0.24))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: min(360, max(160, containerSize.width - 24)))
            .padding(.horizontal, 11)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.white.opacity(0.96))
                    .shadow(color: Color.black.opacity(0.16), radius: 12, x: 0, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(AppTheme.accent.opacity(0.24), lineWidth: 1)
            )
            .background(
                GeometryReader { geo in
                    Color.clear
                        .onAppear {
                            if bubbleSize != geo.size {
                                bubbleSize = geo.size
                            }
                        }
                        .onChange(of: geo.size) { newSize in
                            if bubbleSize != newSize {
                                bubbleSize = newSize
                            }
                        }
                }
            )
            .opacity(bubbleSize == .zero ? 0 : 1)
            .position(x: clampedX, y: posY)
    }
}

private enum AppTheme {
    static let cornerRadius: CGFloat = 7
    static let cardPadding: CGFloat = 11
    static let background = Color.white.opacity(0.42)
    static let sidebar = Color.white.opacity(0.22)
    static let cardFill = Color.white.opacity(0.44)
    static let border = Color.white.opacity(0.72)
    static let cardStroke = border
    static let accent = Color(red: 0.09, green: 0.33, blue: 0.86)
    static let muted = Color(red: 0.55, green: 0.48, blue: 0.95)
    static let cardShadow = Color(red: 0.68, green: 0.28, blue: 0.40).opacity(0.06)
    static let pageSpacing: CGFloat = 14
}

private extension ContentView {
    static let categoryIcons = [
        "square.grid.2x2.fill",
        "folder.fill",
        "externaldrive.fill",
        "wrench.and.screwdriver.fill"
    ]
}

private struct WindowConfigurator: NSViewRepresentable {
    final class Coordinator {
        weak var configuredWindow: NSWindow?
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> NSView { NSView(frame: .zero) }

    func updateNSView(_ view: NSView, context: Context) {
        DispatchQueue.main.async {
            guard let window = view.window, context.coordinator.configuredWindow !== window else { return }
            context.coordinator.configuredWindow = window
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.isMovableByWindowBackground = true
            window.styleMask.insert(.fullSizeContentView)
            window.standardWindowButton(.closeButton)?.isHidden = true
            window.standardWindowButton(.miniaturizeButton)?.isHidden = true
            window.standardWindowButton(.zoomButton)?.isHidden = true
            window.backgroundColor = NSColor(
                calibratedRed: 0.98,
                green: 0.96,
                blue: 0.98,
                alpha: 1
            )
            window.minSize = NSSize(width: 980, height: 618)
        }
    }
}

private struct AppCardStyle: ViewModifier {
    var padding: CGFloat = AppTheme.cardPadding

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
                    .fill(AppTheme.cardFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
                    .stroke(AppTheme.cardStroke, lineWidth: 1)
            )
            .shadow(color: AppTheme.cardShadow, radius: 10)
    }
}

private extension View {
    func appCard(padding: CGFloat = AppTheme.cardPadding) -> some View {
        modifier(AppCardStyle(padding: padding))
    }

    func detectTruncation(text: String, font: Font, isTruncated: Binding<Bool>) -> some View {
        modifier(TruncationDetectorModifier(text: text, font: font, isTruncated: isTruncated))
    }

    func hoverFullTextTooltip(id: String, text: String, active: Bool) -> some View {
        anchorPreference(key: HoverTooltipPreferenceKey.self, value: .bounds) { anchor in
            active ? HoverTooltipPayload(id: id, text: text, anchor: anchor) : nil
        }
    }
}

private struct TruncatedHoverText: View {
    let text: String
    let font: Font
    let color: Color
    let idPrefix: String

    @State private var hovering = false
    @State private var isTruncated = false

    var body: some View {
        Text(text)
            .font(font)
            .foregroundColor(color)
            .lineLimit(1)
            .detectTruncation(text: text, font: font, isTruncated: $isTruncated)
            .onHover { hovering = $0 }
            .hoverFullTextTooltip(id: "\(idPrefix)_\(text)", text: text, active: hovering && isTruncated)
    }
}

private struct SidebarNavigationButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let namespace: Namespace.ID
    let action: () -> Void

    @State private var hovering = false
    @State private var isTruncated = false

    var body: some View {
        let titleFont = Font.system(size: 14, weight: isSelected ? .semibold : .regular)
        return Button(action: action) {
            HStack(spacing: 11) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(isSelected ? AppTheme.accent : (hovering ? AppTheme.accent.opacity(0.85) : AppTheme.muted))
                    .scaleEffect(hovering && !isSelected ? 1.08 : 1.0)
                    .frame(width: 18)
                Text(title)
                    .font(titleFont)
                    .lineLimit(1)
                    .detectTruncation(text: title, font: titleFont, isTruncated: $isTruncated)
                Spacer(minLength: 0)
            }
            .foregroundColor(isSelected ? .primary : (hovering ? .primary.opacity(0.88) : .secondary))
            .padding(.horizontal, 11)
            .frame(height: 38)
            .background {
                ZStack(alignment: .leading) {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(AppTheme.accent.opacity(0.11))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(AppTheme.accent.opacity(0.18), lineWidth: 1)
                            )
                            .matchedGeometryEffect(id: "sidebarActivePill", in: namespace)

                        Capsule()
                            .fill(AppTheme.accent)
                            .frame(width: 3, height: 18)
                            .padding(.leading, 3)
                            .matchedGeometryEffect(id: "sidebarAccentBar", in: namespace)
                    } else if hovering {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.black.opacity(0.045))
                            .transition(.opacity)
                    }
                }
            }
            .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .animation(AppMotion.hoverSpring, value: hovering)
        }
        .buttonStyle(SmoothPressButtonStyle(pressedScale: 0.98))
        .onHover { hovering = $0 }
        .hoverFullTextTooltip(id: "sidebar_\(title)", text: title, active: hovering && isTruncated)
    }
}

private struct StatusBadge: View {
    let title: String
    let color: Color

    @State private var pulsing = false

    private var shouldPulse: Bool { color != .red }

    var body: some View {
        HStack(spacing: 7) {
            ZStack {
                if shouldPulse {
                    Circle()
                        .fill(color)
                        .frame(width: 7, height: 7)
                        .scaleEffect(pulsing ? 2.2 : 1.0)
                        .opacity(pulsing ? 0.0 : 0.45)
                        .animation(.easeOut(duration: 1.8).repeatForever(autoreverses: false), value: pulsing)
                }
                Circle()
                    .fill(color)
                    .frame(width: 7, height: 7)
            }
            .frame(width: 12, height: 12)

            Text(title)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(color)
                .lineLimit(1)
                .id(title)
                .transition(.opacity)
        }
        .padding(.horizontal, 11)
        .frame(height: 34)
        .background(Color(nsColor: .controlBackgroundColor))
        .overlay(Capsule().stroke(color.opacity(0.28), lineWidth: 1))
        .clipShape(Capsule())
        .animation(AppMotion.statusSpring, value: title)
        .onAppear {
            if shouldPulse {
                DispatchQueue.main.async {
                    pulsing = true
                }
            }
        }
        .onChange(of: shouldPulse) { active in
            if active {
                pulsing = false
                DispatchQueue.main.async {
                    pulsing = true
                }
            } else {
                pulsing = false
            }
        }
    }
}

private struct DeviceInfoRow: View {
    let label: String
    let value: String

    @State private var hovering = false
    @State private var isTruncated = false

    var body: some View {
        let valueFont = Font.system(size: 12, weight: .medium, design: .monospaced)
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
                .frame(width: 78, alignment: .leading)
            Text(value)
                .font(valueFont)
                .lineLimit(1)
                .truncationMode(.middle)
                .textSelection(.enabled)
                .detectTruncation(text: value, font: valueFont, isTruncated: $isTruncated)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 6)
        .frame(height: 39)
        .background(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(hovering ? Color.white.opacity(0.45) : Color.clear)
        )
        .overlay(alignment: .bottom) {
            Rectangle().fill(AppTheme.border).frame(height: 1)
        }
        .animation(AppMotion.hoverSpring, value: hovering)
        .onHover { hovering = $0 }
        .hoverFullTextTooltip(id: "info_\(label)_\(value)", text: value, active: hovering && isTruncated)
    }
}

private enum WindowControlAction {
    case close
    case minimize
    case zoom

    var color: Color {
        switch self {
        case .close: return Color(red: 1.00, green: 0.34, blue: 0.34)
        case .minimize: return Color(red: 1.00, green: 0.76, blue: 0.12)
        case .zoom: return Color(red: 0.20, green: 0.78, blue: 0.34)
        }
    }

    var symbolName: String {
        switch self {
        case .close: return "xmark"
        case .minimize: return "minus"
        case .zoom: return "plus"
        }
    }
}

private struct WindowControlButton: View {
    let action: WindowControlAction
    var showSymbol: Bool = false
    @State private var isHovering = false

    var body: some View {
        Button {
            guard let window = NSApp.keyWindow ?? NSApp.mainWindow ?? NSApp.windows.first(where: { $0.isVisible }) else { return }
            switch action {
            case .close: window.performClose(nil)
            case .minimize: window.miniaturize(nil)
            case .zoom: window.zoom(nil)
            }
        } label: {
            ZStack {
                Circle()
                    .fill(action.color)
                    .frame(width: 12, height: 12)
                    .overlay(Circle().stroke(.black.opacity(0.1), lineWidth: 0.5))
                Image(systemName: action.symbolName)
                    .font(.system(size: 6.5, weight: .bold))
                    .foregroundColor(.black.opacity(0.55))
                    .opacity(showSymbol ? 1 : 0)
            }
            .scaleEffect(isHovering ? 1.12 : 1.0)
            .animation(AppMotion.hoverSpring, value: isHovering)
            .animation(AppMotion.hoverSpring, value: showSymbol)
        }
        .buttonStyle(SmoothPressButtonStyle(pressedScale: 0.88))
        .onHover { isHovering = $0 }
    }
}

struct ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    @State private var hovering = false
    @State private var isTruncated = false

    var body: some View {
        let titleFont = Font.system(size: 12, weight: .medium)
        return Button(action: action) {
            HStack(spacing: 9) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(color.opacity(hovering ? 0.22 : 0.13))
                    Image(systemName: icon)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(color)
                        .scaleEffect(hovering ? 1.08 : 1.0)
                }
                .frame(width: 30, height: 30)

                Text(title)
                    .font(titleFont)
                    .foregroundColor(.primary)
                    .lineLimit(1)
                    .detectTruncation(text: title, font: titleFont, isTruncated: $isTruncated)

                Spacer(minLength: 4)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 10)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
                    .fill(hovering ? Color(nsColor: .controlBackgroundColor) : AppTheme.cardFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous)
                    .stroke(hovering ? color.opacity(0.32) : AppTheme.border, lineWidth: 1)
            )
            .shadow(color: color.opacity(hovering ? 0.14 : 0.0), radius: hovering ? 8 : 0, y: hovering ? 3 : 0)
            .offset(y: hovering ? -1 : 0)
            .contentShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous))
            .animation(AppMotion.hoverSpring, value: hovering)
        }
        .buttonStyle(SmoothPressButtonStyle(pressedScale: 0.975))
        .onHover { hovering = $0 }
        .hoverFullTextTooltip(id: "action_\(title)", text: title, active: hovering && isTruncated)
    }
}

private struct CompactFolderButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    @State private var hovering = false
    @State private var isTruncated = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                Text(title)
                    .lineLimit(1)
                    .detectTruncation(text: title, font: .caption, isTruncated: $isTruncated)
            }
            .font(.caption)
            .foregroundColor(color)
            .padding(.horizontal, 7)
            .padding(.vertical, 4)
            .background(
                hovering
                    ? color.opacity(0.14)
                    : Color(NSColor.controlBackgroundColor).opacity(0.75)
            )
            .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .stroke(color.opacity(hovering ? 0.48 : 0.25), lineWidth: 1)
            )
            .offset(y: hovering ? -0.5 : 0)
            .animation(AppMotion.hoverSpring, value: hovering)
        }
        .buttonStyle(SmoothPressButtonStyle(pressedScale: 0.96))
        .onHover { hovering = $0 }
        .hoverFullTextTooltip(id: "folder_\(title)", text: title, active: hovering && isTruncated)
    }
}

private struct CreditRow: View {
    let name: String
    let role: String
    let avatarFile: String
    let githubURL: String
    let accent: Color
    @State private var hovering = false
    @State private var rowHovering = false

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(accent.opacity(0.2))
                if let image = avatarImage() {
                    Image(nsImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    Text(String(name.prefix(1)))
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(accent)
                }
            }
            .frame(width: 44, height: 44)
            .clipShape(Circle())
            .scaleEffect(rowHovering ? 1.04 : 1.0)

            VStack(alignment: .leading, spacing: 2) {
                Text(name).font(.headline).fontWeight(.semibold)
                Text(role).font(.caption).foregroundColor(.secondary)
            }

            Spacer()

            Button {
                if let url = URL(string: githubURL) {
                    NSWorkspace.shared.open(url)
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "safari").font(.caption)
                    Text("GitHub").font(.caption).fontWeight(.medium)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(hovering ? accent.opacity(0.22) : accent.opacity(0.1))
                .cornerRadius(6)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(accent.opacity(hovering ? 0.48 : 0.3), lineWidth: 1)
                )
                .animation(AppMotion.hoverSpring, value: hovering)
            }
            .buttonStyle(SmoothPressButtonStyle(pressedScale: 0.95))
            .onHover { hovering = $0 }
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 6)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(rowHovering ? accent.opacity(0.06) : Color.clear)
        )
        .animation(AppMotion.hoverSpring, value: rowHovering)
        .onHover { rowHovering = $0 }
    }

    private func avatarImage() -> NSImage? {
        Self.cacheLock.lock()
        if let cached = Self.avatarCache[avatarFile] {
            Self.cacheLock.unlock()
            return cached
        }
        Self.cacheLock.unlock()

        guard let folder = ScriptRunner.locateScriptFolder() else { return nil }
        let path = (folder as NSString).appendingPathComponent("avatars/\(avatarFile)")
        guard let image = NSImage(contentsOfFile: path) else { return nil }

        Self.cacheLock.lock()
        Self.avatarCache[avatarFile] = image
        Self.cacheLock.unlock()
        return image
    }

    private static let cacheLock = NSLock()
    private static var avatarCache: [String: NSImage] = [:]

    static func preloadAvatars() {
        DispatchQueue.global(qos: .userInitiated).async {
            guard let folder = ScriptRunner.locateScriptFolder() else { return }
            let files = CreditItem.all.map { $0.avatarFile }
            for file in files {
                cacheLock.lock()
                let exists = avatarCache[file] != nil
                cacheLock.unlock()
                if exists { continue }

                let path = (folder as NSString).appendingPathComponent("avatars/\(file)")
                if let image = NSImage(contentsOfFile: path) {
                    cacheLock.lock()
                    avatarCache[file] = image
                    cacheLock.unlock()
                }
            }
        }
    }
}

private struct CreditItem: Identifiable {
    let name: String
    let role: String
    let avatarFile: String
    let githubURL: String
    let accent: Color

    var id: String { githubURL }

    static let all: [CreditItem] = [
        CreditItem(name: "Nathan", role: "SSHRD_Script 原作者", avatarFile: "verygenericname.png", githubURL: "https://github.com/verygenericname", accent: .blue),
        CreditItem(name: "Setup.app", role: "SSHRD_Script 改版作者，提供大量思路与技术支持", avatarFile: "iPh0ne4s.png", githubURL: "https://github.com/iPh0ne4s", accent: .purple),
        CreditItem(name: "LukeZGD", role: "Legacy-iOS-Kit：OpenSSH / 设备信息参考", avatarFile: "LukeZGD.png", githubURL: "https://github.com/LukeZGD", accent: .green),
        CreditItem(name: "libimobiledevice", role: "内置 ideviceinfo / afcclient / idevicediagnostics", avatarFile: "libimobiledevice.png", githubURL: "https://github.com/libimobiledevice", accent: .teal),
        CreditItem(name: "OpenSSL", role: "内置工具静态链接的加密库", avatarFile: "openssl.png", githubURL: "https://github.com/openssl", accent: .yellow),
        CreditItem(name: "kok3shidoll", role: "kok3shi9 越狱 (iOS 9.2 - 9.3.4)", avatarFile: "kok3shidoll.png", githubURL: "https://github.com/kok3shidoll", accent: .indigo),
        CreditItem(name: "0x7ff", role: "gaster：checkm8 利用工具", avatarFile: "0x7ff.png", githubURL: "https://github.com/0x7ff", accent: .brown),
        CreditItem(name: "dayt0n", role: "kairos：64 位引导镜像补丁工具", avatarFile: "dayt0n.png", githubURL: "https://github.com/dayt0n", accent: .mint),
        CreditItem(name: "tihmstar", role: "img4tool / iBoot64Patcher / pzb", avatarFile: "tihmstar.png", githubURL: "https://github.com/tihmstar", accent: .cyan),
        CreditItem(name: "xerub", role: "img4 工具", avatarFile: "xerub.png", githubURL: "https://github.com/xerub", accent: .gray),
        CreditItem(name: "axi0mX", role: "checkm8 / ipwndfu 漏洞利用", avatarFile: "axi0mX.png", githubURL: "https://github.com/axi0mX", accent: .green)
    ]
}

struct AboutView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var lang: LanguageManager

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Text(lang.tr("关于 SSHRD"))
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                Button(lang.tr("关闭")) { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            .padding(.bottom, 8)

            VStack(spacing: 20) {
                HStack(spacing: 20) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.red)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(lang.tr("致谢"))
                            .font(.title3)
                            .fontWeight(.bold)
                        Text(lang.tr("感谢以下开发者对本软件的支持"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Divider()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(CreditItem.all) { item in
                            CreditRow(
                                name: item.name,
                                role: lang.tr(item.role),
                                avatarFile: item.avatarFile,
                                githubURL: item.githubURL,
                                accent: item.accent
                            )
                        }
                    }
                }

                Divider()

                VStack(spacing: 6) {
                    Text(lang.tr("本软件基于 SSHRD_Script 项目开发"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(lang.tr("仅供学习和研究使用"))
                        .font(.caption2)
                        .foregroundColor(.secondary.opacity(0.6))
                }
            }
            .padding(.horizontal)
        }
        .padding(32)
        .frame(width: 560, height: 560)
        .background(VisualEffect().ignoresSafeArea())
        .onAppear {
            CreditRow.preloadAvatars()
        }
    }
}

enum DeviceState {
    case disconnected
    case appleUSB
    case normal
    case recovery
    case dfu
    case pwnDFU
    case tPwnDFU
    case pongoOS
    case ramdisk
    case sshReady

    var title: String {
        switch self {
        case .disconnected: return "未检测到设备"
        case .appleUSB: return "Apple USB设备"
        case .normal: return "正常模式"
        case .recovery: return "恢复模式"
        case .dfu: return "DFU模式"
        case .pwnDFU: return "PwnDFU模式"
        case .tPwnDFU: return "T2 PwnDFU模式"
        case .pongoOS: return "PongoOS模式"
        case .ramdisk: return "Ramdisk模式"
        case .sshReady: return "SSH就绪"
        }
    }

    var color: Color {
        switch self {
        case .disconnected: return .red
        case .appleUSB: return .cyan
        case .normal: return .green
        case .recovery: return .orange
        case .dfu: return .purple
        case .pwnDFU: return .pink
        case .tPwnDFU: return .indigo
        case .pongoOS: return .teal
        case .ramdisk: return .mint
        case .sshReady: return .blue
        }
    }
}

struct DeviceInfoField: Identifiable {
    let id: String
    let label: String
    let value: String
}

enum DeviceReadOutcome {
    case success(String)
    case partial(String)
    case failure(String)
}

private struct SubprocessResult {
    let stdout: String
    let stderr: String
    let exitCode: Int32
    let timedOut: Bool
    let launchError: String?

    var combinedOutput: String {
        if stdout.isEmpty { return stderr }
        if stderr.isEmpty { return stdout }
        return stdout + "\n" + stderr
    }
}

private enum ProcessUtility {
    static func run(executable: String, arguments: [String], timeout: TimeInterval) -> SubprocessResult {
        guard FileManager.default.isExecutableFile(atPath: executable) else {
            return SubprocessResult(stdout: "", stderr: "", exitCode: -1, timedOut: false, launchError: "Executable not found: \(executable)")
        }

        let task = Process()
        task.executableURL = URL(fileURLWithPath: executable)
        task.arguments = arguments

        let outPipe = Pipe()
        let errPipe = Pipe()
        task.standardOutput = outPipe
        task.standardError = errPipe

        let outDataLock = NSLock()
        var outData = Data()
        let errDataLock = NSLock()
        var errData = Data()

        let readGroup = DispatchGroup()
        let readQueue = DispatchQueue(label: "com.rlyuu.sshrd.pipe-drain", attributes: .concurrent)

        do {
            try task.run()
        } catch {
            try? outPipe.fileHandleForReading.close()
            try? errPipe.fileHandleForReading.close()
            try? outPipe.fileHandleForWriting.close()
            try? errPipe.fileHandleForWriting.close()
            return SubprocessResult(stdout: "", stderr: "", exitCode: -1, timedOut: false, launchError: error.localizedDescription)
        }

        try? outPipe.fileHandleForWriting.close()
        try? errPipe.fileHandleForWriting.close()

        readGroup.enter()
        readQueue.async {
            let data = outPipe.fileHandleForReading.readDataToEndOfFile()
            outDataLock.lock()
            outData = data
            outDataLock.unlock()
            try? outPipe.fileHandleForReading.close()
            readGroup.leave()
        }

        readGroup.enter()
        readQueue.async {
            let data = errPipe.fileHandleForReading.readDataToEndOfFile()
            errDataLock.lock()
            errData = data
            errDataLock.unlock()
            try? errPipe.fileHandleForReading.close()
            readGroup.leave()
        }

        let exitSemaphore = DispatchSemaphore(value: 0)
        DispatchQueue.global(qos: .utility).async {
            task.waitUntilExit()
            exitSemaphore.signal()
        }

        var timedOut = false
        if exitSemaphore.wait(timeout: .now() + timeout) == .timedOut {
            timedOut = true
            terminateProcessTree(task)
            _ = exitSemaphore.wait(timeout: .now() + 2)
        }

        _ = readGroup.wait(timeout: .now() + 2)

        outDataLock.lock()
        let stdout = String(data: outData, encoding: .utf8) ?? ""
        outDataLock.unlock()

        errDataLock.lock()
        let stderr = String(data: errData, encoding: .utf8) ?? ""
        errDataLock.unlock()

        return SubprocessResult(
            stdout: stdout,
            stderr: stderr,
            exitCode: timedOut ? -1 : task.terminationStatus,
            timedOut: timedOut,
            launchError: nil
        )
    }

    static func collectDescendantPIDs(of pid: pid_t) -> [pid_t] {
        guard pid > 0, FileManager.default.isExecutableFile(atPath: "/usr/bin/pgrep") else { return [] }
        var visited = Set<pid_t>()
        var result: [pid_t] = []
        var stack: [pid_t] = [pid]

        while let current = stack.popLast() {
            let task = Process()
            task.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
            task.arguments = ["-P", String(current)]
            let pipe = Pipe()
            task.standardOutput = pipe
            task.standardError = Pipe()
            do {
                try task.run()
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                task.waitUntilExit()
                try? pipe.fileHandleForReading.close()
                if let output = String(data: data, encoding: .utf8) {
                    for line in output.split(whereSeparator: \.isNewline) {
                        if let childPID = pid_t(line.trimmingCharacters(in: .whitespaces)),
                           childPID > 0,
                           visited.insert(childPID).inserted {
                            result.append(childPID)
                            stack.append(childPID)
                        }
                    }
                }
            } catch {
                try? pipe.fileHandleForReading.close()
                continue
            }
        }
        return result.reversed()
    }

    static func terminateProcessTree(_ process: Process) {
        let rootPID = process.processIdentifier
        let descendants = collectDescendantPIDs(of: rootPID)
        for childPID in descendants {
            kill(childPID, SIGTERM)
        }
        if process.isRunning {
            process.terminate()
        }
        let deadline = Date().addingTimeInterval(0.6)
        while process.isRunning && Date() < deadline {
            Thread.sleep(forTimeInterval: 0.05)
        }
        for childPID in descendants {
            kill(childPID, SIGKILL)
        }
        if process.isRunning && rootPID > 0 {
            kill(rootPID, SIGKILL)
        }
    }

    static func isLocalTCPPortOpen(_ port: UInt16, timeoutMs: Int32 = 150) -> Bool {
        let fd = socket(AF_INET, SOCK_STREAM, 0)
        guard fd >= 0 else { return false }
        defer { close(fd) }

        let flags = fcntl(fd, F_GETFL, 0)
        if flags >= 0 {
            _ = fcntl(fd, F_SETFL, flags | O_NONBLOCK)
        }

        var addr = sockaddr_in()
        addr.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_port = port.bigEndian
        addr.sin_addr.s_addr = inet_addr("127.0.0.1")

        let connectResult = withUnsafePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                connect(fd, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }

        if connectResult == 0 {
            return true
        }
        guard errno == EINPROGRESS else {
            return false
        }

        var pfd = pollfd(fd: fd, events: Int16(POLLOUT), revents: 0)
        let pollResult = poll(&pfd, 1, timeoutMs)
        guard pollResult > 0, (pfd.revents & Int16(POLLOUT)) != 0 else {
            return false
        }

        var socketError: Int32 = 0
        var errorLen = socklen_t(MemoryLayout<Int32>.size)
        guard getsockopt(fd, SOL_SOCKET, SO_ERROR, &socketError, &errorLen) == 0 else {
            return false
        }
        return socketError == 0
    }
}

class DeviceInfoReader: ObservableObject {
    @Published var fields: [DeviceInfoField] = []
    @Published var status: String = "尚未读取"
    @Published var isLoading: Bool = false

    private var refreshTimer: Timer?
    private var isReading = false
    private var isPaused = false
    private var pendingCompletions: [(DeviceReadOutcome) -> Void] = []

    private static let fieldDefs: [(id: String, label: String)] = [
        ("ActivationState", "激活状态"),
        ("DeviceName", "设备名称"),
        ("ProductType", "设备型号"),
        ("ProductTypeName", "型号名称"),
        ("HardwareModel", "硬件型号"),
        ("ModelNumber", "型号号码"),
        ("ProductVersion", "系统版本"),
        ("BuildVersion", "构建版本"),
        ("SerialNumber", "SN 序列号"),
        ("UniqueChipID", "ECID"),
        ("UniqueDeviceID", "UDID"),
        ("CPUArchitecture", "芯片架构")
    ]

    deinit {
        stopAutoRefresh()
    }

    func setPaused(_ paused: Bool) {
        isPaused = paused
    }

    private static func locateBinary() -> String? {
        if let bundled = ScriptRunner.bundledTool(named: "ideviceinfo") {
            return bundled
        }
        let candidates = [
            "/usr/local/bin/ideviceinfo",
            "/opt/homebrew/bin/ideviceinfo",
            "/usr/bin/ideviceinfo"
        ]
        for path in candidates where FileManager.default.isExecutableFile(atPath: path) {
            return path
        }
        if let pathEnv = ProcessInfo.processInfo.environment["PATH"] {
            for dir in pathEnv.split(separator: ":") {
                let path = (String(dir) as NSString).appendingPathComponent("ideviceinfo")
                if FileManager.default.isExecutableFile(atPath: path) {
                    return path
                }
            }
        }
        return nil
    }

    private static let allowedFieldKeys = Set(fieldDefs.map { $0.id })

    private static func runInfo(binary: String, args: [String], timeout: TimeInterval = 8) -> String {
        let result = ProcessUtility.run(executable: binary, arguments: args, timeout: timeout)
        guard result.launchError == nil, !result.timedOut, result.exitCode == 0 else {
            return ""
        }
        return result.stdout
    }

    func startAutoRefresh(interval: TimeInterval = 5) {
        stopAutoRefresh()
        let timer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
            guard let self, !self.isPaused else { return }
            self.readAll(quiet: true)
        }
        RunLoop.main.add(timer, forMode: .common)
        refreshTimer = timer
    }

    func stopAutoRefresh() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }

    func readAll(quiet: Bool = false, completion: ((DeviceReadOutcome) -> Void)? = nil) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.readAll(quiet: quiet, completion: completion)
            }
            return
        }
        if quiet && isPaused {
            return
        }
        if let completion {
            pendingCompletions.append(completion)
        }
        if !quiet {
            isLoading = true
            status = "正在读取设备信息…"
        }
        guard !isReading else { return }
        isReading = true

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            guard let binary = Self.locateBinary() else {
                let messageKey = "未找到 ideviceinfo，请先安装 libimobiledevice"
                DispatchQueue.main.async {
                    self.isReading = false
                    self.isLoading = false
                    self.status = messageKey
                    self.fields = []
                    self.deliverCompletions(.failure(messageKey))
                }
                return
            }

            let simpleOutput = Self.runInfo(binary: binary, args: ["-s"])
            let pairedOutput: String
            if simpleOutput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                pairedOutput = ""
            } else {
                pairedOutput = Self.runInfo(binary: binary, args: [])
            }

            var dict: [String: String] = [:]
            func mergeOutput(_ text: String) {
                for line in text.split(separator: "\n") {
                    let parts = line.split(separator: ":", maxSplits: 1)
                    guard parts.count == 2 else { continue }
                    let key = parts[0].trimmingCharacters(in: .whitespacesAndNewlines)
                    let value = parts[1].trimmingCharacters(in: .whitespacesAndNewlines)
                    if Self.allowedFieldKeys.contains(key) && !value.isEmpty {
                        dict[key] = value
                    }
                }
            }
            mergeOutput(simpleOutput)
            mergeOutput(pairedOutput)

            DispatchQueue.main.async {
                self.isReading = false
                self.isLoading = false
                guard !dict.isEmpty else {
                    let messageKey = "未检测到设备，请连接设备并信任此电脑（恢复/DFU 模式无法读取）"
                    self.status = messageKey
                    self.fields = []
                    self.deliverCompletions(.failure(messageKey))
                    return
                }

                var result: [DeviceInfoField] = []
                for item in Self.fieldDefs {
                    var value = dict[item.id] ?? "未知"
                    if item.id == "ActivationState" {
                        switch value {
                        case "Activated", "FactoryActivated", "WildcardActivated":
                            value = "已激活 ✅"
                        case "Unactivated", "Not Activated", "Unlocked":
                            value = "未激活 ⚠️"
                        default:
                            value = "未知"
                        }
                    } else if item.id == "UniqueChipID" {
                        value = Self.formatECID(value)
                    } else if item.id == "ProductTypeName" {
                        value = Self.friendlyName(for: dict["ProductType"] ?? "")
                    }
                    result.append(DeviceInfoField(id: item.id, label: item.label, value: value))
                }
                self.fields = result
                let productType = dict["ProductType"] ?? ""
                let modelDisplay = LanguageManager.isEnglish
                    ? (productType.isEmpty ? LanguageManager.tr("未知型号") : productType)
                    : Self.friendlyName(for: productType)
                let versionDisplay = dict["ProductVersion"] ?? ""
                let summary = versionDisplay.isEmpty ? modelDisplay : "\(modelDisplay) (iOS \(versionDisplay))"
                let criticalKeys = ["ActivationState", "ProductType", "SerialNumber"]
                let missingCount = criticalKeys.filter { dict[$0] == nil }.count
                if missingCount == 0 {
                    self.status = "读取成功"
                    self.deliverCompletions(.success(summary))
                } else {
                    self.status = "部分字段未读到：请在设备上点击「信任此电脑」后重新刷新"
                    self.deliverCompletions(.partial(summary))
                }
            }
        }
    }

    private func deliverCompletions(_ outcome: DeviceReadOutcome) {
        let callbacks = pendingCompletions
        pendingCompletions.removeAll()
        if let first = callbacks.first {
            first(outcome)
        }
    }

    private static func formatECID(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.lowercased().hasPrefix("0x"),
           let value = UInt64(trimmed.dropFirst(2), radix: 16) {
            return String(format: "0x%016llX", value)
        }
        guard let value = UInt64(trimmed) else { return "未知" }
        return String(format: "0x%016llX", value)
    }

    private static func friendlyName(for productType: String) -> String {
        let map: [String: String] = [
            "iPhone1,1": "iPhone 2G",
            "iPhone1,2": "iPhone 3G",
            "iPhone2,1": "iPhone 3GS",
            "iPhone3,1": "iPhone 4（GSM）",
            "iPhone3,2": "iPhone 4（GSM Rev A）",
            "iPhone3,3": "iPhone 4（CDMA）",
            "iPhone4,1": "iPhone 4S",
            "iPhone5,1": "iPhone 5（GSM）",
            "iPhone5,2": "iPhone 5（Global）",
            "iPhone5,3": "iPhone 5C（GSM）",
            "iPhone5,4": "iPhone 5C（Global）",
            "iPhone6,1": "iPhone 5S（GSM）",
            "iPhone6,2": "iPhone 5S（Global）",
            "iPhone7,1": "iPhone 6 Plus",
            "iPhone7,2": "iPhone 6",
            "iPhone8,1": "iPhone 6S",
            "iPhone8,2": "iPhone 6S Plus",
            "iPhone8,4": "iPhone SE（第 1 代）",
            "iPhone9,1": "iPhone 7（Global）",
            "iPhone9,2": "iPhone 7 Plus（Global）",
            "iPhone9,3": "iPhone 7（GSM）",
            "iPhone9,4": "iPhone 7 Plus（GSM）",
            "iPhone10,1": "iPhone 8（Global）",
            "iPhone10,2": "iPhone 8 Plus（Global）",
            "iPhone10,3": "iPhone X（Global）",
            "iPhone10,4": "iPhone 8（GSM）",
            "iPhone10,5": "iPhone 8 Plus（GSM）",
            "iPhone10,6": "iPhone X（GSM）",
            "iPhone11,2": "iPhone XS",
            "iPhone11,4": "iPhone XS Max（中国版）",
            "iPhone11,6": "iPhone XS Max",
            "iPhone11,8": "iPhone XR",
            "iPhone12,1": "iPhone 11",
            "iPhone12,3": "iPhone 11 Pro",
            "iPhone12,5": "iPhone 11 Pro Max",
            "iPhone12,8": "iPhone SE（第 2 代）",
            "iPhone13,1": "iPhone 12 mini",
            "iPhone13,2": "iPhone 12",
            "iPhone13,3": "iPhone 12 Pro",
            "iPhone13,4": "iPhone 12 Pro Max",
            "iPhone14,2": "iPhone 13 Pro",
            "iPhone14,3": "iPhone 13 Pro Max",
            "iPhone14,4": "iPhone 13 mini",
            "iPhone14,5": "iPhone 13",
            "iPhone14,6": "iPhone SE（第 3 代）",
            "iPhone14,7": "iPhone 14",
            "iPhone14,8": "iPhone 14 Plus",
            "iPhone15,2": "iPhone 14 Pro",
            "iPhone15,3": "iPhone 14 Pro Max",
            "iPhone15,4": "iPhone 15",
            "iPhone15,5": "iPhone 15 Plus",
            "iPhone16,1": "iPhone 15 Pro",
            "iPhone16,2": "iPhone 15 Pro Max",
            "iPhone17,1": "iPhone 16 Pro",
            "iPhone17,2": "iPhone 16 Pro Max",
            "iPhone17,3": "iPhone 16",
            "iPhone17,4": "iPhone 16 Plus",
            "iPhone17,5": "iPhone 16e",
            "iPad1,1": "iPad 1",
            "iPad2,1": "iPad 2（Wi-Fi）",
            "iPad2,2": "iPad 2（GSM）",
            "iPad2,3": "iPad 2（CDMA）",
            "iPad2,4": "iPad 2（Wi-Fi Rev A）",
            "iPad2,5": "iPad mini 1（Wi-Fi）",
            "iPad2,6": "iPad mini 1（GSM）",
            "iPad2,7": "iPad mini 1（Global）",
            "iPad3,1": "iPad 3（Wi-Fi）",
            "iPad3,2": "iPad 3（CDMA）",
            "iPad3,3": "iPad 3（GSM）",
            "iPad3,4": "iPad 4（Wi-Fi）",
            "iPad3,5": "iPad 4（GSM）",
            "iPad3,6": "iPad 4（Global）",
            "iPad4,1": "iPad Air 1（Wi-Fi）",
            "iPad4,2": "iPad Air 1（Cellular）",
            "iPad4,3": "iPad Air 1（中国版）",
            "iPad4,4": "iPad mini 2（Wi-Fi）",
            "iPad4,5": "iPad mini 2（Cellular）",
            "iPad4,6": "iPad mini 2（中国版）",
            "iPad4,7": "iPad mini 3（Wi-Fi）",
            "iPad4,8": "iPad mini 3（Cellular）",
            "iPad4,9": "iPad mini 3（中国版）",
            "iPad5,1": "iPad mini 4（Wi-Fi）",
            "iPad5,2": "iPad mini 4（Cellular）",
            "iPad5,3": "iPad Air 2（Wi-Fi）",
            "iPad5,4": "iPad Air 2（Cellular）",
            "iPad6,3": "iPad Pro 9.7 英寸（Wi-Fi）",
            "iPad6,4": "iPad Pro 9.7 英寸（Cellular）",
            "iPad6,7": "iPad Pro 12.9 英寸（Wi-Fi）",
            "iPad6,8": "iPad Pro 12.9 英寸（Cellular）",
            "iPad6,11": "iPad 5（Wi-Fi）",
            "iPad6,12": "iPad 5（Cellular）",
            "iPad7,1": "iPad Pro 12.9 英寸（第 2 代 Wi-Fi）",
            "iPad7,2": "iPad Pro 12.9 英寸（第 2 代 Cellular）",
            "iPad7,3": "iPad Pro 10.5 英寸（Wi-Fi）",
            "iPad7,4": "iPad Pro 10.5 英寸（Cellular）",
            "iPad7,5": "iPad 6（Wi-Fi）",
            "iPad7,6": "iPad 6（Cellular）",
            "iPad7,11": "iPad 7（Wi-Fi）",
            "iPad7,12": "iPad 7（Cellular）",
            "iPad8,1": "iPad Pro 11 英寸（Wi-Fi）",
            "iPad8,2": "iPad Pro 11 英寸（Wi-Fi 6GB）",
            "iPad8,3": "iPad Pro 11 英寸（Cellular）",
            "iPad8,4": "iPad Pro 11 英寸（Cellular 6GB）",
            "iPad8,5": "iPad Pro 12.9 英寸（第 3 代 Wi-Fi）",
            "iPad8,6": "iPad Pro 12.9 英寸（第 3 代 Wi-Fi 6GB）",
            "iPad8,7": "iPad Pro 12.9 英寸（第 3 代 Cellular）",
            "iPad8,8": "iPad Pro 12.9 英寸（第 3 代 Cellular 6GB）",
            "iPad8,9": "iPad Pro 11 英寸（第 2 代 Wi-Fi）",
            "iPad8,10": "iPad Pro 11 英寸（第 2 代 Cellular）",
            "iPad8,11": "iPad Pro 12.9 英寸（第 4 代 Wi-Fi）",
            "iPad8,12": "iPad Pro 12.9 英寸（第 4 代 Cellular）",
            "iPad11,1": "iPad mini 5（Wi-Fi）",
            "iPad11,2": "iPad mini 5（Cellular）",
            "iPad11,3": "iPad Air 3（Wi-Fi）",
            "iPad11,4": "iPad Air 3（Cellular）",
            "iPad11,6": "iPad 8（Wi-Fi）",
            "iPad11,7": "iPad 8（Cellular）",
            "iPad12,1": "iPad 9（Wi-Fi）",
            "iPad12,2": "iPad 9（Cellular）",
            "iPad13,1": "iPad Air 4（Wi-Fi）",
            "iPad13,2": "iPad Air 4（Cellular）",
            "iPad13,4": "iPad Pro 11 英寸（第 3 代 Wi-Fi）",
            "iPad13,5": "iPad Pro 11 英寸（第 3 代 Wi-Fi 16GB）",
            "iPad13,6": "iPad Pro 11 英寸（第 3 代 Cellular）",
            "iPad13,7": "iPad Pro 11 英寸（第 3 代 Cellular 16GB）",
            "iPad13,8": "iPad Pro 12.9 英寸（第 5 代 Wi-Fi）",
            "iPad13,9": "iPad Pro 12.9 英寸（第 5 代 Wi-Fi 16GB）",
            "iPad13,10": "iPad Pro 12.9 英寸（第 5 代 Cellular）",
            "iPad13,11": "iPad Pro 12.9 英寸（第 5 代 Cellular 16GB）",
            "iPad13,16": "iPad Air 5（Wi-Fi）",
            "iPad13,17": "iPad Air 5（Cellular）",
            "iPad13,18": "iPad 10（Wi-Fi）",
            "iPad13,19": "iPad 10（Cellular）",
            "iPad14,1": "iPad mini 6（Wi-Fi）",
            "iPad14,2": "iPad mini 6（Cellular）",
            "iPad14,3": "iPad Pro 11 英寸（第 4 代 Wi-Fi）",
            "iPad14,4": "iPad Pro 11 英寸（第 4 代 Cellular）",
            "iPad14,5": "iPad Pro 12.9 英寸（第 6 代 Wi-Fi）",
            "iPad14,6": "iPad Pro 12.9 英寸（第 6 代 Cellular）",
            "iPad14,8": "iPad Air 11 英寸（M2 Wi-Fi）",
            "iPad14,9": "iPad Air 11 英寸（M2 Cellular）",
            "iPad14,10": "iPad Air 13 英寸（M2 Wi-Fi）",
            "iPad14,11": "iPad Air 13 英寸（M2 Cellular）",
            "iPad16,1": "iPad mini（A17 Pro Wi-Fi）",
            "iPad16,2": "iPad mini（A17 Pro Cellular）",
            "iPad16,3": "iPad Pro 11 英寸（M4 Wi-Fi）",
            "iPad16,4": "iPad Pro 11 英寸（M4 Cellular）",
            "iPad16,5": "iPad Pro 12.9 英寸（M4 Wi-Fi）",
            "iPad16,6": "iPad Pro 12.9 英寸（M4 Cellular）",
            "iPod1,1": "iPod touch 1",
            "iPod2,1": "iPod touch 2",
            "iPod3,1": "iPod touch 3",
            "iPod4,1": "iPod touch 4",
            "iPod5,1": "iPod touch 5",
            "iPod7,1": "iPod touch 6",
            "iPod9,1": "iPod touch 7"
        ]
        return map[productType] ?? "未知型号"
    }
}

enum ScriptInputKind: Equatable {
    case notice
    case text
    case password
    case confirmYN
    case confirmYes
    case pressEnter
}

enum DialogSeverity: Equatable {
    case informational
    case warning
    case critical
}

enum DialogRole: Equatable {
    case interactive(runID: UUID)
    case confirmation
    case result(runID: UUID?)
    case notice
}

struct AppDialog: Identifiable {
    let id = UUID()
    var kind: ScriptInputKind
    var role: DialogRole = .notice
    var title: String
    var message: String = ""
    var severity: DialogSeverity = .informational
    var prompt: String = ""
    var confirmTitle: String = "确定"
    var secondaryTitle: String? = nil
    var primaryValue: String = ""
    var dedupeKey: String? = nil
    var onPrimary: ((String) -> Void)? = nil
    var onSecondary: (() -> Void)? = nil
}

private struct RunTracker {
    let runID: UUID
    let arg: String
    let actionTitle: String
    let syncTarget: String?
    var wasStoppedByUser = false
    var wasCancelledByUser = false
    var sawErrorLines: [String] = []
    var sawCydiaNoStashMissing = false
    var sawKok3shi9Cancelled = false
    var sawKok3shi9SkippedReboot = false
    var sawKok3shi9Unsupported = false
    var sawBruteForceUnsupported = false
    var sawMovedToMedia = false
}

class ScriptRunner: ObservableObject {
    @Published var displayText: String = ""
    @Published var isRunning: Bool = false
    @Published private(set) var activeDialog: AppDialog?
    @Published private(set) var requestCloseAuxiliarySheet: Bool = false
    @Published private(set) var isDismissingDialog: Bool = false
    @Published private(set) var hasQueuedDialogs: Bool = false
    @Published var deviceState: DeviceState = .disconnected

    var transitionDelay: TimeInterval = 0.25

    var isModalBusy: Bool {
        activeDialog != nil || hasQueuedDialogs || isDismissingDialog || requestCloseAuxiliarySheet
    }

    var isActionBlocked: Bool {
        isRunning || isModalBusy
    }

    var queuedDialogCount: Int {
        dialogQueue.count
    }

    var isInTransitionCooldown: Bool {
        isDismissingDialog
    }

    private var dialogQueue: [AppDialog] = [] {
        didSet {
            let nonEmpty = !dialogQueue.isEmpty
            if hasQueuedDialogs != nonEmpty {
                hasQueuedDialogs = nonEmpty
            }
        }
    }
    private var shownDialogKeys = Set<String>()
    private var resolvedDialogIDs = Set<UUID>()
    private var transitionGeneration: UInt64 = 0
    private var externalModalPresented = false

    enum ProcessBlockTarget {
        case aisiAssistant
        case finder
    }

    private let monitoringEnabled: Bool
    private var monitorTimer: Timer?
    private var processBlockTimer: Timer?
    private var launchObserver: NSObjectProtocol?
    private let processBlockQueue = DispatchQueue(label: "com.rlyuu.sshrd.process-block", qos: .utility)
    private var finderCloseInFlight = false
    private var finderAuthDenied = false
    private var deviceCheckInFlight = false
    private let processLock = NSLock()
    private var currentProcess: Process?
    private var inputPipe: Pipe?
    private var stopRequestedBeforeLaunch = false
    private var currentRunID: UUID?
    private var activeRunTracker: RunTracker?
    private var inputTriggered: Bool = false
    private var promptScanBuffer: String = ""
    private var lastPromptTime: [String: Date] = [:]
    private static let promptCooldown: TimeInterval = 1.2

    private let bufferLock = NSLock()
    private var textBuffer: String = ""
    private var flushTimer: Timer?

    private static let maxConsoleLength = 200_000
    private static let flushThreshold = 2048

    private lazy var cachedScriptFolder: String? = Self.locateScriptFolder()
    private lazy var cachedArch: String = Self.detectArch()

    init(startMonitoring: Bool = true) {
        self.monitoringEnabled = startMonitoring
        if startMonitoring {
            if let folderPath = cachedScriptFolder {
                DispatchQueue.global(qos: .utility).async {
                    let task = Process()
                    task.executableURL = URL(fileURLWithPath: "/bin/chmod")
                    task.arguments = ["-R", "755", folderPath]
                    try? task.run()
                    task.waitUntilExit()
                }
            }
            startDeviceMonitoring()
            checkUSBDeviceState()
            startProcessBlocking()
            let timer = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in
                self?.flushText()
            }
            RunLoop.main.add(timer, forMode: .common)
            flushTimer = timer
        }
    }

    deinit {
        monitorTimer?.invalidate()
        processBlockTimer?.invalidate()
        flushTimer?.invalidate()
        if let launchObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(launchObserver)
        }
        processLock.lock()
        let process = currentProcess
        processLock.unlock()
        if let process {
            ProcessUtility.terminateProcessTree(process)
        }
    }

    func setProcessBlock(_ target: ProcessBlockTarget, enabled: Bool) {
        let key: String
        switch target {
        case .aisiAssistant:
            key = "sshrd.blockAisiAssistant"
        case .finder:
            key = "sshrd.blockFinder"
            processBlockQueue.async { [weak self] in
                self?.finderAuthDenied = false
            }
        }
        UserDefaults.standard.set(enabled, forKey: key)
        if enabled && monitoringEnabled {
            terminateBlockedApplications(target)
        }
    }

    static func isAisiAssistantIdentifier(bundleID: String?, localizedName: String?) -> Bool {
        let exactBundleIDs: Set<String> = [
            "cn.i4tools.mac",
            "com.i4tools.mac",
            "cn.i4.i4tools",
            "com.i4.i4tools"
        ]
        if let rawID = bundleID?.lowercased() {
            if exactBundleIDs.contains(rawID) || rawID.contains("i4tools") {
                return true
            }
        }
        if let rawName = localizedName?.lowercased() {
            if rawName.contains("爱思助手") || rawName.contains("i4tools") {
                return true
            }
        }
        return false
    }

    private func startProcessBlocking() {
        launchObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didLaunchApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self,
                  UserDefaults.standard.bool(forKey: "sshrd.blockAisiAssistant"),
                  let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
                  Self.isAisiAssistantIdentifier(bundleID: app.bundleIdentifier, localizedName: app.localizedName) else {
                return
            }
            self.terminateRunningApplication(app)
        }

        let timer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.enforceProcessBlocks()
        }
        RunLoop.main.add(timer, forMode: .common)
        processBlockTimer = timer
        enforceProcessBlocks()
    }

    private func enforceProcessBlocks() {
        if UserDefaults.standard.bool(forKey: "sshrd.blockAisiAssistant") {
            terminateBlockedApplications(.aisiAssistant)
        }
        if UserDefaults.standard.bool(forKey: "sshrd.blockFinder") {
            closeDeviceFinderWindows()
        }
    }

    private func terminateBlockedApplications(_ target: ProcessBlockTarget) {
        switch target {
        case .aisiAssistant:
            for app in NSWorkspace.shared.runningApplications
            where Self.isAisiAssistantIdentifier(bundleID: app.bundleIdentifier, localizedName: app.localizedName) {
                terminateRunningApplication(app)
            }
        case .finder:
            closeDeviceFinderWindows()
        }
    }

    private func terminateRunningApplication(_ app: NSRunningApplication) {
        _ = app.terminate()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            if !app.isTerminated {
                _ = app.forceTerminate()
            }
        }
    }

    private func closeDeviceFinderWindows() {
        let finderRunning = NSWorkspace.shared.runningApplications.contains {
            $0.bundleIdentifier == "com.apple.finder"
        }
        guard finderRunning else { return }

        processBlockQueue.async { [weak self] in
            guard let self, !self.finderCloseInFlight, !self.finderAuthDenied else { return }
            self.finderCloseInFlight = true
            defer { self.finderCloseInFlight = false }

            let script = #"""
tell application "Finder"
    set windowList to every Finder window
    repeat with aWindow in windowList
        set shouldClose to false
        try
            set wName to name of aWindow
            set hasPath to false
            try
                set p to POSIX path of ((target of aWindow) as alias)
                if p is not "" then set hasPath to true
            end try
            if (not hasPath) and ((wName contains "iPhone") or (wName contains "iPad") or (wName contains "iPod") or (wName is "")) then
                set shouldClose to true
            end if
        end try
        if shouldClose then
            try
                close aWindow
            end try
        end if
    end repeat
end tell
"""#
            let result = ProcessUtility.run(
                executable: "/usr/bin/osascript",
                arguments: ["-e", script],
                timeout: 2
            )
            let errLower = result.stderr.lowercased()
            if errLower.contains("-1743") || errLower.contains("not authorized") {
                self.finderAuthDenied = true
            }
        }
    }

    private func flushText() {
        bufferLock.lock()
        guard !textBuffer.isEmpty else {
            bufferLock.unlock()
            return
        }
        let chunk = textBuffer
        textBuffer = ""
        bufferLock.unlock()

        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.displayText += chunk
            if self.displayText.count > Self.maxConsoleLength {
                self.displayText = String(self.displayText.suffix(Self.maxConsoleLength / 2))
            }
        }
    }

    func appendOutput(_ text: String) {
        bufferLock.lock()
        textBuffer += text
        let shouldFlush = textBuffer.count > Self.flushThreshold
        bufferLock.unlock()
        if shouldFlush { flushText() }
    }

    func clearOutput() {
        bufferLock.lock()
        textBuffer = ""
        bufferLock.unlock()
        displayText = ""
        promptScanBuffer = ""
        lastPromptTime.removeAll()
    }

    private func startDeviceMonitoring() {
        let timer = Timer(timeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.checkUSBDeviceState()
        }
        RunLoop.main.add(timer, forMode: .common)
        monitorTimer = timer
    }

    func checkUSBDeviceState() {
        guard !deviceCheckInFlight, !isRunning else { return }
        deviceCheckInFlight = true
        DispatchQueue.global(qos: .background).async { [weak self] in
            let newState = Self.detectDeviceState()
            DispatchQueue.main.async {
                guard let self else { return }
                self.deviceCheckInFlight = false
                if !self.isRunning {
                    self.deviceState = newState
                }
            }
        }
    }

    private static func detectDeviceState() -> DeviceState {
        let ioreg = ProcessUtility.run(executable: "/usr/sbin/ioreg", arguments: ["-p", "IOUSB", "-l", "-w", "0"], timeout: 2).combinedOutput
        let ioregLower = ioreg.lowercased()
        let isPongo = ioregLower.contains("pongoos usb device")
        let ioregAppleMobile = ioregLower.contains("apple mobile device") ||
            ioregLower.contains("mobile device (recovery mode)") ||
            ioregLower.contains("iphone") || ioregLower.contains("ipad") || ioregLower.contains("ipod")
        let ioregAppleUSB = ioregAppleMobile || ioregLower.contains("apple usb device")

        let recoveryOutput = bundledTool(named: "irecovery").map {
            ProcessUtility.run(executable: $0, arguments: ["-q"], timeout: 2).combinedOutput
        } ?? ""
        let recoveryLower = recoveryOutput.lowercased()
        let connectedToIRecovery = !recoveryLower.isEmpty &&
            !recoveryLower.contains("unable to connect") &&
            !recoveryLower.contains("no device") &&
            !recoveryLower.contains("error:")
        let isRecovery = connectedToIRecovery && recoveryLower.contains("mode: recovery")
        let isDFU = connectedToIRecovery && recoveryLower.contains("mode: dfu")
        let isPwned = connectedToIRecovery &&
            (recoveryLower.contains("pwnd") || recoveryLower.contains("pwn dfu") || recoveryLower.contains("pwned"))
        let isT2Pwned = isPwned && (recoveryLower.contains("t2") || recoveryLower.contains("t8012"))

        let normalOutput = bundledTool(named: "ideviceinfo").map {
            ProcessUtility.run(executable: $0, arguments: ["-s"], timeout: 2).combinedOutput
        } ?? ""
        let isNormal = normalOutput.contains("UniqueDeviceID:") || normalOutput.contains("ProductType:")

        let sshInfo = probeSSHCapabilities()
        if sshInfo.mountedRamdisk { return .ramdisk }
        if sshInfo.reachable && (isPongo || sshInfo.normalSSH || sshInfo.ramdiskSSH) { return .sshReady }
        if isT2Pwned { return .tPwnDFU }
        if isPwned && isDFU { return .pwnDFU }
        if isPongo { return .pongoOS }
        if isDFU || ioregLower.contains("dfu mode") { return .dfu }
        if isRecovery || ioregLower.contains("recovery mode") { return .recovery }
        if isNormal { return .normal }
        if ioregAppleUSB { return .appleUSB }
        return .disconnected
    }

    private struct SSHProbeInfo {
        var reachable = false
        var mountedRamdisk = false
        var normalSSH = false
        var ramdiskSSH = false
    }

    private static func probeSSHCapabilities() -> SSHProbeInfo {
        guard let sshpass = bundledTool(named: "sshpass"),
              FileManager.default.isExecutableFile(atPath: "/usr/bin/ssh") else {
            return SSHProbeInfo()
        }

        let probeCmd = "test -d /System/Library && echo R=1; test -f /mnt1/System/Library/CoreServices/SystemVersion.plist && echo M=1; test -d /var/mobile && echo N=1; (test -x /usr/bin/mount_filesystems || test -d /mnt1) && echo D=1; true"

        for port: UInt16 in [2222, 44] {
            guard ProcessUtility.isLocalTCPPortOpen(port) else { continue }
            for user in ["root", "mobile"] {
                let result = ProcessUtility.run(
                    executable: sshpass,
                    arguments: [
                        "-p", "alpine", "/usr/bin/ssh", "-T",
                        "-o", "StrictHostKeyChecking=no",
                        "-o", "UserKnownHostsFile=/dev/null",
                        "-o", "HostKeyAlgorithms=+ssh-rsa,ssh-dss",
                        "-o", "PubkeyAcceptedKeyTypes=+ssh-rsa,ssh-dss",
                        "-o", "ConnectTimeout=1",
                        "-p", String(port), "\(user)@127.0.0.1", probeCmd
                    ],
                    timeout: 2
                )
                guard !result.timedOut, result.exitCode == 0 else { continue }
                let out = result.stdout
                if out.contains("R=1") || out.contains("M=1") || out.contains("D=1") {
                    return SSHProbeInfo(
                        reachable: out.contains("R=1"),
                        mountedRamdisk: out.contains("M=1"),
                        normalSSH: out.contains("N=1"),
                        ramdiskSSH: out.contains("D=1")
                    )
                }
            }
        }
        return SSHProbeInfo()
    }

    func setAuxiliarySheetPresented(_ presented: Bool) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.setAuxiliarySheetPresented(presented)
            }
            return
        }
        let wasPresented = externalModalPresented
        externalModalPresented = presented
        if !presented {
            requestCloseAuxiliarySheet = false
            if wasPresented {
                beginCooldown()
            } else {
                presentNextDialogIfIdle()
            }
        }
    }

    func enqueueDialog(_ dialog: AppDialog) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in self?.enqueueDialog(dialog) }
            return
        }

        if case .interactive(let runID) = dialog.role, currentRunID != runID {
            return
        }

        if dialog.role == .confirmation {
            let hasExistingConfirmation = activeDialog?.role == .confirmation ||
                dialogQueue.contains { $0.role == .confirmation }
            guard !hasExistingConfirmation else { return }
        }

        if let key = dialog.dedupeKey {
            guard !shownDialogKeys.contains(key),
                  activeDialog?.dedupeKey != key,
                  !dialogQueue.contains(where: { $0.dedupeKey == key }) else {
                return
            }
            shownDialogKeys.insert(key)
        }

        dialogQueue.append(dialog)
        presentNextDialogIfIdle()
    }

    func enqueueNotice(
        key: String? = nil,
        title: String,
        message: String,
        severity: DialogSeverity = .informational,
        confirmTitle: String = "确定",
        onConfirm: (() -> Void)? = nil
    ) {
        enqueueDialog(AppDialog(
            kind: .notice,
            role: .notice,
            title: title,
            message: message,
            severity: severity,
            confirmTitle: LanguageManager.tr(confirmTitle),
            dedupeKey: key,
            onPrimary: { _ in onConfirm?() }
        ))
    }

    func enqueueResult(
        runID: UUID?,
        title: String,
        message: String,
        severity: DialogSeverity,
        confirmTitle: String = "确定",
        secondaryTitle: String? = nil,
        onConfirm: (() -> Void)? = nil
    ) {
        let key = runID.map { "run_result_\($0.uuidString)" }
        enqueueDialog(AppDialog(
            kind: .notice,
            role: .result(runID: runID),
            title: title,
            message: message,
            severity: severity,
            confirmTitle: LanguageManager.tr(confirmTitle),
            secondaryTitle: secondaryTitle.map { LanguageManager.tr($0) },
            dedupeKey: key,
            onPrimary: { _ in onConfirm?() },
            onSecondary: nil
        ))
    }

    func requestConfirmation(title: String, message: String, onConfirm: @escaping () -> Void) {
        guard !isRunning else { return }
        enqueueDialog(AppDialog(
            kind: .notice,
            role: .confirmation,
            title: title,
            message: message,
            severity: .warning,
            confirmTitle: LanguageManager.tr("确定"),
            secondaryTitle: LanguageManager.tr("取消"),
            onPrimary: { _ in onConfirm() }
        ))
    }

    private func presentNextDialogIfIdle() {
        guard !dialogQueue.isEmpty else { return }
        if externalModalPresented {
            if !requestCloseAuxiliarySheet {
                requestCloseAuxiliarySheet = true
            }
            return
        }
        guard activeDialog == nil, !isDismissingDialog else { return }
        activeDialog = dialogQueue.removeFirst()
    }

    private func beginCooldown() {
        transitionGeneration &+= 1
        let generation = transitionGeneration
        isDismissingDialog = true
        DispatchQueue.main.asyncAfter(deadline: .now() + transitionDelay) { [weak self] in
            guard let self, self.transitionGeneration == generation else { return }
            self.isDismissingDialog = false
            self.presentNextDialogIfIdle()
        }
    }

    private func markDialogResolved(_ id: UUID) -> Bool {
        if resolvedDialogIDs.count > 128 {
            resolvedDialogIDs.removeAll()
        }
        return resolvedDialogIDs.insert(id).inserted
    }

    func finishDialog(primary: Bool, text: String = "") {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.finishDialog(primary: primary, text: text)
            }
            return
        }
        guard let dialog = activeDialog, markDialogResolved(dialog.id) else { return }
        activeDialog = nil
        beginCooldown()
        if primary {
            let value: String
            switch dialog.kind {
            case .text, .password:
                value = text
            default:
                value = dialog.primaryValue
            }
            dialog.onPrimary?(value)
        } else {
            dialog.onSecondary?()
        }
    }

    func dismissActiveDialog(matching id: UUID? = nil) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.dismissActiveDialog(matching: id)
            }
            return
        }
        guard let dialog = activeDialog else { return }
        if let id, dialog.id != id { return }
        guard markDialogResolved(dialog.id) else { return }
        activeDialog = nil
        beginCooldown()
        dialog.onSecondary?()
    }

    func purgeInteractiveDialogs(for runID: UUID? = nil) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.purgeInteractiveDialogs(for: runID)
            }
            return
        }
        let matchesTarget: (AppDialog) -> Bool = { dialog in
            switch dialog.role {
            case .interactive(let dialogRunID):
                return runID == nil || dialogRunID == runID
            default:
                return false
            }
        }
        var clearedActive = false
        if let dialog = activeDialog, matchesTarget(dialog) {
            _ = markDialogResolved(dialog.id)
            activeDialog = nil
            clearedActive = true
        }
        dialogQueue.removeAll(where: matchesTarget)
        inputTriggered = false
        promptScanBuffer = ""
        if clearedActive {
            beginCooldown()
        }
    }

    func submitUserInput(_ text: String, kind: ScriptInputKind, runID: UUID? = nil) {
        if let runID, currentRunID != runID { return }
        processLock.lock()
        let process = currentProcess
        let handle = inputPipe?.fileHandleForWriting
        processLock.unlock()

        if process?.isRunning == true, let handle {
            let line = text + "\n"
            if let data = line.data(using: .utf8) {
                do {
                    try handle.write(contentsOf: data)
                } catch {
                    appendOutput("[ERR] 无法写入脚本输入：\(error.localizedDescription)\n")
                }
            }
        }
        appendOutput("[System] → 已回复: \(kind == .password ? "(密码)" : (text.isEmpty ? "(回车)" : text))\n")
        inputTriggered = false
        promptScanBuffer = ""
    }

    func cancelUserInput(for runID: UUID? = nil) {
        if let runID, currentRunID != runID { return }
        activeRunTracker?.wasCancelledByUser = true
        purgeInteractiveDialogs(for: runID ?? currentRunID)
        appendOutput("[System] 已取消输入，正在终止当前任务...\n")

        processLock.lock()
        let process = currentProcess
        let pipe = inputPipe
        inputPipe = nil
        processLock.unlock()

        try? pipe?.fileHandleForWriting.close()
        if let process, process.isRunning {
            DispatchQueue.global(qos: .userInitiated).async {
                ProcessUtility.terminateProcessTree(process)
            }
        }
    }

    func stopCurrentProcess() {
        guard isRunning else { return }
        processLock.lock()
        stopRequestedBeforeLaunch = true
        let process = currentProcess
        let pipe = inputPipe
        inputPipe = nil
        processLock.unlock()

        activeRunTracker?.wasStoppedByUser = true
        appendOutput("[System] 正在停止当前任务并清理子进程...\n")
        purgeInteractiveDialogs(for: currentRunID)
        try? pipe?.fileHandleForWriting.close()

        if let process, process.isRunning {
            DispatchQueue.global(qos: .userInitiated).async {
                ProcessUtility.terminateProcessTree(process)
            }
        }
    }

    static func bundledTool(named name: String) -> String? {
        guard let folder = locateScriptFolder() else { return nil }
        let darwin = (folder as NSString).appendingPathComponent("Darwin")
        let requestedArch = detectArch()
        var architectures = [requestedArch]
        let markerPath = (darwin as NSString).appendingPathComponent(requestedArch)
        var isDir: ObjCBool = false
        if FileManager.default.fileExists(atPath: markerPath, isDirectory: &isDir),
           !isDir.boolValue,
           var marker = try? String(contentsOfFile: markerPath, encoding: .utf8) {
            marker = marker.trimmingCharacters(in: .whitespacesAndNewlines)
            if !marker.isEmpty { architectures.insert(marker, at: 0) }
        }
        architectures.append("x86_64")

        var seen = Set<String>()
        for architecture in architectures where seen.insert(architecture).inserted {
            let candidate = (darwin as NSString).appendingPathComponent("\(architecture)/\(name)")
            if FileManager.default.isExecutableFile(atPath: candidate) {
                return candidate
            }
        }
        return nil
    }

    static func locateScriptFolder() -> String? {
        if let resourcePath = Bundle.main.resourcePath {
            let scriptPath = (resourcePath as NSString).appendingPathComponent("SSHRD_Script_501/sshrd.sh")
            if FileManager.default.fileExists(atPath: scriptPath) {
                return (resourcePath as NSString).appendingPathComponent("SSHRD_Script_501")
            }
        }
        if let path = Bundle.main.path(forResource: "sshrd", ofType: "sh") {
            return (path as NSString).deletingLastPathComponent
        }
        if let path = Bundle.main.path(forResource: "sshrd", ofType: "sh", inDirectory: "SSHRD_Script_501") {
            return (path as NSString).deletingLastPathComponent
        }
        return nil
    }

    static func detectArch() -> String {
        let result = ProcessUtility.run(executable: "/usr/bin/uname", arguments: ["-m"], timeout: 2)
        let arch = result.stdout.trimmingCharacters(in: .whitespacesAndNewlines)
        return arch.isEmpty ? "arm64" : arch
    }

    static func isValidIOSVersion(_ version: String) -> Bool {
        let pattern = #"^\d+\.\d+(\.\d+)?$"#
        return version.range(of: pattern, options: .regularExpression) != nil
    }

    func buildRamdisk(version: String, actionTitle: String) {
        let trimmed = version.trimmingCharacters(in: .whitespacesAndNewlines)
        guard Self.isValidIOSVersion(trimmed) else {
            appendOutput("[ERR] 无效的 iOS 版本号：\(version)\n")
            enqueueResult(
                runID: nil,
                title: Self.formattedActionTitle("%@ 失败", actionTitle),
                message: LanguageManager.tr("iOS 版本格式无效，请输入如 10.0.1 或 15.6 的版本号。"),
                severity: .warning
            )
            return
        }
        runInternalScript(arg: trimmed, actionTitle: actionTitle, syncTarget: nil)
    }

    func runInTerminal(arg: String, actionTitle: String) {
        guard !isRunning else { return }
        guard let scriptDir = cachedScriptFolder else {
            appendOutput("[ERR] 找不到内置的 sshrd.sh 文件！\n")
            enqueueResult(
                runID: nil,
                title: Self.formattedActionTitle("%@ 失败", actionTitle),
                message: LanguageManager.tr("找不到内置的 sshrd.sh 文件。"),
                severity: .critical
            )
            return
        }

        let runID = UUID()
        isRunning = true
        currentRunID = runID

        let quotedDir = Self.shellSingleQuoted(scriptDir)
        let quotedArg = Self.shellSingleQuoted(arg)
        let bashCommand = "cd \(quotedDir) && ./sshrd.sh \(quotedArg)"
        let escapedCommand = bashCommand
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
        let appleScript = """
        tell application "Terminal"
            do script "\(escapedCommand)"
            activate
        end tell
        """

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result = ProcessUtility.run(executable: "/usr/bin/osascript", arguments: ["-e", appleScript], timeout: 8)
            DispatchQueue.main.async {
                guard let self else { return }
                self.isRunning = false
                self.currentRunID = nil

                if result.launchError == nil && !result.timedOut && result.exitCode == 0 {
                    self.appendOutput("\n[System] 已打开 macOS 终端: ./sshrd.sh \(arg)\n")
                    self.enqueueResult(
                        runID: runID,
                        title: Self.formattedActionTitle("%@ 已启动", actionTitle),
                        message: LanguageManager.tr("已在 macOS 终端中启动：./sshrd.sh %@").replacingOccurrences(of: "%@", with: arg),
                        severity: .informational
                    )
                } else {
                    let detail = result.launchError ??
                        (result.timedOut
                            ? LanguageManager.tr("操作超时，请检查设备连接状态。")
                            : (result.stderr.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                ? LanguageManager.tr("无法唤起终端，请检查系统自动化权限设置。")
                                : result.stderr.trimmingCharacters(in: .whitespacesAndNewlines)))
                    self.appendOutput("[ERR] 唤起终端失败: \(detail)\n")
                    self.enqueueResult(
                        runID: runID,
                        title: Self.formattedActionTitle("%@ 失败", actionTitle),
                        message: detail,
                        severity: .critical
                    )
                }
            }
        }
    }

    private static func shellSingleQuoted(_ value: String) -> String {
        "'" + value.replacingOccurrences(of: "'", with: "'\\''") + "'"
    }

    private static func formattedActionTitle(_ templateKey: String, _ actionTitle: String) -> String {
        LanguageManager.tr(templateKey).replacingOccurrences(of: "%@", with: actionTitle)
    }

    private func directoryContainsNonEmptyFile(at path: String) -> Bool {
        let fm = FileManager.default
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: path, isDirectory: &isDir) else { return false }
        if !isDir.boolValue {
            let size = (try? fm.attributesOfItem(atPath: path)[.size] as? NSNumber)?.int64Value ?? 0
            return size > 0
        }
        guard let enumerator = fm.enumerator(atPath: path) else { return false }
        while let relative = enumerator.nextObject() as? String {
            let name = (relative as NSString).lastPathComponent
            if name.hasPrefix(".") { continue }
            let full = (path as NSString).appendingPathComponent(relative)
            var childIsDir: ObjCBool = false
            if fm.fileExists(atPath: full, isDirectory: &childIsDir), !childIsDir.boolValue {
                let size = (try? fm.attributesOfItem(atPath: full)[.size] as? NSNumber)?.int64Value ?? 0
                if size > 0 { return true }
            }
        }
        return false
    }

    private func mergeCopyDirectory(from srcPath: String, to destDir: URL, name: String) -> Bool {
        let fm = FileManager.default
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: srcPath, isDirectory: &isDir) else { return false }
        let destURL = destDir.appendingPathComponent(name)
        do {
            if !isDir.boolValue {
                if fm.fileExists(atPath: destURL.path) {
                    try fm.removeItem(at: destURL)
                }
                try fm.copyItem(atPath: srcPath, toPath: destURL.path)
                return true
            }

            try fm.createDirectory(at: destURL, withIntermediateDirectories: true)
            let items = try fm.contentsOfDirectory(atPath: srcPath)
            var copiedAny = false
            for item in items where !item.hasPrefix(".") {
                let childSrc = (srcPath as NSString).appendingPathComponent(item)
                let childDest = destURL.appendingPathComponent(item)
                if fm.fileExists(atPath: childDest.path) {
                    try fm.removeItem(at: childDest)
                }
                try fm.copyItem(atPath: childSrc, toPath: childDest.path)
                copiedAny = true
            }
            if copiedAny {
                appendOutput("[System] 📁 \(name) 已同步到桌面\n")
            }
            return copiedAny
        } catch {
            appendOutput("[System] ⚠️ 复制 \(name) 失败: \(error.localizedDescription)\n")
            return false
        }
    }

    private func ensureBackupDir() -> URL? {
        let fm = FileManager.default
        guard let desktopURL = fm.urls(for: .desktopDirectory, in: .userDomainMask).first else {
            appendOutput("[ERR] 无法定位桌面路径！\n")
            return nil
        }
        let dir = desktopURL.appendingPathComponent("SSHRD_Backups")
        do {
            if !fm.fileExists(atPath: dir.path) {
                try fm.createDirectory(at: dir, withIntermediateDirectories: true)
            }
            return dir
        } catch {
            appendOutput("[ERR] 创建备份目录失败: \(error.localizedDescription)\n")
            return nil
        }
    }

    private func syncTargetBlocking(scriptDir: String, target: String) -> URL? {
        guard let backupDir = ensureBackupDir() else { return nil }

        let candidates: [(relativePath: String, destName: String, label: String)]
        switch target {
        case "activation_records":
            candidates = [("userdata/activation_records", "activation_records", "激活文件")]
        case "factorydata":
            candidates = [
                ("userdata/factorydata_backup", "FactoryData", "FactoryData"),
                ("userdata/factorydata", "FactoryData", "FactoryData"),
                ("factorydata_backup", "FactoryData", "FactoryData"),
                ("factorydata", "FactoryData", "FactoryData")
            ]
        case "disk":
            candidates = [("userdata/disk", "disk_dumps", "磁盘镜像")]
        case "shsh2":
            candidates = [("userdata/shsh2", "shsh2", "SHSH Blobs")]
        case "general_plist":
            candidates = [("userdata/general_plist", "general_plist", "General.plist")]
        case "reset_plist":
            candidates = [("userdata/reset_plist", "reset_plist", "Reset.plist")]
        default:
            appendOutput("\n[System] ⚠️ 未知的同步目标: \(target)\n")
            return nil
        }

        for candidate in candidates {
            let srcPath = (scriptDir as NSString).appendingPathComponent(candidate.relativePath)
            if directoryContainsNonEmptyFile(at: srcPath),
               mergeCopyDirectory(from: srcPath, to: backupDir, name: candidate.destName) {
                appendOutput("\n[System] ✅ \(candidate.label) 已保存到桌面：\(backupDir.path)\n")
                return backupDir
            }
        }

        appendOutput("\n[System] ⚠️ 未找到有效的导出文件，同步失败。\n")
        return nil
    }

    func openLocalFolder(_ target: String) {
        guard !isActionBlocked else { return }
        let fm = FileManager.default
        let folderURL: URL?
        switch target {
        case "userdata":
            guard let scriptDir = cachedScriptFolder else {
                appendOutput("[ERR] 找不到内置的 sshrd.sh 文件！\n")
                return
            }
            folderURL = URL(fileURLWithPath: scriptDir).appendingPathComponent("userdata", isDirectory: true)
        case "backup":
            folderURL = fm.urls(for: .desktopDirectory, in: .userDomainMask).first?.appendingPathComponent("SSHRD_Backups", isDirectory: true)
        default:
            folderURL = nil
        }

        guard let folderURL else {
            appendOutput("[ERR] 无法确定要打开的目录！\n")
            return
        }
        do {
            try fm.createDirectory(at: folderURL, withIntermediateDirectories: true)
            if NSWorkspace.shared.open(folderURL) {
                appendOutput("\n[System] 已打开目录：\(folderURL.path)\n")
            } else {
                appendOutput("[ERR] 无法在 Finder 中打开目录：\(folderURL.path)\n")
            }
        } catch {
            appendOutput("[ERR] 创建目录失败：\(error.localizedDescription)\n")
        }
    }

    private static func stripANSI(_ text: String) -> String {
        text.replacingOccurrences(
            of: "\u{1B}\\[[0-9;]*[a-zA-Z]",
            with: "",
            options: .regularExpression
        )
    }

    func processScriptOutputChunk(_ text: String, runID: UUID) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.processScriptOutputChunk(text, runID: runID)
            }
            return
        }
        guard currentRunID == runID else { return }

        let cleanChunk = Self.stripANSI(text)
        guard !cleanChunk.isEmpty else { return }

        recordDiagnostics(from: cleanChunk)

        promptScanBuffer += cleanChunk
        if promptScanBuffer.count > 4000 {
            promptScanBuffer = String(promptScanBuffer.suffix(2000))
        }

        guard !inputTriggered else { return }

        let lowered = promptScanBuffer.lowercased()

        let matched: (key: String, kind: ScriptInputKind, title: String, message: String)? = {
            if lowered.contains("enter ssh password:") {
                return ("ssh_password", .password, LanguageManager.tr("SSH 密码"), LanguageManager.tr("请输入设备的 SSH 密码"))
            }
            if (lowered.contains("use default password 'alpine'")
                || lowered.contains("use default password alpine"))
                && lowered.contains("(y/n)") {
                return ("default_password", .confirmYN, LanguageManager.tr("使用默认密码？"), LanguageManager.tr("是否使用默认密码 alpine？\n选「否」会再弹出密码输入框。"))
            }
            if lowered.contains("continue? (y/n)") {
                let message = lowered.contains("kok3shi9")
                    ? LanguageManager.tr("确认安装 kok3shi9 越狱？")
                    : LanguageManager.tr("是否继续？")
                return ("confirm_continue", .confirmYN, LanguageManager.tr("是否继续？"), message)
            }
            if lowered.contains("reboot device now? (y/n)") {
                let message: String
                if lowered.contains("hacktivation completed") {
                    message = LanguageManager.tr("Hacktivate 已完成。是否现在重启设备以使更改生效？")
                } else if lowered.contains("jailbreak files installed successfully") {
                    message = LanguageManager.tr("越狱文件已安装完成。是否现在重启设备以继续？")
                } else {
                    message = LanguageManager.tr("是否现在重启设备以生效？")
                }
                return ("reboot_now", .confirmYN, LanguageManager.tr("是否重启设备？"), message)
            }
            if lowered.contains("is the device back at the lock screen/home screen after reboot")
                && lowered.contains("(yes/yes)") {
                return ("device_back", .confirmYes, LanguageManager.tr("确认设备状态"), LanguageManager.tr("设备是否已回到锁屏/主屏幕？\n确认后继续完成越狱。"))
            }
            if lowered.contains("press enter/return to continue") {
                if lowered.contains("only compatible with ios 14.0-16.6.1") {
                    return ("pause_trollstore", .pressEnter, LanguageManager.tr("TrollStore 兼容性提示"), LanguageManager.tr("TrollStore 仅支持 iOS 14.0-16.6.1、16.7 (20H18) 和 17.0。是否继续？"))
                }
                if lowered.contains("only compatible with ios 7-8") {
                    return ("pause_bruteforce", .pressEnter, LanguageManager.tr("破解锁屏密码兼容性提示"), LanguageManager.tr("破解锁屏密码仅支持 iOS 7-8。是否继续？"))
                }
                if lowered.contains("proceeding will overwrite previous files") {
                    return ("pause_overwrite", .pressEnter, LanguageManager.tr("覆盖备份确认"), LanguageManager.tr("检测到已有激活文件备份，继续操作将覆盖原有备份。是否继续？"))
                }
                if lowered.contains("legacy ios kit to dump fully useful blobs") {
                    return ("pause_shsh16", .pressEnter, LanguageManager.tr("iOS 16+ SHSH 提示"), LanguageManager.tr("iOS 16.0+ 设备建议使用 Legacy iOS Kit 导出完整 SHSH。是否仍继续导出？"))
                }
                if lowered.contains("64-bit ios 7.0-8.2") {
                    return ("pause_ios782", .pressEnter, LanguageManager.tr("iOS 7.0-8.2 兼容性提示"), LanguageManager.tr("64 位 iOS 7.0-8.2 无法通过 Ramdisk 还原 activation_record.plist（会导致白苹果），仅能处理其余激活文件。是否继续？"))
                }
                if lowered.contains("on 9.3.x activation_record.plist won't be recognized") {
                    return ("pause_ios93", .pressEnter, LanguageManager.tr("iOS 9.3.x 兼容性提示"), LanguageManager.tr("iOS 9.3.x 不会直接识别还原的 activation_record.plist，后续需要配合 Hacktivate 使用。是否继续？"))
                }
                if lowered.contains("unable to patch") {
                    return ("pause_fallback_rd", .pressEnter, LanguageManager.tr("Ramdisk 版本回退提示"), LanguageManager.tr("当前机型所选版本无法直接修补引导，脚本将自动改用兼容版本制作 Ramdisk。是否继续？"))
                }
                return ("pause_generic", .pressEnter, LanguageManager.tr("继续确认"), LanguageManager.tr("点击「继续」执行下一步，或点击「取消」中止操作。"))
            }
            if lowered.contains("press enter to return") {
                return ("press_enter_return", .pressEnter, LanguageManager.tr("按回车返回"), LanguageManager.tr("当前系统版本不受支持，点击继续返回。"))
            }
            if lowered.contains("please enter ios version") {
                return ("ios_version", .text, LanguageManager.tr("输入 iOS 版本"), LanguageManager.tr("请输入 iOS 版本号"))
            }
            if lowered.contains("(y/n):") || lowered.contains("y/n:") {
                return ("generic_yn", .confirmYN, LanguageManager.tr("需要确认"), LanguageManager.tr("请选择是或否"))
            }
            return nil
        }()

        guard let match = matched else { return }

        let now = Date()
        if let last = lastPromptTime[match.key],
           now.timeIntervalSince(last) < Self.promptCooldown {
            return
        }
        lastPromptTime[match.key] = now

        inputTriggered = true
        promptScanBuffer = ""

        let primaryValue: String
        let secondary: (() -> Void)?
        switch match.kind {
        case .confirmYN:
            primaryValue = "y"
            secondary = { [weak self] in
                self?.submitUserInput("n", kind: .confirmYN, runID: runID)
            }
        case .confirmYes:
            primaryValue = "yes"
            secondary = { [weak self] in
                self?.activeRunTracker?.wasCancelledByUser = true
                self?.submitUserInput("no", kind: .confirmYes, runID: runID)
            }
        case .pressEnter, .text, .password, .notice:
            primaryValue = ""
            secondary = { [weak self] in
                self?.cancelUserInput(for: runID)
            }
        }

        enqueueDialog(AppDialog(
            kind: match.kind,
            role: .interactive(runID: runID),
            title: match.title,
            message: match.message,
            severity: .warning,
            prompt: match.title,
            primaryValue: primaryValue,
            onPrimary: { [weak self] text in
                self?.submitUserInput(text, kind: match.kind, runID: runID)
            },
            onSecondary: secondary
        ))
    }

    private func recordDiagnostics(from chunk: String) {
        guard activeRunTracker != nil else { return }
        for rawLine in chunk.split(whereSeparator: \.isNewline) {
            let trimmed = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            let lowered = trimmed.lowercased()

            if lowered.contains("cydia_no_stash") {
                activeRunTracker?.sawCydiaNoStashMissing = true
            }
            if lowered.contains("kok3shi9 jailbreak only supports") {
                activeRunTracker?.sawKok3shi9Unsupported = true
            }
            if lowered.contains("unlimited passcode attempts is not supported") {
                activeRunTracker?.sawBruteForceUnsupported = true
            }
            if lowered.contains("[*] cancelled") {
                activeRunTracker?.sawKok3shi9Cancelled = true
            }
            if lowered.contains("skipping reboot. jailbreak files are installed") {
                activeRunTracker?.sawKok3shi9SkippedReboot = true
            }
            if lowered.contains("moved to /private/var/mobile/media") {
                activeRunTracker?.sawMovedToMedia = true
            }

            if lowered.contains("[error]") || lowered.contains("[err]") {
                let cleaned = trimmed
                    .replacingOccurrences(of: #"(\[ERROR\]|\[ERR\])\s*"#, with: "", options: [.regularExpression, .caseInsensitive])
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                if !cleaned.isEmpty {
                    activeRunTracker?.sawErrorLines.append(cleaned)
                }
            }
        }
    }

    func runInternalScript(arg: String, actionTitle: String, syncTarget: String?) {
        guard !isRunning else { return }
        guard let scriptDir = cachedScriptFolder else {
            appendOutput("[ERR] 找不到 sshrd.sh 文件！\n")
            enqueueResult(
                runID: nil,
                title: Self.formattedActionTitle("%@ 失败", actionTitle),
                message: LanguageManager.tr("找不到内置的 sshrd.sh 文件。"),
                severity: .critical
            )
            return
        }
        let scriptPath = (scriptDir as NSString).appendingPathComponent("sshrd.sh")
        executeScript(scriptPath: scriptPath, scriptDir: scriptDir, arg: arg, actionTitle: actionTitle, syncTarget: syncTarget)
    }

    func runCustomScript(scriptPath: String, scriptDir: String, arg: String, actionTitle: String, syncTarget: String? = nil) {
        guard !isRunning else { return }
        executeScript(scriptPath: scriptPath, scriptDir: scriptDir, arg: arg, actionTitle: actionTitle, syncTarget: syncTarget)
    }

    func runPowerAction(_ command: String, actionTitle: String) {
        guard !isRunning else { return }
        guard let diagnostics = Self.bundledTool(named: "idevicediagnostics") else {
            appendOutput("[ERR] 找不到内置 idevicediagnostics！\n")
            enqueueResult(
                runID: nil,
                title: Self.formattedActionTitle("%@ 失败", actionTitle),
                message: LanguageManager.tr("找不到内置的 idevicediagnostics 工具。"),
                severity: .critical
            )
            return
        }
        let runID = UUID()
        isRunning = true
        currentRunID = runID
        appendOutput("\n[System] 直接执行设备电源操作: idevicediagnostics \(command)\n")

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result = ProcessUtility.run(executable: diagnostics, arguments: [command], timeout: 15)
            DispatchQueue.main.async {
                guard let self else { return }
                let combined = result.combinedOutput.trimmingCharacters(in: .whitespacesAndNewlines)
                if !combined.isEmpty {
                    self.appendOutput(combined + "\n")
                }
                self.isRunning = false
                self.currentRunID = nil

                let lowered = combined.lowercased()
                let hasErrorText = lowered.contains("error") ||
                    lowered.contains("no device") ||
                    lowered.contains("unable to") ||
                    lowered.contains("failed")

                if result.launchError == nil && !result.timedOut && result.exitCode == 0 && !hasErrorText {
                    self.appendOutput("\n[System] 设备电源操作已完成。\n")
                    let successMessage = command == "shutdown"
                        ? LanguageManager.tr("关机指令已发送，设备正在关机。")
                        : LanguageManager.tr("重启指令已发送，设备正在重启。")
                    self.enqueueResult(
                        runID: runID,
                        title: Self.formattedActionTitle("%@ 成功", actionTitle),
                        message: successMessage,
                        severity: .informational
                    )
                } else {
                    let failureMessage: String
                    if let launchError = result.launchError {
                        failureMessage = launchError
                    } else if result.timedOut {
                        failureMessage = LanguageManager.tr("操作超时，请检查设备连接状态。")
                    } else if !combined.isEmpty {
                        failureMessage = combined
                    } else {
                        failureMessage = "\(LanguageManager.tr("脚本执行失败，请查看控制台输出。")) (\(LanguageManager.tr("退出状态码：%d").replacingOccurrences(of: "%d", with: String(result.exitCode))))"
                    }
                    self.appendOutput("\n[System] 设备电源操作失败（状态码 \(result.exitCode)）。\n")
                    self.enqueueResult(
                        runID: runID,
                        title: Self.formattedActionTitle("%@ 失败", actionTitle),
                        message: failureMessage,
                        severity: .critical
                    )
                }
            }
        }
    }

    private func executeScript(scriptPath: String, scriptDir: String, arg: String, actionTitle: String, syncTarget: String?) {
        let runID = UUID()
        processLock.lock()
        stopRequestedBeforeLaunch = false
        processLock.unlock()
        isRunning = true
        currentRunID = runID
        activeRunTracker = RunTracker(runID: runID, arg: arg, actionTitle: actionTitle, syncTarget: syncTarget)
        shownDialogKeys.removeAll()
        lastPromptTime.removeAll()
        inputTriggered = false
        promptScanBuffer = ""
        appendOutput("\n[System] 执行指令: ./sshrd.sh \(arg)\n")
        appendOutput("[System] 脚本目录: \(scriptDir)\n")
        appendOutput("----------------------------------------\n")

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }

            let task = Process()
            task.executableURL = URL(fileURLWithPath: "/usr/bin/script")
            task.currentDirectoryURL = URL(fileURLWithPath: scriptDir)
            task.arguments = ["-q", "/dev/null", "/bin/bash", scriptPath, arg]

            var environment = ProcessInfo.processInfo.environment
            let existingPath = environment["PATH"] ?? ""
            let arch = self.cachedArch
            let localBinPath = "\(scriptDir)/Darwin/\(arch):\(scriptDir)/Darwin/\(arch)/lib:\(scriptDir)/Darwin/x86_64:\(scriptDir):/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
            environment["PATH"] = "\(localBinPath):\(existingPath)"
            environment["TERM"] = "xterm-256color"
            environment["PYTHONUNBUFFERED"] = "1"
            environment["SSHRD_GUI"] = "1"
            task.environment = environment

            let outputPipe = Pipe()
            let errorPipe = Pipe()
            let inputPipe = Pipe()
            task.standardOutput = outputPipe
            task.standardError = errorPipe
            task.standardInput = inputPipe

            self.processLock.lock()
            let stoppedEarly = self.stopRequestedBeforeLaunch
            if !stoppedEarly {
                self.currentProcess = task
                self.inputPipe = inputPipe
            }
            self.processLock.unlock()

            if stoppedEarly {
                try? outputPipe.fileHandleForReading.close()
                try? outputPipe.fileHandleForWriting.close()
                try? errorPipe.fileHandleForReading.close()
                try? errorPipe.fileHandleForWriting.close()
                try? inputPipe.fileHandleForReading.close()
                try? inputPipe.fileHandleForWriting.close()
                DispatchQueue.main.async {
                    self.completeScriptRun(runID: runID, scriptDir: scriptDir, terminationStatus: -1)
                }
                return
            }

            let readGroup = DispatchGroup()
            let ioQueue = DispatchQueue(label: "com.rlyuu.sshrd.script-io.\(runID.uuidString)", attributes: .concurrent)

            let startReader: (FileHandle) -> Void = { handle in
                readGroup.enter()
                ioQueue.async { [weak self] in
                    defer {
                        try? handle.close()
                        readGroup.leave()
                    }
                    while true {
                        let data = handle.availableData
                        if data.isEmpty { break }
                        let str = String(decoding: data, as: UTF8.self)
                        guard !str.isEmpty else { continue }
                        self?.appendOutput(str)
                        DispatchQueue.main.async {
                            self?.processScriptOutputChunk(str, runID: runID)
                        }
                    }
                }
            }

            do {
                try task.run()
                try? outputPipe.fileHandleForWriting.close()
                try? errorPipe.fileHandleForWriting.close()
                try? inputPipe.fileHandleForReading.close()

                startReader(outputPipe.fileHandleForReading)
                startReader(errorPipe.fileHandleForReading)

                task.waitUntilExit()
                let terminationStatus = task.terminationStatus
                try? inputPipe.fileHandleForWriting.close()
                _ = readGroup.wait(timeout: .now() + 2)

                DispatchQueue.main.async {
                    self.completeScriptRun(
                        runID: runID,
                        scriptDir: scriptDir,
                        terminationStatus: terminationStatus
                    )
                }
            } catch {
                try? outputPipe.fileHandleForReading.close()
                try? outputPipe.fileHandleForWriting.close()
                try? errorPipe.fileHandleForReading.close()
                try? errorPipe.fileHandleForWriting.close()
                try? inputPipe.fileHandleForReading.close()
                try? inputPipe.fileHandleForWriting.close()

                DispatchQueue.main.async {
                    self.appendOutput("[ERR] 执行异常: \(error.localizedDescription)\n")
                    self.processLock.lock()
                    self.inputPipe = nil
                    self.currentProcess = nil
                    self.stopRequestedBeforeLaunch = false
                    self.processLock.unlock()

                    self.purgeInteractiveDialogs(for: runID)
                    self.isRunning = false
                    self.currentRunID = nil
                    self.activeRunTracker = nil

                    self.enqueueResult(
                        runID: runID,
                        title: Self.formattedActionTitle("%@ 失败", actionTitle),
                        message: "\(LanguageManager.tr("无法启动脚本，请查看控制台输出。")) \(error.localizedDescription)",
                        severity: .critical
                    )
                }
            }
        }
    }

    private func completeScriptRun(runID: UUID, scriptDir: String, terminationStatus: Int32) {
        guard let tracker = activeRunTracker, tracker.runID == runID else { return }

        processLock.lock()
        inputPipe = nil
        currentProcess = nil
        stopRequestedBeforeLaunch = false
        processLock.unlock()

        purgeInteractiveDialogs(for: runID)

        if tracker.wasStoppedByUser {
            isRunning = false
            currentRunID = nil
            activeRunTracker = nil
            appendOutput("\n[System] 任务已手动停止。\n")
            enqueueResult(
                runID: runID,
                title: LanguageManager.tr("操作已停止"),
                message: LanguageManager.tr("已停止当前操作：「%@」。").replacingOccurrences(of: "%@", with: tracker.actionTitle),
                severity: .informational
            )
            return
        }

        if tracker.wasCancelledByUser || tracker.sawKok3shi9Cancelled {
            isRunning = false
            currentRunID = nil
            activeRunTracker = nil
            appendOutput("\n[System] 任务已取消。\n")
            enqueueResult(
                runID: runID,
                title: LanguageManager.tr("操作已取消"),
                message: LanguageManager.tr("已取消当前操作：「%@」。").replacingOccurrences(of: "%@", with: tracker.actionTitle),
                severity: .informational
            )
            return
        }

        let succeeded = (terminationStatus == 0) && tracker.sawErrorLines.isEmpty
        if !succeeded {
            isRunning = false
            currentRunID = nil
            activeRunTracker = nil
            appendOutput("\n[System] 命令执行失败（状态码 \(terminationStatus)）。\n")
            let detail = buildFailureMessage(tracker: tracker, terminationStatus: terminationStatus)
            enqueueResult(
                runID: runID,
                title: Self.formattedActionTitle("%@ 失败", tracker.actionTitle),
                message: detail,
                severity: .critical
            )
            return
        }

        appendOutput("\n[System] 命令执行完毕。\n")

        if let syncTarget = tracker.syncTarget,
           !(tracker.arg == "--backup-activation-hfs" && tracker.sawMovedToMedia) {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                guard let self else { return }
                let syncedFolder = self.syncTargetBlocking(scriptDir: scriptDir, target: syncTarget)
                DispatchQueue.main.async {
                    self.isRunning = false
                    self.currentRunID = nil
                    self.activeRunTracker = nil

                    if let folderURL = syncedFolder {
                        self.enqueueResult(
                            runID: runID,
                            title: Self.formattedActionTitle("%@ 成功", tracker.actionTitle),
                            message: LanguageManager.tr("备份文件已保存到您的桌面：\n%@").replacingOccurrences(of: "%@", with: folderURL.path),
                            severity: .informational,
                            confirmTitle: "在 Finder 中查看",
                            secondaryTitle: "确定",
                            onConfirm: { NSWorkspace.shared.open(folderURL) }
                        )
                    } else {
                        self.enqueueResult(
                            runID: runID,
                            title: Self.formattedActionTitle("%@ 失败", tracker.actionTitle),
                            message: LanguageManager.tr("脚本已结束，但未找到有效的备份文件或同步到桌面失败，请查看控制台输出。"),
                            severity: .critical
                        )
                    }
                }
            }
            return
        }

        isRunning = false
        currentRunID = nil
        activeRunTracker = nil

        if tracker.arg == "--jailbreak-kok3shi9" && tracker.sawKok3shi9SkippedReboot {
            enqueueResult(
                runID: runID,
                title: LanguageManager.tr("越狱文件已安装"),
                message: LanguageManager.tr("越狱文件已写入设备，已跳过重启。请重启设备后再次运行此功能以完成越狱。"),
                severity: .informational
            )
            return
        }

        let successMessage = buildSuccessMessage(tracker: tracker)
        enqueueResult(
            runID: runID,
            title: Self.formattedActionTitle("%@ 成功", tracker.actionTitle),
            message: successMessage,
            severity: .informational
        )
    }

    private func buildFailureMessage(tracker: RunTracker, terminationStatus: Int32) -> String {
        if tracker.sawCydiaNoStashMissing {
            return LanguageManager.tr("未检测到 /mnt1/.cydia_no_stash，请先完成越狱后再注入 OpenSSH。")
        }
        if tracker.sawKok3shi9Unsupported {
            return LanguageManager.tr("kok3shi9 仅支持 iOS 9.2 - 9.3.4。")
        }
        if tracker.sawBruteForceUnsupported {
            return LanguageManager.tr("破解锁屏密码仅支持 iOS 7 - 8。")
        }

        let specificError = tracker.sawErrorLines.first { line in
            let lowered = line.lowercased()
            return lowered != "an error occurred" && !lowered.isEmpty
        }

        if let specificError {
            return "\(specificError)\n\(LanguageManager.tr("请查看控制台输出获取详细信息。"))"
        }

        let statusText = LanguageManager.tr("退出状态码：%d").replacingOccurrences(of: "%d", with: String(terminationStatus))
        return "\(LanguageManager.tr("脚本执行失败，请查看控制台输出。")) (\(statusText))"
    }

    private func buildSuccessMessage(tracker: RunTracker) -> String {
        switch tracker.arg {
        case "boot":
            return LanguageManager.tr("Ramdisk 引导指令已发送，等待设备屏幕出现文字后即可连接 SSH。")
        case "clean":
            return LanguageManager.tr("临时文件与缓存已清理完成。")
        case "reboot":
            return LanguageManager.tr("重启指令已发送，设备正在重启。")
        case "reset":
            return LanguageManager.tr("抹掉指令已写入设备 NVRAM，重启后将抹掉所有数据。")
        case "--exit-recovery":
            return LanguageManager.tr("已发送退出恢复模式指令，设备将正常启动。")
        case "--inject-openssh":
            return LanguageManager.tr("OpenSSH 已成功注入设备。")
        case "hacktivate":
            return LanguageManager.tr("Hacktivate 伪激活已完成。")
        case "--restore-activation", "--restore-activation-openssh", "--restore-activation-hfs":
            return LanguageManager.tr("激活文件已成功还原到设备。")
        case "--backup-activation-hfs":
            if tracker.sawMovedToMedia {
                return LanguageManager.tr("激活文件已移至设备 /private/var/mobile/Media，请在正常模式下导出。")
            }
            return LanguageManager.tr("操作已完成。")
        case "--restore-factorydata-hfs":
            return LanguageManager.tr("FactoryData 已成功还原到设备。")
        case "--restore-disk0s1s1", "--restore-disk0s1s2", "--restore-nand":
            return LanguageManager.tr("磁盘镜像已成功还原到设备。")
        case "--brute-force":
            return LanguageManager.tr("设备现在已启用无限次密码尝试。")
        case "--install-trollstore":
            return LanguageManager.tr("TrollStore 安装流程已执行完成。")
        case "--jailbreak-kok3shi9":
            return LanguageManager.tr("越狱已完成，Cydia 将出现在主屏幕上。")
        default:
            if Self.isValidIOSVersion(tracker.arg) {
                return LanguageManager.tr("iOS %@ Ramdisk 已制作完成，现在可以点击 Boot Ramdisk 引导设备。").replacingOccurrences(of: "%@", with: tracker.arg)
            }
            return LanguageManager.tr("操作已完成。")
        }
    }
}

struct VisualEffect: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.blendingMode = .behindWindow
        view.state = .active
        view.material = .sidebar
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}
