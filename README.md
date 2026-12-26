# Kitty + Zellij 开发工作区

Ubuntu / Wayland 下的项目工作区。打开 Kitty 先进入普通 Zsh，**按需输入 `zellij`、`zp` 或 `zai`**。`zp` 搜索项目，首次打开一个普通终端，再次进入恢复原工作区。保留 tmux 风格的 `Ctrl+a` 前缀，默认锁定。

默认使用 Kanagawa Dragon、Maple Mono NF CN、Starship 双行 Powerline 提示符和 zjstatus 双栏。首次安装请先读[插件授权](#插件授权)；`term-theme dragon`、`term-theme night`、`term-theme mocha` 分别选择墨黑、Tokyo Night 和 Catppuccin Mocha。

**[中文使用说明](GUIDE.md)** · [第一次分屏](GUIDE.md#第一次使用分屏切换离开再回来) · [Kitty 快捷键](GUIDE.md#kitty-常用操作) · [Zellij 快捷键](GUIDE.md#zellij-日常快捷键) · [AI 布局](GUIDE.md#使用-ai-布局)

安装后在 Zellij 里按 `Ctrl+a`，松开再按 `?`，即可打开说明。输入 `/关键词` 后按 `Enter` 搜索，按 `q` 关闭。

## 按需选用

| 文件 | 用途 |
| --- | --- |
| [zellij/config.kdl](zellij/config.kdl) | `unlock-first` 预设、tmux 键位、OSC 52 复制、5 万行回滚、会话与视口持久化 |
| [zellij/layouts/ai.kdl](zellij/layouts/ai.kdl) | 可选的 AI 布局：Neovim + Shell + OpenCode（含可切换布局） |
| [zellij/workspace.zsh](zellij/workspace.zsh) | 解析项目根目录、按会话状态标记选择项目、复用与恢复会话 |
| [zellij/pane-action.zsh](zellij/pane-action.zsh) | 关闭确认、复用监控浮窗 |
| [zellij/session-key.zsh](zellij/session-key.zsh) | 按序号切换或新建会话，优先匹配 `N-名称` |
| [zsh/zellij.zsh](zsh/zellij.zsh) | `zai` / `zp` / `zclean`、补全和 Kitty Shell 集成 |
| [kitty/](kitty/) | 三套配色、等宽中文与图标、独立渐变壁纸、2 万行回滚、光标与剪贴板 |
| [zellij/layouts/](zellij/layouts/) · [主题](zellij/themes/workspace-dragon.kdl) | `compact` 和 `ai` 共用布局切换模板。两栏在 `config.kdl` 的 `plugins` 中定义 |
| [zsh/prompt.zsh](zsh/prompt.zsh) · [starship.toml](starship.toml) | Zsh 编辑键、补全和高亮；Linux、路径、Git、语言、耗时和退出码 |
| [nvim/terminal-theme.lua](nvim/terminal-theme.lua) · [term-theme](term-theme) | 可选的 lazy.nvim 插件配置和主题切换脚本 |
| [lazygit/config.yml](lazygit/config.yml) · [OpenCode 主题](opencode/kanagawa-dragon.json) | lazygit 选区、边框及 OpenCode V2 的 Dragon 配色 |

验证版本：Zellij **0.46.1**、[zjstatus 0.25.0](https://github.com/dj95/zjstatus/releases/tag/v0.25.0)（要求 Zellij ≥ 0.45）、Kitty **0.45.0**、[Starship 1.28.1](https://github.com/starship/starship/releases/tag/v1.28.1)、[Maple Mono NF CN 7.9](https://github.com/subframe7536/maple-font/releases/tag/v7.9)。使用 Zsh、Git、GNU coreutils 和 `jq`。项目选择器用 `fzf`，AI 布局用 `nvim` 和 `opencode`，编辑回滚用 `nvim`，Git 浮窗用 `lazygit`；监控、时钟和帮助分别调用 `top`、`watch` 和 `less`。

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
  for item in .config/zellij .config/kitty .config/zsh .config/starship.toml .zshrc .zimrc; do
    if [ -e "$HOME/$item" ]; then
      cp -a "$HOME/$item" "$backup/"
      mkdir -p "$backup/resolved"
      cp -aL "$HOME/$item" "$backup/resolved/"
    fi
  done
  dest="$HOME/.config/zellij"
  mkdir -p "$dest/layouts" "$dest/plugins" "$dest/themes"
  tmp=$(mktemp -d)
  curl -fL https://github.com/dj95/zjstatus/releases/download/v0.25.0/zjstatus.wasm -o "$tmp/zjstatus.wasm"
  echo "282ceab219e56e1908c9fac33907241fe6c3e1ef7d85faab3e5f438cef87b8fe  $tmp/zjstatus.wasm" | sha256sum -c -
  install -m644 "$tmp/zjstatus.wasm" "$dest/plugins/zjstatus.wasm"
  if ! [ "$PWD/zellij/themes" -ef "$dest/themes" ]; then
    ln -sfn "$PWD"/zellij/themes/*.kdl "$dest/themes/"
  fi
  ln -sfn "$PWD"/zellij/layouts/*.kdl "$dest/layouts/"
  ln -sfn "$PWD"/zellij/*.zsh "$PWD/zsh/zellij.zsh" "$PWD/GUIDE.md" "$dest/"
  ln -sfn "$PWD/zellij/config.kdl" "$dest/config.kdl"
  zellij setup --check
)
```

链接后直接修改仓库即可，移动仓库后需重新链接。本仓库的 `compact.kdl` 覆盖同名内置布局；若不能使用插件，将 `compact.kdl`、`compact.swap.kdl` 两个链接移出 `~/.config/zellij/layouts/`，普通会话将回到原生 `compact-bar`。AI 布局也使用插件，需将其 `default_tab_template` 改为 `children` 加一行 `pane size=1 borderless=true { plugin location="compact-bar"; }`，并移走 `ai.swap.kdl` 链接。

### 插件授权

在**外层 Zsh** 运行 `zellij -n authorize`，用大窗格查看完整请求。核对路径为 `~/.config/zellij/plugins/zjstatus.wasm`。官方插件要求读取及修改 Zellij 状态和运行命令；本配置没有命令组件，也不会代替用户授权。接受按 `y`，拒绝按 `n`。用 `Ctrl+g → Ctrl+q` 退出这个临时会话，再执行 `zellij` 或 `zp`。升级后如有提示需重新确认。若已看到上下栏只有 `/n)`，先 `Ctrl+a → d` 分离，再执行上述步骤；在新会话中检查双栏。

### 2. 字体、Kitty 和 Starship

从上方官方链接下载 `MapleMono-NF-CN.zip`（含连字）和对应架构的 Starship 压缩包。以下示例适用于 x86_64 Linux，在仓库根目录执行，假设下载目录为 `~/Downloads`。已有同名程序或目录时请先备份。

```bash
(
  set -e
  fonts="$HOME/.local/share/fonts/MapleMono-NF-CN"
  mkdir -p "$fonts" "$HOME/.local/bin" "$HOME/.config/kitty" "$HOME/.config/zsh"
  echo "af913b6322905348b3f50e4397fedc35b3a880db5effcce7969003051dcd3e94  $HOME/Downloads/MapleMono-NF-CN.zip" | sha256sum -c -
  echo "e37c84a07c3ed34da273934c2474380ddac1f1c67a6593051e8a938b04e3e168  $HOME/Downloads/starship-x86_64-unknown-linux-musl.tar.gz" | sha256sum -c -
  unzip -nq "$HOME/Downloads/MapleMono-NF-CN.zip" -d "$fonts"
  fc-cache -f "$fonts"
  fc-match 'Maple Mono NF CN'
  tar -xzf "$HOME/Downloads/starship-x86_64-unknown-linux-musl.tar.gz" -C "$HOME/.local/bin" --keep-old-files starship
  ln -sfn "$PWD"/kitty/{kanagawa-dragon.conf,catppuccin-mocha.conf,tokyo-night.conf,background.jpg,background-dragon.png,background-night.png,background-mocha.png,kitty.conf} "$HOME/.config/kitty/"
  ln -sfn "$PWD/starship.toml" "$HOME/.config/"
  ln -sfn "$PWD/zsh/prompt.zsh" "$HOME/.config/zsh/"
  ln -sfn "$PWD/term-theme" "$HOME/.local/bin/"
)
```

### 3. 启用 Zsh 集成

确保 `~/.local/bin` 在 `PATH` 中。在 `~/.zshrc` 的补全初始化（`compinit` 或 Zim 等框架）之后加入以下两行。停用旧提示符、重复的 `starship init`、旧的 Git / 耗时提示钩子和 Zellij 自启命令。使用 Zim 时可移除 `.zimrc` 中仅为旧提示符服务的 `git-info`、`duration-info` 并执行 `zimfw build`。

```zsh
source "$HOME/.config/zsh/prompt.zsh"
source "$HOME/.config/zellij/zellij.zsh"
```

打开 Kitty 后停在普通 Zsh 提示符。需要分屏时输入 `zellij` 启动新会话，或直接用 `zp`、`zai` 进入项目工作区。按 `Ctrl+a → d` 分离后回到原来的 Zsh。

可选：生成当前版本的 Zsh 补全。只保留补全定义，不加载生成器附带的快捷函数。升级 Zellij 后可重新生成。

```bash
zellij setup --generate-completion zsh | sed '/^function zr ()/,$d' > "$HOME/.config/zellij/_zellij"
```

### 4. 外观与验证

`term-theme dragon` 恢复默认，`term-theme night` 选择 Tokyo Night，`term-theme mocha` 选择 Catppuccin Mocha。脚本需要 Python 3.11+，会修改仓库的 `kitty/kitty.conf`、`zellij/config.kdl`、`starship.toml` 和 `lazygit/config.yml` 的主题设置。Zellij 时钟固定为 `Asia/Shanghai`，可在 `config.kdl` 修改。

切换主题只选择已有 PNG。需要调节明暗时，在仓库根目录运行 `python3 kitty/shade.py --theme dragon --light 1 --ink 1`（需 Pillow、NumPy）。脚本从原图 `kitty/background.jpg` 生成同尺寸 `background-dragon.png`。左侧 65% 为 `#181616`，到 80% 渐变结束，人物用灰阶表现。降低 `--light` 可压暗右侧，`--ink` 调整笔触浓度。`--theme night` 和 `--theme mocha` 分别生成原有两张彩色图。保持 `background_opacity 1.0`、`background_tint 0.0`；`cscaled` 等比裁切，窄窗可能裁掉右侧。应用自己绘制底色时会遮挡相应区域。

**可选工具联动**：fzf 从 Kitty 的 ANSI 色板取色。已有 lazy.nvim 并导入 `plugins` 时，备份 Neovim 配置和锁文件，把 `nvim/terminal-theme.lua` 链接到 `~/.config/nvim/lua/plugins/`，将已有主主题改为懒加载。插件从 `~/.config/starship.toml` 首行读取主题，Dragon 使用 [kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim) 的 `kanagawa-dragon`，编辑区透明，浮窗与补全菜单实底。保留的 Tsumugi 仍可手动加载。

如需联动 lazygit 和 OpenCode V2，先备份 `~/.config/lazygit/config.yml` 和 `~/.config/opencode/cli.json`。以下链接命令不会覆盖已有文件；已有 lazygit 配置可手动合并 `gui.theme`，此时选区色需要自行维护。

```bash
mkdir -p ~/.config/lazygit ~/.config/opencode/themes
ln -s "$PWD/lazygit/config.yml" ~/.config/lazygit/config.yml
ln -s "$PWD/opencode/kanagawa-dragon.json" ~/.config/opencode/themes/kanagawa-dragon.json
term-theme dragon
```

仅当 OpenCode 主题链接指向当前仓库时，脚本才将全局 `cli.json` 中的 `theme.name` 设为 `kanagawa-dragon`、`tokyonight` 或 `catppuccin`，并设置 `theme.mode` 为 `dark`。首次添加主题请重启 OpenCode。取消联动时先恢复原来的主题名和模式，再移除对应链接。

**背景或双栏没变化时**：

1. Kitty 0.45.0 用 `Ctrl+Shift+F6` 查看运行时配置（会复制到剪贴板），没有 `--debug-config` 参数。用 `Ctrl+Shift+F5` 重载图片和颜色；若当前进程早于字体安装，重新启动一个独立 `kitty` 进程。启动新 Zsh 才会加载新的 Shell 集成。
2. 在相应 Zellij 会话执行 `zellij action dump-layout | grep -E 'zjstatus.wasm|role "compact-bar"'`。输出也含新标签和切换布局的模板，同一插件可出现多次。旧会话保留原布局，分离、重连或 `zp` 复用都不会替换它。在外层 Zsh 用 `zellij` 新建会话，或 `zai -n` 试用独立 AI 工作区。不要为刷新外观删除会话。
3. 新会话中每个标签应有两个本地 `zjstatus.wasm` 实例。若百分比或授权提示停在一行栏中，先核对 `~/.config/zellij/plugins/zjstatus.wasm` 和[插件授权](#插件授权)。`zellij setup --check` 能检查配置，无法证明某个旧会话已换布局。

检查 `zellij setup --check`、`starship --version`、`fc-list ':family=Maple Mono NF CN'`、`zsh -n ~/.zshrc`。输入 `printf '中文 AB      => != <=\n'` 检查字宽与连字。

新开 Kitty 窗口，选择一个项目：

```zsh
type zp
zp
```

`zp` 在 `~/projects` 中选择项目，自动标注 `[running]` / `[exited]` 并将活跃项目排在前面。可在加载脚本之前 `export ZELLIJ_PROJECTS_DIR="$HOME/src"`。首次创建时，`zp --ai` 为所选项目、`zai` 为当前项目使用 OpenCode 布局；长期积累已退出会话时可用 `zclean -n` 预览并用 `zclean` 清理。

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

以下针对上述安装示例。在其他终端中操作，先把 `backup` 改成第 1 步输出的路径。按实际安装范围保留下面的项目。当前文件会移入另一个目录留存。备份中的 `resolved/` 是安装前的链接目标副本，若原链接指向后来改过的仓库，请一并恢复对应目标。

```bash
(
  set -e
  backup="$HOME/.config/backup_kitty_zellij_XXXXXXXX"
  test -d "$backup"
  saved=$(mktemp -d "$HOME/.config/previous_kitty_zellij_XXXXXXXX")
  echo "回滚前的文件：$saved"
  for item in zellij kitty zsh starship.toml; do
    if [ -e "$HOME/.config/$item" ]; then mv "$HOME/.config/$item" "$saved/"; fi
    if [ -e "$backup/$item" ]; then cp -a "$backup/$item" "$HOME/.config/"; fi
  done
  for item in .zshrc .zimrc; do
    if [ -e "$HOME/$item" ]; then mv "$HOME/$item" "$saved/"; fi
    if [ -e "$backup/$item" ]; then cp -a "$backup/$item" "$HOME/"; fi
  done
)
```

用过 Zim 时重新执行 `zimfw build`。若启用了 Neovim 联动，移走 `terminal-theme.lua` 链接并恢复原主题配置和锁文件。只移走本次新装的 `~/.local/bin/{starship,term-theme}`、`~/.local/share/fonts/MapleMono-NF-CN`，执行 `fc-cache -f`。如已授权，按需从 `~/.cache/zellij/permissions.kdl` 移除对应的 `zjstatus.wasm` 块，保留其他插件和会话缓存。最后新开 Kitty。

## 来源与范围

快捷键基于 Zellij 的 `unlock-first` 预设。配色来自 [catppuccin/kitty](https://github.com/catppuccin/kitty)，附 [MIT 许可](kitty/LICENSE.catppuccin)。仓库只收录与终端工作区有关的配置，不依赖旧 tmux 脚本。完整 `.zshrc`、个人环境变量、会话数据和生成的补全文件不随仓库分发。
