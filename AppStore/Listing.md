# FretQuest App Store listing

What sets FretQuest apart, in this order: it **listens to a real guitar, ukulele or bass**, it is **free**, and it **plays offline**. Put all three in the subtitle and the first screenshot. Every claim here matches the code:

- No in-app purchases. Coins are earned, not bought.
- No sign-up. The only network use is optional iCloud sync of progress (stars, purchases, streak, your own stages) through Apple's key-value storage, with the Apple ID already on the phone. Everything plays with no connection.
- The mic audio is analysed on the device and never saved or sent.
- Works with iRig and USB audio interfaces: plug the instrument in by cable and the click, drums and practice amp all work through the speaker, because the cable can't hear it.
- The mic checks every note and every chord, and when it lands. It does not check which way you strum, so say "checks every note", never "checks your strumming".
- Stage counts: electric 126, acoustic 126, ukulele 123, bass 101 (plus holiday bonus stages from December 1 to January 6). Say "over 100 stages for each instrument", not "200": the courses were cut to real stages with no repeats.

Say "no sign-up" and "plays offline", not "no account" or "no network": with iCloud sync, those two would no longer be exactly true.

## Name and subtitle

| Field | Text | Length |
|---|---|---|
| Name | FretQuest: Learn Guitar | 23 / 30 |
| Subtitle | Free. Plays offline. Hears you | 30 / 30 |
| Subtitle (alternate) | Guitar, uke & bass. Free | 24 / 30 |
| Name (alternate) | FretQuest: Guitar, Uke & Bass | 29 / 30 |

The name carries "guitar", so the subtitle can spend its 30 characters on the three differences. Put "ukulele" and "bass" in the keywords field rather than the subtitle.

## Promotional text (170 max)

> Plug in nothing. FretQuest listens through your phone's mic, checks every note on your real guitar, ukulele or bass, and tells you if you nailed it. Free, no sign-up.

## First screenshot

FretQuest is landscape-only, and a landscape listing shows just **one** screenshot in search results. Screenshot 1 has to carry the whole pitch on its own: what it is, that it listens, and that it's free.

- **Screen:** a mic stage in the middle of a riff. Most chips in the step bar are already green, the current note glows on the fretboard, and the mic panel at the bottom shows the note it heard.
- **Headline (large):** It hears your real guitar, uke or bass.
- **Line under it:** Free. Plays offline. No sign-up.
- **Small badge in a corner:** a mic icon with "Checks every note".

The step bar turns green as you play each note right (orange if off the beat), so a still image shows progress even when you can't hear anything.

## Preview video (works on mute)

The App Store autoplays previews **with the sound off**, so the video has to make sense with no audio. Every step of progress must be visible: notes turn green when they land, and captions do the talking.

- 15 to 25 seconds, landscape, recorded on a device with a real guitar (screen recording plus a separate camera shot of the hands works best).
- Captions burned into the video, large, two seconds or more each. No voice-over.
- The first three seconds decide whether anyone keeps watching, so open on the payoff.

| Time | On screen | Caption |
|---|---|---|
| 0–3 s | Split view: hands on a guitar, and the step bar turning green note by note | It hears your real guitar |
| 3–7 s | A full riff landing, chips going green, a combo counter climbing | Every note checked as you play |
| 7–10 s | One note played off the beat turns orange, then the replay lands green | Know exactly what to fix |
| 10–14 s | The tuner needle settling into the green band | Tune up first, built in |
| 14–18 s | Results screen: three stars, XP, the flame streak line | Stars, ranks, a daily streak |
| 18–22 s | The tour map, switching between guitar, ukulele and bass | Guitar, ukulele or bass: 100+ stages each |
| 22–25 s | End card: icon and name | Free. Plays offline. No sign-up. |

Audio can still be in the file for people who unmute, but nothing should depend on it.

## App Privacy answers

- **Data collection:** Data Not Collected. Progress synced through the player's own iCloud key-value storage is not collected by the developer, and the mic audio never leaves the device.
- **Privacy manifest:** `FretQuest/PrivacyInfo.xcprivacy` declares no tracking, UserDefaults (reason CA92.1, the app's own settings) and system boot time (reason 35F9.1, timing notes against the beat).
- **Before submitting:** turn on the iCloud capability (key-value storage) for the `com.alexanderyoon.fretquest` App ID in the developer account, or Xcode will refuse to sign the entitlement.
