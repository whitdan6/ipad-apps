#!/usr/bin/env python3
"""Download official Church files and build the on-device scripture and music pack."""

import html
import json
import os
import re
import shutil
import subprocess
import urllib.request
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DOWNLOADS = ROOT / "downloads"
CONTENT = ROOT / "content"
TOOLS = ROOT / "tools"

SOURCES = {
    "bofm.epub": "https://media.ldscdn.org/epub/scriptures/book-of-mormon/03990_2013-00-0000-book-of-mormon-34406-eng.epub",
    "ot.epub": "https://media.ldscdn.org/epub/lds-scriptures/old-testament/03990_2013-00-0000-old-testament-83290-eng.epub",
    "nt.epub": "https://media.ldscdn.org/epub/lds-scriptures/new-testament/03990_2013-00-0000-new-testament-83291-eng.epub",
    "dc-pgp.epub": "https://media.ldscdn.org/epub/lds-scriptures/doctrine-and-covenants-pearl-of-great-price/03990_2013-00-0000-doctrine-and-covenants-33569-eng.epub",
    "hymns.pdf": "https://www.churchofjesuschrist.org/media/music/statics/book-pdf/hymns/eng/hymns-letter.pdf",
    "children.pdf": "https://www.churchofjesuschrist.org/media/music/statics/book-pdf/childrens-songbook/eng/childrens-songbook-letter.pdf",
    "home.pdf": "https://www.churchofjesuschrist.org/media/music/statics/book-pdf/hymns-for-home-and-church/eng/hymns-for-home-and-church-letter.pdf",
    "bd-vrs.zip": "https://media.ldscdn.org/vrs/scriptures/2024-03-0000-bible-dictionary-victor-reader-eng.zip",
    "tg-vrs.zip": "https://media.ldscdn.org/vrs/scriptures/2024-03-0000-topical-guide-victor-reader-eng.zip",
    "gs-vrs.zip": "https://media.ldscdn.org/vrs/scriptures/2024-03-0000-guide-to-the-scriptures-victor-reader-eng.zip",
    "jst-vrs.zip": "https://media.ldscdn.org/vrs/scriptures/2024-03-0000-joseph-smith-translation-victor-reader-eng.zip",
}

HELP_BOOKS = [
    ("bd", "bd-vrs.zip", "bd_eng.html", "Bible Dictionary"),
    ("tg", "tg-vrs.zip", "tg_eng.html", "Topical Guide"),
    ("gs", "gs-vrs.zip", "gs_eng.html", "Guide to the Scriptures"),
    ("jst", "jst-vrs.zip", "jst_eng.html", "Joseph Smith Translation"),
]

HELP_CSS = (
    "body{font-family:Georgia,serif;padding:12px 16px 32px;line-height:1.45;color:#222;}"
    "h1{font-size:1.05em;color:#1e3a6e;margin:0 0 0.3em 0;}"
    "h2{font-size:1.35em;margin:0 0 0.6em 0;}"
    "a{color:#1e4b9b;}"
    "p{margin:0 0 0.7em 0;}"
    "ul{padding-left:1.1em;}"
    "li{margin:0 0 0.35em 0;}"
    "small{font-variant:small-caps;}"
)

