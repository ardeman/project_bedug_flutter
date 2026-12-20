#!/usr/bin/env python3
"""Bundles recitation audio for duas, dzikir and the Asmaul Husna.

Writes assets/content/recitation.json and the matching clips under
assets/content/recitation/. Sources:

  OpenDua  Hisnul Muslim recitations by Muhammad Jumah, CC BY 4.0
  Quran    items whose reference is a surah range play through murattal
  Commons  the 99 names, CC BY-SA 4.0, converted to AAC

A clip is attached only when the Arabic matches closely, or when a short
playlist of OpenDua clips together matches the bundled text. Items with no
licensed match stay without audio; the transliteration is still shown.

Run from the repository root:

  python3 scripts/build_recitation_audio.py
"""

from __future__ import annotations

import json
import pathlib
import re
import subprocess
import unicodedata
import urllib.request

ROOT = pathlib.Path(".")
OUT = ROOT / "assets/content/recitation"
MAP = ROOT / "assets/content/recitation.json"
CATALOGUE = "https://opendua.org/v0.0.5/catalogue.json"
UA = "BedugRecitationBuild/1.0 (https://bedug.ardeman.com)"

ARABIC_MARKS = re.compile(r"[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED]")

# Playlists whose clips together are the bundled text.
PLAYLISTS = {
    # After wudu: the shahada, then the tawbah and purification line.
    "dua:wudu:0": ["dua-000013", "dua-000014"],
    # After prayer: the tahlil, then "Allahumma la mani'a".
    "dzikir:after_prayer:2": ["dua-000069", "dua-000070"],
}

# Whole short surahs named without ayah numbers.
WHOLE_SURAH = {
    "al-fatihah": (1, 1, 7),
    "al-ikhlas": (112, 1, 4),
    "al-falaq": (113, 1, 5),
    "an-nas": (114, 1, 6),
}

SURAH_ALIASES = {
    "al-baqarah": 2,
    "ali 'imran": 3,
    "al-isra'": 17,
    "taha": 20,
    "thaha": 20,
    "al-mu'minun": 23,
    "ar-rum": 30,
    "ghafir": 40,
    "al-hasyr": 59,
    "ash-shaffat": 37,
    "az-zalzalah": 99,
    "al-kafirun": 109,
    "an-nasr": 110,
    "az-zukhruf": 43,
    "al-fatihah": 1,
    "al-ikhlas": 112,
    "al-falaq": 113,
    "an-nas": 114,
}


def fetch(url: str) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=90) as response:
        return response.read()


def tokens(text: str) -> list[str]:
    # OpenDua marks optional openings in brackets and asides in doubled parentheses.
    text = re.sub(r"\[.*?\]|\(\(.*?\)\)", " ", text)
    text = unicodedata.normalize("NFKC", text).replace("\u0640", "")
    for src, dst in (
        ("أ", "ا"),
        ("إ", "ا"),
        ("آ", "ا"),
        ("ٱ", "ا"),
        ("ى", "ي"),
        ("ة", "ه"),
        ("ؤ", "و"),
        ("ئ", "ي"),
    ):
        text = text.replace(src, dst)
    text = ARABIC_MARKS.sub("", text)
    text = re.sub(r"[^\u0621-\u064A\s]+", " ", text)
    return [part for part in text.split() if part]


def similar(a: str, b: str) -> float:
    left, right = set(tokens(a)), set(tokens(b))
    if not left or not right:
        return 0.0
    return len(left & right) / len(left | right)


def coverage(a: str, b: str) -> float:
    left, right = set(tokens(a)), set(tokens(b))
    if not left:
        return 0.0
    return len(left & right) / len(left)


def load_json(path: str):
    return json.loads((ROOT / path).read_text(encoding="utf-8"))


def bedug_items():
    items = []
    duas = load_json("assets/content/duas/daily.json")
    for category in duas["categories"]:
        for index, item in enumerate(category["items"]):
            items.append(
                (
                    f"dua:{category['id']}:{index}",
                    item["arabic"],
                    item.get("reference", ""),
                )
            )
    for path in (
        "assets/content/dzikir/hisnul_muslim.json",
        "assets/content/dzikir/matsurat_sughra.json",
        "assets/content/dzikir/matsurat_kubra.json",
        "assets/content/dzikir/rateb_siribee.json",
        "assets/content/after_prayer_dzikir.json",
    ):
        data = load_json(path)
        for index, item in enumerate(data["items"]):
            items.append(
                (f"dzikir:{data['id']}:{index}", item["arabic"], item.get("reference", ""))
            )
    asma = load_json("assets/content/asmaul_husna.json")
    for index, name in enumerate(asma["names"], start=1):
        items.append((f"asma:{index}", name["arabic"], ""))
    return items


