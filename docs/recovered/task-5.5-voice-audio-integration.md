# Task 5.5 (New) — Voice Audio Integration

*Not part of the original 24-task plan — added scope for demo voice acting.*

## Instructions for Claude Code

```
Add voice audio playback to the dialogue system. Specifically:

1. Add an AudioStreamPlayer node to DialogueBox.tscn (or DialogueManager, whichever
   fits the existing structure better — use your judgment).

2. Update the dialogue JSON format to support an optional "audio" field per line,
   e.g.:
   {
     "speaker": "Knox",
     "text": "Calloway thinks they're untouchable. That ends now.",
     "audio": "res://assets/audio/voice/knox_intro_01.ogg"
   }

3. Update DialogueManager.gd so that when a line displays, if an "audio" field is
   present, it plays that audio file through the AudioStreamPlayer. If the "audio"
   field is missing or the file doesn't exist, the line should still display as
   text-only with no error — don't break existing text-only dialogue.

4. Create the folder assets/audio/voice/ if it doesn't already exist, so voice
   files have a home.

5. Update demo_intro.json to include "audio" fields pointing to placeholder
   filenames (they don't need to exist yet — I'll add the real files after
   generating them). Use this naming pattern: {speaker}_{scene}_{line_number}.ogg
   (e.g. knox_intro_01.ogg, knox_intro_02.ogg, reyes_intro_01.ogg).

Verify: run the project headless — it should boot with no errors even though the
audio files referenced don't exist yet (missing audio should fail silently, not
crash the game).
```

## After Claude Code builds this

1. Generate the actual voice lines (ElevenLabs recommended — v3 model for
   emotional delivery, using inline tags like [tense] or [quiet anger] for
   dramatic lines)
2. Export each line as .ogg
3. Drop the files into `assets/audio/voice/` matching the filenames used in
   the JSON
4. Press Play in Godot and confirm the lines actually play back correctly
