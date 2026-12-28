# Resolvagram + Paper Edit → Clips: the workflow and a start-to-finish walkthrough

You do not need any experience for this guide. Follow the steps in order, copy the commands exactly, and check each "You should see" line before moving on.

---

## Part 1: The big picture

Two small tools, one job each:

| Tool | Its one job | Where it sits |
|---|---|---|
| **Paper Edit → Clips** | Cuts the pieces you wrote down on paper out of long videos and converts them to DNxHR, which Resolve on Linux can edit smoothly | Before Resolve |
| **Resolvagram** | Converts your finished Resolve export into the H.264 + AAC MP4 that Instagram accepts | After Resolve |

```
Long videos ──► PAPER EDIT → CLIPS ──► DaVinci Resolve ──► RESOLVAGRAM ──► Instagram / LinkedIn
 (your notes:    (DNxHR clips)          (you edit,           (upload-ready
  in/out times)                          export DNxHR)        .mp4 file)
```

**Why two tools?** Resolve Free on Linux can't read many camera formats smoothly, and it can't *write* H.264 or AAC. So you convert on the way in (Paper Edit → Clips) and convert again on the way out (Resolvagram).

You can use Resolvagram on its own, even if you never used Paper Edit → Clips.

---

### What is in the Resolvagram download

Think of a restaurant. The kitchen does the work, the menu takes your order, and the waiter carries it between them.

| File | Restaurant job | Do you need it? |
|---|---|---|
| `insta_ready.sh` | The kitchen: does the conversion | **Yes, always** |
| `resolvagram.html` | The menu: you tick choices, it writes the command for you | Optional, but easiest |
| `resolvagram_server.py` | The waiter: lets the page press the button for you | Optional, needs Python 3 |
| `README.md`, `WORKFLOW_AND_WALKTHROUGH.md` | The instructions | Read them |

Three ways to use it: (1) type the command yourself, (2) build the command on the page and paste it into the terminal, (3) press **Convert now** on the page with the helper running.

---

## Part 2: Words you'll see

| Word | Plain meaning |
|---|---|
| Terminal | A window where you type commands. Open it with **Ctrl+Alt+T** (or search "Terminal") |
| Folder / directory | The same thing |
| Command | A line you type, then press **Enter** |
| `cd` | "Go into this folder" |
| `ls` | "Show what's in this folder" |
| `./name.sh` | "Run this script that is in the current folder" |
| Prompt | The line ending in `$` where you type |

Nothing here can break your computer. Looking around with `ls` and `cd` changes nothing.

---

## Part 3: One-time setup (10 minutes)

### Step 1. Make a project folder

Make a folder in your file manager, for example `Videos/my-project`. Put these in it:

