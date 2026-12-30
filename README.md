# Kalina Print Studio P700

**Created by [Noah Kalina](https://shop.noahkalina.com).** Noah designed and wrote Kalina Print Studio for the Epson SC-P900
and shared it for free under the MIT license. All credit for the app goes to Noah. This version only adapts it for the SC-P700.

If you enjoy the app, please support Noah by collecting a print from [shop.noahkalina.com](https://shop.noahkalina.com).

It installs as a separate app with its own settings and print history. This adaptation is independent: Noah and Epson did not
make it and do not support it, so please report problems with it here and not to them. The changes were written with
Claude Code and tested on one SC-P700.

What differs from the original: A4, A3, A3+ and 5 x 7 sheets, Epson's P700 profiles (European and other driver versions),
no printing through AirPrint queues, front feed for thick paper, and a details view with stars and notes for every print.

A small Mac app that replaces Photoshop's print dialog for the Epson SC-P700.
Only the controls you use: paper (profile + media type paired), sheet size, orientation,
fit in margins / full bleed / custom size, rendering intent, black point compensation, copies.

Fixed on purpose: Finest Detail on, driver color management Off.
The app does the color conversion itself (Little CMS), the same way Photoshop Manages Colors does.

## Install on a new Mac

There is no ready-made download. You build the app once on your own Mac, which takes a few minutes.

### What you need

- macOS 13 (Ventura) or newer.
- Apple's Command Line Tools. Run `xcode-select --install` in Terminal and follow the prompt. The full Xcode
  works too but is not needed.
- An Epson SC-P700 added with Epson's own driver (see below). The app is built for this printer only.
- ICC profiles for the papers you print on (see below). The paper list is built from the profiles it finds.
- Photoshop is optional.

### 1. Install the Epson driver and add the printer

1. Download and install the SC-P700 printer driver for macOS from Epson's support site.
2. In System Settings > Printers & Scanners, add the printer. Under Use, pick "EPSON SC-P700 Series", not AirPrint
   or Secure AirPrint. The app sends Epson's own print settings, and the AirPrint driver does not understand them.
3. The app prints to the queue named EPSON_SC_P700_Series. If that queue is missing or uses AirPrint, it uses the first
   P700 queue that has Epson's driver. It never prints to an AirPrint queue, and you can also type the queue name under Advanced > Print queue in the app.

### 2. Install paper profiles

The app looks for printer profiles in these folders:

- /Library/Printers/EPSON/InkjetPrinter2/ICCProfiles/EP2010HK1.profiles (or EP2010HK2.profiles) (Epson's own papers,
  installed with the driver)
- /Library/ColorSync/Profiles
- ~/Library/ColorSync/Profiles

For third-party paper (Canson, Hahnemühle, Moab, Red River and so on), download the SC-P700 profile from the paper
maker's website and copy the .icc or .icm file into ~/Library/ColorSync/Profiles. Restart the app to see new papers.
Each paper is paired with an Epson media type automatically. Check the pairing with the Edit… button next to the paper menu, where you
can also hide papers you never use.

### 3. Build and install the app

Download the code (Code > Download ZIP on GitHub, then unzip it, or `git clone` it), open Terminal in that folder
and run:

    ./build.sh --open

If Terminal says "permission denied", run `chmod +x build.sh` first. The first build takes a minute or two.
The app is installed to ~/Applications/Kalina Print Studio P700.app (the Applications folder inside your home folder)
and opens when the build finishes. Run the same command again after you download a newer version.

Because you built it on your own Mac, macOS does not show the "unidentified developer" warning.

### 4. Try it without paper

Open a photo with Cmd-O and press "Preview PDF". It shows exactly what would be sent to the printer, and nothing
is printed.

## Layout options

- Fit / Full bleed / Custom / Half sheet (top, bottom, left or right, leaves the other half free, 0.5 in gap)
- In Half sheet, the photo fills the half by default. Type W or H, or drag a corner, for an exact size; Fill half resets it
- Position buttons for Fit and Custom
- Front feed (thick paper), under Extras (this paper): sends the print to the printer's front slot. Remembered per paper.
  Not available for 4 x 6 and 5 x 7, which always use the rear feeder
- Crop marks (not available in Full bleed)

## Gamut warning and intent suggestion

- Under Color, "Show colors the paper can't print" paints the colors the chosen paper cannot reproduce magenta on the
  page preview, using the intent and black point setting you have selected. The line under the preview says how much
  of the photo that is.
- The app also checks every photo against the selected paper with Relative Colorimetric. When a lot of it is out of
  gamut it suggests Perceptual, but only if that paper's Perceptual table really renders those colors differently from
  Relative. If it doesn't, it says so instead of suggesting a switch that would change nothing. It also nudges you off
  Saturation and Absolute for photos, and off Perceptual when almost everything fits.
- The check runs on a reduced copy of the preview, so it is quick. It follows the Brightness slider.

## Brightness, contrast and saturation

Three sliders under Color, each -50 to +50, all applied to the print and the preview (and so to the soft proof).
Brightness lifts or darkens the midtones. Contrast adds (or removes) an S-curve. Brightness and contrast keep pure
black and white where they are, so nothing clips. Saturation scales color strength, +50 doubling it and -50 halving it.
They are saved with each print, so Print again restores them, and each photo starts at 0.

Under the gamut note, "Fit colors to paper" looks for the gentlest Saturation setting (never lower than -35) that
leaves 5% or less of the photo outside what the paper can print, then moves the slider there. It is a global change,
so for a photo with a few very vivid colors, easing just those in Photoshop will look better.

## Soft proof

Under Color, "Soft proof: show how it will print" shows the page preview as the chosen paper and intent will render
it. It runs the same photo-to-paper conversion the print uses, then shows those paper values on your screen, so it
follows the intent, black point compensation, brightness and paper you have selected.

"Simulate paper white and black" also keeps the paper's own white and black. Without it, paper white is shown as
screen white. With it, a matte paper looks flatter and slightly warmer, closer to the real print. A screen still can't
show everything about a print (surface, texture, light), so treat it as a guide and not a proof.

The gamut overlay works on top of the soft proof.

## Paper-free color check

    python3 check_color_pipeline.py

Pushes a patch chart through the same print filters a real job uses, writes the result to a file instead of
the printer, and compares the colors. Uses no ink or paper. Report goes to color-check.txt.

## Learning from your prints

On the Printer tab, "Details" next to a print shows every setting it was made with. Give it stars and notes there.
The same details are kept as print-details.txt next to the saved photo in Pictures > P700 Print History, and the
All prints window can search your notes.

## Test without wasting paper

"Preview PDF" renders exactly what would be sent and opens it in Preview. Nothing is printed.

## Version numbers

The About box shows "Version 0.2 (57)". The first number is the version, the one in parentheses is the build.

- Build: set by build.sh to the number of commits, so it goes up on its own with every change.
- Version: set by hand in Info.plist (`CFBundleShortVersionString`). Change it when you announce something new.

To put out a new version:

1. Change `CFBundleShortVersionString` in Info.plist (for example 0.1 to 0.2) and commit it to main.
2. On GitHub, open Releases > Draft a new release, create the tag `v0.2` on main, and write a few lines on
   what changed. People who fork or download the app can then tell which version they have.

## Files

- Sources/P700Print: the app (SwiftUI)
- Sources/CLcms2: Little CMS (MIT license) plus a small shim

## Support

Print Studio is free. If you enjoy it, consider collecting a print from [shop.noahkalina.com](https://shop.noahkalina.com).

## License

MIT, see [LICENSE](LICENSE). Little CMS in Sources/CLcms2 keeps its own MIT license (LICENSE-lcms2.txt).
Epson and SureColor are trademarks of Seiko Epson Corporation.
