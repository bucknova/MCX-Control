# MC-X Control

A Mac app for the **SkyRC MC3000** and **MC5000** battery chargers. Use it to watch, control and test your batteries over USB or Bluetooth.

SkyRC doesn't make Mac software for these chargers, so this project does. The app is written in SwiftUI. You only need Apple's free Command Line Tools to build it.

> **Not made or approved by SkyRC.** MC3000, MC5000 and SkyRC are trademarks of their owners. This is an independent project, based on community notes and tests on real chargers.

**Contents:** [Screenshots](#screenshots) · [Safety](#safety) · [What it does](#what-it-does) · [Supported chargers](#supported-chargers) · [Install](#install) · [First use](#first-use) · [USB and Bluetooth](#usb-and-bluetooth) · [What has been tested](#what-has-been-tested) · [Your data](#your-data) · [Problems](#problems) · [For developers](#for-developers)

## Screenshots

![Live screen replaying a recorded NiMH refresh, with the voltage chart for slot 1](docs/screenshots/live.png)

| Tests | Programs |
|---|---|
| ![Tests screen with a two-cycle NiMH test and its phases](docs/screenshots/tests.png) | ![Programs screen with a NiMH cycle program](docs/screenshots/programs.png) |

| Cells | Pack match |
|---|---|
| ![Cells screen with capacity and resistance trends for one cell](docs/screenshots/cells.png) | ![Pack match screen with the closest sets of four cells](docs/screenshots/match.png) |

These pictures show recorded test data, played back in [replay mode](#replay-mode).

## Safety

**⚠️ This app controls real charging and discharging. Batteries can overheat, leak gas or catch fire.**

The charger does very little to check the settings it receives. In our MC3000 tests:

- **Bluetooth:** the charger saved unsafe values exactly as sent. Examples are a 5,000 mA charge current, and a 4.2 V stop voltage for a NiMH cell.
- **USB:** after one bad value, the charger replaced the whole program with **Li-ion settings (4.2 V)**. It still reported success.

The app checks your settings before it sends them. Those checks are the main protection, and they can have bugs. So:

- Stay near the charger while it runs. Don't leave cells unattended.
- Check the battery type and settings yourself before every start.
- Take extra care with Break-in. It is a long, slow charge, and it may not stop when the cell is full.
- Use this app at your own risk. It comes with no warranty (see [LICENSE](LICENSE)).

## What it does

- **Live:** shows voltage, current, capacity, energy, temperature, resistance and time for all four slots. Charts show the whole run, or a moving window from 1 minute to 4 hours.
- **Programs:** set up a charge, discharge, refresh, break-in, storage or cycle program. You can save programs as presets. The app blocks values outside its limits and warns you about risky ones.
- **Tests:** saves every run it sees, with a report for each charge, discharge and rest. It marks any time when readings were missed. You can export a run as a CSV file.
- **Cells:** give each battery a label, then follow its capacity and resistance over time. Health is *Good* at 90% of rated capacity or more, *Watch* at 80–90%, and *Weak* below 80%.
- **Pack match:** finds the cells with the closest capacity, for packs of 2, 3, 4, 6 or 8.
- **Stop buttons:** stop one slot or all slots. The app records what stopped each run.
- **Safety stop:** while the app is open and connected, it stops a slot if the voltage or current goes too high. On the MC3000 it also checks temperature.
- **Mac notifications:** tells you when a run ends, a fault happens or the connection is lost.

The app keeps your Mac awake while it records a run.

## Supported chargers

| | MC3000 | MC5000 |
|---|---|---|
| Connection | USB and Bluetooth | Bluetooth only |
| Status | Works, tested mostly with NiMH | New, partly tested |
| Battery types you can program | NiMH, NiCd, Eneloop, Li-ion, Li-ion 4.35 V (LiHV), LiFePO4 | NiMH, Eneloop, Li-ion, Li-ion 4.35 V (LiHV), LiFePO4 |
| Charge current allowed by the app | 50–3,000 mA | 50–3,000 mA |
| Discharge current allowed by the app | 50–2,000 mA | 50–2,000 mA |
| Cycles in one program | 1–99 | 1–3 |
| Cell temperature | Yes | No, the charger has no sensor for it |
| Program check before start | Yes, over USB | No, the charger can't send a program back |

The app can show readings from NiZn, RAM, LTO and Na-ion cells, but it can't program them.

**Set your MC3000 to °C.** The app won't send programs to a charger set to °F, because that hasn't been tested.

**Other SkyRC chargers don't work with this app.** [docs/other-chargers.md](docs/other-chargers.md) has research notes about some of them. Most of those notes are untested.

## Install

You need:

- a Mac with macOS 26 or later
- Apple's Command Line Tools

There is no ready-made download yet, so you build the app yourself.

1. Install the Command Line Tools, if you don't have them:

   ```bash
   xcode-select --install
   ```

2. Download the project:

   ```bash
   git clone https://github.com/bucknova/MCX-Control.git
   ```

3. Build the app:

   ```bash
   cd MCX-Control && ./build-app.sh
   ```

4. Open it:

   ```bash
   open "MC-X Control.app"
   ```

**To update,** quit the app first, because building replaces it. Don't do this during a test. Then run `git pull` and build again.

### Build for Apple silicon and Intel

The normal build is for your own type of Mac. To make one app that runs on both types:

```bash
./build-app.sh --universal
```

This also saves a zip file in the `dist` folder, ready to share. Intel Macs need macOS 26 too. The Intel version has only been tested on an Apple silicon Mac, using Rosetta.

Apple hasn't checked (notarized) this app. If you copy it to another Mac, macOS will show a warning. To open it, go to System Settings › Privacy & Security and allow it.

## First use

1. **Connect the charger.** Plug an MC3000 in with USB, or use Bluetooth. An MC5000 needs Bluetooth.
2. **For Bluetooth, allow access and choose your charger.** macOS asks for permission the first time. The app then lists the chargers nearby. It never picks one by itself.
3. **Add your cells (optional).** Open Cells and give each battery a label, type and rated capacity. Then choose the cell for each slot on the Live screen.
4. **Set up a program.** Open Programs. Choose the battery type, mode and rated capacity, then check the currents and limits. The **0.2C**, **0.5C** and **1.0C** buttons set the current from the rated capacity. For example, 0.5C on a 2,000 mAh cell is 1,000 mA.
5. **Choose the slots and check.** Press **Write and check** (**Check program** on the MC5000).
6. **Read the result, then press Start.**

To stop, use **Stop slot** or **Stop all slots**. If the app says a stop wasn't confirmed, use the buttons on the charger.

If you close the app, the charger keeps running its program. The app can't record or do a safety stop until you open it again.

## USB and Bluetooth

The MC3000's USB port stops answering while Bluetooth is connected, so the app uses one at a time.

| MC3000 | USB | Bluetooth |
|---|---|---|
| Live readings | More detail: 0.1 mAh, 0.1 °C and measured energy | Basic |
| Read a program back | Yes | No |
| Start one slot | No, it starts every slot with a cell | Yes |
| Stop one slot | No, it stops every slot | Yes |
| Stop all slots | Yes, in about 0.1 seconds | Yes, in under 1 second |

**For the MC3000, it's best to have both.** The app records over USB, then switches to Bluetooth to start or stop one slot. This leaves a gap of about 5–8 seconds in the recording. Longer gaps are marked.

- **USB and Bluetooth:** the app reads the program back over USB and compares every setting before you can start. Before a Bluetooth start, it also checks that both connections seem to reach the same charger.
- **Bluetooth only:** the app can't read the program back. It watches the first readings instead, and stops the slot if the battery type or mode is wrong.
- **USB only:** a start runs every slot with a cell in it. The app shows you what else will start. It refuses if another slot's program looks unsafe.

**The MC5000** starts as soon as it receives a program, so the app sends nothing until you press Start. It then checks the live readings to confirm the start.

**Bluetooth is not secure on these chargers.** Someone nearby with similar tools could control your charger. The app connects to one Bluetooth charger at a time. To forget it, right-click the connection status at the top of the window.

## What has been tested

Tested on a Mac with Apple silicon and macOS 27.

### MC3000

One charger, firmware 1.27, hardware 2.2, with NiMH and Eneloop AA cells.

**Works:**

- readings over USB and Bluetooth
- sending a program and reading it back
- starting, stopping one slot and stopping all slots
- Charge, Discharge, Refresh, Break-in and Cycle all start correctly
- full NiMH Cycle runs, from start to finish
- time, capacity and temperature limits
- NiMH charges ending by voltage or by -dV (the small voltage drop when a cell is full)

**Not tested:**

- NiCd and all lithium types
- other firmware versions
- taking out a cell during a run, and most faults
- Refresh with different settings

### MC5000

One charger, over Bluetooth.

**Works:**

- **Full Li-ion runs:** four Samsung 21700 cells at once, charged at 1.5 A to 4.20 V, then discharged at 850 mA to 2.50 V. Every run finished by itself. The charger's capacity was within 1% of current × time.
- **Short runs at about 200 mA:** NiMH charge, Eneloop charge and discharge, and Li-ion Storage.

**Not tested:** LiHV, LiFePO4, Refresh, Break-in and Cycle. Take extra care with these.

**Good to know:**

- **No cell temperature:** the charger can't tell if a cell gets hot. Stay with lithium cells while they run.
- **No Refresh for lithium:** the MC5000 doesn't have this mode for lithium cells.
- **Storage voltage:** Li-ion Storage only accepts 3.70–3.85 V. An empty cell is charged up to that voltage.
- **Discharge power:** SkyRC rates the MC5000 for 20 W in total and the MC3000 for 15 W. The app uses the lower 15 W for its warning on both, so the warning can come early on an MC5000.
- **NiMH and Eneloop capacity:** short runs read about 11% lower than current × time. Don't compare these with MC3000 results yet.

## Your data

Your tests, cells and presets are saved on your Mac, in `~/Library/Application Support/MC-X Control/`. The app doesn't send them anywhere.

To make a backup, quit the app and copy that folder. If you delete a test in the app, you can't get it back.

## Problems

| Problem | What to try |
|---|---|
| The app says Bluetooth access is off | Turn it on in System Settings › Privacy & Security › Bluetooth |
| Your charger isn't in the Bluetooth list | Turn the charger on, move it closer, and close SkyRC's phone app. If the app already has a charger saved, forget it first |
| Programs are locked on an MC3000 | Set the charger to °C |
| **Write and check** can't be pressed | Choose at least one slot, and fix any setting shown in red |
| **Stop slot** doesn't work with USB only | Use Bluetooth, **Stop all slots**, or the charger's buttons |
| Energy efficiency shows "–" | The app needs a full discharge, charge and discharge in the same run |
| A cell shows "Not tested" | It needs a discharge test that finished. Runs you stopped don't count |

## For developers

### Project files

| Path | Contents |
|---|---|
| `Sources/MCXCore` | Charger protocols, limits, run tracking, analysis and storage. No interface code |
| `Sources/MCXControl` | The app, and its USB and Bluetooth connections |
| `Sources/MCXCoreCheck` | The test program |
| `Support` | App settings file and icon maker |
| `build-app.sh` | Builds the app |
| [docs/PROTOCOL.md](docs/PROTOCOL.md) | How the MC3000 communicates |
| [docs/other-chargers.md](docs/other-chargers.md) | How the MC5000 communicates, and notes on other SkyRC chargers |

### Run the checks

These test the protocols, limits and run tracking. They include data captured from real chargers, and you don't need a charger to run them.

```bash
swift run MCXCoreCheck
```

### Replay mode

Replay mode plays back a recorded MC3000 USB log, so you can work on the app without a charger. It never uses USB or Bluetooth.

```bash
open -n --env MCX_REPLAY=/path/to/log.csv --env MCX_DB=/tmp/demo.sqlite "MC-X Control.app"
```

- `MCX_REPLAY` is the log file. It needs a header row, and the last column must hold the raw USB data in hex, with spaces between the bytes. CSV files exported from the app don't have this column, so they can't be replayed.
- `MCX_DB` is a separate file for the test data. Always set it, so the replay doesn't mix with your real tests.

### Help with the project

Issues and pull requests are welcome. Test results from other firmware versions and battery types help most.

Please don't add anything from SkyRC's software to this project. Facts about how the chargers communicate are fine.

## Credits

This project builds on what these people and projects learned. No code was copied from them.

- [skyrc-ble](https://github.com/kroimon/skyrc-ble) by Stefan Rado: Bluetooth protocol
- [mc3000-mcp](https://github.com/nietonchique/mc3000-mcp): Bluetooth and firmware notes
- [kolinger/skyrc-mc3000](https://github.com/kolinger/skyrc-mc3000): USB program format
- [openMC3000](https://github.com/GlassOnTin/openmc3000): USB protocol notes
- [GNU DataExplorer](https://www.nongnu.org/dataexplorer/): the original USB message format, as credited by the projects above

The limits were checked against SkyRC's own Android app.

## License

[MIT](LICENSE)
