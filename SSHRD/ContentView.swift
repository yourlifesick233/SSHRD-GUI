import SwiftUI
import AppKit

// MARK: - Language

final class LanguageManager: ObservableObject {
    @Published var language: String {
        didSet { UserDefaults.standard.set(language, forKey: "AppLanguage") }
    }

    init() {
        language = UserDefaults.standard.string(forKey: "AppLanguage") ?? "zh"
    }

    var isEnglish: Bool { language == "en" }

    func tr(_ zh: String) -> String {
        isEnglish ? (Self.en[zh] ?? zh) : zh
    }

    static func tr(_ zh: String) -> String {
        UserDefaults.standard.string(forKey: "AppLanguage") == "en" ? (en[zh] ?? zh) : zh
    }

    static let en: [String: String] = [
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
        "破解锁屏密码": "Brute-force Passcode ",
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
        "OpenSSH 注入失败": "OpenSSH injection failed",
        "脚本执行失败，请查看控制台输出。": "The script failed. Check the console output.",
        "命令执行失败": "Command failed",
        "检测到脚本错误，请查看控制台输出。": "A script error was detected. Check the console output.",
        "未读取到序列号": "Serial Number Unavailable",
        "请进入恢复模式获取序列号，并修改备份激活文件文件夹的名称。": "Enter recovery mode to obtain the serial number, then rename the activation backup folder.",
        "正在获取序列号": "Obtaining Serial Number",
        "无法读取系统版本，设备将暂时进入恢复模式读取序列号。": "SystemVersion.plist could not be read. The device will temporarily enter recovery mode to obtain its serial number.",
        "需要先越狱": "Jailbreak Required",
        "未检测到 /mnt1/.cydia_no_stash，请先完成越狱后再注入 OpenSSH。": "The /mnt1/.cydia_no_stash marker was not found. Jailbreak the device before injecting OpenSSH.",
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
        "Legacy-iOS-Kit：激活文件 / OpenSSH / 设备信息参考": "Legacy-iOS-Kit: activation / OpenSSH / device info reference",
        "bl_sbx：激活绕过漏洞研究": "bl_sbx: activation bypass research",
        "内置 ideviceinfo / afcclient / idevicediagnostics": "Bundled ideviceinfo / afcclient / idevicediagnostics",
        "内置工具静态链接的加密库": "Crypto lib statically linked into bundled tools",
        "kok3shi9 越狱 (iOS 9.2 - 9.3.6)": "kok3shi9 jailbreak (iOS 9.2 - 9.3.6)",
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
        "确认关机？": "Shut down the device?",
        "确认重启设备？": "Restart the device?",
        "按回车继续": "Press Enter to continue",
        "TrollStore 兼容性提示": "TrollStore compatibility notice",
        "TrollStore 仅支持 iOS 14.0-16.6.1、16.7 (20H18) 和 17.0。是否继续？": "TrollStore supports iOS 14.0-16.6.1, 16.7 (20H18), and 17.0 only. Continue?",
        "Hacktivate 已完成。是否现在重启设备以使更改生效？": "Hacktivate is complete. Restart now to apply the changes?",
        "确认设备状态": "Confirm Device State",
        "设备是否已回到锁屏/主屏幕？\n确认后继续完成越狱。": "Is the device back at the lock/home screen?\nConfirm to continue the jailbreak.",
        "设备是否已回到锁屏/主屏幕？\n确认后继续通过 OpenSSH 提取激活文件。": "Is the device back at the lock/home screen?\nConfirm to continue extracting activation files through OpenSSH.",
        "按回车返回": "Press Enter to Return",
        "当前系统版本不受支持，点击继续返回。": "The current iOS version is unsupported. Click Continue to go back.",
        "输入 iOS 版本": "Enter iOS Version",
        "请输入 iOS 版本号": "Please enter the iOS version number",
        "需要确认": "Confirmation Needed",
        "请选择是或否": "Please choose yes or no",
        "🎉 %@ 备份成功！": "🎉 %@ backup successful!",
        "备份文件已保存到您的桌面：\n%@": "Backup saved to your desktop:\n%@",
        "在 Finder 中查看": "Show in Finder",
        "好的": "OK",
        "备份在桌面的文件": "Desktop Backups",
        "用户数据": "User Data",
    ]
}

// MARK: - Console

struct ConsoleTextView: NSViewRepresentable {
    @Binding var text: String
    
    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = true
        scrollView.backgroundColor = NSColor.black.withAlphaComponent(0.88)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        
        let textView = NSTextView()
        textView.isEditable = false
        textView.isSelectable = true
        textView.backgroundColor = NSColor.black.withAlphaComponent(0.88)
        textView.textColor = NSColor.green
        textView.font = NSFont.monospacedSystemFont(ofSize: 11, weight: .regular)
        textView.string = text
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
        let newText = text.isEmpty ? LanguageManager.tr("> 等待指令中...") : text
        guard textView.string != newText else { return }
        
        // Prefer append when text only grows — avoids full redraw
        if newText.hasPrefix(textView.string), newText.count > textView.string.count {
            let start = textView.string.endIndex
            let appended = String(newText[start...])
            textView.textStorage?.append(NSAttributedString(
                string: appended,
                attributes: [
                    .foregroundColor: NSColor.green,
                    .font: NSFont.monospacedSystemFont(ofSize: 11, weight: .regular)
                ]
            ))
        } else {
            textView.string = newText
        }
        textView.scrollRangeToVisible(NSRange(location: textView.string.count, length: 0))
    }
}

// MARK: - Tool Model

private struct ToolAction: Identifiable {
    var id: String { arg + title }
    let title: String
    let icon: String
    let color: Color
    let arg: String
    var syncTarget: String? = nil
    var openInTerminal: Bool = false
    var localAction: String? = nil
}

private struct ToolSection: Identifiable {
    var id: String { title }
    let title: String
    let tools: [ToolAction]
}

// MARK: - Main View

struct ContentView: View {
    @StateObject private var runner = ScriptRunner()
    @StateObject private var lang = LanguageManager()
    @State private var iosVersion: String = ""
    @State private var selectedTab: Int = 0
    @State private var userInput: String = ""
    @State private var showAbout: Bool = false
    @StateObject private var deviceInfoReader = DeviceInfoReader()
    @State private var selectedToolCategory: Int = 0
    private let deviceInfoTabIndex = 0
    private let toolboxTabIndex = 1
    