def opendua_index(catalogue):
    audio = {}
    for entry in catalogue["entries"]:
        for variation in entry.get("variations") or []:
            for step in variation.get("steps") or []:
                recordings = step.get("recordings") or []
                if not recordings:
                    continue
                for item in step.get("items") or []:
                    dua = item.get("dua")
                    if dua:
                        audio.setdefault(dua["id"], recordings[0]["url"])
    duas = {dua["id"]: dua for dua in catalogue["duas"]}
    return duas, audio


def best_opendua(arabic: str, duas, audio):
    best = None
    for dua_id, dua in duas.items():
        if dua_id not in audio:
            continue
        score = similar(arabic, dua["arabic"])
        cover = coverage(arabic, dua["arabic"])
        # Require both sides to be the same recitation, not a shared opening.
        if score < 0.86 or cover < 0.86:
            continue
        if best is None or score > best[0]:
            best = (score, dua_id)
    return None if best is None else best[1]


def surah_names():
    names = dict(SURAH_ALIASES)
    index = load_json("assets/content/quran/surahs.json")
    for number, surah in enumerate(index["surahs"], start=1):
        names[surah["name"]["id"].lower()] = number
        names[surah["name"]["en"].lower()] = number
    return names


def quran_range(reference: str, names) -> tuple[int, int, int] | None:
    if not reference:
        return None
    head = reference.split(";")[0].strip()
    low = head.lower().replace("’", "'")
    for name, span in WHOLE_SURAH.items():
        if low == name or low.startswith(name + " ") and not re.search(r"\d", head):
            return span
        if low.startswith(name) and not re.search(r"\d", head):
            return span
    match = re.search(
        r"(.+?)\s+(\d+)(?:\s*[–-]\s*(\d+))?\s*$",
        head,
    )
    if not match:
        return None
    label = match.group(1).strip().lower().replace("’", "'")
    surah = names.get(label)
    if surah is None:
        for name, number in names.items():
            if label.endswith(name):
                surah = number
                break
    if surah is None:
        return None
    start = int(match.group(2))
    end = int(match.group(3) or start)
    return surah, start, end


ASMA_FILES = [
    "01-ar-rahman.ogg",
    "02-ar-rahim.ogg",
    "03-al-malik.ogg",
    "04-al-quddus.ogg",
    "05-as-salam.ogg",
    "06-al-mumin.ogg",
    "07-al-muhaymin.ogg",
    "08-al-aziz.ogg",
    "09-al-jabbar.ogg",
    "10-al-mutakabbir.ogg",
    "11-al-khaliq.ogg",
    "12-al-bari.ogg",
    "13-al-musawwir.ogg",
    "14-al-ghaffar.ogg",
    "15-al-qahhar.ogg",
    "16-al-wahhab.ogg",
    "17-ar-razzaq.ogg",
    "18-al-fattah.ogg",
    "19-al-alim.ogg",
    "20-al-qabid.ogg",
    "21-al-basit.ogg",
    "22-al-khafid.ogg",
    "23-ar-rafi.ogg",
    "24-al-muizz.ogg",
    "25-al-mudhill.ogg",
    "26-as-sami.ogg",
    "27-al-basir.ogg",
    "28-al-hakam.ogg",
    "29-al-adl.ogg",
    "30-al-latif.ogg",
    "31-al-khabir.ogg",
    "32-al-halim.ogg",
    "33-al-azim.ogg",
    "34-al-ghafur.ogg",
    "35-ash-shakur.ogg",
    "36-al-ali.ogg",
    "37 al-kabir.ogg",
    "38-al-hafiz.ogg",
    "39-al-muqit.ogg",
    "40-al-hasib.ogg",
    "41-al-jalil.ogg",
    "42 al-karim.ogg",
    "43-ar-raqib.ogg",
    "44-al-mujib.ogg",
    "45-al-wasi.ogg",
    "46-al-hakim.ogg",
    "47-al-wadud.ogg",
    "48-al-majid.ogg",
    "49 al-baith.ogg",
    "50-ash-shahid.ogg",
    "51-al-haqq.ogg",
    "52-al-wakil.ogg",
    "53-al-qawi.ogg",
    "54-al-matin.ogg",
    "55-al-wali.ogg",
    "56-al-hamid.ogg",
    "57-al-muhsi.ogg",
    "58-al-mubdi.ogg",
    "59-al-muid.ogg",
    "60-al-muhyi.ogg",
    "61-al-mumit.ogg",
    "62-al-hayy.ogg",
    "63-al-qayyum.ogg",
    "64-al-wajid.ogg",
    "65-al-majid.ogg",
    "66-al-wahid.ogg",
    "67-al-ahad.ogg",
    "68-as-samad.ogg",
    "69-al-qadir.ogg",
    "70-al-muqtadir.ogg",
    "71-al-muqaddim.ogg",
    "72-al-muakhkhir.ogg",
    "73-al-awwal.ogg",
    "74-al-akhir.ogg",
    "75-az-zahir.ogg",
    "76-al-batin.ogg",
    "77-al-wali.ogg",
    "78-al-mutaali.ogg",
    "79-al-barr.ogg",
    "80-at-tawwab.ogg",
    "81-al-muntaqim.ogg",
    "82-al-afuw.ogg",
    "83-ar-rauf.ogg",
    "84-malik-ul-mulk.ogg",
    "85-dhul-jalaal-wal-ikraam.ogg",
    "86-al-muqsit.ogg",
    "87-al-jame.ogg",
    "88-al-ghani.ogg",
    "89-al-mughni.ogg",
    "90-al-mani.ogg",
    "91-ad-darr.ogg",
    "92-an-nafi.ogg",
    "93-an-nur.ogg",
    "94-al-hadi.ogg",
    "95-al-badi.ogg",
    "96-al-baqi.ogg",
    "97-al-warith.ogg",
    "98-ar-rashid.ogg",
    "99-as-sabur.ogg",
]


