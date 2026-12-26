import io


def open_cookies(path):
    """Return the imported cookies as an in-memory file for yt-dlp, or None.

    yt-dlp writes its cookie jar back to `cookiefile` when it closes. Given the
    real path, that would bring back cookies the user cleared, or overwrite
    ones they re-imported, while a download was running.
    """
    if not path:
        return None
    try:
        with open(path, encoding='utf-8') as f:
            return io.StringIO(f.read())
    except FileNotFoundError:
        return None
