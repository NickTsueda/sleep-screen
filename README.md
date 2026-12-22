# Sleep Screen

**Turn an old iPad into an "OK to wake" clock for your toddler.**

The moon means stay in bed. The sun means come on out. Sleep Screen changes the
picture on a schedule, so a child who can't tell time can still tell whether
it's time to get up.

<table>
  <tr>
    <td width="25%" align="center" valign="top"><img src="docs/images/night.png" width="100%" alt="A sleeping crescent moon and stars"><br><b>Moon</b><br>Stay in bed</td>
    <td width="25%" align="center" valign="top"><img src="docs/images/room.png" width="100%" alt="The sun peeking over a hill at dawn"><br><b>Dawn</b><br>You can get up, but stay in your room</td>
    <td width="25%" align="center" valign="top"><img src="docs/images/sun.png" width="100%" alt="A smiling sun over green hills"><br><b>Sun</b><br>Come on out!</td>
    <td width="25%" align="center" valign="top"><img src="docs/images/day.png" width="100%" alt="A nearly black screen"><br><b>Dark</b><br>Daytime, nothing to see</td>
  </tr>
</table>

## Features

- **Runs by itself.** Set bedtime, wake-up and nap times once.
- **Gentle sunrise.** The screen brightens over about 10 minutes, and each picture has its own brightness.
- **Very dim at night.** It can go darker than the iPad's own lowest setting.
- **Works offline.** The app makes no network requests: no account, ads or tracking.
- **Child-resistant.** Single App Mode locks the iPad to this app, and settings hide behind a 3-second hold.
- **Easy to recover.** After a restart, press Home once to get past the lock screen. The app is back on the right picture for the time, with your settings saved.
- **No jailbreak.** It uses Apple's own free tools.

## Try it first (2 minutes, free)

[Download this project](../../archive/refs/heads/main.zip), unzip it, and open
`index.html` in a browser on your computer. Press <kbd>S</kbd> for settings.

To jump to a picture or time, add this to the end of the address:
`?scene=night`, `?scene=room`, `?scene=sun`, `?scene=day` or `?time=06:45`.

## What you need

| | |
|---|---|
| **An old iPad** | Written for and run on an **iPad mini 2** (Wi-Fi, A1489). It should also work on other 64-bit iPads with iOS 12 or later, such as the iPad Air and iPad mini 3, but those are untested. |
| **A Mac** | With [Xcode](https://apps.apple.com/app/xcode/id497799835) and [Apple Configurator](https://apps.apple.com/app/apple-configurator/id1037126344), both free. The current Configurator needs macOS 15.7 or later. |
| **Apple Developer Program** | **$99 a year** (US price). Apple requires it to install your own app for longer than 7 days. |
| **A cable and charger** | The iPad stays plugged in. |

> [!IMPORTANT]
> Setup **erases the iPad**, and the app must be **renewed about once a year**
> or it stops opening. Renewing is a short job on the Mac:
> see [Renewing](docs/RENEWING.md).

**Don't want to pay $99 a year?** There's a [free version with some limits](docs/FREE-VERSION.md).

## Set it up

1. **[Setup guide](docs/SETUP.md)**: from an old iPad to a locked bedroom clock, including every Apple Developer step.
2. **[Daily use](docs/DAILY-USE.md)**: settings, naps and common questions. Handy for partners, grandparents and sitters.
3. **[Renewing](docs/RENEWING.md)**: what to do each year, or if the app suddenly stops opening.

## Safety

- **Keep the iPad and its cable out of reach**, at least 3 feet (1 m) from the crib or bed. Cords are a strangulation hazard. Fix the cable to the wall or run it in a cord cover.
- **Check the battery every month.** Old batteries that are always charging can swell. If the screen is lifting or the back is bulging, unplug the iPad, stop using it, and take it to a battery recycler.
- **Leave space around the iPad** so heat can escape. Don't seal it in a frame or cover it.
- This is a visual clock. It is not a baby monitor or a medical or safety device.

## How it works

- [`index.html`](index.html) is the whole product: pictures, schedule and settings in one file with no dependencies.
- [`SleepScreen/`](SleepScreen) is a small Objective-C app that shows that page full screen, keeps the iPad awake and sets the real screen brightness.
- [`build.sh`](build.sh) compiles and signs the app. There's no Xcode project because Xcode 27 refuses to target anything below iOS 15, although its compiler still can.

The picture and brightness are worked out from the clock alone. A restart at
6:45 shows exactly what 6:45 should show.

**Make it your own:** edit the artwork or the `DEFAULTS` block in `index.html`,
reload it in your browser to check, then run `build.sh` again. Keep the
JavaScript to ES2017 (no `?.` or `??`), because iOS 12 can't run anything newer.

## Contributing

Bug reports and pull requests are welcome. Reports of other iPad models that
work are especially useful: please include the model number and iOS version.
Never post your `.ipa` or `.mobileprovision` file, because both contain your
iPad's device ID.

## License

[MIT](LICENSE). Not affiliated with or endorsed by Apple.
