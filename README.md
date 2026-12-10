<!--
  TEAMS PRESENCE — visual identity
  Brand palette: midnight navy, Microsoft-inspired violet/blue, and LED status accents.
-->
<div align="center">

<img src="docs/images/teams-presence-banner.jpg" alt="Teams Presence for ESP32 — physical Teams status beacon" width="100%"><img src="docs/images/logo.svg" alt="Teams Presence beacon logo" width="112">

# Teams Presence for ESP32

**Your Teams status. At a glance.**

A standalone, Wi-Fi connected presence indicator powered by ESP32, Microsoft Graph and WS2812B LEDs.

<p>
  <a href="https://github.com/gianmarco112/esp32-teams-presence/releases"><img src="https://img.shields.io/github/v/release/gianmarco112/esp32-teams-presence?style=for-the-badge&logo=github&label=Release&color=7567E8" alt="Latest release"></a>
  <a href="https://github.com/gianmarco112/esp32-teams-presence/actions/workflows/firmware.yml"><img src="https://img.shields.io/github/actions/workflow/status/gianmarco112/esp32-teams-presence/firmware.yml?style=for-the-badge&logo=githubactions&label=Firmware%20CI" alt="Firmware CI"></a>
  <a href="https://github.com/gianmarco112/esp32-teams-presence/blob/main/LICENSE"><img src="https://img.shields.io/github/license/gianmarco112/esp32-teams-presence?style=for-the-badge&color=2EA44F" alt="MIT License"></a>
</p>

<p>
  <a href="https://gianmarco112.github.io/esp32-teams-presence/"><strong>⚡ Web Installer</strong></a>
  &nbsp;·&nbsp;
  <a href="#features"><strong>Features</strong></a>
  &nbsp;·&nbsp;
  <a href="#hardware"><strong>Hardware</strong></a>
  &nbsp;·&nbsp;
  <a href="#first-time-setup"><strong>Get started</strong></a>
</p>

</div>

---


## Contents