OT_BOOKS = [
    ("gen", "Genesis"), ("ex", "Exodus"), ("lev", "Leviticus"), ("num", "Numbers"),
    ("deut", "Deuteronomy"), ("josh", "Joshua"), ("judg", "Judges"), ("ruth", "Ruth"),
    ("1-sam", "1 Samuel"), ("2-sam", "2 Samuel"), ("1-kgs", "1 Kings"), ("2-kgs", "2 Kings"),
    ("1-chr", "1 Chronicles"), ("2-chr", "2 Chronicles"), ("ezra", "Ezra"), ("neh", "Nehemiah"),
    ("esth", "Esther"), ("job", "Job"), ("ps", "Psalms"), ("prov", "Proverbs"),
    ("eccl", "Ecclesiastes"), ("song", "Song of Solomon"), ("isa", "Isaiah"), ("jer", "Jeremiah"),
    ("lam", "Lamentations"), ("ezek", "Ezekiel"), ("dan", "Daniel"), ("hosea", "Hosea"),
    ("joel", "Joel"), ("amos", "Amos"), ("obad", "Obadiah"), ("jonah", "Jonah"),
    ("micah", "Micah"), ("nahum", "Nahum"), ("hab", "Habakkuk"), ("zeph", "Zephaniah"),
    ("hag", "Haggai"), ("zech", "Zechariah"), ("mal", "Malachi"),
]
NT_BOOKS = [
    ("matt", "Matthew"), ("mark", "Mark"), ("luke", "Luke"), ("john", "John"),
    ("acts", "Acts"), ("rom", "Romans"), ("1-cor", "1 Corinthians"), ("2-cor", "2 Corinthians"),
    ("gal", "Galatians"), ("eph", "Ephesians"), ("philip", "Philippians"), ("col", "Colossians"),
    ("1-thes", "1 Thessalonians"), ("2-thes", "2 Thessalonians"), ("1-tim", "1 Timothy"),
    ("2-tim", "2 Timothy"), ("titus", "Titus"), ("philem", "Philemon"), ("heb", "Hebrews"),
    ("james", "James"), ("1-pet", "1 Peter"), ("2-pet", "2 Peter"), ("1-jn", "1 John"),
    ("2-jn", "2 John"), ("3-jn", "3 John"), ("jude", "Jude"), ("rev", "Revelation"),
]
BOM_BOOKS = [
    ("1-ne", "1 Nephi"), ("2-ne", "2 Nephi"), ("jacob", "Jacob"), ("enos", "Enos"),
    ("jarom", "Jarom"), ("omni", "Omni"), ("w-of-m", "Words of Mormon"), ("mosiah", "Mosiah"),
    ("alma", "Alma"), ("hel", "Helaman"), ("3-ne", "3 Nephi"), ("4-ne", "4 Nephi"),
    ("morm", "Mormon"), ("ether", "Ether"), ("moro", "Moroni"),
]
PGP_BOOKS = [
    ("moses", "Moses"), ("abr", "Abraham"), ("js-m", "Joseph Smith—Matthew"),
    ("js-h", "Joseph Smith—History"), ("a-of-f", "Articles of Faith"),
]


def download(name, url):
    dest = DOWNLOADS / name
    if dest.exists() and dest.stat().st_size > 1000:
        print("have", name, dest.stat().st_size)
        return dest
    print("download", name)
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req, timeout=180) as resp, open(dest, "wb") as out:
        shutil.copyfileobj(resp, out)
    print("saved", name, dest.stat().st_size)
    return dest


def add_reader_chrome(html):
    if 'name="viewport"' not in html:
        html = html.replace(
            "<head>",
            '<head><meta name="viewport" content="width=device-width, initial-scale=1" />',
            1,
        )
    extra = (
        '<style type="text/css">body{padding:10px 14px 28px 14px;}'
        "p.verse{margin:0 0 0.55em 0;}</style>"
    )
    if "</head>" in html:
        html = html.replace("</head>", extra + "</head>", 1)
    return html


def unpack_epub(epub, dest):
    if dest.exists():
        shutil.rmtree(dest)
    dest.mkdir(parents=True)
    with zipfile.ZipFile(epub) as zf:
        for info in zf.infolist():
            name = info.filename
            if name.endswith("/") or not name.startswith("OEBPS/"):
                continue
            rel = name[len("OEBPS/"):]
            out = dest / rel
            out.parent.mkdir(parents=True, exist_ok=True)
            data = zf.read(info)
            if rel.endswith(".xhtml") or rel.endswith(".html"):
                out.write_text(add_reader_chrome(data.decode("utf-8", "replace")), encoding="utf-8")
            else:
                out.write_bytes(data)


def numbered(folder):
    files = list(folder.glob("*.xhtml")) if folder.is_dir() else []

    def key(path):
        match = re.match(r"(\d+)", path.stem)
        return (int(match.group(1)) if match else 9999, path.stem)

    files.sort(key=key)
    return files


def title_from_xhtml(path, fallback):
    try:
        text = path.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return fallback
    match = re.search(r"<title>([^<]+)</title>", text)
    if match:
        return " ".join(match.group(1).split())
    return fallback


def book_from_folder(volume_key, folder_name, display, base):
    chapters = []
    cover = base / f"{folder_name}.xhtml"
    if cover.exists():
        chapters.append({"title": display, "file": f"{volume_key}/{folder_name}.xhtml"})
    for path in numbered(base / folder_name):
        chapters.append({
            "title": title_from_xhtml(path, f"{display} {path.stem}"),
            "file": f"{volume_key}/{folder_name}/{path.name}",
        })
    return {"id": folder_name, "title": display, "chapters": chapters}


