# Abyssal Sovereign — Google Flow (Lyria) Soundtrack Prompt Pack

This guide provides curated prompts for generating **Abyssal Sovereign**'s 16 liturgical soundtrack themes in **Google Flow** (powered by Lyria), plus one-command seamless-loop mastering and asset import via [`tools/import_soundtrack.py`](../tools/import_soundtrack.py).

---

## Global Sonic Identity

- **Palette & Ensemble:** Dark occult-medieval Gnostic liturgy beneath *Terra Tenebrae* — cathedral pipe organ, bowed cello and contrabass, muted low brass drones, distant haunting wordless choir, solemn bronze church bells, and deep ritual frame percussion.
- **Explicit Negative Cues (include or enforce on every prompt):**
  `no pop or rock drums, no electric guitar, no modern EDM synth leads, no spoken English lyrics, instrumental and wordless liturgical vocals only`
- **Target File Format:** Export **WAV** (preferred) or **MP3** from Google Flow.
- **Staging Folder:** Save downloaded files as `staging/flow_music/<context_id>.wav` (or `.mp3`), or pass arbitrary downloaded paths directly via `--track <context_id>=/path/to/file`.

---

## Phase 1 — Core 5 Tracks (Generate First to Lock the Vibe)

### 1. `main_title` — *Litany of the Unwritten Door*
- **Mode / Key:** D Phrygian · **BPM:** 68 · **Loop:** Yes (`loop: true`) · **Target:** `staging/flow_music/main_title.wav`
- **Flow Prompt:**
  > Dark occult-medieval liturgical theme in D Phrygian, 68 BPM, slow solemn cathedral pipe organ pedal drone, deep bowed solo cello melody, haunting distant wordless mixed choir hums, sparse bronze tolling bell, subterranean stone cathedral reverb, ominous and sacred atmosphere, seamless ambient pacing, instrumental and wordless vocals only, no pop or rock drums, no electric guitar, no modern EDM synth leads, no spoken lyrics.

### 2. `boss_encounters` — *Adversary at the Seal*
- **Mode / Key:** D Diminished / D Phrygian · **BPM:** 118 · **Loop:** Yes (`loop: true`) · **Target:** `staging/flow_music/boss_encounters.wav`
- **Flow Prompt:**
  > Tense dark liturgical boss battle music in D Phrygian and diminished mode, 118 BPM, driving ritual frame drums and muffled war timpani, aggressive ostinato low strings and contrabass, thunderous pipe organ chords, fierce muted brass swells, dramatic wordless choir chants, cavernous stone acoustics, relentless occult combat energy, instrumental and wordless vocals only, no rock drumkit, no electric guitar, no EDM drops, no spoken lyrics.

### 3. `sanctuaries` — *Rest Beneath the Watchful Candle*
- **Mode / Key:** F Dorian · **BPM:** 58 · **Loop:** Yes (`loop: true`) · **Target:** `staging/flow_music/sanctuaries.wav`
- **Flow Prompt:**
  > Quiet contemplative sanctuary vigil in F Dorian, 58 BPM, warm soft positive organ sustains, gentle bowed viola and cello harmonics, delicate antique harp arpeggios, hushed distant wordless alto choir breath, candlelit stone chapel acoustics, fragile respite and solemn peace without cheerfulness, instrumental and wordless vocals only, no percussion, no modern synths, no electric guitar, no spoken lyrics.

### 4. `sphere_moon` — *Nocturne of the Ossuary Warrens*
- **Mode / Key:** A Aeolian · **BPM:** 64 · **Loop:** Yes (`loop: true`) · **Target:** `staging/flow_music/sphere_moon.wav`
- **Flow Prompt:**
  > Brooding subterranean dungeon exploration music in A Aeolian, 64 BPM, cold hollow pipe organ flutes, sparse bowed cello and contrabass pizzicato, eerie metallic chime echoes, faint ghostly wordless soprano whispers in deep cavern reverb, austere ossuary atmosphere, steady looping tension, instrumental and wordless vocals only, no heavy drumbeat, no electric guitar, no bright pop synths, no spoken lyrics.