- [Overview](#overview)
- [Features](#features)
- [Hardware](#hardware)
  - [Three individual LEDs (mini traffic light)](#alternative-wiring-three-individual-leds-mini-traffic-light)
- [LED status mapping](#led-status-mapping)
- [First-time setup](#first-time-setup)
- [Microsoft Entra ID configuration](#microsoft-entra-id-configuration)
- [Build and upload locally](#build-and-upload-locally)
- [Web firmware installer](#web-firmware-installer)
- [Wireless firmware updates (OTA)](#wireless-firmware-updates-ota)
- [Continuous integration and releases](#continuous-integration-and-releases)
- [Repository layout](#repository-layout)
- [Security and privacy](#security-and-privacy)
- [Troubleshooting](#troubleshooting)
- [License](#license)

## Overview

The ESP32 connects to Wi-Fi, authenticates directly with Microsoft Entra ID, and periodically queries Microsoft Graph for the presence of the signed-in user. The returned status is translated into a colour and optional animation on a configurable WS2812B or SK6812 RGB LED installation.

![Teams Presence system architecture](docs/images/architecture.svg)

<details>
<summary>How the data flows</summary>

1. The ESP32 connects to the configured Wi-Fi network.
2. The user completes Microsoft Device Code sign-in.
3. The firmware obtains and refreshes delegated OAuth tokens.
4. Microsoft Graph returns the signed-in user's presence.
5. The LED renderer maps the current status to the configured LED layout and effect; the output driver sends the resulting frame.

</details>

## Features

- **Standalone operation:** no Home Assistant instance, Raspberry Pi, or separate backend is required.
- **Wi-Fi provisioning:** WiFiManager provides a setup access point when the device needs network configuration.
- **Microsoft sign-in:** OAuth 2.0 Device Code Flow with a single-tenant Microsoft Entra application.
- **Presence retrieval:** reads the signed-in user's status through Microsoft Graph `GET /v1.0/me/presence`.
- **Automatic refresh:** stores the OAuth refresh token in ESP32 NVS and uses it to renew access tokens.
- **Addressable LEDs:** drives WS2812B or SK6812 RGB LEDs through GPIO18 using FastLED behind a separate renderer.
- **Selectable LED hardware:** choose WS2812B/SK6812 strip or three discrete traffic-light LEDs directly from the local web dashboard; the selection is stored in ESP32 NVS and restored after reboot.
- **Configurable LED layouts:** strip, ring, or 2D matrix with serpentine or linear matrix wiring.
- **Presence animations:** static, pulse, rainbow, wave, comet, rotation, and radar effects, rendered without blocking delays.
- **Local control panel:** view connection and presence information, connect or disconnect Microsoft, and configure the device.
- **Persistent settings:** LED count, brightness, polling interval, and manual LED state are saved in NVS.
- **Build automation:** GitHub Actions builds versioned firmware, publishes releases, and generates OTA update metadata.
- **Wireless updates:** check for new releases and install firmware from the local device dashboard over verified HTTPS, with SHA-256 validation.

The local control panel supports LED count (1–300), brightness, polling interval (10–3,600 seconds), geometry, animation, and matrix dimensions/mapping. LED layout and effect settings are saved in ESP32 NVS. The default polling interval is 60 seconds.

## Hardware

### Supported prototype

| Component | Configuration |
|---|---|
| Controller | ESP32 DevKit with ESP32-WROOM-32D module |
| Firmware target | PlatformIO `esp32dev` |
| LED type | WS2812B or SK6812 RGB addressable LEDs (3-channel) |
| LED data pin | GPIO18 |
| Discrete LED pins | GPIO25 green, GPIO26 yellow, GPIO27 red (Mini semaforo mode) |
| Default LED count | 8 |
| Flash layout | Custom 4 MB partition table |
| LED power | External regulated 5 V supply |

The custom partition table in `partitions.csv` requires an ESP32 board with **at least 4 MB of flash**. The ESP32-S3 is not the target for this firmware configuration.

### Wiring diagram

![ESP32 to WS2812B wiring diagram](docs/images/wiring.svg)

| ESP32 / power supply | WS2812B | Description |
|---|---|---|
| GPIO18 | DIN | LED data input |
| GND | GND | Common ground |
| External +5 V | +5 V | LED power |
| Power supply GND | GND | Common ground with the ESP32 |

**Important electrical notes**

- Do not power the LED strip from the ESP32 3.3 V pin.
- Use a regulated 5 V supply sized for the number of LEDs. For the 8-LED prototype, a 5 V / 1 A supply is a suitable starting point.
- The ESP32 data output is 3.3 V. A direct connection to a 5 V WS2812B strip may work, but is not guaranteed for every strip or revision. Use a 74AHCT125 or 74HCT14 level shifter if the LEDs flicker or show incorrect colours.
- A 330–470 Ω series resistor on the data line and a 1,000 µF capacitor across 5 V/GND near the strip are recommended.
- Connect GPIO18 to **DIN** on the first LED, following the data-direction arrow.
- Do not connect USB and an external 5 V source to the board simultaneously unless the board's power-path design is understood.

See [docs/wiring.md](docs/wiring.md) for the wiring reference.

### Alternative wiring: three individual LEDs (mini traffic light)

If you have three ordinary two-pin LEDs instead of an addressable strip, you can connect them directly to the ESP32 DevKit using one current-limiting resistor per LED.

**Components:** one green LED, one yellow LED, one red LED, three 330 Ω resistors (220–330 Ω for typical low-current LEDs), jumper wires and optionally a breadboard.

| ESP32 pin | Connection | Teams status |
|---|---|---|
| GPIO25 | Resistor → green LED anode (+) | Available |
| GPIO26 | Resistor → yellow LED anode (+) | Away / Be Right Back |
| GPIO27 | Resistor → red LED anode (+) | Busy / Do Not Disturb |
| GND | All three LED cathodes (−) | Common ground |

```text
ESP32 DevKit
GPIO25 ──[330 Ω]── A Green  K ──┐
GPIO26 ──[330 Ω]── A Yellow K ──┤
GPIO27 ──[330 Ω]── A Red    K ──┤
GND    ─────────────────────────┘

A = anode (+)   K = cathode (−)
```

1. Disconnect USB/power before wiring.
2. Identify each LED's anode (usually the longer leg) and cathode (usually the shorter leg, next to the flat edge of the housing).
3. Connect each GPIO to its own resistor and then to the corresponding LED anode. Connect all three cathodes to ESP32 GND.
4. Power the ESP32 via USB. No external 5 V LED supply is required for these low-current LEDs; GPIO18 is unused in this mode.
5. Open the ESP32 local dashboard, select **Illuminazione e dispositivo → Hardware LED → Mini semaforo · 3 LED singoli**, and save. This setting persists after reboot; no recompilation is needed with firmware supporting this option.

**Important:** ESP32 GPIO outputs operate at 3.3 V. Never connect an LED without its own series resistor, apply 5 V to a GPIO, or use high-power LEDs directly. Use ordinary low-current LEDs suitable for 3.3 V operation. The three-LED mode uses fixed colours rather than addressable-strip animations; all LEDs are off when offline. Diagnostic indications are simplified.

See also the [mini traffic light wiring reference](hardware/mini-semaforo/wiring.md).

## LED status mapping

| State / condition | LED indication |
|---|---|
| Boot sequence | ⚪ Two white flashes |
| Trying saved Wi-Fi credentials | 🟡 Slow yellow blink |
| Wi-Fi setup access point active | 🩵 Two cyan flashes, repeating |
| Wi-Fi connected | 🟢 Two green flashes |
| Wi-Fi unavailable / setup timeout | 🔴 Three red flashes, repeating |
| Wi-Fi ready, waiting for Microsoft configuration or login | 🔵 Slow blue pulse |
| Microsoft Device Code sign-in pending | 🟣 Purple pulse |
| Graph/API error | 🩷 Three magenta flashes, repeating |
| Available | 🟢 Green (selected animation) |
| Busy | 🔴 Red (selected animation) |
| Do Not Disturb | 🟣 Purple (selected animation) |
| Away | 🟡 Yellow (selected animation) |
| Be Right Back | 🟠 Orange (selected animation) |
| Offline | ⚫ Off |

The diagnostic patterns are shown during boot and Wi-Fi provisioning, even when a manual LED state was saved. After Wi-Fi connects, a saved manual state resumes taking priority over automatic presence changes. Select **Automatic** in the local control panel to return to Teams-based indication.

## First-time setup

![Setup and sign-in sequence](docs/images/setup-flow.svg)

1. Flash the firmware using the [web installer](#web-firmware-installer) or PlatformIO.
2. Power on the ESP32.
3. If Wi-Fi cannot be connected, the device starts the **`TeamsPresence-Setup`** access point (open network, no password). The portal remains available for up to 10 minutes.
4. Connect a phone or computer to that Wi-Fi network. If the captive portal does not open automatically, browse to **`http://192.168.4.1/`**.
5. Find the device's IP address in the PlatformIO serial monitor (115200 baud). Wi-FiManager debug output is enabled.
6. Open `http://<device-ip>/` from a device on the same local network.
7. In the local page, enter your organisation's **Directory (tenant) ID** and **Application (client) ID**, then select **Save Microsoft configuration**.
8. Select **Connect Microsoft**, open the Microsoft device sign-in page, and enter the displayed code.
9. After sign-in completes, the ESP32 begins polling Microsoft Graph and updates the LEDs.

In **Illuminazione e dispositivo → Hardware LED**, select **Striscia WS2812B / SK6812** or **Mini semaforo · 3 LED singoli**, then save. The choice is stored in NVS and survives reboots. For the mini semaforo, connect the three LEDs to GPIO25/26/27 as described in [hardware/mini-semaforo/wiring.md](hardware/mini-semaforo/wiring.md). LED count, geometry, and animations apply only to addressable LEDs.

The local page also provides controls for LED count, brightness, polling interval, manual LED state, Microsoft sign-out, and Wi-Fi reconfiguration.

**Reset saved Wi-Fi credentials:** hold the ESP32 DevKit **BOOT** button (GPIO0) while powering on or pressing RESET. The firmware clears the saved Wi-Fi settings and starts the setup access point again. The button only needs to be held during startup.

## Microsoft Entra ID configuration

The firmware uses one **single-tenant public-client App Registration** for the organisation. End users sign in to that application; they do not need to create their own App Registration.

Create or configure the application in the Microsoft Entra admin center:

1. Open **App registrations** and create a new registration.
2. Choose **Accounts in this organizational directory only** (single tenant).
3. Under **Authentication → Advanced settings → Allow public client flows**, set **Enable the following mobile and desktop flows** to **Yes**, then save the change. This enables the **No keyboard (Device Code Flow)** authentication method required by the ESP32.
4. Under **API permissions**, add **Microsoft Graph → Delegated permissions → `Presence.Read`**.
5. Grant admin consent if required by the organisation's consent policy.

The application uses Device Code Flow and does **not** use a client secret. The firmware requests the `Presence.Read` and `offline_access` scopes.

### Configure the device

The firmware image is generic: it does not contain an organisation's Tenant ID or Client ID. After connecting the ESP32 to Wi-Fi, open its local web page and fill in:

| Field | Value |
|---|---|
| **Directory (tenant) ID** | Directory (tenant) ID from your App Registration |
| **Application (client) ID** | Application (client) ID from your App Registration |

Select **Save Microsoft configuration**, then select **Connect Microsoft** to complete Device Code Flow. The two identifiers are stored in ESP32 NVS and remain available after a reboot. They are public application identifiers, not client secrets; never configure or upload a client secret to the device.

Changing either identifier invalidates the stored refresh token and requires the Microsoft account to sign in again. No GitHub Actions variables are required to build or publish the generic firmware.

### Presence scope

The firmware calls `/me/presence`. It therefore reads the presence of **the Microsoft account that signed in on that particular ESP32**. It does not let one user choose or monitor another user's presence.

## Build and upload locally

### Requirements

- Visual Studio Code with the PlatformIO IDE extension, or PlatformIO Core.
- Git.
- USB data cable and the appropriate USB-to-serial driver for the ESP32 DevKit.

### Clone and configure

```bash
git clone https://github.com/gianmarco112/esp32-teams-presence.git
cd esp32-teams-presence
```

Copy the example configuration:

**Windows PowerShell**
```powershell
Copy-Item include/config.h.example include/config.h
```

**Linux / macOS**
```bash
cp include/config.h.example include/config.h
```

Edit `include/config.h` only when you need to change hardware or firmware defaults. Tenant ID and Client ID are entered later from the ESP32 web page:

```cpp
#define LED_PIN 18
#define LED_COUNT 8
#define LED_BRIGHTNESS 80
#define PRESENCE_POLL_MS 60000UL
#define WEB_PORT 80
```

Build and upload:

```bash
pio run -e esp32dev
pio run -e esp32dev -t upload
pio device monitor -b 115200
```

The local configuration file `include/config.h` is excluded from Git. Keep it local and do not commit it.

## Web firmware installer

The browser-based installer is published through GitHub Pages:

**[Open Teams Presence Firmware Installer](https://gianmarco112.github.io/esp32-teams-presence/)**

It provides:

- installation of the latest stable GitHub Release;
- selection of earlier stable versions for reinstall or downgrade;
- USB serial connection and flash progress reporting.

### Browser and connection requirements

- Use an up-to-date **Google Chrome** or **Microsoft Edge** on desktop.
- The installer must be opened over HTTPS.
- Connect the ESP32 with a USB data cable and select its serial port when prompted.
- Web Serial is not supported by Safari or iOS browsers.

The installer only enables a release when the expected manifest and firmware assets are available. A successful browser flash does not replace testing the firmware on the actual board.

## Wireless firmware updates (OTA)

Once a firmware release has been published and GitHub Pages has deployed its update manifest, the ESP32 can update itself from its local control panel:

1. Open the device dashboard from a browser on the same trusted network.
2. In **Aggiornamento firmware**, select **Controlla aggiornamenti**.
3. Review the available version and select **Aggiorna firmware**.
4. Keep the ESP32 powered while the firmware is downloaded, verified, and installed. The device restarts automatically.

The ESP32 retrieves `latest.json` from this project's GitHub Pages site over HTTPS. The manifest identifies the release, the firmware download URL, its expected size, and its SHA-256 digest. The firmware URL is restricted to this project's HTTPS Pages firmware directory; the device checks the downloaded size and SHA-256 digest before accepting the image.

The update writes to the inactive OTA application slot. It does not erase the NVS partition, so Wi-Fi credentials, Microsoft Tenant ID / Client ID, refresh token, LED settings, and polling interval are retained. A normal OTA update does not rewrite the bootloader or partition table. USB recovery using the web installer remains available if needed.

The manifest follows the newest published GitHub Release that contains the expected firmware assets, including pre-releases. Pre-release builds are labelled as test versions in the dashboard. A stable release automatically becomes the offered version when it is the newest published release.

**Security note:** the local dashboard currently has no application-level password. Anyone who can reach it on the same network can request a firmware update or change device settings. Keep the ESP32 on a trusted LAN and do not expose its HTTP interface to the Internet.

## Continuous integration and releases

The repository uses two GitHub Actions workflows:

| Workflow | Purpose |
|---|---|
| `firmware.yml` | Builds the generic ESP32 firmware on pushes to `main`, pull requests, and manual runs. On version tags, it packages the firmware, publishes a GitHub Release, and deploys the installer with the release assets. |
| `pages.yml` | Publishes installer changes to GitHub Pages and supports manual deployment. |

### Publish a test build

To publish a pre-release for testing, create and push a tag containing a hyphen:

```bash
git tag v0.1.0-rc.1
git push origin v0.1.0-rc.1
```

Tags containing a hyphen are published as GitHub pre-releases. They appear in the installer's **Advanced → Test versions** section and are not offered as the default stable installation.

### Publish a stable build

After the test firmware has been validated on the target hardware, create a stable tag:

```bash
git tag v1.0.0
git push origin v1.0.0
```

The firmware workflow then:

1. builds the generic `esp32dev` target with PlatformIO;
2. packages `bootloader.bin`, `partitions.bin`, `boot_app0.bin`, and `firmware.bin`;
3. generates `manifest.json` and `SHA256SUMS`;
4. publishes a GitHub Release (pre-release for tags containing a hyphen);
5. stages release assets under the installer site and deploys GitHub Pages.

The generic firmware contains no organisation-specific Tenant ID or Client ID. Each ESP32 receives those values through its local configuration page.

A successful CI build confirms compilation and packaging, not physical operation. Keep test builds marked as pre-releases until the firmware has been flashed and validated on the actual ESP32 hardware.

## Repository layout

```text
.
├── .github/
│   └── workflows/
│       ├── firmware.yml       # Firmware build and release pipeline
│       └── pages.yml          # Installer and release-asset deployment
├── docs/
│   ├── images/
│   │   ├── architecture.svg  # System architecture diagram
│   │   ├── setup-flow.svg     # Provisioning and sign-in flow
│   │   └── wiring.svg         # ESP32 and WS2812B wiring diagram
│   └── wiring.md              # ESP32 and WS2812B wiring reference
├── include/
│   └── config.h.example       # Local firmware configuration template
├── installer/
│   ├── index.html             # Web installer interface
│   ├── installer.js           # Web Serial flashing logic
│   ├── style.css
│   └── README.md
├── scripts/
│   └── package_firmware.py    # Packages binaries and manifest
├── src/
│   ├── led/
│   │   ├── LedRenderer.h      # LED geometry and effect interface
│   │   └── LedRenderer.cpp    # Non-blocking animation renderer
│   └── main.cpp               # ESP32 firmware
├── partitions.csv             # Custom 4 MB partition table
└── platformio.ini              # PlatformIO environment and dependencies
```

## Security and privacy

- **No backend service:** authentication and Microsoft Graph requests run directly from the ESP32.
- **Delegated access:** the device requests the signed-in user's presence through Microsoft Graph `/me/presence`.
- **TLS verification:** HTTPS requests use the ESP32 certificate bundle. Certificate verification must remain enabled.
- **Configuration storage:** Tenant ID and Client ID are stored in ESP32 NVS. They are public application identifiers, not credentials or client secrets.
- **Token storage:** the refresh token is stored in ESP32 NVS. Standard NVS storage is not automatically encrypted.
- **Local web interface:** the device control page uses HTTP on the local network and currently has no application-level password. Keep the device on a trusted network and do not expose its web interface directly to the Internet.
- **Physical access:** anyone with physical access or suitable access to the device's flash may be able to recover locally stored data unless additional ESP32 security features are configured.

Secure Boot, Flash Encryption, automatic rollback validation, and production hardening are not currently implemented as part of this project. OTA image integrity is checked with SHA-256, but the local HTTP dashboard does not currently authenticate its users. Review the threat model and apply appropriate device-level protections before deploying devices in sensitive environments.

## Troubleshooting

| Symptom | Checks |
|---|---|
| The setup Wi-Fi is not visible | Check whether the yellow Wi-Fi-connecting pattern changes to repeating cyan portal flashes. Open `http://192.168.4.1/` after connecting to `TeamsPresence-Setup`. If old Wi-Fi credentials are stuck, hold BOOT (GPIO0) during startup to erase them. Check the serial monitor at 115200 baud for the exact WiFiManager result. |
| Three repeating red flashes | Wi-Fi could not be connected or the setup portal timed out. Restart the ESP32; hold BOOT during startup to force fresh Wi-Fi setup. |
| Slow blue pulse | Wi-Fi is connected. Open the IP address printed on Serial and configure Tenant ID and Client ID, then sign in to Microsoft. |
| Two repeating cyan flashes | The `TeamsPresence-Setup` access point is active. Connect to it and open `http://192.168.4.1/`. |
| The local page does not open | Confirm that the computer is on the same network and use the IP address printed to Serial. |
| Microsoft sign-in fails | Check the Tenant ID and Client ID saved on the ESP32, public-client flow setting, delegated `Presence.Read` permission, and tenant consent policy. |
| LEDs flicker or show random colours | Check the 5 V supply and common ground. Try a data-line resistor and a 5 V-compatible level shifter. |
| The web installer cannot see the ESP32 | Use Chrome or Edge on desktop, a USB data cable, the correct USB serial driver, and a direct USB connection. |
| OTA update is not offered | Check that GitHub Pages has deployed `latest.json`, that the newest published release contains `firmware.bin`, and that the device can reach the Pages site over HTTPS. |

## License

This project is licensed under the **MIT License**. You may use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the software, subject to the conditions in the [LICENSE](LICENSE) file.

The firmware depends on third-party libraries. Their respective licenses and notices continue to apply; see the upstream projects for details.

## Disclaimer

This is an independent community project and is **not affiliated with, endorsed by, or sponsored by Microsoft**. Microsoft Teams, Microsoft Graph, and Microsoft Entra are trademarks of the Microsoft group of companies.