def front_matter(volume_key, base, skip_names):
    chapters = []
    for path in sorted(base.glob("*.xhtml")):
        if path.name in skip_names or path.stem in skip_names:
            continue
        chapters.append({
            "title": title_from_xhtml(path, path.stem),
            "file": f"{volume_key}/{path.name}",
        })
    return {"id": "front", "title": "Introduction", "chapters": chapters}


def standard_volume(volume_key, title, epub_name, books):
    unpack_epub(DOWNLOADS / epub_name, CONTENT / volume_key)
    base = CONTENT / volume_key
    skip = {name for name, _ in books}
    skip.update({"toc", "cover"})
    built = []
    front = front_matter(volume_key, base, skip)
    if front["chapters"]:
        built.append(front)
    for folder, display in books:
        entry = book_from_folder(volume_key, folder, display, base)
        if entry["chapters"]:
            built.append(entry)
        else:
            print("missing book", volume_key, folder)
    return {"id": volume_key, "title": title, "kind": "scripture", "books": built}


def dc_volume():
    base = CONTENT / "dc-pgp"
    books = []
    front = []
    for name in ("dc-testament.xhtml", "dc-testament/title-page.xhtml", "dc-testament/introduction.xhtml"):
        path = base / name
        if path.exists():
            front.append({"title": title_from_xhtml(path, path.stem), "file": f"dc-pgp/{name}"})
    if front:
        books.append({"id": "front", "title": "Introduction", "chapters": front})
    sections = []
    for path in numbered(base / "dc-testament" / "dc"):
        sections.append({
            "title": title_from_xhtml(path, f"Section {path.stem}"),
            "file": f"dc-pgp/dc-testament/dc/{path.name}",
        })
    books.append({"id": "sections", "title": "Sections", "chapters": sections})
    official = []
    for path in numbered(base / "dc-testament" / "od"):
        official.append({
            "title": title_from_xhtml(path, f"Official Declaration {path.stem}"),
            "file": f"dc-pgp/dc-testament/od/{path.name}",
        })
    if official:
        books.append({"id": "od", "title": "Official Declarations", "chapters": official})
    return {"id": "dc", "title": "Doctrine and Covenants", "kind": "scripture", "books": books}


def pgp_volume():
    base = CONTENT / "dc-pgp" / "pgp"
    books = []
    cover = CONTENT / "dc-pgp" / "pgp.xhtml"
    if cover.exists():
        books.append({
            "id": "front",
            "title": "Introduction",
            "chapters": [{"title": title_from_xhtml(cover, "Pearl of Great Price"), "file": "dc-pgp/pgp.xhtml"}],
        })
    for folder, display in PGP_BOOKS:
        chapters = []
        book_cover = base / f"{folder}.xhtml"
        if book_cover.exists():
            chapters.append({"title": display, "file": f"dc-pgp/pgp/{folder}.xhtml"})
        for path in numbered(base / folder):
            chapters.append({
                "title": title_from_xhtml(path, f"{display} {path.stem}"),
                "file": f"dc-pgp/pgp/{folder}/{path.name}",
            })
        if chapters:
            books.append({"id": folder, "title": display, "chapters": chapters})
    return {"id": "pgp", "title": "Pearl of Great Price", "kind": "scripture", "books": books}


TEMPO = re.compile(r"=\s*\d")
TEMPO_WORDS = (
    "simply", "fervently", "gently", "joyfully", "brightly", "cheerfully",
    "prayerfully", "triumphantly", "smoothly", "exultantly", "peacefully",
)


def looks_like_title(line):
    text = " ".join(line.split())
    if len(text) < 4 or re.match(r"^\d+[\.\)]\s", text):
        return False
    if text.lower() in {"chorus", "refrain"}:
        return False
    letters = sum(ch.isalpha() for ch in text)
    return letters >= 4 and letters >= len(text) * 0.45


def song_start(lines):
    clean = [" ".join(x.split()) for x in lines if x and x.strip()]
    if not clean:
        return None
    number = ""
    title = None
    for line in clean[:4]:
        if re.fullmatch(r"\d{1,4}", line) or re.fullmatch(r"\d{1,3}[a-z]", line):
            if not number:
                number = line
            continue
        if title is None and looks_like_title(line):
            title = line
            break
    if not title:
        return None
    blob = " ".join(clean[:10]).lower()
    licensed = "licensing" in blob or "cannot publish" in blob
    tempo = bool(TEMPO.search(blob)) or bool(re.search(r"\d{2,3}\s*[-–]\s*\d{2,3}", blob))
    tempo = tempo or any(word in blob for word in TEMPO_WORDS)
    titled_first = looks_like_title(clean[0])
    if not (tempo or licensed or number or titled_first):
        return None
    # A continuation page can start with a capitalized lyric. Keep those out
    # unless a number, tempo, or licensing note shows this is a new song.
    if titled_first and not (tempo or licensed or number):
        if not any(token in blob for token in ("optional", "descant", "round", "conduct")):
            return None
    if lyric_fragment(title):
        return None
    return {"number": number, "title": title}


