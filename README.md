# DAV Server

Also available in English. Click [HERE](/documents/en.md) to view the English version of the README

## 简介

<img src="assets/icon.png" width="100px">

![License](https://img.shields.io/badge/License-MIT-dark_green)

<a href="https://apps.microsoft.com/detail/9nh45rp8h8rl?referrer=appbadge&mode=direct">
	<img src="https://get.microsoft.com/images/en-us%20dark.svg" width="200"/>
</a>

这是一个在本地搭建WebDAV服务的软件，可以快速地创建一个WebDAV服务器，支持用户身份验证

**★ DAV Server** | [DAV Docker](https://github.com/Zhoucheng133/DAV-with-Docker)

如果你需要一个搭建在Docker的WebDAV服务，见[DAV Docker](https://github.com/Zhoucheng133/DAV-with-Docker)

核心组件的仓库[在这里](https://github.com/Zhoucheng133/DAV-Core)

## 截图

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="demo/dark.png">
  <img src="demo/cn.png" width="620" alt="DAV Server 主界面">
</picture>

## 使用

### 服务器端（分享文件的设备）

1. 选择要分享的文件夹并设置端口，默认端口为 `8080`。
2. 点击「访问权限」卡片。选择「匿名访问」可开启只读。选择「账号登录」后，可点击「添加用户」，为每个账号单独设置「只读」或「读写」。
3. 保存后点击「启动服务」。使用地址右侧的复制按钮复制完整的 WebDAV 地址，例如 `http://192.168.1.5:8080`。

**默认允许匿名读写**。只希望其他设备浏览和下载时，选择「匿名访问」并开启「只读」。运行期间需先停止服务才能修改配置。应用会记住用户名和权限，新输入的密码仅在本次运行期间保留。

[查看多用户设置示例](demo/users.png)

命令行同样支持匿名只读。在项目根目录执行以下命令，将路径替换为自己的分享目录。

```sh
cd core
go run . -p 8080 -d /path/to/share --readonly
```

可用 `-r` 代替 `--readonly`。账号配置和动态库接口见 [Core 文档](core/README.md)。

### 客户端（访问文件的设备）

你可以使用任何支持访问WebDAV的文件管理软件来访问，建议使用:
- Documents (iOS)
- [质感文件](https://github.com/zhanghai/MaterialFiles) (Android)

## 在你的设备上配置DAV Server

### 在macOS上

项目已包含 `macos/server.dylib`，使用 Flutter、Xcode 和 CocoaPods 即可构建。修改 Go 核心后，使用以下步骤重新生成动态库并打包应用。

```sh
git submodule update --init core
./scripts/build_core.sh
flutter pub get
flutter build macos --release
```

动态库同时包含 arm64 和 x86_64，当前应用发布配置为 arm64。

### 在Windows上
- 使用当前 `core` 源码编译 `server.dll`，确保包含 `StartServerWithOptions` 和 `FreeServerError` 接口。
- 安装Flutter到你的设备上
- 使用Visual Studio Code打开项目
- 在Debug或者Release中把dll复制到**输出位置**的根目录

## 赞助

如果有帮助到了你，欢迎[给我投喂](https://blog.z-server.top/sponsor/)谢谢 🙏
