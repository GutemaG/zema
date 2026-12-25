// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Zema';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navLibrary => 'Library';

  @override
  String get navContribute => 'Contribute';

  @override
  String get homeSettingsTooltip => 'Settings';

  @override
  String get comingSoonTitle => 'Coming soon';

  @override
  String get homeSearchTooltip => 'Search';

  @override
  String get homeShuffleAll => 'Shuffle all';

  @override
  String get homeContinueListening => 'Continue listening';

  @override
  String homeResumeFrom(String position) {
    return 'Resume from $position';
  }

  @override
  String get homeResume => 'Resume';

  @override
  String get homeRecentlyPlayed => 'Recently played';

  @override
  String get homeYourPlaylists => 'Your playlists';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get searchScopeAll => 'All';

  @override
  String get searchScopeSongs => 'Songs';

  @override
  String get searchScopeArtists => 'Artists';

  @override
  String get searchScopeAlbums => 'Albums';

  @override
  String get searchSeeAll => 'See all';

  @override
  String get searchRecentHeading => 'Recent searches';

  @override
  String get searchClearRecent => 'Clear all';

  @override
  String searchRemoveRecent(String query) {
    return 'Remove $query';
  }

  @override
  String get searchHintTitle => 'Find a song';

  @override
  String get searchHintMessage =>
      'Search by title, artist or album. Any keyboard works: “kidist” finds “ቅድስት”.';

  @override
  String get libraryAccessTitle => 'Play the music on your phone';

  @override
  String get libraryAccessMessage =>
      'Zema needs access to your audio files to list and play them. It reads audio files only, nothing else.';

  @override
  String get libraryAccessAllow => 'Allow';

  @override
  String get libraryAccessNotNow => 'Not now';

  @override
  String get libraryAccessDeniedTitle => 'Music access is off';

  @override
  String get libraryAccessDeniedMessage =>
      'Allow access to your audio files to see and play your music.';

  @override
  String get libraryAccessGrant => 'Grant access';

  @override
  String get libraryAccessSettingsMessage =>
      'Turn on music and audio access for Zema in your phone\'s settings.';

  @override
  String get libraryAccessOpenSettings => 'Open settings';

  @override
  String get libraryUnsupportedTitle => 'Not available on iOS yet';

  @override
  String get libraryUnsupportedMessage =>
      'Playing the music on your phone will come to iPhone in a later version.';

  @override
  String get libraryScanning => 'Looking for music on your phone…';

  @override
  String get libraryScanFailedTitle => 'Couldn\'t read your music';

  @override
  String get libraryScanFailedMessage =>
      'Something went wrong while reading your audio files.';

  @override
  String get libraryScanFailedSnack => 'Couldn\'t update your library';

  @override
  String get libraryEmptyTitle => 'No music found';

  @override
  String get libraryEmptyMessage => 'Songs saved on your phone appear here.';

  @override
  String get unknownArtist => 'Unknown artist';

  @override
  String get unknownAlbum => 'Unknown album';

  @override
  String get actionTryAgain => 'Try again';

  @override
  String librarySongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String get libraryTabTracks => 'Tracks';

  @override
  String get libraryTabFolders => 'Folders';

  @override
  String get libraryTabAlbums => 'Albums';

  @override
  String get libraryTabArtists => 'Artists';

  @override
  String get libraryTabFavorites => 'Favorites';

  @override
  String get libraryTabPlaylists => 'Playlists';

  @override
  String get librarySearchHint => 'Search songs, artists, albums';

  @override
  String get libraryClearSearch => 'Clear search';

  @override
  String get libraryNoResultsTitle => 'No matches';

  @override
  String get libraryNoResultsMessage =>
      'Try a different word or check the spelling.';

  @override
  String get librarySortTooltip => 'Sort';

  @override
  String get sortTitle => 'Title';

  @override
  String get sortArtist => 'Artist';

  @override
  String get sortAlbum => 'Album';

  @override
  String get sortDateAdded => 'Date added';

  @override
  String get sortDuration => 'Duration';

  @override
  String get sortAscending => 'Ascending';

  @override
  String get sortDescending => 'Descending';

  @override
  String get actionPlay => 'Play';

  @override
  String get actionShuffle => 'Shuffle';

  @override
  String get playerPlay => 'Play';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerNext => 'Next';

  @override
  String get playerPrevious => 'Previous';

  @override
  String get playerShuffleOn => 'Shuffle on';

  @override
  String get playerShuffleOff => 'Shuffle off';

  @override
  String get playerRepeatOff => 'Repeat off';

  @override
  String get playerRepeatAll => 'Repeat all';

  @override
  String get playerRepeatOne => 'Repeat one';

  @override
  String get playerClose => 'Close';

  @override
  String get playerNowPlaying => 'Now playing';

  @override
  String get playerOpen => 'Open Now Playing';

  @override
  String get playerSeek => 'Song position';

  @override
  String get playerNoLyricsInvite =>
      'No lyrics here yet.\nBe the first to add them.';

  @override
  String get playerNoLyrics => 'No lyrics for this song';

  @override
  String get playerFindingLyrics => 'Looking for lyrics by the song\'s sound…';

  @override
  String get playbackChannelName => 'Playback';

  @override
  String playerUnplayable(String title) {
    return 'Couldn\'t play $title';
  }

  @override
  String playerMiniLabel(String title, String artist) {
    return '$title, $artist';
  }

  @override
  String playerTrackPosition(String position, String duration) {
    return '$position of $duration';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeModeSystem => 'System';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get paletteNavy => 'Navy';

  @override
  String get paletteWine => 'Wine';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsLicenses => 'Open-source licenses';

  @override
  String get settingsPrivacy => 'Privacy policy';

  @override
  String get settingsTerms => 'Terms of use';

  @override
  String get settingsFeedback => 'Send feedback';

  @override
  String get feedbackKindPrompt => 'What is it about?';

  @override
  String get feedbackKindProblem => 'Something\'s wrong';

  @override
  String get feedbackKindIdea => 'An idea';

  @override
  String get feedbackKindOther => 'Something else';

  @override
  String get feedbackMessage => 'Your message';

  @override
  String get feedbackContact => 'Email or phone for a reply (optional)';

  @override
  String get feedbackPrivacyNote =>
      'We also send the app version, phone system and app language. Don\'t include passwords.';

  @override
  String get feedbackCrash => 'Include details of the last crash';

  @override
  String get feedbackCrashNote =>
      'Only the kind of error and where in the app it happened.';

  @override
  String get feedbackCrashShow => 'See the details';

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackSent => 'Thanks! We got your feedback.';

  @override
  String get feedbackOffline =>
      'No connection. Your message is still here, so try again.';

  @override
  String get feedbackLimited =>
      'You\'ve sent the most feedback for today. Try again tomorrow.';

  @override
  String get feedbackFailed => 'Couldn\'t send your feedback. Try again later.';

  @override
  String get errorNotFoundTitle => 'Page not found';

  @override
  String get errorNotFoundMessage =>
      'This page doesn\'t exist. Go back to Home to continue.';

  @override
  String get actionGoHome => 'Go home';

  @override
  String get actionDone => 'Done';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get queueTitle => 'Queue';

  @override
  String queueUpNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs up next',
      one: '1 song up next',
      zero: 'Nothing up next',
    );
    return '$_temp0';
  }

  @override
  String get queueClear => 'Clear queue';

  @override
  String queueRemoved(String title) {
    return 'Removed \"$title\" from the queue';
  }

  @override
  String get queueRemove => 'Remove from queue';

  @override
  String get queueReorder => 'Drag to reorder';

  @override
  String get sleepTitle => 'Sleep timer';

  @override
  String sleepMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get sleepEndOfSong => 'End of current song';

  @override
  String get sleepEndOfSongShort => 'End of song';

  @override
  String get sleepCustom => 'Custom…';

  @override
  String get sleepCustomTitle => 'Custom sleep timer';

  @override
  String get sleepCustomLabel => 'Minutes';

  @override
  String sleepCustomRange(int min, int max) {
    return 'Enter $min to $max minutes';
  }

  @override
  String sleepStopsIn(String time) {
    return 'Stops in $time';
  }

  @override
  String get sleepStopsAtEndOfSong => 'Stops at the end of this song';

  @override
  String get sleepCancel => 'Cancel timer';

  @override
  String get folderPhone => 'Phone';

  @override
  String get folderSdCard => 'SD card';

  @override
  String get folderHide => 'Hide folder';

  @override
  String folderMenu(String name) {
    return 'More options for $name';
  }

  @override
  String folderHidden(String name) {
    return '\"$name\" hidden';
  }

  @override
  String get foldersEmptyTitle => 'No folders';

  @override
  String get foldersEmptyMessage =>
      'Folders with music on your phone will show here.';

  @override
  String get folderGoneTitle => 'Folder not found';

  @override
  String get folderGoneMessage =>
      'This folder has no music now. It may have been hidden or emptied.';

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count albums',
      one: '1 album',
    );
    return '$_temp0';
  }

  @override
  String get variousArtists => 'Various artists';

  @override
  String get sortAlbumName => 'Name';

  @override
  String get sortYear => 'Year';

  @override
  String get albumsEmptyTitle => 'No albums';

  @override
  String get albumsEmptyMessage =>
      'Albums from your music files will show here.';

  @override
  String get albumGoneTitle => 'Album not found';

  @override
  String get albumGoneMessage => 'This album is no longer in your library.';

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artists',
      one: '1 artist',
    );
    return '$_temp0';
  }

  @override
  String get artistAlbums => 'Albums';

  @override
  String get artistSongs => 'Songs';

  @override
  String get artistsEmptyTitle => 'No artists';

  @override
  String get artistsEmptyMessage =>
      'Singers from your music files will show here.';

  @override
  String get artistGoneTitle => 'Artist not found';

  @override
  String get artistGoneMessage => 'This artist is no longer in your library.';

  @override
  String get actionCreate => 'Create';

  @override
  String get actionDelete => 'Delete';

  @override
  String songMenu(String title) {
    return 'More options for $title';
  }

  @override
  String get songPlayNext => 'Play next';

  @override
  String songPlayingNext(String title) {
    return '\"$title\" will play next';
  }

  @override
  String get songAddToQueue => 'Add to queue';

  @override
  String songAddedToQueue(String title) {
    return 'Added \"$title\" to the queue';
  }

  @override
  String get songAddToPlaylist => 'Add to playlist';

  @override
  String get songFavorite => 'Add to favorites';

  @override
  String get songUnfavorite => 'Remove from favorites';

  @override
  String songFavorited(String title) {
    return 'Added \"$title\" to favorites';
  }

  @override
  String songUnfavorited(String title) {
    return 'Removed \"$title\" from favorites';
  }

  @override
  String get songMatchLyrics => 'Match lyrics';

  @override
  String get songChangeLyrics => 'Change lyrics';

  @override
  String get songUnlinkLyrics => 'Unlink lyrics';

  @override
  String songLyricsLinked(String title) {
    return 'Showing the lyrics of $title';
  }

  @override
  String songLyricsUnlinked(String title) {
    return 'No lyrics for $title';
  }

  @override
  String get songGoToAlbum => 'Go to album';

  @override
  String get songGoToArtist => 'Go to artist';

  @override
  String get songHide => 'Hide song';

  @override
  String songHidden(String title) {
    return '\"$title\" is hidden';
  }

  @override
  String get songShare => 'Share';

  @override
  String get songShareFailed => 'Couldn\'t open sharing for this song';

  @override
  String get songShareLink => 'Share lyrics link';

  @override
  String get songShareLinkFailed => 'Couldn\'t open sharing';

  @override
  String get songShareClip => 'Share clip';

  @override
  String get songShareCard => 'Share lyrics card';

  @override
  String get cardPreview => 'Preview of the picture';

  @override
  String cardLinesHeading(int max) {
    return 'Lines, up to $max';
  }

  @override
  String get cardShapeSquare => 'Square';

  @override
  String get cardShapeTall => 'Tall';

  @override
  String get cardTextSize => 'Text size';

  @override
  String get cardAlignLeft => 'Left';

  @override
  String get cardOwnText => 'Your own text';

  @override
  String get cardOwnTextHint => 'Add a greeting, a name or anything you like';

  @override
  String get cardShowLink => 'Show the link on the card';

  @override
  String get cardMovePhoto => 'Drag the photo on the preview to move it';

  @override
  String get cardPhotoFailed => 'Zema can\'t use this photo. Try another one.';

  @override
  String get cardSaved => 'Saved to your gallery';

  @override
  String get cardSaveFailed => 'Couldn\'t save the picture';

  @override
  String get clipTitle => 'Share clip';

  @override
  String get clipPreview => 'Preview of the video';

  @override
  String get clipPlay => 'Play the clip';

  @override
  String get clipStop => 'Stop';

  @override
  String get clipStartEarlier => 'Start a second earlier';

  @override
  String get clipStartLater => 'Start a second later';

  @override
  String get clipEndEarlier => 'End a second earlier';

  @override
  String get clipEndLater => 'End a second later';

  @override
  String get clipWithoutSong => 'Without the song';

  @override
  String get clipWithoutSongHint =>
      'Silent, with the lyrics in time, for apps that mute music.';

  @override
  String get clipLines => 'Lines';

  @override
  String clipLinesHint(int max) {
    return 'These lyrics aren\'t synced, so the lines you pick show as one page. Up to $max.';
  }

  @override
  String get clipTabClip => 'Clip';

  @override
  String get clipTabLook => 'Look';

  @override
  String get clipReplayMotion => 'Show the line change again';

  @override
  String get clipLyricsStyle => 'Lyrics';

  @override
  String get clipStyleScroll => 'Scrolling';

  @override
  String get clipStyleLine => 'One line';

  @override
  String get clipAnimation => 'Animation';

  @override
  String get clipAnimationRise => 'Rise';

  @override
  String get clipAnimationFade => 'Fade';

  @override
  String get clipAnimationZoom => 'Zoom';

  @override
  String get clipAnimationOutIn => 'Out, then in';

  @override
  String get clipBackground => 'Background';

  @override
  String get clipBackgroundSong => 'Song colours';

  @override
  String get clipBackgroundCover => 'Blurred cover';

  @override
  String get clipBackgroundPhoto => 'Photo';

  @override
  String get clipBackgroundVideo => 'Video';

  @override
  String clipVideoStart(String time) {
    return 'Video starts at $time';
  }

  @override
  String get clipVideoFailed => 'Zema can\'t use this video. Try another one.';

  @override
  String get clipVideoStill =>
      'This phone couldn\'t play your video while making the clip, so it has a still picture.';

  @override
  String get clipVideoSound => 'Video sound';

  @override
  String get clipVideoSoundMuted => 'Muted';

  @override
  String get clipVideoSoundUnder => 'Plays softly under the song';

  @override
  String get clipVideoSoundOnly => 'Only the video\'s sound, without the song';

  @override
  String get clipVideoNoSound => 'This video has no sound';

  @override
  String get clipVideoSoundFailed =>
      'Zema couldn\'t use the video\'s sound in this clip.';

  @override
  String get clipBackgroundColor => 'Colour';

  @override
  String get clipBackgroundMixed => 'Mixed colours';

  @override
  String get clipMixBlend => 'Blend';

  @override
  String get clipMixGlow => 'Glow';

  @override
  String get clipMixWaves => 'Waves';

  @override
  String clipColorNumber(int number) {
    return 'Colour $number';
  }

  @override
  String get clipDim => 'Transparency';

  @override
  String clipDimPercent(int percent) {
    return '$percent %';
  }

  @override
  String get clipText => 'Text';

  @override
  String get clipTextSmall => 'Small';

  @override
  String get clipTextMedium => 'Medium';

  @override
  String get clipTextLarge => 'Large';

  @override
  String get clipTextTop => 'Top';

  @override
  String get clipTextCenter => 'Centre';

  @override
  String get clipDragToMove =>
      'Or drag the lyrics on the preview to place them anywhere';

  @override
  String get clipTextBottom => 'Bottom';

  @override
  String clipTextColorNumber(int number) {
    return 'Text colour $number';
  }

  @override
  String get clipTransliteration => 'Transliteration';

  @override
  String get clipDetails => 'Song details';

  @override
  String get clipDetailTitle => 'Title';

  @override
  String get clipDetailArtist => 'Artist';

  @override
  String get clipDetailAlbum => 'Album';

  @override
  String clipEditName(String name) {
    return 'Edit $name';
  }

  @override
  String get clipPictures => 'Pictures';

  @override
  String get clipAlbumPicture => 'Album picture';

  @override
  String get clipArtistPicture => 'Artist picture';

  @override
  String get clipPictureCover => 'Cover art';

  @override
  String get clipPictureNone => 'None';

  @override
  String get clipPicturePhoto => 'Your photo';

  @override
  String get clipPictureChoose => 'Choose a photo';

  @override
  String get clipPictureClear => 'Remove the photo';

  @override
  String get clipMark => 'Zema mark';

  @override
  String get clipStart => 'Start';

  @override
  String get clipEnd => 'End';

  @override
  String get clipStartAt => 'Start the clip at';

  @override
  String get clipEndAt => 'End the clip at';

  @override
  String get clipStartAtLine => 'Or start at a line';

  @override
  String get clipEndAfterLine => 'Or end after a line';

  @override
  String get clipMinutes => 'min';

  @override
  String get clipSeconds => 's';

  @override
  String clipUseTime(String time) {
    return 'Use $time';
  }

  @override
  String clipLength(int seconds) {
    return 'Length: $seconds s';
  }

  @override
  String clipLengthChoice(int seconds) {
    return '$seconds s';
  }

  @override
  String get clipMake => 'Make video';

  @override
  String clipMaking(int percent) {
    return 'Making the video… $percent%';
  }

  @override
  String get clipFailed => 'Couldn\'t make the video. Try again.';

  @override
  String get clipShare => 'Share';

  @override
  String get clipShareFailed => 'Couldn\'t open sharing';

  @override
  String get clipSave => 'Save';

  @override
  String get clipSaveFailed => 'Couldn\'t save the video';

  @override
  String get clipCopyright =>
      'Some apps mute or remove videos with copyrighted music.';

  @override
  String get favoritesEmptyTitle => 'No favorites yet';

  @override
  String get favoritesEmptyMessage =>
      'Tap the heart on Now Playing, or choose \"Add to favorites\" in a song\'s menu.';

  @override
  String get playlistNew => 'New playlist';

  @override
  String get playlistCreate => 'Create playlist';

  @override
  String get playlistCreateHint =>
      'Keep songs for a feast day or a service together';

  @override
  String get playlistRename => 'Rename playlist';

  @override
  String get playlistName => 'Name';

  @override
  String get playlistDescription => 'Description (optional)';

  @override
  String get playlistNameRequired => 'Enter a name';

  @override
  String get playlistNameTaken => 'You already have a playlist with this name';

  @override
  String playlistMenu(String name) {
    return 'More options for $name';
  }

  @override
  String get playlistDelete => 'Delete playlist';

  @override
  String get playlistDeleteTitle => 'Delete playlist?';

  @override
  String playlistDeleteMessage(String name) {
    return '\"$name\" will be deleted. The songs stay on your phone.';
  }

  @override
  String get playlistGoneTitle => 'Playlist not found';

  @override
  String get playlistGoneMessage => 'This playlist was deleted.';

  @override
  String get playlistAddSongs => 'Add songs';

  @override
  String get playlistEmptyTitle => 'No songs yet';

  @override
  String get playlistEmptyMessage =>
      'Tap \"Add songs\" to pick songs from your library.';

  @override
  String get playlistRemove => 'Remove from playlist';

  @override
  String playlistRemoved(String title) {
    return 'Removed \"$title\" from the playlist';
  }

  @override
  String playlistAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count songs',
      one: 'Add 1 song',
      zero: 'Add songs',
    );
    return '$_temp0';
  }

  @override
  String get playlistInPlaylist => 'Already in the playlist';

  @override
  String selectionCount(int count) {
    return '$count selected';
  }

  @override
  String get selectionClose => 'End selection';

  @override
  String get selectionSelectAll => 'Select all';

  @override
  String selectionAddToPlaylistTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count songs to a playlist',
      one: 'Add 1 song to a playlist',
    );
    return '$_temp0';
  }

  @override
  String selectionAddedToPlaylist(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count songs to $name',
      one: 'Added 1 song to $name',
      zero: 'All already in $name',
    );
    return '$_temp0';
  }

  @override
  String selectionAddedToQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count songs to the queue',
      one: 'Added 1 song to the queue',
    );
    return '$_temp0';
  }

  @override
  String selectionFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count songs to favorites',
      one: 'Added 1 song to favorites',
    );
    return '$_temp0';
  }

  @override
  String selectionUnfavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Removed $count songs from favorites',
      one: 'Removed 1 song from favorites',
    );
    return '$_temp0';
  }

  @override
  String selectionHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs hidden',
      one: '1 song hidden',
    );
    return '$_temp0';
  }

  @override
  String get autoPlaylistsHeading => 'Auto playlists';

  @override
  String get autoRecentlyAdded => 'Recently added';

  @override
  String get autoMostPlayed => 'Most played';

  @override
  String get autoRecentlyPlayed => 'Recently played';

  @override
  String get autoRecentlyAddedEmptyTitle => 'Nothing new';

  @override
  String get autoRecentlyAddedEmptyMessage =>
      'Songs added to your phone in the last 30 days show up here.';

  @override
  String get autoPlayedEmptyTitle => 'Nothing played yet';

  @override
  String get autoMostPlayedEmptyMessage =>
      'The songs you play most show up here.';

  @override
  String get autoRecentlyPlayedEmptyMessage =>
      'The songs you play show up here, latest first.';

  @override
  String get settingsSectionLibrary => 'Library';

  @override
  String get settingsHiddenFolders => 'Hidden folders';

  @override
  String get settingsHiddenSongs => 'Hidden songs';

  @override
  String get settingsRescan => 'Rescan library';

  @override
  String get settingsRescanning => 'Scanning…';

  @override
  String settingsRescanDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Found $count songs',
      one: 'Found 1 song',
    );
    return '$_temp0';
  }

  @override
  String get settingsMinDuration => 'Ignore audio shorter than';

  @override
  String get settingsOff => 'Off';

  @override
  String settingsSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get actionUnhide => 'Unhide';

  @override
  String get hiddenFoldersEmptyTitle => 'No hidden folders';

  @override
  String get hiddenFoldersEmptyMessage =>
      'Hide a folder from its menu in Library → Folders.';

  @override
  String get hiddenSongsEmptyTitle => 'No hidden songs';

  @override
  String get hiddenSongsEmptyMessage => 'Hide a song from its menu.';

  @override
  String get settingsSectionPlayback => 'Playback';

  @override
  String get settingsSleepDefault => 'Sleep timer default';

  @override
  String get settingsNone => 'None';

  @override
  String get settingsPauseOnUnplug => 'Pause when headphones are unplugged';

  @override
  String get settingsInterruptions => 'When another app plays sound';

  @override
  String get settingsInterruptionsPause => 'Pause';

  @override
  String get settingsInterruptionsDuck => 'Lower volume';

  @override
  String get settingsInterruptionsNote => 'Calls always pause.';

  @override
  String get settingsGapless => 'Gapless playback';

  @override
  String get playerShowLyrics => 'Show lyrics';

  @override
  String get playerShowArtwork => 'Show artwork';

  @override
  String get lyricsChorus => 'Chorus';

  @override
  String get lyricsInstrumental => 'Music only';

  @override
  String get lyricsShowTransliteration => 'Show Translations';

  @override
  String get lyricsTextSize => 'Text size';

  @override
  String get lyricsTextSmaller => 'Smaller text';

  @override
  String get lyricsTextLarger => 'Larger text';

  @override
  String get lyricsSyncOffset => 'Sync timing';

  @override
  String get lyricsOffsetEarlier => 'Show lines earlier';

  @override
  String get lyricsOffsetLater => 'Show lines later';

  @override
  String get lyricsOffsetReset => 'Reset timing';

  @override
  String get songFloatLyrics => 'Float lyrics';

  @override
  String get songFloatLyricsAllow =>
      'Allow Zema to display over other apps, then try again';

  @override
  String get settingsFloatLyrics => 'Float lyrics when I leave Zema';

  @override
  String get songViewLyrics => 'View lyrics';

  @override
  String get searchScopeLyrics => 'Lyrics';

  @override
  String get songDetailLyricsTab => 'Lyrics';

  @override
  String get songDetailInfoTab => 'Info';

  @override
  String get songDetailNotOnPhone => 'Not on this phone';

  @override
  String get songPlayVideo => 'Play video';

  @override
  String get songAddVideoLink => 'Add a YouTube link';

  @override
  String get songDetailAlbum => 'Album';

  @override
  String get songDetailArtist => 'Artist';

  @override
  String get songDetailSource => 'Source';

  @override
  String get songSourceBundled => 'Bundled sample';

  @override
  String get songSourceLocal => 'Your phone';

  @override
  String get lyricsVerse => 'Verse';

  @override
  String lyricsRepeat(String section, int count) {
    return '$section × $count';
  }

  @override
  String get settingsSectionLyrics => 'Lyrics';

  @override
  String get settingsLyricsDefaultOffset => 'Default sync timing';

  @override
  String get settingsLyricsDefaultOffsetNote =>
      'Songs you\'ve adjusted in Now Playing keep their own timing.';

  @override
  String get catalogRefreshFailed =>
      'Couldn\'t update the song list. Check your connection.';

  @override
  String get catalogNotConfigured =>
      'The song list isn\'t available in this build.';

  @override
  String get lyricsOfflineTitle => 'You\'re offline';

  @override
  String get lyricsOfflineMessage =>
      'These lyrics haven\'t been downloaded yet. Connect to the internet and try again.';

  @override
  String get lyricsLoadFailedTitle => 'Couldn\'t load the lyrics';

  @override
  String get lyricsLoadFailedMessage =>
      'Something went wrong getting these lyrics. Try again in a moment.';

  @override
  String get lyricsPreviewOffline =>
      'Offline: these lyrics aren\'t downloaded yet';

  @override
  String get searchCatalogOffline =>
      'Offline: showing lyrics saved on this phone';

  @override
  String get searchCatalogFailed => 'Couldn\'t search the catalog';

  @override
  String get settingsLyricsDownloaded => 'Downloaded lyrics';

  @override
  String settingsLyricsDownloadedValue(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0 · $size';
  }

  @override
  String get settingsLyricsDownloadedNone => 'None yet';

  @override
  String get settingsLyricsDownloadAll => 'Download all lyrics for offline';

  @override
  String get settingsLyricsDownloadChecking => 'Checking the song list…';

  @override
  String settingsLyricsDownloadProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get settingsLyricsDownloadDone => 'All lyrics downloaded';

  @override
  String settingsLyricsDownloadCancelled(int done, int total) {
    return 'Cancelled: $done of $total saved';
  }

  @override
  String settingsLyricsDownloadOffline(int done, int total) {
    return 'Stopped: check your connection. $done of $total saved';
  }

  @override
  String settingsLyricsDownloadFailed(int done, int total) {
    return 'Stopped: something went wrong. $done of $total saved';
  }

  @override
  String get settingsLyricsDownloadUnavailable => 'Not available in this build';

  @override
  String get settingsLyricsClear => 'Clear downloaded lyrics';

  @override
  String get settingsLyricsClearTitle => 'Clear downloaded lyrics?';

  @override
  String get settingsLyricsClearMessage =>
      'Songs will download again when you open them online. Your matched songs stay matched.';

  @override
  String get settingsLyricsClearConfirm => 'Clear';

  @override
  String get songDetailRecordingsTab => 'Recordings';

  @override
  String get songDetailMoreOptions => 'More options';

  @override
  String get songRecordingsEmpty => 'No recordings yet';

  @override
  String get songRecordingSynced => 'Synced';

  @override
  String get songRecordingTextOnly => 'Text only';

  @override
  String get songRecordingUsed => 'Used for lyrics';

  @override
  String get reportLyrics => 'Report wrong lyrics';

  @override
  String get reportReasonPrompt => 'What\'s wrong?';

  @override
  String get reportReasonWrongWords => 'Wrong words';

  @override
  String get reportReasonWrongTiming => 'Wrong timing';

  @override
  String get reportReasonWrongSong => 'Wrong song';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get reportNote => 'Note (optional)';

  @override
  String get reportSend => 'Send';

  @override
  String get reportSent => 'Thanks, we\'ll take a look';

  @override
  String get reportQueued => 'You\'re offline, so it\'ll be sent later';

  @override
  String get reportLimited =>
      'You\'ve sent the most reports for today. Try again tomorrow.';

  @override
  String get reportFailed => 'Couldn\'t send the report';

  @override
  String get accountChoiceTitle => 'Welcome to Zema';

  @override
  String get accountChoiceMessage =>
      'Everything works without an account. Sign in with Google to get more:';

  @override
  String get accountBenefitContribute => 'Add and fix lyrics for everyone';

  @override
  String get accountBenefitBackup =>
      'Back up your favorites, playlists and settings';

  @override
  String get accountBenefitRestore => 'Get them back on a new phone';

  @override
  String get accountContinueAsGuest => 'Continue as guest';

  @override
  String get accountSignIn => 'Sign in';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInHeading => 'Sign in to Zema';

  @override
  String get signInWithGoogle => 'Continue with Google';

  @override
  String get signInGoogleNote =>
      'Your Google name and photo are used for your profile. You can change the name later.';

  @override
  String get signInOffline => 'No connection. Try again when you\'re online.';

  @override
  String get signInFailed => 'Couldn\'t sign in. Try again.';

  @override
  String get homeProfileTooltip => 'Profile';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileGuestName => 'Guest';

  @override
  String get profileSignInCardTitle => 'Sign in to do more';

  @override
  String get profileRoleContributor => 'Contributor';

  @override
  String get profileRoleModerator => 'Moderator';

  @override
  String get profileRoleAdmin => 'Admin';

  @override
  String get profileSectionGeneral => 'General';

  @override
  String get profileSectionAccount => 'Account';

  @override
  String get profileEditName => 'Edit name';

  @override
  String get profileNameLabel => 'Display name';

  @override
  String get profileNameOffline => 'No connection. Your name wasn\'t changed.';

  @override
  String get profileNameFailed => 'Couldn\'t save your name. Try again.';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profileSignOutTitle => 'Sign out?';

  @override
  String get profileSignOutMessage =>
      'Your songs, playlists and favorites stay on this phone.';

  @override
  String get profileDeleteAccount => 'Delete account';

  @override
  String get profileDeleteTitle => 'Delete your account?';

  @override
  String get profileDeleteMessage =>
      'This deletes your Zema account, your profile and your cloud backup. Lyrics you contributed stay, without your name.\n\nSongs, playlists and favorites on this phone stay.';

  @override
  String get profileDeleteContinue => 'Continue';

  @override
  String get profileDeleteConfirmTitle => 'This can\'t be undone';

  @override
  String get profileDeleteConfirmMessage =>
      'Your account and cloud backup will be deleted now, and you\'ll be signed out.';

  @override
  String get profileDeleting => 'Deleting your account…';

  @override
  String get profileDeleteOffline =>
      'No connection. Your account wasn\'t deleted.';

  @override
  String get profileDeleteFailed =>
      'Couldn\'t delete your account. Try again later.';

  @override
  String get signInPromptTitle => 'Sign in to continue';

  @override
  String get signInPromptNotNow => 'Not now';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsAccountBackup => 'Account & backup';

  @override
  String get backupSignInReason =>
      'Sign in with Google to back up your favorites, playlists and settings, and get them back on a new phone.';

  @override
  String get backupTitle => 'Backup & sync';

  @override
  String get backupIncludedTitle => 'What\'s backed up';

  @override
  String get backupIncluded =>
      'Favorites, playlists, the lyrics you chose for songs, hidden folders and songs, and your settings.';

  @override
  String get backupNotIncludedTitle => 'Not backed up';

  @override
  String get backupNotIncluded =>
      'Your audio files, play history and downloaded lyrics. On a new phone, songs are found again by their title, artist, length and file name.';

  @override
  String get backupSectionStatus => 'Backup';

  @override
  String get backupLast => 'Last backup';

  @override
  String get backupNever => 'Never';

  @override
  String backupLastAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String get backupNow => 'Back up now';

  @override
  String get backupAuto => 'Auto backup';

  @override
  String get backupAutoNote => 'Daily on Wi-Fi';

  @override
  String get backupErrorOffline => 'The last backup failed: no connection.';

  @override
  String get backupErrorFailed => 'The last backup failed. Try again later.';

  @override
  String get backupErrorOther =>
      'The cloud has a backup from another phone. Back up now to replace it.';

  @override
  String get backupDone => 'Backed up';

  @override
  String get backupOffline => 'No connection. Your backup wasn\'t changed.';

  @override
  String get backupFailed => 'Backup failed. Your backup wasn\'t changed.';

  @override
  String get backupReplaceTitle => 'Replace the cloud backup?';

  @override
  String backupReplaceMessage(String date) {
    return 'The backup from $date was made on another phone, or kept when you started fresh. Backing up now replaces it with this phone\'s library.';
  }

  @override
  String get backupReplace => 'Replace';

  @override
  String get restoreTitle => 'Restore';

  @override
  String get restoreLoading => 'Looking for your backup…';

  @override
  String restoreFound(String date, String favorites, String playlists) {
    return 'We found your backup from $date: $favorites, $playlists, settings.';
  }

  @override
  String restoreCountFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favorites',
      one: '1 favorite',
    );
    return '$_temp0';
  }

  @override
  String restoreCountPlaylists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count playlists',
      one: '1 playlist',
    );
    return '$_temp0';
  }

  @override
  String get restoreMergeNote =>
      'Restoring adds them to what\'s on this phone, and replaces your settings. Nothing here is removed.';

  @override
  String get restoreAction => 'Restore';

  @override
  String get restoreStartFresh => 'Start fresh';

  @override
  String get restoreStartFreshNote =>
      'Start fresh keeps your backup in the cloud and changes nothing here.';

  @override
  String get restoreNone => 'There\'s no backup for this account yet.';

  @override
  String get restoreOffline => 'No connection. Try again when you\'re online.';

  @override
  String get restoreFailed => 'Couldn\'t restore your backup. Try again later.';

  @override
  String get restoreNewer =>
      'This backup was made by a newer version of Zema. Update the app to restore it.';

  @override
  String get restoreRetry => 'Try again';

  @override
  String get restoreWaitingForScan => 'Finding the songs on this phone…';

  @override
  String get restoreRunning => 'Restoring…';

  @override
  String get restoreDoneTitle => 'Restored';

  @override
  String restoreDoneFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favorites added',
      one: '1 favorite added',
    );
    return '$_temp0';
  }

  @override
  String restoreDonePlaylists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs added to playlists',
      one: '1 song added to playlists',
    );
    return '$_temp0';
  }

  @override
  String restoreDoneChoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lyrics choices added',
      one: '1 lyrics choice added',
    );
    return '$_temp0';
  }

  @override
  String get restoreDoneSettings => 'Settings restored';

  @override
  String restoreNotFoundTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs aren\'t on this phone',
      one: '1 song isn\'t on this phone',
    );
    return '$_temp0';
  }

  @override
  String get restoreNotFoundNote =>
      'They\'re kept, and added as soon as they show up on this phone.';

  @override
  String get restoreDone => 'Done';

  @override
  String get backupRestore => 'Restore from backup';

  @override
  String get contributeSubtitle => 'Help everyone sing along';

  @override
  String get contributeHowTitle => 'How contributing works';

  @override
  String get contributeStepLyrics => 'Write the lyrics';

  @override
  String get contributeStepLyricsBody =>
      'Type or paste the words. Mark verses and the chorus.';

  @override
  String get contributeStepRecording => 'Link a recording';

  @override
  String get contributeStepRecordingBody =>
      'A YouTube link, a Telegram audio, or a file on your phone.';

  @override
  String get contributeStepSync => 'Sync the lines';

  @override
  String get contributeStepSyncBody =>
      'Play the song and tap when each line starts.';

  @override
  String get contributeStepReview => 'Review';

  @override
  String get contributeStepReviewBody =>
      'A moderator checks it, then everyone can sing along.';

  @override
  String get contributeAddLyrics => 'Add lyrics';

  @override
  String get contributeNoBackend =>
      'Your lyrics stay on this phone. This version of the app can\'t send them to the online catalog.';

  @override
  String get contributeDraftsTitle => 'Drafts';

  @override
  String get contributeDraftUntitled => 'Untitled';

  @override
  String contributeDraftSubtitle(String step, String time) {
    return '$step · $time';
  }

  @override
  String get contributeDraftDelete => 'Delete draft';

  @override
  String get contributeDraftDeleteTitle => 'Delete this draft?';

  @override
  String contributeDraftDeleteMessage(String title) {
    return '“$title” will be deleted from this phone.';
  }

  @override
  String get contributeDraftGone => 'This draft no longer exists.';

  @override
  String get contributeFieldTitle => 'Title';

  @override
  String get contributeFieldTransliteration =>
      'Title in Latin letters (optional)';

  @override
  String get contributeFieldArtist => 'Artist or choir';

  @override
  String get contributeFieldAlbum => 'Album (optional)';

  @override
  String get contributeTitleRequired => 'Enter the song\'s title';

  @override
  String get contributeTitleTooLong => 'Keep the title under 200 characters';

  @override
  String get contributeFieldTooLong =>
      'Keep the transliteration, artist and album under 200 characters each.';

  @override
  String get contributeSavedOnPhone => 'Saved on this phone as you type';

  @override
  String contributeBlockVerse(int n) {
    return 'Verse $n';
  }

  @override
  String contributeBlockChorusN(int n) {
    return 'Chorus $n';
  }

  @override
  String get contributeBlockBridge => 'Bridge';

  @override
  String contributeBlockBridgeN(int n) {
    return 'Bridge $n';
  }

  @override
  String get contributeBlockOther => 'Other';

  @override
  String contributeBlockOtherN(int n) {
    return 'Other $n';
  }

  @override
  String get contributeBlockKind => 'Block type';

  @override
  String get contributeBlockMenu => 'Block options';

  @override
  String get contributeBlockMoveUp => 'Move up';

  @override
  String get contributeBlockMoveDown => 'Move down';

  @override
  String get contributeBlockShowLatin => 'Add Latin letters';

  @override
  String get contributeBlockHideLatin => 'Hide Latin letters';

  @override
  String get contributeBlockLatin => 'In Latin letters (optional)';

  @override
  String get contributeBlockLatinHelp =>
      'One row for each line above, in the same order.';

  @override
  String get contributeBlockDelete => 'Delete block';

  @override
  String contributeBlockDeleteTitle(String block) {
    return 'Delete $block?';
  }

  @override
  String contributeBlockDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Its lines will be deleted, and its $count places in the play order are taken out.',
      one: 'Its lines will be deleted, and it\'s taken out of the play order.',
      zero: 'Its lines will be deleted.',
    );
    return '$_temp0';
  }

  @override
  String get contributeBlockHint => 'Type the lines, one per row';

  @override
  String get contributeBlockBlankLine =>
      'Remove empty rows. To start a new part, add a block.';

  @override
  String contributeLineTooLong(int max) {
    return 'Keep each line under $max characters';
  }

  @override
  String contributeTooManyLines(int max) {
    return 'Songs can have up to $max written lines.';
  }

  @override
  String get contributeChorusHint =>
      'Write the chorus once. Then add it to the play order every time it\'s sung.';

  @override
  String get contributeAddBlock => 'Add block';

  @override
  String get contributePasteAll => 'Paste all text';

  @override
  String get contributePasteHelp =>
      'Paste the whole song. A blank line starts a new block, and a block that comes again becomes the chorus.';

  @override
  String get contributePasteReplaces => 'This replaces the blocks you have.';

  @override
  String get contributePasteSplit => 'Split into blocks';

  @override
  String contributePasted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blocks made. Check their types and the play order.',
      one: '1 block made. Check its type and the play order.',
    );
    return '$_temp0';
  }

  @override
  String get contributePlayOrder => 'Play order';

  @override
  String get contributePlayOrderHelp => 'Tap an entry to move or remove it.';

  @override
  String contributePlayOrderEntry(int n) {
    return 'Entry $n of the play order';
  }

  @override
  String get contributePlayOrderAdd => 'Add';

  @override
  String get contributePlayOrderEarlier => 'Move earlier';

  @override
  String get contributePlayOrderLater => 'Move later';

  @override
  String get contributePlayOrderRemove => 'Remove';

  @override
  String get contributePlayOrderEmpty =>
      'Add at least one block to the play order.';

  @override
  String get contributeNextRecording => 'Next: link a recording';

  @override
  String get contributeRecordingTitle =>
      'Which recording are these lyrics for?';

  @override
  String get contributeRecordingBody =>
      'Timings belong to one performance. Pick the one you\'ll sync with.';

  @override
  String get contributeRecordingLocal => 'A song on this phone';

  @override
  String get contributeRecordingYoutube => 'A YouTube link';

  @override
  String get contributeRecordingShared => 'An audio from Telegram';

  @override
  String get contributeRecordingArtist => 'Artist or choir in this recording';

  @override
  String get contributeChooseSong => 'Choose a song';

  @override
  String get contributeChange => 'Change';

  @override
  String get contributeNoSongs => 'No songs on this phone yet.';

  @override
  String get contributeYoutubeLink => 'YouTube link';

  @override
  String get contributeYoutubeBadLink =>
      'This isn\'t a link to one video. Copy the link from the video\'s Share button.';

  @override
  String get contributeYoutubeTitle => 'Video title';

  @override
  String get contributeYoutubeOffline =>
      'Couldn\'t look up the video. Type its title, or try again online.';

  @override
  String get contributeYoutubeDuration => 'Length (optional)';

  @override
  String get contributeYoutubeBadDuration =>
      'Type the length as minutes:seconds, like 4:05';

  @override
  String get contributeSharedHow =>
      'In Telegram, open the audio\'s menu, tap Share, and choose Zema. It opens here.';

  @override
  String get contributeNextSync => 'Next: sync the lines';

  @override
  String get contributeNextReview => 'Next: review';

  @override
  String get contributeBack => 'Back';

  @override
  String get contributeSkipRecording => 'Skip, lyrics only';

  @override
  String get contributeLyricsFirst => 'Finish the lyrics first.';

  @override
  String get contributeStepLater => 'This step is coming in the next update.';

  @override
  String get contributeShareNeedsBackend =>
      'Contributing needs the online catalog, which this version of the app doesn\'t have.';

  @override
  String get contributeSyncNoAudio =>
      'This recording isn\'t on this phone any more, so it can\'t be played for syncing.';

  @override
  String get contributeSyncChooseRecording => 'Choose another recording';

  @override
  String get contributeSyncTapHint => 'Tap when this line starts';

  @override
  String get contributeSyncEarlier => '0.1 s earlier (hold to keep moving)';

  @override
  String get contributeSyncLater => '0.1 s later (hold to keep moving)';

  @override
  String get contributeSyncRedo => 'Redo from here';

  @override
  String get contributeSyncUndo => 'Undo last tap';

  @override
  String get contributeSyncSkip => 'Skip, send text only';

  @override
  String get contributeSyncTap => 'Tap — next line';

  @override
  String get contributeSyncPressPlay => 'Play to start';

  @override
  String get contributeSyncBack5 => '−5 s';

  @override
  String get contributeSyncForward5 => '+5 s';

  @override
  String get contributeSyncSpeedNormal => '1×';

  @override
  String get contributeSyncSpeedSlow => '0.75×';

  @override
  String get contributeSyncList => 'List';

  @override
  String get contributeSyncFocus => 'Focus';

  @override
  String get contributeSyncPreview => 'Preview';

  @override
  String get contributeSyncEndPreview => 'Back to syncing';

  @override
  String get contributeSyncHearIt => 'Tap when you hear it';

  @override
  String contributeSyncTimedAt(String time) {
    return '✓ $time';
  }

  @override
  String get contributeSyncAllTimed =>
      'Every line has a time. Check it with Preview.';

  @override
  String get contributeSyncMore => 'More';

  @override
  String get contributeReviewIntro =>
      'Check everything, then send it. A moderator checks it before everyone can see it.';

  @override
  String get contributeReviewSong => 'Song';

  @override
  String get contributeReviewLyrics => 'Lyrics';

  @override
  String get contributeReviewRecording => 'Recording';

  @override
  String get contributeReviewSync => 'Timings';

  @override
  String get contributeReviewEdit => 'Edit';

  @override
  String get contributeReviewEditSong => 'Edit song details';

  @override
  String get contributeReviewEditLyrics => 'Edit lyrics';

  @override
  String get contributeReviewEditRecording => 'Edit recording';

  @override
  String get contributeReviewEditSync => 'Edit timings';

  @override
  String get contributeReviewNoRecording => 'No recording. Lyrics only.';

  @override
  String get contributeReviewYoutubeVideo => 'YouTube video';

  @override
  String get contributeReviewSynced => 'Synced';

  @override
  String get contributeReviewTextOnly => 'Text only';

  @override
  String get contributeSubmit => 'Send';

  @override
  String get contributeSubmitSending => 'Sending';

  @override
  String get contributeSubmitSent =>
      'Sent for review. Its lyrics show on this phone now, and for everyone once a moderator approves them.';

  @override
  String get contributeSubmitOffline =>
      'You\'re offline, so it wasn\'t sent. Your draft is kept. Try again when you\'re online.';

  @override
  String get contributeSubmitFailed =>
      'The server had a problem, so it wasn\'t sent. Your draft is kept. Try again.';

  @override
  String get contributeSubmitSignIn =>
      'You\'re signed out, so it wasn\'t sent. Sign in again, then send it. Your draft is kept.';

  @override
  String contributeSubmitTooManyOpen(int max) {
    return 'You already have $max contributions waiting for review, the most allowed. Send this one once some are reviewed. Your draft is kept.';
  }

  @override
  String contributeSubmitTooManyToday(int max) {
    return 'You can send up to $max contributions a day. Your draft is kept. Send it tomorrow.';
  }

  @override
  String get contributeSubmitFixLyrics =>
      'Something in the lyrics isn\'t right. Check them, then send again.';

  @override
  String get contributeSubmitFixRecording =>
      'Something about the recording isn\'t right. Check it, then send again.';

  @override
  String get contributeSubmitFixSync =>
      'The timings don\'t fit the lyrics or the recording. Sync again, then send.';

  @override
  String get contributeSubmitRefused =>
      'The server didn\'t accept it. Your draft is kept. Check each step and try again.';

  @override
  String get lyricsPendingReview => 'Pending review';

  @override
  String get contributeSimilarTitle => 'A similar song exists';

  @override
  String get contributeSimilarHelp =>
      'If it\'s the same song, add your recording to it or suggest a correction instead.';

  @override
  String get contributeSimilarAddRecording => 'Add a recording';

  @override
  String get contributeSimilarCorrect => 'Suggest a correction';

  @override
  String get contributeSimilarIgnore => 'Not the same song';

  @override
  String get contributeSimilarUnavailable =>
      'Couldn\'t open that song. Check your connection and try again.';

  @override
  String get contributeEntryAddSongLyrics => 'Add this song\'s lyrics';

  @override
  String get contributeEntryLinkRecording => 'Link a recording';

  @override
  String get contributeEntrySyncRecording => 'Sync this recording';

  @override
  String get contributeCorrectionSuggest => 'Suggest a correction';

  @override
  String get contributeCorrectionNote =>
      'You\'re correcting the catalog\'s lyrics. Change only what\'s wrong; a moderator checks it.';

  @override
  String get contributeCorrectionChanges => 'Changed lines';

  @override
  String get contributeCorrectionNoChanges => 'No lines changed.';

  @override
  String get contributeCorrectionAdded => 'Added';

  @override
  String get contributeCorrectionRemoved => 'Removed';

  @override
  String get contributeCorrectionChanged => 'Changed';

  @override
  String get contributeCorrectionLosesTimings =>
      'The number of sung lines changes, so these recordings lose their timings until someone syncs them again:';

  @override
  String get contributeFlowRecordingTitle => 'Link a recording';

  @override
  String get contributeFlowSyncTitle => 'Sync a recording';

  @override
  String get myContributionsTitle => 'My contributions';

  @override
  String get myContributionsPending => 'Pending';

  @override
  String get myContributionsApproved => 'Live';

  @override
  String get myContributionsNeedsChanges => 'Needs changes';

  @override
  String get myContributionsRejected => 'Rejected';

  @override
  String get myContributionsEmpty => 'Nothing here.';

  @override
  String get myContributionsOffline =>
      'Couldn\'t load your contributions. Check your connection.';

  @override
  String myContributionsSent(String date) {
    return 'Sent $date';
  }

  @override
  String myContributionsReviewed(String date) {
    return 'Reviewed $date';
  }

  @override
  String myContributionsComment(String note) {
    return 'Comment: $note';
  }

  @override
  String myContributionsReason(String note) {
    return 'Reason: $note';
  }

  @override
  String get myContributionsEdit => 'Edit and resend';

  @override
  String get myContributionsEditUnavailable =>
      'This one can only be edited on the phone it was sent from.';

  @override
  String get myContributionsNew => 'New updates';

  @override
  String get contributionKindNewSong => 'New song';

  @override
  String get contributionKindCorrection => 'Correction';

  @override
  String get contributionKindRecording => 'Recording';

  @override
  String get contributionKindSync => 'Sync';

  @override
  String contributionApprovedMessage(String title) {
    return '“$title” was approved.';
  }

  @override
  String contributionNeedsChangesMessage(String title) {
    return '“$title” needs changes.';
  }

  @override
  String contributionRejectedMessage(String title) {
    return '“$title” was rejected.';
  }

  @override
  String get actionView => 'View';

  @override
  String get profileStatLyrics => 'Lyrics added';

  @override
  String get profileStatSynced => 'Synced';

  @override
  String get profileStatApproved => 'Approved';

  @override
  String get reviewQueueTitle => 'Review queue';

  @override
  String reviewQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to review',
      one: '1 to review',
      zero: 'Nothing to review',
    );
    return '$_temp0';
  }

  @override
  String get reviewQueueAll => 'All';

  @override
  String get reviewQueueEmpty => 'Nothing waiting for review.';

  @override
  String get reviewQueueOffline =>
      'Couldn\'t load the queue. Check your connection.';

  @override
  String reviewQueueBy(String name, String date) {
    return '$name · $date';
  }

  @override
  String get reviewQueueResent => 'Sent again after changes';

  @override
  String reviewItemPreviousNote(String note) {
    return 'Last comment: $note';
  }

  @override
  String get reviewItemOlderVersion =>
      'Based on an older version of this song. Check the changes still fit.';

  @override
  String get reviewItemYoutube => 'YouTube video';

  @override
  String get reviewItemOpenYoutube => 'Open in YouTube';

  @override
  String get reviewItemPreview => 'Preview timing';

  @override
  String get reviewItemStop => 'Stop';

  @override
  String get reviewItemChecklist => 'Checklist';

  @override
  String get reviewCheckLyrics => 'The lyrics are complete and spelled right';

  @override
  String get reviewCheckDetails => 'The title and artist are right';

  @override
  String get reviewCheckContent => 'No ads, links or personal details';

  @override
  String get reviewCheckRecording => 'The recording is this song';

  @override
  String get reviewCheckTiming => 'Lines light up as they\'re sung';

  @override
  String get reviewApprove => 'Approve';

  @override
  String get reviewRequestChanges => 'Request changes';

  @override
  String get reviewReject => 'Reject';

  @override
  String get reviewNoteChangesTitle => 'What needs changing?';

  @override
  String get reviewNoteRejectTitle => 'Why reject it?';

  @override
  String get reviewNoteHint => 'The contributor sees this.';

  @override
  String get reviewSend => 'Send';

  @override
  String get reviewApproved => 'Approved.';

  @override
  String get reviewChangesRequested => 'Sent back for changes.';

  @override
  String get reviewAlreadyReviewed => 'Someone else already reviewed this.';

  @override
  String get reviewOffline => 'No connection. Nothing was sent.';

  @override
  String get reviewFailed => 'Couldn\'t send the review. Try again.';

  @override
  String get songInfoTitle => 'Edit song info';

  @override
  String get songInfoFieldTitle => 'Title';

  @override
  String get songInfoFieldArtist => 'Artist';

  @override
  String get songInfoFieldAlbum => 'Album';

  @override
  String get songInfoFieldTrackNumber => 'Track number';

  @override
  String get songInfoTitleRequired => 'A song needs a title.';

  @override
  String get songInfoChooseCover => 'Choose cover';

  @override
  String get songInfoRemoveCover => 'Remove cover';

  @override
  String get songInfoReset => 'Reset to file\'s info';

  @override
  String get songInfoNote =>
      'Save keeps these changes in Zema only. To change the file too, use Save to the music file below.';

  @override
  String get songInfoSaved => 'Song info saved.';

  @override
  String get songInfoResetDone => 'Back to the file\'s info.';

  @override
  String get contributeSaveLocal => 'Save on this phone';

  @override
  String get contributeSavedLocal =>
      'Saved on this phone. The lyrics show when you play this song, and only you see them.';

  @override
  String get contributeReviewGuest =>
      'You can save these lyrics on this phone without an account. To share them with everyone, sign in and send them for review.';

  @override
  String get contributeSendSignInReason =>
      'Sign in with Google to send these lyrics for review. A moderator checks them before everyone can see them. Your draft is kept.';

  @override
  String contributeDraftSavedLocal(String time) {
    return 'Saved on this phone · $time';
  }

  @override
  String get lyricsEditLocal => 'Edit or send these lyrics';

  @override
  String get lyricsNotSynced => 'Not synced';

  @override
  String get lyricsFullScreen => 'Full screen lyrics';

  @override
  String get lyricsExitFullScreen => 'Exit full screen';

  @override
  String get listenTooltip => 'Identify a song';

  @override
  String get listenTitle => 'Identify a song';

  @override
  String get listenStart => 'Start listening';

  @override
  String get listenStop => 'Stop listening';

  @override
  String get listenIdleTitle => 'What\'s playing?';

  @override
  String get listenIdleMessage =>
      'Tap the button. Zema listens for a few seconds and finds the song among the ones on this phone.';

  @override
  String get listenListening => 'Listening…';

  @override
  String get listenNotFoundTitle => 'Couldn\'t identify this song';

  @override
  String get listenNotFoundMessage =>
      'Move closer to the sound or try where it\'s quieter. Only songs on this phone can be found for now.';

  @override
  String get listenDeniedTitle => 'Zema can\'t use the microphone';

  @override
  String get listenDeniedMessage =>
      'Allow the microphone in the system settings to identify songs.';

  @override
  String get listenOpenSettings => 'Open settings';

  @override
  String get listenNothingTitle => 'Getting your songs ready';

  @override
  String get listenNothingMessage =>
      'Zema is preparing the songs on this phone so it can recognise them. Try again in a moment.';

  @override
  String get listenPlayFromHere => 'Play from here';

  @override
  String listenLibraryReady(int ready, int total) {
    return '$ready of $total songs ready to identify';
  }

  @override
  String listenLibraryReadyLeft(int ready, int total, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes min',
      one: '1 min',
    );
    return '$ready of $total songs ready · about $_temp0 left';
  }

  @override
  String get listenHintCloser => 'Hold your phone near the sound';

  @override
  String get listenHintAlmost => 'Almost there…';

  @override
  String get listenAgain => 'Listen again';

  @override
  String get listenPrivacy => 'Nothing is recorded or sent';

  @override
  String listenNowAt(String position) {
    return 'Now at $position';
  }

  @override
  String listenLibraryAllReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs ready to identify',
      one: '1 song ready to identify',
    );
    return '$_temp0';
  }

  @override
  String get listenDetailsTitle => 'Getting songs ready';

  @override
  String get listenDetailsMessage =>
      'Zema reads each song once to learn how it sounds. You can leave this page; it keeps going while Zema is open.';

  @override
  String get listenDetailsReady => 'Ready';

  @override
  String get listenDetailsReading => 'Reading each song';

  @override
  String get listenDetailsFingerprinting => 'Learning each song';

  @override
  String get listenDetailsAtOnce => 'Songs at a time';

  @override
  String get listenDetailsCores => 'Processor cores';

  @override
  String get listenDetailsBatterySaver => 'Battery saver';

  @override
  String get listenDetailsOn => 'On';

  @override
  String get listenDetailsOff => 'Off';

  @override
  String get listenDetailsDecoder => 'Decoder';

  @override
  String get listenDetailsBatterySaverTip =>
      'Battery saver slows this down. Charging the phone or turning battery saver off makes it faster.';

  @override
  String listenDetailsSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String listenDetailsReadyCount(int ready, int total) {
    return '$ready of $total';
  }

  @override
  String get listenLoading => 'Getting ready…';

  @override
  String get listenDetailsUnreadable => 'Couldn\'t read';

  @override
  String get listenFailedTitle => 'Couldn\'t listen';

  @override
  String get listenFailedMessage =>
      'Another app may be using the microphone. Try again in a moment.';

  @override
  String get listenShowLyrics => 'Show lyrics';

  @override
  String get listenResync => 'Re-sync';

  @override
  String get listenResyncFailed =>
      'Couldn\'t hear the song. The lyrics keep their place.';

  @override
  String get keepListening => 'Keep listening';

  @override
  String get keepListeningAbout =>
      'Zema listens every few seconds and follows each song as it plays, even with the screen off. It stops by itself.';

  @override
  String get keepListeningAboutOpen =>
      'Zema listens every few seconds and follows each song as it plays, while Zema stays open. It stops by itself.';

  @override
  String keepListeningMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String keepListeningHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String keepListeningUntil(String time) {
    return 'Until $time';
  }

  @override
  String keepListeningOn(String time) {
    return 'Keep listening until $time';
  }

  @override
  String get keepListeningStop => 'Stop';

  @override
  String get keepListeningWaiting => 'Listening for songs';

  @override
  String get keepListeningTimeUp => 'Keep listening ended: the time was up';

  @override
  String get keepListeningMicrophone =>
      'Keep listening stopped: the microphone stopped working, maybe for a call or another app';

  @override
  String get listenUnsure =>
      'This part repeats in the song, so the place may be off. Re-sync to check.';

  @override
  String get listenSongEnded => 'The song has ended';

  @override
  String get playerNothingTitle => 'Nothing is playing';

  @override
  String get playerNothingMessage =>
      'Play a song from your library, or let Zema listen to find the song playing around you.';

  @override
  String get listenHistoryTitle => 'History';

  @override
  String get listenHistoryEmptyTitle => 'No songs yet';

  @override
  String get listenHistoryEmptyMessage =>
      'Songs Listen identifies show here. They stay on this phone.';

  @override
  String get listenHistoryClear => 'Clear all';

  @override
  String get listenHistoryClearTitle => 'Clear History?';

  @override
  String get listenHistoryClearMessage =>
      'Every song is removed from History. The songs stay in your library.';

  @override
  String get listenHistoryRemove => 'Remove from History';

  @override
  String listenHistoryAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String get listenOpenInApp => 'Open in Zema';

  @override
  String get listenAddThisSong => 'Add this song';

  @override
  String get detectedWrongSong => 'Wrong song?';

  @override
  String get detectedChooseTitle => 'Which song is playing?';

  @override
  String get settingsSectionOtherApps => 'Other apps';

  @override
  String get detectionSettingsTitle => 'Detection & floating lyrics';

  @override
  String get detectionSectionPermissions => 'Permissions';

  @override
  String get detectionPermissionNotifications => 'Notification access';

  @override
  String get detectionPermissionOverlay => 'Display over other apps';

  @override
  String get detectionPermissionMicrophone => 'Microphone';

  @override
  String get detectionPermissionAllowed => 'Allowed';

  @override
  String get detectionPermissionFix => 'Fix';

  @override
  String get detectionSectionDetection => 'Detection';

  @override
  String get detectionEnabled => 'Detect songs in other apps';

  @override
  String get detectionShowAs => 'Show lyrics as';

  @override
  String get detectionShowBubble => 'A small bubble';

  @override
  String get detectionShowBar => 'The lyrics bar';

  @override
  String get detectionSectionAppearance => 'Floating lyrics';

  @override
  String get detectionSectionMatching => 'Matching';

  @override
  String get detectionClearMatches => 'Clear remembered matches';

  @override
  String get detectionClearMatchesTitle => 'Clear remembered matches?';

  @override
  String get detectionClearMatchesMessage =>
      'Your answers and timing changes for videos are forgotten, so Zema may ask again.';

  @override
  String get detectionSectionIdentification => 'Identification';

  @override
  String get detectionClearListenHistory => 'Clear Listen history';

  @override
  String get detectionClearListenHistoryTitle => 'Clear Listen history?';

  @override
  String get detectionClearListenHistoryMessage =>
      'Songs you identified by listening are removed from the history.';

  @override
  String get detectionClear => 'Clear';

  @override
  String get detectionPrivacy =>
      'Zema reads only the title and position of what plays in these apps. When identifying by sound, only fingerprints leave your phone, never the recording.';

  @override
  String get detectionBackground => 'Background';

  @override
  String detectionBackgroundNumber(int number) {
    return 'Background $number';
  }

  @override
  String get detectionView => 'Expanded lyrics';

  @override
  String get detectionViewFocus => 'One big line';

  @override
  String get detectionViewList => 'All lines';

  @override
  String get detectionPreviewLine => 'The line being sung';

  @override
  String get detectionPreviewNext => 'The next line';

  @override
  String get onboardingWelcomeTitle => 'Welcome to Zema';

  @override
  String get onboardingWelcomeMessage =>
      'Mezmur and the music on your phone, with lyrics. Choose your language.';

  @override
  String get onboardingHowTitle => 'How it works';

  @override
  String get onboardingHowMessage => 'Three things Zema does for you.';

  @override
  String get onboardingStepPlay => 'Play the songs on your phone';

  @override
  String get onboardingStepLyrics => 'Follow the lyrics as they\'re sung';

  @override
  String get onboardingStepOtherApps =>
      'Playing a mezmur on YouTube or Telegram? Zema floats its lyrics on top';

  @override
  String get onboardingStepListen =>
      'Hear a song nearby? Tap Listen to find it';

  @override
  String get onboardingPermissionsTitle => 'Allow access';

  @override
  String get onboardingPermissionsMessage =>
      'Each one turns on part of Zema. You can change them later in Settings.';

  @override
  String get onboardingPermissionMusic => 'Music files';

  @override
  String get onboardingPrivacy =>
      'Zema reads your audio files only to play them. When you identify a song by sound, only its fingerprint leaves your phone.';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingSkipForNow => 'Skip for now';

  @override
  String get detectionShowOnTap => 'Only when I tap';

  @override
  String get homeNowDetected => 'Now detected';

  @override
  String get homeShowFloating => 'Show floating lyrics';

  @override
  String get homeOpenLyrics => 'Open lyrics';

  @override
  String homeDetectedAsk(String title) {
    return 'Is this $title?';
  }

  @override
  String get homeDetectedYes => 'Yes';

  @override
  String get homeDetectedChoose => 'Choose another';

  @override
  String detectedLyricsFrom(String app) {
    return 'Following $app';
  }

  @override
  String detectedLyricsStopped(String app) {
    return '$app stopped playing';
  }

  @override
  String get detectionPermissionBattery => 'Run in the background';

  @override
  String get detectionSectionBackground => 'Keep detection running';

  @override
  String get detectionBatterySteps => 'Battery saver steps';

  @override
  String get detectionBatteryTitle => 'Keep Zema running';

  @override
  String get detectionBatteryIntro =>
      'Some phones stop apps in the background to save battery, and then Zema misses songs in other apps. On your phone:';

  @override
  String get detectionBatteryOpen => 'Open settings';

  @override
  String get detectionBatteryXiaomi =>
      'Turn on Autostart for Zema, then in Battery saver choose No restrictions.';

  @override
  String get detectionBatterySamsung =>
      'In Battery, open Background usage limits and add Zema to Never sleeping apps.';

  @override
  String get detectionBatteryHuawei =>
      'In App launch, turn off Manage automatically for Zema and allow all three options.';

  @override
  String get detectionBatteryOppo =>
      'Allow Zema to auto-launch, and in Battery allow background activity.';

  @override
  String get detectionBatteryVivo =>
      'Turn on Autostart for Zema and allow high background power use.';

  @override
  String get detectionBatteryOneplus =>
      'Allow Zema to auto-launch, and in Battery optimization choose Don\'t optimize.';

  @override
  String get detectionBatteryTranssion =>
      'In Phone Master, turn on Auto-start for Zema, and lock Zema in the recent apps.';

  @override
  String get detectionBatteryOther =>
      'Set Zema\'s battery use to Unrestricted, and allow it to start in the background.';

  @override
  String get listenSavedTitle => 'You\'re offline';

  @override
  String get listenSavedMessage =>
      'Zema kept what it heard and will look it up when you\'re back online. The song will appear in History.';

  @override
  String get shareFingerprintsTitle => 'Help others identify songs?';

  @override
  String get shareFingerprintsMessage =>
      'Zema can send small fingerprints of the songs in your library to the catalog, so other people\'s copies of the same songs find their lyrics, even when they are badly named. Only fingerprints leave your phone, never the audio. You can change this in Settings.';

  @override
  String get shareFingerprintsYes => 'Share';

  @override
  String get shareFingerprintsNo => 'Not now';

  @override
  String get detectionShareFingerprints => 'Share fingerprints of my songs';

  @override
  String get reviewQueueFingerprints => 'Fingerprints from libraries';

  @override
  String reviewFingerprintDetail(
    int phones,
    String fileLength,
    String recordingLength,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      phones,
      locale: localeName,
      other: '$phones phones',
      one: '1 phone',
    );
    return '$_temp0 · file $fileLength, recording $recordingLength';
  }

  @override
  String get reviewFingerprintPublish => 'Publish fingerprint';

  @override
  String get reviewFingerprintDrop => 'Drop fingerprint';

  @override
  String get reviewFingerprintFailed =>
      'Couldn\'t save that. Check your connection and try again.';

  @override
  String get detectionOfflineIndex => 'Songs to identify offline';

  @override
  String get detectionOfflineIndexNote =>
      'Fingerprints of catalog songs kept on this phone, so Listen finds them without the internet. Your library\'s songs come first, then the most identified. Updated on Wi-Fi.';

  @override
  String get detectionOfflineLibraryOnly => 'My library\'s songs only';

  @override
  String detectionOfflineMegabytes(int megabytes) {
    return 'Up to $megabytes MB';
  }

  @override
  String detectionOfflineCoverage(int songs, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      songs,
      locale: localeName,
      other: '$songs songs · $size',
      one: '1 song · $size',
      zero: 'None yet',
    );
    return '$_temp0';
  }

  @override
  String get editorHint =>
      'Type or paste the lyrics here.\n\nLeave an empty line between verses.';

  @override
  String get editorSyncLine => 'Sync this line';

  @override
  String get editorSyncBack => 'Back one line';

  @override
  String get editorSyncStart =>
      'Play the song and tap the down arrow when each line starts.';

  @override
  String get editorSyncDone =>
      'Every line is synced. Use − and + to move a line, or tap its time to play from there.';

  @override
  String get editorPlayLine => 'Play from this line';

  @override
  String get playerSyncInvite =>
      'Sync these lyrics to enjoy them in time with the music.';

  @override
  String get playerSyncAction => 'Sync lyrics';

  @override
  String get editorSavedDraft =>
      'Your work is saved on this phone. Pick up where you left off any time.';

  @override
  String get draftResumeTitle => 'Continue your draft?';

  @override
  String get draftResumeBody =>
      'You already started on this song. Continue where you left off, or start over and delete that draft.';

  @override
  String get draftResumeContinue => 'Continue';

  @override
  String get draftResumeStartOver => 'Start over';

  @override
  String get editorLeaveTitle => 'Keep this draft?';

  @override
  String get editorLeaveKeep => 'Keep draft';

  @override
  String get contributeFieldGenre => 'Genre (optional)';

  @override
  String get contributeFieldYear => 'Year (optional)';

  @override
  String get contributeYearInvalid => 'Enter a year like 2004.';

  @override
  String get fileTagsTitle => 'Music file';

  @override
  String get fileTagsNote =>
      'Optional: also write these details into the song\'s file on this phone, so other music apps show them too. Android asks you first.';

  @override
  String get fileTagsAlbumArtist => 'Album artist';

  @override
  String get fileTagsYear => 'Year';

  @override
  String get fileTagsGenre => 'Genre';

  @override
  String get fileTagsTrack => 'Track #';

  @override
  String get fileTagsDisc => 'Disc #';

  @override
  String get fileTagsSave => 'Save to the music file';

  @override
  String get fileTagsSaved => 'Saved to the music file.';

  @override
  String get fileTagsDenied => 'The music file wasn\'t changed.';

  @override
  String get fileTagsFailed => 'Couldn\'t change this music file.';

  @override
  String get playerMenuBackground => 'Background';

  @override
  String get playerMenuMore => 'More';

  @override
  String get playerBackgroundCover => 'Song cover';

  @override
  String playerBackgroundColor(int number) {
    return 'Colour $number';
  }

  @override
  String get lyricsNotSent => 'Not sent yet';

  @override
  String get lyricsSendAction => 'Send lyrics';

  @override
  String get contributionKindTranslation => 'Translation';

  @override
  String get lyricsTranslate => 'Translate lyrics';

  @override
  String get lyricsTranslation => 'Translation';

  @override
  String get lyricsTranslationOff => 'Off';

  @override
  String get translateLanguageTitle => 'Translate into';

  @override
  String get translateLanguageSearch => 'Search languages';

  @override
  String get translateLanguageNoMatch => 'No language matches';

  @override
  String get translateLanguageSuggested => 'Suggested';

  @override
  String get translateLanguageAll => 'All languages';

  @override
  String get translateLineHint => 'Translation';

  @override
  String get translateNothingYet => 'Translate at least one line first';

  @override
  String reviewTranslationInto(String language) {
    return 'Into $language';
  }

  @override
  String get reviewCheckTranslation =>
      'The translation means what each line says';

  @override
  String translateProgress(int done, int total) {
    return '$done of $total lines translated';
  }

  @override
  String get translateInto => 'Translate into';

  @override
  String get lyricsTranslationNoneYet => 'This song has no translations yet.';

  @override
  String get lyricsTranslateAnother => 'Translate into another language';

  @override
  String get translateLanguageStarted => 'In this draft';

  @override
  String get translateSendTitle => 'Send which translations?';

  @override
  String get translateSendBody => 'Each language is reviewed on its own.';

  @override
  String get songDelete => 'Delete';

  @override
  String get songDeleteTitle => 'Delete from your phone?';

  @override
  String songDeleteMessage(String title) {
    return '“$title” will be deleted from this phone. This can\'t be undone.';
  }

  @override
  String songDeleteManyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0 will be deleted from this phone. This can\'t be undone.';
  }

  @override
  String get songDeleteFailed => 'Couldn\'t delete the file.';

  @override
  String get libraryTabGenres => 'Genres';

  @override
  String get unknownGenre => 'Unknown genre';

  @override
  String genreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count genres',
      one: '1 genre',
    );
    return '$_temp0';
  }

  @override
  String get genresEmptyTitle => 'No genres yet';

  @override
  String get genresEmptyMessage =>
      'Songs show here by the genre saved in their files.';

  @override
  String get genreGoneTitle => 'Genre not found';

  @override
  String get genreGoneMessage => 'None of your songs has this genre any more.';

  @override
  String get contributeSendLive => 'Goes live as soon as you send it.';

  @override
  String contributeSendWaiting(int days) {
    return 'Goes live in $days days, unless someone finds a problem.';
  }

  @override
  String get contributeSendReviewer =>
      'This part is locked, so a reviewer checks your change first.';

  @override
  String get myContributionsUndone => 'Undone';

  @override
  String myContributionsGoesLive(String date) {
    return 'Goes live $date';
  }

  @override
  String get myContributionsReviewerLocked =>
      'A reviewer checks it first: the song is locked.';

  @override
  String get myContributionsReviewerStale =>
      'A reviewer checks it first: the song changed after you started.';

  @override
  String get myContributionsReviewerDuplicate =>
      'A reviewer checks it first: the song may already be in Zema.';

  @override
  String get myContributionsReviewerObjection =>
      'A reviewer checks it first: someone found a problem.';

  @override
  String get myContributionsUndo => 'Undo';

  @override
  String get myContributionsUndoTitle => 'Undo this change?';

  @override
  String get myContributionsUndoBody =>
      'The song goes back to how it was before.';

  @override
  String get myContributionsUndoFailed =>
      'Couldn\'t undo: the song has changed since.';

  @override
  String contributionUndoneMessage(String title) {
    return '“$title” was undone.';
  }

  @override
  String get profileLevelNew => 'New contributor';

  @override
  String get profileLevelTrusted => 'Trusted contributor';

  @override
  String get profileLevelReviewer => 'Reviewer';

  @override
  String get profileLevelAdmin => 'Admin';

  @override
  String profilePoints(int count) {
    return '$count points';
  }

  @override
  String get profileToTrusted =>
      'To become trusted, so your changes go live at once:';

  @override
  String profileToTrustedPoints(int count) {
    return '$count more points';
  }

  @override
  String profileToTrustedAccepted(int count) {
    return '$count more published contributions';
  }

  @override
  String get profileToTrustedUndone => 'fewer rejected or undone contributions';

  @override
  String get pointsTitle => 'Points';

  @override
  String get pointsEmpty =>
      'No points yet. Points come when your contributions go live.';

  @override
  String get pointsNewLyrics => 'New lyrics';

  @override
  String get pointsSync => 'Sync';

  @override
  String get pointsTranslation => 'Translation';

  @override
  String get pointsCorrection => 'Correction';

  @override
  String get pointsRecording => 'Recording';

  @override
  String get pointsUndone => 'Undone';

  @override
  String get pointsRejected => 'Rejected';

  @override
  String get pointsReport => 'Confirmed report';

  @override
  String get wantedTitle => 'Wanted';

  @override
  String get wantedHint => 'Songs listeners need help with.';

  @override
  String get wantedNeedsLyrics => 'On your phone, no lyrics yet';

  @override
  String get wantedSync => 'Needs a sync';

  @override
  String get wantedResync => 'Lyrics changed: needs a new sync';

  @override
  String get wantedReported => 'Reported: needs a fix';

  @override
  String get wantedTranslation => 'Needs a translation';

  @override
  String get reportReasonWrongTranslation => 'Wrong translation';

  @override
  String get reviewWaitingTitle => 'Waiting to go live';

  @override
  String get reviewWaitingEmpty => 'Nothing is waiting.';

  @override
  String get reviewObject => 'Object';

  @override
  String get reviewObjectTitle => 'What\'s wrong with it?';

  @override
  String get reviewObjected => 'Sent to a reviewer.';

  @override
  String get creditsTitle => 'Contributors';

  @override
  String get creditsTooltip => 'Who made these lyrics';

  @override
  String get creditsVerified => 'Verified lyrics';

  @override
  String get creditsVerifiedNote =>
      'Finished and checked. Changes go to a reviewer first.';

  @override
  String get creditsLyrics => 'Lyrics';

  @override
  String get creditsSync => 'Sync';

  @override
  String creditsTranslation(String language) {
    return 'Translation · $language';
  }

  @override
  String get contributeYoutubeSyncNote =>
      'Next, the video plays in YouTube\'s own player so you can time the lines. By using it you agree to YouTube\'s Terms of Service.';

  @override
  String get youtubeTerms => 'YouTube Terms';

  @override
  String get googlePrivacy => 'Google Privacy Policy';

  @override
  String get contributeVideoOffline =>
      'The video couldn\'t be loaded. Check your connection.';

  @override
  String get contributeVideoNotFound =>
      'YouTube can\'t find this video. It may be private or deleted.';

  @override
  String get contributeVideoNotEmbeddable =>
      'This video\'s owner only lets it play in YouTube.';

  @override
  String get contributeVideoProblem => 'This video can\'t be played here.';

  @override
  String get tapSyncUseApp => 'Use the YouTube app';

  @override
  String get tapSyncMessage =>
      'The video opens in the YouTube app, with a small Zema window at the bottom. Press its button when each line starts. Zema reads only the video\'s title and position, on this phone. Come back to Zema when you finish.';

  @override
  String get tapSyncNeedsAccess =>
      'This needs Notification access, to see where the video is, and Display over other apps, to show the window. Allow both, then try again.';

  @override
  String get tapSyncStart => 'Open YouTube';

  @override
  String get tapSyncWaiting => 'Play the video in YouTube';

  @override
  String get tapSyncUseVideo => 'Another video? Tap if it\'s the right one';

  @override
  String get tapSyncDone => 'Done. Back to Zema';

  @override
  String get tapSyncClose => 'Stop timing';

  @override
  String get homeDetectedUnknown => 'Zema doesn\'t have lyrics for this yet.';

  @override
  String get homeDetectedFind => 'Find the song';

  @override
  String get homeFloatingOffTitle => 'Floating lyrics are off';

  @override
  String get homeFloatingOffBody =>
      'To show lyrics over YouTube and Telegram, Zema needs two permissions from you.';

  @override
  String get homeFloatingOffSetUp => 'Set up';

  @override
  String get actionNotNow => 'Not now';

  @override
  String get actionContinue => 'Continue';

  @override
  String get notificationAccessMessage =>
      'Zema uses Notification access to see which song YouTube, YouTube Music or Telegram is playing and its position, also while Zema is closed, so it can show the lyrics. This stays on your phone. Zema never reads your notifications\' text. You can turn it off at any time.';
}