def lyric_fragment(title):
    text = " ".join(title.split())
    if " - " in text or text.endswith((",", ";", ":")):
        return True
    if text[:1].islower():
        return True
    words = text.split()
    if len(words) <= 2 and text.lower() in {"songs", "bright", "truth", "tent", "newed", "with my", "al-le"}:
        return True
    if text.lower() in {"with my", "optional obbligato", "songs"}:
        return True
    if len(text) > 68:
        return True
    return False


def build_music(pdf_name, key, title):
    pdf = DOWNLOADS / pdf_name
    raw = DOWNLOADS / f"{key}-ocr.json"
    binary = TOOLS / "index_music"
    if not binary.exists():
        subprocess.check_call([
            "swiftc", "-O", "-o", str(binary), str(TOOLS / "index_music.swift"),
            "-framework", "PDFKit", "-framework", "AppKit", "-framework", "Vision",
        ])
    if not raw.exists() or raw.stat().st_mtime < pdf.stat().st_mtime:
        subprocess.check_call([str(binary), str(pdf), str(raw)])
    pages = json.loads(raw.read_text())
    starts = []
    for page in pages:
        found = song_start(page["lines"])
        if not found:
            continue
        if key == "home" and not found["number"]:
            continue
        if starts and starts[-1]["title"].lower() == found["title"].lower():
            continue
        found["page"] = page["page"]
        starts.append(found)

    from pypdf import PdfReader, PdfWriter
    reader = PdfReader(str(pdf))
    out_dir = CONTENT / "music" / key
    if out_dir.exists():
        shutil.rmtree(out_dir)
    out_dir.mkdir(parents=True)
    songs = []
    for i, song in enumerate(starts):
        start = song["page"] - 1
        end = starts[i + 1]["page"] - 1 if i + 1 < len(starts) else len(reader.pages)
        if end <= start:
            end = min(start + 1, len(reader.pages))
        writer = PdfWriter()
        for page_index in range(start, end):
            writer.add_page(reader.pages[page_index])
        fname = f"{i + 1:03d}.pdf"
        with open(out_dir / fname, "wb") as handle:
            writer.write(handle)
        label = song["title"] if not song["number"] else f"{song['number']}. {song['title']}"
        songs.append({"title": label, "file": f"music/{key}/{fname}"})
    print(key, "songs", len(songs), "pages", len(reader.pages))
    for song in songs[:4]:
        print("  ", song["title"])
    return {"id": key, "title": title, "kind": "music", "songs": songs}


def seed_downloads():
    mapping = {
        "bofm.epub": Path("/tmp/church-scripture-check/bom.epub"),
        "ot.epub": Path("/tmp/church-scripture-check/ot.epub"),
        "nt.epub": Path("/tmp/church-scripture-check/nt.epub"),
        "dc-pgp.epub": Path("/tmp/church-scripture-check/dc.epub"),
        "hymns.pdf": Path("/tmp/church-music-check/hymns-letter.pdf"),
        "children.pdf": Path("/tmp/church-music-check/childrens-letter.pdf"),
        "home.pdf": Path("/tmp/church-music-check/home-church.pdf"),
        "bd-vrs.zip": Path("/tmp/church-scripture-check/bd-vrs.zip"),
        "tg-vrs.zip": Path("/tmp/church-scripture-check/tg-vrs.zip"),
        "gs-vrs.zip": Path("/tmp/church-scripture-check/gs-vrs.zip"),
        "jst-vrs.zip": Path("/tmp/church-scripture-check/jst-vrs.zip"),
    }
    DOWNLOADS.mkdir(exist_ok=True)
    for name, src in mapping.items():
        dest = DOWNLOADS / name
        if src.exists() and (not dest.exists() or dest.stat().st_size != src.stat().st_size):
            shutil.copy2(src, dest)


def existing_file(relative):
    return relative if relative and (CONTENT / relative).is_file() else None


