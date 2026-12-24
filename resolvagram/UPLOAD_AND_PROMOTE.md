# Upload and promote

## Part 1: Before you upload

Run your Resolve export through the converter, then check the result:

```bash
./insta_ready.sh --format reel myedit.mov
ffprobe -v error -show_entries stream=codec_name,pix_fmt,width,height,r_frame_rate,sample_rate,channels \
        -of default=noprint_wrappers=1 instagram_ready/myedit_instagram.mp4
```

You want `codec_name=h264`, `pix_fmt=yuv420p`, `codec_name=aac`, `sample_rate=44100`, `channels=2`.

Play the file once in a normal player (not Resolve) and confirm picture, sound and length.

### Specs at a glance

These come from Instagram's help page and 2026 creator guides. Platforms change limits often and guides disagree on some numbers, so confirm against Instagram's current help pages if a file is borderline.

| Item | What to use |
|---|---|
| Container / codec | MP4, H.264 video, AAC audio (what the script makes) |
| Reels shape | 9:16, 1080 × 1920 recommended; Instagram accepts ratios from 1.91:1 to 9:16 |
| Minimum | 720 px resolution; 30 fps |
| File size | Commonly cited cap is 4 GB; a typical 1080p Reel is a few dozen MB |
| Length | Guides vary (3 minutes is widely cited for standard Reels; longer can be allowed but is reported as less likely to reach new audiences). Check what the uploader shows you |
| Feed video | 4:5 (1080 × 1350) uses the most screen; use `--format portrait` |

---

## Part 2: Upload to Instagram

### From a computer (web)

1. Go to instagram.com and log in.
2. Click **Create** (the + in the left menu).
3. Choose the post/Reel option and select your `_instagram.mp4` file (or drag it in).
4. Let it finish processing, then use the crop control to choose the shape (original, 1:1, 4:5, 9:16) if it is offered.
5. Pick a cover frame (thumbnail). Choose a frame with readable text or a clear subject.
6. Add your caption, location, and tags. Turn on captions/alt text if offered.
7. Choose audience and sharing options, then click **Share**.

Menu names move around between app updates. If a step looks different, look for the Create (+) button and follow the prompts.

### From your phone

1. Move the MP4 to your phone (cloud drive, USB cable, or `kdeconnect`/`adb push`).
2. Open Instagram, tap **+**, and pick **Reel** or **Post**.
3. Select the video, trim if needed, add a cover, caption, and share.

### If the upload fails

| What happens | Try |
|---|---|
| Rejected or "unsupported" | Run the file through `insta_ready.sh` again, then verify with the `ffprobe` command above |
| Stuck processing | Re-encode with a higher CRF number (`--crf 23`) for a smaller file, then retry |
| Black bars | Set Resolve's timeline to 1080 × 1920 and re-export, or use `--format reel` |
| Audio missing | Confirm the Resolve export used Linear PCM, not "no audio" |

---

## Part 3: Promote the project on Instagram

The story is visual and short: *"Resolve on Linux can't export for Instagram. Here's the one-command fix."*

**Reel ideas (15 to 30 seconds each)**

1. **The problem to fix:** screen-record the Instagram uploader rejecting a Resolve export, cut to the terminal, run `./insta_ready.sh`, show the upload working.
2. **Before / after:** file size and codec of the raw export vs the converted file, shown on screen.
3. **One command:** text on screen with the single ffmpeg line, voiceover explaining each flag in one sentence.
4. **Workflow in 30 seconds:** paper edit → Resolve → export → script → Instagram, a speed-run with captions.
5. **Mistake of the week:** the stripped-ffmpeg-on-PATH trap, and how the script detects it.

**Carousel ideas**

- Slide 1: "Resolve Free on Linux can't export for Instagram."
- Slide 2: What breaks (codec, pixel format, audio).
- Slide 3: The command.
- Slide 4: Before and after numbers.
- Slide 5: "Link in bio" with the GitHub repo.

**Habits that help**

- Put the GitHub link (github.com/el-jefe88/resolvagram) in your **bio**, since links in captions aren't clickable. Say "link in bio" in the caption.
- Start with the hook in the first second and in on-screen text; many people watch muted.
- Post the finished Reel you made with the workflow as proof, not only the tool.
- Reply to every early comment; ask one concrete question ("What's your export pain on Linux?").
- Use a small set of relevant hashtags (for example #davinciresolve #linuxcreators #opensource #videoediting #ffmpeg) rather than a wall of them.

**Sample caption**

> DaVinci Resolve Free on Linux can't export H.264 or AAC, so Instagram says no. One command fixes it: export DNxHR from Resolve, run my script, upload. Free and open source. Link in bio. What would you automate next?

---

## Part 4: Promote the project on LinkedIn

LinkedIn is the place for the *build story* and for people who hire or collaborate. Lead with the problem and what you learned, not the tool name.

**Post ideas**

1. **The build story:** "I hit a wall: Resolve on Linux can't export for Instagram. Here's what I learned about codecs, pixel formats and PATH order, and the small tool I built."
2. **Lessons post:** three things you learned (two ffmpeg binaries, why `yuv420p`, why `+faststart`).
3. **Workflow post:** the full chain from paper edit to upload, with a screenshot of the repo and the terminal.
4. **Document carousel:** upload a PDF (problem, fix, command, results). Document posts are easy to skim.
5. **Short demo video:** 30 to 60 seconds, subtitles on, uploaded natively.

**Practical notes**

- Upload videos **natively** (the file itself) rather than pasting a YouTube link; check LinkedIn's current video limits and use MP4/H.264, which is the safe choice. A ProRes master may upload but fail to process, which is the same class of problem this tool solves.
- Put the repo link (github.com/el-jefe88/resolvagram) in the **first comment** or the post body, and tag the tools you use (DaVinci Resolve, FFmpeg) where it fits.
- Add the repo to your **Featured** section and the project to your profile's **Projects**.
- Post a follow-up a week later with a result: a time saved, a bug fixed, a reader's improvement.

**Sample post**

> Resolve Free on Linux can't encode H.264 or AAC. Instagram's uploader won't take what it exports.
>
> So I wrote a small script that turns a Resolve DNxHR export into an Instagram-ready MP4: H.264 High, 8-bit yuv420p, AAC stereo, faststart. It also detects the classic Linux trap where a stripped ffmpeg shadows the full one.
>
> It's free and on GitHub. I built it as part of a terminal-first workflow for mobile video producers: paper edit, DNxHR clips, edit in Resolve, publish.
>
> What would you want it to do next?
>
> Repo in the first comment.

---

## Part 5: A simple posting plan

| When | Where | What |
|---|---|---|
| Day 1 | GitHub | Publish the repo with the README |
| Day 1 | LinkedIn | Build-story post, repo link in first comment |
| Day 2 | Instagram | Reel 1: problem → one-command fix |
| Day 4 | Instagram | Carousel: what breaks and the command |
| Day 7 | LinkedIn | Lessons post with a result or reader feedback |
| Day 10 | Instagram | Reel: the finished piece you made with the workflow |

Track what people ask in the comments and turn the top questions into the next post and the next script option.
