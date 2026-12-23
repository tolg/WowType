# WowType 个人增强版

本分支是 tolg 的试用构建。首个集成基线为官方 `pre-release` 的 0.7.19（`12d6ea6`）。官方仓库对应本地 `origin`，个人仓库对应 `fork`。

| 上游 PR | 作者 | 引入的提交 | 合并提交 | 试用检查 |
| --- | --- | --- | --- | --- |
| [#456](https://github.com/Gloridust/WowType/pull/456) | JinyangWang27 | 21b9486 | b321906 | 开启日期时间候选，全拼输入 nongli，确认「农历」后出现当天的三种写法 |
| [#349](https://github.com/Gloridust/WowType/pull/349) | OrekiDawson | ff657ea | a3ac0ee | 设置里换成蓝色，重启后首次唤出候选窗，检查高亮 |
| [#383](https://github.com/Gloridust/WowType/pull/383) | tolg | d697d93 | b354d3c | 竖排在屏幕底部默认从上往下，开启“首选候选词靠近光标”后从下往上，方向键和点击位置一致 |
| [#384](https://github.com/Gloridust/WowType/pull/384) | tolg | 93d7f33 | e95fd80 | 方向键浏览后回车确认，未浏览时回车仍提交原始输入 |
| [#472](https://github.com/Gloridust/WowType/pull/472) | lovelock | 7032716 | 97d3a4b | 小鹤双拼开启辅助码（默认开），测试 nirx 和 ni'rx 选「你」，再关掉检查普通双拼 |

五项均为独立合并，保留原作者和历史。表中记录的是本次引入的版本，后续 PR 更新不会自动跟随。辅码表及模块文件用 auxiliary 命名，避开 Windows 保留设备名 AUX。数据来源与许可见 [DATA.md](docs/DATA.md)。农历依赖将核心声明的最低 Rust 版本提高至 1.85。

## 分支与升级

- `main` 只跟随官方 main。向官方贡献时从干净基线新建 feat/* 或 fix/*。
- `personal-dev` 先合入官方更新和社区功能，每个 PR 单独合并。同步前查上游是否已经吸收或改写表内功能，尤其注意候选窗和引擎的变动。若官方采用不同实现，比较行为并更新本表。
- `personal` 先停在官方稳定版。自动测试和数日实际试用通过后，才从 personal-dev 快进。保留上一个可用安装包。官方安装包可能覆盖同标识的个人构建。

工作区干净时，按需手动同步官方稳定分支。合并冲突解决后再测试和推送。

```sh
git fetch origin main
git switch main
git merge --ff-only origin/main
git push fork main
git switch personal-dev
git merge --no-ff main
```

## 本地验证

以下命令假定 dist/personal-data 已按官方 make-data.sh 和 make-wubi.sh 准备好词库、整句模型及五笔数据。macOS 示例为 Apple Silicon。

```sh
cargo test --locked -p wowtype-core --no-fail-fast
python3 scripts/test-config-contract.py
macos/test.sh dist/personal-data/lexicon.tsv dist/personal-data/english.txt
RUSTUP_TOOLCHAIN=1.99.1 WOWTYPE_MACOS_ARCHS=arm64 macos/build.sh dist/personal-data dist/personal-dev
WOWTYPE_DATA_DIR="$(mktemp -d)" dist/personal-dev/WowType.app/Contents/MacOS/WowType --selftest
```

## macOS 个人版发布

应用显示版本由 core/Cargo.toml 的官方基线和 macos/tolg-version 的修订组成。修订可写 1.dev.1、1.dev.2 或 1。个人修订为 1 至 99，开发序号为 1 至 98。正式版在相同修订的所有开发版之后。升级官方基线时重置修订。系统短版本保留数字基线，构建号由基线、个人修订和开发序号组成，正式版末段为 99。

推送 personal-dev 或 personal 时，tolg macOS 工作流会测试、打包并上传通用安装包作为 CI 产物。普通推送不会创建 Release。应用只检查 [tolg 的发布页](https://github.com/tolg/WowType/releases)。安装包与官方版共用输入法标识及用户数据，更新缓存分开。开启 Beta 计划才接收开发版。词库和模型仍使用官方数据源。Windows 和 Linux 继续使用上游流程。

准备发布时更新 macos/tolg-version 和 macos/tolg-notes.md。运行 macos/tolg-version.sh 确认版本。最后一次提交的完整消息须为 `release(tolg) v<完整版本号>`，例如 `release(tolg) v0.7.19-tolg.1.dev.1`。在 personal-dev 只发预发布版，在 personal 只发正式版。推送后两项检查都通过才按该提交创建标签和 GitHub Release。不要事先手工创建同名标签。发布后可核对 SHA256SUMS 和 RELEASE-NOTES.md。
