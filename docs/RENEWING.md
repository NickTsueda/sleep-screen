# Renewing the app

Apple's permission to run your own app runs out, usually after a year. When it
does, **Sleep Screen stops opening**. You don't need to erase the iPad. You make
a fresh permission file, rebuild, and install over the old app.

## When is it due?

`build.sh` prints the date at the end of every signed build:

```text
    ** Renew before 2027-12-20
```

Lost it? If you still have the profile you downloaded, this shows its expiry date
(change the file name if yours is different):

```bash
security cms -D -i ~/Downloads/Sleep_Screen.mobileprovision | plutil -extract ExpirationDate raw -
```

Then check the certificate at
[Certificates](https://developer.apple.com/account/resources/certificates/list).

Three things have their own dates:

| What | How long | If it runs out |
|---|---|---|
| **Profile** | About a year from when you generate it | The app stops opening |
| **Certificate** | About a year from when you create it | You can't build with it, and the app may stop opening |
| **Developer membership** | A year | You can't make a new certificate or profile until you pay |

Go by whichever comes **first**. A profile made today with an old certificate can
have much less than a year left. Renew two or three weeks early.

## How to renew

### 1. Check your membership

Sign in at [developer.apple.com/account](https://developer.apple.com/account) and
look at **Membership details**. If it has expired or ends soon, renew it. Apple
lets you do that from 30 days before it ends. Accept any new agreement shown there.

### 2. Make a new certificate

Follow [step 4a of the setup guide](SETUP.md#4a-certificate) again. Do this every
year, even if the old one has a little time left, so that both dates start fresh.

Don't revoke the old certificate until the new app is running.

### 3. Update the profile

1. Open [Profiles](https://developer.apple.com/account/resources/profiles/list) and choose your Sleep Screen profile.
2. Click **Edit**.
3. Tick the **new** certificate and untick the old one. Check that your iPad is still ticked.
4. Click **Generate** or **Save**, then **Download**.

Is the profile gone? Make a new one with [step 4d](SETUP.md#4d-profile) and the
**same App ID** as before. Is the iPad missing from the list? Register it again
with [step 4b](SETUP.md#4b-device).

### 4. Rebuild

In Terminal, in the project folder, run this with the name of the file you just
downloaded:

```bash
./build.sh ~/Downloads/Sleep_Screen.mobileprovision
```

Check that the **Renew before** date is now about a year away. If it isn't, the
profile still uses the old certificate, or you used an older download (browsers
add ` (1)` to repeated file names).

### 5. Put it on the iPad

1. Write down your times and brightness settings, just in case. Installing over the old app should keep them. If the app no longer opens, skip this.
2. Connect the iPad to the Mac and open Apple Configurator.
3. **Actions → Advanced → Stop Single App Mode**
4. **Press the Home button on the iPad** so Sleep Screen is no longer showing. The iPad won't update an app that's on the screen, even if Configurator says it worked.
5. **Add → Apps → Choose from my Mac**, choose `build/SleepScreen.ipa`, and replace the old app if asked. **Don't delete the old app first**, because that erases your settings.
6. Wait about 30 seconds, then open Sleep Screen and check that it works.
7. **Actions → Advanced → Start Single App Mode → Sleep Screen**
8. Turn the iPad off and on, press Home at the lock screen, and check that Sleep Screen comes back.

### 6. Set next year's reminder

Put the new **Renew before** date in your calendar, two or three weeks early.

## If it has already stopped working

Do the same steps. An expired app can be replaced in the same way.

If your child depends on it tonight, use the [free version](FREE-VERSION.md)
until you've finished.

## If `build.sh` fails after an Xcode update

A future Xcode might stop supporting iOS 12. Keep the version that works, or
download an older one from
[Apple's downloads page](https://developer.apple.com/download/all/), and point
the script at it:

```bash
DEVELOPER_DIR="/Applications/Xcode-old.app/Contents/Developer" ./build.sh ~/Downloads/Sleep_Screen.mobileprovision
```

## If you have a new Mac

- **Signing:** make a new certificate on the new Mac (step 2).
- **Controlling the iPad:** move your data with Migration Assistant so the supervision identity comes too. Without it, you may have to erase and [prepare the iPad](SETUP.md#3-prepare-the-ipad) again.

## Apple's documentation

[Renewing a membership](https://developer.apple.com/support/renewal/) ·
[Editing and regenerating profiles](https://developer.apple.com/help/account/provisioning-profiles/edit-download-or-delete-profiles/)