def download(url: str, dest: pathlib.Path):
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.exists() and dest.stat().st_size > 0:
        return
    dest.write_bytes(fetch(url))


def convert_ogg(src: pathlib.Path, dest: pathlib.Path):
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.exists() and dest.stat().st_size > 0:
        return
    subprocess.run(
        [
            "ffmpeg",
            "-y",
            "-i",
            str(src),
            "-ac",
            "1",
            "-c:a",
            "aac",
            "-b:a",
            "64k",
            str(dest),
        ],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )


def quran_passage(span: tuple[int, int, int], text) -> str:
    surah, start, end = span
    ayahs = text["surahs"][surah - 1]
    if start < 1 or end > len(ayahs) or end < start:
        return ""
    return " ".join(ayahs[start - 1 : end])


def main():
    catalogue = json.loads(fetch(CATALOGUE))
    duas, audio = opendua_index(catalogue)
    names = surah_names()
    quran = load_json("assets/content/quran/text.json")
    items = {}
    missing = []

    for key, arabic, reference in bedug_items():
        if key.startswith("asma:"):
            continue
        if key in PLAYLISTS:
            clips = PLAYLISTS[key]
            joined = " ".join(duas[clip]["arabic"] for clip in clips)
            if coverage(arabic, joined) < 0.8:
                raise SystemExit(f"Playlist {key} does not match the bundled text")
            files = []
            for clip in clips:
                url = audio[clip]
                name = url.rsplit("/", 1)[-1]
                download(url, OUT / "opendua" / name)
                path = f"opendua/{name}"
                # One recording can cover two consecutive duas.
                if path not in files:
                    files.append(path)
            items[key] = {"files": files, "source": "opendua"}
            continue

        # Prefer a Quran range when the reference is a passage and the
        # bundled Arabic is that passage: murattal is the recitation learners
        # already hear in the reader. A citation alone is not enough; Ratéb
        # Siribèe's tahlil cites Al-Ahzab 41-42 but is not those ayahs.
        span = quran_range(reference, names)
        if span is not None and coverage(arabic, quran_passage(span, quran)) >= 0.6:
            surah, start, end = span
            items[key] = {
                "quran": {"surah": surah, "from": start, "to": end},
                "source": "quran",
            }
            continue

        dua_id = best_opendua(arabic, duas, audio)
        if dua_id is not None:
            url = audio[dua_id]
            name = url.rsplit("/", 1)[-1]
            download(url, OUT / "opendua" / name)
            items[key] = {"files": [f"opendua/{name}"], "source": "opendua"}
            continue
        missing.append(key)

    tmp = OUT / "_asma_src"
    tmp.mkdir(parents=True, exist_ok=True)
    for index, filename in enumerate(ASMA_FILES, start=1):
        quoted = urllib.request.quote(filename)
        src = tmp / f"{index:02d}.ogg"
        download(
            f"https://commons.wikimedia.org/wiki/Special:FilePath/{quoted}",
            src,
        )
        dest = OUT / "asma" / f"{index:02d}.m4a"
        convert_ogg(src, dest)
        items[f"asma:{index}"] = {"files": [f"asma/{index:02d}.m4a"], "source": "commons"}

    MAP.write_text(
        json.dumps(
            {
                "attribution": {
                    "opendua": "Recitation by Muhammad Jumah for OpenDua. CC BY 4.0.",
                    "commons": "Asmaul Husna pronunciation by Mohammed Sadiq, Wikimedia Commons, CC BY-SA 4.0.",
                    "quran": "Quran passages play the murattal already in the reader.",
                },
                "items": items,
            },
            ensure_ascii=False,
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )
    for leftover in tmp.glob("*"):
        leftover.unlink()
    tmp.rmdir()
    print(f"{MAP}: {len(items)} items with audio, {len(missing)} without", flush=True)
    for key in missing:
        print(f"  no audio: {key}", flush=True)


if __name__ == "__main__":
    main()