### 5. `sphere_saturn` — *Threshold of the Sealed Stair*
- **Mode / Key:** B Double Harmonic · **BPM:** 72 · **Loop:** Yes (`loop: true`) · **Target:** `staging/flow_music/sphere_saturn.wav`
- **Flow Prompt:**
  > Climax descent abyssal liturgy in B Double Harmonic minor, 72 BPM, massive subterranean pipe organ bass, dissonant high strings tremolo, solemn deep brass horn blasts, tragic wordless cathedral choir polyphony, slow heavy ritual bell strikes, awe-inspiring cosmic dread and finality, instrumental and wordless vocals only, no rock drums, no electric guitar, no EDM synths, no spoken lyrics.

---

## Phase 2 — Remaining 11 Contexts

### 6. `character_creation` — *Vigil of the Eight Origins*
- **Mode / Key:** C Dorian · **BPM:** 62 · **Loop:** Yes (`loop: true`) · **Target:** `staging/flow_music/character_creation.wav`
- **Flow Prompt:**
  > Mysterious meditative character creation theme in C Dorian, 62 BPM, soft reed organ drones, measured bowed cello motif, subtle lute and frame harp notes, distant solemn wordless choir pads, ancient parchment scriptorium atmosphere, instrumental and wordless vocals only, no drumkit, no electric guitar, no modern synth leads, no spoken lyrics.

### 7. `sphere_mercury` — *Canon of the Tithe Vaults*
- **Mode / Key:** E Phrygian · **BPM:** 76 · **Loop:** Yes (`loop: true`) · **Target:** `staging/flow_music/sphere_mercury.wav`
- **Flow Prompt:**
  > Austere mechanical-liturgical dungeon theme in E Phrygian, 76 BPM, rhythmic muted strings ostinato, dry harpsichord and positive organ counterpoint, subtle iron clockwork and bronze chime accents, cold calculating vault atmosphere, instrumental and wordless vocals only, no pop drums, no electric guitar, no EDM synths, no spoken lyrics.

### 8. `sphere_venus` — *Choir of Tarnished Velvet*
- **Mode / Key:** F# Harmonic Minor · **BPM:** 66 · **Loop:** Yes (`loop: true`) · **Target:** `staging/flow_music/sphere_venus.wav`
- **Flow Prompt:**
  > Decadent gothic cathedral theme in F-sharp Harmonic Minor, 66 BPM, lush melancholic string ensemble, resonant baroque pipe organ, haunting wordless female choir harmonies, gilded reverberant sanctuary acoustics, tragic beauty beneath decay, instrumental and wordless vocals only, no modern drums, no electric guitar, no EDM synths, no spoken lyrics.

### 9. `sphere_sun` — *Hymn of the False Dawn*
- **Mode / Key:** D Lydian Dominant · **BPM:** 74 · **Loop:** Yes (`loop: true`) · **Target:** `staging/flow_music/sphere_sun.wav`
- **Flow Prompt:**
  > Blinding golden-occult hymn in D Lydian Dominant, 74 BPM, radiant yet unsettling brass chorales, bright upper pipe organ mixtures over dark pedal bass, shimmering bowed cymbal swells, awe-struck wordless choir, eerie counterfeit sunlight atmosphere, instrumental and wordless vocals only, no rock drums, no electric guitar, no pop synths, no spoken lyrics.

### 10. `sphere_mars` — *Forge-Dirge of the Scriptorium*
- **Mode / Key:** C# Locrian · **BPM:** 88 · **Loop:** Yes (`loop: true`) · **Target:** `staging/flow_music/sphere_mars.wav`
- **Flow Prompt:**
  > Oppressive iron-scriptorium war dirge in C-sharp Locrian, 88 BPM, heavy distant anvil and ritual taiko strikes, grinding low cellos and contrabasses, harsh muted trombones, stern pipe organ reeds, grim iron-law atmosphere, instrumental and wordless vocals only, no modern rock kit, no electric guitar, no EDM leads, no spoken lyrics.

### 11. `sphere_jupiter` — *Decree of the Porphyry Hall*
- **Mode / Key:** G Minor · **BPM:** 70 · **Loop:** Yes (`loop: true`) · **Target:** `staging/flow_music/sphere_jupiter.wav`
- **Flow Prompt:**
  > Imperial gothic court theme in G Minor, 70 BPM, stately low brass fanfare motifs, rich cathedral pipe organ, measured string quartet and contrabass progression, solemn wordless bass-baritone choir, austere porphyry throne room reverb, instrumental and wordless vocals only, no pop drums, no electric guitar, no modern synths, no spoken lyrics.

