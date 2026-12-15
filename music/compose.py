"""Old Era Attack — The Roads of the Vale. 96 bars, 6/8, dotted quarter = 60."""

import json
from math import pi, sin
from pathlib import Path
from random import Random

OUT = Path(".tmp/score")
OUT.mkdir(exist_ok=True, parents=True)
# Root voicings around D3. V lifts the leading tone to C sharp.
CHORDS = dict(
    d=(50, 53, 57),
    b=(46, 50, 53),
    f=(41, 45, 48),
    c=(48, 52, 55),
    g=(43, 46, 50),
    a=(45, 48, 52),
    V=(45, 49, 52),
    e=(40, 43, 46),
    G=(43, 47, 50),
)
ROAD = "dbfcgdVVacbgfdgV" + "fgdcbbgVdcfgbegV" + "dbfcgdbVfgdcgbVd"
ROAD += "ddGcdaGdddGcaGdV" + "ffcbgdccfcbfbgcV" + "dgbfcdgVdbfgbaVd"
# Each cell lasts one bar. Capitals begin at C5, lowercase at C4.
# A period breathes, a dash holds the previous pitch, h = B flat, x = C sharp.
MELODIES = {
    "crown": """
    d-fa-D F--D-- C-a-gf g---.e f-gh-a a--fd- e--x-e a----.
    a-cE-D C--g-- h-a-fd g---hf a-g-fc d-f-aD H--Ag- e--x-.
    f-aC-a h--D-F A--F-D G---EC F--D-h f--hd- g--h-D e----.
    D--a-f g--e-c f-aC-F G--Dh- f-d-hf g---h- D--h-g a--ex-
    d-fa-D F--D-- A--G-F E--C-- h-a-gh a--df- h--D-F E----.
    C--a-f g-hD-F A--FD- C---ge d-gh-D F--Dh- a-gex- d-----""",
    "vale": """
    .-aD-F D--h-f a-gf-c e--g-. d---gh a---.f e-xe-a .-----
    e-a-Cg e--c-. d-fh-a g----d c-fa-g f--d-a h-a-gd e----.
    a--f-c d--g-h a--D-. C--eg- f-hD-F D--h-- g-hg-d e---.x
    d--f-a g--c-e f---aC D-h-gd h--f-d e-g-hd g---h- a---.-
    D--F-A H--F-D C--a-g e---g- h--D-h a--f-d h---f- e-----
    .-fa-C h--D-g f-d-aD C--ge- g---hd f--d-h a--gx- d-----""",
    "sea": """
    a--fed h---d- c--fa- g----. h--gah a----f e--x-- a---.-
    a-eg-a c--eg- f--dh- d--g-- a---gf f--ad- g---h- e-----
    C---a- D---h- F--D-a g--ce- d--fah D---f- g--h-d e-----
    a---D- C---g- f--a-C D--h-g f--h-d g---he d--gh- e----.
    a--fed h---d- c--faC g---ec d--gah a----f h--D-h a----.
    C--a-f g--dh- a--D-F E--C-g h--g-d f---h- e--x-- d-----""",
    "isles": """
    D-aDf- h-D-FD C-a-fc g--e-g h-Dhg- a-f-df e--axe a--.--
    C-ae-a g-ec-g f-h-Dh g-d-hd a-fC-a D--af- h-gDh- a----.
    f-aC-F D-gh-D F-Da-f e--g-C h-fDh- f--D-- g-hD-g a--ex-
    D-a-fd e-g-Cg a--C-F D-hg-d f--h-D h-g-eh D-h-gd e---.-
    F-DA-F D-h-FD C-af-C g--e-g h-Dhg- a-f-df h-fD-h e--.--
    a-CF-a h-Dg-h a-f-Da g-eC-g h-DG-D F-D-hf e-ax-e d-----""",
    "den": """
    d----- .--fd- c----- e--g-- h---g- a----- x--e-- .-----
    a--e-- g----- f--d-- g--h-- a---f- d----- h--g-- e----.
    f----- g---d- a--fd- e----- f--h-- d----- g--d-- x-----
    d---a- g---c- f--a-- h--g-- f--d-- e--h-- g---d- e-----
    d--a-- h--f-- a--c-- g---e- d--gh- a--fd- f--h-- x-----
    c--f-- d--h-- a--fd- e----- g---h- f--d-- x--e-- d-----""",
}
# The second movement opens in D Dorian (n = B natural), visits F major,
# then brings the opening call back in minor. Each row is eight bars.
LANTERNS = {
    "crown": """
    .--lad f--e-d g---ng e--dc- d-fa-- e--c-. k--ds- l----.
    d--fa- D---a- n--a-g e--g-- a-Ca-e g--dn- a--fd- e--x-.
    f----a C--af- g--e-- d-fd-j s---jd f--ad- e--dc- .-----
    a--C-F E--g-a h--a-f c---.a h--fd- g--h-D C--ag- e---x-
    d--.fa h---g- f---d- c-fa-- g--ec- d--f-a g--dj- l-----
    d-fa-D F--D-a C---af g--dh- f---d- e--c-- x--e-- d----.""",
    "vale": """
    d--ef- a--.gf g-dgn- C--ge- f--ad- e---c- d--ks- l----.
    .--lad f-ad-- g---dn C--a-g e-aC-a g--d-k d--f-e x-----
    c-fa-- g--f-c e---g- f--dj- d-g-hd a--fd- c---de g----.
    a--.C- G--ED- F--Dh- C---a- h--D-f g--dh- g--ec- e----.
    a---D- g-hD-g f--dh- a--f-c e--g-. f---d- j-dg-d e-----
    .--aD- F--Dh- a--cf- g-dg-h f--dj- c--ea- g--ex- d----.""",
    "sea": """
    a----- .--d-f g---d- e----c d---.a C--a-- n---g- a----.
    f--da- .--ef- g---n- C---g- e--ac- d--g-k d----f e-----
    a--f-- c----f g--.e- d----j s--jd- f----a g--e-- c-----
    C---a- g--e-g h---d- f----a D--h-- g---d- e--gc- x----.
    d----a g--d-- f---h- a---c- g----e f--d-- j--sd- e----.
    a--fed h---d- c--fa- g----. f---d- e----c x---e- d-----""",
    "isles": """
    d-fad- .-af-e g-nD-n C-ge-c f-ad-f e-aC-e d-gnd- a--.--
    a-dfa- D-af-D n-Dg-n C-eg-C a-ec-a g-dg-k d-fe-d x--.--
    c-faC- a--f-c e-gCe- f-dhj- d-hg-d a-fd-a g-ec-g c-----
    a-CFa- g-EC-g h-FD-h a-Cfa- f-hD-f g-Dh-g e-Cg-e a----.
    D-af-D h-gd-g f-hD-h C-af-a g-Ce-c f-aD-f d-jg-d e--x--
    d-faD- h-Df-h C-af-c g-hd-g f-dh-f e-aC-g e-xa-e d--.--""",
    "den": """
    d----. l----- k--d-- c----- .--f-- e--c-- k--s-- l----.
    d---f- a----- g--d-- e----- c--l-- k--d-- f--d-- x-----
    f----- .--c-- e----- j----- s---d- f----- e--c-- .-----
    c--f-- e----- j--d-- c----- f--d-- g----- e--c-- x----.
    d----- j---s- j----- c--f-- e----- d---f- s--j-- l-----
    d--a-- h--f-- a--c-- g---d- f--d-- e--c-- x--l-- d-----""",
}
PITCH = dict(zip("cdefgahxn", [60, 62, 64, 65, 67, 69, 70, 61, 71], strict=True))
PITCH.update({k.upper(): v + 12 for k, v in PITCH.items()})
PITCH.update(s=55, l=57, j=58, k=59)

