#!/usr/bin/env python3
"""Upload a signed AAB to Google Play via the Publisher API.

Same flow as Bilah Aksara: gcloud ADC with androidpublisher scope, then this
script. One-time auth (copy ADC into this repo after login):

  gcloud auth application-default login --no-launch-browser \\
    --scopes=https://www.googleapis.com/auth/androidpublisher,https://www.googleapis.com/auth/cloud-platform,openid,https://www.googleapis.com/auth/userinfo.email
  mkdir -p .secrets
  cp ~/.config/gcloud/application_default_credentials.json .secrets/play-adc.json

Requires: google-api-python-client + google-auth

Usage:
  python3 tools/play_upload.py \\
    --aab build/app/outputs/bundle/release/app-release.aab \\
    --name "14 (1.0.2)" \\
    --notes store/google_play/release_notes/1.0.2.txt \\
    --track alpha
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

from google.auth import load_credentials_from_file
from google.auth.transport.requests import Request
from googleapiclient.discovery import build
from googleapiclient.http import MediaFileUpload

ROOT = Path(__file__).resolve().parents[1]
PKG = "com.ardeman.bedug"
DEFAULT_TRACK = "alpha"
QUOTA_PROJECT = "pamer-studio"
CREDS_PATH = ROOT / ".secrets" / "play-adc.json"


def _creds():
    if not CREDS_PATH.is_file():
        sys.exit(
            f"missing {CREDS_PATH} — run the one-time gcloud ADC login in the docstring"
        )
    creds, _ = load_credentials_from_file(
        str(CREDS_PATH),
        scopes=["https://www.googleapis.com/auth/androidpublisher"],
    )
    creds = creds.with_quota_project(QUOTA_PROJECT)
    creds.refresh(Request())
    return creds


def _notes_from_play_file(path: Path | None) -> list[dict]:
    """Parse store/google_play/release_notes/<version>.txt <locale> blocks."""
    if not path:
        return []
    text = path.read_text()
    notes: list[dict] = []
    for match in re.finditer(r"<([^>]+)>\n(.*?)\n</\1>", text, re.S):
        lang, body = match.group(1), match.group(2).strip()
        if body:
            notes.append({"language": lang, "text": body})
    return notes


def _notes_from_plain(path: Path | None, lang: str) -> list[dict]:
    if not path:
        return []
    text = path.read_text().strip()
    if not text:
        return []
    lines = [ln.strip() for ln in text.splitlines() if ln.strip()]
    body = "\n".join(f"• {ln.lstrip('• ').lstrip('- ').strip()}" for ln in lines)
    return [{"language": lang, "text": body}]


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--aab", type=Path, required=True)
    ap.add_argument(
        "--name",
        required=True,
        help='Release name, e.g. "14 (1.0.2)" (Play Console default style)',
    )
    ap.add_argument(
        "--notes",
        type=Path,
        default=None,
        help="Combined Play release notes file with <locale> tags",
    )
    ap.add_argument("--notes-id", type=Path, default=None)
    ap.add_argument("--notes-en", type=Path, default=None)
    ap.add_argument(
        "--status",
        default="completed",
        choices=("completed", "draft", "halted", "inProgress"),
        help="completed = roll out to the closed-track testers",
    )
    ap.add_argument("--track", default=DEFAULT_TRACK)
    ap.add_argument(
        "--list-tracks",
        action="store_true",
        help="List tracks for the package and exit (no upload)",
    )
    args = ap.parse_args()

    svc = build("androidpublisher", "v3", credentials=_creds(), cache_discovery=False)
    edit = svc.edits().insert(packageName=PKG, body={}).execute()
    eid = edit["id"]
    print(f"edit {eid}")

    if args.list_tracks:
        tracks = svc.edits().tracks().list(packageName=PKG, editId=eid).execute()
        print(json.dumps(tracks, indent=2))
        svc.edits().delete(packageName=PKG, editId=eid).execute()
        return 0

    if not args.aab.is_file():
        sys.exit(f"AAB not found: {args.aab}")

    media = MediaFileUpload(
        str(args.aab), mimetype="application/octet-stream", resumable=True
    )
    bundle = (
        svc.edits()
        .bundles()
        .upload(packageName=PKG, editId=eid, media_body=media)
        .execute()
    )
    code = str(bundle["versionCode"])
    print(f"uploaded versionCode={code} sha256={bundle.get('sha256')}")

    release_notes = _notes_from_play_file(args.notes)
    release_notes += _notes_from_plain(args.notes_id, "id")
    release_notes += _notes_from_plain(args.notes_en, "en-US")
    track_body = {
        "track": args.track,
        "releases": [
            {
                "name": args.name,
                "versionCodes": [code],
                "status": args.status,
                "releaseNotes": release_notes,
            }
        ],
    }
    svc.edits().tracks().update(
        packageName=PKG, editId=eid, track=args.track, body=track_body
    ).execute()
    print(f"track {args.track} → {args.status} ({args.name})")

    commit = svc.edits().commit(packageName=PKG, editId=eid).execute()
    print(f"committed {json.dumps(commit)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
