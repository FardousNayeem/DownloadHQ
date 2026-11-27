# <img src="assets/icon/icon.png" alt="" width="96" align="center"> DownloadHQ

A downloader with built in browser without ads that saves media from the pages you open, and keeps YouTube playlists on your device for offline playback. It tracks each
playlist, flags videos added since the last check, and downloads the ones you
pick as audio (m4a) or video (mp4, capped resolution). Runs on Android, Linux
and Windows. No backend: all state is a few JSON files on the device.

Built on [yt-dlp](https://github.com/yt-dlp/yt-dlp).

## Screenshots

<img src="docs/screenshots/browse-playlist.webp" alt="Browsing a playlist" width="100%">

*Browsing a playlist*

<table>
  <tr>
    <td width="50%"><img src="docs/screenshots/save-sheet.webp" alt="Save sheet" width="100%"><br>Save sheet</td>
    <td width="50%"><img src="docs/screenshots/downloads.webp" alt="Downloads" width="100%"><br>Downloads</td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/screenshots/library.webp" alt="Library" width="100%"><br>Library</td>
    <td width="50%"></td>
  </tr>
</table>

## Features

- **Browse tab**: a built-in browser. Every page you open is checked by yt-dlp
  in the background (YouTube, SoundCloud, Bandcamp, Internet Archive, and the
  [other sites yt-dlp supports](https://github.com/yt-dlp/yt-dlp/blob/master/supportedsites.md)).
  The bar under the page shows what it found. Tap **Save**, choose audio or video
  and a quality, and download. Pages that list many items (channels, albums,
  playlists) let you pick which ones. On a YouTube playlist you can also
  **track** it for new videos. Grabs go to a "From the web" collection.

- **Built-in ad blocker** on every page and frame, with uBlock Origin's
  default filter lists: uBlock filters (ads, privacy, quick fixes), EasyList,
  EasyPrivacy and Peter Lowe's list, plus optional AdGuard Mobile Ads and
  EasyList Cookie notices. Lists refresh every 4 days. The shield in the
  toolbar shows what was blocked and pauses blocking for one site. See
  [Ad blocking](#ad-blocking).

- **Share to DownloadHQ** (Android): share a link from the YouTube app or any
  browser and it opens in the in-app browser, ready to save.
- Add a playlist by link. The first check imports everything; later checks mark
  new arrivals **NEW**, with a count badge on the Library tab.
- Select and download, or **Skip** videos you don't want (they stay hidden
  until you bring them back).
- Per-playlist settings: audio or video, max quality, auto-download new videos.
- Download queue with a concurrency limit, progress, speed, ETA, cancel and retry.
- Built-in player (audio and video) with a queue, shuffle, and a mini player.
- Checks for new videos on saved playlist on launch.


## Architecture

```
lib/
  domain/     models and logic
  engine/     yt-dlp integration (YtDlpEngine, ytdlp_cli, process_engine)
  data/       persistence (JsonStore, repositories)
  services/   app use-cases and orchestration 
  app/        startup, theme, composition
  ui/         screens, widgets

```


## Running

### Linux

```
sudo apt install libmpv-dev mpv libwebkit2gtk-4.1-dev   # player + in-app browser
flutter run -d linux
```

Then open Settings → Tools and install anything that's missing. Tools you
already have on your PATH are used as they are.

### Windows

`flutter run -d windows`. Install the tools from Settings in the same way.

### Android

`flutter build apk --release --split-per-abi`, then install the arm64 APK.
yt-dlp, Python and ffmpeg come bundled through
[youtubedl-android](https://github.com/yausername/youtubedl-android). On first
launch they take a few seconds to unpack.

**YouTube needs a JavaScript runtime** (see yt-dlp's
[EJS wiki](https://github.com/yt-dlp/yt-dlp/wiki/EJS)). Android doesn't have
one and it can't be installed while the app runs, so it has to be packaged into
the APK:

1. Get an Android arm64 build of `deno` (or of `qjs`, from QuickJS-NG ≥ 0.12).
2. Save it as `android/app/src/main/jniLibs/arm64-v8a/libdeno.so` (or
   `libqjs.so`).
3. Rebuild. DownloadHQ detects it and passes `--js-runtimes` for you. Settings → Tools
   shows whether it was found.

Without a JS runtime, some YouTube formats, or all of them, may fail to
download. Seal took the same approach
([Seal#2640](https://github.com/JunkFood02/Seal/issues/2640)).

## Ad blocking

The blocker comes from the [adblock_plugin_flutter](https://github.com/FardousNayeem/adblock_plugin_flutter) package.

uBlock Origin itself can't run here: Android WebView, WebKitGTK and WebView2
(as the plugin exposes it) load no browser extensions and give the app no hook
for a page's sub-requests. DownloadHQ reads uBlock's filter lists and enforces
them in three layers:

1. **Navigations**: pages, pop-ups, redirects and (where the platform reports
   them) frames to a blocked host are refused. This layer checks the full
   list, about 100,000 hosts with the default lists. `intent://` and
   `market://` redirects are refused too.
2. **Page requests**: a script injected at document start into every frame
   blocks `fetch`, XHR, beacons, `window.open` without a tap, and
   script/iframe/img sources pointed at ad hosts. It carries the 12,000 most
   useful hosts (ad lists before privacy lists), to stay light on phones.
3. **Site rules**: that site's cosmetic rules (`example.com##.ad`, with `~`
   exclusions, `example.*` and `#@#` exceptions) and uBlock scriptlets
   (`set`, `aopr`, `aopw`, `acs`, `json-prune`, `nostif`, `nosiif`, `aeld`,
   `nowoif`, `ra`). On YouTube, ad fields are pruned from player responses
   before the player sees them, Shorts ads are dropped, and any ad that still
   plays is skipped.

Not supported: uBlock's procedural and HTML filters (`:has-text`, `^script`),
generic cosmetic filters from EasyList (13,000+ of them; too slow for every
page), path-level network rules, `$domain=`-limited rules, and
`trusted-*` / `replace` scriptlets.

## Tests

```
flutter test                                   # pure logic (ad block tests live in adblock_plugin_flutter)
dart run tool/smoke.dart /tmp/dhq <playlist>   # desktop engine against live YouTube
dart run tool/adblock_bench.dart lists/*.txt   # ad block engine on real filter lists
```