    private var tabs: [(title: String, sections: [ToolSection])] { [
        (lang.tr("核心工具"), [
            ToolSection(title: lang.tr("基础与引导指令"), tools: [
                ToolAction(title: lang.tr("连接 SSH"), icon: "terminal.fill", color: .purple, arg: "ssh", openInTerminal: true),
                ToolAction(title: lang.tr("OpenSSH"), icon: "cable.connector", color: .teal, arg: "openssh", openInTerminal: true),
                ToolAction(title: lang.tr("注入 OpenSSH"), icon: "shippingbox.fill", color: .orange, arg: "--inject-openssh"),
                ToolAction(title: lang.tr("Hacktivate 伪激活（需要openssh）"), icon: "bolt.shield.fill", color: .orange, arg: "hacktivate"),
                ToolAction(title: lang.tr("退出恢复模式"), icon: "arrow.triangle.pull", color: .yellow, arg: "--exit-recovery"),
                ToolAction(title: lang.tr("重启设备"), icon: "restart.circle.fill", color: .indigo, arg: "reboot"),
                ToolAction(title: lang.tr("抹掉设备(ios9+)"), icon: "exclamationmark.triangle.fill", color: .red, arg: "reset"),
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
                ToolAction(title: "Restore disk0s1s1", icon: "internaldrive", color: .blue, arg: "--restore-disk0s1s1"),
                ToolAction(title: "Dump disk0s1s2", icon: "internaldrive.fill", color: .purple, arg: "--dump-disk0s1s2", syncTarget: "disk"),
                ToolAction(title: "Restore disk0s1s2", icon: "internaldrive", color: .purple, arg: "--restore-disk0s1s2"),
            ]),
            ToolSection(title: lang.tr("NAND 全盘镜像 (过程较慢)"), tools: [
                ToolAction(title: lang.tr("Dump NAND 全盘"), icon: "memorychip.fill", color: .red, arg: "--dump-nand", syncTarget: "disk"),
                ToolAction(title: lang.tr("Restore NAND 全盘"), icon: "memorychip", color: .orange, arg: "--restore-nand"),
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
            ])
        ])
    ] }
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
                .padding()
                .background(Color(NSColor.windowBackgroundColor).opacity(0.6))
            
            Divider()
            
            VStack(spacing: 12) {
                Picker("", selection: $selectedTab) {
                    Text(lang.tr("设备信息")).tag(deviceInfoTabIndex)
                    Text(lang.tr("工具箱")).tag(toolboxTabIndex)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                
                Group {
                    if selectedTab == deviceInfoTabIndex {
                        ScrollView {
                            VStack(spacing: 15) {
                                deviceInfoPage
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 10)
                        }
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .move(edge: .leading)),
                            removal: .opacity.combined(with: .move(edge: .trailing))
                        ))
                    } else {
                        toolboxPage
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .move(edge: .trailing)),
                                removal: .opacity.combined(with: .move(edge: .leading))
                            ))
                    }
                }
                .id(selectedTab)
                .animation(.easeInOut(duration: 0.24), value: selectedTab)
            }
            .padding(.top, 12)
            
            Divider()
            
            consoleView
        }
        .frame(minWidth: 720, minHeight: 620)
        .background(VisualEffect().ignoresSafeArea())
        .environmentObject(lang)
        .alert(runner.inputTitle, isPresented: $runner.needUserInput) {
            switch runner.inputKind {
            case .confirmYN:
                Button(lang.tr("是 (y)")) {
                    runner.submitUserInput("y")
                    userInput = ""
                }
                Button(lang.tr("否 (n)"), role: .cancel) {
                    runner.submitUserInput("n")
                    userInput = ""
                }
            case .confirmYes:
                Button(lang.tr("确认 (yes)")) {
                    runner.submitUserInput("yes")
                    userInput = ""
                }
                Button(lang.tr("取消"), role: .cancel) {
                    runner.submitUserInput("no")
                    userInput = ""
                }
            case .pressEnter:
                Button(lang.tr("继续")) {
                    runner.submitUserInput("")
                    userInput = ""
                }
                Button(lang.tr("取消"), role: .cancel) {
                    runner.cancelUserInput()
                    userInput = ""
                }
            case .password:
                SecureField(runner.inputPrompt, text: $userInput)
                Button(lang.tr("确定")) {
                    runner.submitUserInput(userInput)
                    userInput = ""
                }
                Button(lang.tr("取消"), role: .cancel) {
                    runner.cancelUserInput()
                    userInput = ""
                }
            case .text:
                TextField(runner.inputPrompt, text: $userInput)
                Button(lang.tr("确定")) {
                    runner.submitUserInput(userInput)
                    userInput = ""
                }
                Button(lang.tr("取消"), role: .cancel) {
                    runner.cancelUserInput()
                    userInput = ""
                }
            }
        } message: {
            Text(runner.inputMessage)
        }
        .onChange(of: runner.needUserInput) { newValue in
            if newValue { userInput = "" }
        }
        .sheet(isPresented: $showAbout) {
            AboutView().environmentObject(lang)
        }
    }
    
    private var headerView: some View {
        HStack {
            Image(systemName: "cpu.fill")
                .font(.system(size: 28))
                .foregroundColor(.accentColor)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(lang.tr("SSHRD checkm8设备工具箱"))
                    .font(.title2)
                    .fontWeight(.bold)
                Text(lang.tr("基于Nathan的SSHRD_Script制作"))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 6) {
                Circle()
                    .fill(runner.deviceState.color)
                    .frame(width: 8, height: 8)
                Text(lang.tr(runner.deviceState.title))
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(runner.deviceState.color)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().stroke(runner.deviceState.color.opacity(0.3), lineWidth: 1))

            Picker("", selection: $lang.language) {
                Text("简体中文").tag("zh")
                Text("English").tag("en")
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(width: 170)
            
            Button { showAbout = true } label: {
                Image(systemName: "info.circle")
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
            .help(lang.tr("关于"))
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
                    runner.runInternalScript(arg: iosVersion, syncTarget: nil)
                } label: {
                    Label(lang.tr("制作 Ramdisk"), systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(iosVersion.isEmpty || runner.isRunning)
                
                Button {
                    runner.runInternalScript(arg: "boot", syncTarget: nil)
                } label: {
                    Label("Boot Ramdisk", systemImage: "play.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(runner.isRunning)
            }
            .frame(width: 140)
        }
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
                        ActionButton(title: tool.title, icon: tool.icon, color: tool.color) {
                            if let localAction = tool.localAction {
                                runner.openLocalFolder(localAction)
                            } else if tool.openInTerminal {
                                runner.runInTerminal(arg: tool.arg)
                            } else {
                                runner.runInternalScript(arg: tool.arg, syncTarget: tool.syncTarget)
                            }
                        }
                    }
                }
            }
        }
        .disabled(runner.isRunning)
    }

    private var toolboxPage: some View {
        VStack(spacing: 12) {
            versionInputCard

            Picker("", selection: $selectedToolCategory) {
                ForEach(tabs.indices, id: \.self) { i in
                    Text(tabs[i].title).tag(i)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .animation(.easeInOut(duration: 0.2), value: selectedToolCategory)

            ScrollView {
                VStack(spacing: 15) {
                    toolSectionsView(tabs[selectedToolCategory].sections)
                }
                .padding(.horizontal)
                .padding(.bottom, 10)
                .id(selectedToolCategory)
                .transition(.opacity.combined(with: .move(edge: .trailing)))
            }
            .animation(.easeInOut(duration: 0.2), value: selectedToolCategory)
        }
    }

    private var deviceInfoPage: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(lang.tr("设备信息读取"))
                        .font(.headline)
                    Text(lang.tr("通过 ideviceinfo 读取连接设备的信息（正常模式）"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Button {
                    deviceInfoReader.readAll()
                } label: {
                    Label(lang.tr("刷新"), systemImage: "arrow.clockwise")
                }
                .buttonStyle(.borderedProminent)
                .disabled(deviceInfoReader.isLoading)
                Button {
                    confirmPowerAction(arg: "shutdown", title: lang.tr("确认关机？"))
                } label: {
                    Label(lang.tr("关机"), systemImage: "power.circle")
                }
                .buttonStyle(.bordered)
                Button {
                    confirmPowerAction(arg: "restart", title: lang.tr("确认重启设备？"))
                } label: {
                    Label(lang.tr("重启设备"), systemImage: "restart.circle")
                }
                .buttonStyle(.bordered)
            }

            HStack(spacing: 8) {
                if deviceInfoReader.isLoading {
                    ProgressView().controlSize(.small)
                    Text(lang.tr("正在读取设备信息…"))
                        .font(.callout)
                        .foregroundColor(.secondary)
                } else {
                    Circle()
                        .fill(deviceInfoReader.fields.isEmpty ? Color.red : Color.green)
                        .frame(width: 8, height: 8)
                    Text(lang.tr(deviceInfoReader.status))
                        .font(.callout)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 2)

            if deviceInfoReader.fields.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "iphone.slash")
                        .font(.system(size: 34))
                        .foregroundColor(.secondary.opacity(0.5))
                    Text(lang.tr("暂无设备信息"))
                        .font(.callout)
                        .foregroundColor(.secondary)
                    Text(lang.tr("连接设备后自动刷新（也可点「刷新」）"))
                        .font(.caption)
                        .foregroundColor(.secondary.opacity(0.7))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 36)
            } else {
                LazyVGrid(columns: [
                    GridItem(.flexible(), alignment: .leading),
                    GridItem(.flexible(), alignment: .leading)
                ], spacing: 12) {
                    ForEach(deviceInfoReader.fields) { field in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(lang.tr(field.label))
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(displayValue(for: field))
                                .font(.system(size: 13, weight: .medium, design: .monospaced))
                                .textSelection(.enabled)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(NSColor.controlBackgroundColor).opacity(0.6))
                        .cornerRadius(8)
                    }
                }
            }
        }
        .padding(.horizontal, 2)
        .onAppear {
            deviceInfoReader.startAutoRefresh()
            deviceInfoReader.readAll()
        }
        .onDisappear {
            deviceInfoReader.stopAutoRefresh()
        }
    }

    private func confirmPowerAction(arg: String, title: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = lang.tr("是否继续？")
        alert.alertStyle = .warning
        alert.addButton(withTitle: lang.tr("确定"))
        alert.addButton(withTitle: lang.tr("取消"))
        if alert.runModal() == .alertFirstButtonReturn {
            runner.runPowerAction(arg)
        }
    }

    private func displayValue(for field: DeviceInfoField) -> String {
        if lang.isEnglish && field.id == "ProductTypeName",
           let model = deviceInfoReader.fields.first(where: { $0.id == "ProductType" }) {
            return model.value
        }
        return lang.tr(field.value)
    }
    
    private var consoleView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "terminal")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(lang.tr("终端实时输出面板"))
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if runner.isRunning {
                    ProgressView().scaleEffect(0.5).frame(width: 12, height: 12)

                    Button {
                        runner.stopCurrentProcess()
                    } label: {
                        Label(lang.tr("停止"), systemImage: "stop.circle.fill")
                    }
                    .font(.caption)
                    .buttonStyle(.borderless)
                    .help(lang.tr("停止"))
                }
                
                Button(lang.tr("清空控制台")) {
                    runner.clearOutput()
                }
                .font(.caption)
                .buttonStyle(.borderless)
            }
            .padding(.horizontal)
            .padding(.top, 8)
            
            ConsoleTextView(text: $runner.displayText)
                .frame(height: 160)
                .cornerRadius(8)
                .padding([.horizontal, .bottom])
        }
        .frame(height: 180)
    }
}