- `insta_ready.sh` and `resolvagram.html` (from this download), plus `resolvagram_server.py` if you want the offline browser helper
- `log_clip.sh` and `extract_clips.sh` (from the Paper Edit → Clips download, only if you'll use it)
- Your source videos

### Step 2. Open a terminal inside that folder

1. Press **Ctrl+Alt+T**.
2. Type `cd ` (the letters c, d, and a space). Don't press Enter yet.
3. Drag your project folder from the file manager into the terminal window. It types the path for you.
4. Press **Enter**.
5. Type `ls` and press **Enter**.

✅ **You should see** the names of the files you put in the folder.
❌ **If you don't:** you're in the wrong folder. Repeat steps 2 to 5.

### Step 3. Check that ffmpeg is installed

```bash
/usr/bin/ffmpeg -version
```

✅ **You should see** a line starting `ffmpeg version`.
❌ **If you see "No such file or directory":**

```bash
sudo apt install ffmpeg
```

It asks for your password. Nothing shows as you type it. That's normal. Press **Enter** when done, then run the check again.

### Step 4. Make the script runnable (once)

```bash
chmod +x insta_ready.sh
```

Nothing is printed when it works. (If you also use Paper Edit → Clips, run `chmod +x log_clip.sh extract_clips.sh` the same way.)

---

## Part 4: Walkthrough A. Get clips into Resolve (Paper Edit → Clips)

Skip to Part 5 if you already have an edit.

1. Write down, for each clip you want: the video file, the **in** time and the **out** time, as `HH:MM:SS` (a note of "1:05" becomes `00:01:05`).
2. In the terminal, log each clip. One line per clip:

   ```bash
   ./log_clip.sh clips.csv "video1.mp4" 00:00:10 00:00:25
   ./log_clip.sh clips.csv "video1.mp4" 00:01:05 00:01:30
   ```

   Use your real file names and times. ✅ Each line prints `Logged: ...`.
3. Convert them:

   ```bash
   ./extract_clips.sh clips.csv converted --preset lb --also-hq
   ```

   ✅ **You should see** `clip(s) written` and a `converted` folder with `proxy_lb` and `dnxhr_hq` inside.
4. Open DaVinci Resolve → **Media** page → find the `converted/dnxhr_hq` folder → drag the clips into the Media Pool → build your edit.

(Prefer clicking? Open `paper_edit_csv.html` from that kit and use the form instead.)

---

## Part 5: Walkthrough B. Export from Resolve

1. In Resolve, set your timeline shape first: **File → Project Settings → Master Settings → Timeline resolution**. Use **1080 × 1920** for a Reel or Story, **1080 × 1350** for a feed portrait post.
2. Go to the **Deliver** page.
3. Choose **Custom Export** and set:

   | Setting | Choose |
   |---|---|
   | Format | **QuickTime** |
   | Video codec | **DNxHR** |
   | Type | **DNxHR HQ** |
   | Audio codec | **Linear PCM** |

4. Pick a folder and file name (for example `myedit`), click **Add to Render Queue**, then **Render All**.

✅ **You should see** `myedit.mov` in the folder you chose. Copy it into your project folder.

---

## Part 6: Walkthrough C. Make it Instagram-ready (Resolvagram)

### The easy way: the command builder

1. Double-click `resolvagram.html`. It opens in your browser.
2. Under **Your Resolve exports**, type your file name, for example `myedit.mov`.
3. Under **Picture shape**, choose **Reel or Story** (or the shape you exported).
4. Leave **With insta_ready.sh** selected.
5. Click **Copy command**.
6. Go to the terminal (still inside your project folder, see Part 3 Step 2). Paste with **Ctrl+Shift+V**, then press **Enter**.

✅ **You should see**

```
CONVERT  myedit.mov  ->  instagram_ready/myedit_instagram.mp4
  done: 12M  [video: h264,High,1080,1920,yuv420p,30/1]
Finished: 1 converted, 0 skipped, 0 failed.
```

The words to look for: `h264`, `yuv420p`. Your finished file is in the `instagram_ready` folder.

### Finish it inside the browser (offline)

This needs Python 3. Check with `python3 --version` (you should see a number like `Python 3.11.2`).

1. In the terminal, in your project folder, run `python3 resolvagram_server.py`.
2. Your browser opens the Resolvagram page. ✅ A box called **Convert here, offline** appears.
3. Type your file names, paste your project folder path into **Folder that holds your exports** (or leave it empty to use the folder you started the helper in), and press **Convert now**.
4. ✅ **You should see** progress, then `Finished OK.` Your files are in the `instagram_ready` folder.
5. To stop the helper, click the terminal and press **Ctrl+C**.

If the box doesn't appear, you opened the file by double-clicking instead of using the address the helper printed.

### The typing way

```bash
./insta_ready.sh --format reel myedit.mov
```

Several files at once:

```bash
./insta_ready.sh --format reel clip1.mov clip2.mov clip3.mov
```

### Check before you upload

Open `instagram_ready/myedit_instagram.mp4` in a normal video player (not Resolve). Confirm the picture, the sound, and the length.

---

## Part 7: Upload

The short version:

1. Go to instagram.com, click **Create** (+), choose your `_instagram.mp4`.
2. Pick a cover frame, write a caption, click **Share**.

---

## Part 8: When something goes wrong

| What you see | What it means | Fix |
|---|---|---|
| `Permission denied` | The script isn't marked runnable | `chmod +x insta_ready.sh` |
| `No such file or directory` for `./insta_ready.sh` | You're in the wrong folder, or the script isn't there | `ls`. If you don't see `insta_ready.sh`, redo Part 3 Step 2 |
| `SKIP ... (file not found)` | The name doesn't match | Run `ls` and copy the name exactly, including capitals and `.mov` |
| `no ffmpeg with libx264 + aac found` | The full ffmpeg isn't installed | `sudo apt install ffmpeg` |
| `SKIP ... (already exists)` | You already made this one | Add `--force`, or tick "Replace files that already exist" in the builder |
| Black bars on the video | The timeline shape didn't match | Re-export with the right timeline resolution, or use `--format reel` |
| Copy button does nothing | Some browsers block it for files opened from disk | Select the command in the box with your mouse and press **Ctrl+C** |

When stuck, copy the exact words the terminal printed. That text is what anyone helping you needs.

---

## Part 9: Cheat sheet

```bash
# open terminal:  Ctrl+Alt+T        go to folder:  cd (then drag folder in)
./log_clip.sh clips.csv "video.mp4" 00:00:10 00:00:25      # log a clip
./extract_clips.sh clips.csv converted --preset lb --also-hq # make DNxHR clips
./insta_ready.sh --format reel myedit.mov                    # make it Instagram-ready
```
