import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';
import 'app_localizations_om.dart';
import 'app_localizations_ti.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
    Locale('om'),
    Locale('ti'),
  ];

  /// App name, shown in the Home header and the window title.
  ///
  /// In en, this message translates to:
  /// **'Zema'**
  String get appTitle;

  /// Bottom navigation label for the Home tab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom navigation label for the Search tab.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// Bottom navigation label for the Library tab (the user's local music).
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// Bottom navigation label for the Contribute tab (add lyrics and timings).
  ///
  /// In en, this message translates to:
  /// **'Contribute'**
  String get navContribute;

  /// Tooltip and screen-reader label of the gear button in the Home header.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeSettingsTooltip;

  /// Title on screens that are not built yet.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonTitle;

  /// Tooltip and screen-reader label of the search button in the Home header; opens the Search tab.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get homeSearchTooltip;

  /// Home quick action that plays every song in the library in random order.
  ///
  /// In en, this message translates to:
  /// **'Shuffle all'**
  String get homeShuffleAll;

  /// Home section heading above the song that was playing when the app was last closed.
  ///
  /// In en, this message translates to:
  /// **'Continue listening'**
  String get homeContinueListening;

  /// Under the song in Continue listening: where playback will continue.
  ///
  /// In en, this message translates to:
  /// **'Resume from {position}'**
  String homeResumeFrom(String position);

  /// Screen-reader label of the play button in Continue listening.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get homeResume;

  /// Home section heading above a row of recently played songs.
  ///
  /// In en, this message translates to:
  /// **'Recently played'**
  String get homeRecentlyPlayed;

  /// Home section heading above a row of the user's playlists.
  ///
  /// In en, this message translates to:
  /// **'Your playlists'**
  String get homeYourPlaylists;

  /// Button next to a Home section heading that opens the full list.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// Search filter chip: show songs, artists and albums together.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get searchScopeAll;

  /// Search filter chip and results heading for songs.
  ///
  /// In en, this message translates to:
  /// **'Songs'**
  String get searchScopeSongs;

  /// Search filter chip and results heading for artists.
  ///
  /// In en, this message translates to:
  /// **'Artists'**
  String get searchScopeArtists;

  /// Search filter chip and results heading for albums.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get searchScopeAlbums;

  /// Button next to a search results heading that shows every result of that kind.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get searchSeeAll;

  /// Heading above the user's recent searches when the search field is empty.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecentHeading;

  /// Button that removes every recent search.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get searchClearRecent;

  /// Screen-reader label of the button that removes one recent search.
  ///
  /// In en, this message translates to:
  /// **'Remove {query}'**
  String searchRemoveRecent(String query);

  /// Title shown on the Search tab before anything is typed, when there are no recent searches.
  ///
  /// In en, this message translates to:
  /// **'Find a song'**
  String get searchHintTitle;

  /// Message under the search hint title; the example shows Latin letters finding an Amharic title. Keep both example words as they are.
  ///
  /// In en, this message translates to:
  /// **'Search by title, artist or album. Any keyboard works: “kidist” finds “ቅድስት”.'**
  String get searchHintMessage;

  /// Heading of the explanation shown before asking for access to audio files.
  ///
  /// In en, this message translates to:
  /// **'Play the music on your phone'**
  String get libraryAccessTitle;

  /// Explanation shown before the system asks for access to audio files.
  ///
  /// In en, this message translates to:
  /// **'Zema needs access to your audio files to list and play them. It reads audio files only, nothing else.'**
  String get libraryAccessMessage;

  /// Button that shows the system dialog for access to audio files.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get libraryAccessAllow;

  /// Button that skips giving access to audio files for now.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get libraryAccessNotNow;

  /// Heading when the app has no access to audio files.
  ///
  /// In en, this message translates to:
  /// **'Music access is off'**
  String get libraryAccessDeniedTitle;

  /// Message when the app has no access to audio files.
  ///
  /// In en, this message translates to:
  /// **'Allow access to your audio files to see and play your music.'**
  String get libraryAccessDeniedMessage;

  /// Button that asks again for access to audio files.
  ///
  /// In en, this message translates to:
  /// **'Grant access'**
  String get libraryAccessGrant;

  /// Message when access to audio files can only be given in the phone's settings.
  ///
  /// In en, this message translates to:
  /// **'Turn on music and audio access for Zema in your phone\'s settings.'**
  String get libraryAccessSettingsMessage;

  /// Button that opens Zema's page in the phone's settings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get libraryAccessOpenSettings;

  /// Heading on iPhone, where the music library is not supported yet.
  ///
  /// In en, this message translates to:
  /// **'Not available on iOS yet'**
  String get libraryUnsupportedTitle;

  /// Message on iPhone, where the music library is not supported yet.
  ///
  /// In en, this message translates to:
  /// **'Playing the music on your phone will come to iPhone in a later version.'**
  String get libraryUnsupportedMessage;

  /// Shown while the first scan of the phone's audio files runs.
  ///
  /// In en, this message translates to:
  /// **'Looking for music on your phone…'**
  String get libraryScanning;

  /// Heading when scanning the phone's audio files failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read your music'**
  String get libraryScanFailedTitle;

  /// Message when scanning the phone's audio files failed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while reading your audio files.'**
  String get libraryScanFailedMessage;

  /// Snackbar when a rescan failed but the stored library is still shown.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update your library'**
  String get libraryScanFailedSnack;

  /// Heading when the phone has no audio files to show.
  ///
  /// In en, this message translates to:
  /// **'No music found'**
  String get libraryEmptyTitle;

  /// Message when the phone has no audio files to show.
  ///
  /// In en, this message translates to:
  /// **'Songs saved on your phone appear here.'**
  String get libraryEmptyMessage;

  /// Shown when a song has no artist tag.
  ///
  /// In en, this message translates to:
  /// **'Unknown artist'**
  String get unknownArtist;

  /// Shown when a song has no album tag.
  ///
  /// In en, this message translates to:
  /// **'Unknown album'**
  String get unknownAlbum;

  /// Button that retries something that failed.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionTryAgain;

  /// Number of songs in the library.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song} other{{count} songs}}'**
  String librarySongCount(int count);

  /// Library top tab with all songs.
  ///
  /// In en, this message translates to:
  /// **'Tracks'**
  String get libraryTabTracks;

  /// Library top tab with songs by folder.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get libraryTabFolders;

  /// Library top tab with albums.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get libraryTabAlbums;

  /// Library top tab with artists.
  ///
  /// In en, this message translates to:
  /// **'Artists'**
  String get libraryTabArtists;

  /// Library top tab with favorite songs.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get libraryTabFavorites;

  /// Library top tab with playlists.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get libraryTabPlaylists;

  /// Hint in the search field above the song list.
  ///
  /// In en, this message translates to:
  /// **'Search songs, artists, albums'**
  String get librarySearchHint;

  /// Button that clears the search field.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get libraryClearSearch;

  /// Heading when no song matches the search.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get libraryNoResultsTitle;

  /// Message when no song matches the search.
  ///
  /// In en, this message translates to:
  /// **'Try a different word or check the spelling.'**
  String get libraryNoResultsMessage;

  /// Button that opens the sort options for the song list.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get librarySortTooltip;

  /// Sort the song list by title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get sortTitle;

  /// Sort the song list by artist.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get sortArtist;

  /// Sort the song list by album.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get sortAlbum;

  /// Sort the song list by when the file was added.
  ///
  /// In en, this message translates to:
  /// **'Date added'**
  String get sortDateAdded;

  /// Sort the song list by length.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get sortDuration;

  /// Sort from A to Z, oldest or shortest first.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get sortAscending;

  /// Sort from Z to A, newest or longest first.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get sortDescending;

  /// Button that plays a list of songs in order.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get actionPlay;

  /// Button that plays a list of songs in random order.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get actionShuffle;

  /// Player button that starts playback.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playerPlay;

  /// Player button that pauses playback.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// Player button that skips to the next song.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get playerNext;

  /// Player button that goes to the previous song or restarts this one.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get playerPrevious;

  /// Player shuffle button when shuffle is on.
  ///
  /// In en, this message translates to:
  /// **'Shuffle on'**
  String get playerShuffleOn;

  /// Player shuffle button when shuffle is off.
  ///
  /// In en, this message translates to:
  /// **'Shuffle off'**
  String get playerShuffleOff;

  /// Player repeat button when repeat is off.
  ///
  /// In en, this message translates to:
  /// **'Repeat off'**
  String get playerRepeatOff;

  /// Player repeat button when the whole queue repeats.
  ///
  /// In en, this message translates to:
  /// **'Repeat all'**
  String get playerRepeatAll;

  /// Player repeat button when the current song repeats.
  ///
  /// In en, this message translates to:
  /// **'Repeat one'**
  String get playerRepeatOne;

  /// Button that closes the Now Playing screen.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get playerClose;

  /// Title of the Now Playing screen, for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Now playing'**
  String get playerNowPlaying;

  /// Screen-reader hint on the mini player.
  ///
  /// In en, this message translates to:
  /// **'Open Now Playing'**
  String get playerOpen;

  /// Screen-reader label of the seek bar.
  ///
  /// In en, this message translates to:
  /// **'Song position'**
  String get playerSeek;

  /// Now Playing, for a song without lyrics: a large invitation over the Add lyrics button. Keep the line break.
  ///
  /// In en, this message translates to:
  /// **'No lyrics here yet.\nBe the first to add them.'**
  String get playerNoLyricsInvite;

  /// Shown on Now Playing when the song has no linked lyrics.
  ///
  /// In en, this message translates to:
  /// **'No lyrics for this song'**
  String get playerNoLyrics;

  /// Shown on Now Playing under No lyrics while the playing file is identified by its sound.
  ///
  /// In en, this message translates to:
  /// **'Looking for lyrics by the song\'s sound…'**
  String get playerFindingLyrics;

  /// Name of the Android notification channel for music playback.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get playbackChannelName;

  /// Snackbar when a song file can't be played and is skipped.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play {title}'**
  String playerUnplayable(String title);

  /// Screen-reader label of the mini player: song title and artist.
  ///
  /// In en, this message translates to:
  /// **'{title}, {artist}'**
  String playerMiniLabel(String title, String artist);

  /// Screen-reader value of the seek bar, e.g. "1:05 of 3:40".
  ///
  /// In en, this message translates to:
  /// **'{position} of {duration}'**
  String playerTrackPosition(String position, String duration);

  /// Title of the Settings screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings section heading for language and theme.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsSectionGeneral;

  /// Settings section heading for version and licenses.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// Settings row and picker title for the app's UI language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Settings row and sheet title for light/dark mode and color palette.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// Theme option: follow the phone's light/dark setting.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeModeSystem;

  /// Theme option: always light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeModeLight;

  /// Theme option: always dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeModeDark;

  /// Name of the default color palette (blue on deep navy, or on pale grey in light mode).
  ///
  /// In en, this message translates to:
  /// **'Navy'**
  String get paletteNavy;

  /// Name of the Wine palette (rose on deep wine).
  ///
  /// In en, this message translates to:
  /// **'Wine'**
  String get paletteWine;

  /// Settings row showing the installed app version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// Settings row that opens the list of open-source licenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get settingsLicenses;

  /// Settings row that opens the privacy policy web page.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacy;

  /// Settings row that opens the terms of use web page.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get settingsTerms;

  /// Settings row and screen title for sending feedback about the app to the Zema team.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get settingsFeedback;

  /// Above the choice of feedback kind.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get feedbackKindPrompt;

  /// Feedback kind: a problem or bug.
  ///
  /// In en, this message translates to:
  /// **'Something\'s wrong'**
  String get feedbackKindProblem;

  /// Feedback kind: a suggestion.
  ///
  /// In en, this message translates to:
  /// **'An idea'**
  String get feedbackKindIdea;

  /// Feedback kind: anything else.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get feedbackKindOther;

  /// Label of the feedback message field.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get feedbackMessage;

  /// Label of the optional contact field.
  ///
  /// In en, this message translates to:
  /// **'Email or phone for a reply (optional)'**
  String get feedbackContact;

  /// Under the feedback form: what else is sent.
  ///
  /// In en, this message translates to:
  /// **'We also send the app version, phone system and app language. Don\'t include passwords.'**
  String get feedbackPrivacyNote;

  /// Checkbox on the feedback form, shown after Zema crashed.
  ///
  /// In en, this message translates to:
  /// **'Include details of the last crash'**
  String get feedbackCrash;

  /// Under feedbackCrash: what the details hold.
  ///
  /// In en, this message translates to:
  /// **'Only the kind of error and where in the app it happened.'**
  String get feedbackCrashNote;

  /// Button that shows the crash details that would be sent.
  ///
  /// In en, this message translates to:
  /// **'See the details'**
  String get feedbackCrashShow;

  /// Button that sends the feedback.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSend;

  /// Snackbar after feedback is sent.
  ///
  /// In en, this message translates to:
  /// **'Thanks! We got your feedback.'**
  String get feedbackSent;

  /// Snackbar when feedback can't be sent offline; the form keeps the text.
  ///
  /// In en, this message translates to:
  /// **'No connection. Your message is still here, so try again.'**
  String get feedbackOffline;

  /// Snackbar when the daily feedback limit is reached.
  ///
  /// In en, this message translates to:
  /// **'You\'ve sent the most feedback for today. Try again tomorrow.'**
  String get feedbackLimited;

  /// Snackbar when the backend refuses feedback.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send your feedback. Try again later.'**
  String get feedbackFailed;

  /// Title when the app is asked to open a screen that does not exist.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get errorNotFoundTitle;

  /// Message when the app is asked to open a screen that does not exist.
  ///
  /// In en, this message translates to:
  /// **'This page doesn\'t exist. Go back to Home to continue.'**
  String get errorNotFoundMessage;

  /// Button that returns to the Home tab.
  ///
  /// In en, this message translates to:
  /// **'Go home'**
  String get actionGoHome;

  /// Button that closes a sheet after making changes.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// Snackbar button that reverses the change just made.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// Dialog button that closes without saving.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Dialog button that saves the entered value.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// Title of the sheet listing the songs that will play, and the Now Playing button that opens it.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get queueTitle;

  /// Number of songs after the current one in the queue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing up next} =1{1 song up next} other{{count} songs up next}}'**
  String queueUpNext(int count);

  /// Button that removes every song after the current one from the queue.
  ///
  /// In en, this message translates to:
  /// **'Clear queue'**
  String get queueClear;

  /// Snackbar after swiping a song out of the queue.
  ///
  /// In en, this message translates to:
  /// **'Removed \"{title}\" from the queue'**
  String queueRemoved(String title);

  /// Screen-reader action that removes a song from the queue.
  ///
  /// In en, this message translates to:
  /// **'Remove from queue'**
  String get queueRemove;

  /// Label of the handle used to move a song within the queue.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get queueReorder;

  /// Title of the sleep timer sheet, and the Now Playing button that opens it.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get sleepTitle;

  /// Sleep timer option: stop playback after this many minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute} other{{minutes} minutes}}'**
  String sleepMinutes(int minutes);

  /// Sleep timer option: stop playback when the song playing now ends.
  ///
  /// In en, this message translates to:
  /// **'End of current song'**
  String get sleepEndOfSong;

  /// Short label on Now Playing when the sleep timer stops at the end of the song.
  ///
  /// In en, this message translates to:
  /// **'End of song'**
  String get sleepEndOfSongShort;

  /// Sleep timer option that asks for a number of minutes.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get sleepCustom;

  /// Title of the dialog asking for a number of minutes.
  ///
  /// In en, this message translates to:
  /// **'Custom sleep timer'**
  String get sleepCustomTitle;

  /// Label of the field for the number of minutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get sleepCustomLabel;

  /// Allowed range for a custom sleep timer; shown as help, and as an error when the value is outside it.
  ///
  /// In en, this message translates to:
  /// **'Enter {min} to {max} minutes'**
  String sleepCustomRange(int min, int max);

  /// Time left before the sleep timer stops playback, e.g. "Stops in 12:30".
  ///
  /// In en, this message translates to:
  /// **'Stops in {time}'**
  String sleepStopsIn(String time);

  /// Shown when the sleep timer is set to stop at the end of the current song.
  ///
  /// In en, this message translates to:
  /// **'Stops at the end of this song'**
  String get sleepStopsAtEndOfSong;

  /// Button that turns off the running sleep timer.
  ///
  /// In en, this message translates to:
  /// **'Cancel timer'**
  String get sleepCancel;

  /// Name shown for the phone's internal storage in folder paths.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get folderPhone;

  /// Name shown for a memory card in folder paths.
  ///
  /// In en, this message translates to:
  /// **'SD card'**
  String get folderSdCard;

  /// Folder menu item that hides the folder's songs from the whole library.
  ///
  /// In en, this message translates to:
  /// **'Hide folder'**
  String get folderHide;

  /// Label of the folder's menu button.
  ///
  /// In en, this message translates to:
  /// **'More options for {name}'**
  String folderMenu(String name);

  /// Snackbar after hiding a folder.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" hidden'**
  String folderHidden(String name);

  /// Title when no folder holds any music.
  ///
  /// In en, this message translates to:
  /// **'No folders'**
  String get foldersEmptyTitle;

  /// Message when no folder holds any music.
  ///
  /// In en, this message translates to:
  /// **'Folders with music on your phone will show here.'**
  String get foldersEmptyMessage;

  /// Title when an opened folder has no music any more (hidden or emptied).
  ///
  /// In en, this message translates to:
  /// **'Folder not found'**
  String get folderGoneTitle;

  /// Message when an opened folder has no music any more.
  ///
  /// In en, this message translates to:
  /// **'This folder has no music now. It may have been hidden or emptied.'**
  String get folderGoneMessage;

  /// Number of albums.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 album} other{{count} albums}}'**
  String albumCount(int count);

  /// Artist shown for an album whose songs are by different artists.
  ///
  /// In en, this message translates to:
  /// **'Various artists'**
  String get variousArtists;

  /// Albums sort option: by album name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortAlbumName;

  /// Albums sort option: by release year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get sortYear;

  /// Title when the library has no albums.
  ///
  /// In en, this message translates to:
  /// **'No albums'**
  String get albumsEmptyTitle;

  /// Message when the library has no albums.
  ///
  /// In en, this message translates to:
  /// **'Albums from your music files will show here.'**
  String get albumsEmptyMessage;

  /// Title when an opened album is no longer in the library.
  ///
  /// In en, this message translates to:
  /// **'Album not found'**
  String get albumGoneTitle;

  /// Message when an opened album is no longer in the library.
  ///
  /// In en, this message translates to:
  /// **'This album is no longer in your library.'**
  String get albumGoneMessage;

  /// Total length under an hour, e.g. "48 min".
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// Total length of an hour or more, e.g. "1 h 12 min".
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// Number of artists.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 artist} other{{count} artists}}'**
  String artistCount(int count);

  /// Section title on an artist's page listing their albums.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get artistAlbums;

  /// Section title on an artist's page listing their songs.
  ///
  /// In en, this message translates to:
  /// **'Songs'**
  String get artistSongs;

  /// Title when the library has no artists.
  ///
  /// In en, this message translates to:
  /// **'No artists'**
  String get artistsEmptyTitle;

  /// Message when the library has no artists.
  ///
  /// In en, this message translates to:
  /// **'Singers from your music files will show here.'**
  String get artistsEmptyMessage;

  /// Title when an opened artist is no longer in the library.
  ///
  /// In en, this message translates to:
  /// **'Artist not found'**
  String get artistGoneTitle;

  /// Message when an opened artist is no longer in the library.
  ///
  /// In en, this message translates to:
  /// **'This artist is no longer in your library.'**
  String get artistGoneMessage;

  /// Button that creates something new, e.g. a playlist.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get actionCreate;

  /// Button that confirms deleting something.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// Label of the button that opens a song's menu.
  ///
  /// In en, this message translates to:
  /// **'More options for {title}'**
  String songMenu(String title);

  /// Song menu: play this song after the current one.
  ///
  /// In en, this message translates to:
  /// **'Play next'**
  String get songPlayNext;

  /// Snackbar after choosing Play next.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will play next'**
  String songPlayingNext(String title);

  /// Song menu: add this song to the end of the queue.
  ///
  /// In en, this message translates to:
  /// **'Add to queue'**
  String get songAddToQueue;

  /// Snackbar after choosing Add to queue.
  ///
  /// In en, this message translates to:
  /// **'Added \"{title}\" to the queue'**
  String songAddedToQueue(String title);

  /// Song menu item, Now Playing button and title of the sheet listing playlists.
  ///
  /// In en, this message translates to:
  /// **'Add to playlist'**
  String get songAddToPlaylist;

  /// Song menu item and heart button label when the song is not a favorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get songFavorite;

  /// Song menu item and heart button label when the song is a favorite; also the screen-reader action on Favorites rows.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get songUnfavorite;

  /// Snackbar after favoriting a song from its menu.
  ///
  /// In en, this message translates to:
  /// **'Added \"{title}\" to favorites'**
  String songFavorited(String title);

  /// Snackbar after unfavoriting a song.
  ///
  /// In en, this message translates to:
  /// **'Removed \"{title}\" from favorites'**
  String songUnfavorited(String title);

  /// Song menu item, and title of the sheet, for choosing which song's lyrics this audio file shows.
  ///
  /// In en, this message translates to:
  /// **'Match lyrics'**
  String get songMatchLyrics;

  /// Song menu item for a file that already shows lyrics: choose different lyrics.
  ///
  /// In en, this message translates to:
  /// **'Change lyrics'**
  String get songChangeLyrics;

  /// Song menu item: stop showing lyrics for this file (Zema won't link it again by itself).
  ///
  /// In en, this message translates to:
  /// **'Unlink lyrics'**
  String get songUnlinkLyrics;

  /// Snackbar after choosing lyrics for a file.
  ///
  /// In en, this message translates to:
  /// **'Showing the lyrics of {title}'**
  String songLyricsLinked(String title);

  /// Snackbar after unlinking a file's lyrics.
  ///
  /// In en, this message translates to:
  /// **'No lyrics for {title}'**
  String songLyricsUnlinked(String title);

  /// Song menu: open the song's album.
  ///
  /// In en, this message translates to:
  /// **'Go to album'**
  String get songGoToAlbum;

  /// Song menu: open the song's artist.
  ///
  /// In en, this message translates to:
  /// **'Go to artist'**
  String get songGoToArtist;

  /// Song menu: hide this song from the whole library.
  ///
  /// In en, this message translates to:
  /// **'Hide song'**
  String get songHide;

  /// Snackbar after hiding a song, with Undo.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is hidden'**
  String songHidden(String title);

  /// Song menu: send the audio file to another app.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get songShare;

  /// Snackbar when the share sheet could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open sharing for this song'**
  String get songShareFailed;

  /// Song menu and song page: send a web link to the song's lyrics.
  ///
  /// In en, this message translates to:
  /// **'Share lyrics link'**
  String get songShareLink;

  /// Snackbar when the share sheet could not be opened for a link.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open sharing'**
  String get songShareLinkFailed;

  /// Song menu: make a short video of the song with its lyrics.
  ///
  /// In en, this message translates to:
  /// **'Share clip'**
  String get songShareClip;

  /// Song menu, song page and screen title: make a picture of a few lyric lines to share.
  ///
  /// In en, this message translates to:
  /// **'Share lyrics card'**
  String get songShareCard;

  /// Label of the card preview for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Preview of the picture'**
  String get cardPreview;

  /// Heading over the lines to choose from.
  ///
  /// In en, this message translates to:
  /// **'Lines, up to {max}'**
  String cardLinesHeading(int max);

  /// Card shape for chats and posts.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get cardShapeSquare;

  /// Card shape for stories and statuses.
  ///
  /// In en, this message translates to:
  /// **'Tall'**
  String get cardShapeTall;

  /// Card editor: above the slider for the size of the lyrics.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get cardTextSize;

  /// Card editor: the text starts at the left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get cardAlignLeft;

  /// Card editor: words the user adds above the lyrics.
  ///
  /// In en, this message translates to:
  /// **'Your own text'**
  String get cardOwnText;

  /// Under Your own text when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Add a greeting, a name or anything you like'**
  String get cardOwnTextHint;

  /// Switch for the song's web address printed on the picture.
  ///
  /// In en, this message translates to:
  /// **'Show the link on the card'**
  String get cardShowLink;

  /// Card editor hint with a photo background.
  ///
  /// In en, this message translates to:
  /// **'Drag the photo on the preview to move it'**
  String get cardMovePhoto;

  /// The picked photo can't be read.
  ///
  /// In en, this message translates to:
  /// **'Zema can\'t use this photo. Try another one.'**
  String get cardPhotoFailed;

  /// Snackbar after saving the picture.
  ///
  /// In en, this message translates to:
  /// **'Saved to your gallery'**
  String get cardSaved;

  /// Snackbar when saving the picture failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the picture'**
  String get cardSaveFailed;

  /// Title of the screen that makes a lyrics video.
  ///
  /// In en, this message translates to:
  /// **'Share clip'**
  String get clipTitle;

  /// Screen reader label of the clip preview picture.
  ///
  /// In en, this message translates to:
  /// **'Preview of the video'**
  String get clipPreview;

  /// Plays the chosen part of the song in the clip editor.
  ///
  /// In en, this message translates to:
  /// **'Play the clip'**
  String get clipPlay;

  /// Stops playing the chosen part in the clip editor.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get clipStop;

  /// Clip editor: moves the clip start a second back.
  ///
  /// In en, this message translates to:
  /// **'Start a second earlier'**
  String get clipStartEarlier;

  /// Clip editor: moves the clip start a second on.
  ///
  /// In en, this message translates to:
  /// **'Start a second later'**
  String get clipStartLater;

  /// Clip editor: moves the clip end a second back.
  ///
  /// In en, this message translates to:
  /// **'End a second earlier'**
  String get clipEndEarlier;

  /// Clip editor: moves the clip end a second on.
  ///
  /// In en, this message translates to:
  /// **'End a second later'**
  String get clipEndLater;

  /// Clip editor switch: make the video with silent audio.
  ///
  /// In en, this message translates to:
  /// **'Without the song'**
  String get clipWithoutSong;

  /// Under the Without the song switch.
  ///
  /// In en, this message translates to:
  /// **'Silent, with the lyrics in time, for apps that mute music.'**
  String get clipWithoutSongHint;

  /// Clip editor heading: lines to show when the lyrics have no timing.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get clipLines;

  /// Under the Lines heading.
  ///
  /// In en, this message translates to:
  /// **'These lyrics aren\'t synced, so the lines you pick show as one page. Up to {max}.'**
  String clipLinesHint(int max);

  /// Clip editor tab: choosing the part of the song.
  ///
  /// In en, this message translates to:
  /// **'Clip'**
  String get clipTabClip;

  /// Clip editor tab: choosing how the video looks.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get clipTabLook;

  /// Clip preview: tap hint that replays how one lyric line gives way to the next.
  ///
  /// In en, this message translates to:
  /// **'Show the line change again'**
  String get clipReplayMotion;

  /// Clip look: heading for how the lyrics move.
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get clipLyricsStyle;

  /// Clip look: all lines stacked, scrolling up as each is sung.
  ///
  /// In en, this message translates to:
  /// **'Scrolling'**
  String get clipStyleScroll;

  /// Clip look: only the sung line shows, replaced by the next.
  ///
  /// In en, this message translates to:
  /// **'One line'**
  String get clipStyleLine;

  /// Clip look: heading for how one line gives way to the next.
  ///
  /// In en, this message translates to:
  /// **'Animation'**
  String get clipAnimation;

  /// Clip animation: the line rises out as the next rises in.
  ///
  /// In en, this message translates to:
  /// **'Rise'**
  String get clipAnimationRise;

  /// Clip animation: a cross fade between lines.
  ///
  /// In en, this message translates to:
  /// **'Fade'**
  String get clipAnimationFade;

  /// Clip animation: the line grows away as the next grows in.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get clipAnimationZoom;

  /// Clip animation: the line fades out, then the next fades in.
  ///
  /// In en, this message translates to:
  /// **'Out, then in'**
  String get clipAnimationOutIn;

  /// Clip look: heading for the background choices.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get clipBackground;

  /// Clip background: a gradient from the song's cover colour.
  ///
  /// In en, this message translates to:
  /// **'Song colours'**
  String get clipBackgroundSong;

  /// Clip background: the cover art, blurred.
  ///
  /// In en, this message translates to:
  /// **'Blurred cover'**
  String get clipBackgroundCover;

  /// Clip background: a photo from the gallery.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get clipBackgroundPhoto;

  /// Clip background: a video from the phone.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get clipBackgroundVideo;

  /// Above the slider that picks where in the background video the clip starts.
  ///
  /// In en, this message translates to:
  /// **'Video starts at {time}'**
  String clipVideoStart(String time);

  /// The picked background video can't be read.
  ///
  /// In en, this message translates to:
  /// **'Zema can\'t use this video. Try another one.'**
  String get clipVideoFailed;

  /// Shown with a made clip whose background video couldn't play.
  ///
  /// In en, this message translates to:
  /// **'This phone couldn\'t play your video while making the clip, so it has a still picture.'**
  String get clipVideoStill;

  /// Switch: keep the background video's own sound in the clip.
  ///
  /// In en, this message translates to:
  /// **'Video sound'**
  String get clipVideoSound;

  /// Under the video sound switch when it is off.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get clipVideoSoundMuted;

  /// Under the video sound switch when the song plays too.
  ///
  /// In en, this message translates to:
  /// **'Plays softly under the song'**
  String get clipVideoSoundUnder;

  /// Under the video sound switch, and Without the song, when only the video is heard.
  ///
  /// In en, this message translates to:
  /// **'Only the video\'s sound, without the song'**
  String get clipVideoSoundOnly;

  /// Under the video sound switch when the picked video is silent.
  ///
  /// In en, this message translates to:
  /// **'This video has no sound'**
  String get clipVideoNoSound;

  /// Shown with a made clip that is missing the video's sound.
  ///
  /// In en, this message translates to:
  /// **'Zema couldn\'t use the video\'s sound in this clip.'**
  String get clipVideoSoundFailed;

  /// Clip background: a plain colour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get clipBackgroundColor;

  /// Clip background: a gradient of two or three colours.
  ///
  /// In en, this message translates to:
  /// **'Mixed colours'**
  String get clipBackgroundMixed;

  /// Mixed background style: colours run from corner to corner.
  ///
  /// In en, this message translates to:
  /// **'Blend'**
  String get clipMixBlend;

  /// Mixed background style: soft lights on a dark colour.
  ///
  /// In en, this message translates to:
  /// **'Glow'**
  String get clipMixGlow;

  /// Mixed background style: waves of colour.
  ///
  /// In en, this message translates to:
  /// **'Waves'**
  String get clipMixWaves;

  /// Screen reader label of a background colour swatch.
  ///
  /// In en, this message translates to:
  /// **'Colour {number}'**
  String clipColorNumber(int number);

  /// Clip look: how much the background is darkened behind the text.
  ///
  /// In en, this message translates to:
  /// **'Transparency'**
  String get clipDim;

  /// Clip transparency slider value.
  ///
  /// In en, this message translates to:
  /// **'{percent} %'**
  String clipDimPercent(int percent);

  /// Clip look: heading for text size, position and colour.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get clipText;

  /// Clip text size.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get clipTextSmall;

  /// Clip text size.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get clipTextMedium;

  /// Clip text size.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get clipTextLarge;

  /// Clip text position.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get clipTextTop;

  /// Clip text position.
  ///
  /// In en, this message translates to:
  /// **'Centre'**
  String get clipTextCenter;

  /// Hint under the lyrics position buttons on the clip screen: the lyrics can be dragged on the preview.
  ///
  /// In en, this message translates to:
  /// **'Or drag the lyrics on the preview to place them anywhere'**
  String get clipDragToMove;

  /// Clip text position.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get clipTextBottom;

  /// Screen reader label of a text colour swatch.
  ///
  /// In en, this message translates to:
  /// **'Text colour {number}'**
  String clipTextColorNumber(int number);

  /// Clip look: show each line's transliteration below it.
  ///
  /// In en, this message translates to:
  /// **'Transliteration'**
  String get clipTransliteration;

  /// Clip look: heading for the names shown at the top.
  ///
  /// In en, this message translates to:
  /// **'Song details'**
  String get clipDetails;

  /// Clip look: the song title shown at the top.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get clipDetailTitle;

  /// Clip look: the artist name shown at the top.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get clipDetailArtist;

  /// Clip look: the album name shown at the top.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get clipDetailAlbum;

  /// Tooltip: edit a name for this clip only.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String clipEditName(String name);

  /// Clip look: heading for the album and artist pictures.
  ///
  /// In en, this message translates to:
  /// **'Pictures'**
  String get clipPictures;

  /// Clip look: the picture next to the names.
  ///
  /// In en, this message translates to:
  /// **'Album picture'**
  String get clipAlbumPicture;

  /// Clip look: a round artist photo next to the names.
  ///
  /// In en, this message translates to:
  /// **'Artist picture'**
  String get clipArtistPicture;

  /// Clip album picture: the song's cover art.
  ///
  /// In en, this message translates to:
  /// **'Cover art'**
  String get clipPictureCover;

  /// Clip artist picture: none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get clipPictureNone;

  /// Clip picture: a photo the user picked.
  ///
  /// In en, this message translates to:
  /// **'Your photo'**
  String get clipPicturePhoto;

  /// Tooltip: pick a gallery photo for the clip.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get clipPictureChoose;

  /// Tooltip: remove the picked photo.
  ///
  /// In en, this message translates to:
  /// **'Remove the photo'**
  String get clipPictureClear;

  /// Clip look: the small Zema mark in the corner.
  ///
  /// In en, this message translates to:
  /// **'Zema mark'**
  String get clipMark;

  /// Clip editor: label above the clip's start time.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get clipStart;

  /// Clip editor: label above the clip's end time.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get clipEnd;

  /// Title of the sheet that picks the clip's start.
  ///
  /// In en, this message translates to:
  /// **'Start the clip at'**
  String get clipStartAt;

  /// Title of the sheet that picks the clip's end.
  ///
  /// In en, this message translates to:
  /// **'End the clip at'**
  String get clipEndAt;

  /// Above the lyric lines to start the clip at.
  ///
  /// In en, this message translates to:
  /// **'Or start at a line'**
  String get clipStartAtLine;

  /// Above the lyric lines to end the clip after.
  ///
  /// In en, this message translates to:
  /// **'Or end after a line'**
  String get clipEndAfterLine;

  /// Short for minutes, beside the minutes wheel.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get clipMinutes;

  /// Short for seconds, beside the seconds wheel.
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get clipSeconds;

  /// Button that takes the time on the wheels, e.g. 1:41.
  ///
  /// In en, this message translates to:
  /// **'Use {time}'**
  String clipUseTime(String time);

  /// How long the clip is.
  ///
  /// In en, this message translates to:
  /// **'Length: {seconds} s'**
  String clipLength(int seconds);

  /// Button that makes the clip this long.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String clipLengthChoice(int seconds);

  /// Button that makes the lyrics video.
  ///
  /// In en, this message translates to:
  /// **'Make video'**
  String get clipMake;

  /// Progress while the video is made.
  ///
  /// In en, this message translates to:
  /// **'Making the video… {percent}%'**
  String clipMaking(int percent);

  /// Shown when making the video failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make the video. Try again.'**
  String get clipFailed;

  /// Button that opens the share menu with the video.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get clipShare;

  /// Snackbar when the share menu couldn't open.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open sharing'**
  String get clipShareFailed;

  /// Button that saves the video to the gallery.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get clipSave;

  /// Snackbar when saving the video failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the video'**
  String get clipSaveFailed;

  /// Note under the clip buttons.
  ///
  /// In en, this message translates to:
  /// **'Some apps mute or remove videos with copyrighted music.'**
  String get clipCopyright;

  /// Title when there are no favorite songs.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get favoritesEmptyTitle;

  /// Explains how to add a favorite.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on Now Playing, or choose \"Add to favorites\" in a song\'s menu.'**
  String get favoritesEmptyMessage;

  /// C04 row that creates a playlist, and the title of the create dialog.
  ///
  /// In en, this message translates to:
  /// **'New playlist'**
  String get playlistNew;

  /// Card at the top of the Playlists tab.
  ///
  /// In en, this message translates to:
  /// **'Create playlist'**
  String get playlistCreate;

  /// Second line of the Create playlist card.
  ///
  /// In en, this message translates to:
  /// **'Keep songs for a feast day or a service together'**
  String get playlistCreateHint;

  /// Playlist menu item and the title of the rename dialog.
  ///
  /// In en, this message translates to:
  /// **'Rename playlist'**
  String get playlistRename;

  /// Label of the playlist name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get playlistName;

  /// Label of the playlist description field.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get playlistDescription;

  /// Error when the playlist name is empty or only spaces.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get playlistNameRequired;

  /// Error when another playlist has the same name, ignoring letter case.
  ///
  /// In en, this message translates to:
  /// **'You already have a playlist with this name'**
  String get playlistNameTaken;

  /// Label of the playlist page's menu button.
  ///
  /// In en, this message translates to:
  /// **'More options for {name}'**
  String playlistMenu(String name);

  /// Playlist menu item.
  ///
  /// In en, this message translates to:
  /// **'Delete playlist'**
  String get playlistDelete;

  /// Title of the confirmation before deleting a playlist.
  ///
  /// In en, this message translates to:
  /// **'Delete playlist?'**
  String get playlistDeleteTitle;

  /// Confirmation before deleting a playlist.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be deleted. The songs stay on your phone.'**
  String playlistDeleteMessage(String name);

  /// Title when an opened playlist no longer exists.
  ///
  /// In en, this message translates to:
  /// **'Playlist not found'**
  String get playlistGoneTitle;

  /// Message when an opened playlist no longer exists.
  ///
  /// In en, this message translates to:
  /// **'This playlist was deleted.'**
  String get playlistGoneMessage;

  /// Button on a playlist page and title of the song picker.
  ///
  /// In en, this message translates to:
  /// **'Add songs'**
  String get playlistAddSongs;

  /// Title on an empty playlist.
  ///
  /// In en, this message translates to:
  /// **'No songs yet'**
  String get playlistEmptyTitle;

  /// Message on an empty playlist.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add songs\" to pick songs from your library.'**
  String get playlistEmptyMessage;

  /// Screen-reader action on a playlist's song rows.
  ///
  /// In en, this message translates to:
  /// **'Remove from playlist'**
  String get playlistRemove;

  /// Snackbar after swiping a song out of a playlist.
  ///
  /// In en, this message translates to:
  /// **'Removed \"{title}\" from the playlist'**
  String playlistRemoved(String title);

  /// Button at the bottom of the song picker.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Add songs} =1{Add 1 song} other{Add {count} songs}}'**
  String playlistAddCount(int count);

  /// Screen-reader value for a picker row whose song is already in the playlist.
  ///
  /// In en, this message translates to:
  /// **'Already in the playlist'**
  String get playlistInPlaylist;

  /// Title of the selection bar in Tracks.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectionCount(int count);

  /// Tooltip of the close button on the selection bar.
  ///
  /// In en, this message translates to:
  /// **'End selection'**
  String get selectionClose;

  /// Selection bar button that selects every song in the (filtered) list.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectionSelectAll;

  /// Title of the playlist sheet opened from the selection bar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 song to a playlist} other{Add {count} songs to a playlist}}'**
  String selectionAddToPlaylistTitle(int count);

  /// Snackbar after adding selected songs to a playlist; songs already there are skipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All already in {name}} =1{Added 1 song to {name}} other{Added {count} songs to {name}}}'**
  String selectionAddedToPlaylist(int count, String name);

  /// Snackbar after queueing the selected songs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 song to the queue} other{Added {count} songs to the queue}}'**
  String selectionAddedToQueue(int count);

  /// Snackbar after favoriting the selected songs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 song to favorites} other{Added {count} songs to favorites}}'**
  String selectionFavorited(int count);

  /// Snackbar after unfavoriting the selected songs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Removed 1 song from favorites} other{Removed {count} songs from favorites}}'**
  String selectionUnfavorited(int count);

  /// Snackbar after hiding the selected songs, with Undo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song hidden} other{{count} songs hidden}}'**
  String selectionHidden(int count);

  /// Heading above the read-only playlists Zema keeps by itself.
  ///
  /// In en, this message translates to:
  /// **'Auto playlists'**
  String get autoPlaylistsHeading;

  /// Auto playlist: songs added in the last 30 days.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get autoRecentlyAdded;

  /// Auto playlist: the 50 songs played most.
  ///
  /// In en, this message translates to:
  /// **'Most played'**
  String get autoMostPlayed;

  /// Auto playlist: the last 50 songs played.
  ///
  /// In en, this message translates to:
  /// **'Recently played'**
  String get autoRecentlyPlayed;

  /// Empty Recently added playlist, title.
  ///
  /// In en, this message translates to:
  /// **'Nothing new'**
  String get autoRecentlyAddedEmptyTitle;

  /// Empty Recently added playlist, message.
  ///
  /// In en, this message translates to:
  /// **'Songs added to your phone in the last 30 days show up here.'**
  String get autoRecentlyAddedEmptyMessage;

  /// Empty Most played or Recently played playlist, title.
  ///
  /// In en, this message translates to:
  /// **'Nothing played yet'**
  String get autoPlayedEmptyTitle;

  /// Empty Most played playlist, message.
  ///
  /// In en, this message translates to:
  /// **'The songs you play most show up here.'**
  String get autoMostPlayedEmptyMessage;

  /// Empty Recently played playlist, message.
  ///
  /// In en, this message translates to:
  /// **'The songs you play show up here, latest first.'**
  String get autoRecentlyPlayedEmptyMessage;

  /// Settings section heading for hidden items, rescan and minimum duration.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get settingsSectionLibrary;

  /// Settings row and page title listing hidden folders.
  ///
  /// In en, this message translates to:
  /// **'Hidden folders'**
  String get settingsHiddenFolders;

  /// Settings row and page title listing hidden songs.
  ///
  /// In en, this message translates to:
  /// **'Hidden songs'**
  String get settingsHiddenSongs;

  /// Settings row that scans the phone for audio again.
  ///
  /// In en, this message translates to:
  /// **'Rescan library'**
  String get settingsRescan;

  /// Value of the Rescan row while a scan runs.
  ///
  /// In en, this message translates to:
  /// **'Scanning…'**
  String get settingsRescanning;

  /// Snackbar after a rescan: how many songs the library now shows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Found 1 song} other{Found {count} songs}}'**
  String settingsRescanDone(int count);

  /// Settings row and dialog title for the minimum song length (hides voice notes).
  ///
  /// In en, this message translates to:
  /// **'Ignore audio shorter than'**
  String get settingsMinDuration;

  /// Setting value: turned off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsOff;

  /// A number of seconds, e.g. 30 s.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String settingsSeconds(int seconds);

  /// Button that brings a hidden folder or song back.
  ///
  /// In en, this message translates to:
  /// **'Unhide'**
  String get actionUnhide;

  /// Hidden folders page when empty, title.
  ///
  /// In en, this message translates to:
  /// **'No hidden folders'**
  String get hiddenFoldersEmptyTitle;

  /// Hidden folders page when empty, message.
  ///
  /// In en, this message translates to:
  /// **'Hide a folder from its menu in Library → Folders.'**
  String get hiddenFoldersEmptyMessage;

  /// Hidden songs page when empty, title.
  ///
  /// In en, this message translates to:
  /// **'No hidden songs'**
  String get hiddenSongsEmptyTitle;

  /// Hidden songs page when empty, message.
  ///
  /// In en, this message translates to:
  /// **'Hide a song from its menu.'**
  String get hiddenSongsEmptyMessage;

  /// Settings section heading for playback options.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get settingsSectionPlayback;

  /// Settings row: the option preselected in the sleep timer.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer default'**
  String get settingsSleepDefault;

  /// Setting value: nothing chosen.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get settingsNone;

  /// Settings switch.
  ///
  /// In en, this message translates to:
  /// **'Pause when headphones are unplugged'**
  String get settingsPauseOnUnplug;

  /// Settings row and dialog title: what happens on navigation prompts, notification sounds and similar.
  ///
  /// In en, this message translates to:
  /// **'When another app plays sound'**
  String get settingsInterruptions;

  /// Interruption option: pause playback.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get settingsInterruptionsPause;

  /// Interruption option: keep playing more quietly.
  ///
  /// In en, this message translates to:
  /// **'Lower volume'**
  String get settingsInterruptionsDuck;

  /// Note under the interruption options.
  ///
  /// In en, this message translates to:
  /// **'Calls always pause.'**
  String get settingsInterruptionsNote;

  /// Settings switch: start the next song without a pause.
  ///
  /// In en, this message translates to:
  /// **'Gapless playback'**
  String get settingsGapless;

  /// Now Playing button: switch the artwork to the lyrics.
  ///
  /// In en, this message translates to:
  /// **'Show lyrics'**
  String get playerShowLyrics;

  /// Now Playing button: switch the lyrics back to the artwork.
  ///
  /// In en, this message translates to:
  /// **'Show artwork'**
  String get playerShowArtwork;

  /// Small label above the first line of each chorus in the lyrics.
  ///
  /// In en, this message translates to:
  /// **'Chorus'**
  String get lyricsChorus;

  /// Read out for the • • • shown in synced lyrics while only music plays.
  ///
  /// In en, this message translates to:
  /// **'Music only'**
  String get lyricsInstrumental;

  /// Switch: show each lyric line in Latin letters below it.
  ///
  /// In en, this message translates to:
  /// **'Show Translations'**
  String get lyricsShowTransliteration;

  /// Lyrics options row for the size of the lyrics text.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get lyricsTextSize;

  /// Button: make the lyrics text smaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get lyricsTextSmaller;

  /// Button: make the lyrics text larger.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get lyricsTextLarger;

  /// Lyrics options row: move the highlight earlier or later to match the audio.
  ///
  /// In en, this message translates to:
  /// **'Sync timing'**
  String get lyricsSyncOffset;

  /// Button: lyrics highlight half a second earlier.
  ///
  /// In en, this message translates to:
  /// **'Show lines earlier'**
  String get lyricsOffsetEarlier;

  /// Button: lyrics highlight half a second later.
  ///
  /// In en, this message translates to:
  /// **'Show lines later'**
  String get lyricsOffsetLater;

  /// Button: set the lyrics timing correction back to zero.
  ///
  /// In en, this message translates to:
  /// **'Reset timing'**
  String get lyricsOffsetReset;

  /// Song menu item (Android): show the song's lyrics in a floating window over other apps while it plays.
  ///
  /// In en, this message translates to:
  /// **'Float lyrics'**
  String get songFloatLyrics;

  /// Snackbar after Float lyrics when the display-over-other-apps permission is missing; Android's settings for it have just opened.
  ///
  /// In en, this message translates to:
  /// **'Allow Zema to display over other apps, then try again'**
  String get songFloatLyricsAllow;

  /// Settings switch (Android): the lyrics of the song playing in Zema float over other apps and the home screen.
  ///
  /// In en, this message translates to:
  /// **'Float lyrics when I leave Zema'**
  String get settingsFloatLyrics;

  /// Song menu item: open the song's page with its full lyrics.
  ///
  /// In en, this message translates to:
  /// **'View lyrics'**
  String get songViewLyrics;

  /// Search chip and group heading: songs found by a line of their lyrics.
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get searchScopeLyrics;

  /// Song page tab with the full lyrics.
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get songDetailLyricsTab;

  /// Song page tab with album, artist and source.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get songDetailInfoTab;

  /// Song page: no audio file on the phone is linked to these lyrics, so it can't be played.
  ///
  /// In en, this message translates to:
  /// **'Not on this phone'**
  String get songDetailNotOnPhone;

  /// Song page: button that opens the song's YouTube video over its lyrics.
  ///
  /// In en, this message translates to:
  /// **'Play video'**
  String get songPlayVideo;

  /// Song page: button for a song that isn't on the phone and has no known video.
  ///
  /// In en, this message translates to:
  /// **'Add a YouTube link'**
  String get songAddVideoLink;

  /// Song page info row label.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get songDetailAlbum;

  /// Song page info row label.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get songDetailArtist;

  /// Song page info row label: where the lyrics and recording come from.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get songDetailSource;

  /// Source of lyrics shipped with the app for testing.
  ///
  /// In en, this message translates to:
  /// **'Bundled sample'**
  String get songSourceBundled;

  /// Source of lyrics that came from a file on the phone.
  ///
  /// In en, this message translates to:
  /// **'Your phone'**
  String get songSourceLocal;

  /// Name of a verse section, used in repeat markers.
  ///
  /// In en, this message translates to:
  /// **'Verse'**
  String get lyricsVerse;

  /// Heading on the song page of a section sung several times in a row, e.g. 'Chorus × 4'.
  ///
  /// In en, this message translates to:
  /// **'{section} × {count}'**
  String lyricsRepeat(String section, int count);

  /// Settings section heading for how lyrics show.
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get settingsSectionLyrics;

  /// Settings row: timing correction for songs without their own.
  ///
  /// In en, this message translates to:
  /// **'Default sync timing'**
  String get settingsLyricsDefaultOffset;

  /// Note under the default sync timing setting.
  ///
  /// In en, this message translates to:
  /// **'Songs you\'ve adjusted in Now Playing keep their own timing.'**
  String get settingsLyricsDefaultOffsetNote;

  /// Snackbar when pulling to refresh the catalog's song list fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the song list. Check your connection.'**
  String get catalogRefreshFailed;

  /// Snackbar when pulling to refresh in a build without a backend.
  ///
  /// In en, this message translates to:
  /// **'The song list isn\'t available in this build.'**
  String get catalogNotConfigured;

  /// C07 title when a song's lyrics aren't downloaded and there is no network.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get lyricsOfflineTitle;

  /// C07 message when a song's lyrics aren't downloaded and there is no network.
  ///
  /// In en, this message translates to:
  /// **'These lyrics haven\'t been downloaded yet. Connect to the internet and try again.'**
  String get lyricsOfflineMessage;

  /// C07 title when downloading a song's lyrics fails for another reason.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the lyrics'**
  String get lyricsLoadFailedTitle;

  /// C07 message when downloading a song's lyrics fails for another reason.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong getting these lyrics. Try again in a moment.'**
  String get lyricsLoadFailedMessage;

  /// Small lyrics panel on Now Playing when the song's lyrics aren't downloaded and there is no network; tapping it opens the full lyrics with Try again.
  ///
  /// In en, this message translates to:
  /// **'Offline: these lyrics aren\'t downloaded yet'**
  String get lyricsPreviewOffline;

  /// Note in Search's Lyrics group when the catalog can't be searched without a network; the lines below come from downloaded songs.
  ///
  /// In en, this message translates to:
  /// **'Offline: showing lyrics saved on this phone'**
  String get searchCatalogOffline;

  /// Note in Search's Lyrics group when searching the catalog fails for another reason; the lines below come from downloaded songs.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search the catalog'**
  String get searchCatalogFailed;

  /// Settings → Lyrics row: how much storage downloaded lyrics take.
  ///
  /// In en, this message translates to:
  /// **'Downloaded lyrics'**
  String get settingsLyricsDownloaded;

  /// Value of the Downloaded lyrics row, e.g. '12 songs · 340 KB'.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song} other{{count} songs}} · {size}'**
  String settingsLyricsDownloadedValue(int count, String size);

  /// Value of the Downloaded lyrics row when nothing is downloaded.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get settingsLyricsDownloadedNone;

  /// Settings → Lyrics row that downloads every song's lyrics for use without a network.
  ///
  /// In en, this message translates to:
  /// **'Download all lyrics for offline'**
  String get settingsLyricsDownloadAll;

  /// Download all row while the song list is being checked, before songs download.
  ///
  /// In en, this message translates to:
  /// **'Checking the song list…'**
  String get settingsLyricsDownloadChecking;

  /// Download all row while downloading, e.g. '12 of 40'.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String settingsLyricsDownloadProgress(int done, int total);

  /// Download all row after every song was downloaded.
  ///
  /// In en, this message translates to:
  /// **'All lyrics downloaded'**
  String get settingsLyricsDownloadDone;

  /// Download all row after the listener cancelled it.
  ///
  /// In en, this message translates to:
  /// **'Cancelled: {done} of {total} saved'**
  String settingsLyricsDownloadCancelled(int done, int total);

  /// Download all row after it stopped because there was no network.
  ///
  /// In en, this message translates to:
  /// **'Stopped: check your connection. {done} of {total} saved'**
  String settingsLyricsDownloadOffline(int done, int total);

  /// Download all row after it stopped for another reason.
  ///
  /// In en, this message translates to:
  /// **'Stopped: something went wrong. {done} of {total} saved'**
  String settingsLyricsDownloadFailed(int done, int total);

  /// Download all row in a build with no lyrics catalog.
  ///
  /// In en, this message translates to:
  /// **'Not available in this build'**
  String get settingsLyricsDownloadUnavailable;

  /// Settings → Lyrics row that deletes downloaded lyrics.
  ///
  /// In en, this message translates to:
  /// **'Clear downloaded lyrics'**
  String get settingsLyricsClear;

  /// Title of the dialog confirming Clear downloaded lyrics.
  ///
  /// In en, this message translates to:
  /// **'Clear downloaded lyrics?'**
  String get settingsLyricsClearTitle;

  /// Message of the dialog confirming Clear downloaded lyrics.
  ///
  /// In en, this message translates to:
  /// **'Songs will download again when you open them online. Your matched songs stay matched.'**
  String get settingsLyricsClearMessage;

  /// Button in the dialog that clears downloaded lyrics.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get settingsLyricsClearConfirm;

  /// Song page tab listing the song's recordings.
  ///
  /// In en, this message translates to:
  /// **'Recordings'**
  String get songDetailRecordingsTab;

  /// Tooltip of the song page's overflow menu.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get songDetailMoreOptions;

  /// Recordings tab when the song has none.
  ///
  /// In en, this message translates to:
  /// **'No recordings yet'**
  String get songRecordingsEmpty;

  /// Label on a recording whose lyrics are timed to it.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get songRecordingSynced;

  /// Label on a recording with no lyrics timing.
  ///
  /// In en, this message translates to:
  /// **'Text only'**
  String get songRecordingTextOnly;

  /// Marks the recording whose timing the lyrics view uses.
  ///
  /// In en, this message translates to:
  /// **'Used for lyrics'**
  String get songRecordingUsed;

  /// Menu item and sheet title for reporting a song's lyrics.
  ///
  /// In en, this message translates to:
  /// **'Report wrong lyrics'**
  String get reportLyrics;

  /// Asks for the reason in the report sheet.
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong?'**
  String get reportReasonPrompt;

  /// Report reason: the words are wrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong words'**
  String get reportReasonWrongWords;

  /// Report reason: the lines show at the wrong time.
  ///
  /// In en, this message translates to:
  /// **'Wrong timing'**
  String get reportReasonWrongTiming;

  /// Report reason: these are another song's lyrics.
  ///
  /// In en, this message translates to:
  /// **'Wrong song'**
  String get reportReasonWrongSong;

  /// Report reason: something else.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportReasonOther;

  /// Label of the report sheet's note field.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get reportNote;

  /// Sends the report.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get reportSend;

  /// Snackbar after a report is accepted.
  ///
  /// In en, this message translates to:
  /// **'Thanks, we\'ll take a look'**
  String get reportSent;

  /// Snackbar after a report is kept on the phone to send later.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline, so it\'ll be sent later'**
  String get reportQueued;

  /// Snackbar when the daily report limit is reached.
  ///
  /// In en, this message translates to:
  /// **'You\'ve sent the most reports for today. Try again tomorrow.'**
  String get reportLimited;

  /// Snackbar when the catalog refuses a report.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the report'**
  String get reportFailed;

  /// Title of the one-time account choice (S04) shown before Home.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Zema'**
  String get accountChoiceTitle;

  /// S04 text above the list of what an account adds.
  ///
  /// In en, this message translates to:
  /// **'Everything works without an account. Sign in with Google to get more:'**
  String get accountChoiceMessage;

  /// What an account adds: contributing to the shared lyrics.
  ///
  /// In en, this message translates to:
  /// **'Add and fix lyrics for everyone'**
  String get accountBenefitContribute;

  /// What an account adds: backup.
  ///
  /// In en, this message translates to:
  /// **'Back up your favorites, playlists and settings'**
  String get accountBenefitBackup;

  /// What an account adds: restore on another phone.
  ///
  /// In en, this message translates to:
  /// **'Get them back on a new phone'**
  String get accountBenefitRestore;

  /// Button that keeps using the app without an account.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get accountContinueAsGuest;

  /// Button that opens the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountSignIn;

  /// Title of the sign-in screen (S24).
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// Heading on the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Zema'**
  String get signInHeading;

  /// Button that opens the Google account picker.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInWithGoogle;

  /// Small note under the sign-in buttons.
  ///
  /// In en, this message translates to:
  /// **'Your Google name and photo are used for your profile. You can change the name later.'**
  String get signInGoogleNote;

  /// Snackbar when sign-in fails because the phone is offline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again when you\'re online.'**
  String get signInOffline;

  /// Snackbar when Google or the server refuses the sign-in.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in. Try again.'**
  String get signInFailed;

  /// Home header button that opens Profile (S25).
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get homeProfileTooltip;

  /// Title of the Profile screen (S25).
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// Shown instead of a name on Profile when not signed in.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get profileGuestName;

  /// Heading of the sign-in card on Profile for a guest.
  ///
  /// In en, this message translates to:
  /// **'Sign in to do more'**
  String get profileSignInCardTitle;

  /// Role badge: a signed-in user who can add lyrics.
  ///
  /// In en, this message translates to:
  /// **'Contributor'**
  String get profileRoleContributor;

  /// Role badge: a user who reviews contributions.
  ///
  /// In en, this message translates to:
  /// **'Moderator'**
  String get profileRoleModerator;

  /// Role badge: an administrator.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get profileRoleAdmin;

  /// Profile section holding the link to Settings.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get profileSectionGeneral;

  /// Profile section holding Sign out and Delete account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileSectionAccount;

  /// Tooltip of the edit button next to the name, and title of its dialog.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get profileEditName;

  /// Label of the name field in the Edit name dialog.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get profileNameLabel;

  /// Snackbar when the new name can't be saved because the phone is offline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Your name wasn\'t changed.'**
  String get profileNameOffline;

  /// Snackbar when the server refuses the new name.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your name. Try again.'**
  String get profileNameFailed;

  /// Profile row and dialog button that signs out.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOut;

  /// Title of the sign-out confirmation.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get profileSignOutTitle;

  /// Sign-out confirmation text.
  ///
  /// In en, this message translates to:
  /// **'Your songs, playlists and favorites stay on this phone.'**
  String get profileSignOutMessage;

  /// Profile row that starts deleting the account.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get profileDeleteAccount;

  /// Title of the first delete-account dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get profileDeleteTitle;

  /// First delete-account dialog: what is deleted and what stays.
  ///
  /// In en, this message translates to:
  /// **'This deletes your Zema account, your profile and your cloud backup. Lyrics you contributed stay, without your name.\n\nSongs, playlists and favorites on this phone stay.'**
  String get profileDeleteMessage;

  /// Button that goes on to the second delete-account dialog.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get profileDeleteContinue;

  /// Title of the second delete-account dialog.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone'**
  String get profileDeleteConfirmTitle;

  /// Second delete-account dialog text.
  ///
  /// In en, this message translates to:
  /// **'Your account and cloud backup will be deleted now, and you\'ll be signed out.'**
  String get profileDeleteConfirmMessage;

  /// Shown while the account is being deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account…'**
  String get profileDeleting;

  /// Snackbar when deleting fails because the phone is offline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Your account wasn\'t deleted.'**
  String get profileDeleteOffline;

  /// Snackbar when the server fails to delete the account.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete your account. Try again later.'**
  String get profileDeleteFailed;

  /// Title of the sheet (C09) shown when a guest tries something that needs an account.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get signInPromptTitle;

  /// Closes the sign-in sheet (C09) without signing in.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get signInPromptNotNow;

  /// Settings section holding Account & backup.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsSectionAccount;

  /// Settings row opening Backup & sync, or the sign-in sheet for a guest.
  ///
  /// In en, this message translates to:
  /// **'Account & backup'**
  String get settingsAccountBackup;

  /// Why Backup & sync needs an account, on the sign-in sheet.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google to back up your favorites, playlists and settings, and get them back on a new phone.'**
  String get backupSignInReason;

  /// Title of the Backup & sync screen (S25b).
  ///
  /// In en, this message translates to:
  /// **'Backup & sync'**
  String get backupTitle;

  /// Heading of the list of what a backup holds.
  ///
  /// In en, this message translates to:
  /// **'What\'s backed up'**
  String get backupIncludedTitle;

  /// What a backup holds.
  ///
  /// In en, this message translates to:
  /// **'Favorites, playlists, the lyrics you chose for songs, hidden folders and songs, and your settings.'**
  String get backupIncluded;

  /// Heading of what a backup leaves out.
  ///
  /// In en, this message translates to:
  /// **'Not backed up'**
  String get backupNotIncludedTitle;

  /// What a backup leaves out, and how songs are found again.
  ///
  /// In en, this message translates to:
  /// **'Your audio files, play history and downloaded lyrics. On a new phone, songs are found again by their title, artist, length and file name.'**
  String get backupNotIncluded;

  /// Backup & sync section with the last backup, Back up now and Auto backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupSectionStatus;

  /// Label of the row showing when the last backup was made.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get backupLast;

  /// Last backup value when there has been none.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get backupNever;

  /// When the last backup was made, e.g. 'Oct 30, 2026, 2:15 PM'.
  ///
  /// In en, this message translates to:
  /// **'{date}, {time}'**
  String backupLastAt(String date, String time);

  /// Row that uploads a backup at once.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNow;

  /// Switch for the daily automatic backup.
  ///
  /// In en, this message translates to:
  /// **'Auto backup'**
  String get backupAuto;

  /// When auto backup runs, shown beside its switch.
  ///
  /// In en, this message translates to:
  /// **'Daily on Wi-Fi'**
  String get backupAutoNote;

  /// Shown under the last backup time when it failed offline.
  ///
  /// In en, this message translates to:
  /// **'The last backup failed: no connection.'**
  String get backupErrorOffline;

  /// Shown under the last backup time when the server failed.
  ///
  /// In en, this message translates to:
  /// **'The last backup failed. Try again later.'**
  String get backupErrorFailed;

  /// Shown when auto backup stopped because the cloud backup came from elsewhere.
  ///
  /// In en, this message translates to:
  /// **'The cloud has a backup from another phone. Back up now to replace it.'**
  String get backupErrorOther;

  /// Message after Back up now succeeds.
  ///
  /// In en, this message translates to:
  /// **'Backed up'**
  String get backupDone;

  /// Message when Back up now fails offline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Your backup wasn\'t changed.'**
  String get backupOffline;

  /// Message when Back up now fails on the server.
  ///
  /// In en, this message translates to:
  /// **'Backup failed. Your backup wasn\'t changed.'**
  String get backupFailed;

  /// Title of the warning before replacing a backup made elsewhere.
  ///
  /// In en, this message translates to:
  /// **'Replace the cloud backup?'**
  String get backupReplaceTitle;

  /// Warning before replacing a backup this phone didn't make.
  ///
  /// In en, this message translates to:
  /// **'The backup from {date} was made on another phone, or kept when you started fresh. Backing up now replaces it with this phone\'s library.'**
  String backupReplaceMessage(String date);

  /// Confirms replacing the cloud backup.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get backupReplace;

  /// Title of the Restore screen (S26).
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreTitle;

  /// Shown while the cloud backup downloads.
  ///
  /// In en, this message translates to:
  /// **'Looking for your backup…'**
  String get restoreLoading;

  /// What the cloud backup holds. {favorites} and {playlists} are restoreCountFavorites and restoreCountPlaylists.
  ///
  /// In en, this message translates to:
  /// **'We found your backup from {date}: {favorites}, {playlists}, settings.'**
  String restoreFound(String date, String favorites, String playlists);

  /// Number of favorites in a backup.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 favorite} other{{count} favorites}}'**
  String restoreCountFavorites(int count);

  /// Number of playlists in a backup.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 playlist} other{{count} playlists}}'**
  String restoreCountPlaylists(int count);

  /// How a restore merges.
  ///
  /// In en, this message translates to:
  /// **'Restoring adds them to what\'s on this phone, and replaces your settings. Nothing here is removed.'**
  String get restoreMergeNote;

  /// Button that restores the backup.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// Button that leaves the backup in the cloud and changes nothing on this phone.
  ///
  /// In en, this message translates to:
  /// **'Start fresh'**
  String get restoreStartFresh;

  /// Explains Start fresh.
  ///
  /// In en, this message translates to:
  /// **'Start fresh keeps your backup in the cloud and changes nothing here.'**
  String get restoreStartFreshNote;

  /// Shown when the account has no cloud backup.
  ///
  /// In en, this message translates to:
  /// **'There\'s no backup for this account yet.'**
  String get restoreNone;

  /// Shown when the backup can't be downloaded offline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again when you\'re online.'**
  String get restoreOffline;

  /// Shown when the backup can't be read or restored.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore your backup. Try again later.'**
  String get restoreFailed;

  /// Shown when the backup's format is newer than this app.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of Zema. Update the app to restore it.'**
  String get restoreNewer;

  /// Retries loading the backup.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get restoreRetry;

  /// Shown while the library is scanned before a restore.
  ///
  /// In en, this message translates to:
  /// **'Finding the songs on this phone…'**
  String get restoreWaitingForScan;

  /// Shown while a backup is merged.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get restoreRunning;

  /// Heading after a restore.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get restoreDoneTitle;

  /// Restore summary line.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 favorite added} other{{count} favorites added}}'**
  String restoreDoneFavorites(int count);

  /// Restore summary line.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song added to playlists} other{{count} songs added to playlists}}'**
  String restoreDonePlaylists(int count);

  /// Restore summary line.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lyrics choice added} other{{count} lyrics choices added}}'**
  String restoreDoneChoices(int count);

  /// Restore summary line.
  ///
  /// In en, this message translates to:
  /// **'Settings restored'**
  String get restoreDoneSettings;

  /// Heading of the songs a restore couldn't find.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song isn\'t on this phone} other{{count} songs aren\'t on this phone}}'**
  String restoreNotFoundTitle(int count);

  /// Explains what happens to songs not found.
  ///
  /// In en, this message translates to:
  /// **'They\'re kept, and added as soon as they show up on this phone.'**
  String get restoreNotFoundNote;

  /// Closes the Restore screen after a restore.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get restoreDone;

  /// Backup & sync row opening the Restore screen.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get backupRestore;

  /// Under the Contribute tab's title (S05).
  ///
  /// In en, this message translates to:
  /// **'Help everyone sing along'**
  String get contributeSubtitle;

  /// Title of the steps card on S05.
  ///
  /// In en, this message translates to:
  /// **'How contributing works'**
  String get contributeHowTitle;

  /// Step 1 of contributing.
  ///
  /// In en, this message translates to:
  /// **'Write the lyrics'**
  String get contributeStepLyrics;

  /// Explains step 1.
  ///
  /// In en, this message translates to:
  /// **'Type or paste the words. Mark verses and the chorus.'**
  String get contributeStepLyricsBody;

  /// Step 2 of contributing.
  ///
  /// In en, this message translates to:
  /// **'Link a recording'**
  String get contributeStepRecording;

  /// Explains step 2.
  ///
  /// In en, this message translates to:
  /// **'A YouTube link, a Telegram audio, or a file on your phone.'**
  String get contributeStepRecordingBody;

  /// Step 3 of contributing.
  ///
  /// In en, this message translates to:
  /// **'Sync the lines'**
  String get contributeStepSync;

  /// Explains step 3.
  ///
  /// In en, this message translates to:
  /// **'Play the song and tap when each line starts.'**
  String get contributeStepSyncBody;

  /// Step 4 of contributing.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get contributeStepReview;

  /// Explains step 4.
  ///
  /// In en, this message translates to:
  /// **'A moderator checks it, then everyone can sing along.'**
  String get contributeStepReviewBody;

  /// Starts a new contribution; also the flow's title.
  ///
  /// In en, this message translates to:
  /// **'Add lyrics'**
  String get contributeAddLyrics;

  /// S05 in a build without a backend: lyrics can only be saved on the phone.
  ///
  /// In en, this message translates to:
  /// **'Your lyrics stay on this phone. This version of the app can\'t send them to the online catalog.'**
  String get contributeNoBackend;

  /// Heading of the drafts list on S05.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get contributeDraftsTitle;

  /// A draft with no title yet.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get contributeDraftUntitled;

  /// A draft's step and when it last changed.
  ///
  /// In en, this message translates to:
  /// **'{step} · {time}'**
  String contributeDraftSubtitle(String step, String time);

  /// Deletes a draft (button and tooltip).
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get contributeDraftDelete;

  /// Title of the confirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete this draft?'**
  String get contributeDraftDeleteTitle;

  /// Confirmation message.
  ///
  /// In en, this message translates to:
  /// **'“{title}” will be deleted from this phone.'**
  String contributeDraftDeleteMessage(String title);

  /// Shown when a draft was deleted elsewhere.
  ///
  /// In en, this message translates to:
  /// **'This draft no longer exists.'**
  String get contributeDraftGone;

  /// Song title field (S19).
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get contributeFieldTitle;

  /// Transliteration field (S19).
  ///
  /// In en, this message translates to:
  /// **'Title in Latin letters (optional)'**
  String get contributeFieldTransliteration;

  /// Artist field (S19).
  ///
  /// In en, this message translates to:
  /// **'Artist or choir'**
  String get contributeFieldArtist;

  /// Album field (S19).
  ///
  /// In en, this message translates to:
  /// **'Album (optional)'**
  String get contributeFieldAlbum;

  /// Error under an empty title.
  ///
  /// In en, this message translates to:
  /// **'Enter the song\'s title'**
  String get contributeTitleRequired;

  /// Error under a long title.
  ///
  /// In en, this message translates to:
  /// **'Keep the title under 200 characters'**
  String get contributeTitleTooLong;

  /// Error when a detail is too long.
  ///
  /// In en, this message translates to:
  /// **'Keep the transliteration, artist and album under 200 characters each.'**
  String get contributeFieldTooLong;

  /// Tells the user drafts save themselves.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone as you type'**
  String get contributeSavedOnPhone;

  /// A verse block's label, numbered.
  ///
  /// In en, this message translates to:
  /// **'Verse {n}'**
  String contributeBlockVerse(int n);

  /// A chorus block's label when the song has more than one chorus.
  ///
  /// In en, this message translates to:
  /// **'Chorus {n}'**
  String contributeBlockChorusN(int n);

  /// The bridge block kind.
  ///
  /// In en, this message translates to:
  /// **'Bridge'**
  String get contributeBlockBridge;

  /// A bridge block's label when there is more than one.
  ///
  /// In en, this message translates to:
  /// **'Bridge {n}'**
  String contributeBlockBridgeN(int n);

  /// A block that is neither verse, chorus nor bridge (an intro, a spoken part).
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get contributeBlockOther;

  /// An other block's label when there is more than one.
  ///
  /// In en, this message translates to:
  /// **'Other {n}'**
  String contributeBlockOtherN(int n);

  /// Tooltip of the menu that changes a block's kind.
  ///
  /// In en, this message translates to:
  /// **'Block type'**
  String get contributeBlockKind;

  /// Tooltip of a block's menu.
  ///
  /// In en, this message translates to:
  /// **'Block options'**
  String get contributeBlockMenu;

  /// Moves a block up.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get contributeBlockMoveUp;

  /// Moves a block down.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get contributeBlockMoveDown;

  /// Opens a field for the block's lines in Latin letters.
  ///
  /// In en, this message translates to:
  /// **'Add Latin letters'**
  String get contributeBlockShowLatin;

  /// Closes the block's Latin-letters field while it's empty.
  ///
  /// In en, this message translates to:
  /// **'Hide Latin letters'**
  String get contributeBlockHideLatin;

  /// Label of a block's transliteration field.
  ///
  /// In en, this message translates to:
  /// **'In Latin letters (optional)'**
  String get contributeBlockLatin;

  /// Helper under a block's transliteration field.
  ///
  /// In en, this message translates to:
  /// **'One row for each line above, in the same order.'**
  String get contributeBlockLatinHelp;

  /// Deletes a block (menu item and confirm button).
  ///
  /// In en, this message translates to:
  /// **'Delete block'**
  String get contributeBlockDelete;

  /// Title when deleting a block.
  ///
  /// In en, this message translates to:
  /// **'Delete {block}?'**
  String contributeBlockDeleteTitle(String block);

  /// Body when deleting a block; count is how often it's in the play order.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Its lines will be deleted.} =1{Its lines will be deleted, and it\'s taken out of the play order.} other{Its lines will be deleted, and its {count} places in the play order are taken out.}}'**
  String contributeBlockDeleteMessage(int count);

  /// Hint in an empty block.
  ///
  /// In en, this message translates to:
  /// **'Type the lines, one per row'**
  String get contributeBlockHint;

  /// Error when a block has an empty row between lines.
  ///
  /// In en, this message translates to:
  /// **'Remove empty rows. To start a new part, add a block.'**
  String get contributeBlockBlankLine;

  /// Error when a line is too long.
  ///
  /// In en, this message translates to:
  /// **'Keep each line under {max} characters'**
  String contributeLineTooLong(int max);

  /// Error when the blocks have too many lines in total.
  ///
  /// In en, this message translates to:
  /// **'Songs can have up to {max} written lines.'**
  String contributeTooManyLines(int max);

  /// Hint above the blocks.
  ///
  /// In en, this message translates to:
  /// **'Write the chorus once. Then add it to the play order every time it\'s sung.'**
  String get contributeChorusHint;

  /// Adds a block.
  ///
  /// In en, this message translates to:
  /// **'Add block'**
  String get contributeAddBlock;

  /// Opens the dialog that splits pasted lyrics into blocks.
  ///
  /// In en, this message translates to:
  /// **'Paste all text'**
  String get contributePasteAll;

  /// Explains how pasted text is split.
  ///
  /// In en, this message translates to:
  /// **'Paste the whole song. A blank line starts a new block, and a block that comes again becomes the chorus.'**
  String get contributePasteHelp;

  /// Added when pasting would replace existing blocks.
  ///
  /// In en, this message translates to:
  /// **'This replaces the blocks you have.'**
  String get contributePasteReplaces;

  /// Confirms pasting.
  ///
  /// In en, this message translates to:
  /// **'Split into blocks'**
  String get contributePasteSplit;

  /// Shown after pasting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 block made. Check its type and the play order.} other{{count} blocks made. Check their types and the play order.}}'**
  String contributePasted(int count);

  /// Heading of the play order strip.
  ///
  /// In en, this message translates to:
  /// **'Play order'**
  String get contributePlayOrder;

  /// Help under the play order heading.
  ///
  /// In en, this message translates to:
  /// **'Tap an entry to move or remove it.'**
  String get contributePlayOrderHelp;

  /// Tooltip of a play order entry.
  ///
  /// In en, this message translates to:
  /// **'Entry {n} of the play order'**
  String contributePlayOrderEntry(int n);

  /// Adds a block to the end of the play order.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get contributePlayOrderAdd;

  /// Moves a play order entry one place earlier.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get contributePlayOrderEarlier;

  /// Moves a play order entry one place later.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get contributePlayOrderLater;

  /// Removes an entry from the play order.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get contributePlayOrderRemove;

  /// Error when the play order is empty.
  ///
  /// In en, this message translates to:
  /// **'Add at least one block to the play order.'**
  String get contributePlayOrderEmpty;

  /// Goes from the lyrics to step 2.
  ///
  /// In en, this message translates to:
  /// **'Next: link a recording'**
  String get contributeNextRecording;

  /// S20 heading.
  ///
  /// In en, this message translates to:
  /// **'Which recording are these lyrics for?'**
  String get contributeRecordingTitle;

  /// S20 explanation.
  ///
  /// In en, this message translates to:
  /// **'Timings belong to one performance. Pick the one you\'ll sync with.'**
  String get contributeRecordingBody;

  /// S20 choice: a track in the library.
  ///
  /// In en, this message translates to:
  /// **'A song on this phone'**
  String get contributeRecordingLocal;

  /// S20 choice: a YouTube video.
  ///
  /// In en, this message translates to:
  /// **'A YouTube link'**
  String get contributeRecordingYoutube;

  /// S20 choice: an audio file shared to Zema from Telegram or another app.
  ///
  /// In en, this message translates to:
  /// **'An audio from Telegram'**
  String get contributeRecordingShared;

  /// Field for the recording's performer.
  ///
  /// In en, this message translates to:
  /// **'Artist or choir in this recording'**
  String get contributeRecordingArtist;

  /// Opens the list of songs on the phone.
  ///
  /// In en, this message translates to:
  /// **'Choose a song'**
  String get contributeChooseSong;

  /// Chooses another song.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get contributeChange;

  /// Shown in the song picker when the library is empty.
  ///
  /// In en, this message translates to:
  /// **'No songs on this phone yet.'**
  String get contributeNoSongs;

  /// Field for a YouTube link.
  ///
  /// In en, this message translates to:
  /// **'YouTube link'**
  String get contributeYoutubeLink;

  /// Error for a link that isn't one YouTube video (a playlist, a channel, another site).
  ///
  /// In en, this message translates to:
  /// **'This isn\'t a link to one video. Copy the link from the video\'s Share button.'**
  String get contributeYoutubeBadLink;

  /// Field for the video's title when it can't be looked up.
  ///
  /// In en, this message translates to:
  /// **'Video title'**
  String get contributeYoutubeTitle;

  /// Helper when the YouTube lookup failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t look up the video. Type its title, or try again online.'**
  String get contributeYoutubeOffline;

  /// Field for the video's length, as m:ss.
  ///
  /// In en, this message translates to:
  /// **'Length (optional)'**
  String get contributeYoutubeDuration;

  /// Error for a length that doesn't read.
  ///
  /// In en, this message translates to:
  /// **'Type the length as minutes:seconds, like 4:05'**
  String get contributeYoutubeBadDuration;

  /// How to share an audio file from Telegram to Zema.
  ///
  /// In en, this message translates to:
  /// **'In Telegram, open the audio\'s menu, tap Share, and choose Zema. It opens here.'**
  String get contributeSharedHow;

  /// Goes from the recording to the sync step.
  ///
  /// In en, this message translates to:
  /// **'Next: sync the lines'**
  String get contributeNextSync;

  /// Goes to the review step (YouTube skips syncing).
  ///
  /// In en, this message translates to:
  /// **'Next: review'**
  String get contributeNextReview;

  /// Goes to the previous step.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get contributeBack;

  /// Sends a new song without a recording or timings.
  ///
  /// In en, this message translates to:
  /// **'Skip, lyrics only'**
  String get contributeSkipRecording;

  /// Shown when Next is pressed on S20 while the lyrics still have problems.
  ///
  /// In en, this message translates to:
  /// **'Finish the lyrics first.'**
  String get contributeLyricsFirst;

  /// Temporary text for steps not built yet.
  ///
  /// In en, this message translates to:
  /// **'This step is coming in the next update.'**
  String get contributeStepLater;

  /// Shown when an audio file is shared to an app without a backend.
  ///
  /// In en, this message translates to:
  /// **'Contributing needs the online catalog, which this version of the app doesn\'t have.'**
  String get contributeShareNeedsBackend;

  /// S21 when the track or shared file is gone.
  ///
  /// In en, this message translates to:
  /// **'This recording isn\'t on this phone any more, so it can\'t be played for syncing.'**
  String get contributeSyncNoAudio;

  /// Goes back to S20 from S21.
  ///
  /// In en, this message translates to:
  /// **'Choose another recording'**
  String get contributeSyncChooseRecording;

  /// Under the line the next tap times.
  ///
  /// In en, this message translates to:
  /// **'Tap when this line starts'**
  String get contributeSyncTapHint;

  /// Tooltip: nudges a line's start earlier.
  ///
  /// In en, this message translates to:
  /// **'0.1 s earlier (hold to keep moving)'**
  String get contributeSyncEarlier;

  /// Tooltip: nudges a line's start later.
  ///
  /// In en, this message translates to:
  /// **'0.1 s later (hold to keep moving)'**
  String get contributeSyncLater;

  /// Clears this line's time and later ones, and plays from just before it.
  ///
  /// In en, this message translates to:
  /// **'Redo from here'**
  String get contributeSyncRedo;

  /// Clears the last time tapped.
  ///
  /// In en, this message translates to:
  /// **'Undo last tap'**
  String get contributeSyncUndo;

  /// Leaves S21 without timings.
  ///
  /// In en, this message translates to:
  /// **'Skip, send text only'**
  String get contributeSyncSkip;

  /// The big button that times the next line.
  ///
  /// In en, this message translates to:
  /// **'Tap — next line'**
  String get contributeSyncTap;

  /// The big button while the recording is paused; pressing it plays.
  ///
  /// In en, this message translates to:
  /// **'Play to start'**
  String get contributeSyncPressPlay;

  /// Moves playback back 5 seconds.
  ///
  /// In en, this message translates to:
  /// **'−5 s'**
  String get contributeSyncBack5;

  /// Moves playback forward 5 seconds.
  ///
  /// In en, this message translates to:
  /// **'+5 s'**
  String get contributeSyncForward5;

  /// Playback speed button at normal speed; tap for 0.75×.
  ///
  /// In en, this message translates to:
  /// **'1×'**
  String get contributeSyncSpeedNormal;

  /// Playback speed button at 0.75×; tap for normal speed.
  ///
  /// In en, this message translates to:
  /// **'0.75×'**
  String get contributeSyncSpeedSlow;

  /// S21 view with every line in a list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get contributeSyncList;

  /// S21 view with one line large and a big tap area.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get contributeSyncFocus;

  /// Plays the song from the start with the lyrics highlighting.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get contributeSyncPreview;

  /// Leaves the preview.
  ///
  /// In en, this message translates to:
  /// **'Back to syncing'**
  String get contributeSyncEndPreview;

  /// The Focus view's tap area while playing.
  ///
  /// In en, this message translates to:
  /// **'Tap when you hear it'**
  String get contributeSyncHearIt;

  /// The time of the line before, in the Focus view.
  ///
  /// In en, this message translates to:
  /// **'✓ {time}'**
  String contributeSyncTimedAt(String time);

  /// The Focus view when all lines are timed.
  ///
  /// In en, this message translates to:
  /// **'Every line has a time. Check it with Preview.'**
  String get contributeSyncAllTimed;

  /// Tooltip of S21 menu with Skip.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get contributeSyncMore;

  /// S22 text above the parts of the contribution.
  ///
  /// In en, this message translates to:
  /// **'Check everything, then send it. A moderator checks it before everyone can see it.'**
  String get contributeReviewIntro;

  /// S22 part with the title, artist and album.
  ///
  /// In en, this message translates to:
  /// **'Song'**
  String get contributeReviewSong;

  /// S22 part with the lyrics in play order.
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get contributeReviewLyrics;

  /// S22 part with the linked recording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get contributeReviewRecording;

  /// S22 part with the sync status.
  ///
  /// In en, this message translates to:
  /// **'Timings'**
  String get contributeReviewSync;

  /// S22 button that goes back to a step.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get contributeReviewEdit;

  /// Screen reader label of S22's Edit for the song.
  ///
  /// In en, this message translates to:
  /// **'Edit song details'**
  String get contributeReviewEditSong;

  /// Screen reader label of S22's Edit for the lyrics.
  ///
  /// In en, this message translates to:
  /// **'Edit lyrics'**
  String get contributeReviewEditLyrics;

  /// Screen reader label of S22's Edit for the recording.
  ///
  /// In en, this message translates to:
  /// **'Edit recording'**
  String get contributeReviewEditRecording;

  /// Screen reader label of S22's Edit for the timings.
  ///
  /// In en, this message translates to:
  /// **'Edit timings'**
  String get contributeReviewEditSync;

  /// S22 when no recording is linked.
  ///
  /// In en, this message translates to:
  /// **'No recording. Lyrics only.'**
  String get contributeReviewNoRecording;

  /// S22 recording title when the video's title isn't known.
  ///
  /// In en, this message translates to:
  /// **'YouTube video'**
  String get contributeReviewYoutubeVideo;

  /// S22 sync status: every line has a time.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get contributeReviewSynced;

  /// S22 sync status: sent without timings.
  ///
  /// In en, this message translates to:
  /// **'Text only'**
  String get contributeReviewTextOnly;

  /// S22 button that sends the contribution.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get contributeSubmit;

  /// Screen reader label of the progress while sending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get contributeSubmitSending;

  /// Message after sending a contribution.
  ///
  /// In en, this message translates to:
  /// **'Sent for review. Its lyrics show on this phone now, and for everyone once a moderator approves them.'**
  String get contributeSubmitSent;

  /// S22 when sending failed offline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline, so it wasn\'t sent. Your draft is kept. Try again when you\'re online.'**
  String get contributeSubmitOffline;

  /// S22 when sending failed with a server error.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem, so it wasn\'t sent. Your draft is kept. Try again.'**
  String get contributeSubmitFailed;

  /// S22 when sending needs a sign-in.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed out, so it wasn\'t sent. Sign in again, then send it. Your draft is kept.'**
  String get contributeSubmitSignIn;

  /// S22 when the limit of open contributions is reached.
  ///
  /// In en, this message translates to:
  /// **'You already have {max} contributions waiting for review, the most allowed. Send this one once some are reviewed. Your draft is kept.'**
  String contributeSubmitTooManyOpen(int max);

  /// S22 when the daily limit is reached.
  ///
  /// In en, this message translates to:
  /// **'You can send up to {max} contributions a day. Your draft is kept. Send it tomorrow.'**
  String contributeSubmitTooManyToday(int max);

  /// S22 when the lyrics break a rule.
  ///
  /// In en, this message translates to:
  /// **'Something in the lyrics isn\'t right. Check them, then send again.'**
  String get contributeSubmitFixLyrics;

  /// S22 when the recording breaks a rule.
  ///
  /// In en, this message translates to:
  /// **'Something about the recording isn\'t right. Check it, then send again.'**
  String get contributeSubmitFixRecording;

  /// S22 when the timings break a rule.
  ///
  /// In en, this message translates to:
  /// **'The timings don\'t fit the lyrics or the recording. Sync again, then send.'**
  String get contributeSubmitFixSync;

  /// S22 when the backend refused for another reason.
  ///
  /// In en, this message translates to:
  /// **'The server didn\'t accept it. Your draft is kept. Check each step and try again.'**
  String get contributeSubmitRefused;

  /// Chip on lyrics the user sent that a moderator hasn't checked yet; only this phone shows them.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get lyricsPendingReview;

  /// Shown on S19 when the typed title matches catalog songs.
  ///
  /// In en, this message translates to:
  /// **'A similar song exists'**
  String get contributeSimilarTitle;

  /// Under the similar-song heading on S19.
  ///
  /// In en, this message translates to:
  /// **'If it\'s the same song, add your recording to it or suggest a correction instead.'**
  String get contributeSimilarHelp;

  /// Switches the draft to adding a recording of the matched song.
  ///
  /// In en, this message translates to:
  /// **'Add a recording'**
  String get contributeSimilarAddRecording;

  /// Switches the draft to correcting the matched song's lyrics.
  ///
  /// In en, this message translates to:
  /// **'Suggest a correction'**
  String get contributeSimilarCorrect;

  /// Tooltip of the button that hides the similar-song warning.
  ///
  /// In en, this message translates to:
  /// **'Not the same song'**
  String get contributeSimilarIgnore;

  /// Snackbar when the matched song can't be downloaded.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open that song. Check your connection and try again.'**
  String get contributeSimilarUnavailable;

  /// Search with no results: starts a new song with the query as its title.
  ///
  /// In en, this message translates to:
  /// **'Add this song\'s lyrics'**
  String get contributeEntryAddSongLyrics;

  /// Song detail menu: adds a recording to this catalog song.
  ///
  /// In en, this message translates to:
  /// **'Link a recording'**
  String get contributeEntryLinkRecording;

  /// Song detail menu: times the lyrics for the phone's recording of this song.
  ///
  /// In en, this message translates to:
  /// **'Sync this recording'**
  String get contributeEntrySyncRecording;

  /// Song detail menu: opens S19 filled with this song to fix it.
  ///
  /// In en, this message translates to:
  /// **'Suggest a correction'**
  String get contributeCorrectionSuggest;

  /// Shown at the top of S19 for a correction.
  ///
  /// In en, this message translates to:
  /// **'You\'re correcting the catalog\'s lyrics. Change only what\'s wrong; a moderator checks it.'**
  String get contributeCorrectionNote;

  /// Heading of the list of lines a correction changes.
  ///
  /// In en, this message translates to:
  /// **'Changed lines'**
  String get contributeCorrectionChanges;

  /// When a correction changes no line.
  ///
  /// In en, this message translates to:
  /// **'No lines changed.'**
  String get contributeCorrectionNoChanges;

  /// Label of a line the correction adds.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get contributeCorrectionAdded;

  /// Label of a line the correction removes.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get contributeCorrectionRemoved;

  /// Label of a line the correction changes.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get contributeCorrectionChanged;

  /// Above the recordings a correction would leave unsynced.
  ///
  /// In en, this message translates to:
  /// **'The number of sung lines changes, so these recordings lose their timings until someone syncs them again:'**
  String get contributeCorrectionLosesTimings;

  /// Title of the flow when adding a recording to a catalog song.
  ///
  /// In en, this message translates to:
  /// **'Link a recording'**
  String get contributeFlowRecordingTitle;

  /// Title of the flow when syncing a catalog recording.
  ///
  /// In en, this message translates to:
  /// **'Sync a recording'**
  String get contributeFlowSyncTitle;

  /// S23's title, and its link on S05 and Profile
  ///
  /// In en, this message translates to:
  /// **'My contributions'**
  String get myContributionsTitle;

  /// S23 tab: waiting for review
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get myContributionsPending;

  /// S23 tab
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get myContributionsApproved;

  /// S23 tab: a moderator sent it back
  ///
  /// In en, this message translates to:
  /// **'Needs changes'**
  String get myContributionsNeedsChanges;

  /// S23 tab
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get myContributionsRejected;

  /// S23: a tab with no contributions
  ///
  /// In en, this message translates to:
  /// **'Nothing here.'**
  String get myContributionsEmpty;

  /// S23: the fetch failed and nothing was loaded before
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your contributions. Check your connection.'**
  String get myContributionsOffline;

  /// S23 card: when it was sent
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String myContributionsSent(String date);

  /// S23 card: when a moderator decided
  ///
  /// In en, this message translates to:
  /// **'Reviewed {date}'**
  String myContributionsReviewed(String date);

  /// S23 card: the moderator's comment
  ///
  /// In en, this message translates to:
  /// **'Comment: {note}'**
  String myContributionsComment(String note);

  /// S23 card: why it was rejected
  ///
  /// In en, this message translates to:
  /// **'Reason: {note}'**
  String myContributionsReason(String note);

  /// S23 Needs changes card: reopens the flow
  ///
  /// In en, this message translates to:
  /// **'Edit and resend'**
  String get myContributionsEdit;

  /// S23: a recording or sync sent back for changes whose details this phone doesn't have
  ///
  /// In en, this message translates to:
  /// **'This one can only be edited on the phone it was sent from.'**
  String get myContributionsEditUnavailable;

  /// Screen reader label for the badge on Profile and My contributions
  ///
  /// In en, this message translates to:
  /// **'New updates'**
  String get myContributionsNew;

  /// Kind of contribution
  ///
  /// In en, this message translates to:
  /// **'New song'**
  String get contributionKindNewSong;

  /// Kind of contribution
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get contributionKindCorrection;

  /// Kind of contribution
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get contributionKindRecording;

  /// Kind of contribution
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get contributionKindSync;

  /// Message when a contribution was approved
  ///
  /// In en, this message translates to:
  /// **'“{title}” was approved.'**
  String contributionApprovedMessage(String title);

  /// Message when a moderator sent a contribution back
  ///
  /// In en, this message translates to:
  /// **'“{title}” needs changes.'**
  String contributionNeedsChangesMessage(String title);

  /// Message when a contribution was rejected
  ///
  /// In en, this message translates to:
  /// **'“{title}” was rejected.'**
  String contributionRejectedMessage(String title);

  /// Snack bar action opening My contributions
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get actionView;

  /// Profile stat: new songs sent
  ///
  /// In en, this message translates to:
  /// **'Lyrics added'**
  String get profileStatLyrics;

  /// Profile stat: contributions sent with timings
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get profileStatSynced;

  /// Profile stat: contributions approved
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get profileStatApproved;

  /// S23m's title, and its link on S05 and Profile for moderators
  ///
  /// In en, this message translates to:
  /// **'Review queue'**
  String get reviewQueueTitle;

  /// S23m: how many contributions wait
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to review} =1{1 to review} other{{count} to review}}'**
  String reviewQueueCount(int count);

  /// S23m filter: every kind
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get reviewQueueAll;

  /// S23m: empty queue
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting for review.'**
  String get reviewQueueEmpty;

  /// S23m: the fetch failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the queue. Check your connection.'**
  String get reviewQueueOffline;

  /// S23m card: who sent it and when
  ///
  /// In en, this message translates to:
  /// **'{name} · {date}'**
  String reviewQueueBy(String name, String date);

  /// S23m card: the contributor resent it
  ///
  /// In en, this message translates to:
  /// **'Sent again after changes'**
  String get reviewQueueResent;

  /// S23m item: the comment from the last review
  ///
  /// In en, this message translates to:
  /// **'Last comment: {note}'**
  String reviewItemPreviousNote(String note);

  /// S23m item: a correction based on an older catalog version
  ///
  /// In en, this message translates to:
  /// **'Based on an older version of this song. Check the changes still fit.'**
  String get reviewItemOlderVersion;

  /// S23m item: the recording is a YouTube video
  ///
  /// In en, this message translates to:
  /// **'YouTube video'**
  String get reviewItemYoutube;

  /// S23m item: opens the video
  ///
  /// In en, this message translates to:
  /// **'Open in YouTube'**
  String get reviewItemOpenYoutube;

  /// S23m item: lights up the lines as timed, without sound
  ///
  /// In en, this message translates to:
  /// **'Preview timing'**
  String get reviewItemPreview;

  /// S23m item: stops the timing preview
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get reviewItemStop;

  /// S23m item: things to check before deciding
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get reviewItemChecklist;

  /// S23m checklist item
  ///
  /// In en, this message translates to:
  /// **'The lyrics are complete and spelled right'**
  String get reviewCheckLyrics;

  /// S23m checklist item
  ///
  /// In en, this message translates to:
  /// **'The title and artist are right'**
  String get reviewCheckDetails;

  /// S23m checklist item
  ///
  /// In en, this message translates to:
  /// **'No ads, links or personal details'**
  String get reviewCheckContent;

  /// S23m checklist item
  ///
  /// In en, this message translates to:
  /// **'The recording is this song'**
  String get reviewCheckRecording;

  /// S23m checklist item
  ///
  /// In en, this message translates to:
  /// **'Lines light up as they\'re sung'**
  String get reviewCheckTiming;

  /// S23m item action
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get reviewApprove;

  /// S23m item action
  ///
  /// In en, this message translates to:
  /// **'Request changes'**
  String get reviewRequestChanges;

  /// S23m item action
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reviewReject;

  /// S23m note dialog title for Request changes
  ///
  /// In en, this message translates to:
  /// **'What needs changing?'**
  String get reviewNoteChangesTitle;

  /// S23m note dialog title for Reject
  ///
  /// In en, this message translates to:
  /// **'Why reject it?'**
  String get reviewNoteRejectTitle;

  /// S23m note dialog hint
  ///
  /// In en, this message translates to:
  /// **'The contributor sees this.'**
  String get reviewNoteHint;

  /// S23m note dialog: sends the decision
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get reviewSend;

  /// S23m: after approving
  ///
  /// In en, this message translates to:
  /// **'Approved.'**
  String get reviewApproved;

  /// S23m: after requesting changes
  ///
  /// In en, this message translates to:
  /// **'Sent back for changes.'**
  String get reviewChangesRequested;

  /// S23m: another moderator decided first
  ///
  /// In en, this message translates to:
  /// **'Someone else already reviewed this.'**
  String get reviewAlreadyReviewed;

  /// S23m: the decision couldn't be sent
  ///
  /// In en, this message translates to:
  /// **'No connection. Nothing was sent.'**
  String get reviewOffline;

  /// S23m: the server refused or failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the review. Try again.'**
  String get reviewFailed;

  /// S09's title, and the action opening it
  ///
  /// In en, this message translates to:
  /// **'Edit song info'**
  String get songInfoTitle;

  /// S09 field
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get songInfoFieldTitle;

  /// S09 field
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get songInfoFieldArtist;

  /// S09 field
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get songInfoFieldAlbum;

  /// S09 field
  ///
  /// In en, this message translates to:
  /// **'Track number'**
  String get songInfoFieldTrackNumber;

  /// S09: the title is empty
  ///
  /// In en, this message translates to:
  /// **'A song needs a title.'**
  String get songInfoTitleRequired;

  /// S09: picks a photo as the cover
  ///
  /// In en, this message translates to:
  /// **'Choose cover'**
  String get songInfoChooseCover;

  /// S09: goes back to the file's own art
  ///
  /// In en, this message translates to:
  /// **'Remove cover'**
  String get songInfoRemoveCover;

  /// S09: forgets every edit and the picked cover
  ///
  /// In en, this message translates to:
  /// **'Reset to file\'s info'**
  String get songInfoReset;

  /// S09: explains that tags aren't written
  ///
  /// In en, this message translates to:
  /// **'Save keeps these changes in Zema only. To change the file too, use Save to the music file below.'**
  String get songInfoNote;

  /// S09: after saving
  ///
  /// In en, this message translates to:
  /// **'Song info saved.'**
  String get songInfoSaved;

  /// S09: after Reset
  ///
  /// In en, this message translates to:
  /// **'Back to the file\'s info.'**
  String get songInfoResetDone;

  /// S22: saves the lyrics on this phone only, without an account
  ///
  /// In en, this message translates to:
  /// **'Save on this phone'**
  String get contributeSaveLocal;

  /// Snack bar after saving lyrics on this phone
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. The lyrics show when you play this song, and only you see them.'**
  String get contributeSavedLocal;

  /// S22: shown to a guest above the lyrics
  ///
  /// In en, this message translates to:
  /// **'You can save these lyrics on this phone without an account. To share them with everyone, sign in and send them for review.'**
  String get contributeReviewGuest;

  /// C09 reason when a guest sends a draft for review
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google to send these lyrics for review. A moderator checks them before everyone can see them. Your draft is kept.'**
  String get contributeSendSignInReason;

  /// S05: a draft whose lyrics are saved on this phone
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone · {time}'**
  String contributeDraftSavedLocal(String time);

  /// Lyrics options: opens the draft of lyrics saved on this phone
  ///
  /// In en, this message translates to:
  /// **'Edit or send these lyrics'**
  String get lyricsEditLocal;

  /// Above lyrics without timings
  ///
  /// In en, this message translates to:
  /// **'Not synced'**
  String get lyricsNotSynced;

  /// Shows only the lyrics, filling the screen
  ///
  /// In en, this message translates to:
  /// **'Full screen lyrics'**
  String get lyricsFullScreen;

  /// Leaves full-screen lyrics
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get lyricsExitFullScreen;

  /// Home: opens Listen, which identifies the song playing nearby
  ///
  /// In en, this message translates to:
  /// **'Identify a song'**
  String get listenTooltip;

  /// Listen screen title
  ///
  /// In en, this message translates to:
  /// **'Identify a song'**
  String get listenTitle;

  /// Listen button, for screen readers
  ///
  /// In en, this message translates to:
  /// **'Start listening'**
  String get listenStart;

  /// Listen button while listening, for screen readers
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get listenStop;

  /// Listen, before listening
  ///
  /// In en, this message translates to:
  /// **'What\'s playing?'**
  String get listenIdleTitle;

  /// Listen, before listening
  ///
  /// In en, this message translates to:
  /// **'Tap the button. Zema listens for a few seconds and finds the song among the ones on this phone.'**
  String get listenIdleMessage;

  /// Listen, while the microphone is on
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get listenListening;

  /// Listen found nothing
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t identify this song'**
  String get listenNotFoundTitle;

  /// Listen found nothing
  ///
  /// In en, this message translates to:
  /// **'Move closer to the sound or try where it\'s quieter. Only songs on this phone can be found for now.'**
  String get listenNotFoundMessage;

  /// Listen without the microphone permission
  ///
  /// In en, this message translates to:
  /// **'Zema can\'t use the microphone'**
  String get listenDeniedTitle;

  /// Listen without the microphone permission
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone in the system settings to identify songs.'**
  String get listenDeniedMessage;

  /// Opens the app's system settings
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get listenOpenSettings;

  /// Listen before any song has been prepared
  ///
  /// In en, this message translates to:
  /// **'Getting your songs ready'**
  String get listenNothingTitle;

  /// Listen before any song has been prepared
  ///
  /// In en, this message translates to:
  /// **'Zema is preparing the songs on this phone so it can recognise them. Try again in a moment.'**
  String get listenNothingMessage;

  /// Plays the identified song on this phone from the moment it was heard
  ///
  /// In en, this message translates to:
  /// **'Play from here'**
  String get listenPlayFromHere;

  /// Listen: how many library songs have been prepared
  ///
  /// In en, this message translates to:
  /// **'{ready} of {total} songs ready to identify'**
  String listenLibraryReady(int ready, int total);

  /// Listen: songs prepared so far and about how many minutes the rest will take
  ///
  /// In en, this message translates to:
  /// **'{ready} of {total} songs ready · about {minutes, plural, =1{1 min} other{{minutes} min}} left'**
  String listenLibraryReadyLeft(int ready, int total, int minutes);

  /// Listen: hint after a few seconds
  ///
  /// In en, this message translates to:
  /// **'Hold your phone near the sound'**
  String get listenHintCloser;

  /// Listen: hint near the end of listening
  ///
  /// In en, this message translates to:
  /// **'Almost there…'**
  String get listenHintAlmost;

  /// Listen: starts listening again after a result
  ///
  /// In en, this message translates to:
  /// **'Listen again'**
  String get listenAgain;

  /// Listen: privacy line at the bottom
  ///
  /// In en, this message translates to:
  /// **'Nothing is recorded or sent'**
  String get listenPrivacy;

  /// Listen: where the identified song is now, ticking, e.g. 1:47
  ///
  /// In en, this message translates to:
  /// **'Now at {position}'**
  String listenNowAt(String position);

  /// Listen: all library songs are prepared
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song ready to identify} other{{count} songs ready to identify}}'**
  String listenLibraryAllReady(int count);

  /// Listen details sheet title
  ///
  /// In en, this message translates to:
  /// **'Getting songs ready'**
  String get listenDetailsTitle;

  /// Listen details: what preparing means
  ///
  /// In en, this message translates to:
  /// **'Zema reads each song once to learn how it sounds. You can leave this page; it keeps going while Zema is open.'**
  String get listenDetailsMessage;

  /// Listen details: how many songs are prepared
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get listenDetailsReady;

  /// Listen details: average time to decode one song
  ///
  /// In en, this message translates to:
  /// **'Reading each song'**
  String get listenDetailsReading;

  /// Listen details: average time to fingerprint one song
  ///
  /// In en, this message translates to:
  /// **'Learning each song'**
  String get listenDetailsFingerprinting;

  /// Listen details: songs prepared in parallel
  ///
  /// In en, this message translates to:
  /// **'Songs at a time'**
  String get listenDetailsAtOnce;

  /// Listen details: the phone's CPU cores
  ///
  /// In en, this message translates to:
  /// **'Processor cores'**
  String get listenDetailsCores;

  /// Listen details: whether battery saver is on
  ///
  /// In en, this message translates to:
  /// **'Battery saver'**
  String get listenDetailsBatterySaver;

  /// Listen details: a setting is on
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get listenDetailsOn;

  /// Listen details: a setting is off
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get listenDetailsOff;

  /// Listen details: the phone's audio decoder name
  ///
  /// In en, this message translates to:
  /// **'Decoder'**
  String get listenDetailsDecoder;

  /// Listen details: tip when battery saver is on
  ///
  /// In en, this message translates to:
  /// **'Battery saver slows this down. Charging the phone or turning battery saver off makes it faster.'**
  String get listenDetailsBatterySaverTip;

  /// Listen details: a time in seconds, e.g. 9.2 s
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String listenDetailsSeconds(String seconds);

  /// Listen details: songs prepared out of all, e.g. 12 of 95
  ///
  /// In en, this message translates to:
  /// **'{ready} of {total}'**
  String listenDetailsReadyCount(int ready, int total);

  /// Listen: loading the song index before the microphone starts
  ///
  /// In en, this message translates to:
  /// **'Getting ready…'**
  String get listenLoading;

  /// Listen details: how many songs could not be read
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read'**
  String get listenDetailsUnreadable;

  /// Listen: the microphone or the search failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t listen'**
  String get listenFailedTitle;

  /// Listen: the microphone or the search failed
  ///
  /// In en, this message translates to:
  /// **'Another app may be using the microphone. Try again in a moment.'**
  String get listenFailedMessage;

  /// Listen: button on a match that shows the song's lyrics following the music
  ///
  /// In en, this message translates to:
  /// **'Show lyrics'**
  String get listenShowLyrics;

  /// Lyrics from a match: listens again to correct the place in the song
  ///
  /// In en, this message translates to:
  /// **'Re-sync'**
  String get listenResync;

  /// Lyrics from a match: re-sync found nothing
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t hear the song. The lyrics keep their place.'**
  String get listenResyncFailed;

  /// Listen screen: starts identifying each song as it plays, in bursts (intent 010 FR-1)
  ///
  /// In en, this message translates to:
  /// **'Keep listening'**
  String get keepListening;

  /// Keep listening sheet: what it does, on Android
  ///
  /// In en, this message translates to:
  /// **'Zema listens every few seconds and follows each song as it plays, even with the screen off. It stops by itself.'**
  String get keepListeningAbout;

  /// Keep listening sheet: what it does, on iPhone
  ///
  /// In en, this message translates to:
  /// **'Zema listens every few seconds and follows each song as it plays, while Zema stays open. It stops by itself.'**
  String get keepListeningAboutOpen;

  /// Keep listening sheet: a length to listen for
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute} other{{minutes} minutes}}'**
  String keepListeningMinutes(int minutes);

  /// Keep listening sheet: a length to listen for
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{1 hour} other{{hours} hours}}'**
  String keepListeningHours(int hours);

  /// Keep listening notification: when it stops by itself
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String keepListeningUntil(String time);

  /// Listen and lyrics screens while Keep listening is on
  ///
  /// In en, this message translates to:
  /// **'Keep listening until {time}'**
  String keepListeningOn(String time);

  /// Stops Keep listening
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get keepListeningStop;

  /// Keep listening notification before a song is found
  ///
  /// In en, this message translates to:
  /// **'Listening for songs'**
  String get keepListeningWaiting;

  /// Why Keep listening ended
  ///
  /// In en, this message translates to:
  /// **'Keep listening ended: the time was up'**
  String get keepListeningTimeUp;

  /// Why Keep listening ended
  ///
  /// In en, this message translates to:
  /// **'Keep listening stopped: the microphone stopped working, maybe for a call or another app'**
  String get keepListeningMicrophone;

  /// Listen: the match is sure of the song but not of the place in it
  ///
  /// In en, this message translates to:
  /// **'This part repeats in the song, so the place may be off. Re-sync to check.'**
  String get listenUnsure;

  /// Lyrics from a match: the matched song is over
  ///
  /// In en, this message translates to:
  /// **'The song has ended'**
  String get listenSongEnded;

  /// Now Playing with no song loaded
  ///
  /// In en, this message translates to:
  /// **'Nothing is playing'**
  String get playerNothingTitle;

  /// Now Playing with no song loaded; the button below opens Listen
  ///
  /// In en, this message translates to:
  /// **'Play a song from your library, or let Zema listen to find the song playing around you.'**
  String get playerNothingMessage;

  /// Songs identified by Listen; title and the Listen screen's button tooltip
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get listenHistoryTitle;

  /// History with nothing in it
  ///
  /// In en, this message translates to:
  /// **'No songs yet'**
  String get listenHistoryEmptyTitle;

  /// History with nothing in it
  ///
  /// In en, this message translates to:
  /// **'Songs Listen identifies show here. They stay on this phone.'**
  String get listenHistoryEmptyMessage;

  /// History: removes every entry
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get listenHistoryClear;

  /// Confirmation before clearing History
  ///
  /// In en, this message translates to:
  /// **'Clear History?'**
  String get listenHistoryClearTitle;

  /// Confirmation before clearing History
  ///
  /// In en, this message translates to:
  /// **'Every song is removed from History. The songs stay in your library.'**
  String get listenHistoryClearMessage;

  /// History: removes one entry
  ///
  /// In en, this message translates to:
  /// **'Remove from History'**
  String get listenHistoryRemove;

  /// When a song was identified, e.g. 'Nov 12, 2026, 2:15 PM'
  ///
  /// In en, this message translates to:
  /// **'{date}, {time}'**
  String listenHistoryAt(String date, String time);

  /// Listen over the lock screen: opens the song in the full app (asks to unlock)
  ///
  /// In en, this message translates to:
  /// **'Open in Zema'**
  String get listenOpenInApp;

  /// Listen found nothing: starts writing the song's lyrics (a contribution draft)
  ///
  /// In en, this message translates to:
  /// **'Add this song'**
  String get listenAddThisSong;

  /// Button on the Now detected card and the detected lyrics screen: choose the right song when Zema matched the video or song to the wrong one
  ///
  /// In en, this message translates to:
  /// **'Wrong song?'**
  String get detectedWrongSong;

  /// Title of the sheet for choosing the song playing in another app (YouTube, Telegram), opened from the floating lyrics' Choose another
  ///
  /// In en, this message translates to:
  /// **'Which song is playing?'**
  String get detectedChooseTitle;

  /// Settings section heading for detecting songs playing in other apps
  ///
  /// In en, this message translates to:
  /// **'Other apps'**
  String get settingsSectionOtherApps;

  /// Settings row and screen title for detecting songs in YouTube or Telegram and floating their lyrics
  ///
  /// In en, this message translates to:
  /// **'Detection & floating lyrics'**
  String get detectionSettingsTitle;

  /// Heading of the permissions the detection screen needs
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get detectionSectionPermissions;

  /// Permission row; lets Zema see what YouTube or Telegram is playing
  ///
  /// In en, this message translates to:
  /// **'Notification access'**
  String get detectionPermissionNotifications;

  /// Permission row; lets Zema float lyrics over other apps
  ///
  /// In en, this message translates to:
  /// **'Display over other apps'**
  String get detectionPermissionOverlay;

  /// Permission row; lets Zema identify a song by listening
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get detectionPermissionMicrophone;

  /// Status of a permission that is granted
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get detectionPermissionAllowed;

  /// Button that opens the system screen to grant a missing permission
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get detectionPermissionFix;

  /// Heading of the detection switches
  ///
  /// In en, this message translates to:
  /// **'Detection'**
  String get detectionSectionDetection;

  /// Main switch for detecting songs playing in other apps
  ///
  /// In en, this message translates to:
  /// **'Detect songs in other apps'**
  String get detectionEnabled;

  /// Row choosing how floating lyrics first appear
  ///
  /// In en, this message translates to:
  /// **'Show lyrics as'**
  String get detectionShowAs;

  /// Floating lyrics start as a bubble, tapped to open
  ///
  /// In en, this message translates to:
  /// **'A small bubble'**
  String get detectionShowBubble;

  /// Floating lyrics start as the bar with the current line
  ///
  /// In en, this message translates to:
  /// **'The lyrics bar'**
  String get detectionShowBar;

  /// Heading of the floating lyrics' text size, with a preview
  ///
  /// In en, this message translates to:
  /// **'Floating lyrics'**
  String get detectionSectionAppearance;

  /// Heading of the matching options
  ///
  /// In en, this message translates to:
  /// **'Matching'**
  String get detectionSectionMatching;

  /// Row that forgets the songs chosen for videos
  ///
  /// In en, this message translates to:
  /// **'Clear remembered matches'**
  String get detectionClearMatches;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Clear remembered matches?'**
  String get detectionClearMatchesTitle;

  /// Dialog message
  ///
  /// In en, this message translates to:
  /// **'Your answers and timing changes for videos are forgotten, so Zema may ask again.'**
  String get detectionClearMatchesMessage;

  /// Heading of the identify-by-listening options
  ///
  /// In en, this message translates to:
  /// **'Identification'**
  String get detectionSectionIdentification;

  /// Row that removes songs identified by listening from the history
  ///
  /// In en, this message translates to:
  /// **'Clear Listen history'**
  String get detectionClearListenHistory;

  /// Dialog title
  ///
  /// In en, this message translates to:
  /// **'Clear Listen history?'**
  String get detectionClearListenHistoryTitle;

  /// Dialog message
  ///
  /// In en, this message translates to:
  /// **'Songs you identified by listening are removed from the history.'**
  String get detectionClearListenHistoryMessage;

  /// Confirm button of a clear dialog
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get detectionClear;

  /// Privacy note at the bottom of the detection settings
  ///
  /// In en, this message translates to:
  /// **'Zema reads only the title and position of what plays in these apps. When identifying by sound, only fingerprints leave your phone, never the recording.'**
  String get detectionPrivacy;

  /// Label above the choice of backgrounds of the floating lyrics.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get detectionBackground;

  /// Screen reader name of one background color of the floating lyrics.
  ///
  /// In en, this message translates to:
  /// **'Background {number}'**
  String detectionBackgroundNumber(int number);

  /// Settings row: how the expanded floating lyrics show.
  ///
  /// In en, this message translates to:
  /// **'Expanded lyrics'**
  String get detectionView;

  /// Expanded floating lyrics show only the current line, large.
  ///
  /// In en, this message translates to:
  /// **'One big line'**
  String get detectionViewFocus;

  /// Expanded floating lyrics show the whole song.
  ///
  /// In en, this message translates to:
  /// **'All lines'**
  String get detectionViewList;

  /// Sample current line in the floating lyrics preview
  ///
  /// In en, this message translates to:
  /// **'The line being sung'**
  String get detectionPreviewLine;

  /// Sample next line in the floating lyrics preview
  ///
  /// In en, this message translates to:
  /// **'The next line'**
  String get detectionPreviewNext;

  /// First onboarding page title
  ///
  /// In en, this message translates to:
  /// **'Welcome to Zema'**
  String get onboardingWelcomeTitle;

  /// First onboarding page message, above the language list
  ///
  /// In en, this message translates to:
  /// **'Mezmur and the music on your phone, with lyrics. Choose your language.'**
  String get onboardingWelcomeMessage;

  /// Second onboarding page title
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get onboardingHowTitle;

  /// Second onboarding page message, above three steps
  ///
  /// In en, this message translates to:
  /// **'Three things Zema does for you.'**
  String get onboardingHowMessage;

  /// Onboarding step
  ///
  /// In en, this message translates to:
  /// **'Play the songs on your phone'**
  String get onboardingStepPlay;

  /// Onboarding step
  ///
  /// In en, this message translates to:
  /// **'Follow the lyrics as they\'re sung'**
  String get onboardingStepLyrics;

  /// Onboarding step, Android
  ///
  /// In en, this message translates to:
  /// **'Playing a mezmur on YouTube or Telegram? Zema floats its lyrics on top'**
  String get onboardingStepOtherApps;

  /// Onboarding step, iOS
  ///
  /// In en, this message translates to:
  /// **'Hear a song nearby? Tap Listen to find it'**
  String get onboardingStepListen;

  /// Third onboarding page title
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get onboardingPermissionsTitle;

  /// Third onboarding page message, above the permission rows
  ///
  /// In en, this message translates to:
  /// **'Each one turns on part of Zema. You can change them later in Settings.'**
  String get onboardingPermissionsMessage;

  /// Permission row; lets Zema list and play the audio files on the phone
  ///
  /// In en, this message translates to:
  /// **'Music files'**
  String get onboardingPermissionMusic;

  /// Privacy note under the onboarding permission rows
  ///
  /// In en, this message translates to:
  /// **'Zema reads your audio files only to play them. When you identify a song by sound, only its fingerprint leaves your phone.'**
  String get onboardingPrivacy;

  /// Onboarding button to the next page
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// Onboarding button that ends onboarding
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// Last onboarding page's main button
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// Last onboarding page's button to go on without allowing everything
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboardingSkipForNow;

  /// Floating lyrics wait until Show floating lyrics is tapped on Home
  ///
  /// In en, this message translates to:
  /// **'Only when I tap'**
  String get detectionShowOnTap;

  /// Home section heading above the song playing in another app
  ///
  /// In en, this message translates to:
  /// **'Now detected'**
  String get homeNowDetected;

  /// Button on the Now detected card that floats the lyrics over the other app
  ///
  /// In en, this message translates to:
  /// **'Show floating lyrics'**
  String get homeShowFloating;

  /// Button on the Now detected card that opens lyrics following the other app
  ///
  /// In en, this message translates to:
  /// **'Open lyrics'**
  String get homeOpenLyrics;

  /// The Now detected card asks if the best match is the song playing
  ///
  /// In en, this message translates to:
  /// **'Is this {title}?'**
  String homeDetectedAsk(String title);

  /// Confirms the song on the Now detected card
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get homeDetectedYes;

  /// Opens the song picker from the Now detected card
  ///
  /// In en, this message translates to:
  /// **'Choose another'**
  String get homeDetectedChoose;

  /// Under the title of lyrics that follow another app
  ///
  /// In en, this message translates to:
  /// **'Following {app}'**
  String detectedLyricsFrom(String app);

  /// Shown on the lyrics when the other app no longer plays the song
  ///
  /// In en, this message translates to:
  /// **'{app} stopped playing'**
  String detectedLyricsStopped(String app);

  /// Permission row: Android battery optimization turned off for Zema
  ///
  /// In en, this message translates to:
  /// **'Run in the background'**
  String get detectionPermissionBattery;

  /// Settings group about phone battery savers
  ///
  /// In en, this message translates to:
  /// **'Keep detection running'**
  String get detectionSectionBackground;

  /// Row that opens the steps for this phone's battery saver
  ///
  /// In en, this message translates to:
  /// **'Battery saver steps'**
  String get detectionBatterySteps;

  /// Title of the battery saver steps sheet
  ///
  /// In en, this message translates to:
  /// **'Keep Zema running'**
  String get detectionBatteryTitle;

  /// Before the phone-specific battery steps
  ///
  /// In en, this message translates to:
  /// **'Some phones stop apps in the background to save battery, and then Zema misses songs in other apps. On your phone:'**
  String get detectionBatteryIntro;

  /// Opens the phone's battery or autostart settings
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get detectionBatteryOpen;

  /// Battery steps for Xiaomi, Redmi and POCO phones
  ///
  /// In en, this message translates to:
  /// **'Turn on Autostart for Zema, then in Battery saver choose No restrictions.'**
  String get detectionBatteryXiaomi;

  /// Battery steps for Samsung phones
  ///
  /// In en, this message translates to:
  /// **'In Battery, open Background usage limits and add Zema to Never sleeping apps.'**
  String get detectionBatterySamsung;

  /// Battery steps for Huawei and Honor phones
  ///
  /// In en, this message translates to:
  /// **'In App launch, turn off Manage automatically for Zema and allow all three options.'**
  String get detectionBatteryHuawei;

  /// Battery steps for Oppo and Realme phones
  ///
  /// In en, this message translates to:
  /// **'Allow Zema to auto-launch, and in Battery allow background activity.'**
  String get detectionBatteryOppo;

  /// Battery steps for Vivo phones
  ///
  /// In en, this message translates to:
  /// **'Turn on Autostart for Zema and allow high background power use.'**
  String get detectionBatteryVivo;

  /// Battery steps for OnePlus phones
  ///
  /// In en, this message translates to:
  /// **'Allow Zema to auto-launch, and in Battery optimization choose Don\'t optimize.'**
  String get detectionBatteryOneplus;

  /// Battery steps for Tecno, Infinix and itel phones
  ///
  /// In en, this message translates to:
  /// **'In Phone Master, turn on Auto-start for Zema, and lock Zema in the recent apps.'**
  String get detectionBatteryTranssion;

  /// Battery steps for other phones
  ///
  /// In en, this message translates to:
  /// **'Set Zema\'s battery use to Unrestricted, and allow it to start in the background.'**
  String get detectionBatteryOther;

  /// Listen heard a song it couldn't find on the phone, with no internet
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get listenSavedTitle;

  /// Under listenSavedTitle
  ///
  /// In en, this message translates to:
  /// **'Zema kept what it heard and will look it up when you\'re back online. The song will appear in History.'**
  String get listenSavedMessage;

  /// Asked once: share library fingerprints (intent 009 FR-2)
  ///
  /// In en, this message translates to:
  /// **'Help others identify songs?'**
  String get shareFingerprintsTitle;

  /// Body of shareFingerprintsTitle
  ///
  /// In en, this message translates to:
  /// **'Zema can send small fingerprints of the songs in your library to the catalog, so other people\'s copies of the same songs find their lyrics, even when they are badly named. Only fingerprints leave your phone, never the audio. You can change this in Settings.'**
  String get shareFingerprintsMessage;

  /// Accepts shareFingerprintsTitle
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareFingerprintsYes;

  /// Declines shareFingerprintsTitle
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get shareFingerprintsNo;

  /// S27s switch: send library fingerprints the catalog lacks
  ///
  /// In en, this message translates to:
  /// **'Share fingerprints of my songs'**
  String get detectionShareFingerprints;

  /// S23m: heading of library fingerprints waiting for a moderator
  ///
  /// In en, this message translates to:
  /// **'Fingerprints from libraries'**
  String get reviewQueueFingerprints;

  /// S23m: under a waiting fingerprint's song title
  ///
  /// In en, this message translates to:
  /// **'{phones, plural, =1{1 phone} other{{phones} phones}} · file {fileLength}, recording {recordingLength}'**
  String reviewFingerprintDetail(
    int phones,
    String fileLength,
    String recordingLength,
  );

  /// S23m tooltip: approve a library fingerprint
  ///
  /// In en, this message translates to:
  /// **'Publish fingerprint'**
  String get reviewFingerprintPublish;

  /// S23m tooltip: reject a library fingerprint
  ///
  /// In en, this message translates to:
  /// **'Drop fingerprint'**
  String get reviewFingerprintDrop;

  /// S23m: publishing or dropping a fingerprint failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save that. Check your connection and try again.'**
  String get reviewFingerprintFailed;

  /// S27s row: how much room the offline index may take (intent 009 FR-4)
  ///
  /// In en, this message translates to:
  /// **'Songs to identify offline'**
  String get detectionOfflineIndex;

  /// Note in the offline index picker
  ///
  /// In en, this message translates to:
  /// **'Fingerprints of catalog songs kept on this phone, so Listen finds them without the internet. Your library\'s songs come first, then the most identified. Updated on Wi-Fi.'**
  String get detectionOfflineIndexNote;

  /// Offline index budget: only songs linked to library files
  ///
  /// In en, this message translates to:
  /// **'My library\'s songs only'**
  String get detectionOfflineLibraryOnly;

  /// Offline index budget option
  ///
  /// In en, this message translates to:
  /// **'Up to {megabytes} MB'**
  String detectionOfflineMegabytes(int megabytes);

  /// Under detectionOfflineIndex: songs covered and their size, e.g. 1.2 MB
  ///
  /// In en, this message translates to:
  /// **'{songs, plural, =0{None yet} =1{1 song · {size}} other{{songs} songs · {size}}}'**
  String detectionOfflineCoverage(int songs, String size);

  /// The lyrics editor's empty text box: one box for the whole song.
  ///
  /// In en, this message translates to:
  /// **'Type or paste the lyrics here.\n\nLeave an empty line between verses.'**
  String get editorHint;

  /// The down-arrow button: gives the highlighted line the time now and moves on.
  ///
  /// In en, this message translates to:
  /// **'Sync this line'**
  String get editorSyncLine;

  /// The up-arrow button: takes the last line's time off.
  ///
  /// In en, this message translates to:
  /// **'Back one line'**
  String get editorSyncBack;

  /// No description provided for @editorSyncStart.
  ///
  /// In en, this message translates to:
  /// **'Play the song and tap the down arrow when each line starts.'**
  String get editorSyncStart;

  /// No description provided for @editorSyncDone.
  ///
  /// In en, this message translates to:
  /// **'Every line is synced. Use − and + to move a line, or tap its time to play from there.'**
  String get editorSyncDone;

  /// No description provided for @editorPlayLine.
  ///
  /// In en, this message translates to:
  /// **'Play from this line'**
  String get editorPlayLine;

  /// Now Playing's card over lyrics that aren't synced yet.
  ///
  /// In en, this message translates to:
  /// **'Sync these lyrics to enjoy them in time with the music.'**
  String get playerSyncInvite;

  /// No description provided for @playerSyncAction.
  ///
  /// In en, this message translates to:
  /// **'Sync lyrics'**
  String get playerSyncAction;

  /// Asked when leaving the lyrics editor after changes: the work is kept unless the draft is deleted.
  ///
  /// In en, this message translates to:
  /// **'Your work is saved on this phone. Pick up where you left off any time.'**
  String get editorSavedDraft;

  /// No description provided for @draftResumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue your draft?'**
  String get draftResumeTitle;

  /// No description provided for @draftResumeBody.
  ///
  /// In en, this message translates to:
  /// **'You already started on this song. Continue where you left off, or start over and delete that draft.'**
  String get draftResumeBody;

  /// No description provided for @draftResumeContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get draftResumeContinue;

  /// No description provided for @draftResumeStartOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get draftResumeStartOver;

  /// No description provided for @editorLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep this draft?'**
  String get editorLeaveTitle;

  /// No description provided for @editorLeaveKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep draft'**
  String get editorLeaveKeep;

  /// Song's kind, in the contribute Info tab
  ///
  /// In en, this message translates to:
  /// **'Genre (optional)'**
  String get contributeFieldGenre;

  /// Year the song came out, in the contribute Info tab
  ///
  /// In en, this message translates to:
  /// **'Year (optional)'**
  String get contributeFieldYear;

  /// The year typed isn't a four-digit year
  ///
  /// In en, this message translates to:
  /// **'Enter a year like 2004.'**
  String get contributeYearInvalid;

  /// Heading of the section that writes details into the song's file
  ///
  /// In en, this message translates to:
  /// **'Music file'**
  String get fileTagsTitle;

  /// Explains saving details into the music file
  ///
  /// In en, this message translates to:
  /// **'Optional: also write these details into the song\'s file on this phone, so other music apps show them too. Android asks you first.'**
  String get fileTagsNote;

  /// Music file field
  ///
  /// In en, this message translates to:
  /// **'Album artist'**
  String get fileTagsAlbumArtist;

  /// Music file field
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get fileTagsYear;

  /// Music file field
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get fileTagsGenre;

  /// Music file field: track number
  ///
  /// In en, this message translates to:
  /// **'Track #'**
  String get fileTagsTrack;

  /// Music file field: disc number
  ///
  /// In en, this message translates to:
  /// **'Disc #'**
  String get fileTagsDisc;

  /// Button: write the details into the song's file
  ///
  /// In en, this message translates to:
  /// **'Save to the music file'**
  String get fileTagsSave;

  /// The details were written into the file
  ///
  /// In en, this message translates to:
  /// **'Saved to the music file.'**
  String get fileTagsSaved;

  /// The user didn't allow changing the file
  ///
  /// In en, this message translates to:
  /// **'The music file wasn\'t changed.'**
  String get fileTagsDenied;

  /// Writing the details into the file failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change this music file.'**
  String get fileTagsFailed;

  /// Heading of the background choices in the player's song menu.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get playerMenuBackground;

  /// Heading of the other actions in the player's song menu.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get playerMenuMore;

  /// Background choice: the song's blurred cover.
  ///
  /// In en, this message translates to:
  /// **'Song cover'**
  String get playerBackgroundCover;

  /// Background choice: one of the gradients, by number.
  ///
  /// In en, this message translates to:
  /// **'Colour {number}'**
  String playerBackgroundColor(int number);

  /// Status of the user's own lyrics or sync that are only a draft on this phone
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get lyricsNotSent;

  /// Player button and menu item: opens the draft so the user can send it for review
  ///
  /// In en, this message translates to:
  /// **'Send lyrics'**
  String get lyricsSendAction;

  /// Contribution kind: lyrics in another language
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get contributionKindTranslation;

  /// Action: start translating the song's lyrics
  ///
  /// In en, this message translates to:
  /// **'Translate lyrics'**
  String get lyricsTranslate;

  /// Lyrics options: which language each line's translation shows in
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get lyricsTranslation;

  /// Lyrics options: no translation shown
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get lyricsTranslationOff;

  /// Title of the language picker for translations
  ///
  /// In en, this message translates to:
  /// **'Translate into'**
  String get translateLanguageTitle;

  /// Hint of the language search box
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get translateLanguageSearch;

  /// Language search found nothing
  ///
  /// In en, this message translates to:
  /// **'No language matches'**
  String get translateLanguageNoMatch;

  /// Language picker heading: the app's four languages
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get translateLanguageSuggested;

  /// Language picker heading: every language
  ///
  /// In en, this message translates to:
  /// **'All languages'**
  String get translateLanguageAll;

  /// Hint of the box under each line in the Translate editor
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translateLineHint;

  /// Send pressed with no line translated
  ///
  /// In en, this message translates to:
  /// **'Translate at least one line first'**
  String get translateNothingYet;

  /// Review screen: the language a translation is in
  ///
  /// In en, this message translates to:
  /// **'Into {language}'**
  String reviewTranslationInto(String language);

  /// Moderator checklist item for a translation
  ///
  /// In en, this message translates to:
  /// **'The translation means what each line says'**
  String get reviewCheckTranslation;

  /// Translate page: how far the translation is
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} lines translated'**
  String translateProgress(int done, int total);

  /// Translate page: label above the chosen language
  ///
  /// In en, this message translates to:
  /// **'Translate into'**
  String get translateInto;

  /// Translation choice: the song has none
  ///
  /// In en, this message translates to:
  /// **'This song has no translations yet.'**
  String get lyricsTranslationNoneYet;

  /// Translation choice: start a translation of this song
  ///
  /// In en, this message translates to:
  /// **'Translate into another language'**
  String get lyricsTranslateAnother;

  /// Language picker heading: languages already started in the draft
  ///
  /// In en, this message translates to:
  /// **'In this draft'**
  String get translateLanguageStarted;

  /// Dialog: choose which languages of a draft to send
  ///
  /// In en, this message translates to:
  /// **'Send which translations?'**
  String get translateSendTitle;

  /// Dialog body: each language is a separate review
  ///
  /// In en, this message translates to:
  /// **'Each language is reviewed on its own.'**
  String get translateSendBody;

  /// Song menu and selection bar: delete the music file from the phone.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get songDelete;

  /// Title of the dialog confirming a song file deletion.
  ///
  /// In en, this message translates to:
  /// **'Delete from your phone?'**
  String get songDeleteTitle;

  /// Body of the delete dialog for one song.
  ///
  /// In en, this message translates to:
  /// **'“{title}” will be deleted from this phone. This can\'t be undone.'**
  String songDeleteMessage(String title);

  /// Body of the delete dialog for several selected songs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 song} other{{count} songs}} will be deleted from this phone. This can\'t be undone.'**
  String songDeleteManyMessage(int count);

  /// Shown when deleting a music file failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the file.'**
  String get songDeleteFailed;

  /// Library tab listing music genres.
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get libraryTabGenres;

  /// Name shown for songs with no genre tag.
  ///
  /// In en, this message translates to:
  /// **'Unknown genre'**
  String get unknownGenre;

  /// Count above the Genres list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 genre} other{{count} genres}}'**
  String genreCount(int count);

  /// Genres tab when no song has a genre.
  ///
  /// In en, this message translates to:
  /// **'No genres yet'**
  String get genresEmptyTitle;

  /// Explains where genres come from.
  ///
  /// In en, this message translates to:
  /// **'Songs show here by the genre saved in their files.'**
  String get genresEmptyMessage;

  /// Genre page when the genre is gone from the library.
  ///
  /// In en, this message translates to:
  /// **'Genre not found'**
  String get genreGoneTitle;

  /// Body of the genre-gone state.
  ///
  /// In en, this message translates to:
  /// **'None of your songs has this genre any more.'**
  String get genreGoneMessage;

  /// Review step: a Trusted user's edit goes live at once
  ///
  /// In en, this message translates to:
  /// **'Goes live as soon as you send it.'**
  String get contributeSendLive;

  /// Review step: a New user's edit waits
  ///
  /// In en, this message translates to:
  /// **'Goes live in {days} days, unless someone finds a problem.'**
  String contributeSendWaiting(int days);

  /// Review step: the part is locked, a reviewer decides
  ///
  /// In en, this message translates to:
  /// **'This part is locked, so a reviewer checks your change first.'**
  String get contributeSendReviewer;

  /// S23 tab: contributions that went live and were taken back
  ///
  /// In en, this message translates to:
  /// **'Undone'**
  String get myContributionsUndone;

  /// S23 card: when a waiting contribution goes live
  ///
  /// In en, this message translates to:
  /// **'Goes live {date}'**
  String myContributionsGoesLive(String date);

  /// S23 card: why a reviewer decides
  ///
  /// In en, this message translates to:
  /// **'A reviewer checks it first: the song is locked.'**
  String get myContributionsReviewerLocked;

  /// S23 card: why a reviewer decides
  ///
  /// In en, this message translates to:
  /// **'A reviewer checks it first: the song changed after you started.'**
  String get myContributionsReviewerStale;

  /// S23 card: why a reviewer decides
  ///
  /// In en, this message translates to:
  /// **'A reviewer checks it first: the song may already be in Zema.'**
  String get myContributionsReviewerDuplicate;

  /// S23 card: why a reviewer decides
  ///
  /// In en, this message translates to:
  /// **'A reviewer checks it first: someone found a problem.'**
  String get myContributionsReviewerObjection;

  /// S23 card: take back your own live contribution
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get myContributionsUndo;

  /// S23: confirm undo
  ///
  /// In en, this message translates to:
  /// **'Undo this change?'**
  String get myContributionsUndoTitle;

  /// S23: what undo does
  ///
  /// In en, this message translates to:
  /// **'The song goes back to how it was before.'**
  String get myContributionsUndoBody;

  /// S23: undo was refused
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t undo: the song has changed since.'**
  String get myContributionsUndoFailed;

  /// Message when a reviewer took a live contribution back
  ///
  /// In en, this message translates to:
  /// **'“{title}” was undone.'**
  String contributionUndoneMessage(String title);

  /// Profile: level of a new contributor
  ///
  /// In en, this message translates to:
  /// **'New contributor'**
  String get profileLevelNew;

  /// Profile: level whose edits go live at once
  ///
  /// In en, this message translates to:
  /// **'Trusted contributor'**
  String get profileLevelTrusted;

  /// Profile: level
  ///
  /// In en, this message translates to:
  /// **'Reviewer'**
  String get profileLevelReviewer;

  /// Profile: level
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get profileLevelAdmin;

  /// Profile: the user's points
  ///
  /// In en, this message translates to:
  /// **'{count} points'**
  String profilePoints(int count);

  /// Profile: what a New user still needs
  ///
  /// In en, this message translates to:
  /// **'To become trusted, so your changes go live at once:'**
  String get profileToTrusted;

  /// Profile: points still needed
  ///
  /// In en, this message translates to:
  /// **'{count} more points'**
  String profileToTrustedPoints(int count);

  /// Profile: published contributions still needed
  ///
  /// In en, this message translates to:
  /// **'{count} more published contributions'**
  String profileToTrustedAccepted(int count);

  /// Profile: too many were rejected or undone
  ///
  /// In en, this message translates to:
  /// **'fewer rejected or undone contributions'**
  String get profileToTrustedUndone;

  /// Points screen title
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get pointsTitle;

  /// Points screen: none yet
  ///
  /// In en, this message translates to:
  /// **'No points yet. Points come when your contributions go live.'**
  String get pointsEmpty;

  /// Points: why
  ///
  /// In en, this message translates to:
  /// **'New lyrics'**
  String get pointsNewLyrics;

  /// Points: why
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get pointsSync;

  /// Points: why
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get pointsTranslation;

  /// Points: why
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get pointsCorrection;

  /// Points: why
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get pointsRecording;

  /// Points: why
  ///
  /// In en, this message translates to:
  /// **'Undone'**
  String get pointsUndone;

  /// Points: why
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get pointsRejected;

  /// Points: a listener's report on your work was confirmed
  ///
  /// In en, this message translates to:
  /// **'Confirmed report'**
  String get pointsReport;

  /// Contribute: songs to work on
  ///
  /// In en, this message translates to:
  /// **'Wanted'**
  String get wantedTitle;

  /// Contribute: what the wanted list is
  ///
  /// In en, this message translates to:
  /// **'Songs listeners need help with.'**
  String get wantedHint;

  /// Wanted: a song on the phone without lyrics
  ///
  /// In en, this message translates to:
  /// **'On your phone, no lyrics yet'**
  String get wantedNeedsLyrics;

  /// Wanted: no recording is synced
  ///
  /// In en, this message translates to:
  /// **'Needs a sync'**
  String get wantedSync;

  /// Wanted: lyrics changed, sync must be redone
  ///
  /// In en, this message translates to:
  /// **'Lyrics changed: needs a new sync'**
  String get wantedResync;

  /// Wanted: listeners reported a problem
  ///
  /// In en, this message translates to:
  /// **'Reported: needs a fix'**
  String get wantedReported;

  /// Wanted: no translation into the app's language
  ///
  /// In en, this message translates to:
  /// **'Needs a translation'**
  String get wantedTranslation;

  /// Report reason
  ///
  /// In en, this message translates to:
  /// **'Wrong translation'**
  String get reportReasonWrongTranslation;

  /// Others' contributions waiting to go live
  ///
  /// In en, this message translates to:
  /// **'Waiting to go live'**
  String get reviewWaitingTitle;

  /// Nothing waits to go live
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting.'**
  String get reviewWaitingEmpty;

  /// Stop a waiting contribution and send it to a reviewer
  ///
  /// In en, this message translates to:
  /// **'Object'**
  String get reviewObject;

  /// Objection: ask what is wrong
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong with it?'**
  String get reviewObjectTitle;

  /// Objection sent
  ///
  /// In en, this message translates to:
  /// **'Sent to a reviewer.'**
  String get reviewObjected;

  /// Lyrics credits: sheet title
  ///
  /// In en, this message translates to:
  /// **'Contributors'**
  String get creditsTitle;

  /// Lyrics credits: button tooltip
  ///
  /// In en, this message translates to:
  /// **'Who made these lyrics'**
  String get creditsTooltip;

  /// Lyrics credits: the lyrics are locked
  ///
  /// In en, this message translates to:
  /// **'Verified lyrics'**
  String get creditsVerified;

  /// Lyrics credits: what verified means
  ///
  /// In en, this message translates to:
  /// **'Finished and checked. Changes go to a reviewer first.'**
  String get creditsVerifiedNote;

  /// Lyrics credits: who wrote the lyrics down
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get creditsLyrics;

  /// Lyrics credits: who timed the lines
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get creditsSync;

  /// Lyrics credits: who translated, and into which language
  ///
  /// In en, this message translates to:
  /// **'Translation · {language}'**
  String creditsTranslation(String language);

  /// Shown under a chosen YouTube recording; the two links follow it.
  ///
  /// In en, this message translates to:
  /// **'Next, the video plays in YouTube\'s own player so you can time the lines. By using it you agree to YouTube\'s Terms of Service.'**
  String get contributeYoutubeSyncNote;

  /// Link to YouTube's Terms of Service.
  ///
  /// In en, this message translates to:
  /// **'YouTube Terms'**
  String get youtubeTerms;

  /// Link to Google's privacy policy.
  ///
  /// In en, this message translates to:
  /// **'Google Privacy Policy'**
  String get googlePrivacy;

  /// The YouTube player didn't load.
  ///
  /// In en, this message translates to:
  /// **'The video couldn\'t be loaded. Check your connection.'**
  String get contributeVideoOffline;

  /// YouTube has no such video.
  ///
  /// In en, this message translates to:
  /// **'YouTube can\'t find this video. It may be private or deleted.'**
  String get contributeVideoNotFound;

  /// The video's owner doesn't allow it outside YouTube.
  ///
  /// In en, this message translates to:
  /// **'This video\'s owner only lets it play in YouTube.'**
  String get contributeVideoNotEmbeddable;

  /// The YouTube player failed for another reason.
  ///
  /// In en, this message translates to:
  /// **'This video can\'t be played here.'**
  String get contributeVideoProblem;

  /// Button: time the lines while the YouTube app plays.
  ///
  /// In en, this message translates to:
  /// **'Use the YouTube app'**
  String get tapSyncUseApp;

  /// Explains timing lines over the YouTube app, before it starts.
  ///
  /// In en, this message translates to:
  /// **'The video opens in the YouTube app, with a small Zema window at the bottom. Press its button when each line starts. Zema reads only the video\'s title and position, on this phone. Come back to Zema when you finish.'**
  String get tapSyncMessage;

  /// Shown when a permission the timing window needs is missing.
  ///
  /// In en, this message translates to:
  /// **'This needs Notification access, to see where the video is, and Display over other apps, to show the window. Allow both, then try again.'**
  String get tapSyncNeedsAccess;

  /// Button that opens the YouTube app.
  ///
  /// In en, this message translates to:
  /// **'Open YouTube'**
  String get tapSyncStart;

  /// The timing window's button while the video isn't playing.
  ///
  /// In en, this message translates to:
  /// **'Play the video in YouTube'**
  String get tapSyncWaiting;

  /// The timing window's button when another video seems to play.
  ///
  /// In en, this message translates to:
  /// **'Another video? Tap if it\'s the right one'**
  String get tapSyncUseVideo;

  /// The timing window's button once every line has a time.
  ///
  /// In en, this message translates to:
  /// **'Done. Back to Zema'**
  String get tapSyncDone;

  /// Closes the timing window.
  ///
  /// In en, this message translates to:
  /// **'Stop timing'**
  String get tapSyncClose;

  /// Home, for a song playing in another app that the catalog doesn't have.
  ///
  /// In en, this message translates to:
  /// **'Zema doesn\'t have lyrics for this yet.'**
  String get homeDetectedUnknown;

  /// Button: pick the song from the catalog.
  ///
  /// In en, this message translates to:
  /// **'Find the song'**
  String get homeDetectedFind;

  /// Home card when a permission for floating lyrics is missing.
  ///
  /// In en, this message translates to:
  /// **'Floating lyrics are off'**
  String get homeFloatingOffTitle;

  /// Body of the card for missing permissions.
  ///
  /// In en, this message translates to:
  /// **'To show lyrics over YouTube and Telegram, Zema needs two permissions from you.'**
  String get homeFloatingOffBody;

  /// Opens the permissions.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get homeFloatingOffSetUp;

  /// Declines for now.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get actionNotNow;

  /// Goes on.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// Disclosure before Android's notification access settings.
  ///
  /// In en, this message translates to:
  /// **'Zema uses Notification access to see which song YouTube, YouTube Music or Telegram is playing and its position, also while Zema is closed, so it can show the lyrics. This stays on your phone. Zema never reads your notifications\' text. You can turn it off at any time.'**
  String get notificationAccessMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en', 'om', 'ti'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
    case 'om':
      return AppLocalizationsOm();
    case 'ti':
      return AppLocalizationsTi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