// MARK: - Components

struct ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                Spacer()
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 10)
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.15), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

private struct CompactFolderButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.caption)
                .foregroundColor(color)
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .background(Color(NSColor.controlBackgroundColor).opacity(0.75))
                .clipShape(RoundedRectangle(cornerRadius: 5))
                .overlay(RoundedRectangle(cornerRadius: 5).stroke(color.opacity(0.25), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

private struct CreditRow: View {
    let name: String
    let role: String
    let avatarFile: String
    let githubURL: String
    let accent: Color
    @State private var hovering = false
    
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
                .background(hovering ? accent.opacity(0.2) : accent.opacity(0.1))
                .cornerRadius(6)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(accent.opacity(0.3), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .onHover { hovering = $0 }
        }
    }

    private func avatarImage() -> NSImage? {
        if let cached = CreditRow.avatarCache[avatarFile] {
            return cached
        }
        guard let folder = ScriptRunner.locateScriptFolder() else { return nil }
        let path = (folder as NSString).appendingPathComponent("avatars/\(avatarFile)")
        let image = NSImage(contentsOfFile: path)
        if image != nil {
            CreditRow.avatarCache[avatarFile] = image
        }
        return image
    }

    private static var avatarCache: [String: NSImage] = [:]

    static func preloadAvatars() {
        DispatchQueue.global(qos: .userInitiated).async {
            guard let folder = ScriptRunner.locateScriptFolder() else { return }
            let files = CreditItem.all.map { $0.avatarFile }
            for file in files where avatarCache[file] == nil {
                let path = (folder as NSString).appendingPathComponent("avatars/\(file)")
                if let image = NSImage(contentsOfFile: path) {
                    DispatchQueue.main.async {
                        avatarCache[file] = image
                    }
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
    
    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Text(LanguageManager.tr("关于 SSHRD"))
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                Button(LanguageManager.tr("关闭")) { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            .padding(.bottom, 8)
            
            VStack(spacing: 20) {
                HStack(spacing: 20) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.red)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(LanguageManager.tr("致谢"))
                            .font(.title3)
                            .fontWeight(.bold)
                        Text(LanguageManager.tr("感谢以下开发者对本软件的支持"))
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
                                role: LanguageManager.tr(item.role),
                                avatarFile: item.avatarFile,
                                githubURL: item.githubURL,
                                accent: item.accent
                            )
                        }
                    }
                }
                
                Divider()
                
                VStack(spacing: 6) {
                    Text(LanguageManager.tr("本软件基于 SSHRD_Script 项目开发"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(LanguageManager.tr("仅供学习和研究使用"))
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

// MARK: - Device State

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

// MARK: - Device Info Reader

struct DeviceInfoField: Identifiable {
    let id: String
    let label: String
    let value: String
}

class DeviceInfoReader: ObservableObject {
    @Published var fields: [DeviceInfoField] = []
    @Published var status: String = "尚未读取"
    @Published var isLoading: Bool = false

    private var refreshTimer: Timer?
    private var isReading = false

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

    private static func locateBinary() -> String? {
        // 优先使用随工具内置的 ideviceinfo；arm64 目录在旧资源中是一个 x86_64 标记文件。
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

    private static func runInfo(binary: String, args: [String], timeout: TimeInterval = 8) -> String {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: binary)
        task.arguments = args
        let outPipe = Pipe()
        let errPipe = Pipe()
        task.standardOutput = outPipe
        task.standardError = errPipe
        do {
            try task.run()
        } catch {
            return ""
        }
        let deadline = Date().addingTimeInterval(timeout)
        while task.isRunning && Date() < deadline {
            Thread.sleep(forTimeInterval: 0.1)
        }
        if task.isRunning {
            task.terminate()
            task.waitUntilExit()
        }
        let outData = outPipe.fileHandleForReading.readDataToEndOfFile()
        let errData = errPipe.fileHandleForReading.readDataToEndOfFile()
        let outText = String(data: outData, encoding: .utf8) ?? ""
        if !outText.isEmpty { return outText }
        return String(data: errData, encoding: .utf8) ?? ""
    }

    func startAutoRefresh(interval: TimeInterval = 5) {
        stopAutoRefresh()
        let timer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
            self?.readAll(quiet: true)
        }
        RunLoop.main.add(timer, forMode: .common)
        refreshTimer = timer
    }

    func stopAutoRefresh() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }

    func readAll(quiet: Bool = false) {
        guard !isReading else { return }
        isReading = true
        if !quiet {
            isLoading = true
            status = "正在读取设备信息…"
        }

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            guard let binary = Self.locateBinary() else {
                DispatchQueue.main.async {
                    self.isReading = false
                    self.isLoading = false
                    self.status = "未找到 ideviceinfo，请先安装 libimobiledevice"
                    self.fields = []
                }
                return
            }

            // simple 模式未配对也能读一部分；配对模式信息更全。两者都跑，合并结果，配对结果优先
            let simpleOutput = Self.runInfo(binary: binary, args: ["-s"])
            let pairedOutput: String
            if simpleOutput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                pairedOutput = ""   // 无设备时不再尝试配对模式，避免挂起堆积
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
                    if !key.isEmpty && !value.isEmpty {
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
                    self.status = "未检测到设备，请连接设备并信任此电脑（恢复/DFU 模式无法读取）"
                    self.fields = []
                    return
                }

                var result: [DeviceInfoField] = []
                for item in Self.fieldDefs {
                    var value = dict[item.id] ?? "未知"
                    if item.id == "ActivationState" {
                        switch value {
                        case "Activated": value = "已激活 ✅"
                        case "Unactivated", "Not Activated", "Unlocked": value = "未激活 ⚠️"
                        default: value = "未知"
                        }
                    } else if item.id == "UniqueChipID" {
                        value = Self.formatECID(value)
                    } else if item.id == "ProductTypeName" {
                        value = Self.friendlyName(for: dict["ProductType"] ?? "")
                    }
                    result.append(DeviceInfoField(id: item.id, label: item.label, value: value))
                }
                self.fields = result
                let criticalKeys = ["ActivationState", "ProductType", "SerialNumber"]
                let missingCount = criticalKeys.filter { dict[$0] == nil }.count
                if missingCount == 0 {
                    self.status = "读取成功"
                } else {
                    self.status = "部分字段未读到：请在设备上点击「信任此电脑」后重新刷新"
                }
            }
        }
    }

    private static func formatECID(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let value = Int64(trimmed) else { return "未知" }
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

// MARK: - Script Runner

enum ScriptInputKind {
    case text
    case password
    case confirmYN
    case confirmYes
    case pressEnter
}

class ScriptRunner: ObservableObject {
    @Published var displayText: String = ""
    @Published var isRunning: Bool = false
    @Published var needUserInput: Bool = false
    @Published var inputTitle: String = ""
    @Published var inputPrompt: String = ""
    @Published var inputMessage: String = ""
    @Published var inputKind: ScriptInputKind = .text
    @Published var deviceState: DeviceState = .disconnected
    
    private var monitorTimer: Timer?
    private var deviceCheckInFlight = false
    private var currentProcess: Process?
    private var inputPipe: Pipe?
    private var inputTriggered: Bool = false
    private var promptScanBuffer: String = ""
    private var consumedPromptKeys = Set<String>()
    
    private let bufferLock = NSLock()
    private var textBuffer: String = ""
    private var flushTimer: Timer?
    
    private static let maxConsoleLength = 200_000
    private static let flushThreshold = 2048
    
    private lazy var cachedScriptFolder: String? = Self.locateScriptFolder()
    private lazy var cachedArch: String = Self.detectArch()
    
    init() {
        if let folderPath = cachedScriptFolder {
            let task = Process()
            task.executableURL = URL(fileURLWithPath: "/bin/chmod")
            task.arguments = ["-R", "755", folderPath]
            try? task.run()
        }
        startDeviceMonitoring()
        checkUSBDeviceState()
        flushTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.flushText()
        }
    }
    
    deinit {
        monitorTimer?.invalidate()
        flushTimer?.invalidate()
        if let process = currentProcess {
            Self.terminateProcessTree(process)
        }
    }
    
    // MARK: Console
    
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
        inputTriggered = false
        promptScanBuffer = ""
    }
    
    // MARK: Device Monitor
    
    private func startDeviceMonitoring() {
        monitorTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.checkUSBDeviceState()
        }
    }
    
    func checkUSBDeviceState() {
        guard !deviceCheckInFlight else { return }
        deviceCheckInFlight = true
        DispatchQueue.global(qos: .background).async { [weak self] in
            let newState = Self.detectDeviceState()
            DispatchQueue.main.async {
                self?.deviceState = newState
                self?.deviceCheckInFlight = false
            }
        }
    }

    // The status badge combines independent USB, iDevice, iBoot and SSH probes.
    private static func detectDeviceState() -> DeviceState {
        let ioreg = runCommand(executable: "/usr/sbin/ioreg", arguments: ["-p", "IOUSB", "-l", "-w", "0"], timeout: 2)
        let ioregLower = ioreg.lowercased()
        let usbProfile = runCommand(executable: "/usr/sbin/system_profiler", arguments: ["SPUSBDataType"], timeout: 4)
        let usbProfileLower = usbProfile.lowercased()
        let appleMobileUSB = ioregLower.contains("apple mobile device") ||
            ioregLower.contains("mobile device (recovery mode)") ||
            ioregLower.contains("iphone") || ioregLower.contains("ipad") || ioregLower.contains("ipod") ||
            usbProfileLower.contains("apple mobile device") || usbProfileLower.contains("iphone") ||
            usbProfileLower.contains("ipad") || usbProfileLower.contains("ipod")
        let appleUSB = appleMobileUSB || ioregLower.contains("apple usb device") ||
            usbProfileLower.contains("apple usb device")

        let recoveryOutput = bundledTool(named: "irecovery").map {
            runCommand(executable: $0, arguments: ["-q"], timeout: 3)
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

        let isPongo = ioregLower.contains("pongoos usb device") || usbProfileLower.contains("pongoos usb device")

        let normalOutput = bundledTool(named: "ideviceinfo").map {
            runCommand(executable: $0, arguments: ["-s"], timeout: 3)
        } ?? ""
        let isNormal = normalOutput.contains("UniqueDeviceID:") || normalOutput.contains("ProductType:")
        // Port 2222 is shared by normal OpenSSH and the SSH ramdisk. Identify
        // the remote root before assigning a status so a bare iproxy listener
        // cannot look like a device SSH service.
        let sshReachable = probeSSH(command: "test -d /System/Library")
        let mountedRamdisk = probeMountedRamdisk()
        let normalSSH = sshReachable && probeSSH(command: "test -d /var/mobile")
        let ramdiskSSH = sshReachable && probeSSH(command: "test -x /usr/bin/mount_filesystems || test -d /mnt1")
        let sshReady = sshReachable && (isPongo || normalSSH || ramdiskSSH)

        if mountedRamdisk { return .ramdisk }
        if sshReady { return .sshReady }
        if isT2Pwned { return .tPwnDFU }
        if isPwned && isDFU { return .pwnDFU }
        if isPongo { return .pongoOS }
        if isDFU || ioregLower.contains("dfu mode") { return .dfu }
        if isRecovery || ioregLower.contains("recovery mode") { return .recovery }
        if isNormal { return .normal }
        if appleUSB { return .appleUSB }
        return .disconnected
    }

    private static func runCommand(executable: String, arguments: [String], timeout: TimeInterval) -> String {
        guard FileManager.default.isExecutableFile(atPath: executable) else { return "" }
        let task = Process()
        task.executableURL = URL(fileURLWithPath: executable)
        task.arguments = arguments
        let outputPipe = Pipe()
        let errorPipe = Pipe()
        task.standardOutput = outputPipe
        task.standardError = errorPipe
        do {
            try task.run()
        } catch {
            return ""
        }
        let deadline = Date().addingTimeInterval(timeout)
        while task.isRunning && Date() < deadline {
            Thread.sleep(forTimeInterval: 0.05)
        }
        if task.isRunning {
            task.terminate()
            task.waitUntilExit()
        }
        let out = outputPipe.fileHandleForReading.readDataToEndOfFile()
        let err = errorPipe.fileHandleForReading.readDataToEndOfFile()
        return String(data: out + err, encoding: .utf8) ?? ""
    }

    private static func canConnect(toPort port: Int) -> Bool {
        guard FileManager.default.isExecutableFile(atPath: "/usr/bin/nc") else { return false }
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/nc")
        task.arguments = ["-z", "-w", "1", "127.0.0.1", String(port)]
        do {
            try task.run()
            task.waitUntilExit()
            return task.terminationStatus == 0
        } catch {
            return false
        }
    }

    // A listening iproxy port is not proof that a device answered. Require a
    // real SSH command, then verify the mounted system volume separately.
    private static func probeMountedRamdisk() -> Bool {
        probeSSH(command: "test -f /mnt1/System/Library/CoreServices/SystemVersion.plist")
    }

    private static func probeSSH(command: String) -> Bool {
        guard let sshpass = bundledTool(named: "sshpass"),
              FileManager.default.isExecutableFile(atPath: "/usr/bin/ssh") else { return false }

        for port in [2222, 44] {
            for user in ["root", "mobile"] {
                let task = Process()
                task.executableURL = URL(fileURLWithPath: sshpass)
                task.arguments = [
                    "-p", "alpine", "/usr/bin/ssh", "-T",
                    "-o", "StrictHostKeyChecking=no",
                    "-o", "UserKnownHostsFile=/dev/null",
                    "-o", "HostKeyAlgorithms=+ssh-rsa,ssh-dss",
                    "-o", "PubkeyAcceptedKeyTypes=+ssh-rsa,ssh-dss",
                    "-o", "ConnectTimeout=1",
                    "-p", String(port), "\(user)@127.0.0.1", command
                ]
                task.standardOutput = Pipe()
                task.standardError = Pipe()
                do {
                    try task.run()
                    let deadline = Date().addingTimeInterval(2)
                    while task.isRunning && Date() < deadline {
                        Thread.sleep(forTimeInterval: 0.05)
                    }
                    if task.isRunning {
                        task.terminate()
                        task.waitUntilExit()
                    }
                    if task.terminationStatus == 0 { return true }
                } catch {
                    continue
                }
            }
        }
        return false
    }
    
    // MARK: User Input
    
    func submitUserInput(_ text: String) {
        needUserInput = false
        // Keep stdin open for subsequent prompts (kok3shi9 / hacktivate have multiple reads)
        if let handle = inputPipe?.fileHandleForWriting {
            let line = text + "\n"
            if let data = line.data(using: .utf8) {
                handle.write(data)
            }
        }
        appendOutput("[System] → 已回复: \(inputKind == .password ? "(密码)" : (text.isEmpty ? "(回车)" : text))\n")
        // Allow the next prompt to be detected
        inputTriggered = false
        promptScanBuffer = ""
    }
    
    func cancelUserInput() {
        needUserInput = false
        inputTriggered = false
        promptScanBuffer = ""
        // Closing stdin makes pending `read` get EOF and usually aborts the script
        try? inputPipe?.fileHandleForWriting.close()
        inputPipe = nil
        appendOutput("[System] 已取消输入 / 结束交互\n")
    }

    func stopCurrentProcess() {
        guard let process = currentProcess, process.isRunning else { return }
        appendOutput("[System] 正在停止当前任务并清理子进程...\n")
        needUserInput = false
        inputTriggered = false
        promptScanBuffer = ""
        try? inputPipe?.fileHandleForWriting.close()
        inputPipe = nil

        DispatchQueue.global(qos: .userInitiated).async {
            Self.terminateProcessTree(process)
        }
    }

    private static func terminateProcessTree(_ process: Process) {
        guard process.isRunning else { return }
        let processID = process.processIdentifier
        if processID > 0, FileManager.default.isExecutableFile(atPath: "/usr/bin/pkill") {
            let childTerminator = Process()
            childTerminator.executableURL = URL(fileURLWithPath: "/usr/bin/pkill")
            childTerminator.arguments = ["-TERM", "-P", String(processID)]
            try? childTerminator.run()
            childTerminator.waitUntilExit()
        }
        if process.isRunning {
            process.terminate()
        }
    }
    
    // MARK: Paths

    static func bundledTool(named name: String) -> String? {
        guard let folder = locateScriptFolder() else { return nil }
        let darwin = (folder as NSString).appendingPathComponent("Darwin")
        let requestedArch = detectArch()
        var architectures = [requestedArch]
        let markerPath = (darwin as NSString).appendingPathComponent(requestedArch)
        if FileManager.default.fileExists(atPath: markerPath),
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
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/uname")
        task.arguments = ["-m"]
        let pipe = Pipe()
        task.standardOutput = pipe
        do {
            try task.run()
            task.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            if let arch = String(data: data, encoding: .utf8)?
                .trimmingCharacters(in: .whitespacesAndNewlines), !arch.isEmpty {
                return arch
            }
        } catch {
            print("获取架构失败: \(error)")
        }
        return "arm64"
    }
    
    // MARK: Run
    
    func runInTerminal(arg: String) {
        guard let scriptDir = cachedScriptFolder else {
            appendOutput("[ERR] 找不到内置的 sshrd.sh 文件！\n")
            return
        }
        let bashCommand = "cd '\(scriptDir)' && ./sshrd.sh \(arg)"
        let appleScript = """
        tell application "Terminal"
            do script "\(bashCommand)"
            activate
        end tell
        """
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", appleScript]
        do {
            try process.run()
            appendOutput("\n[System] 已打开 macOS 终端: ./sshrd.sh \(arg)\n")
        } catch {
            appendOutput("[ERR] 唤起终端失败: \(error.localizedDescription)\n")
        }
    }
    
    private func showBackupSuccessAlert(folderURL: URL, target: String) {
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = LanguageManager.tr("🎉 %@ 备份成功！").replacingOccurrences(of: "%@", with: target)
            alert.informativeText = LanguageManager.tr("备份文件已保存到您的桌面：\n%@").replacingOccurrences(of: "%@", with: folderURL.path)
            alert.alertStyle = .informational
            alert.addButton(withTitle: LanguageManager.tr("在 Finder 中查看"))
            alert.addButton(withTitle: LanguageManager.tr("好的"))
            if alert.runModal() == .alertFirstButtonReturn {
                NSWorkspace.shared.open(folderURL)
            }
        }
    }
    
    private func copyItem(from srcPath: String, to destDir: URL, name: String) -> Bool {
        let fm = FileManager.default
        do {
            let destURL = destDir.appendingPathComponent(name)
            if fm.fileExists(atPath: destURL.path) {
                try fm.removeItem(at: destURL)
            }
            try fm.copyItem(atPath: srcPath, toPath: destURL.path)
            if let attributes = try? fm.attributesOfItem(atPath: destURL.path),
               let size = attributes[.size] as? NSNumber {
                let sizeMB = Double(truncating: size) / 1024 / 1024
                DispatchQueue.main.async {
                    self.appendOutput("[System] 📁 \(name) 已同步 (\(String(format: "%.2f", sizeMB)) MB)\n")
                }
            }
            return true
        } catch {
            DispatchQueue.main.async {
                self.appendOutput("[System] ⚠️ 复制 \(name) 失败: \(error.localizedDescription)\n")
            }
            return false
        }
    }
    
    private func ensureBackupDir() -> URL? {
        let fm = FileManager.default
        guard let desktopURL = fm.urls(for: .desktopDirectory, in: .userDomainMask).first else {
            DispatchQueue.main.async { self.appendOutput("[ERR] 无法定位桌面路径！\n") }
            return nil
        }
        let dir = desktopURL.appendingPathComponent("SSHRD_Backups")
        do {
            if !fm.fileExists(atPath: dir.path) {
                try fm.createDirectory(at: dir, withIntermediateDirectories: true)
            }
            return dir
        } catch {
            DispatchQueue.main.async { self.appendOutput("[ERR] 创建备份目录失败: \(error)\n") }
            return nil
        }
    }
    
    private func syncNamedItem(
        scriptDir: String,
        relativePath: String,
        destName: String,
        label: String,
        backupDir: URL
    ) {
        let srcPath = (scriptDir as NSString).appendingPathComponent(relativePath)
        if FileManager.default.fileExists(atPath: srcPath),
           copyItem(from: srcPath, to: backupDir, name: destName) {
            DispatchQueue.main.async {
                self.appendOutput("\n[System] ✅ \(label) 已保存到桌面：\(backupDir.path)\n")
            }
            showBackupSuccessAlert(folderURL: backupDir, target: label)
        } else {
            DispatchQueue.main.async {
                self.appendOutput("\n[System] ⚠️ 未找到\(label)，请确认操作是否成功完成。\n")
            }
        }
    }
    
    private func syncSpecificTarget(scriptDir: String, target: String) {
        guard let backupDir = ensureBackupDir() else { return }
        let fm = FileManager.default
        
        switch target {
        case "activation_records":
            syncNamedItem(
                scriptDir: scriptDir,
                relativePath: "userdata/activation_records",
                destName: "activation_records",
                label: "激活文件",
                backupDir: backupDir
            )
            
        case "factorydata":
            let possibleNames = ["userdata/factorydata_backup", "userdata/factorydata", "factorydata_backup", "factorydata"]
            for name in possibleNames {
                let srcPath = (scriptDir as NSString).appendingPathComponent(name)
                if fm.fileExists(atPath: srcPath),
                   copyItem(from: srcPath, to: backupDir, name: "FactoryData") {
                    DispatchQueue.main.async {
                        self.appendOutput("\n[System] ✅ FactoryData 已保存到桌面：\(backupDir.path)\n")
                    }
                    showBackupSuccessAlert(folderURL: backupDir, target: "FactoryData")
                    return
                }
            }

        case "userdata":
            syncNamedItem(
                scriptDir: scriptDir,
                relativePath: "userdata",
                destName: "userdata",
                label: "用户数据",
                backupDir: backupDir
            )
            if let enumerator = fm.enumerator(atPath: scriptDir) {
                while let item = enumerator.nextObject() as? String {
                    guard item.localizedCaseInsensitiveContains("factorydata") else { continue }
                    let srcPath = (scriptDir as NSString).appendingPathComponent(item)
                    var isDir: ObjCBool = false
                    fm.fileExists(atPath: srcPath, isDirectory: &isDir)
                    guard isDir.boolValue else { continue }
                    let destName = "FactoryData_" + item.replacingOccurrences(of: "/", with: "_")
                    if copyItem(from: srcPath, to: backupDir, name: destName) {
                        DispatchQueue.main.async {
                            self.appendOutput("\n[System] 🔍 发现 FactoryData 子目录: \(item)\n")
                            self.appendOutput("\n[System] ✅ FactoryData 已保存到桌面：\(backupDir.path)\n")
                        }
                        showBackupSuccessAlert(folderURL: backupDir, target: "FactoryData")
                        return
                    }
                }
            }
            
        case "disk":
            syncNamedItem(
                scriptDir: scriptDir,
                relativePath: "userdata/disk",
                destName: "disk_dumps",
                label: "磁盘镜像",
                backupDir: backupDir
            )
            
        case "shsh2":
            syncNamedItem(
                scriptDir: scriptDir,
                relativePath: "userdata/shsh2",
                destName: "shsh2",
                label: "SHSH Blobs",
                backupDir: backupDir
            )
            
        default:
            DispatchQueue.main.async {
                self.appendOutput("\n[System] ⚠️ 未知的同步目标: \(target)\n")
            }
        }
    }

    func syncLocalFiles(_ target: String) {
        guard let scriptDir = cachedScriptFolder else {
            appendOutput("[ERR] 找不到内置的 sshrd.sh 文件！\n")
            return
        }
        syncSpecificTarget(scriptDir: scriptDir, target: target)
    }

    func openLocalFolder(_ target: String) {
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
            NSWorkspace.shared.open(folderURL)
            appendOutput("\n[System] 已打开目录：(folderURL.path)\n")
        } catch {
            appendOutput("[ERR] 创建目录失败：(error.localizedDescription)\n")
        }
    }
    
    private func checkForInputPrompt(_ text: String) {
        if needUserInput || inputTriggered { return }
        
        let cleanChunk = text.replacingOccurrences(
            of: "\u{1B}\\[[0-9;]*[a-zA-Z]",
            with: "",
            options: .regularExpression
        )
        promptScanBuffer += cleanChunk
        if promptScanBuffer.count > 4000 {
            promptScanBuffer = String(promptScanBuffer.suffix(2000))
        }
        
        let lowered = promptScanBuffer.lowercased()

        // The injection script reports this marker when the device is not jailbroken.
        if lowered.contains("cydia_no_stash") &&
            !consumedPromptKeys.contains("openssh_injection_jailbreak") {
            consumedPromptKeys.insert("openssh_injection_jailbreak")
            DispatchQueue.main.async {
                let alert = NSAlert()
                alert.messageText = LanguageManager.tr("需要先越狱")
                alert.informativeText = LanguageManager.tr("未检测到 /mnt1/.cydia_no_stash，请先完成越狱后再注入 OpenSSH。")
                alert.alertStyle = .warning
                alert.addButton(withTitle: LanguageManager.tr("确定"))
                alert.runModal()
            }
        } else if lowered.contains("serial_recovery") &&
                    !consumedPromptKeys.contains("openssh_serial_recovery") {
            consumedPromptKeys.insert("openssh_serial_recovery")
            DispatchQueue.main.async {
                let alert = NSAlert()
                alert.messageText = LanguageManager.tr("正在获取序列号")
                alert.informativeText = LanguageManager.tr("无法读取系统版本，设备将暂时进入恢复模式读取序列号。")
                alert.alertStyle = .informational
                alert.addButton(withTitle: LanguageManager.tr("确定"))
                alert.runModal()
            }
        } else if lowered.contains("serial_unavailable") &&
                    !consumedPromptKeys.contains("openssh_serial_unavailable") {
            consumedPromptKeys.insert("openssh_serial_unavailable")
            DispatchQueue.main.async {
                let alert = NSAlert()
                alert.messageText = LanguageManager.tr("未读取到序列号")
                alert.informativeText = LanguageManager.tr("请进入恢复模式获取序列号，并修改备份激活文件文件夹的名称。")
                alert.alertStyle = .warning
                alert.addButton(withTitle: LanguageManager.tr("确定"))
                alert.runModal()
            }
        } else if (lowered.contains("[error]") || lowered.contains("[err]")) &&
                    !consumedPromptKeys.contains("script_error_alert") {
            consumedPromptKeys.insert("script_error_alert")
            DispatchQueue.main.async {
                let alert = NSAlert()
                alert.messageText = LanguageManager.tr("命令执行失败")
                alert.informativeText = LanguageManager.tr("检测到脚本错误，请查看控制台输出。")
                alert.alertStyle = .critical
                alert.addButton(withTitle: LanguageManager.tr("确定"))
                alert.runModal()
            }
        }
        
        // key avoids double-popups when both precursor stdout and read -p stderr match
        let matched: (key: String, ScriptInputKind, String, String)? = {
            if lowered.contains("enter ssh password") {
                return ("ssh_password", .password, LanguageManager.tr("SSH 密码"), LanguageManager.tr("请输入设备的 SSH 密码"))
            }
            if lowered.contains("use default password 'alpine'")
                || lowered.contains("use default password alpine") {
                return ("default_password", .confirmYN, LanguageManager.tr("使用默认密码？"), LanguageManager.tr("是否使用默认密码 alpine？\n选「否」会再弹出密码输入框。"))
            }
            if lowered.contains("this will install kok3shi9")
                || (lowered.contains("continue?") && lowered.contains("y/n")) {
                return ("kok3shi9_continue", .confirmYN, LanguageManager.tr("是否继续？"), LanguageManager.tr("确认安装 kok3shi9 越狱？"))
            }
            if lowered.contains("reboot device now") {
                let message = lowered.contains("hacktivation completed")
                    ? LanguageManager.tr("Hacktivate 已完成。是否现在重启设备以使更改生效？")
                    : LanguageManager.tr("是否现在重启设备以生效？")
                return ("reboot_now", .confirmYN, LanguageManager.tr("是否重启设备？"), message)
            }
            if lowered.contains("jailbreak files installed successfully") {
                return ("reboot_now", .confirmYN, LanguageManager.tr("是否重启设备？"), LanguageManager.tr("是否现在重启设备以生效？"))
            }
            if lowered.contains("is the device back at the lock screen/home screen after exiting recovery") {
                return ("openssh_device_back", .confirmYes, LanguageManager.tr("确认设备状态"), LanguageManager.tr("设备是否已回到锁屏/主屏幕？\n确认后继续通过 OpenSSH 提取激活文件。"))
            }
            if lowered.contains("is the device back")
                || lowered.contains("lock screen or home screen") {
                return ("device_back", .confirmYes, LanguageManager.tr("确认设备状态"), LanguageManager.tr("设备是否已回到锁屏/主屏幕？\n确认后继续完成越狱。"))
            }
            if lowered.contains("press enter to return")
                || lowered.contains("press enter/return to continue")
                || lowered.contains("kok3shi9 jailbreak only supports")
                || lowered.contains("only compatible with ios") {
                let trollstore = lowered.contains("only compatible with ios 14.0-16.6.1")
                return ("press_enter_\(trollstore ? "trollstore" : "generic")", .pressEnter,
                        trollstore ? LanguageManager.tr("TrollStore 兼容性提示") : LanguageManager.tr("按回车返回"),
                        trollstore ? LanguageManager.tr("TrollStore 仅支持 iOS 14.0-16.6.1、16.7 (20H18) 和 17.0。是否继续？") : LanguageManager.tr("按回车继续"))
            }
            if lowered.contains("please enter ios version") {
                return ("ios_version", .text, LanguageManager.tr("输入 iOS 版本"), LanguageManager.tr("请输入 iOS 版本号"))
            }
            if lowered.contains("(y/n)") || lowered.contains("y/n:") {
                return ("generic_yn", .confirmYN, LanguageManager.tr("需要确认"), LanguageManager.tr("请选择是或否"))
            }
            return nil
        }()
        
        guard let match = matched, !consumedPromptKeys.contains(match.key) else { return }
        
        consumedPromptKeys.insert(match.key)
        inputTriggered = true
        inputKind = match.1
        inputTitle = match.2
        inputPrompt = match.2
        inputMessage = match.3
        needUserInput = true
        promptScanBuffer = ""
    }
    
    func runInternalScript(arg: String, syncTarget: String?) {
        guard !isRunning else { return }
        guard let scriptDir = cachedScriptFolder else {
            appendOutput("[ERR] 找不到 sshrd.sh 文件！\n")
            return
        }
        let scriptPath = (scriptDir as NSString).appendingPathComponent("sshrd.sh")
        executeScript(scriptPath: scriptPath, scriptDir: scriptDir, arg: arg, syncTarget: syncTarget)
    }

    func runPowerAction(_ command: String) {
        guard !isRunning else { return }
        guard let diagnostics = Self.bundledTool(named: "idevicediagnostics") else {
            appendOutput("[ERR] 找不到内置 idevicediagnostics！\n")
            return
        }
        isRunning = true
        appendOutput("\n[System] 直接执行设备电源操作: idevicediagnostics \(command)\n")
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            let task = Process()
            task.executableURL = URL(fileURLWithPath: diagnostics)
            task.arguments = [command]
            let outputPipe = Pipe()
            task.standardOutput = outputPipe
            task.standardError = outputPipe
            do {
                try task.run()
                let output = outputPipe.fileHandleForReading.readDataToEndOfFile()
                task.waitUntilExit()
                let text = String(data: output, encoding: .utf8) ?? ""
                DispatchQueue.main.async {
                    if !text.isEmpty { self.appendOutput(text) }
                    self.isRunning = false
                    self.appendOutput(task.terminationStatus == 0
                        ? "\n[System] 设备电源操作已完成。\n"
                        : "\n[System] 设备电源操作失败（状态码 \(task.terminationStatus)）。\n")
                }
            } catch {
                DispatchQueue.main.async {
                    self.isRunning = false
                    self.appendOutput("\n[ERR] 无法执行设备电源操作: \(error.localizedDescription)\n")
                }
            }
        }
    }
    
    private func executeScript(scriptPath: String, scriptDir: String, arg: String, syncTarget: String?) {
        isRunning = true
        needUserInput = false
        inputTriggered = false
        promptScanBuffer = ""
        consumedPromptKeys.removeAll()
        appendOutput("\n[System] 执行指令: ./sshrd.sh \(arg)\n")
        appendOutput("[System] 脚本目录: \(scriptDir)\n")
        appendOutput("----------------------------------------\n")
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            
            let task = Process()
            // Use `script` so the shell gets a TTY — required for reliable `read -p` / `read -s`
            task.executableURL = URL(fileURLWithPath: "/usr/bin/script")
            task.currentDirectoryURL = URL(fileURLWithPath: scriptDir)
            task.arguments = ["-q", "/dev/null", "/bin/sh", scriptPath, arg]
            
            var environment = ProcessInfo.processInfo.environment
            let existingPath = environment["PATH"] ?? ""
            let arch = self.cachedArch
            let localBinPath = "\(scriptDir)/Darwin/\(arch):\(scriptDir)/Darwin/\(arch)/lib:\(scriptDir):/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
            environment["PATH"] = "\(localBinPath):\(existingPath)"
            environment["TERM"] = "xterm-256color"
            // Force prompts / progress to line-buffer where possible
            environment["PYTHONUNBUFFERED"] = "1"
            task.environment = environment
            
            let outputPipe = Pipe()
            let errorPipe = Pipe()
            let inputPipe = Pipe()
            task.standardOutput = outputPipe
            task.standardError = errorPipe
            task.standardInput = inputPipe
            self.currentProcess = task
            self.inputPipe = inputPipe
            
            let handleOutput: (FileHandle) -> Void = { [weak self] handle in
                let data = handle.availableData
                guard !data.isEmpty, let str = String(data: data, encoding: .utf8), !str.isEmpty else { return }
                self?.appendOutput(str)
                DispatchQueue.main.async {
                    self?.checkForInputPrompt(str)
                }
            }
            
            outputPipe.fileHandleForReading.readabilityHandler = { handle in
                handleOutput(handle)
            }
            errorPipe.fileHandleForReading.readabilityHandler = { handle in
                handleOutput(handle)
            }
            
            do {
                try task.run()
                task.waitUntilExit()
                let terminationStatus = task.terminationStatus
                outputPipe.fileHandleForReading.readabilityHandler = nil
                errorPipe.fileHandleForReading.readabilityHandler = nil
                try? outputPipe.fileHandleForReading.close()
                try? errorPipe.fileHandleForReading.close()
                try? inputPipe.fileHandleForWriting.close()
                
                DispatchQueue.main.async {
                    self.isRunning = false
                    self.needUserInput = false
                    self.inputTriggered = false
                    self.promptScanBuffer = ""
                    self.inputPipe = nil
                    self.currentProcess = nil
                    if terminationStatus == 0 {
                        self.appendOutput("\n[System] 命令执行完毕。\n")
                    } else {
                        self.appendOutput("\n[System] 命令已停止或执行失败（状态码 \(terminationStatus)）。\n")
                        if arg == "--inject-openssh" {
                            let alert = NSAlert()
                            alert.messageText = LanguageManager.tr("OpenSSH 注入失败")
                            alert.informativeText = "\(LanguageManager.tr("脚本执行失败，请查看控制台输出。")) (status \(terminationStatus))"
                            alert.alertStyle = .critical
                            alert.addButton(withTitle: LanguageManager.tr("确定"))
                            alert.runModal()
                        }
                    }
                    if terminationStatus == 0, let target = syncTarget {
                        self.syncSpecificTarget(scriptDir: scriptDir, target: target)
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.appendOutput("[ERR] 执行异常: \(error.localizedDescription)\n")
                    self.isRunning = false
                    self.needUserInput = false
                    self.inputTriggered = false
                    self.promptScanBuffer = ""
                    self.inputPipe = nil
                    self.currentProcess = nil
                }
            }
        }
    }
}

// MARK: - Visual Effect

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