### 12. `ending_serpents_way` — *Canticle of the Serpent's Seam*
- **Mode / Key:** E Minor · **BPM:** 64 · **Loop:** No (`loop: false`) · **Target:** `staging/flow_music/ending_serpents_way.wav`
- **Flow Prompt:**
  > Enigmatic bittersweet epilogue in E Minor, 64 BPM, sinuous solo cello and bass flute duet, shimmering organ harmonics, eerie wordless choir resolution fading into quiet subterranean wind, unsealed boundary atmosphere, instrumental and wordless vocals only, no drums, no electric guitar, no spoken lyrics.

### 13. `ending_way_of_return` — *Processional of Return*
- **Mode / Key:** C Dorian · **BPM:** 68 · **Loop:** No (`loop: false`) · **Target:** `staging/flow_music/ending_way_of_return.wav`
- **Flow Prompt:**
  > Dignified penitent ending processional in C Dorian, 68 BPM, warm cathedral strings and soft French horns, gentle pipe organ chorale, serene wordless choir resolving with quiet humility and grave peace, instrumental and wordless vocals only, no pop drums, no electric guitar, no spoken lyrics.

### 14. `ending_unwritten_door` — *Beyond the Unwritten Door*
- **Mode / Key:** D Phrygian · **BPM:** 60 · **Loop:** No (`loop: false`) · **Target:** `staging/flow_music/ending_unwritten_door.wav`
- **Flow Prompt:**
  > Transcendent dark-liturgical finale in D Phrygian, 60 BPM, expansive pipe organ and soaring strings, crystalline bell overtones, ethereal wordless choir dissolving into vast open silence, mysterious liberation beyond the seal, instrumental and wordless vocals only, no rock drums, no electric guitar, no spoken lyrics.

### 15. `ending_apotheosis` — *Coronation by Decree*
- **Mode / Key:** B Phrygian Dominant · **BPM:** 78 · **Loop:** No (`loop: false`) · **Target:** `staging/flow_music/ending_apotheosis.wav`
- **Flow Prompt:**
  > Terrible majestic coronation finale in B Phrygian Dominant, 78 BPM, monumental full pipe organ, thunderous brass and low strings, towering wordless cathedral choir, final resonant bronze bell cadence, severe sovereign triumph, instrumental and wordless vocals only, no rock drumkit, no electric guitar, no spoken lyrics.

### 16. `death_named_losses` — *Lament of the Catalogued Dead*
- **Mode / Key:** A Minor · **BPM:** 54 · **Loop:** No (`loop: false`) · **Target:** `staging/flow_music/death_named_losses.wav`
- **Flow Prompt:**
  > Funereal medieval requiem lament in A Minor, 54 BPM, grieving solo cello over faint organ pedal, single distant bell toll, fragile descending wordless choir sigh fading to silence, solemn archive of loss, instrumental and wordless vocals only, no drums, no electric guitar, no spoken lyrics.

---

## Importing & Mastering into the Game

Once downloaded from Google Flow into `staging/flow_music/` (or anywhere else), run:

```sh
# Import all matched files in staging/flow_music/
python3 tools/import_soundtrack.py

# Or import specific downloaded files directly
python3 tools/import_soundtrack.py \
  --track main_title=~/Downloads/main_title.wav \
  --track boss_encounters=~/Downloads/boss_encounters.wav

# Verify audio tests and asset provenance
./tools/test.sh test_m8_audio
./tools/test.sh test_m8_assets
```

`import_soundtrack.py` decodes any WAV/MP3/FLAC/M4A/OGG to `44.1 kHz` stereo, trims leading/trailing dead air, applies a `3.0s` equal-power tail-to-head loop crossfade on looping stems (or smooth fade-in/out on ending/death cues), masters to `-19.0 dBFS` active RMS with `-3.0 dBFS` peak ceiling (`libvorbis -q:a 5`), and updates `content/presentation/soundtrack_manifest.json` + `content/presentation/asset_provenance.json` only for the imported tracks.