def study_target(path):
    parts = [part for part in path.strip("/").split("/") if part]
    if not parts:
        return None
    kind = parts[0]
    if kind in {"bd", "tg", "gs"} and len(parts) >= 2:
        return existing_file(f"helps/{kind}/{parts[1]}.xhtml")
    if kind == "jst":
        rest = "/".join(parts[1:]) or "introduction"
        return existing_file(f"helps/jst/{rest}.xhtml")
    if kind in {"ot", "nt", "bofm"}:
        if len(parts) >= 3:
            found = existing_file(f"{kind}/{parts[1]}/{parts[2]}.xhtml")
            if found:
                return found
        if len(parts) >= 2:
            for candidate in (
                f"{kind}/{parts[1]}.xhtml",
                f"{kind}/{parts[1]}/1.xhtml",
            ):
                found = existing_file(candidate)
                if found:
                    return found
        if len(parts) == 2:
            return existing_file(f"{kind}/{parts[1]}.xhtml")
    if kind == "dc-testament" and len(parts) >= 3:
        return existing_file(f"dc-pgp/dc-testament/{parts[1]}/{parts[2]}.xhtml")
    if kind == "pgp" and len(parts) >= 2:
        if len(parts) >= 3:
            found = existing_file(f"dc-pgp/pgp/{parts[1]}/{parts[2]}.xhtml")
            if found:
                return found
            if parts[2] == "note":
                return existing_file(f"dc-pgp/pgp/{parts[1]}/1.xhtml")
        return existing_file(f"dc-pgp/pgp/{parts[1]}.xhtml") or existing_file(f"dc-pgp/pgp/{parts[1]}/1.xhtml")
    return None


def rewrite_help_links(fragment, current_file):
    def replace(match):
        href = match.group(1)
        marker = "/study/scriptures/"
        index = href.find(marker)
        if index < 0:
            return match.group(0)
        target = study_target(href[index + len(marker):].split("#")[0].split("?")[0])
        if not target:
            return match.group(0).replace("href=", "data-missing=")
        relative = os.path.relpath(target, start=str(Path(current_file).parent))
        return f'href="{relative}"'

    return re.sub(r'href="([^"]+)"', replace, fragment)


def help_title(fragment, fallback):
    match = re.search(r"<h2[^>]*>(.*?)</h2>", fragment, re.I | re.S)
    if not match:
        match = re.search(r"<h1[^>]*>(.*?)</h1>", fragment, re.I | re.S)
    if not match:
        return fallback
    text = re.sub(r"<[^>]+>", "", match.group(1))
    text = " ".join(html.unescape(text).split())
    return text or fallback


def help_letter(fragment):
    match = re.search(r"<h1[^>]*>(.*?)</h1>", fragment, re.I | re.S)
    if not match:
        return "Introduction"
    text = " ".join(html.unescape(re.sub(r"<[^>]+>", "", match.group(1))).split())
    if len(text) == 1 and text.isalpha():
        return text.upper()
    return "Introduction"


def split_help_sections(raw, prefix):
    pattern = re.compile(rf'<section id="(/scriptures/{re.escape(prefix)}/[^"]+)">')
    matches = list(pattern.finditer(raw))
    sections = []
    for index, match in enumerate(matches):
        end = matches[index + 1].start() if index + 1 < len(matches) else len(raw)
        sections.append((match.group(1), raw[match.start():end]))
    return sections


def write_help_page(relative, title, fragment):
    body = fragment
    body = re.sub(r"</?body[^>]*>", "", body, flags=re.I)
    body = re.sub(r"<img\b[^>]*>", "", body, flags=re.I)
    page = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        "<!DOCTYPE html>\n"
        '<html xmlns="http://www.w3.org/1999/xhtml" xml:lang="en"><head>'
        '<meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />'
        '<meta name="viewport" content="width=device-width, initial-scale=1" />'
        f"<title>{html.escape(title)}</title>"
        f'<style type="text/css">{HELP_CSS}</style>'
        f"</head><body>{body}</body></html>"
    )
    out = CONTENT / relative
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(page, encoding="utf-8")


