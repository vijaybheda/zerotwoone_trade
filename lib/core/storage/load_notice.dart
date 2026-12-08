/// What happened while restoring a persisted document, so the UI can tell
/// the user instead of silently losing data.
enum LoadNotice { none, restoredFromBackup, reset }
