# Pantum for Mac — a macOS app for Pantum printers

[Русский](README.md) | **English**

**Pantum for Mac** is an unofficial beta utility for the Pantum M6502W / M6500W on macOS. Print PDF files and images, view toner and printer status, access the printer's web settings, and find a scanner.

[Download for Mac](https://github.com/musaevRr/pantum-studio/releases/tag/v0.2.0-beta) · [Printer connection guide](#connecting-your-printer)

## Installation

1. Download `Pantum-for-Mac.dmg` from the [release page](https://github.com/musaevRr/pantum-studio/releases/tag/v0.2.0-beta).
2. Open the disk image and drag **Pantum for Mac** into **Applications**.
3. On first launch, enter your printer's IP address for network status and its web interface. You can cancel this prompt if you only want to use system printing over USB.
4. Use **English / Русский** in the sidebar to switch the app interface. The printer's embedded web page has a separate language selector.

The downloadable build is for **Apple Silicon** Macs. It is locally signed and has not been notarized by Apple, so macOS may not allow it to open normally. Intel Macs have not been tested.

## Features

- Printer status and toner level over IPP.
- PDF and image printing through the macOS print dialog, with single-file drag and drop.
- Image Capture scanner discovery and an embedded scanning view.
- Russian and English text recognition in PDFs and images using Apple Vision.
- The printer's built-in web settings inside the app.

## Current limitations

This is an early beta. On the tested device, the embedded scanner view sometimes discovers the scanner but loses its connection. Use the **Image Capture** button in the app as a fallback. Printing and scanning require a correctly configured printer and, if necessary, a compatible [Pantum driver](https://www.pantum.ru/service-and-support/driver/?search=m6502w). The app does not install a driver and is not affiliated with Pantum.

The status dashboard and web panel require the printer's IP address. If that address changes, use **Printer address…** in the sidebar. Scanner discovery currently targets the M6500 family. Other printer models, USB operation within this app, and Wi-Fi Direct have not been tested.

## Connecting your printer

These instructions apply to the Pantum M6502W / M6500W and macOS. Available modes, buttons, and menu names can vary by model and firmware. Install a compatible Pantum driver for scanning and select the appropriate connection method in the installer. A network printer can also be added by its IP address.

### Which connection should I choose?

| Method | Advantages | Drawbacks |
| --- | --- | --- |
| **USB** | A direct connection; no Wi-Fi or router required. | Requires a cable and possibly a USB-C adapter. The network dashboard and web panel need a separate IP connection. |
| **Wi-Fi Direct / printer hotspot** | Connects the Mac directly to the printer without a router. | You may need to switch away from your usual Wi-Fi; internet over Wi-Fi may then be unavailable. Availability and password depend on the printer. |
| **Wi-Fi through a router, set up with WPS** | Multiple devices can use the printer on the same local network; setup generally does not require entering the Wi-Fi password on the printer. | The router must support WPS; discovery and connectivity depend on network settings. The printer's IP address can change. |

**WPS is a way to connect the printer to a router's Wi-Fi network.** Wi-Fi Direct, also described as a Wi-Fi hotspot in Pantum documentation, connects a device to the printer without a router.

### USB: connect directly to your Mac

1. Turn on the printer and connect it to your Mac with a USB cable. Use a suitable USB-C adapter if needed.
2. Open **System Settings → Printers & Scanners**. If the printer is not listed, choose **Add Printer, Scanner, or Fax**, select the USB device, and add it.
3. If the printer or scanner does not appear, install the [Pantum driver](https://www.pantum.ru/service-and-support/driver/?search=m6502w) and follow its USB setup steps.
4. Select the Pantum in the macOS print dialog. To check scanning, open **Image Capture**, select the device, and click **Scan**.
5. In Pantum for Mac, open a PDF or image and choose the USB printer in the system print dialog. If asked for an IP address on first launch, you can choose **Cancel**.

**App limitation:** without a network address, the dashboard and printer web panel cannot be used over USB alone. The embedded scanner view requires separate testing; use Image Capture if it fails. USB printing from this app has not yet been verified.

### Wi-Fi Direct: connect to the printer hotspot

1. Turn on the printer and ensure its Wi-Fi hotspot is enabled. Its network name and password can be found on the printer's Wi-Fi configuration page. On some models in this series, briefly pressing the Wi-Fi button prints a mobile connection guide; controls and menu names vary.
2. On the Mac, open **System Settings → Wi-Fi**, select the printer's network, and connect using the password shown for your device.
3. Add the detected Pantum in **Printers & Scanners**. If it does not appear, use the Pantum driver installer or add it using the IP address shown in that network's configuration.
4. In Pantum for Mac, choose **Printer address…** and enter the printer's IP address on its direct network. Test printing and scanning separately.
5. Switch your Mac back to its usual Wi-Fi network when finished, if necessary.

Wi-Fi Direct has not yet been verified in Pantum for Mac. Internet access while connected to the printer hotspot depends on the Mac's other active network connections.

### Wi-Fi through a router: WPS setup

1. Turn on the printer and router. Confirm that the router supports WPS and that it is available.
2. Wake the printer if necessary. On devices in this series, hold the printer's **Wi-Fi** button for more than two seconds until the blue indicator flashes, then release it.
3. Within two minutes, press the router's **WPS** button. Wait until the printer's Wi-Fi indicator remains lit. If setup fails, repeat the procedure.
4. Connect your Mac to the same local network. Find the printer's IP address on its network configuration page or in the router's device list.
5. Add the Pantum in **System Settings → Printers & Scanners**. If automatic discovery fails, add it by IP or use the Pantum driver installer's additional installation methods and enter its IP address.
6. In Pantum for Mac, enter the IP address through **Printer address…** and test printing. Install the Pantum driver if needed, then check scanning in Image Capture.

If the printer is already connected, avoid holding the Wi-Fi button unnecessarily: the manual says a long press can disconnect its current network connection. If a Mac or iPhone cannot find it, check that devices are on the same local network, client isolation is not blocking them, and the IP address is current. Restarting the printer may also help. Different 2.4 GHz and 5 GHz bands can work together when the router puts them on the same local network and permits device discovery.

**Sources:** [Pantum M6200/M6500/M6550 user guide, sections 5.1–5.2](https://device.report/m/b7347bb653b53899fb1d6ac946038b84ba6441dee7066ac7bd3f877cc71c6973.pdf#page=68), [Pantum M6502W product page](https://www.pantum.ru/products/laser-devices/monohromnoe-mfu-m6502w/), and [Apple's printer setup guide](https://support.apple.com/guide/mac-help/add-and-manage-printers-mh14004/mac).

## Build from source

macOS and Xcode Command Line Tools are required. The build was tested on an Apple Silicon Mac.

```bash
bash build.sh
open "build/Pantum for Mac.app"
```

The script uses the system Swift compiler and applies a local ad-hoc signature. It does not use an Apple Developer signature or notarization. Pantum drivers and personal files are not included.
