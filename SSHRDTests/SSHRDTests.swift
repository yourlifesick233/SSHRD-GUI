import XCTest
@testable import SSHRD

final class DialogConvergenceTests: XCTestCase {

    private func makeRunner() -> ScriptRunner {
        let runner = ScriptRunner(startMonitoring: false)
        runner.transitionDelay = 0.08
        return runner
    }

    private func waitForCooldown(_ runner: ScriptRunner, extra: TimeInterval = 0.08) {
        let exp = expectation(description: "dialog cooldown")
        DispatchQueue.main.asyncAfter(deadline: .now() + runner.transitionDelay + extra) {
            exp.fulfill()
        }
        wait(for: [exp], timeout: 2)
    }

    private func waitUntil(timeout: TimeInterval = 5, condition: @escaping () -> Bool) {
        let exp = expectation(description: "condition met")
        let timer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { timer in
            if condition() {
                timer.invalidate()
                exp.fulfill()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        wait(for: [exp], timeout: timeout)
        timer.invalidate()
    }

    private func makeTempScript(body: String) throws -> (dir: String, path: String) {
        let dirURL = FileManager.default.temporaryDirectory.appendingPathComponent("sshrd_test_\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dirURL, withIntermediateDirectories: true)
        let scriptURL = dirURL.appendingPathComponent("test.sh")
        let content = "#!/usr/bin/env bash\n" + body + "\n"
        try content.write(to: scriptURL, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: scriptURL.path)
        return (dirURL.path, scriptURL.path)
    }

    func testOnlyOneDialogIsVisibleAtATime() {
        let runner = makeRunner()
        var firstAnswered = false
        var secondAnswered = false

        runner.enqueueNotice(title: "A", message: "first") { firstAnswered = true }
        runner.enqueueNotice(title: "B", message: "second") { secondAnswered = true }

        XCTAssertEqual(runner.activeDialog?.title, "A")
        XCTAssertEqual(runner.queuedDialogCount, 1)
        XCTAssertFalse(firstAnswered)
        XCTAssertFalse(secondAnswered)

        runner.finishDialog(primary: true)
        XCTAssertTrue(firstAnswered)
        XCTAssertNil(runner.activeDialog)
        XCTAssertTrue(runner.isInTransitionCooldown)
        XCTAssertTrue(runner.isActionBlocked)

        waitForCooldown(runner)
        XCTAssertEqual(runner.activeDialog?.title, "B")
        XCTAssertEqual(runner.queuedDialogCount, 0)
        XCTAssertFalse(secondAnswered)

        runner.finishDialog(primary: true)
        XCTAssertTrue(secondAnswered)
        waitForCooldown(runner)
        XCTAssertNil(runner.activeDialog)
        XCTAssertFalse(runner.isModalBusy)
        XCTAssertFalse(runner.isActionBlocked)
    }

    func testCooldownPreventsImmediateRePresentationInsideCallback() {
        let runner = makeRunner()
        runner.enqueueNotice(title: "First", message: "") {
            runner.enqueueNotice(title: "FollowUp", message: "sync")
        }

        XCTAssertEqual(runner.activeDialog?.title, "First")
        runner.finishDialog(primary: true)

        XCTAssertNil(runner.activeDialog)
        XCTAssertEqual(runner.queuedDialogCount, 1)
        XCTAssertTrue(runner.isInTransitionCooldown)

        waitForCooldown(runner)
        XCTAssertEqual(runner.activeDialog?.title, "FollowUp")
        XCTAssertEqual(runner.queuedDialogCount, 0)

        runner.finishDialog(primary: true)
        waitForCooldown(runner)
        XCTAssertNil(runner.activeDialog)
    }

    func testStaleDismissalCannotDismissNextDialog() {
        let runner = makeRunner()
        var secondCancelled = false
        runner.enqueueNotice(title: "A", message: "")
        let firstID = runner.activeDialog?.id
        XCTAssertNotNil(firstID)

        runner.enqueueDialog(AppDialog(
            kind: .notice,
            role: .notice,
            title: "B",
            message: "",
            onSecondary: { secondCancelled = true }
        ))

        runner.finishDialog(primary: true)
        waitForCooldown(runner)
        XCTAssertEqual(runner.activeDialog?.title, "B")

        runner.dismissActiveDialog(matching: firstID)
        XCTAssertEqual(runner.activeDialog?.title, "B")
        XCTAssertFalse(secondCancelled)
    }

    func testDoubleFinishAndDismissOnlyFiresCallbackOnce() {
        let runner = makeRunner()
        var primaryCount = 0
        var secondaryCount = 0
        runner.enqueueDialog(AppDialog(
            kind: .notice,
            role: .notice,
            title: "Once",
            onPrimary: { _ in primaryCount += 1 },
            onSecondary: { secondaryCount += 1 }
        ))
        let dialogID = runner.activeDialog?.id

        runner.finishDialog(primary: true)
        runner.finishDialog(primary: true)
        runner.dismissActiveDialog(matching: dialogID)

        XCTAssertEqual(primaryCount, 1)
        XCTAssertEqual(secondaryCount, 0)
    }

    func testDedupeKeyDropsRepeatedNotice() {
        let runner = makeRunner()
        runner.enqueueNotice(key: "same-key", title: "A", message: "")
        runner.enqueueNotice(key: "same-key", title: "A2", message: "")
        XCTAssertEqual(runner.queuedDialogCount, 0)

        runner.finishDialog(primary: true)
        waitForCooldown(runner)

        runner.enqueueNotice(key: "same-key", title: "B", message: "")
        waitForCooldown(runner)
        XCTAssertNil(runner.activeDialog)
    }

    func testDuplicateConfirmationIsBlocked() {
        let runner = makeRunner()
        runner.requestConfirmation(title: "Confirm 1", message: "m1") {}
        runner.requestConfirmation(title: "Confirm 2", message: "m2") {}

        XCTAssertEqual(runner.activeDialog?.title, "Confirm 1")
        XCTAssertEqual(runner.queuedDialogCount, 0)
    }

    func testAuxiliarySheetPreemptsDialogUntilSheetClosesAndCooldownCompletes() {
        let runner = makeRunner()
        runner.setAuxiliarySheetPresented(true)

        runner.enqueueNotice(title: "AfterSheet", message: "body")
        XCTAssertNil(runner.activeDialog)
        XCTAssertTrue(runner.requestCloseAuxiliarySheet)
        XCTAssertEqual(runner.queuedDialogCount, 1)

        runner.setAuxiliarySheetPresented(false)
        XCTAssertFalse(runner.requestCloseAuxiliarySheet)
        XCTAssertNil(runner.activeDialog)
        XCTAssertTrue(runner.isInTransitionCooldown)

        waitForCooldown(runner)
        XCTAssertEqual(runner.activeDialog?.title, "AfterSheet")
        XCTAssertEqual(runner.queuedDialogCount, 0)
    }

    func testConfirmWritesScriptValue() {
        let runner = makeRunner()
        var received: String?
        runner.enqueueDialog(AppDialog(
            kind: .confirmYN,
            role: .notice,
            title: "需要确认",
            primaryValue: "y",
            onPrimary: { received = $0 }
        ))

        runner.finishDialog(primary: true)
        XCTAssertEqual(received, "y")
    }

    func testSecondaryButtonRunsCancelHandler() {
        let runner = makeRunner()
        var primaryCalled = false
        var secondaryCalled = false
        runner.enqueueDialog(AppDialog(
            kind: .confirmYN,
            role: .notice,
            title: "需要确认",
            onPrimary: { _ in primaryCalled = true },
            onSecondary: { secondaryCalled = true }
        ))

        runner.finishDialog(primary: false)
        XCTAssertFalse(primaryCalled)
        XCTAssertTrue(secondaryCalled)
    }

    func testDismissCallsSecondaryHandler() {
        let runner = makeRunner()
        var secondaryCalled = false
        runner.enqueueDialog(AppDialog(
            kind: .notice,
            role: .notice,
            title: "通知",
            onSecondary: { secondaryCalled = true }
        ))

        runner.dismissActiveDialog()
        XCTAssertTrue(secondaryCalled)
        XCTAssertNil(runner.activeDialog)
    }

    func testInputDialogUsesTypedTextNotPrimaryValue() {
        let runner = makeRunner()
        var received: String?
        runner.enqueueDialog(AppDialog(
            kind: .text,
            role: .notice,
            title: "输入 iOS 版本",
            primaryValue: "should-not-be-used",
            onPrimary: { received = $0 }
        ))

        runner.finishDialog(primary: true, text: "10.0.1")
        XCTAssertEqual(received, "10.0.1")
    }

    func testInvalidIOSVersionValidationProducesSingleFailureDialog() {
        XCTAssertTrue(ScriptRunner.isValidIOSVersion("10.0.1"))
        XCTAssertTrue(ScriptRunner.isValidIOSVersion("15.6"))
        XCTAssertFalse(ScriptRunner.isValidIOSVersion(""))
        XCTAssertFalse(ScriptRunner.isValidIOSVersion("   "))
        XCTAssertFalse(ScriptRunner.isValidIOSVersion("15..6"))
        XCTAssertFalse(ScriptRunner.isValidIOSVersion("abc"))

        let runner = makeRunner()
        runner.buildRamdisk(version: "bad-ver", actionTitle: "制作 Ramdisk")

        XCTAssertFalse(runner.isRunning)
        XCTAssertNotNil(runner.activeDialog)
        XCTAssertEqual(runner.activeDialog?.severity, .warning)
        XCTAssertEqual(runner.queuedDialogCount, 0)
    }

    func testScriptSuccessConvergesToSingleSuccessDialog() throws {
        let (dir, path) = try makeTempScript(body: """
        echo "[*] Working..."
        exit 0
        """)
        defer { try? FileManager.default.removeItem(atPath: dir) }

        let runner = makeRunner()
        runner.runCustomScript(scriptPath: path, scriptDir: dir, arg: "clean", actionTitle: "清理缓存")

        waitUntil { !runner.isRunning && runner.activeDialog != nil }
        XCTAssertEqual(runner.activeDialog?.severity, .informational)
        XCTAssertEqual(runner.queuedDialogCount, 0)

        runner.finishDialog(primary: true)
        waitForCooldown(runner)
        XCTAssertNil(runner.activeDialog)
        XCTAssertEqual(runner.queuedDialogCount, 0)
    }

    func testScriptMultipleErrorsConsolidateIntoSingleFailureDialog() throws {
        let (dir, path) = try makeTempScript(body: """
        echo "[ERROR] /mnt1/.cydia_no_stash not found. Please jailbreak the device first."
        echo "[ERROR] Secondary failure detail"
        echo "[ERROR] An error occurred"
        exit 1
        """)
        defer { try? FileManager.default.removeItem(atPath: dir) }

        let runner = makeRunner()
        runner.runCustomScript(scriptPath: path, scriptDir: dir, arg: "--inject-openssh", actionTitle: "注入 OpenSSH")

        waitUntil { !runner.isRunning && runner.activeDialog != nil }
        XCTAssertEqual(runner.activeDialog?.severity, .critical)
        XCTAssertTrue(runner.activeDialog?.message.contains("cydia_no_stash") == true)
        XCTAssertEqual(runner.queuedDialogCount, 0)

        runner.finishDialog(primary: true)
        waitForCooldown(runner)
        XCTAssertNil(runner.activeDialog)
    }

    func testScriptZeroExitWithErrorLineStillConvergesToFailure() throws {
        let (dir, path) = try makeTempScript(body: """
        echo "[ERROR] Failed to restore one or more activation files"
        exit 0
        """)
        defer { try? FileManager.default.removeItem(atPath: dir) }

        let runner = makeRunner()
        runner.runCustomScript(scriptPath: path, scriptDir: dir, arg: "--restore-activation", actionTitle: "还原激活文件")

        waitUntil { !runner.isRunning && runner.activeDialog != nil }
        XCTAssertEqual(runner.activeDialog?.severity, .critical)
        XCTAssertTrue(runner.activeDialog?.message.contains("Failed to restore") == true)
        XCTAssertEqual(runner.queuedDialogCount, 0)
    }

    func testScriptUserStopConvergesToSingleStoppedDialog() throws {
        let (dir, path) = try makeTempScript(body: """
        echo "[*] Waiting..."
        sleep 30
        """)
        defer { try? FileManager.default.removeItem(atPath: dir) }

        let runner = makeRunner()
        runner.runCustomScript(scriptPath: path, scriptDir: dir, arg: "boot", actionTitle: "Boot Ramdisk")

        let waitStart = expectation(description: "wait running")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { waitStart.fulfill() }
        wait(for: [waitStart], timeout: 2)

        runner.stopCurrentProcess()

        waitUntil { !runner.isRunning && runner.activeDialog != nil }
        XCTAssertEqual(runner.activeDialog?.title, LanguageManager.tr("操作已停止"))
        XCTAssertEqual(runner.queuedDialogCount, 0)
    }

    func testInteractivePromptDoesNotDoubleTriggerAndCompletesCleanly() throws {
        let (dir, path) = try makeTempScript(body: """
        echo "[*] Jailbreak files installed successfully!"
        sleep 0.2
        read -p "[*] Reboot device now? (y/n): " ans
        if [ "$ans" != "y" ]; then
            echo "[*] Skipping reboot. Jailbreak files are installed but not activated."
            exit 0
        fi
        exit 0
        """)
        defer { try? FileManager.default.removeItem(atPath: dir) }

        let runner = makeRunner()
        runner.runCustomScript(scriptPath: path, scriptDir: dir, arg: "--jailbreak-kok3shi9", actionTitle: "kok3shi9")

        waitUntil { runner.activeDialog?.kind == .confirmYN }
        XCTAssertEqual(runner.queuedDialogCount, 0)

        runner.finishDialog(primary: false)

        waitUntil { !runner.isRunning && runner.activeDialog != nil }
        XCTAssertEqual(runner.activeDialog?.title, LanguageManager.tr("越狱文件已安装"))
        XCTAssertEqual(runner.queuedDialogCount, 0)

        runner.finishDialog(primary: true)
        waitForCooldown(runner)
        XCTAssertNil(runner.activeDialog)
    }

    func testInteractivePressEnterCancelConvergesToSingleCancelledDialog() throws {
        let (dir, path) = try makeTempScript(body: """
        echo "[WARNING] Only compatible with iOS 7-8"
        echo "[Input] Press Enter/Return to continue (or press Ctrl+C to cancel)"
        read
        echo "[*] Should not reach here"
        exit 0
        """)
        defer { try? FileManager.default.removeItem(atPath: dir) }

        let runner = makeRunner()
        runner.runCustomScript(scriptPath: path, scriptDir: dir, arg: "--brute-force", actionTitle: "破解锁屏密码")

        waitUntil { runner.activeDialog?.kind == .pressEnter }
        XCTAssertEqual(runner.queuedDialogCount, 0)

        runner.finishDialog(primary: false)

        waitUntil { !runner.isRunning && runner.activeDialog != nil }
        XCTAssertEqual(runner.activeDialog?.title, LanguageManager.tr("操作已取消"))
        XCTAssertEqual(runner.queuedDialogCount, 0)

        runner.finishDialog(primary: true)
        waitForCooldown(runner)
        XCTAssertNil(runner.activeDialog)
    }

    func testBackupSyncWithEmptyOutputDirectoryConvergesToFailure() throws {
        let (dir, path) = try makeTempScript(body: """
        mkdir -p userdata/shsh2
        exit 0
        """)
        defer { try? FileManager.default.removeItem(atPath: dir) }

        let runner = makeRunner()
        runner.runCustomScript(scriptPath: path, scriptDir: dir, arg: "dump-blobs", actionTitle: "Dump SHSH Blobs", syncTarget: "shsh2")

        waitUntil { !runner.isRunning && runner.activeDialog != nil }
        XCTAssertEqual(runner.activeDialog?.severity, .critical)
        XCTAssertEqual(runner.queuedDialogCount, 0)
    }

    func testHFSBackupMovedToMediaSkipsDesktopSyncAndSucceeds() throws {
        let (dir, path) = try makeTempScript(body: """
        echo "[*] Activation files moved to /private/var/mobile/Media on device, and can be accessed at normal mode using iDescriptor"
        exit 0
        """)
        defer { try? FileManager.default.removeItem(atPath: dir) }

        let runner = makeRunner()
        runner.runCustomScript(scriptPath: path, scriptDir: dir, arg: "--backup-activation-hfs", actionTitle: "备份激活文件 (HFS)", syncTarget: "activation_records")

        waitUntil { !runner.isRunning && runner.activeDialog != nil }
        XCTAssertEqual(runner.activeDialog?.severity, .informational)
        XCTAssertTrue(runner.activeDialog?.message.contains("/private/var/mobile/Media") == true)
        XCTAssertEqual(runner.queuedDialogCount, 0)
    }

    func testScriptCrashWhileInteractivePromptOpenPurgesPromptAndShowsSingleFailure() throws {
        let (dir, path) = try makeTempScript(body: """
        printf "[*] Continue? (y/n): "
        sleep 0.35
        echo ""
        echo "[ERROR] Device disconnected unexpectedly"
        exit 1
        """)
        defer { try? FileManager.default.removeItem(atPath: dir) }

        let runner = makeRunner()
        runner.runCustomScript(scriptPath: path, scriptDir: dir, arg: "--jailbreak-kok3shi9", actionTitle: "kok3shi9")

        waitUntil { runner.activeDialog?.kind == .confirmYN }
        XCTAssertEqual(runner.queuedDialogCount, 0)

        waitUntil { !runner.isRunning && runner.activeDialog?.kind == .notice }
        XCTAssertEqual(runner.activeDialog?.severity, .critical)
        XCTAssertTrue(runner.activeDialog?.message.contains("Device disconnected unexpectedly") == true)
        XCTAssertEqual(runner.queuedDialogCount, 0)

        runner.finishDialog(primary: true)
        waitForCooldown(runner)
        XCTAssertNil(runner.activeDialog)
    }

    func testMultiStepInteractiveFlowConvergesToSingleSuccessDialog() throws {
        let (dir, path) = try makeTempScript(body: """
        read -p "[*] Use default password 'alpine'? (y/n): " use_default
        if [ "$use_default" = "n" ]; then
            read -s -p "[*] Enter SSH password: " pass
            echo ""
        fi
        echo "[*] Hacktivation completed!"
        read -p "[*] Reboot device now? (y/n): " reboot_ans
        exit 0
        """)
        defer { try? FileManager.default.removeItem(atPath: dir) }

        let runner = makeRunner()
        runner.runCustomScript(scriptPath: path, scriptDir: dir, arg: "hacktivate", actionTitle: "Hacktivate")

        waitUntil { runner.activeDialog?.kind == .confirmYN }
        runner.finishDialog(primary: false)

        waitUntil { runner.activeDialog?.kind == .password }
        XCTAssertEqual(runner.queuedDialogCount, 0)
        runner.finishDialog(primary: true, text: "custompass")

        waitUntil { runner.activeDialog?.kind == .confirmYN }
        XCTAssertEqual(runner.queuedDialogCount, 0)
        runner.finishDialog(primary: false)

        waitUntil { !runner.isRunning && runner.activeDialog?.kind == .notice }
        XCTAssertEqual(runner.activeDialog?.severity, .informational)
        XCTAssertEqual(runner.queuedDialogCount, 0)

        runner.finishDialog(primary: true)
        waitForCooldown(runner)
        XCTAssertNil(runner.activeDialog)
        XCTAssertFalse(runner.isModalBusy)
    }

    func testOpenLocalFolderDoesNotShowAnyDialog() {
        let runner = makeRunner()
        runner.openLocalFolder("unknown_target")
        XCTAssertNil(runner.activeDialog)
        XCTAssertEqual(runner.queuedDialogCount, 0)
        XCTAssertFalse(runner.isModalBusy)
    }

    func testAllCommandDialogsHaveEnglishTranslations() throws {
        let originalLang = UserDefaults.standard.string(forKey: "AppLanguage")
        UserDefaults.standard.set("en", forKey: "AppLanguage")
        defer {
            if let originalLang {
                UserDefaults.standard.set(originalLang, forKey: "AppLanguage")
            } else {
                UserDefaults.standard.removeObject(forKey: "AppLanguage")
            }
        }

        let containsChinese: (String) -> Bool = { text in
            text.range(of: #"[\u{4E00}-\u{9FFF}]"#, options: .regularExpression) != nil
        }

        for (zhKey, enValue) in LanguageManager.en {
            XCTAssertFalse(enValue.isEmpty, "Empty English mapping for \(zhKey)")
            XCTAssertFalse(containsChinese(enValue), "English mapping still has Chinese for \(zhKey): \(enValue)")
        }

        let (dir, path) = try makeTempScript(body: "exit 0")
        defer { try? FileManager.default.removeItem(atPath: dir) }

        let runner = makeRunner()
        runner.runCustomScript(scriptPath: path, scriptDir: dir, arg: "clean", actionTitle: LanguageManager.tr("清理缓存"))
        waitUntil { !runner.isRunning && runner.activeDialog != nil }
        let dialog = try XCTUnwrap(runner.activeDialog)
        XCTAssertFalse(containsChinese(dialog.title), dialog.title)
        XCTAssertFalse(containsChinese(dialog.message), dialog.message)
        XCTAssertFalse(containsChinese(dialog.confirmTitle), dialog.confirmTitle)
    }

    func testProcessBlockTogglesPersistWithoutShowingDialogs() {
        let aisiKey = "sshrd.blockAisiAssistant"
        let finderKey = "sshrd.blockFinder"
        let origAisi = UserDefaults.standard.object(forKey: aisiKey)
        let origFinder = UserDefaults.standard.object(forKey: finderKey)
        defer {
            if let origAisi { UserDefaults.standard.set(origAisi, forKey: aisiKey) } else { UserDefaults.standard.removeObject(forKey: aisiKey) }
            if let origFinder { UserDefaults.standard.set(origFinder, forKey: finderKey) } else { UserDefaults.standard.removeObject(forKey: finderKey) }
        }

        let runner = makeRunner()
        runner.setProcessBlock(.aisiAssistant, enabled: true)
        runner.setProcessBlock(.finder, enabled: true)
        XCTAssertTrue(UserDefaults.standard.bool(forKey: aisiKey))
        XCTAssertTrue(UserDefaults.standard.bool(forKey: finderKey))
        XCTAssertNil(runner.activeDialog)
        XCTAssertEqual(runner.queuedDialogCount, 0)

        runner.setProcessBlock(.aisiAssistant, enabled: false)
        runner.setProcessBlock(.finder, enabled: false)
        XCTAssertFalse(UserDefaults.standard.bool(forKey: aisiKey))
        XCTAssertFalse(UserDefaults.standard.bool(forKey: finderKey))
    }

    func testAisiAssistantMatcherDetectsKnownVariantsOnly() {
        XCTAssertTrue(ScriptRunner.isAisiAssistantIdentifier(bundleID: "cn.i4Tools.mac", localizedName: "i4Tools"))
        XCTAssertTrue(ScriptRunner.isAisiAssistantIdentifier(bundleID: "com.i4Tools.mac", localizedName: nil))
        XCTAssertTrue(ScriptRunner.isAisiAssistantIdentifier(bundleID: "cn.i4.i4ToolsHelper", localizedName: nil))
        XCTAssertTrue(ScriptRunner.isAisiAssistantIdentifier(bundleID: nil, localizedName: "爱思助手"))
        XCTAssertFalse(ScriptRunner.isAisiAssistantIdentifier(bundleID: "com.apple.finder", localizedName: "Finder"))
        XCTAssertFalse(ScriptRunner.isAisiAssistantIdentifier(bundleID: "com.rlyuu.SSHRD", localizedName: "SSHRD"))
    }
}
