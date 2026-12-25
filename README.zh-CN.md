# Meatshell-Autopac

[English](README.md) | 简体中文

[Meatshell](https://github.com/yituorou/meatshell) 官方预编译二进制的 Arch Linux 打包仓库（`meatshell-autopac`）。请通过 GitHub Release 上的 pacman 软件源安装。该包提供 `meatshell`，并与 `meatshell`、`meatshell-bin` 互斥。

## 从 pacman 软件源安装

软件源地址：

`https://github.com/Koourl/Meatshell-Autopac/releases/download/repo`

在 `/etc/pacman.conf` 加入：

```ini
[meatshell-autopac]
SigLevel = Never
Server = https://github.com/Koourl/Meatshell-Autopac/releases/download/repo
```

安装：

```bash
sudo pacman -Syu
sudo pacman -S meatshell-autopac
```

软件包没有签名。仓库段里的 `SigLevel = Never` 覆盖全局的 `Required`，pacman 才会安装。

pacman 请求的附件名与 Release `repo` 上的文件名相同，例如：

- `meatshell-autopac.db`
- `meatshell-autopac.files`
- `meatshell-autopac-<pkgver>-<pkgrel>-x86_64.pkg.tar.zst`

只构建 `x86_64`。每次发布新版本都会在同一个 Release 上覆盖这些附件。

## 上游发布源

- 上游仓库：`https://github.com/yituorou/meatshell`
- 最新发布：`https://github.com/yituorou/meatshell/releases/latest`
- 更新清单：`https://github.com/yituorou/meatshell/releases/latest/download/latest.json`
- 二进制压缩包：`https://github.com/yituorou/meatshell/releases/download/v<version>/meatshell-v<version>-linux-x86_64.tar.gz`

## 自动化工作流

- **自动更新（`.github/workflows/update-package.yml`）**
  - 每 6 小时定时运行（`0 */6 * * *`），也支持在 GitHub Actions 页面通过 `workflow_dispatch` 手动触发（可选勾选 `force_recheck` 强制重新下载校验，或 `force_publish` 强制重新构建并覆盖 pacman 仓库）。
  - 发现新版本或 sha256 变化时，会自动下载验证 `x86_64` 压缩包，同步更新 `PKGBUILD` 和 `.SRCINFO`，并回写 GitHub 仓库。
  - 使用当前 `PKGBUILD` 构建 `x86_64` 软件包，生成 pacman 数据库（`.db` 与 `.files`），并上传到 Release 标签 `repo`。该标签上的附件会被原地覆盖；旧版本的 `.pkg.tar.zst` 会在新数据库确认可用后删除。若当前版本的附件已经存在，则跳过构建。
- **手动提升 `pkgrel`（`.github/workflows/bump-patch.yml`）**
  - 通过 `workflow_dispatch` 手动将 `pkgrel` 加 1，重新发布 pacman 软件源，并回写 GitHub。
- **失败自动重试（`.github/workflows/retry-package.yml`）**
  - 当上述工作流因网络波动等原因失败时，最多自动重试至第 3 次尝试。