# Each column hands the tune to a new player for eight bars.
LUTE, PIPE, WIRE, REED = "lute", "pipe", "psaltery", "reed"
CELLO, PIZZ, HARP, TIMPANI = 42, 45, 46, 47
STRINGS, SLOW_STRINGS, CHOIR, HORN, BRASS = 48, 49, 52, 60, 61
LEADS = {
    "crown": [LUTE, HORN, PIPE, REED, HORN, HORN, LUTE, PIPE, CELLO, PIPE, REED, HORN],
    "vale": [PIPE, LUTE, REED, PIPE, PIPE, STRINGS, LUTE, PIPE, LUTE, PIPE, REED, PIPE],
    "sea": [REED, HARP, PIPE, CELLO, REED, HARP, CELLO, PIPE, HARP, REED, CELLO, PIPE],
    "isles": [WIRE, PIPE, LUTE, PIPE, WIRE, PIPE, LUTE, PIPE, WIRE, PIPE, LUTE, WIRE],
    "den": [CELLO, REED, HORN, CELLO, REED, HORN, CELLO, LUTE, REED, HORN, CELLO, HORN],
}
# General MIDI program -> stereo position, level. Keep the melody separate
# from the slow string section so that releases cannot cut off held notes.
MIX = {
    PIZZ: (23, 62),
    HARP: (-29, 70),
    TIMPANI: (-5, 85),
    STRINGS: (-18, 49),
    SLOW_STRINGS: (15, 49),
    CHOIR: (13, 40),
    HORN: (6, 47),
    CELLO: (-12, 45),
    BRASS: (20, 33),
}
PAN = {
    LUTE: -24,
    WIRE: 19,
    PIPE: 4,
    REED: -10,
    "dum": -8,
    "tak": 19,
    "seeds": -39,
    "bell": -18,
}
TRACKS = [*MELODIES, "stillwater", "pursuit", "siege"]
STEP = 14700  # one eighth note at 44.1 kHz