def build_help_volume(key, zip_name, html_name, title):
    with zipfile.ZipFile(DOWNLOADS / zip_name) as archive:
        raw = archive.read(html_name).decode("utf-8", "replace")
    books = []
    current = None
    written = []
    for section_id, fragment in split_help_sections(raw, key):
        slug = section_id.split(f"/scriptures/{key}/", 1)[1]
        relative = f"helps/{key}/{slug}.xhtml"
        entry_title = help_title(fragment, slug.replace("-", " "))
        letter = help_letter(fragment)
        if letter == "Introduction" and current is not None and current["title"] != "Introduction":
            letter = current["title"]
        if current is None or current["title"] != letter:
            current = {"id": letter.lower(), "title": letter, "chapters": []}
            books.append(current)
        current["chapters"].append({"title": entry_title, "file": relative})
        written.append((relative, entry_title, fragment))
    for relative, entry_title, fragment in written:
        write_help_page(relative, entry_title, fragment)
    print(key, "books", len(books), "entries", sum(len(book["chapters"]) for book in books))
    return {"id": key, "title": title, "kind": "helps", "books": books}


def rewrite_written_help_links():
    root = CONTENT / "helps"
    if not root.exists():
        return
    for path in root.rglob("*.xhtml"):
        relative = str(path.relative_to(CONTENT))
        text = path.read_text(encoding="utf-8")
        path.write_text(rewrite_help_links(text, relative), encoding="utf-8")


VERSE_RE = re.compile(r'<p class="verse" id="p(\d+)">(.*?)</p>', re.S)


def verse_plain(fragment):
    fragment = re.sub(r'<sup class="marker">.*?</sup>', "", fragment)
    text = re.sub(r"<[^>]+>", "", fragment)
    text = html.unescape(text)
    text = re.sub(r"^\s*\d+\s*", "", text)
    return " ".join(text.split())


def golf_book_title(volume, book):
    if volume["id"] == "dc" and book["id"] == "sections":
        return "Doctrine and Covenants"
    return book["title"]


def build_golf_index(volumes):
    items = []
    for volume in volumes:
        if volume.get("kind") != "scripture":
            continue
        for book in volume["books"]:
            if book.get("id") == "front":
                continue
            chapters = []
            for chapter in book["chapters"]:
                stem = Path(chapter["file"]).stem
                if stem.isdigit():
                    chapters.append(chapter)
            for chapter in chapters:
                path = CONTENT / chapter["file"]
                if not path.is_file():
                    continue
                raw = path.read_text(encoding="utf-8", errors="replace")
                for match in VERSE_RE.finditer(raw):
                    plain = verse_plain(match.group(2))
                    if len(plain) < 28:
                        continue
                    items.append({
                        "file": chapter["file"],
                        "volume": volume["id"],
                        "book": golf_book_title(volume, book),
                        "bookId": book["id"],
                        "chapter": int(Path(chapter["file"]).stem),
                        "verse": int(match.group(1)),
                        "chapters": len(chapters),
                        "title": chapter["title"],
                    })
    (CONTENT / "golf-index.json").write_text(json.dumps(items), encoding="utf-8")
    print("golf verses", len(items))
    return items


def main():
    seed_downloads()
    for name, url in SOURCES.items():
        download(name, url)
    if CONTENT.exists():
        shutil.rmtree(CONTENT)
    CONTENT.mkdir()
    unpack_epub(DOWNLOADS / "dc-pgp.epub", CONTENT / "dc-pgp")
    volumes = [
        standard_volume("ot", "Old Testament", "ot.epub", OT_BOOKS),
        standard_volume("nt", "New Testament", "nt.epub", NT_BOOKS),
        standard_volume("bofm", "Book of Mormon", "bofm.epub", BOM_BOOKS),
        dc_volume(),
        pgp_volume(),
        build_music("hymns.pdf", "hymns", "Hymns"),
        build_music("children.pdf", "children", "Children's Songbook"),
        build_music("home.pdf", "home", "Hymns for Home and Church"),
    ]
    for key, zip_name, html_name, title in HELP_BOOKS:
        volumes.append(build_help_volume(key, zip_name, html_name, title))
    rewrite_written_help_links()
    catalog = {
        "source": "Official files from The Church of Jesus Christ of Latter-day Saints",
        "volumes": volumes,
    }
    (CONTENT / "catalog.json").write_text(json.dumps(catalog), encoding="utf-8")
    build_golf_index(volumes)
    for vol in volumes:
        if vol["kind"] in {"scripture", "helps"}:
            chapters = sum(len(book["chapters"]) for book in vol["books"])
            print(vol["id"], "books", len(vol["books"]), "entries", chapters)
        else:
            print(vol["id"], "songs", len(vol["songs"]))


if __name__ == "__main__":
    main()
