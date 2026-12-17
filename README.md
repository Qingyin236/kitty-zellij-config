# Kitty + Zellij 开发工作区

一套在 Ubuntu / Wayland 上使用的终端配置。保留 tmux 风格的 `Ctrl+a` 前缀，默认锁定，日常输入直接交给 Zsh 和 Neovim。进入项目目录执行 `zdev`，左侧打开 `nvim .`，右侧是两个终端；`Alt+m` 打开 `top`，`Alt+f` 隐藏或显示浮窗。

**[中文使用说明与完整快捷键对照](GUIDE.md)** · 安装后按 `Ctrl+a`、`?` 可在 Zellij 内阅读。

```text
┌─────────────────────────┬──────────────┐
│                         │ shell        │
│ editor · nvim .         │ 编译 / 运行  │
│                         ├──────────────┤
│                         │ aux · 日志   │
├─────────────────────────┴──────────────┤
│ compact-bar                            │
└────────────────────────────────────────┘
```

## 按需选用

| 文件 | 用途 |
| --- | --- |
| [zellij/config.kdl](zellij/config.kdl) | `unlock-first` 预设、tmux 键位、OSC 52 复制、5 万行回滚和会话持久化 |
| [zellij/layouts/dev.kdl](zellij/layouts/dev.kdl) | 65:35 分栏、底部紧凑栏、隐藏且暂停的监控窗格 |
| [zellij/session-key.zsh](zellij/session-key.zsh) | 按序号切换或新建会话，优先匹配 `N-名称` |
| [zsh/zellij.zsh](zsh/zellij.zsh) | `zdev`、补全、Kitty Shell 集成与本地交互终端自启 |
| [kitty/](kitty/) | 可选，Catppuccin Mocha 配色、背景图、光标和剪贴板设置 |

验证版本：Zellij **0.46.1**、Kitty **0.45.0**。需要 Zsh，开发布局使用 Neovim；监控、时钟和帮助分别调用 `top`、`watch` 和 `less`。Kitty 字体为 JetBrainsMono Nerd Font Mono，可自行替换。Zellij 可以从 [官方 Releases](https://github.com/zellij-org/zellij/releases) 获取，请确保命令已在 `PATH` 中。

## 安装

以下命令从仓库根目录执行，使用标准路径 `~/.config/zellij`。只想阅读或审计文件时无需安装。

### 1. 备份和复制

已有配置会备份到独立目录。记下输出的备份路径，回滚时需要它。

```bash
(
  set -e
  mkdir -p "$HOME/.config"
  backup=$(mktemp -d "$HOME/.config/backup_kitty_zellij_XXXXXXXX")
  echo "备份目录：$backup"
  for item in .config/zellij .config/kitty .zshrc; do
    if [ -e "$HOME/$item" ]; then
      cp -a "$HOME/$item" "$backup/"
    fi
  done
  dest="$HOME/.config/zellij"
  mkdir -p "$dest/layouts"
  cp zellij/layouts/dev.kdl "$dest/layouts/"
  cp zellij/session-key.zsh zsh/zellij.zsh GUIDE.md "$dest/"
  cp zellij/config.kdl "$dest/"
  zellij setup --check
)
```

使用其他终端或保留已有 Kitty 外观时，跳过以下可选步骤。启用仓库的 Kitty 配置会隐藏 Kitty 自身的标签栏，并关闭关窗确认。

```bash
mkdir -p "$HOME/.config/kitty"
cp kitty/catppuccin-mocha.conf kitty/background.jpg kitty/kitty.conf "$HOME/.config/kitty/"
```

### 2. 启用 Zsh 集成

在 `~/.zshrc` 的补全初始化（`compinit` 或 Zim 等框架）之后加入这一行。若已有同样的内联自启和 `zdev` 函数，先检查现有配置，避免重复加载。

```zsh
source "$HOME/.config/zellij/zellij.zsh"
```

仅在本地 Kitty 的交互式 Zsh 中自动启动。已有 Zellij / tmux、SSH、常见 IDE 终端、非交互命令会跳过自启。若希望手动启动，可从 `zsh/zellij.zsh` 中单独取用 `zdev` 函数。

可选：生成当前版本的 Zsh 补全。只保留补全定义，不加载生成器附带的快捷函数。升级 Zellij 后可重新生成。

```bash
zellij setup --generate-completion zsh | sed '/^function zr ()/,$d' > "$HOME/.config/zellij/_zellij"
```

### 3. 使用与验证

新开 Kitty 窗口，进入一个项目目录：

```zsh
type zdev
zdev
```

在已有会话里，`zdev` 新建以目录名命名的开发标签页；在会话外，它创建或连接同名会话。`zdev firmware` 可指定名字，不会改变工作目录。无需 Zsh 集成也能直接运行 `zellij --new-session-with-layout dev`。

| 按键 | 用途 |
| --- | --- |
| `Ctrl+a`，再按 `\|` 或 `-` | 向右或向下分屏 |
| `Ctrl+a`，再按 `h/j/k/l` | 移动焦点，完成后自动锁定 |
| `Alt+1…9` | 直达标签页 |
| `Ctrl+a`，再按 `s` / `d` | 打开会话管理器 / 分离并保活 |
| `Ctrl+a`，再按 `&` | 直接关闭整个标签页，先保存文件 |
| `Ctrl+a` 连按两次 | 向应用发送原始 `Ctrl+a` |
| `Ctrl+g` | 进入 Zellij 原生模式 |

### 回滚

在其他终端中操作，先把下方 `backup` 改成第 1 步输出的路径。示例恢复 Zellij 和 Zsh；如果也安装了 Kitty 配置，将 `kitty` 加在 `for item in zellij` 的 `zellij` 后面。当前文件会移入另一个目录留存。

```bash
(
  set -e
  backup="$HOME/.config/backup_kitty_zellij_XXXXXXXX"
  test -d "$backup"
  saved=$(mktemp -d "$HOME/.config/previous_kitty_zellij_XXXXXXXX")
  echo "回滚前的文件：$saved"
  for item in zellij; do
    if [ -e "$HOME/.config/$item" ]; then mv "$HOME/.config/$item" "$saved/"; fi
    if [ -e "$backup/$item" ]; then cp -a "$backup/$item" "$HOME/.config/"; fi
  done
  if [ -e "$HOME/.zshrc" ]; then mv "$HOME/.zshrc" "$saved/"; fi
  if [ -e "$backup/.zshrc" ]; then cp -a "$backup/.zshrc" "$HOME/"; fi
)
```

## 来源与范围

快捷键基于 Zellij 的 `unlock-first` 预设。配色来自 [catppuccin/kitty](https://github.com/catppuccin/kitty)，附 [MIT 许可](kitty/LICENSE.catppuccin)。仓库只收录与终端工作区有关的配置，不依赖旧 tmux 脚本。完整 `.zshrc`、个人环境变量、会话数据和生成的补全文件不随仓库分发。
