# Homebrew tap for Fastmark

从源码构建 macOS 版 [Fastmark](https://github.com/itachi114514/fastmark)。这是 MuBai-He 维护的社区 tap。当前配方固定到 [界面 PR #3 的提交 c02c84d](https://github.com/MuBai-He/fastmark/commit/c02c84dbc9f6310c786916a333b1c1583e053ebe)，Homebrew 版本为 `0.1.0-preview.1`。

## 安装

需要 Homebrew 和 Xcode 命令行工具。首次安装会下载并编译 KDE Frameworks 和公式渲染库，可能需要几分钟。

```sh
brew install MuBai-He/tap/fastmark
```

## 启动

```sh
fastmark
fastmark notes.md
open "$(brew --prefix fastmark)/Fastmark.app"
```

Homebrew 管理应用包和命令行入口。如果想从 Finder 的「应用程序」启动，可在当前用户的应用目录创建一个随 Homebrew 升级的链接：

```sh
mkdir -p "$HOME/Applications"
ln -s "$(brew --prefix fastmark)/Fastmark.app" "$HOME/Applications/"
```

## 更新与卸载

```sh
brew update
brew upgrade fastmark
brew uninstall fastmark
```

如果创建了 Finder 链接，卸载后也可以在 Finder 中移除该链接。
