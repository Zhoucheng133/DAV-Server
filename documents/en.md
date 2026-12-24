# DAV Server

## Introduction

<img src="../assets/icon.png" width="100px">

![License](https://img.shields.io/badge/License-MIT-dark_green)

<a href="https://apps.microsoft.com/detail/9nh45rp8h8rl?referrer=appbadge&mode=direct">
	<img src="https://get.microsoft.com/images/en-us%20dark.svg" width="200"/>
</a>

This is a piece of software that allows you to set up a WebDAV service locally. It enables you to quickly create a WebDAV server and supports user authentication.

**★ DAV Server** | [DAV Docker](https://github.com/Zhoucheng133/DAV-with-Docker)

If you need a service with Docker, visit [DAV Docker](https://github.com/Zhoucheng133/DAV-with-Docker) repo.

The repository for the core component is [here](https://github.com/Zhoucheng133/DAV-Core).

## Screenshots

<img src="../demo/en.png" width="620" alt="DAV Server main window">

## Usage

### Server side (device sharing files)

1. Choose a folder and a port. The default port is `8080`.
2. Click the **Permissions** card. Choose **Anonymous** to share without a login, or **Sign-in required** to manage accounts. Click **Add user** to create additional accounts and choose **Read-only** or **Read & write** for each one.
3. Save and click **Start server**. Use the copy button beside the address to copy the full WebDAV URL, such as `http://192.168.1.5:8080`.

Anonymous access allows writes by default. Enable **Read-only** to allow browsing and downloads without permitting changes. Stop the server before changing permissions. The app remembers usernames and permissions. Newly entered passwords are kept for the current session only.

To serve a folder read-only without sign-in from the command line, run the following from the project root.

```sh
cd core
go run . -p 8080 -d /path/to/share --readonly
```

The short form is `-r`. See the [core documentation](../core/README.md) for account options and the library API.

### Client side (device accessing files)

You can use any file management software that supports WebDAV access. Recommended options include:
- Documents (iOS)
- [Material Files](https://github.com/zhanghai/MaterialFiles) (Android)

## Configure DAV Server on Your Device

### On macOS

The repository includes `macos/server.dylib`. Install Flutter, Xcode and CocoaPods to build the app. After changing the Go core, rebuild the library and app with these commands.

```sh
git submodule update --init core
./scripts/build_core.sh
flutter pub get
flutter build macos --release
```

The library includes arm64 and x86_64. The app release configuration targets arm64.

### On Windows
- Build `server.dll` from the current `core` source so it exports `StartServerWithOptions` and `FreeServerError`.
- Install Flutter on your device
- Open the project using Visual Studio Code
- In Debug or Release mode, copy the DLL to the root directory of the **output location**

## Sponsor

If this project was helpful, consider [buying me a coffee](https://blog.z-server.top/sponsor/). Cheers! ☕
