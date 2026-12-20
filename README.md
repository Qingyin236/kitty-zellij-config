# Kitty + Zellij 开发工作区

Ubuntu / Wayland 下的项目工作区。**一个项目一个 Zellij 会话**。`zp` 搜索项目，首次打开一个普通终端，再次进入恢复原工作区。保留 tmux 风格的 `Ctrl+a` 前缀，默认锁定。

**[中文使用说明](GUIDE.md)** · [第一次分屏](GUIDE.md#第一次使用分屏切换离开再回来) · [Kitty 快捷键](GUIDE.md#kitty-常用操作) · [Zellij 快捷键](GUIDE.md#zellij-日常快捷键) · [AI 布局](GUIDE.md#使用-ai-布局)

安装后在 Zellij 里按 `Ctrl+a`，松开再按 `?`，即可打开说明。输入 `/关键词` 后按 `Enter` 搜索，按 `q` 关闭。

## 按需选用

| 文件 | 用途 |
| --- | --- |
| [zellij/config.kdl](zellij/config.kdl) | `unlock-first` 预设、tmux 键位、OSC 52 复制、5 万行回滚和会话持久化 |
| [zellij/layouts/ai.kdl](zellij/layouts/ai.kdl) | 可选的 AI 布局：Neovim + Shell + OpenCode |
| [zellij/workspace.zsh](zellij/workspace.zsh) | 解析项目根目录、选择项目、复用会话和自动恢复 |
| [zellij/pane-action.zsh](zellij/pane-action.zsh) | 关闭确认、复用监控浮窗 |
| [zellij/session-key.zsh](zellij/session-key.zsh) | 按序号切换或新建会话，优先匹配 `N-名称` |
| [zsh/zellij.zsh](zsh/zellij.zsh) | `zai` / `zp`、补全和 Kitty Shell 集成 |
| [kitty/](kitty/) | 可选，Catppuccin Mocha 配色、背景图、光标和剪贴板设置 |

验证版本：Zellij **0.46.1**、Kitty **0.45.0**。使用 Zsh、Git、GNU coreutils 和 `jq`。项目选择器用 `fzf`，AI 布局用 `nvim` 和 `opencode`，编辑回滚用 `nvim`，Git 浮窗用 `lazygit`；监控、时钟和帮助分别调用 `top`、`watch` 和 `less`。Kitty 字体为 JetBrainsMono Nerd Font Mono。

## 安装

以下命令从仓库根目录执行，使用标准路径 `~/.config/zellij`。只想阅读或审计文件时无需安装。

### 1. 备份并链接仓库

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
  ln -sfn "$PWD"/zellij/layouts/*.kdl "$dest/layouts/"
  ln -sfn "$PWD"/zellij/*.zsh "$PWD/zsh/zellij.zsh" "$PWD/GUIDE.md" "$dest/"
  ln -sfn "$PWD/zellij/config.kdl" "$dest/config.kdl"
  zellij setup --check
)
```

链接后直接修改仓库即可，移动仓库后需重新链接。可选：启用 Kitty 配置，隐藏 Kitty 自身的标签栏，运行前台程序时关闭系统窗口需确认。

```bash
mkdir -p "$HOME/.config/kitty"
ln -sfn "$PWD"/kitty/{catppuccin-mocha.conf,background.jpg,kitty.conf} "$HOME/.config/kitty/"
```

### 2. 启用 Zsh 集成

在 `~/.zshrc` 的补全初始化（`compinit` 或 Zim 等框架）之后加入这一行。若已有其他 Zellij 自启命令，请先移除。

```zsh
source "$HOME/.config/zellij/zellij.zsh"
```

打开 Kitty 后停在普通 Zsh 提示符。需要分屏时输入 `zellij` 启动新会话，或直接用 `zp`、`zai` 进入项目工作区。按 `Ctrl+a → d` 分离后回到原来的 Zsh。

可选：生成当前版本的 Zsh 补全。只保留补全定义，不加载生成器附带的快捷函数。升级 Zellij 后可重新生成。

```bash
zellij setup --generate-completion zsh | sed '/^function zr ()/,$d' > "$HOME/.config/zellij/_zellij"
```

### 3. 使用与验证

新开 Kitty 窗口，选择一个项目：

```zsh
type zp
zp
```

`zp` 在 `~/projects` 中选择项目。可在加载脚本之前 `export ZELLIJ_PROJECTS_DIR="$HOME/src"`。首次创建时，`zp --ai` 为所选项目、`zai` 为当前项目使用 OpenCode 布局。

| 按键 | 用途 |
| --- | --- |
| `Ctrl+a`，再按 `\|` 或 `-` | 向右或向下分屏 |
| `Ctrl+a`，再按 `h/j/k/l` | 移动焦点，完成后自动锁定 |
| `Alt+1…9` | 直达标签页 |
| `Alt+h/j/k/l`、`Alt+z` | 移动焦点、切换全屏 |
| `Ctrl+a`，再按 `a` / `Tab` | 返回上一个会话 / 标签页 |
| `Ctrl+a`，再按 `s` / `d` | 打开会话管理器 / 分离并保活 |
| `Ctrl+a`，再按 `&` / `x` | 确认关闭整个标签页 / 窗格，默认取消 |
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
