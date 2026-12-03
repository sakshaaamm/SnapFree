<p align="center">
  <img src="SnapFree/Resources/Assets.xcassets/AppIcon.appiconset/icon_128x128@2x.png" width="112" alt="SnapFree icon">
</p>

<h1 align="center">SnapFree</h1>

<p align="center">
  <strong>Screenshots and screen recording, without the clutter.</strong><br>
  A fast, native macOS app built with SwiftUI and ScreenCaptureKit.
</p>

<p align="center">
  <a href="https://github.com/sakshaaamm/SnapFree/releases/latest">
    <img src="https://img.shields.io/github/v/release/sakshaaamm/SnapFree?style=for-the-badge&color=0A84FF" alt="Latest release">
  </a>
  <img src="https://img.shields.io/badge/macOS-14%2B-111111?style=for-the-badge&logo=apple" alt="macOS 14 or later">
  <img src="https://img.shields.io/badge/Apple%20Silicon-ready-34C759?style=for-the-badge" alt="Apple Silicon ready">
</p>

<p align="center">
  <a href="https://github.com/sakshaaamm/SnapFree/releases/latest"><strong>⬇️ Download SnapFree for macOS</strong></a>
</p>

<p align="center">
  <a href="#install-snapfree">Install</a> •
  <a href="#grant-permissions">Permissions</a> •
  <a href="#fix-repeated-permission-prompts">Fix repeated prompts</a> •
  <a href="#troubleshooting">Troubleshooting</a>
</p>

---

## Need help right now?

Find your problem and jump straight to the fix.

| What is happening? | Solution |
|---|---|
| **SnapFree keeps asking for Screen Recording permission** | [Fix repeated permission prompts](#fix-repeated-permission-prompts) |
| **“Apple cannot check it for malicious software”** or the app will not open | [Open SnapFree the first time](#open-snapfree-for-the-first-time) |
| **Screen Recording is enabled, but capture still does nothing** | [Restart and check permissions](#grant-permissions) |
| **Face Cam or microphone does not work** | [Camera and Microphone](#camera-and-microphone-optional) |
| **The app has no Dock icon** | That is normal. Click the **camera icon in the menu bar**. |

> [!IMPORTANT]
> After changing any macOS privacy permission, **quit SnapFree completely (⌘Q)** and reopen it. Closing a window is not enough.

## Install SnapFree

1. **[Download the latest release](https://github.com/sakshaaamm/SnapFree/releases/latest)** and unzip `SnapFree-x.x.zip`.
2. Move **SnapFree.app** into **`/Applications`** before opening it.

   > Do not run SnapFree from the ZIP, Downloads, or another folder. Running it from different locations can cause repeated permission prompts.

3. Open **SnapFree** from `/Applications`.

SnapFree lives in the **menu bar**, not the Dock. Look for the camera icon near the top-right of your screen.

## Open SnapFree for the first time

SnapFree is signed but **not notarized**, so macOS may show a security warning the first time you open it.

### Recommended: Control-click to open

1. In Finder, **Control-click** (right-click) **SnapFree.app**.
2. Choose **Open**.
3. Click **Open** in the confirmation dialog.

You only need to do this once for that copy of the app.

<details>
<summary><strong>macOS still will not open it? Use “Open Anyway”</strong></summary>

1. Try to open SnapFree once, then go to **System Settings → Privacy & Security**.
2. Scroll to **Security**.
3. Click **Open Anyway** beside the SnapFree warning.
4. Authenticate, then click **Open**.

</details>

## Grant permissions

### Screen Recording (required)

Screenshots and screen recording both require this permission.

On first launch, macOS should show a **one-time** Screen Recording request. Follow the prompt, enable SnapFree, then **quit and reopen the app**.

If you did not see the prompt, grant access manually:

1. Open **System Settings → Privacy & Security → Screen Recording**.
2. Turn on **SnapFree**.
3. If SnapFree is missing, click **+**, select **`/Applications/SnapFree.app`**, and add it.
4. Quit SnapFree from the menu bar (**Quit SnapFree** or **⌘Q**) and reopen it.

### Camera and Microphone (optional)

These are only needed when **Face Cam** or **Microphone** is enabled for recording. macOS asks when you first use each feature.

You can change access later in:

- **System Settings → Privacy & Security → Camera**
- **System Settings → Privacy & Security → Microphone**

## Fix repeated permission prompts

If SnapFree asks for Screen Recording access every time it opens, work through these steps in order.

### 1. Use one copy in the right location

Open **`/Applications/SnapFree.app`**, not a copy inside a ZIP, Downloads, or another folder. Remove old copies if you have more than one.

### 2. Restart after granting access

Enable **Screen Recording**, then fully quit SnapFree with **⌘Q** and reopen it.

### 3. Reset a stale permission entry

If the Screen Recording toggle is already on but SnapFree still asks, open **Terminal** and run:

```bash
tccutil reset ScreenCapture com.snapfree.app
```

Then:

1. Reopen **SnapFree**.
2. Enable **Screen Recording** when prompted.
3. Quit SnapFree with **⌘Q** and reopen it once more.

<details>
<summary><strong>Camera or Microphone permissions also stuck?</strong></summary>

Reset those entries separately:

```bash
tccutil reset Camera com.snapfree.app
tccutil reset Microphone com.snapfree.app
```

Reopen SnapFree and grant access again when you use Face Cam or Microphone.

</details>

> [!NOTE]
> Permissions are tied to the app's identity. Replacing SnapFree with a differently signed build can make macOS ask again. Keep using the same release build when possible.

## Troubleshooting

### Capture or recording does nothing

- Confirm **Screen Recording** is enabled for `/Applications/SnapFree.app`.
- Quit and reopen SnapFree after changing the permission.
- If Face Cam or Microphone is enabled, check those permissions too.

### The menu-bar icon is missing

SnapFree is a menu-bar-only app. Check the menu bar near the top-right of the screen, including any area hidden behind the notch on a MacBook.

### Intel Mac

The prebuilt release is for **Apple Silicon**. On an Intel Mac, build SnapFree from source with Xcode.

## Features

- **Screenshots** — capture a selected area, window, or full screen
- **Scrolling capture** — stitch long content into one tall, seamless screenshot
- **Screen recording** — optional system audio, microphone, and picture-in-picture Face Cam
- **Built-in editor** — shapes, text, drawing, blur, and pixelate tools
- **OCR** — extract text from captures
- **History & Quick Access** — find recent captures quickly
- **Menu-bar native** — no Dock icon or cluttered desktop windows

## Requirements

- macOS 14.0 or later
- Apple Silicon for the prebuilt release; Intel Macs can build from source

## Built with

SwiftUI · AppKit · ScreenCaptureKit · AVFoundation

## License

See [LICENSE](LICENSE).
