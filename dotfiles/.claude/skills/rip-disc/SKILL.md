---
description: Rip Blu-ray / 4K UHD discs with MakeMKV — list titles and rip interactively into ~/Rippy/@imports
argument-hint: "[disc-number]"
allowed-tools: Bash(/Applications/MakeMKV.app/Contents/MacOS/makemkvcon:*), Bash(mkdir:*), Bash(mv:*), Bash(find:*), Bash(ls:*), Bash(awk:*), Bash(grep:*), Bash(printf:*), Bash(du:*), Bash(cat:*), Bash(ffprobe:*)
---

Interactively list and rip Blu-ray or 4K UHD discs using MakeMKV's CLI.

## Constants

- **MakeMKV CLI**: `/Applications/MakeMKV.app/Contents/MacOS/makemkvcon`
- **Output base**: `$HOME/Rippy/@imports`
- **MakeMKV settings**: `$HOME/.MakeMKV/settings.conf` (controls which tracks are kept)

## Step 0 — Ensure English subtitles are kept

`makemkvcon` has no command-line flag for track selection; it uses `app_DefaultSelectionString` from `$HOME/.MakeMKV/settings.conf`. Check that the file contains both lines below. If the file is missing or lacks them, add them (keep any other existing lines):

```
app_PreferredLanguage = "eng"
app_DefaultSelectionString = "-sel:all,+sel:(favlang|nolang|single),-sel:(havemulti|havecore),-sel:mvcvideo,+sel:subtitle&(eng),=100:all,-10:favlang"
```

This keeps the video, English audio tracks (dropping the duplicate DTS core of DTS-HD tracks) and **all English subtitle tracks**, including forced-only ones. It drops foreign-language audio and subtitles.

## Step 1 — Determine disc number

Parse `$ARGUMENTS`. If the first token is a digit (0–9), use it as the disc number; otherwise default to `0`. The MakeMKV device identifier is `disc:<N>`.

## Step 2 — Scan the disc

Run makemkvcon in machine-readable mode to gather title info:

```bash
/Applications/MakeMKV.app/Contents/MacOS/makemkvcon -r info disc:<N>
```

If the output contains no `TINFO:` lines or includes an error message like "disc is not available" or "failed to open disc", tell the user no disc was detected in drive <N> and stop.

## Step 3 — Parse and display title list

From the `-r info` output, parse `TINFO:<id>,<code>,<type>,"<value>"` lines. Relevant field codes:

| Code | Meaning |
|------|---------|
| 2    | Disc/title name (e.g. `Lost: Season 2 (Disc 1)`) |
| 8    | Chapter count |
| 9    | Duration (`H:MM:SS`) |
| 10   | Size, human-readable (e.g. `9.7 GB`) |
| 11   | Size in bytes |
| 16   | Source playlist (e.g. `00001.mpls`) |
| 27   | Default output filename (e.g. `Lost- Season 2 (Disc 1)_t00.mkv`) |
| 28   | Language code (e.g. `eng`) |
| 30   | Summary (e.g. `Lost: Season 2 (Disc 1) - 7 chapter(s) , 9.7 GB`) |

These codes are from MakeMKV v2.1.0. Convert code 11 to GB (bytes ÷ 1,073,741,824, one decimal place). Titles with no chapters have no code 8 line; show `–`.

The volume label in the `DRV:<N>,...` line (e.g. `LOST_SEASON2_DISC1`) and `CINFO:2` (disc name) help identify the show, season and disc number; use them to suggest defaults in Step 4.

Stream info lives in `SINFO:<title>,<stream>,<code>,<type>,"<value>"` lines: code 1 is the stream kind (`Video`, `Audio`, `Subtitles`), 3 is the language code, 30 is the description. To show which subtitles a title has, list its `Subtitles` streams with language `eng`.

Display a table to the user:

```
#   Duration    Size      Chapters
--  ----------  --------  --------
0   2:22:14     47.3 GB   28         ← likely main feature
1   0:04:12     1.2 GB    3
2   0:01:48     0.5 GB    1
```

Mark the title with the longest duration as "← likely main feature". On TV discs several titles will have similar episode-length durations; mark all of them as likely episodes. Group the short extras instead of listing each one.

## Step 4 — Gather rip details from the user

Ask the user for the following. Collect all answers before proceeding:

1. **Which title(s) to rip?** — comma-separated IDs (e.g. `0` for main feature, `0,1,2` for several)
2. **Movie or TV Show?**
3. **Title name** — the movie or show name as it should appear in the folder (e.g. `Dune Part Two`)
4. **Release year** (four digits)
5. *(TV only)* **Season number** — integer, will be zero-padded to 2 digits
6. *(TV only)* **Starting episode number** — integer; increments by one for each additional selected title

## Step 5 — Create output directory

Build the output path (expand `$HOME` to the literal home directory):

**Movie**
```
$HOME/Rippy/@imports/Title Name (YEAR)/
```

**TV Show**
```
$HOME/Rippy/@imports/Show Name (YEAR)/SeasonXX/
```
where `XX` is the zero-padded season number (e.g. `Season01`, `Season03`).

Run:
```bash
mkdir -p "<output_dir>"
```

Confirm the directory exists before ripping.

## Step 6 — Rip each selected title

For each selected title ID, rip it to the output directory. Rips can take 30–90 minutes, so run **in the background** (`run_in_background: true`) and use the Monitor tool to stream progress.

```bash
/Applications/MakeMKV.app/Contents/MacOS/makemkvcon -r --progress=-same mkv disc:<N> <title_id> "<output_dir>"
```

For several titles, write one script that rips each title, renames it (Step 7) and logs a marker line (`=== START`, `=== DONE`, `=== FAILED`) for each, and run that script in the background, sending its output to a log. Point the Monitor at the log.

While monitoring, parse these output line types:
- `PRGV:<current>,<total>,<max>`: `total` is the progress of the current task and `max` is 65536. Report `total ÷ max` as a percentage, every 10% at most.
- `PRGT:<code>,<id>,"<name>"`: a new task has started (for example a full disc re-scan, then `Saving all titles to MKV files`), so progress goes back to 0. Each `mkv` run re-scans the disc before saving, so expect a 0–100% scan before every rip. Tell the user which phase they are seeing.
- `MSG:<code>,<flags>,<count>,"<message>"` — surface any warnings or errors to the user
- A clean exit (status 0) means success; non-zero means failure

If multiple titles are selected, rip them **sequentially** (start the next only after the previous completes).

## Step 7 — Rename output file

After each rip, find the generated file. MakeMKV names it after the disc (TINFO code 27, e.g. `Lost- Season 2 (Disc 1)_t00.mkv`), not `title_tNN.mkv`, so match on the `_tNN.mkv` ending with a two-digit title id:

```bash
find "<output_dir>" -maxdepth 1 -name "*_t<NN>.mkv"
```

Rename it to the final name:

**Movie**:
```
Title Name (YEAR).mkv
```

**TV episode** (Plex naming convention):
```
Show Name (YEAR) - sXXeYY.mkv
```
- `XX` = zero-padded season (e.g. `s01`, `s03`) — lowercase `s`
- `YY` = zero-padded episode, starting at the user-supplied episode number and incrementing by one per title — lowercase `e`

Run:
```bash
mv "<found_file>" "<output_dir>/<final_name>.mkv"
```

## Step 8 — Report result

For each ripped title, report:
- Final file path
- File size (run `du -sh "<file>"`)
- Subtitle tracks, to confirm English subtitles were kept:
  ```bash
  ffprobe -v error -select_streams s -show_entries stream=index:stream_tags=language,title -of compact "<file>"
  ```
  If no `eng` subtitle stream is listed, warn the user and check Step 0.

If any title failed, report the error clearly and suggest re-running just that title.