def phrase(name, bar, cell):
    assert len(cell) == 6 and set(cell) <= set(PITCH) | set(".-"), (name, bar, cell)
    for i, key in enumerate(cell):
        if key in ".-":
            continue
        length = 1
        while i + length < 6 and cell[i + length] == "-":
            length += 1
        yield i, key, length


def melody(note, name, bar, cell):
    lead = LEADS[name][bar // 8]
    for i, key, length in phrase(name, bar, cell):
        pitch = PITCH[key] - (12 if name == "den" or lead in (HORN, CELLO) else 0)
        strength = 82 if i in (0, 3) else 73
        if bar % 8 in (3, 7) and i >= 3:
            strength -= 7
        if lead == WIRE:
            strength -= 6
        # Let the picked notes ring across one another. The wind players
        # take a small breath before each cadence.
        if lead in (LUTE, WIRE, HARP):
            note(lead, i, length + 2.3, pitch, strength + 13)
        else:
            breath = 0.42 if bar % 4 == 3 and i + length == 6 else 0.07
            # A short upper neighbour leads back to the main note.
            if lead == PIPE and length >= 3 and bar % 4 == 1 and i == 0:
                step = (
                    1
                    if key.lower() == "e" or (key.lower() == "a" and bar // 16 != 3)
                    else 2
                )
                note(PIPE, i, 0.29, pitch + step, strength - 13)
                note(PIPE, i + 0.23, length - breath - 0.23, pitch, strength)
            else:
                note(lead, i, length - breath, pitch, strength)
        if name == "crown" and bar // 8 in (4, 11) and i in (0, 3):
            note(STRINGS, i, length - 0.09, pitch + 12, 62)
        if name == "isles" and bar % 4 == 0 and i == 0:
            note(HARP, i, 3, pitch + 12, 66)


def landscape(note, name, bar, chord):
    root, third, fifth = CHORDS[chord]
    bass = root - 12 if root >= 45 else root
    lead = LEADS[name][bar // 8]
    wide = bar // 8 in (2, 4, 5, 9, 11)
    # Keep some open fifths at the start of the second movement.
    bare = 48 <= bar < 56 or name == "crown" and bar < 4
    note(SLOW_STRINGS, 0, 5.92, bass, 63 if not bare else 54)
    note(SLOW_STRINGS, 0.06, 5.79, fifth, 56 if wide else 50)
    if not bare:
        note(SLOW_STRINGS, 0.11, 5.7, third + 12, 52 if wide else 45)
    if name == "crown" and bar < 8:
        # The horn answers the first four notes of the title on the lute.
        if bar in (1, 3, 5, 7):
            note(HORN, 0, 2.8, third, 61)
            note(HORN, 3, 2.7, fifth, 56)
        if bar in (0, 4):
            note(WIRE, 5, 5, root + 24, 46)
    if name == "den":
        note(CHOIR, 0, 5.87, third + 12, 60)
        if wide:
            note(CHOIR, 0.19, 5.61, fifth + 12, 54)
        if bar % 2 == 0 or wide:
            note(TIMPANI, 0, 2, bass, 66)
        if bar % 4 == 3:
            note("dum", 3, 3, 38, 62)
            note("dum", 5, 3, 43, 48)
        if bar % 8 == 7:
            note(CHOIR, 3, 2.8, root + 12, 46)
        if bar % 4 in (1, 2):
            note(WIRE, 3, 6, fifth + 12, 52)
            note(WIRE, 5, 5, root + 12, 43)
        return

    # The sea rocks between bass and fifth. On the islands the bass
    # dances against the melody, leaving the last beat of the phrase free.
    if name == "sea":
        note(HARP if lead != HARP else LUTE, 0, 4, root, 71)
        note(HARP if lead != HARP else LUTE, 3, 4, fifth, 63)
        if bar % 4 != 3:
            note(WIRE, 2, 5, third + 12, 53)
            note(WIRE, 4, 5, root + 12, 49)
        if lead == HARP and bar % 4 in (1, 3):
            note(REED, 1, 2.8, fifth + 12, 58)
            note(REED, 4, 1.9, third + 12, 49)
    elif name == "isles":
        for beat, p in [(0, root), (2, fifth), (3, third), (5, fifth)]:
            if beat and bar % 4 == 3:
                continue
            note(PIZZ, beat, 0.85, p, 83 if beat % 3 == 0 else 67)
        if lead != LUTE:
            note(LUTE, 0, 3.2, root, 74)
            note(LUTE, 3, 2.7, fifth, 62)
    else:
        hand = HARP if lead == LUTE else LUTE
        chord_tones = [root, fifth, third + 12, root + 12, fifth + 12]
        patterns = ["0.231.", "0.13.2", "01234.", "0.2..."]
        pattern = patterns[bar % 4]
        for i, digit in enumerate(pattern):
            if digit == "." or (bare and i not in (0, 3)):
                continue
            note(hand, i, 3.4, chord_tones[int(digit)], 69 if i % 3 == 0 else 57)
        if bar % 4 == 3:
            note(WIRE, 3, 5, fifth + 12, 58)
            note(WIRE, 4, 4, third + 12, 52)
            note(WIRE, 5, 4, root + 12, 49)
    # A quiet answer beneath the end of the mainland phrases.
    if name == "vale" and lead != PIPE and bar % 8 in (6, 7):
        note(PIPE, 0, 2.98, fifth + 12, 60)
        note(PIPE, 3, 2.35, third + 12, 54)
    if wide and name in ("crown", "vale") and lead != CELLO:
        note(CELLO, 0, 2.78, root, 56)
        note(CELLO, 3, 2.72, fifth if bar % 2 == 0 else third, 51)
    if name == "crown" and bar // 8 in (1, 4, 5, 11):
        note(CHOIR, 0, 5.85, root + 12, 48)
    # A faint hand rhythm only on land. Leave space for the battle layers.
    if (name == "isles" and bar % 8 < 7) or (wide and name in ("vale", "crown")):
        note("dum", 0, 3, 41, 62)
        note("tak", 3, 2, 54, 48)
        if bar % 4 != 3:
            note("seeds", 2, 0.42, 60, 37)
            if bar % 2:
                note("seeds", 5, 0.33, 60, 32)


# Stillwater. A bell call and a quiet answer, with entire measures left open
# between them. Different portions surface on successive long stays.
CALLS = """
.----- .--a-- C----a g----- .----- .--f-d e----- .-----
.----- e--g-- f----- .----- .--a-- d---a- h----- a----.
a----- .----- .--f-- e--g-- f----- .----- d---h- a-----
.----- e--c-- f----- .--g-- f---d- .----- .--d-- e----.
d---a- h----- .----- g----- .--h-- a--f-- .----- e-----
.----- .--d-- f---a- g----- .----- f---d- x----- d----.
.----- .--f-- g----- e--c-- d----- .----- k--s-- l-----
.----- f--a-- n----g .----- e----- .--d-- f--e-- x----.
a----- .----- .--g-- f---d- .----- d--f-- e----- .-----
.----- .--g-- h---f- a----- .----- g---d- e----- .-----
d----- .--g-- f--d-- .----- e----- .--f-- d----- e-----
.----- .--h-- a---f- g----- .----- e--c-- x----- d----.
""".split()


def stillwater(note, bar, chord):
    root, third, fifth = CHORDS[chord]
    bass = root - 12 if root >= 45 else root
    note(SLOW_STRINGS, 0, 5.94, bass, 52)
    note(SLOW_STRINGS, 0.18, 5.75, fifth, 43)
    if bar % 8 in (1, 2, 5):
        note(CHOIR, 0.28, 5.4, third + 12, 37)
    voice = [PIPE, LUTE, REED, HARP][bar // 8 % 4]
    if bar % 4 in (0, 2):
        hand = LUTE if voice == HARP else HARP
        note(hand, 0, 5.8, root + 12, 61)
        note(hand, 2.1, 5.8, fifth + 12, 52)
    if bar % 8 == 0:
        note("bell", 0.06, 12, root + 24, 60)
    if bar % 8 in (3, 7):
        note(WIRE, 3, 5, third + 12, 47)
        note(WIRE, 5, 4, fifth + 12, 41)
    for i, key, length in phrase("stillwater", bar, CALLS[bar]):
        if voice in (PIPE, REED):
            note(voice, i, length - 0.24, PITCH[key], 57 if i == 0 else 51)
        else:
            note(voice, i, length + 2, PITCH[key], 67 if i == 0 else 59)


def battle(note, name, bar, chord):
    root, third, fifth = CHORDS[chord]
    bass = root - 12 if root >= 45 else root
    if name == "pursuit":
        figures = ["012.13", "0.2312", "013231", "0.1.2."]
        for i, digit in enumerate(figures[bar % 4]):
            if digit == ".":
                continue
            p = [root, fifth, root + 12, third + 12][int(digit)]
            note(STRINGS, i, 0.76, p, 87 if i % 3 == 0 else 71)
            note(LUTE, i, 1.45, p, 76 if i % 3 == 0 else 59)
        note(TIMPANI, 0, 1.9, bass, 78)
        note("dum", 0, 3, 38, 87)
        note("tak", 3, 2, 52, 68)
        if bar % 2:
            note("dum", 2, 3, 43, 66)
            note("tak", 5, 2, 50, 57)
        if bar % 8 in (4, 5, 6):
            note(HORN, 0, 2.36, root + 12, 74)
            note(HORN, 3, 1.8, fifth + 12, 68)
        return
    # Two hands trade accents, shifting from two groups of three to three
    # pairs before the cadence. Bring the brass in as calls with real rests.
    rhythms = ["D..t..D...t.", "D...t.D..td.", "D..tD..tD.t.", "D...D...D.tt"]
    for i, stroke in enumerate(rhythms[bar % 4]):
        if stroke == ".":
            continue
        if stroke == "t":
            note("tak", i / 2, 1.9, 55, 78 if i % 2 == 0 else 61)
        else:
            note("dum", i / 2, 3, 36 if i == 0 else 41, 103 if stroke == "D" else 64)
    for i in (1, 2, 4, 5) if bar % 2 else (2, 5):
        note("seeds", i, 0.42, 60, 50)
    if bar % 4 == 3:
        note(TIMPANI, 0, 2.5, bass, 79)
        note(TIMPANI, 4, 1.3, bass + 7, 72)
    if bar % 4 != 2:
        for p in (root, fifth):
            note(BRASS, 0, 2.2 if bar % 4 == 3 else 1.24, p + 12, 82)
            if bar % 4 == 1:
                note(BRASS, 3, 1.8, p + 12, 72)
    if bar % 8 >= 4:
        note(CHOIR, 0, 5.87, root + 12, 78)
        note(CHOIR, 0.1, 5.7, fifth + 12, 71)
    for i in range(12):
        if i in (5, 11) or bar % 4 == 3 and i >= 8:
            continue
        note(
            STRINGS,
            i * 0.5,
            0.4,
            [root, fifth, root + 12, third + 12, fifth, root][i % 6] + 12,
            79 if i % 3 == 0 else 65,
        )


def compose(name):
    rng = Random(name)
    orchestra = []
    releases = {}
    acoustic = []

    def note(part, beat, length, pitch, velocity):
        frame = max(0, round((bar * 6 + beat) * STEP) + rng.randint(-325, 325))
        strength = min(120, round(velocity * expression) + rng.randint(-3, 3))
        duration = round(length * STEP)
        if part in PAN:
            acoustic.append([frame, part, duration, pitch, strength, PAN[part]])
        else:
            pan, gain = MIX[part]
            # A repeated harp key must release before its next attack.
            previous = releases.get((part, pitch))
            if previous and previous[0] >= frame:
                previous[0] = frame - 1
            release = [frame + duration, part, pitch, 0, pan, gain]
            releases[part, pitch] = release
            orchestra.append([frame, part, pitch, strength, pan, gain])
            orchestra.append(release)

    assert len(CALLS) == len(ROAD) == 96
    if name in MELODIES:
        cells = MELODIES[name].split() + LANTERNS[name].split()
        assert len(cells) == len(ROAD)
    for bar, chord in enumerate(ROAD):
        expression = (
            0.92
            + 0.1 * sin(pi * (bar % 8) / 8)
            + [0, -0.025, 0.035, -0.05, 0, 0.04][bar // 16]
        )
        if name in MELODIES:
            melody(note, name, bar, cells[bar])
            landscape(note, name, bar, chord)
        elif name == "stillwater":
            stillwater(note, bar, chord)
        else:
            battle(note, name, bar, chord)
    (OUT / (name + ".notes")).write_text(
        "".join(" ".join(map(str, e)) + "\n" for e in sorted(orchestra))
    )
    (OUT / (name + ".json")).write_text(json.dumps(acoustic))


if __name__ == "__main__":
    for track in TRACKS:
        compose(track)
