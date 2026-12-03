<p align="center">
  <img src="SnapFree/Resources/Assets.xcassets/AppIcon.appiconset/icon_128x128@2x.png" width="128" alt="SnapFree icon">
</p>

# SnapFree

A fast, native macOS screenshot and screen-recording app built with SwiftUI and ScreenCaptureKit.

## Download and install

**[⬇️ Download the latest version](https://github.com/sakshaaamm/SnapFree/releases/latest)**

The prebuilt download is for Apple Silicon Macs. On an Intel Mac, build the app from source with Xcode.

1. Download `SnapFree-x.x.zip` from the latest release.
2. Double-click the ZIP to unzip it.
3. Move **SnapFree.app** into `/Applications` **before opening it**. Do not run it from the ZIP, Downloads, or another folder.
4. Open SnapFree from `/Applications`.

SnapFree is a menu-bar app, so it has no Dock icon. Click the camera icon in the macOS menu bar to use it.

### First launch: "Apple cannot check it for malicious software"

SnapFree is signed but not notarized. macOS may block the first launch.

1. In Finder, **Control-click** (right-click) **SnapFree.app** and choose **Open**.
2. Click **Open** in the confirmation dialog.

If macOS still blocks it:

1. Try to open SnapFree once, then open **System Settings → Privacy & Security**.
2. Scroll to the Security section and click **Open Anyway** next to the SnapFree warning.
3. Authenticate, then click **Open**.

You only need to do this for the first launch of that copy of the app.

## Permissions

### Screen Recording (required for screenshots and recording)

On the first launch, macOS should show a one-time Screen Recording request. Follow the prompt, enable SnapFree, and then **quit and reopen SnapFree**. macOS does not give a running app the new access until it restarts.

If the prompt does not appear, or you need to grant access manually:

1. Open **System Settings → Privacy & Security → Screen Recording**.
2. Turn on **SnapFree**.
3. If SnapFree is not in the list, click **+**, select `/Applications/SnapFree.app`, and add it.
4. Quit SnapFree from its menu-bar menu (**Quit SnapFree**, or **⌘Q**) and reopen it.

### Camera and Microphone (optional)

These are only needed when **Face Cam** or **Microphone** is enabled for a recording. macOS asks when you first use them. You can change them later in:

- **System Settings → Privacy & Security → Camera**
- **System Settings → Privacy & Security → Microphone**

## Troubleshooting

### SnapFree keeps asking for Screen Recording permission

1. Confirm you are opening `/Applications/SnapFree.app`, not another copy in Downloads or a ZIP.
2. After changing the permission, fully quit SnapFree and reopen it. Closing a window is not enough.
3. If the toggle is already on but the app still asks, reset the stale permission entry in Terminal:

   ```bash
   tccutil reset ScreenCapture com.snapfree.app
   ```

4. Reopen SnapFree, enable Screen Recording when prompted, then quit and reopen it once more.

For stale Camera or Microphone permissions, use:

```bash
tccutil reset Camera com.snapfree.app
tccutil reset Microphone com.snapfree.app
```

Permissions are tied to the app's identity. Replacing SnapFree with a differently signed build can make macOS ask again, so keep using the same release build when possible.

### SnapFree opens but capture or recording does nothing

Check that Screen Recording is enabled and that SnapFree was restarted after enabling it. Also check Camera/Microphone if those recording options are turned on.

## Features

- **Screenshots** — capture a selected area, window, or full screen
- **Scrolling capture** — scroll through long content and stitch it into one tall, seamless screenshot with pixel-exact alignment
- **Screen recording** — record the display with optional system audio, microphone, and a picture-in-picture face cam
- **Built-in editor** — annotate captures with shapes, text, drawing, blur, and pixelate tools
- **OCR** — extract text from captures
- **History & Quick Access** — browse recent captures
- **Menu bar app** — lives in the status bar for quick access

## Requirements

- macOS 14.0 or later
- Apple Silicon for the prebuilt release; Intel Macs can build from source

## Tech

- SwiftUI + AppKit
- ScreenCaptureKit (`SCStream`, `SCScreenshotManager`)
- AVFoundation (`AVAssetWriter`, `AVCaptureSession`)

## License

See [LICENSE](LICENSE).
