/// The site's text. English only: the site is for moderators.
abstract final class Strings {
  static const appName = 'Zema Admin';
  static const signIn = 'Sign in with Google';
  static const signInHint = 'For Zema moderators.';
  static const signOut = 'Sign out';
  static const notModerator = 'Not a moderator';
  static const notModeratorHint =
      'This account can’t moderate. Ask the owner to grant the moderator role.';
  static const notConfigured =
      'No backend set. Build with --dart-define-from-file (see docs/admin-website.md).';
  static const signInFailed = 'Sign-in didn’t work';
  static const offline = 'Can’t reach the server. Check the connection.';
  static const retry = 'Try again';
  static const contributions = 'Contributions';
  static const fingerprints = 'Fingerprints';
  static const reports = 'Reports';
  static const feedback = 'Feedback';
  static const feedbackEmpty = 'No feedback here.';
  static const feedbackProblem = 'Problem';
  static const feedbackIdea = 'Idea';
  static const feedbackOther = 'Other';
  static const replyTo = 'Reply to';
  static const noContact = 'No contact given';
  static const catalog = 'Catalog';
  static const comingSoon = 'Coming soon.';
  static const all = 'All';
  static const newSong = 'New song';
  static const editLyrics = 'Correction';
  static const recording = 'Recording';
  static const syncTiming = 'Timing';
  static const translation = 'Translation';
  static const queueEmpty = 'Nothing to review.';
  static const pickOne = 'Pick one from the list.';
  static const reload = 'Reload';
  static const resubmitted = 'Resubmitted';
  static const olderVersion =
      'Based on an older version of the song; check it still fits.';
  static const lastNote = 'Last review';
  static const current = 'Now in the catalog';
  static const submitted = 'Submitted';
  static const changes = 'Changes';
  static const noChanges = 'No line changes (details only).';
  static const losesTimings =
      'Approving takes these syncs out until someone re-syncs them '
      '(the number of lines changed):';
  static const reasonLocked = 'Change request: this part is locked.';
  static const reasonStale =
      'The song changed after this was started; check it still fits.';
  static const reasonDuplicate = 'May already be in the catalog.';
  static const reasonObjection = 'Objected to';
  static const changeRequest = 'Change request';
  static const stale = 'Changed since';
  static const duplicate = 'Possible duplicate';
  static const recentChanges = 'Recent changes';
  static const noChangesYet = 'No changes yet.';
  static const undo = 'Undo';
  static const undone = 'Undone';
  static const undoTitle = 'Undo this change?';
  static const undoBody =
      'The part goes back to how it was before. A new song is hidden.';
  static const changedSince = 'Changed since: undo the later change first.';
  static const changeUndone = 'Change undone.';
  static const parts = 'Parts';
  static const lyrics = 'Lyrics';
  static const sync = 'Sync';
  static const locked = 'Locked';
  static const needsResync = 'Needs a re-sync';
  static const lock = 'Lock';
  static const unlock = 'Unlock';
  static const openReports = 'open reports';
  static const revision = 'Revision';
  static const starts = 'starts';
  static const notFixed = 'Not fixed in 7 days';
  static const timing = 'Timing';
  static const noTiming = 'No timing.';
  static const note = 'Note to the contributor';
  static const noteRequired = 'Say what needs to change.';
  static const approve = 'Approve';
  static const requestChanges = 'Request changes';
  static const reject = 'Reject';
  static const approved = 'Approved and published.';
  static const sentBack = 'Sent back with your note.';
  static const rejected = 'Rejected.';
  static const alreadyReviewed = 'Someone already reviewed this one.';
  static const ownContribution = 'You can’t review your own contribution.';
  static const songGone = 'The song is hidden or gone; it can’t be changed.';
  static const unknownArtist = 'Unknown artist';
  static const byAuthor = 'by';
  static const anonymous = 'someone';
  static const fingerprintsEmpty = 'No fingerprints or track prints waiting.';
  static const libraryFingerprints = 'Library fingerprints';
  static const trackPrints = 'Track prints';
  static const alsoMatches = 'Also matches';
  static const installs = 'phones';
  static const hashes = 'hashes';
  static const open = 'Open';
  static const resolved = 'Resolved';
  static const dismissed = 'Dismissed';
  static const resolve = 'Resolve';
  static const dismiss = 'Dismiss';
  static const openSong = 'Open song';
  static const reportsEmpty = 'No reports here.';
  static const songRemoved = 'Song removed';
  static const wrongWords = 'Wrong words';
  static const wrongTiming = 'Wrong timing';
  static const wrongSong = 'Wrong song';
  static const wrongTranslation = 'Wrong translation';
  static const otherReason = 'Other';
  static const search = 'Search by title, artist or id';
  static const noSongs = 'No songs found.';
  static const loadMore = 'Load more';
  static const hidden = 'Hidden';
  static const hide = 'Hide';
  static const restore = 'Restore';
  static const hideTitle = 'Hide this song?';
  static const hideBody =
      'Listeners stop seeing it when their song list next refreshes. '
      'You can restore it later.';
  static const cancel = 'Cancel';
  static const songHidden = 'Hidden from listeners.';
  static const songRestored = 'Shown to listeners again.';
  static const version = 'version';
  static const lines = 'lines';
  static const recordings = 'Recordings';
  static const synced = 'synced';
  static const notSynced = 'not synced';

  static const import = 'Import';
  static const importHint =
      'Add songs from a CSV, Excel (.xlsx) or JSON file: one row per song, '
      'with a "title" and a "lyrics" column; "artist", "album", "genre", '
      '"year", "transliteration", "duration" (m:ss), "youtube" (a video link '
      'or id) and "id" are optional. '
      'In lyrics, a new line (or \\n written out) starts a line and a blank '
      'line a new section; a section written again is the chorus. Lyrics '
      'with LRC time tags come in synced. Or pick .lrc and .txt files, one '
      'song each. A song already in the catalog (same id, or same title and '
      'artist) is skipped, or gets the file’s lyrics with “Replace lyrics”.';
  static const chooseFiles = 'Choose files';
  static const downloadTemplate = 'Download a template';
  static const clear = 'Clear';
  static const importing = 'Importing…';
  static const lyricsLines = 'lines';
  static const added = 'Added';
  static const alreadyThere = 'Already there';
  static const replaced = 'Lyrics replaced';
  static const lockedThere = 'Already there, lyrics locked';
  static const whenThere = 'Songs already there:';
  static const skipThem = 'Skip';
  static const replaceLyrics = 'Replace lyrics';
  static const failed = 'Failed';
  static const problemNoTitle = 'No title';
  static const problemNoLyrics = 'No lyrics';
  static const problemBadId = 'The id must be lower-case words joined by -';
  static const problemBadYear = 'The year must be four digits';
  static const problemBadDuration = 'The duration must be m:ss';
  static const problemBadYoutube = 'Not a YouTube video link';
  static const problemBadTiming = 'The LRC times don’t fit the song';
  static const problemBadSong = 'Breaks the catalog’s rules';
  static String readyCount(int ready, int problems) =>
      '$ready ready to import'
      '${problems == 0 ? '' : ', $problems with problems (skipped)'}';
  static String importButton(int count) =>
      'Import $count song${count == 1 ? '' : 's'}';
  static String imported(int added, int replaced, int existing, int failed) =>
      'Added $added, replaced $replaced, already there $existing, '
      'failed $failed';
}
