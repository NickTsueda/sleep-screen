# Setup guide

This takes you from an old iPad to a locked bedroom clock. You don't need to
know how to program, but you will paste a few commands into Terminal.

**Before you start**

- This **erases the iPad**. Save anything you want to keep.
- If the iPad is signed in to an Apple Account, turn off Find My iPad and sign out. Otherwise Activation Lock will ask for that account after the erase.
- Joining the Apple Developer Program can involve an identity check, so do step 2 first if you're in a hurry.

**Steps**

1. [Install the Mac tools](#1-install-the-mac-tools)
2. [Join the Apple Developer Program](#2-join-the-apple-developer-program)
3. [Prepare the iPad](#3-prepare-the-ipad)
4. [Create the Apple signing files](#4-create-the-apple-signing-files)
5. [Build the app](#5-build-the-app)
6. [Install it](#6-install-it)
7. [Lock the iPad to the app](#7-lock-the-ipad-to-the-app)
8. [Test it, then mount it](#8-test-it-then-mount-it)

[Troubleshooting](#troubleshooting) is at the end.

---

## 1. Install the Mac tools

1. Install [Xcode](https://apps.apple.com/app/xcode/id497799835) from the Mac App Store. It's large.
2. Open Xcode once, accept the license, and let it install its extra components. If it asks which platforms you want, include **iOS**.
3. Install [Apple Configurator](https://apps.apple.com/app/apple-configurator/id1037126344).
4. [Download this project](../../../archive/refs/heads/main.zip) and unzip it.

## 2. Join the Apple Developer Program

Apple only lets you install your own app for more than 7 days if you're a paid
member. It costs **$99 a year** in the US; other countries vary.

1. Turn on two-factor authentication for your Apple Account if it's off.
2. Go to [developer.apple.com/programs/enroll](https://developer.apple.com/programs/enroll/) and enroll as an **individual**. Use your legal name, because a nickname can delay approval.
3. Pay, then wait for Apple's confirmation email.
4. Consider turning on **Auto-renew** under **Membership details** in [your account](https://developer.apple.com/account).

## 3. Prepare the iPad

This makes the iPad "supervised", which means your Mac is allowed to lock it to
one app. **It erases the iPad**, so do it before installing anything.

1. On the iPad, go to **Settings → General → Software Update** and install the newest version offered. An iPad mini 2 stops at iOS 12.5.x.
2. Plug the iPad into the Mac. Unlock it and tap **Trust** if asked.
3. Open Apple Configurator and select the iPad.
4. Choose **Actions → Prepare**, then:
   - Choose **Manual Configuration**.
   - Leave **Add to Apple School Manager or Apple Business** **unticked**. Ticking it hides an option you need next.
   - Tick **Supervise devices**, and leave **Allow devices to pair with other computers** ticked.
   - For the device management server, choose **Do not enroll in Device Management**.
   - Skip the account sign-in.
   - Create an organization. Only a name is required, and your family name is fine.
   - Choose **Generate a new supervision identity**.
   - Choose to skip all the Setup Assistant steps.
   - If it asks for a Wi-Fi profile and you don't have one, continue without it. You can join Wi-Fi on the iPad.
5. Click **Prepare** and wait for the iPad to restart. Finish any setup screens and join Wi-Fi.
6. On the iPad, check these settings:
   - **Display & Brightness → Auto-Lock → Never**
   - **No passcode**, so one press of Home gets past the lock screen after a restart
   - **General → Date & Time → Set Automatically** is on

> [!WARNING]
> Keep a backup of this Mac. It holds the supervision identity that controls the
> iPad. If you lose it, you may have to erase and prepare the iPad again.

## 4. Create the Apple signing files

You're making four things that tell Apple "this person may run this app on this
iPad":

| Piece | What it is |
|---|---|
| Certificate | Proves the app came from you |
| Device | Your iPad's ID number |
| App ID | A unique name for your copy of the app |
| Profile | One file that ties the other three together |

Do all of this at
[Certificates, Identifiers & Profiles](https://developer.apple.com/account/resources).

### 4a. Certificate

1. On the Mac, press <kbd>⌘ Space</kbd> and open **Keychain Access**.
2. Choose **Keychain Access → Certificate Assistant → Request a Certificate from a Certificate Authority**.
3. Enter your email address and name. Leave **CA Email Address** empty. Choose **Saved to disk**, then **Continue**, and save the file.
4. On the website, open **Certificates** and click **+**.
5. Choose **Apple Development**, then **Continue**.
6. Upload the file from step 3, continue, and **Download** the certificate.
7. Double-click the downloaded `.cer` file to add it to your keychain.

Already have an Apple Development certificate on this Mac? You can use it, but
check its expiry date. It may run out sooner than a new one.

### 4b. Device

1. In Apple Configurator, select the iPad and press <kbd>⌘ I</kbd>. Find the **UDID** and copy it.
   (Or in Finder, select the iPad and click the grey text under its name until the UDID appears. Control-click to copy it.)
2. On the website, open **Devices** and click **+**.
3. Choose the iOS/iPadOS platform, type a name such as `Bedroom iPad`, and paste the UDID.
4. Click **Continue**, then **Register**.

### 4c. App ID

1. Open **Identifiers** and click **+**.
2. Choose **App IDs**, then **Continue**. Choose **App**, then **Continue**.
3. Description: `Sleep Screen`.
4. Choose **Explicit** and enter a Bundle ID that nobody else would use, such as `com.yourname.SleepScreen`.
5. Don't tick any capabilities. Click **Continue**, then **Register**.

Write the Bundle ID down. Keep the same one every year so that updates replace
the old app.

### 4d. Profile

1. Open **Profiles** and click **+**.
2. Under **Development**, choose **iOS App Development**, then **Continue**.
3. Choose your Sleep Screen App ID, then **Continue**.
4. Tick your certificate, then **Continue**.
5. Tick your iPad, then **Continue**.
6. Name it `Sleep Screen`, then click **Generate** and **Download**.

You'll get a file such as `Sleep_Screen.mobileprovision` in Downloads.

## 5. Build the app

1. Open **Terminal** (<kbd>⌘ Space</kbd>, type `Terminal`).
2. Go to the project folder. Type `cd ` with a space after it, drag the unzipped folder into the window, and press <kbd>Return</kbd>.
3. Run this, changing the file name if yours is different:

   ```bash
   ./build.sh ~/Downloads/Sleep_Screen.mobileprovision
   ```

4. If macOS asks to use a key in your keychain, enter your **Mac login password** and click **Always Allow**.

At the end you'll see something like this:

```text
==> Signed: build/SleepScreen.ipa
    Bundle ID:           com.yourname.SleepScreen
    Profile expires:     2027-12-21
    Certificate expires: 2027-12-20
    ** Renew before 2027-12-20 (put it in your calendar; see docs/RENEWING.md)
```

**Put that last date in your calendar now**, with a reminder two or three weeks
earlier.

## 6. Install it

1. In Apple Configurator, select the iPad.
2. Click **Add → Apps**, then **Choose from my Mac**.
3. Choose `SleepScreen.ipa` from the project's `build` folder and add it.
4. Open **Sleep Screen** on the iPad. You should see the picture for the current time.
5. Hold the **top-left corner for 3 seconds** and set your times. See [Daily use](DAILY-USE.md).

If the iPad says **Untrusted Developer**, connect it to Wi-Fi and look in
**Settings → General → Device Management** for a **Trust** option.

## 7. Lock the iPad to the app

1. In Apple Configurator, select the iPad.
2. Choose **Actions → Advanced → Start Single App Mode**.
3. Choose **Sleep Screen**. Under **Options**, leave **Auto-Lock** in its default state, which keeps the screen on. Leave **Touch** on so that you can open settings.
4. Click **Apply**, then **Select App**.

The Home button now does nothing. To unlock the iPad later, connect it and choose
**Actions → Advanced → Stop Single App Mode**.

## 8. Test it, then mount it

Check these before you hang it up:

- [ ] Pressing Home doesn't leave the app.
- [ ] The screen is still on after 15 minutes.
- [ ] Settings opens with a 3-second hold in the top-left corner.
- [ ] After turning the iPad off and on, pressing Home once at the lock screen brings back Sleep Screen with your times saved.
- [ ] In the dark bedroom, the moon is dim enough.

Then mount it:

- High and out of reach, visible from the bed but not shining at your child's face.
- With the cable fixed to the wall or in a cord cover, at least 3 feet (1 m) from the bed.
- With open air around it, and so that you can still get it down to renew it.

---

## Troubleshooting

**`Permission denied` when running `build.sh`**
Run `chmod +x build.sh`, then try again.

**`Xcode not found`**
Install Xcode in Applications. If it's somewhere else, run
`DEVELOPER_DIR=/path/to/Xcode.app/Contents/Developer ./build.sh <profile>`.

**An error about a missing iOS platform or simulator runtime**
Open Xcode → Settings → Components and install iOS.

**`None of the certificates in this profile are valid in your keychain`**
- The profile might use a different certificate. Edit it on the website, tick the one on this Mac, and download it again.
- The certificate might have been made on another Mac. Its private key lives there, so make a new certificate on this Mac ([4a](#4a-certificate)) and add it to the profile.
- The certificate might have expired. See [Renewing](RENEWING.md).
- Apple's intermediate certificate might be missing. Download the current **Worldwide Developer Relations** certificates from [apple.com/certificateauthority](https://www.apple.com/certificateauthority/) and double-click them.

**The app won't install**
Check that this iPad was ticked in the profile. If you added the iPad later, edit
the profile, tick it, download it again and rebuild. If the iPad is already in
Single App Mode, stop that first.

**The app installs but closes straight away**
The profile or certificate has probably expired. See [Renewing](RENEWING.md).

**A newer iPad asks for Developer Mode**
iPadOS 16 and later need **Settings → Privacy & Security → Developer Mode**
turned on for apps you build yourself. iOS 12 doesn't have this setting.

**Start Single App Mode is missing or fails**
The iPad isn't supervised. Repeat [step 3](#3-prepare-the-ipad), which erases it.

**The iPad is stuck on Activation Lock**
Sign in with the Apple Account that was used on it, or ask the previous owner to
remove it from their account. There's no legitimate way around this.

**The time is wrong**
Stop Single App Mode, connect to Wi-Fi, and check the time zone and **Set
Automatically**.

## Apple's documentation

Apple changes its menus now and then. These pages have the current wording:
[certificate request](https://developer.apple.com/help/account/certificates/create-a-certificate-signing-request/) ·
[App ID](https://developer.apple.com/help/account/identifiers/register-an-app-id/) ·
[device](https://developer.apple.com/help/account/devices/register-a-single-device/) ·
[profile](https://developer.apple.com/help/account/provisioning-profiles/create-a-development-provisioning-profile/) ·
[prepare an iPad](https://support.apple.com/guide/apple-configurator-mac/prepare-an-iphone-ipad-or-apple-tv-manually-cad99bc2a859/mac) ·
[add apps](https://support.apple.com/guide/apple-configurator-mac/add-apps-to-a-device-cad4cd08c03/mac) ·
[Single App Mode](https://support.apple.com/guide/apple-configurator-mac/set-single-app-mode-cadbf9c172/mac)
