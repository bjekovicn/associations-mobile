"""Puts the YouTube videos from store/videos.txt on the Google Play store listing, and changes nothing else there.

Usage: python3 tool/play_videos.py --package com.nb.associations [--publish]
Without --publish Google only validates the edit, then it is deleted: nothing changes on Play.
--publish commits it, and Google takes the change into review on its own.
The service account key (JSON) is read from the file in PLAY_SERVICE_ACCOUNT_JSON. It needs the Play Console
permission "Manage store presence".

store/videos.txt has one "<language> <link>" per line, for example "sr https://www.youtube.com/watch?v=<id>".
The language must already have a listing on Play. A language without its own video shows the default language's one.
"""
import argparse
import json
import os
import re
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "guidelines", "tool"))
from play_upload import API, access_token, call  # noqa: E402


def read_videos(path):
    videos = {}
    with open(path, encoding="utf-8") as file:
        for line in filter(None, map(str.strip, file)):
            match = re.fullmatch(r"([\w-]+) (https://www\.youtube\.com/watch\?v=[\w-]{11})", line)
            if not match:
                sys.exit(f"::error::{path}: expected '<language> https://www.youtube.com/watch?v=<id>', got '{line}'")
            videos[match[1]] = match[2]
    if not videos:
        sys.exit(f"::error::{path} has no videos")
    return videos


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--package", required=True)
    parser.add_argument("--videos", default="store/videos.txt")
    parser.add_argument("--publish", action="store_true")
    args = parser.parse_args()

    videos = read_videos(args.videos)
    with open(os.environ["PLAY_SERVICE_ACCOUNT_JSON"], encoding="utf-8") as file:
        token = access_token(json.load(file))
    edits = f"{API}/{args.package}/edits"
    edit = f"{edits}/{call('POST', edits, b'{}', token=token)['id']}"

    def listings():
        return {item["language"]: item for item in call("GET", f"{edit}/listings", token=token).get("listings", [])}

    before = listings()
    print(f"Default language: {call('GET', f'{edit}/details', token=token).get('defaultLanguage')}")
    for language, listing in sorted(before.items()):
        print(f"On Play: {language}, '{listing.get('title')}', video: {listing.get('video') or 'none'}")
    missing = sorted(set(videos) - set(before))
    if missing:
        sys.exit(f"::error::No listing on Play for {', '.join(missing)}")

    changed = [language for language in videos if before[language].get("video") != videos[language]]
    if not changed:
        print("Play already has these videos")
        call("DELETE", edit, token=token)
        return
    for language in changed:
        body = json.dumps({"video": videos[language]}).encode()
        call("PATCH", f"{edit}/listings/{language}", body, token=token)
        print(f"{language}: {videos[language]}")

    expected = {
        language: {**listing, "video": videos[language]} if language in changed else listing
        for language, listing in before.items()
    }
    if listings() != expected:
        call("DELETE", edit, token=token)
        sys.exit("::error::The edit would change more than the videos; nothing was sent")

    call("POST", f"{edit}:validate", b"", token=token)
    print("Google accepts the edit")
    if args.publish:
        call("POST", f"{edit}:commit", b"", token=token)
        print("Committed: Google reviews the change now")
    else:
        call("DELETE", edit, token=token)
        print("Check only: nothing changed on Play")


if __name__ == "__main__":
    main()
