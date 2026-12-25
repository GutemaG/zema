// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tigrinya (`ti`).
class AppLocalizationsTi extends AppLocalizations {
  AppLocalizationsTi([String locale = 'ti']) : super(locale);

  @override
  String get appTitle => 'ዜማ';

  @override
  String get navHome => 'መበገሲ';

  @override
  String get navSearch => 'ድለ';

  @override
  String get navLibrary => 'ቤተ-መዛግብቲ';

  @override
  String get navContribute => 'ኣበርክቶ';

  @override
  String get homeSettingsTooltip => 'ቅጥዕታት';

  @override
  String get comingSoonTitle => 'ብቐረባ ክመጽእ እዩ';

  @override
  String get homeSearchTooltip => 'ድለ';

  @override
  String get homeShuffleAll => 'ንኹሉ ሓውስ';

  @override
  String get homeContinueListening => 'ምስማዕ ቀጽል';

  @override
  String homeResumeFrom(String position) {
    return 'ካብ $position ቀጽል';
  }

  @override
  String get homeResume => 'ቀጽል';

  @override
  String get homeRecentlyPlayed => 'ኣብ ቀረባ እዋን ዝተጻወቱ';

  @override
  String get homeYourPlaylists => 'ናትካ ዝርዝራት መጻወቲ';

  @override
  String get homeSeeAll => 'ንኹሉ ርአ';

  @override
  String get searchScopeAll => 'ኩሉ';

  @override
  String get searchScopeSongs => 'መዝሙራት';

  @override
  String get searchScopeArtists => 'ዘመርቲ';

  @override
  String get searchScopeAlbums => 'ኣልበማት';

  @override
  String get searchSeeAll => 'ንኹሉ ርአ';

  @override
  String get searchRecentHeading => 'ናይ ቀረባ ድለያታት';

  @override
  String get searchClearRecent => 'ንኹሉ ኣጽሪ';

  @override
  String searchRemoveRecent(String query) {
    return 'ን$query ኣልግስ';
  }

  @override
  String get searchHintTitle => 'መዝሙር ድለ';

  @override
  String get searchHintMessage =>
      'ብኣርእስቲ፡ ብዘማሪ ወይ ብኣልበም ድለ። ዝኾነ ቁልፊ ሰሌዳ ይሰርሕ እዩ፦ “kidist” ን“ቅድስት” ይረክብ።';

  @override
  String get libraryAccessTitle => 'ኣብ ስልክኻ ዘሎ ሙዚቃ ኣጻውት';

  @override
  String get libraryAccessMessage =>
      'ዜማ ናይ ድምጺ ፋይላትካ ንምዝርዛርን ንምጽዋትን ፍቓድ የድልዮ። ናይ ድምጺ ፋይላት ጥራይ እዩ ዘንብብ፡ ካልእ ምንም ኣየንብብን።';

  @override
  String get libraryAccessAllow => 'ፍቐድ';

  @override
  String get libraryAccessNotNow => 'ሕጂ ኣይኮነን';

  @override
  String get libraryAccessDeniedTitle => 'ናይ ሙዚቃ ፍቓድ ተዓጽዩ ኣሎ';

  @override
  String get libraryAccessDeniedMessage =>
      'ሙዚቃኻ ንምርኣይን ንምጽዋትን ናይ ድምጺ ፋይላት ፍቓድ ሃብ።';

  @override
  String get libraryAccessGrant => 'ፍቓድ ሃብ';

  @override
  String get libraryAccessSettingsMessage =>
      'ኣብ ቅጥዕታት ስልክኻ ንዜማ ናይ ሙዚቃን ድምጽን ፍቓድ ወልዕ።';

  @override
  String get libraryAccessOpenSettings => 'ቅጥዕታት ክፈት';

  @override
  String get libraryUnsupportedTitle => 'ኣብ iOS ገና ኣይርከብን እዩ';

  @override
  String get libraryUnsupportedMessage =>
      'ኣብ ስልክኻ ዘሎ ሙዚቃ ምጽዋት ኣብ ዝቕጽል ስሪት ናብ iPhone ክመጽእ እዩ።';

  @override
  String get libraryScanning => 'ኣብ ስልክኻ ሙዚቃ ኣብ ምድላይ…';

  @override
  String get libraryScanFailedTitle => 'ሙዚቃኻ ምንባብ ኣይተኻእለን';

  @override
  String get libraryScanFailedMessage => 'ናይ ድምጺ ፋይላትካ ከነንብብ ከለና ጸገም ተፈጢሩ።';

  @override
  String get libraryScanFailedSnack => 'ቤተ-መዛግብትካ ምሕዳስ ኣይተኻእለን';

  @override
  String get libraryEmptyTitle => 'ዝኾነ ሙዚቃ ኣይተረኽበን';

  @override
  String get libraryEmptyMessage => 'ኣብ ስልክኻ ዝተዓቀቡ መዝሙራት ኣብዚ ይርኣዩ።';

  @override
  String get unknownArtist => 'ዘይተፈልጠ ዘማሪ';

  @override
  String get unknownAlbum => 'ዘይተፈልጠ ኣልበም';

  @override
  String get actionTryAgain => 'ደጊምካ ፈትን';

  @override
  String librarySongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙራት',
      one: '1 መዝሙር',
    );
    return '$_temp0';
  }

  @override
  String get libraryTabTracks => 'መዝሙራት';

  @override
  String get libraryTabFolders => 'ማህደራት';

  @override
  String get libraryTabAlbums => 'ኣልበማት';

  @override
  String get libraryTabArtists => 'ዘመርቲ';

  @override
  String get libraryTabFavorites => 'ተፈተውቲ';

  @override
  String get libraryTabPlaylists => 'ዝርዝራት መጻወቲ';

  @override
  String get librarySearchHint => 'መዝሙራት፡ ዘመርቲ፡ ኣልበማት ድለ';

  @override
  String get libraryClearSearch => 'ድለያ ኣጽሪ';

  @override
  String get libraryNoResultsTitle => 'ዝተረኽበ የለን';

  @override
  String get libraryNoResultsMessage => 'ካልእ ቃል ፈትን ወይ ኣጸሓሕፋኡ ኣረጋግጽ።';

  @override
  String get librarySortTooltip => 'ሰርዕ';

  @override
  String get sortTitle => 'ኣርእስቲ';

  @override
  String get sortArtist => 'ዘማሪ';

  @override
  String get sortAlbum => 'ኣልበም';

  @override
  String get sortDateAdded => 'ዝተወሰኸሉ ዕለት';

  @override
  String get sortDuration => 'ንውሓት';

  @override
  String get sortAscending => 'ካብ ታሕቲ ንላዕሊ';

  @override
  String get sortDescending => 'ካብ ላዕሊ ንታሕቲ';

  @override
  String get actionPlay => 'ኣጻውት';

  @override
  String get actionShuffle => 'ሓውስ';

  @override
  String get playerPlay => 'ኣጻውት';

  @override
  String get playerPause => 'ኣቋርጽ';

  @override
  String get playerNext => 'ቀጻሊ';

  @override
  String get playerPrevious => 'ዝሓለፈ';

  @override
  String get playerShuffleOn => 'ምሕዋስ በሪሁ';

  @override
  String get playerShuffleOff => 'ምሕዋስ ጠፊኡ';

  @override
  String get playerRepeatOff => 'ምድጋም ጠፊኡ';

  @override
  String get playerRepeatAll => 'ንኹሉ ድገም';

  @override
  String get playerRepeatOne => 'ሓደ ድገም';

  @override
  String get playerClose => 'ዕጸው';

  @override
  String get playerNowPlaying => 'ሕጂ ዝጻወት ዘሎ';

  @override
  String get playerOpen => 'ሕጂ ዝጻወት ዘሎ ክፈት';

  @override
  String get playerSeek => 'ቦታ መዝሙር';

  @override
  String get playerNoLyricsInvite => 'ክሳብ ሕጂ ግጥሚ የለን።\nቀዳማይ ኮንኩም ወስኹዎ።';

  @override
  String get playerNoLyrics => 'ነዚ መዝሙር ግጥሚ የብሉን';

  @override
  String get playerFindingLyrics => 'ብድምጺ መዝሙር ግጥሚ ኣብ ምድላይ…';

  @override
  String get playbackChannelName => 'ምጽዋት';

  @override
  String playerUnplayable(String title) {
    return 'ን$title ምጽዋት ኣይተኻእለን';
  }

  @override
  String playerMiniLabel(String title, String artist) {
    return '$title፡ $artist';
  }

  @override
  String playerTrackPosition(String position, String duration) {
    return '$position ካብ $duration';
  }

  @override
  String get settingsTitle => 'ቅጥዕታት';

  @override
  String get settingsSectionGeneral => 'ሓፈሻዊ';

  @override
  String get settingsSectionAbout => 'ብዛዕባ';

  @override
  String get settingsLanguage => 'ቋንቋ';

  @override
  String get settingsAppearance => 'ትርኢት';

  @override
  String get themeModeSystem => 'ናይ ስርዓት';

  @override
  String get themeModeLight => 'ብሩህ';

  @override
  String get themeModeDark => 'ጸልማት';

  @override
  String get paletteNavy => 'ሰማያዊ';

  @override
  String get paletteWine => 'ወይኒ';

  @override
  String get settingsVersion => 'ስሪት';

  @override
  String get settingsLicenses => 'ፍቓዳት ክፉት ምንጪ';

  @override
  String get settingsPrivacy => 'ፖሊሲ ብሕትውና';

  @override
  String get settingsTerms => 'ውዕል ኣጠቓቕማ';

  @override
  String get settingsFeedback => 'ርእይቶ ስደድ';

  @override
  String get feedbackKindPrompt => 'ብዛዕባ እንታይ እዩ?';

  @override
  String get feedbackKindProblem => 'ጸገም ኣሎ';

  @override
  String get feedbackKindIdea => 'ሓሳብ';

  @override
  String get feedbackKindOther => 'ካልእ';

  @override
  String get feedbackMessage => 'መልእኽትኻ';

  @override
  String get feedbackContact => 'ንመልሲ ኢመይል ወይ ስልኪ (ኣማራጺ)';

  @override
  String get feedbackPrivacyNote =>
      'ስሪት ኣፕ፣ ስርዓት ስልኪ ከምኡ\'ውን ቋንቋ ኣፕ ሓቢርና ንሰድድ። መሕለፊ ቃል ኣይተእቱ።';

  @override
  String get feedbackCrash => 'ዝርዝር ናይ መወዳእታ ብልሽት ኣካትት';

  @override
  String get feedbackCrashNote => 'ዓይነት ጌጋን ኣብ ውሽጢ ኣፕ ዘጋጠመሉ ቦታን ጥራይ።';

  @override
  String get feedbackCrashShow => 'ዝርዝር ርአ';

  @override
  String get feedbackSend => 'ስደድ';

  @override
  String get feedbackSent => 'የቐንየልና! ርእይቶኻ በጺሑና ኣሎ።';

  @override
  String get feedbackOffline => 'ርክብ የለን። መልእኽትኻ ኣብዚ ኣሎ፤ ደጊምካ ፈትን።';

  @override
  String get feedbackLimited => 'ንሎሚ ዝለዓለ ቁጽሪ ርእይቶ ሰዲድካ ኣለኻ። ጽባሕ ደጊምካ ፈትን።';

  @override
  String get feedbackFailed => 'ርእይቶኻ ምስዳድ ኣይተኻእለን። ጸኒሕካ ደጊምካ ፈትን።';

  @override
  String get errorNotFoundTitle => 'ገጽ ኣይተረኽበን';

  @override
  String get errorNotFoundMessage => 'እዚ ገጽ የለን። ንምቕጻል ናብ መበገሲ ተመለስ።';

  @override
  String get actionGoHome => 'ናብ መበገሲ ኪድ';

  @override
  String get actionDone => 'ተወዲኡ';

  @override
  String get actionUndo => 'ምለስ';

  @override
  String get actionCancel => 'ሰርዝ';

  @override
  String get actionSave => 'ዓቅብ';

  @override
  String get queueTitle => 'ተራ';

  @override
  String queueUpNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙራት ዝቕጽሉ',
      one: '1 መዝሙር ዝቕጽል',
      zero: 'ዝቕጽል የለን',
    );
    return '$_temp0';
  }

  @override
  String get queueClear => 'ተራ ኣጽሪ';

  @override
  String queueRemoved(String title) {
    return '\"$title\" ካብ ተራ ተኣልዩ';
  }

  @override
  String get queueRemove => 'ካብ ተራ ኣልግስ';

  @override
  String get queueReorder => 'ንምስራዕ ስሓብ';

  @override
  String get sleepTitle => 'ናይ ድቃስ ቆጻሪ';

  @override
  String sleepMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes ደቓይቕ',
      one: '1 ደቒቕ',
    );
    return '$_temp0';
  }

  @override
  String get sleepEndOfSong => 'ኣብ መወዳእታ እዚ መዝሙር';

  @override
  String get sleepEndOfSongShort => 'መወዳእታ መዝሙር';

  @override
  String get sleepCustom => 'ብሕታዊ…';

  @override
  String get sleepCustomTitle => 'ብሕታዊ ናይ ድቃስ ቆጻሪ';

  @override
  String get sleepCustomLabel => 'ደቓይቕ';

  @override
  String sleepCustomRange(int min, int max) {
    return 'ካብ $min ክሳብ $max ደቓይቕ ኣእቱ';
  }

  @override
  String sleepStopsIn(String time) {
    return 'ድሕሪ $time የቋርጽ';
  }

  @override
  String get sleepStopsAtEndOfSong => 'ኣብ መወዳእታ እዚ መዝሙር የቋርጽ';

  @override
  String get sleepCancel => 'ቆጻሪ ሰርዝ';

  @override
  String get folderPhone => 'ስልኪ';

  @override
  String get folderSdCard => 'SD ካርድ';

  @override
  String get folderHide => 'ማህደር ሕባእ';

  @override
  String folderMenu(String name) {
    return 'ን$name ተወሳኺ ኣማራጺታት';
  }

  @override
  String folderHidden(String name) {
    return '\"$name\" ተሓቢኡ';
  }

  @override
  String get foldersEmptyTitle => 'ማህደራት የለዉን';

  @override
  String get foldersEmptyMessage => 'ኣብ ስልክኻ ሙዚቃ ዘለዎም ማህደራት ኣብዚ ይርኣዩ።';

  @override
  String get folderGoneTitle => 'ማህደር ኣይተረኽበን';

  @override
  String get folderGoneMessage =>
      'እዚ ማህደር ሕጂ ሙዚቃ የብሉን። ተሓቢኡ ወይ ባዶ ኮይኑ ክኸውን ይኽእል እዩ።';

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ኣልበማት',
      one: '1 ኣልበም',
    );
    return '$_temp0';
  }

  @override
  String get variousArtists => 'ዝተፈላለዩ ዘመርቲ';

  @override
  String get sortAlbumName => 'ስም';

  @override
  String get sortYear => 'ዓመት';

  @override
  String get albumsEmptyTitle => 'ኣልበማት የለዉን';

  @override
  String get albumsEmptyMessage => 'ካብ ናይ ሙዚቃ ፋይላትካ ዝተረኽቡ ኣልበማት ኣብዚ ይርኣዩ።';

  @override
  String get albumGoneTitle => 'ኣልበም ኣይተረኽበን';

  @override
  String get albumGoneMessage => 'እዚ ኣልበም ደጊም ኣብ ቤተ-መዛግብትካ የለን።';

  @override
  String durationMinutes(int minutes) {
    return '$minutes ደቒቕ';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours ሰ $minutes ደ';
  }

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ዘመርቲ',
      one: '1 ዘማሪ',
    );
    return '$_temp0';
  }

  @override
  String get artistAlbums => 'ኣልበማት';

  @override
  String get artistSongs => 'መዝሙራት';

  @override
  String get artistsEmptyTitle => 'ዘመርቲ የለዉን';

  @override
  String get artistsEmptyMessage => 'ካብ ናይ ሙዚቃ ፋይላትካ ዝተረኽቡ ዘመርቲ ኣብዚ ይርኣዩ።';

  @override
  String get artistGoneTitle => 'ዘማሪ ኣይተረኽበን';

  @override
  String get artistGoneMessage => 'እዚ ዘማሪ ደጊም ኣብ ቤተ-መዛግብትካ የለን።';

  @override
  String get actionCreate => 'ፍጠር';

  @override
  String get actionDelete => 'ሰርዝ';

  @override
  String songMenu(String title) {
    return 'ን$title ተወሳኺ ኣማራጺታት';
  }

  @override
  String get songPlayNext => 'ቀጺሉ ኣጻውት';

  @override
  String songPlayingNext(String title) {
    return '\"$title\" ቀጺሉ ክጻወት እዩ';
  }

  @override
  String get songAddToQueue => 'ናብ ተራ ወስኽ';

  @override
  String songAddedToQueue(String title) {
    return '\"$title\" ናብ ተራ ተወሲኹ';
  }

  @override
  String get songAddToPlaylist => 'ናብ ዝርዝር መጻወቲ ወስኽ';

  @override
  String get songFavorite => 'ናብ ተፈተውቲ ወስኽ';

  @override
  String get songUnfavorite => 'ካብ ተፈተውቲ ኣልግስ';

  @override
  String songFavorited(String title) {
    return '\"$title\" ናብ ተፈተውቲ ተወሲኹ';
  }

  @override
  String songUnfavorited(String title) {
    return '\"$title\" ካብ ተፈተውቲ ተኣልዩ';
  }

  @override
  String get songMatchLyrics => 'ግጥሚ ኣዛምድ';

  @override
  String get songChangeLyrics => 'ግጥሚ ቀይር';

  @override
  String get songUnlinkLyrics => 'ግጥሚ ፍለ';

  @override
  String songLyricsLinked(String title) {
    return 'ግጥሚ ናይ $title ይርአ ኣሎ';
  }

  @override
  String songLyricsUnlinked(String title) {
    return 'ን$title ግጥሚ የብሉን';
  }

  @override
  String get songGoToAlbum => 'ናብ ኣልበም ኪድ';

  @override
  String get songGoToArtist => 'ናብ ዘማሪ ኪድ';

  @override
  String get songHide => 'መዝሙር ሕባእ';

  @override
  String songHidden(String title) {
    return '\"$title\" ተሓቢኡ';
  }

  @override
  String get songShare => 'ኣካፍል';

  @override
  String get songShareFailed => 'ነዚ መዝሙር ምክፋል ምኽፋት ኣይተኻእለን';

  @override
  String get songShareLink => 'ሊንክ ግጥሚ ኣካፍል';

  @override
  String get songShareLinkFailed => 'ምክፋል ምኽፋት ኣይተኻእለን';

  @override
  String get songShareClip => 'ክሊፕ ኣካፍል';

  @override
  String get songShareCard => 'ካርድ ግጥሚ ኣካፍል';

  @override
  String get cardPreview => 'ቅድመ-ትርኢት ስእሊ';

  @override
  String cardLinesHeading(int max) {
    return 'መስመራት፣ ክሳብ $max';
  }

  @override
  String get cardShapeSquare => 'ትርብዒት';

  @override
  String get cardShapeTall => 'ነዊሕ';

  @override
  String get cardTextSize => 'ዓቐን ጽሑፍ';

  @override
  String get cardAlignLeft => 'ጸጋም';

  @override
  String get cardOwnText => 'ናትካ ጽሑፍ';

  @override
  String get cardOwnTextHint => 'ሰላምታ፣ ስም ወይ ዝደለኻዮ ወስኽ';

  @override
  String get cardShowLink => 'ነቲ ሊንክ ኣብቲ ካርድ ኣርኢ';

  @override
  String get cardMovePhoto => 'ነቲ ስእሊ ንምንቅስቓስ ኣብ ቅድመ-ትርኢት ስሓቦ';

  @override
  String get cardPhotoFailed => 'ዜማ ነዚ ስእሊ ክጥቀመሉ ኣይክእልን። ካልእ ፈትን።';

  @override
  String get cardSaved => 'ኣብ ጋለሪኹም ተዓቂቡ';

  @override
  String get cardSaveFailed => 'ስእሊ ምዕቃብ ኣይተኻእለን';

  @override
  String get clipTitle => 'ክሊፕ ኣካፍል';

  @override
  String get clipPreview => 'ቅድመ-ትርኢት ቪድዮ';

  @override
  String get clipPlay => 'ክሊፕ ኣጻውት';

  @override
  String get clipStop => 'ኣቋርጽ';

  @override
  String get clipStartEarlier => 'ሓደ ካልኢት ቅድም ኢልካ ጀምር';

  @override
  String get clipStartLater => 'ሓደ ካልኢት ደንጒኻ ጀምር';

  @override
  String get clipEndEarlier => 'ሓደ ካልኢት ቅድም ኢልካ ወድእ';

  @override
  String get clipEndLater => 'ሓደ ካልኢት ደንጒኻ ወድእ';

  @override
  String get clipWithoutSong => 'ብዘይ መዝሙር';

  @override
  String get clipWithoutSongHint =>
      'ድምጺ ዘይብሉ፡ ግጥምታቱ ብግዜኡ ዝርኣዩ፡ ሙዚቃ ንዝዓጽዉ መተግበሪታት።';

  @override
  String get clipLines => 'መስመራት';

  @override
  String clipLinesHint(int max) {
    return 'እዞም ግጥምታት ብግዜ ስለዘይተሰርዑ ዝመረጽካዮም መስመራት ከም ሓደ ገጽ ይርኣዩ። ክሳብ $max።';
  }

  @override
  String get clipTabClip => 'ክሊፕ';

  @override
  String get clipTabLook => 'ትርኢት';

  @override
  String get clipReplayMotion => 'ለውጢ መስመር ደጊምካ ኣርኢ';

  @override
  String get clipLyricsStyle => 'ግጥሚ';

  @override
  String get clipStyleScroll => 'ዝንሸራተት';

  @override
  String get clipStyleLine => 'ሓደ መስመር';

  @override
  String get clipAnimation => 'ምንቅስቓስ';

  @override
  String get clipAnimationRise => 'ምውጻእ';

  @override
  String get clipAnimationFade => 'ምድብዛዝ';

  @override
  String get clipAnimationZoom => 'ምዕባይ';

  @override
  String get clipAnimationOutIn => 'ወጺኡ ምእታው';

  @override
  String get clipBackground => 'ድሕረ-ባይታ';

  @override
  String get clipBackgroundSong => 'ሕብርታት መዝሙር';

  @override
  String get clipBackgroundCover => 'ዝደበዘዘ ሽፋን';

  @override
  String get clipBackgroundPhoto => 'ስእሊ';

  @override
  String get clipBackgroundVideo => 'ቪድዮ';

  @override
  String clipVideoStart(String time) {
    return 'እቲ ቪድዮ ካብ $time ይጅምር';
  }

  @override
  String get clipVideoFailed => 'ዜማ ነዚ ቪድዮ ክጥቀመሉ ኣይክእልን። ካልእ ፈትን።';

  @override
  String get clipVideoStill =>
      'እዚ ስልኪ ነቲ ክሊፕ ክሰርሕ ከሎ ቪድዮኻ ከጻውት ስለ ዘይከኣለ፣ ዘይንቀሳቐስ ስእሊ ኣለዎ።';

  @override
  String get clipVideoSound => 'ድምጺ ቪድዮ';

  @override
  String get clipVideoSoundMuted => 'ድምጹ ጠፊኡ';

  @override
  String get clipVideoSoundUnder => 'ትሕቲ መዝሙር ብቐስታ ይስማዕ';

  @override
  String get clipVideoSoundOnly => 'ድምጺ ቪድዮ ጥራይ፡ ብዘይ መዝሙር';

  @override
  String get clipVideoNoSound => 'እዚ ቪድዮ ድምጺ የብሉን';

  @override
  String get clipVideoSoundFailed => 'ዜማ ድምጺ ናይቲ ቪድዮ ኣብዚ ክሊፕ ክጥቀመሉ ኣይከኣለን።';

  @override
  String get clipBackgroundColor => 'ሕብሪ';

  @override
  String get clipBackgroundMixed => 'ዝተሓዋወሱ ሕብርታት';

  @override
  String get clipMixBlend => 'ሕዋስ';

  @override
  String get clipMixGlow => 'ብርሃን';

  @override
  String get clipMixWaves => 'ማዕበል';

  @override
  String clipColorNumber(int number) {
    return 'ሕብሪ $number';
  }

  @override
  String get clipDim => 'ብርሃንን ጸልማትን';

  @override
  String clipDimPercent(int percent) {
    return '$percent%';
  }

  @override
  String get clipText => 'ጽሑፍ';

  @override
  String get clipTextSmall => 'ንእሽቶ';

  @override
  String get clipTextMedium => 'ማእከላይ';

  @override
  String get clipTextLarge => 'ዓቢ';

  @override
  String get clipTextTop => 'ላዕሊ';

  @override
  String get clipTextCenter => 'ማእከል';

  @override
  String get clipDragToMove => 'ወይ ድማ ነቲ ግጥሚ ኣብ ቅድመ-ትርኢት ብምስሓብ ኣብ ዝደለኻዮ ኣቐምጦ';

  @override
  String get clipTextBottom => 'ታሕቲ';

  @override
  String clipTextColorNumber(int number) {
    return 'ሕብሪ ጽሑፍ $number';
  }

  @override
  String get clipTransliteration => 'ብፊደል ላቲን';

  @override
  String get clipDetails => 'ዝርዝራት መዝሙር';

  @override
  String get clipDetailTitle => 'ኣርእስቲ';

  @override
  String get clipDetailArtist => 'ዘማሪ';

  @override
  String get clipDetailAlbum => 'ኣልበም';

  @override
  String clipEditName(String name) {
    return 'ን$name ኣርም';
  }

  @override
  String get clipPictures => 'ስእልታት';

  @override
  String get clipAlbumPicture => 'ስእሊ ኣልበም';

  @override
  String get clipArtistPicture => 'ስእሊ ዘማሪ';

  @override
  String get clipPictureCover => 'ስእሊ ሽፋን';

  @override
  String get clipPictureNone => 'የለን';

  @override
  String get clipPicturePhoto => 'ናትካ ስእሊ';

  @override
  String get clipPictureChoose => 'ስእሊ ምረጽ';

  @override
  String get clipPictureClear => 'ስእሊ ኣልግስ';

  @override
  String get clipMark => 'ምልክት ዜማ';

  @override
  String get clipStart => 'መጀመርታ';

  @override
  String get clipEnd => 'መወዳእታ';

  @override
  String get clipStartAt => 'ክሊፕ ዝጅምረሉ ግዜ';

  @override
  String get clipEndAt => 'ክሊፕ ዝውድኣሉ ግዜ';

  @override
  String get clipStartAtLine => 'ወይ ካብ ሓደ መስመር ጀምር';

  @override
  String get clipEndAfterLine => 'ወይ ድሕሪ ሓደ መስመር ወድእ';

  @override
  String get clipMinutes => 'ደቒቕ';

  @override
  String get clipSeconds => 'ካልኢት';

  @override
  String clipUseTime(String time) {
    return '$time ተጠቐም';
  }

  @override
  String clipLength(int seconds) {
    return 'ንውሓት፦ $seconds ካ';
  }

  @override
  String clipLengthChoice(int seconds) {
    return '$seconds ካ';
  }

  @override
  String get clipMake => 'ቪድዮ ስራሕ';

  @override
  String clipMaking(int percent) {
    return 'ቪድዮ ኣብ ምስራሕ… $percent%';
  }

  @override
  String get clipFailed => 'ቪድዮ ምስራሕ ኣይተኻእለን። ደጊምካ ፈትን።';

  @override
  String get clipShare => 'ኣካፍል';

  @override
  String get clipShareFailed => 'ምክፋል ምኽፋት ኣይተኻእለን';

  @override
  String get clipSave => 'ዓቅብ';

  @override
  String get clipSaveFailed => 'ቪድዮ ምዕቃብ ኣይተኻእለን';

  @override
  String get clipCopyright =>
      'ገለ መተግበሪታት ናይ ቅዳሕ መሰል ዘለዎ ሙዚቃ ዘለዎም ቪድዮታት ድምጾም ይዓጽዉ ወይ የልግስዎም እዮም።';

  @override
  String get favoritesEmptyTitle => 'ገና ተፈተውቲ የለዉን';

  @override
  String get favoritesEmptyMessage =>
      'ኣብ ሕጂ ዝጻወት ዘሎ ልቢ ጠውቕ፡ ወይ ኣብ ዝርዝር መዝሙር \"ናብ ተፈተውቲ ወስኽ\" ምረጽ።';

  @override
  String get playlistNew => 'ሓድሽ ዝርዝር መጻወቲ';

  @override
  String get playlistCreate => 'ዝርዝር መጻወቲ ፍጠር';

  @override
  String get playlistCreateHint => 'ንበዓል ወይ ንኣገልግሎት ዝኾኑ መዝሙራት ብሓባር ኣቐምጥ';

  @override
  String get playlistRename => 'ዝርዝር መጻወቲ ደጊምካ ሰምይ';

  @override
  String get playlistName => 'ስም';

  @override
  String get playlistDescription => 'መግለጺ (ኣማራጺ)';

  @override
  String get playlistNameRequired => 'ስም ኣእቱ';

  @override
  String get playlistNameTaken => 'በዚ ስም ዝርዝር መጻወቲ ድሮ ኣለካ';

  @override
  String playlistMenu(String name) {
    return 'ን$name ተወሳኺ ኣማራጺታት';
  }

  @override
  String get playlistDelete => 'ዝርዝር መጻወቲ ሰርዝ';

  @override
  String get playlistDeleteTitle => 'ዝርዝር መጻወቲ ይሰረዝ?';

  @override
  String playlistDeleteMessage(String name) {
    return '\"$name\" ክስረዝ እዩ። መዝሙራት ኣብ ስልክኻ ይጸንሑ።';
  }

  @override
  String get playlistGoneTitle => 'ዝርዝር መጻወቲ ኣይተረኽበን';

  @override
  String get playlistGoneMessage => 'እዚ ዝርዝር መጻወቲ ተሰሪዙ እዩ።';

  @override
  String get playlistAddSongs => 'መዝሙራት ወስኽ';

  @override
  String get playlistEmptyTitle => 'ገና መዝሙራት የለዉን';

  @override
  String get playlistEmptyMessage =>
      'ካብ ቤተ-መዛግብትካ መዝሙራት ንምምራጽ \"መዝሙራት ወስኽ\" ጠውቕ።';

  @override
  String get playlistRemove => 'ካብ ዝርዝር መጻወቲ ኣልግስ';

  @override
  String playlistRemoved(String title) {
    return '\"$title\" ካብ ዝርዝር መጻወቲ ተኣልዩ';
  }

  @override
  String playlistAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙራት ወስኽ',
      one: '1 መዝሙር ወስኽ',
      zero: 'መዝሙራት ወስኽ',
    );
    return '$_temp0';
  }

  @override
  String get playlistInPlaylist => 'ድሮ ኣብ ዝርዝር መጻወቲ ኣሎ';

  @override
  String selectionCount(int count) {
    return '$count ተመሪጾም';
  }

  @override
  String get selectionClose => 'ምርጫ ወድእ';

  @override
  String get selectionSelectAll => 'ንኹሉ ምረጽ';

  @override
  String selectionAddToPlaylistTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙራት ናብ ዝርዝር መጻወቲ ወስኽ',
      one: '1 መዝሙር ናብ ዝርዝር መጻወቲ ወስኽ',
    );
    return '$_temp0';
  }

  @override
  String selectionAddedToPlaylist(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙራት ናብ $name ተወሲኾም',
      one: '1 መዝሙር ናብ $name ተወሲኹ',
      zero: 'ኩሎም ድሮ ኣብ $name ኣለዉ',
    );
    return '$_temp0';
  }

  @override
  String selectionAddedToQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙራት ናብ ተራ ተወሲኾም',
      one: '1 መዝሙር ናብ ተራ ተወሲኹ',
    );
    return '$_temp0';
  }

  @override
  String selectionFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙራት ናብ ተፈተውቲ ተወሲኾም',
      one: '1 መዝሙር ናብ ተፈተውቲ ተወሲኹ',
    );
    return '$_temp0';
  }

  @override
  String selectionUnfavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙራት ካብ ተፈተውቲ ተኣልዮም',
      one: '1 መዝሙር ካብ ተፈተውቲ ተኣልዩ',
    );
    return '$_temp0';
  }

  @override
  String selectionHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙራት ተሓቢኦም',
      one: '1 መዝሙር ተሓቢኡ',
    );
    return '$_temp0';
  }

  @override
  String get autoPlaylistsHeading => 'ባዕሎም ዝዳለዉ ዝርዝራት መጻወቲ';

  @override
  String get autoRecentlyAdded => 'ኣብ ቀረባ ዝተወሰኹ';

  @override
  String get autoMostPlayed => 'ብብዝሒ ዝተጻወቱ';

  @override
  String get autoRecentlyPlayed => 'ኣብ ቀረባ ዝተጻወቱ';

  @override
  String get autoRecentlyAddedEmptyTitle => 'ሓድሽ ነገር የለን';

  @override
  String get autoRecentlyAddedEmptyMessage =>
      'ኣብ ዝሓለፉ 30 መዓልታት ናብ ስልክኻ ዝተወሰኹ መዝሙራት ኣብዚ ይርኣዩ።';

  @override
  String get autoPlayedEmptyTitle => 'ገና ዝተጻወተ የለን';

  @override
  String get autoMostPlayedEmptyMessage => 'ብብዝሒ እተጻውቶም መዝሙራት ኣብዚ ይርኣዩ።';

  @override
  String get autoRecentlyPlayedEmptyMessage =>
      'እተጻውቶም መዝሙራት ብሓድሽ ጀሚሮም ኣብዚ ይርኣዩ።';

  @override
  String get settingsSectionLibrary => 'ቤተ-መዛግብቲ';

  @override
  String get settingsHiddenFolders => 'ዝተሓብኡ ማህደራት';

  @override
  String get settingsHiddenSongs => 'ዝተሓብኡ መዝሙራት';

  @override
  String get settingsRescan => 'ቤተ-መዛግብቲ ደጊምካ ዳህስስ';

  @override
  String get settingsRescanning => 'ኣብ ምድህሳስ…';

  @override
  String settingsRescanDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙራት ተረኺቦም',
      one: '1 መዝሙር ተረኺቡ',
    );
    return '$_temp0';
  }

  @override
  String get settingsMinDuration => 'ካብዚ ዝሓጸረ ድምጺ ዕሽሽ በል';

  @override
  String get settingsOff => 'ጠፊኡ';

  @override
  String settingsSeconds(int seconds) {
    return '$seconds ካ';
  }

  @override
  String get actionUnhide => 'ኣርኢ';

  @override
  String get hiddenFoldersEmptyTitle => 'ዝተሓብኡ ማህደራት የለዉን';

  @override
  String get hiddenFoldersEmptyMessage =>
      'ኣብ ቤተ-መዛግብቲ → ማህደራት ካብ ዘሎ ዝርዝር ማህደር ሕባእ።';

  @override
  String get hiddenSongsEmptyTitle => 'ዝተሓብኡ መዝሙራት የለዉን';

  @override
  String get hiddenSongsEmptyMessage => 'መዝሙር ካብ ዝርዝሩ ሕባእ።';

  @override
  String get settingsSectionPlayback => 'ምጽዋት';

  @override
  String get settingsSleepDefault => 'ነባሪ ናይ ድቃስ ቆጻሪ';

  @override
  String get settingsNone => 'የለን';

  @override
  String get settingsPauseOnUnplug => 'ናይ እዝኒ መስምዒ ምስ ተፈትሐ ኣቋርጽ';

  @override
  String get settingsInterruptions => 'ካልእ መተግበሪ ድምጺ ከስምዕ ከሎ';

  @override
  String get settingsInterruptionsPause => 'ኣቋርጽ';

  @override
  String get settingsInterruptionsDuck => 'ድምጺ ንኪ';

  @override
  String get settingsInterruptionsNote => 'ጻውዒታት ኩሉ ግዜ የቋርጹ።';

  @override
  String get settingsGapless => 'ብዘይ ምቁራጽ ምጽዋት';

  @override
  String get playerShowLyrics => 'ግጥሚ ኣርኢ';

  @override
  String get playerShowArtwork => 'ስእሊ ሽፋን ኣርኢ';

  @override
  String get lyricsChorus => 'ኣዝማች';

  @override
  String get lyricsInstrumental => 'ሙዚቃ ጥራይ';

  @override
  String get lyricsShowTransliteration => 'ብፊደል ላቲን ኣርኢ';

  @override
  String get lyricsTextSize => 'ዓቐን ጽሑፍ';

  @override
  String get lyricsTextSmaller => 'ንእሽቶ ግበር';

  @override
  String get lyricsTextLarger => 'ዓቢ ግበር';

  @override
  String get lyricsSyncOffset => 'ሰዓት ምትእስሳር';

  @override
  String get lyricsOffsetEarlier => 'መስመራት ቅድም ኣቢልካ ኣርኢ';

  @override
  String get lyricsOffsetLater => 'መስመራት ደንጒኻ ኣርኢ';

  @override
  String get lyricsOffsetReset => 'ሰዓት ዳግም ጀምር';

  @override
  String get songFloatLyrics => 'ዝንሳፈፍ ግጥሚ';

  @override
  String get songFloatLyricsAllow =>
      'ዜማ ኣብ ልዕሊ ካልኦት መተግበሪታት ክርአ ፍቐድ፡ ድሕሪኡ ደጊምካ ፈትን';

  @override
  String get settingsFloatLyrics => 'ካብ ዜማ ክወጽእ ከለኹ ግጥሚ ኣንሳፍፍ';

  @override
  String get songViewLyrics => 'ግጥሚ ርአ';

  @override
  String get searchScopeLyrics => 'ግጥሚ';

  @override
  String get songDetailLyricsTab => 'ግጥሚ';

  @override
  String get songDetailInfoTab => 'ሓበሬታ';

  @override
  String get songDetailNotOnPhone => 'ኣብዚ ስልኪ የለን';

  @override
  String get songPlayVideo => 'ቪድዮ ኣጻውት';

  @override
  String get songAddVideoLink => 'ሊንክ YouTube ወስኽ';

  @override
  String get songDetailAlbum => 'ኣልበም';

  @override
  String get songDetailArtist => 'ዘማሪ';

  @override
  String get songDetailSource => 'ምንጪ';

  @override
  String get songSourceBundled => 'ምስኡ ዝመጸ ናሙና';

  @override
  String get songSourceLocal => 'ናትካ ስልኪ';

  @override
  String get lyricsVerse => 'ጥቅሲ';

  @override
  String lyricsRepeat(String section, int count) {
    return '$section × $count';
  }

  @override
  String get settingsSectionLyrics => 'ግጥሚ';

  @override
  String get settingsLyricsDefaultOffset => 'ነባሪ ሰዓት ምትእስሳር';

  @override
  String get settingsLyricsDefaultOffsetNote =>
      'ኣብ ሕጂ ዝጻወት ዘሎ ዘተዓራረኻዮም መዝሙራት ናይ ባዕሎም ሰዓት ይሕዙ።';

  @override
  String get catalogRefreshFailed => 'ዝርዝር መዝሙራት ምሕዳስ ኣይተኻእለን። ምትእስሳርካ ኣረጋግጽ።';

  @override
  String get catalogNotConfigured => 'ዝርዝር መዝሙራት ኣብዚ ህንጻ ኣይርከብን።';

  @override
  String get lyricsOfflineTitle => 'ካብ መስመር ወጻኢ ኣለኻ';

  @override
  String get lyricsOfflineMessage =>
      'እዞም ግጥምታት ገና ኣይወረዱን። ምስ ኢንተርኔት ተራኺብካ ደጊምካ ፈትን።';

  @override
  String get lyricsLoadFailedTitle => 'ግጥሚ ምጽዓን ኣይተኻእለን';

  @override
  String get lyricsLoadFailedMessage =>
      'ነዞም ግጥምታት ኣብ ምምጻእ ጸገም ተፈጢሩ። ድሕሪ ቁሩብ ግዜ ደጊምካ ፈትን።';

  @override
  String get lyricsPreviewOffline => 'ካብ መስመር ወጻኢ፦ እዞም ግጥምታት ገና ኣይወረዱን';

  @override
  String get searchCatalogOffline => 'ካብ መስመር ወጻኢ፦ ኣብዚ ስልኪ ዝተዓቀቡ ግጥምታት ኣብ ምርኣይ';

  @override
  String get searchCatalogFailed => 'ኣብ መዝገብ ምድላይ ኣይተኻእለን';

  @override
  String get settingsLyricsDownloaded => 'ዝወረዱ ግጥምታት';

  @override
  String settingsLyricsDownloadedValue(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙራት',
      one: '1 መዝሙር',
    );
    return '$_temp0 · $size';
  }

  @override
  String get settingsLyricsDownloadedNone => 'ገና የለን';

  @override
  String get settingsLyricsDownloadAll => 'ኩሎም ግጥምታት ብዘይ ኢንተርኔት ንምጥቃም ኣውርድ';

  @override
  String get settingsLyricsDownloadChecking => 'ዝርዝር መዝሙራት ኣብ ምፍታሽ…';

  @override
  String settingsLyricsDownloadProgress(int done, int total) {
    return '$done ካብ $total';
  }

  @override
  String get settingsLyricsDownloadDone => 'ኩሎም ግጥምታት ወሪዶም';

  @override
  String settingsLyricsDownloadCancelled(int done, int total) {
    return 'ተሰሪዙ፦ $done ካብ $total ተዓቂቡ';
  }

  @override
  String settingsLyricsDownloadOffline(int done, int total) {
    return 'ጠጠው ኢሉ፦ ምትእስሳርካ ኣረጋግጽ። $done ካብ $total ተዓቂቡ';
  }

  @override
  String settingsLyricsDownloadFailed(int done, int total) {
    return 'ጠጠው ኢሉ፦ ጸገም ተፈጢሩ። $done ካብ $total ተዓቂቡ';
  }

  @override
  String get settingsLyricsDownloadUnavailable => 'ኣብዚ ህንጻ ኣይርከብን';

  @override
  String get settingsLyricsClear => 'ዝወረዱ ግጥምታት ኣጽሪ';

  @override
  String get settingsLyricsClearTitle => 'ዝወረዱ ግጥምታት ይጸረዩ?';

  @override
  String get settingsLyricsClearMessage =>
      'ብኢንተርኔት ምስ ከፈትካዮም መዝሙራት ደጊሞም ክወርዱ እዮም። ዘዛመድካዮም መዝሙራት ከምዝተዛመዱ ይጸንሑ።';

  @override
  String get settingsLyricsClearConfirm => 'ኣጽሪ';

  @override
  String get songDetailRecordingsTab => 'ቅዳሓት';

  @override
  String get songDetailMoreOptions => 'ተወሳኺ ኣማራጺታት';

  @override
  String get songRecordingsEmpty => 'ገና ቅዳሓት የለዉን';

  @override
  String get songRecordingSynced => 'ዝተኣሳሰረ';

  @override
  String get songRecordingTextOnly => 'ጽሑፍ ጥራይ';

  @override
  String get songRecordingUsed => 'ንግጥሚ ዝውዕል';

  @override
  String get reportLyrics => 'ጌጋ ዘለዎ ግጥሚ ኣመልክት';

  @override
  String get reportReasonPrompt => 'እንታይ እዩ ጌጋኡ?';

  @override
  String get reportReasonWrongWords => 'ጌጋ ቃላት';

  @override
  String get reportReasonWrongTiming => 'ጌጋ ሰዓት';

  @override
  String get reportReasonWrongSong => 'ጌጋ መዝሙር';

  @override
  String get reportReasonOther => 'ካልእ';

  @override
  String get reportNote => 'መዘኻኸሪ (ኣማራጺ)';

  @override
  String get reportSend => 'ስደድ';

  @override
  String get reportSent => 'የቐንየልና፡ ክንርእዮ ኢና';

  @override
  String get reportQueued => 'ካብ መስመር ወጻኢ ኣለኻ፡ ስለዚ ጸኒሑ ክስደድ እዩ';

  @override
  String get reportLimited => 'ንሎሚ ዝለዓለ ቁጽሪ ምልክታ ሰዲድካ ኣለኻ። ጽባሕ ደጊምካ ፈትን።';

  @override
  String get reportFailed => 'ምልክታ ምስዳድ ኣይተኻእለን';

  @override
  String get accountChoiceTitle => 'ናብ ዜማ ብደሓን መጻእኩም';

  @override
  String get accountChoiceMessage =>
      'ብዘይ ሕሳብ ኩሉ ነገር ይሰርሕ እዩ። ዝያዳ ንምርካብ ብ Google እቶ፦';

  @override
  String get accountBenefitContribute => 'ንኹሉ ሰብ ግጥምታት ወስኽን ኣርምን';

  @override
  String get accountBenefitBackup => 'ተፈተውትኻ፡ ዝርዝራት መጻወትኻን ቅጥዕታትካን መጠባበቒ ሓዝ';

  @override
  String get accountBenefitRestore => 'ኣብ ሓድሽ ስልኪ መሊስካ ርኸቦም';

  @override
  String get accountContinueAsGuest => 'ከም ጋሻ ቀጽል';

  @override
  String get accountSignIn => 'እቶ';

  @override
  String get signInTitle => 'እቶ';

  @override
  String get signInHeading => 'ናብ ዜማ እቶ';

  @override
  String get signInWithGoogle => 'ብ Google ቀጽል';

  @override
  String get signInGoogleNote =>
      'ናይ Google ስምካን ስእልኻን ንመግለጺኻ ይውዕሉ። ነቲ ስም ጸኒሕካ ክትቅይሮ ትኽእል ኢኻ።';

  @override
  String get signInOffline => 'ምትእስሳር የለን። ኣብ መስመር ምስ ኮንካ ደጊምካ ፈትን።';

  @override
  String get signInFailed => 'ምእታው ኣይተኻእለን። ደጊምካ ፈትን።';

  @override
  String get homeProfileTooltip => 'መግለጺ';

  @override
  String get profileTitle => 'መግለጺ';

  @override
  String get profileGuestName => 'ጋሻ';

  @override
  String get profileSignInCardTitle => 'ዝያዳ ንምግባር እቶ';

  @override
  String get profileRoleContributor => 'ኣበርካቲ';

  @override
  String get profileRoleModerator => 'ተቆጻጻሪ';

  @override
  String get profileRoleAdmin => 'ኣመሓዳሪ';

  @override
  String get profileSectionGeneral => 'ሓፈሻዊ';

  @override
  String get profileSectionAccount => 'ሕሳብ';

  @override
  String get profileEditName => 'ስም ኣርም';

  @override
  String get profileNameLabel => 'ዝርአ ስም';

  @override
  String get profileNameOffline => 'ምትእስሳር የለን። ስምካ ኣይተቐየረን።';

  @override
  String get profileNameFailed => 'ስምካ ምዕቃብ ኣይተኻእለን። ደጊምካ ፈትን።';

  @override
  String get profileSignOut => 'ውጻእ';

  @override
  String get profileSignOutTitle => 'ክትወጽእ?';

  @override
  String get profileSignOutMessage =>
      'መዝሙራትካ፡ ዝርዝራት መጻወትኻን ተፈተውትኻን ኣብዚ ስልኪ ይጸንሑ።';

  @override
  String get profileDeleteAccount => 'ሕሳብ ሰርዝ';

  @override
  String get profileDeleteTitle => 'ሕሳብካ ክትሰርዝ?';

  @override
  String get profileDeleteMessage =>
      'እዚ ናይ ዜማ ሕሳብካ፡ መግለጺኻን ናይ ደመና መጠባበቒኻን ይሰርዝ። ዘበርከትካዮም ግጥምታት ብዘይ ስምካ ይጸንሑ።\n\nኣብዚ ስልኪ ዘለዉ መዝሙራት፡ ዝርዝራት መጻወትን ተፈተውትን ይጸንሑ።';

  @override
  String get profileDeleteContinue => 'ቀጽል';

  @override
  String get profileDeleteConfirmTitle => 'እዚ ክምለስ ኣይክእልን እዩ';

  @override
  String get profileDeleteConfirmMessage =>
      'ሕሳብካን ናይ ደመና መጠባበቒኻን ሕጂ ክስረዙ እዮም፡ ክትወጽእ እውን ኢኻ።';

  @override
  String get profileDeleting => 'ሕሳብካ ኣብ ምስራዝ…';

  @override
  String get profileDeleteOffline => 'ምትእስሳር የለን። ሕሳብካ ኣይተሰረዘን።';

  @override
  String get profileDeleteFailed => 'ሕሳብካ ምስራዝ ኣይተኻእለን። ጸኒሕካ ደጊምካ ፈትን።';

  @override
  String get signInPromptTitle => 'ንምቕጻል እቶ';

  @override
  String get signInPromptNotNow => 'ሕጂ ኣይኮነን';

  @override
  String get settingsSectionAccount => 'ሕሳብ';

  @override
  String get settingsAccountBackup => 'ሕሳብን መጠባበቕን';

  @override
  String get backupSignInReason =>
      'ተፈተውትኻ፡ ዝርዝራት መጻወትኻን ቅጥዕታትካን መጠባበቒ ንምሓዝን ኣብ ሓድሽ ስልኪ ንምምላስን ብ Google እቶ።';

  @override
  String get backupTitle => 'መጠባበቕን ምትእስሳርን';

  @override
  String get backupIncludedTitle => 'መጠባበቒ ዝሓዘሎም';

  @override
  String get backupIncluded =>
      'ተፈተውቲ፡ ዝርዝራት መጻወቲ፡ ንመዝሙራት ዝመረጽካዮም ግጥምታት፡ ዝተሓብኡ ማህደራትን መዝሙራትን፡ ከምኡውን ቅጥዕታትካ።';

  @override
  String get backupNotIncludedTitle => 'መጠባበቒ ዘይሓዘሎም';

  @override
  String get backupNotIncluded =>
      'ናይ ድምጺ ፋይላትካ፡ ታሪኽ ምጽዋትካን ዝወረዱ ግጥምታትን። ኣብ ሓድሽ ስልኪ መዝሙራት ብኣርእስቶም፡ ብዘማሪኦም፡ ብንውሓቶምን ብስም ፋይሎምን ደጊሞም ይርከቡ።';

  @override
  String get backupSectionStatus => 'መጠባበቒ';

  @override
  String get backupLast => 'ናይ መወዳእታ መጠባበቒ';

  @override
  String get backupNever => 'ፈጺሙ';

  @override
  String backupLastAt(String date, String time) {
    return '$date፡ $time';
  }

  @override
  String get backupNow => 'ሕጂ መጠባበቒ ሓዝ';

  @override
  String get backupAuto => 'ባዕሉ ዝሕዝ መጠባበቒ';

  @override
  String get backupAutoNote => 'መዓልታዊ ብ Wi-Fi';

  @override
  String get backupErrorOffline => 'ናይ መወዳእታ መጠባበቒ ኣይተዓወተን፦ ምትእስሳር የለን።';

  @override
  String get backupErrorFailed => 'ናይ መወዳእታ መጠባበቒ ኣይተዓወተን። ጸኒሕካ ደጊምካ ፈትን።';

  @override
  String get backupErrorOther =>
      'እቲ ደመና ካብ ካልእ ስልኪ ዝመጸ መጠባበቒ ኣለዎ። ንምትካእ ሕጂ መጠባበቒ ሓዝ።';

  @override
  String get backupDone => 'መጠባበቒ ተታሒዙ';

  @override
  String get backupOffline => 'ምትእስሳር የለን። መጠባበቒኻ ኣይተቐየረን።';

  @override
  String get backupFailed => 'መጠባበቒ ኣይተዓወተን። መጠባበቒኻ ኣይተቐየረን።';

  @override
  String get backupReplaceTitle => 'ናይ ደመና መጠባበቒ ክትክኦ?';

  @override
  String backupReplaceMessage(String date) {
    return 'ካብ $date ዝመጸ መጠባበቒ ኣብ ካልእ ስልኪ ዝተሰርሐ ወይ ሓድሽ ክትጅምር ከለኻ ዝተዓቀበ እዩ። ሕጂ መጠባበቒ ምሓዝ ብቤተ-መዛግብቲ እዚ ስልኪ ይትክኦ።';
  }

  @override
  String get backupReplace => 'ተክእ';

  @override
  String get restoreTitle => 'ምለስ';

  @override
  String get restoreLoading => 'መጠባበቒኻ ኣብ ምድላይ…';

  @override
  String restoreFound(String date, String favorites, String playlists) {
    return 'ካብ $date ናትካ መጠባበቒ ረኺብና፦ $favorites፡ $playlists፡ ቅጥዕታት።';
  }

  @override
  String restoreCountFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ተፈተውቲ',
      one: '1 ተፈታዊ',
    );
    return '$_temp0';
  }

  @override
  String restoreCountPlaylists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ዝርዝራት መጻወቲ',
      one: '1 ዝርዝር መጻወቲ',
    );
    return '$_temp0';
  }

  @override
  String get restoreMergeNote =>
      'ምምላስ ናብቲ ኣብዚ ስልኪ ዘሎ ይውስኾ፡ ንቅጥዕታትካ እውን ይትክእ። ኣብዚ ዘሎ ምንም ነገር ኣይእለን።';

  @override
  String get restoreAction => 'ምለስ';

  @override
  String get restoreStartFresh => 'ሓድሽ ጀምር';

  @override
  String get restoreStartFreshNote =>
      'ሓድሽ ጀምር ነቲ መጠባበቒኻ ኣብ ደመና የጽንሖ እሞ ኣብዚ ምንም ኣይቅይርን።';

  @override
  String get restoreNone => 'ነዚ ሕሳብ ገና መጠባበቒ የለን።';

  @override
  String get restoreOffline => 'ምትእስሳር የለን። ኣብ መስመር ምስ ኮንካ ደጊምካ ፈትን።';

  @override
  String get restoreFailed => 'መጠባበቒኻ ምምላስ ኣይተኻእለን። ጸኒሕካ ደጊምካ ፈትን።';

  @override
  String get restoreNewer =>
      'እዚ መጠባበቒ ብሓድሽ ስሪት ዜማ ዝተሰርሐ እዩ። ንምምላስ ነቲ መተግበሪ ኣሐድስ።';

  @override
  String get restoreRetry => 'ደጊምካ ፈትን';

  @override
  String get restoreWaitingForScan => 'ኣብዚ ስልኪ ዘለዉ መዝሙራት ኣብ ምድላይ…';

  @override
  String get restoreRunning => 'ኣብ ምምላስ…';

  @override
  String get restoreDoneTitle => 'ተመሊሱ';

  @override
  String restoreDoneFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ተፈተውቲ ተወሲኾም',
      one: '1 ተፈታዊ ተወሲኹ',
    );
    return '$_temp0';
  }

  @override
  String restoreDonePlaylists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙራት ናብ ዝርዝራት መጻወቲ ተወሲኾም',
      one: '1 መዝሙር ናብ ዝርዝራት መጻወቲ ተወሲኹ',
    );
    return '$_temp0';
  }

  @override
  String restoreDoneChoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ምርጫታት ግጥሚ ተወሲኾም',
      one: '1 ምርጫ ግጥሚ ተወሲኹ',
    );
    return '$_temp0';
  }

  @override
  String get restoreDoneSettings => 'ቅጥዕታት ተመሊሶም';

  @override
  String restoreNotFoundTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙራት ኣብዚ ስልኪ የለዉን',
      one: '1 መዝሙር ኣብዚ ስልኪ የለን',
    );
    return '$_temp0';
  }

  @override
  String get restoreNotFoundNote => 'ተዓቂቦም ይጸንሑ፡ ኣብዚ ስልኪ ምስ ተራእዩ ብኡንብኡ ይውሰኹ።';

  @override
  String get restoreDone => 'ተወዲኡ';

  @override
  String get backupRestore => 'ካብ መጠባበቒ ምለስ';

  @override
  String get contributeSubtitle => 'ኩሉ ሰብ ብሓባር ክዝምር ሓግዝ';

  @override
  String get contributeHowTitle => 'ምብርካት ከመይ ከምዝሰርሕ';

  @override
  String get contributeStepLyrics => 'ግጥሚ ጸሓፍ';

  @override
  String get contributeStepLyricsBody =>
      'ቃላት ጸሓፍ ወይ ለጥፍ። ጥቅስታትን ኣዝማችን ምልክት ግበር።';

  @override
  String get contributeStepRecording => 'ቅዳሕ ኣተኣሳስር';

  @override
  String get contributeStepRecordingBody =>
      'ሊንክ YouTube፡ ድምጺ Telegram፡ ወይ ኣብ ስልክኻ ዘሎ ፋይል።';

  @override
  String get contributeStepSync => 'መስመራት ኣተኣሳስር';

  @override
  String get contributeStepSyncBody => 'መዝሙር ኣጻውት እሞ ነፍሲ ወከፍ መስመር ክጅምር ከሎ ጠውቕ።';

  @override
  String get contributeStepReview => 'ገምጋም';

  @override
  String get contributeStepReviewBody =>
      'ሓደ ተቆጻጻሪ የረጋግጾ፡ ድሕሪኡ ኩሉ ሰብ ብሓባር ክዝምር ይኽእል።';

  @override
  String get contributeAddLyrics => 'ግጥሚ ወስኽ';

  @override
  String get contributeNoBackend =>
      'ግጥምታትካ ኣብዚ ስልኪ ይጸንሑ። እዚ ስሪት መተግበሪ ናብ ናይ ኢንተርኔት መዝገብ ክሰድድ ኣይክእልን።';

  @override
  String get contributeDraftsTitle => 'ረቂቓት';

  @override
  String get contributeDraftUntitled => 'ኣርእስቲ ዘይብሉ';

  @override
  String contributeDraftSubtitle(String step, String time) {
    return '$step · $time';
  }

  @override
  String get contributeDraftDelete => 'ረቂቕ ሰርዝ';

  @override
  String get contributeDraftDeleteTitle => 'እዚ ረቂቕ ይሰረዝ?';

  @override
  String contributeDraftDeleteMessage(String title) {
    return '“$title” ካብዚ ስልኪ ክስረዝ እዩ።';
  }

  @override
  String get contributeDraftGone => 'እዚ ረቂቕ ደጊም የለን።';

  @override
  String get contributeFieldTitle => 'ኣርእስቲ';

  @override
  String get contributeFieldTransliteration => 'ኣርእስቲ ብፊደላት ላቲን (ኣማራጺ)';

  @override
  String get contributeFieldArtist => 'ዘማሪ ወይ መዘምራን';

  @override
  String get contributeFieldAlbum => 'ኣልበም (ኣማራጺ)';

  @override
  String get contributeTitleRequired => 'ኣርእስቲ መዝሙር ኣእቱ';

  @override
  String get contributeTitleTooLong => 'ኣርእስቲ ትሕቲ 200 ፊደላት ግበሮ';

  @override
  String get contributeFieldTooLong =>
      'ጽሑፍ ላቲን፡ ዘማርን ኣልበምን ነፍሲ ወከፎም ትሕቲ 200 ፊደላት ግበሮም።';

  @override
  String get contributeSavedOnPhone => 'ክትጽሕፍ ከለኻ ኣብዚ ስልኪ ይዕቀብ';

  @override
  String contributeBlockVerse(int n) {
    return 'ጥቅሲ $n';
  }

  @override
  String contributeBlockChorusN(int n) {
    return 'ኣዝማች $n';
  }

  @override
  String get contributeBlockBridge => 'ድልድል';

  @override
  String contributeBlockBridgeN(int n) {
    return 'ድልድል $n';
  }

  @override
  String get contributeBlockOther => 'ካልእ';

  @override
  String contributeBlockOtherN(int n) {
    return 'ካልእ $n';
  }

  @override
  String get contributeBlockKind => 'ዓይነት ክፍሊ';

  @override
  String get contributeBlockMenu => 'ኣማራጺታት ክፍሊ';

  @override
  String get contributeBlockMoveUp => 'ንላዕሊ ኣግዕዝ';

  @override
  String get contributeBlockMoveDown => 'ንታሕቲ ኣግዕዝ';

  @override
  String get contributeBlockShowLatin => 'ፊደላት ላቲን ወስኽ';

  @override
  String get contributeBlockHideLatin => 'ፊደላት ላቲን ሕባእ';

  @override
  String get contributeBlockLatin => 'ብፊደላት ላቲን (ኣማራጺ)';

  @override
  String get contributeBlockLatinHelp =>
      'ነፍሲ ወከፍ ኣብ ላዕሊ ዘሎ መስመር ሓደ መስመር፡ ብተመሳሳሊ ተርታ።';

  @override
  String get contributeBlockDelete => 'ክፍሊ ሰርዝ';

  @override
  String contributeBlockDeleteTitle(String block) {
    return '$block ይሰረዝ?';
  }

  @override
  String contributeBlockDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'መስመራቱ ክስረዙ እዮም፡ ኣብ ተርታ መጻወቲ ዘለዉ $count ቦታታቱ እውን ክወጽኡ እዮም።',
      one: 'መስመራቱ ክስረዙ እዮም፡ ካብ ተርታ መጻወቲ እውን ክወጽእ እዩ።',
      zero: 'መስመራቱ ክስረዙ እዮም።',
    );
    return '$_temp0';
  }

  @override
  String get contributeBlockHint => 'መስመራት ጸሓፍ፡ ሓደ ኣብ ነፍሲ ወከፍ መስመር';

  @override
  String get contributeBlockBlankLine =>
      'ባዶ መስመራት ኣልግስ። ሓድሽ ክፍሊ ንምጅማር፡ ክፍሊ ወስኽ።';

  @override
  String contributeLineTooLong(int max) {
    return 'ነፍሲ ወከፍ መስመር ትሕቲ $max ፊደላት ግበሮ';
  }

  @override
  String contributeTooManyLines(int max) {
    return 'መዝሙራት ክሳብ $max ዝተጻሕፉ መስመራት ክህልዎም ይኽእል እዩ።';
  }

  @override
  String get contributeChorusHint =>
      'ኣዝማች ሓንሳብ ጸሓፎ። ድሕሪኡ ኣብ ዝዝመረሉ ኩሉ ግዜ ናብ ተርታ መጻወቲ ወስኾ።';

  @override
  String get contributeAddBlock => 'ክፍሊ ወስኽ';

  @override
  String get contributePasteAll => 'ኩሉ ጽሑፍ ለጥፍ';

  @override
  String get contributePasteHelp =>
      'ምሉእ መዝሙር ለጥፍ። ባዶ መስመር ሓድሽ ክፍሊ ይጅምር፡ ደጊሙ ዝመጽእ ክፍሊ ድማ ኣዝማች ይኸውን።';

  @override
  String get contributePasteReplaces => 'እዚ ነቶም ዘለዉኻ ክፍልታት ይትክኦም።';

  @override
  String get contributePasteSplit => 'ናብ ክፍልታት ምቐል';

  @override
  String contributePasted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ክፍልታት ተሰሪሖም። ዓይነቶምን ተርታ መጻወትን ኣረጋግጽ።',
      one: '1 ክፍሊ ተሰሪሑ። ዓይነቱን ተርታ መጻወትን ኣረጋግጽ።',
    );
    return '$_temp0';
  }

  @override
  String get contributePlayOrder => 'ተርታ መጻወቲ';

  @override
  String get contributePlayOrderHelp => 'ንምግዓዝ ወይ ንምልጋስ ሓደ ጠውቕ።';

  @override
  String contributePlayOrderEntry(int n) {
    return 'ኣብ ተርታ መጻወቲ መበል $n';
  }

  @override
  String get contributePlayOrderAdd => 'ወስኽ';

  @override
  String get contributePlayOrderEarlier => 'ንቕድሚት ኣግዕዝ';

  @override
  String get contributePlayOrderLater => 'ንድሕሪት ኣግዕዝ';

  @override
  String get contributePlayOrderRemove => 'ኣልግስ';

  @override
  String get contributePlayOrderEmpty => 'ናብ ተርታ መጻወቲ ብውሑዱ ሓደ ክፍሊ ወስኽ።';

  @override
  String get contributeNextRecording => 'ዝቕጽል፦ ቅዳሕ ኣተኣሳስር';

  @override
  String get contributeRecordingTitle => 'እዞም ግጥምታት ንኣየናይ ቅዳሕ እዮም?';

  @override
  String get contributeRecordingBody =>
      'ሰዓታት ንሓደ ኣቀራርባ ዝምልከቱ እዮም። ምስኡ እተተኣሳስሮ ምረጽ።';

  @override
  String get contributeRecordingLocal => 'ኣብዚ ስልኪ ዘሎ መዝሙር';

  @override
  String get contributeRecordingYoutube => 'ሊንክ YouTube';

  @override
  String get contributeRecordingShared => 'ካብ Telegram ዝመጸ ድምጺ';

  @override
  String get contributeRecordingArtist => 'ኣብዚ ቅዳሕ ዘሎ ዘማሪ ወይ መዘምራን';

  @override
  String get contributeChooseSong => 'መዝሙር ምረጽ';

  @override
  String get contributeChange => 'ቀይር';

  @override
  String get contributeNoSongs => 'ኣብዚ ስልኪ ገና መዝሙራት የለዉን።';

  @override
  String get contributeYoutubeLink => 'ሊንክ YouTube';

  @override
  String get contributeYoutubeBadLink =>
      'እዚ ናይ ሓደ ቪድዮ ሊንክ ኣይኮነን። ነቲ ሊንክ ካብ ናይቲ ቪድዮ መካፈሊ (Share) መጠወቒ ቅዳሕ።';

  @override
  String get contributeYoutubeTitle => 'ኣርእስቲ ቪድዮ';

  @override
  String get contributeYoutubeOffline =>
      'ነቲ ቪድዮ ምርካብ ኣይተኻእለን። ኣርእስቱ ጸሓፍ ወይ ኣብ መስመር ደጊምካ ፈትን።';

  @override
  String get contributeYoutubeDuration => 'ንውሓት (ኣማራጺ)';

  @override
  String get contributeYoutubeBadDuration => 'ንውሓት ከም ደቒቕ:ካልኢት ጸሓፍ፡ ከም 4:05';

  @override
  String get contributeSharedHow =>
      'ኣብ Telegram ዝርዝር ናይቲ ድምጺ ክፈት፡ Share ጠውቕ እሞ ዜማ ምረጽ። ኣብዚ ይኽፈት።';

  @override
  String get contributeNextSync => 'ዝቕጽል፦ መስመራት ኣተኣሳስር';

  @override
  String get contributeNextReview => 'ዝቕጽል፦ ገምግም';

  @override
  String get contributeBack => 'ተመለስ';

  @override
  String get contributeSkipRecording => 'ዝለል፡ ግጥሚ ጥራይ';

  @override
  String get contributeLyricsFirst => 'መጀመርታ ግጥምታት ወድእ።';

  @override
  String get contributeStepLater => 'እዚ ስጉምቲ ኣብ ዝቕጽል ምሕዳስ ክመጽእ እዩ።';

  @override
  String get contributeShareNeedsBackend =>
      'ምብርካት ናይ ኢንተርኔት መዝገብ የድልዮ፡ እዚ ስሪት መተግበሪ ግን የብሉን።';

  @override
  String get contributeSyncNoAudio =>
      'እዚ ቅዳሕ ደጊም ኣብዚ ስልኪ ስለዘየለ ንምትእስሳር ክጻወት ኣይክእልን።';

  @override
  String get contributeSyncChooseRecording => 'ካልእ ቅዳሕ ምረጽ';

  @override
  String get contributeSyncTapHint => 'እዚ መስመር ክጅምር ከሎ ጠውቕ';

  @override
  String get contributeSyncEarlier => '0.1 ካ ቅድም ኢሉ (ንምቕጻል ሒዝካ ጽናሕ)';

  @override
  String get contributeSyncLater => '0.1 ካ ደንጒዩ (ንምቕጻል ሒዝካ ጽናሕ)';

  @override
  String get contributeSyncRedo => 'ካብዚ ደጊምካ ግበር';

  @override
  String get contributeSyncUndo => 'ናይ መወዳእታ ምጥዋቕ ምለስ';

  @override
  String get contributeSyncSkip => 'ዝለል፡ ጽሑፍ ጥራይ ስደድ';

  @override
  String get contributeSyncTap => 'ጠውቕ — ዝቕጽል መስመር';

  @override
  String get contributeSyncPressPlay => 'ንምጅማር ኣጻውት ጠውቕ';

  @override
  String get contributeSyncBack5 => '−5 ካ';

  @override
  String get contributeSyncForward5 => '+5 ካ';

  @override
  String get contributeSyncSpeedNormal => '1×';

  @override
  String get contributeSyncSpeedSlow => '0.75×';

  @override
  String get contributeSyncList => 'ዝርዝር';

  @override
  String get contributeSyncFocus => 'ኣተኩሮ';

  @override
  String get contributeSyncPreview => 'ቅድመ-ትርኢት';

  @override
  String get contributeSyncEndPreview => 'ናብ ምትእስሳር ተመለስ';

  @override
  String get contributeSyncHearIt => 'ምስ ሰማዕካዮ ጠውቕ';

  @override
  String contributeSyncTimedAt(String time) {
    return '✓ $time';
  }

  @override
  String get contributeSyncAllTimed => 'ነፍሲ ወከፍ መስመር ሰዓት ኣለዎ። ብቅድመ-ትርኢት ኣረጋግጾ።';

  @override
  String get contributeSyncMore => 'ተወሳኺ';

  @override
  String get contributeReviewIntro =>
      'ኩሉ ነገር ኣረጋግጽ፡ ድሕሪኡ ስደዶ። ኩሉ ሰብ ቅድሚ ምርኣዩ ሓደ ተቆጻጻሪ የረጋግጾ።';

  @override
  String get contributeReviewSong => 'መዝሙር';

  @override
  String get contributeReviewLyrics => 'ግጥሚ';

  @override
  String get contributeReviewRecording => 'ቅዳሕ';

  @override
  String get contributeReviewSync => 'ሰዓታት';

  @override
  String get contributeReviewEdit => 'ኣርም';

  @override
  String get contributeReviewEditSong => 'ዝርዝራት መዝሙር ኣርም';

  @override
  String get contributeReviewEditLyrics => 'ግጥሚ ኣርም';

  @override
  String get contributeReviewEditRecording => 'ቅዳሕ ኣርም';

  @override
  String get contributeReviewEditSync => 'ሰዓታት ኣርም';

  @override
  String get contributeReviewNoRecording => 'ቅዳሕ የለን። ግጥሚ ጥራይ።';

  @override
  String get contributeReviewYoutubeVideo => 'ቪድዮ YouTube';

  @override
  String get contributeReviewSynced => 'ዝተኣሳሰረ';

  @override
  String get contributeReviewTextOnly => 'ጽሑፍ ጥራይ';

  @override
  String get contributeSubmit => 'ስደድ';

  @override
  String get contributeSubmitSending => 'ኣብ ምስዳድ';

  @override
  String get contributeSubmitSent =>
      'ንገምጋም ተሰዲዱ። ግጥምታቱ ሕጂ ኣብዚ ስልኪ ይርኣዩ፡ ተቆጻጻሪ ምስ ኣጽደቖም ድማ ንኹሉ ሰብ ይርኣዩ።';

  @override
  String get contributeSubmitOffline =>
      'ካብ መስመር ወጻኢ ኣለኻ፡ ስለዚ ኣይተሰደን። ረቂቕካ ተዓቂቡ ኣሎ። ኣብ መስመር ምስ ኮንካ ደጊምካ ፈትን።';

  @override
  String get contributeSubmitFailed =>
      'ሰርቨር ጸገም ስለዝነበሮ ኣይተሰደን። ረቂቕካ ተዓቂቡ ኣሎ። ደጊምካ ፈትን።';

  @override
  String get contributeSubmitSignIn =>
      'ወጺእካ ኣለኻ፡ ስለዚ ኣይተሰደን። ደጊምካ እቶ እሞ ስደዶ። ረቂቕካ ተዓቂቡ ኣሎ።';

  @override
  String contributeSubmitTooManyOpen(int max) {
    return 'ድሮ ገምጋም ዝጽበዩ $max ኣበርክቶታት ኣለዉኻ፡ እዚ ድማ ዝፍቀድ ዝለዓለ እዩ። ገሊኦም ምስ ተገምገሙ ነዚ ስደዶ። ረቂቕካ ተዓቂቡ ኣሎ።';
  }

  @override
  String contributeSubmitTooManyToday(int max) {
    return 'ኣብ መዓልቲ ክሳብ $max ኣበርክቶታት ክትሰድድ ትኽእል ኢኻ። ረቂቕካ ተዓቂቡ ኣሎ። ጽባሕ ስደዶ።';
  }

  @override
  String get contributeSubmitFixLyrics =>
      'ኣብ ግጥምታቱ ገለ ነገር ልክዕ ኣይኮነን። ኣረጋግጾም እሞ ደጊምካ ስደድ።';

  @override
  String get contributeSubmitFixRecording =>
      'ብዛዕባ እቲ ቅዳሕ ገለ ነገር ልክዕ ኣይኮነን። ኣረጋግጾ እሞ ደጊምካ ስደድ።';

  @override
  String get contributeSubmitFixSync =>
      'ሰዓታቱ ምስ ግጥምታት ወይ ምስ ቅዳሕ ኣይሳነዩን። ደጊምካ ኣተኣሳስር እሞ ስደድ።';

  @override
  String get contributeSubmitRefused =>
      'ሰርቨር ኣይተቐበሎን። ረቂቕካ ተዓቂቡ ኣሎ። ነፍሲ ወከፍ ስጉምቲ ኣረጋግጽ እሞ ደጊምካ ፈትን።';

  @override
  String get lyricsPendingReview => 'ገምጋም ኣብ ምጽባይ';

  @override
  String get contributeSimilarTitle => 'ተመሳሳሊ መዝሙር ኣሎ';

  @override
  String get contributeSimilarHelp =>
      'ተመሳሳሊ መዝሙር እንተኾይኑ፡ ቅዳሕካ ወስኸሉ ወይ ኣብ ክንድኡ መአረምታ ሓብር።';

  @override
  String get contributeSimilarAddRecording => 'ቅዳሕ ወስኽ';

  @override
  String get contributeSimilarCorrect => 'መአረምታ ሓብር';

  @override
  String get contributeSimilarIgnore => 'ተመሳሳሊ መዝሙር ኣይኮነን';

  @override
  String get contributeSimilarUnavailable =>
      'ነቲ መዝሙር ምኽፋት ኣይተኻእለን። ምትእስሳርካ ኣረጋግጽ እሞ ደጊምካ ፈትን።';

  @override
  String get contributeEntryAddSongLyrics => 'ግጥሚ እዚ መዝሙር ወስኽ';

  @override
  String get contributeEntryLinkRecording => 'ቅዳሕ ኣተኣሳስር';

  @override
  String get contributeEntrySyncRecording => 'ነዚ ቅዳሕ ኣተኣሳስር';

  @override
  String get contributeCorrectionSuggest => 'መአረምታ ሓብር';

  @override
  String get contributeCorrectionNote =>
      'ግጥሚ ናይቲ መዝገብ ተዓራሪ ኣለኻ። ጌጋ ዘለዎ ጥራይ ቀይር፤ ተቆጻጻሪ የረጋግጾ።';

  @override
  String get contributeCorrectionChanges => 'ዝተቐየሩ መስመራት';

  @override
  String get contributeCorrectionNoChanges => 'ዝተቐየረ መስመር የለን።';

  @override
  String get contributeCorrectionAdded => 'ዝተወሰኸ';

  @override
  String get contributeCorrectionRemoved => 'ዝተኣልየ';

  @override
  String get contributeCorrectionChanged => 'ዝተቐየረ';

  @override
  String get contributeCorrectionLosesTimings =>
      'ቁጽሪ ዝዝመሩ መስመራት ስለዝቕየር፡ እዞም ቅዳሓት ሰብ ደጊሙ ክሳብ ዘተኣሳስሮም ሰዓታቶም የጥፍኡ፦';

  @override
  String get contributeFlowRecordingTitle => 'ቅዳሕ ኣተኣሳስር';

  @override
  String get contributeFlowSyncTitle => 'ቅዳሕ ኣተኣሳስር';

  @override
  String get myContributionsTitle => 'ናተይ ኣበርክቶታት';

  @override
  String get myContributionsPending => 'ኣብ ምጽባይ';

  @override
  String get myContributionsApproved => 'ዝተሓትመ';

  @override
  String get myContributionsNeedsChanges => 'ለውጢ የድልዮ';

  @override
  String get myContributionsRejected => 'ዝተነጽገ';

  @override
  String get myContributionsEmpty => 'ኣብዚ ምንም የለን።';

  @override
  String get myContributionsOffline => 'ኣበርክቶታትካ ምጽዓን ኣይተኻእለን። ምትእስሳርካ ኣረጋግጽ።';

  @override
  String myContributionsSent(String date) {
    return '$date ተሰዲዱ';
  }

  @override
  String myContributionsReviewed(String date) {
    return '$date ተገምጊሙ';
  }

  @override
  String myContributionsComment(String note) {
    return 'ርእይቶ፦ $note';
  }

  @override
  String myContributionsReason(String note) {
    return 'ምኽንያት፦ $note';
  }

  @override
  String get myContributionsEdit => 'ኣርም እሞ ደጊምካ ስደድ';

  @override
  String get myContributionsEditUnavailable =>
      'እዚ ክእረም ዝኽእል ኣብቲ ዝተሰደሉ ስልኪ ጥራይ እዩ።';

  @override
  String get myContributionsNew => 'ሓደስቲ ምሕዳሳት';

  @override
  String get contributionKindNewSong => 'ሓድሽ መዝሙር';

  @override
  String get contributionKindCorrection => 'መአረምታ';

  @override
  String get contributionKindRecording => 'ቅዳሕ';

  @override
  String get contributionKindSync => 'ምትእስሳር';

  @override
  String contributionApprovedMessage(String title) {
    return '“$title” ጸዲቑ።';
  }

  @override
  String contributionNeedsChangesMessage(String title) {
    return '“$title” ለውጢ የድልዮ።';
  }

  @override
  String contributionRejectedMessage(String title) {
    return '“$title” ተነጺጉ።';
  }

  @override
  String get actionView => 'ርአ';

  @override
  String get profileStatLyrics => 'ዝተወሰኹ ግጥምታት';

  @override
  String get profileStatSynced => 'ዝተኣሳሰሩ';

  @override
  String get profileStatApproved => 'ዝጸደቑ';

  @override
  String get reviewQueueTitle => 'ተራ ገምጋም';

  @override
  String reviewQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ዝግምገሙ',
      one: '1 ዝግምገም',
      zero: 'ዝግምገም የለን',
    );
    return '$_temp0';
  }

  @override
  String get reviewQueueAll => 'ኩሉ';

  @override
  String get reviewQueueEmpty => 'ገምጋም ዝጽበ ምንም ነገር የለን።';

  @override
  String get reviewQueueOffline => 'ተራ ምጽዓን ኣይተኻእለን። ምትእስሳርካ ኣረጋግጽ።';

  @override
  String reviewQueueBy(String name, String date) {
    return '$name · $date';
  }

  @override
  String get reviewQueueResent => 'ድሕሪ ለውጥታት ደጊሙ ተሰዲዱ';

  @override
  String reviewItemPreviousNote(String note) {
    return 'ናይ መወዳእታ ርእይቶ፦ $note';
  }

  @override
  String get reviewItemOlderVersion =>
      'ኣብ ዝነበረ ስሪት እዚ መዝሙር ዝተመርኮሰ እዩ። እቶም ለውጥታት ሕጂ እውን ከምዝሳነዩ ኣረጋግጽ።';

  @override
  String get reviewItemYoutube => 'ቪድዮ YouTube';

  @override
  String get reviewItemOpenYoutube => 'ኣብ YouTube ክፈት';

  @override
  String get reviewItemPreview => 'ሰዓት ብቅድመ-ትርኢት ርአ';

  @override
  String get reviewItemStop => 'ኣቋርጽ';

  @override
  String get reviewItemChecklist => 'ዝርዝር መረጋገጺ';

  @override
  String get reviewCheckLyrics => 'ግጥምታት ምሉኣትን ብልክዕ ዝተጻሕፉን እዮም';

  @override
  String get reviewCheckDetails => 'ኣርእስትን ዘማርን ልክዕ እዮም';

  @override
  String get reviewCheckContent => 'መወዓውዒታት፡ ሊንክታት ወይ ውልቃዊ ሓበሬታ የለን';

  @override
  String get reviewCheckRecording => 'እቲ ቅዳሕ ናይዚ መዝሙር እዩ';

  @override
  String get reviewCheckTiming => 'መስመራት ክዝመሩ ከለዉ ይበርሁ';

  @override
  String get reviewApprove => 'ኣጽድቕ';

  @override
  String get reviewRequestChanges => 'ለውጥታት ሕተት';

  @override
  String get reviewReject => 'ንጸግ';

  @override
  String get reviewNoteChangesTitle => 'እንታይ ክቕየር ኣለዎ?';

  @override
  String get reviewNoteRejectTitle => 'ስለምንታይ ይንጸግ?';

  @override
  String get reviewNoteHint => 'እቲ ኣበርካቲ ነዚ ይርእዮ።';

  @override
  String get reviewSend => 'ስደድ';

  @override
  String get reviewApproved => 'ጸዲቑ።';

  @override
  String get reviewChangesRequested => 'ንለውጥታት ተመሊሱ ተሰዲዱ።';

  @override
  String get reviewAlreadyReviewed => 'ካልእ ሰብ ነዚ ድሮ ገምጊምዎ እዩ።';

  @override
  String get reviewOffline => 'ምትእስሳር የለን። ምንም ኣይተሰደን።';

  @override
  String get reviewFailed => 'ገምጋም ምስዳድ ኣይተኻእለን። ደጊምካ ፈትን።';

  @override
  String get songInfoTitle => 'ሓበሬታ መዝሙር ኣርም';

  @override
  String get songInfoFieldTitle => 'ኣርእስቲ';

  @override
  String get songInfoFieldArtist => 'ዘማሪ';

  @override
  String get songInfoFieldAlbum => 'ኣልበም';

  @override
  String get songInfoFieldTrackNumber => 'ቁጽሪ ትራክ';

  @override
  String get songInfoTitleRequired => 'መዝሙር ኣርእስቲ የድልዮ።';

  @override
  String get songInfoChooseCover => 'ሽፋን ምረጽ';

  @override
  String get songInfoRemoveCover => 'ሽፋን ኣልግስ';

  @override
  String get songInfoReset => 'ናብ ሓበሬታ ፋይል ምለስ';

  @override
  String get songInfoNote =>
      'ዓቅብ ነዚ ለውጥታት ኣብ ዜማ ጥራይ የጽንሖ። ነቲ ፋይል\'ውን ንምቕያር፡ ኣብ ታሕቲ ዘሎ ኣብ ፋይል ሙዚቃ ዓቅብ ተጠቐም።';

  @override
  String get songInfoSaved => 'ሓበሬታ መዝሙር ተዓቂቡ።';

  @override
  String get songInfoResetDone => 'ናብ ሓበሬታ ፋይል ተመሊሱ።';

  @override
  String get contributeSaveLocal => 'ኣብዚ ስልኪ ዓቅብ';

  @override
  String get contributeSavedLocal =>
      'ኣብዚ ስልኪ ተዓቂቡ። ነዚ መዝሙር ከተጻውቶ ከለኻ ግጥምታቱ ይርኣዩ፡ ንስኻ ጥራይ ኢኻ እትርእዮም።';

  @override
  String get contributeReviewGuest =>
      'ብዘይ ሕሳብ ነዞም ግጥምታት ኣብዚ ስልኪ ክትዕቅቦም ትኽእል ኢኻ። ንኹሉ ሰብ ንምክፋል፡ እቶ እሞ ንገምጋም ስደድ።';

  @override
  String get contributeSendSignInReason =>
      'ነዞም ግጥምታት ንገምጋም ንምስዳድ ብ Google እቶ። ኩሉ ሰብ ቅድሚ ምርኣዩ ተቆጻጻሪ የረጋግጾም። ረቂቕካ ተዓቂቡ ኣሎ።';

  @override
  String contributeDraftSavedLocal(String time) {
    return 'ኣብዚ ስልኪ ተዓቂቡ · $time';
  }

  @override
  String get lyricsEditLocal => 'ነዞም ግጥምታት ኣርም ወይ ስደድ';

  @override
  String get lyricsNotSynced => 'ኣይተኣሳሰረን';

  @override
  String get lyricsFullScreen => 'ምሉእ ስክሪን ግጥሚ';

  @override
  String get lyricsExitFullScreen => 'ካብ ምሉእ ስክሪን ውጻእ';

  @override
  String get listenTooltip => 'መዝሙር ኣለሊ';

  @override
  String get listenTitle => 'መዝሙር ኣለሊ';

  @override
  String get listenStart => 'ምስማዕ ጀምር';

  @override
  String get listenStop => 'ምስማዕ ኣቋርጽ';

  @override
  String get listenIdleTitle => 'እንታይ እዩ ዝጻወት ዘሎ?';

  @override
  String get listenIdleMessage =>
      'መጠወቒ ጠውቕ። ዜማ ንውሑዳት ካልኢታት ሰሚዑ ካብቶም ኣብዚ ስልኪ ዘለዉ መዝሙራት ይረኽቦ።';

  @override
  String get listenListening => 'ኣብ ምስማዕ…';

  @override
  String get listenNotFoundTitle => 'ነዚ መዝሙር ምልላይ ኣይተኻእለን';

  @override
  String get listenNotFoundMessage =>
      'ናብቲ ድምጺ ቅረብ ወይ ኣብ ጸጥ ዝበለ ቦታ ፈትን። ንሕጂ ኣብዚ ስልኪ ዘለዉ መዝሙራት ጥራይ እዮም ክርከቡ ዝኽእሉ።';

  @override
  String get listenDeniedTitle => 'ዜማ ማይክሮፎን ክጥቀም ኣይክእልን';

  @override
  String get listenDeniedMessage => 'መዝሙራት ንምልላይ ኣብ ቅጥዕታት ስርዓት ማይክሮፎን ፍቐድ።';

  @override
  String get listenOpenSettings => 'ቅጥዕታት ክፈት';

  @override
  String get listenNothingTitle => 'መዝሙራትካ ኣብ ምድላው';

  @override
  String get listenNothingMessage =>
      'ዜማ ኣብዚ ስልኪ ዘለዉ መዝሙራት ከለልዮም የዳልዎም ኣሎ። ድሕሪ ቁሩብ ግዜ ደጊምካ ፈትን።';

  @override
  String get listenPlayFromHere => 'ካብዚ ኣጻውት';

  @override
  String listenLibraryReady(int ready, int total) {
    return 'ካብ $total መዝሙራት $ready ንምልላይ ድሉዋት እዮም';
  }

  @override
  String listenLibraryReadyLeft(int ready, int total, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes ደቓይቕ',
      one: '1 ደቒቕ',
    );
    return 'ካብ $total $ready ድሉዋት · ከባቢ $_temp0 ተሪፉ';
  }

  @override
  String get listenHintCloser => 'ስልክኻ ናብቲ ድምጺ ኣቕርቦ';

  @override
  String get listenHintAlmost => 'ቀሪቡ ኣሎ…';

  @override
  String get listenAgain => 'ደጊምካ ስማዕ';

  @override
  String get listenPrivacy => 'ምንም ነገር ኣይቅዳሕን ወይ ኣይስደድን';

  @override
  String listenNowAt(String position) {
    return 'ሕጂ ኣብ $position';
  }

  @override
  String listenLibraryAllReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙራት ንምልላይ ድሉዋት እዮም',
      one: '1 መዝሙር ንምልላይ ድሉው እዩ',
    );
    return '$_temp0';
  }

  @override
  String get listenDetailsTitle => 'መዝሙራት ምድላው';

  @override
  String get listenDetailsMessage =>
      'ዜማ ከመይ ከምዝስማዕ ንምፍላጥ ነፍሲ ወከፍ መዝሙር ሓንሳብ የንብቦ። ካብዚ ገጽ ክትወጽእ ትኽእል ኢኻ፤ ዜማ ክፉት ክሳብ ዝኾነ ይቕጽል።';

  @override
  String get listenDetailsReady => 'ድሉው';

  @override
  String get listenDetailsReading => 'ነፍሲ ወከፍ መዝሙር ምንባብ';

  @override
  String get listenDetailsFingerprinting => 'ነፍሲ ወከፍ መዝሙር ምፍላጥ';

  @override
  String get listenDetailsAtOnce => 'ብሓንሳብ ዝዳለዉ መዝሙራት';

  @override
  String get listenDetailsCores => 'ኮራት ፕሮሰሰር';

  @override
  String get listenDetailsBatterySaver => 'መቆጠቢ ባትሪ';

  @override
  String get listenDetailsOn => 'በሪሁ';

  @override
  String get listenDetailsOff => 'ጠፊኡ';

  @override
  String get listenDetailsDecoder => 'ዲኮደር';

  @override
  String get listenDetailsBatterySaverTip =>
      'መቆጠቢ ባትሪ ነዚ የዛሕትሎ። ስልኪ ምምላእ ወይ መቆጠቢ ባትሪ ምጥፋእ የቀልጥፎ።';

  @override
  String listenDetailsSeconds(String seconds) {
    return '$seconds ካ';
  }

  @override
  String listenDetailsReadyCount(int ready, int total) {
    return '$ready ካብ $total';
  }

  @override
  String get listenLoading => 'ኣብ ምድላው…';

  @override
  String get listenDetailsUnreadable => 'ምንባብ ኣይተኻእለን';

  @override
  String get listenFailedTitle => 'ምስማዕ ኣይተኻእለን';

  @override
  String get listenFailedMessage =>
      'ካልእ መተግበሪ ማይክሮፎን ይጥቀም ክኸውን ይኽእል እዩ። ድሕሪ ቁሩብ ግዜ ደጊምካ ፈትን።';

  @override
  String get listenShowLyrics => 'ግጥሚ ኣርኢ';

  @override
  String get listenResync => 'ደጊምካ ኣተኣሳስር';

  @override
  String get listenResyncFailed => 'ነቲ መዝሙር ምስማዕ ኣይተኻእለን። ግጥምታቱ ቦታኦም ይሕዙ።';

  @override
  String get keepListening => 'ምስማዕ ቀጽል';

  @override
  String get keepListeningAbout =>
      'ዜማ ኣብ ነፍሲ ወከፍ ውሑዳት ካልኢታት እናሰምዐ ነፍሲ ወከፍ መዝሙር ክጻወት ከሎ ይስዕብ፡ እቲ ስክሪን እንተጠፍአ እውን። ባዕሉ የቋርጽ።';

  @override
  String get keepListeningAboutOpen =>
      'ዜማ ክፉት ክሳብ ዝጸንሐ ኣብ ነፍሲ ወከፍ ውሑዳት ካልኢታት እናሰምዐ ነፍሲ ወከፍ መዝሙር ክጻወት ከሎ ይስዕብ። ባዕሉ የቋርጽ።';

  @override
  String keepListeningMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes ደቓይቕ',
      one: '1 ደቒቕ',
    );
    return '$_temp0';
  }

  @override
  String keepListeningHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours ሰዓታት',
      one: '1 ሰዓት',
    );
    return '$_temp0';
  }

  @override
  String keepListeningUntil(String time) {
    return 'ክሳብ $time';
  }

  @override
  String keepListeningOn(String time) {
    return 'ክሳብ $time ምስማዕ ቀጽል';
  }

  @override
  String get keepListeningStop => 'ኣቋርጽ';

  @override
  String get keepListeningWaiting => 'መዝሙራት ኣብ ምስማዕ';

  @override
  String get keepListeningTimeUp => 'ምስማዕ ምቕጻል ተወዲኡ፦ ሰዓት ኣኺሉ';

  @override
  String get keepListeningMicrophone =>
      'ምስማዕ ምቕጻል ኣቋሪጹ፦ ማይክሮፎን ምስራሕ ኣቋሪጹ፡ ምናልባት ንጻውዒት ወይ ንካልእ መተግበሪ';

  @override
  String get listenUnsure =>
      'እዚ ክፍሊ ኣብ መዝሙር ይደጋገም እዩ፡ ስለዚ እቲ ቦታ ክጋገ ይኽእል እዩ። ንምርግጋጽ ደጊምካ ኣተኣሳስር።';

  @override
  String get listenSongEnded => 'መዝሙር ተወዲኡ';

  @override
  String get playerNothingTitle => 'ዝጻወት ዘሎ የለን';

  @override
  String get playerNothingMessage =>
      'ካብ ቤተ-መዛግብትካ መዝሙር ኣጻውት፡ ወይ ኣብ ከባቢኻ ዝጻወት ዘሎ መዝሙር ንምርካብ ዜማ ክሰምዕ ግበሮ።';

  @override
  String get listenHistoryTitle => 'ታሪኽ';

  @override
  String get listenHistoryEmptyTitle => 'ገና መዝሙራት የለዉን';

  @override
  String get listenHistoryEmptyMessage =>
      'ምስማዕ ዘለለዮም መዝሙራት ኣብዚ ይርኣዩ። ኣብዚ ስልኪ ይጸንሑ።';

  @override
  String get listenHistoryClear => 'ንኹሉ ኣጽሪ';

  @override
  String get listenHistoryClearTitle => 'ታሪኽ ይጸረ?';

  @override
  String get listenHistoryClearMessage =>
      'ነፍሲ ወከፍ መዝሙር ካብ ታሪኽ ክእለ እዩ። መዝሙራት ኣብ ቤተ-መዛግብትካ ይጸንሑ።';

  @override
  String get listenHistoryRemove => 'ካብ ታሪኽ ኣልግስ';

  @override
  String listenHistoryAt(String date, String time) {
    return '$date፡ $time';
  }

  @override
  String get listenOpenInApp => 'ኣብ ዜማ ክፈት';

  @override
  String get listenAddThisSong => 'ነዚ መዝሙር ወስኽ';

  @override
  String get detectedWrongSong => 'ካልእ መዝሙር ድዩ?';

  @override
  String get detectedChooseTitle => 'ኣየናይ መዝሙር እዩ ዝጻወት ዘሎ?';

  @override
  String get settingsSectionOtherApps => 'ካልኦት መተግበሪታት';

  @override
  String get detectionSettingsTitle => 'ምልላይን ዝንሳፈፍ ግጥምን';

  @override
  String get detectionSectionPermissions => 'ፍቓዳት';

  @override
  String get detectionPermissionNotifications => 'ፍቓድ ምልክታ';

  @override
  String get detectionPermissionOverlay => 'ኣብ ልዕሊ ካልኦት መተግበሪታት ኣርኢ';

  @override
  String get detectionPermissionMicrophone => 'ማይክሮፎን';

  @override
  String get detectionPermissionAllowed => 'ተፈቒዱ';

  @override
  String get detectionPermissionFix => 'ኣዐርይ';

  @override
  String get detectionSectionDetection => 'ምልላይ';

  @override
  String get detectionEnabled => 'ኣብ ካልኦት መተግበሪታት ዘለዉ መዝሙራት ኣለሊ';

  @override
  String get detectionShowAs => 'ግጥሚ ከምዚ ኣርኢ';

  @override
  String get detectionShowBubble => 'ንእሽቶ ኳዕሶ';

  @override
  String get detectionShowBar => 'ባር ግጥሚ';

  @override
  String get detectionSectionAppearance => 'ዝንሳፈፍ ግጥሚ';

  @override
  String get detectionSectionMatching => 'ምዝማድ';

  @override
  String get detectionClearMatches => 'ዝተዘከሩ ምዝማዳት ኣጽሪ';

  @override
  String get detectionClearMatchesTitle => 'ዝተዘከሩ ምዝማዳት ይጸረዩ?';

  @override
  String get detectionClearMatchesMessage =>
      'ንቪድዮታት ዝሃብካዮም መልስታትን ለውጥታት ሰዓትን ይርስዑ፡ ስለዚ ዜማ ደጊሙ ክሓትት ይኽእል እዩ።';

  @override
  String get detectionSectionIdentification => 'ምልላይ';

  @override
  String get detectionClearListenHistory => 'ታሪኽ ምስማዕ ኣጽሪ';

  @override
  String get detectionClearListenHistoryTitle => 'ታሪኽ ምስማዕ ይጸረ?';

  @override
  String get detectionClearListenHistoryMessage =>
      'ብምስማዕ ዘለለኻዮም መዝሙራት ካብ ታሪኽ ይእለዩ።';

  @override
  String get detectionClear => 'ኣጽሪ';

  @override
  String get detectionPrivacy =>
      'ዜማ ኣብዞም መተግበሪታት ዝጻወት ዘሎ ኣርእስትን ቦታን ጥራይ እዩ ዘንብብ። ብድምጺ ክልለ ከሎ፡ ካብ ስልክኻ ዝወጽእ ኣሰር ድምጺ ጥራይ እዩ፡ እቲ ቅዳሕ ፈጺሙ ኣይወጽእን።';

  @override
  String get detectionBackground => 'ድሕረ ባይታ';

  @override
  String detectionBackgroundNumber(int number) {
    return 'ድሕረ ባይታ $number';
  }

  @override
  String get detectionView => 'ዝተዘርግሐ ግጥሚ';

  @override
  String get detectionViewFocus => 'ሓደ ዓቢ መስመር';

  @override
  String get detectionViewList => 'ኩሉ መስመራት';

  @override
  String get detectionPreviewLine => 'ዝዝመር ዘሎ መስመር';

  @override
  String get detectionPreviewNext => 'ዝቕጽል መስመር';

  @override
  String get onboardingWelcomeTitle => 'ናብ ዜማ ብደሓን መጻእኩም';

  @override
  String get onboardingWelcomeMessage =>
      'መዝሙርን ኣብ ስልክኻ ዘሎ ሙዚቃን፡ ምስ ግጥሚ። ቋንቋኻ ምረጽ።';

  @override
  String get onboardingHowTitle => 'ከመይ ከምዝሰርሕ';

  @override
  String get onboardingHowMessage => 'ዜማ ንዓኻ ዝገብሮም ሰለስተ ነገራት።';

  @override
  String get onboardingStepPlay => 'ኣብ ስልክኻ ዘለዉ መዝሙራት ኣጻውት';

  @override
  String get onboardingStepLyrics => 'ግጥምታቱ ክዝመሩ ከለዉ ተኸታተል';

  @override
  String get onboardingStepOtherApps =>
      'ኣብ YouTube ወይ Telegram መዝሙር ትጻወት ኣለኻ? ዜማ ግጥሙ ኣብ ላዕሊ የንሳፍፍ';

  @override
  String get onboardingStepListen => 'ኣብ ከባቢኻ መዝሙር ሰሚዕካ? ንምርካቡ ስማዕ ጠውቕ';

  @override
  String get onboardingPermissionsTitle => 'ፍቓድ ሃብ';

  @override
  String get onboardingPermissionsMessage =>
      'ነፍሲ ወከፎም ሓደ ክፋል ዜማ ይወልዑ። ጸኒሕካ ኣብ ቅጥዕታት ክትቅይሮም ትኽእል ኢኻ።';

  @override
  String get onboardingPermissionMusic => 'ፋይላት ሙዚቃ';

  @override
  String get onboardingPrivacy =>
      'ዜማ ናይ ድምጺ ፋይላትካ ዘንብብ ንምጽዋቶም ጥራይ እዩ። መዝሙር ብድምጺ ከተለሊ ከለኻ፡ ካብ ስልክኻ ዝወጽእ ኣሰር ድምጺ ጥራይ እዩ።';

  @override
  String get onboardingNext => 'ዝቕጽል';

  @override
  String get onboardingSkip => 'ዝለል';

  @override
  String get onboardingContinue => 'ቀጽል';

  @override
  String get onboardingSkipForNow => 'ንሕጂ ዝለል';

  @override
  String get detectionShowOnTap => 'ምስ ጠወቕኩ ጥራይ';

  @override
  String get homeNowDetected => 'ሕጂ ዝተረኽበ';

  @override
  String get homeShowFloating => 'ዝንሳፈፍ ግጥሚ ኣርኢ';

  @override
  String get homeOpenLyrics => 'ግጥሚ ክፈት';

  @override
  String homeDetectedAsk(String title) {
    return 'እዚ $title ድዩ?';
  }

  @override
  String get homeDetectedYes => 'እወ';

  @override
  String get homeDetectedChoose => 'ካልእ ምረጽ';

  @override
  String detectedLyricsFrom(String app) {
    return 'ን$app ኣብ ምስዓብ';
  }

  @override
  String detectedLyricsStopped(String app) {
    return '$app ምጽዋት ኣቋሪጹ';
  }

  @override
  String get detectionPermissionBattery => 'ኣብ ድሕረ-ባይታ ስራሕ';

  @override
  String get detectionSectionBackground => 'ምልላይ ከምዝሰርሕ ግበር';

  @override
  String get detectionBatterySteps => 'ስጉምትታት መቆጠቢ ባትሪ';

  @override
  String get detectionBatteryTitle => 'ዜማ ከምዝሰርሕ ግበር';

  @override
  String get detectionBatteryIntro =>
      'ገለ ስልክታት ባትሪ ንምቑጣብ ኣብ ድሕረ-ባይታ ዘለዉ መተግበሪታት የቋርጽዎም እዮም፡ ሽዑ ዜማ ኣብ ካልኦት መተግበሪታት ዘለዉ መዝሙራት ይሓልፍዎ። ኣብ ስልክኻ፦';

  @override
  String get detectionBatteryOpen => 'ቅጥዕታት ክፈት';

  @override
  String get detectionBatteryXiaomi =>
      'ንዜማ Autostart ወልዕ፡ ድሕሪኡ ኣብ Battery saver ንNo restrictions ምረጽ።';

  @override
  String get detectionBatterySamsung =>
      'ኣብ Battery ንBackground usage limits ክፈት እሞ ንዜማ ናብ Never sleeping apps ወስኾ።';

  @override
  String get detectionBatteryHuawei =>
      'ኣብ App launch ንዜማ Manage automatically ኣጥፍእ እሞ ሰለስቲኦም ኣማራጺታት ፍቐድ።';

  @override
  String get detectionBatteryOppo =>
      'ዜማ ባዕሉ ክጅምር ፍቐድ፡ ኣብ Battery እውን ናይ ድሕረ-ባይታ ምንቅስቓስ ፍቐድ።';

  @override
  String get detectionBatteryVivo =>
      'ንዜማ Autostart ወልዕ እሞ ልዑል ኣጠቓቕማ ሓይሊ ድሕረ-ባይታ ፍቐድ።';

  @override
  String get detectionBatteryOneplus =>
      'ዜማ ባዕሉ ክጅምር ፍቐድ፡ ኣብ Battery optimization እውን Don\'t optimize ምረጽ።';

  @override
  String get detectionBatteryTranssion =>
      'ኣብ Phone Master ንዜማ Auto-start ወልዕ እሞ ኣብ ናይ ቀረባ መተግበሪታት ንዜማ ዓጽዎ (lock)።';

  @override
  String get detectionBatteryOther =>
      'ኣጠቓቕማ ባትሪ ዜማ ናብ Unrestricted ግበሮ፡ ኣብ ድሕረ-ባይታ ክጅምር እውን ፍቐደሉ።';

  @override
  String get listenSavedTitle => 'ካብ መስመር ወጻኢ ኣለኻ';

  @override
  String get listenSavedMessage =>
      'ዜማ ነቲ ዝሰምዖ ዓቂብዎ ኣሎ፡ ኣብ መስመር ምስ ተመለስካ ክደልዮ እዩ። እቲ መዝሙር ኣብ ታሪኽ ክርአ እዩ።';

  @override
  String get shareFingerprintsTitle => 'ካልኦት መዝሙራት ከለልዩ ትሕግዝ?';

  @override
  String get shareFingerprintsMessage =>
      'ዜማ ናይቶም ኣብ ቤተ-መዛግብትካ ዘለዉ መዝሙራት ንእሽቶ ኣሰር ድምጺ ናብቲ መዝገብ ክሰድድ ይኽእል እዩ፡ ስለዚ ናይ ካልኦት ሰባት ተመሳሰልቲ መዝሙራት ስሞም ብጽቡቕ እንተዘይተጻሕፈ እውን ግጥሞም ይረኽቡ። ካብ ስልክኻ ዝወጽእ ኣሰር ድምጺ ጥራይ እዩ፡ እቲ ድምጺ ፈጺሙ ኣይወጽእን። ነዚ ኣብ ቅጥዕታት ክትቅይሮ ትኽእል ኢኻ።';

  @override
  String get shareFingerprintsYes => 'ኣካፍል';

  @override
  String get shareFingerprintsNo => 'ሕጂ ኣይኮነን';

  @override
  String get detectionShareFingerprints => 'ኣሰር ድምጺ መዝሙራተይ ኣካፍል';

  @override
  String get reviewQueueFingerprints => 'ካብ ቤተ-መዛግብቲ ዝመጹ ኣሰራት ድምጺ';

  @override
  String reviewFingerprintDetail(
    int phones,
    String fileLength,
    String recordingLength,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      phones,
      locale: localeName,
      other: '$phones ስልክታት',
      one: '1 ስልኪ',
    );
    return '$_temp0 · ፋይል $fileLength፡ ቅዳሕ $recordingLength';
  }

  @override
  String get reviewFingerprintPublish => 'ኣሰር ድምጺ ኣሕትም';

  @override
  String get reviewFingerprintDrop => 'ኣሰር ድምጺ ደርቢ';

  @override
  String get reviewFingerprintFailed =>
      'ነዚ ምዕቃብ ኣይተኻእለን። ምትእስሳርካ ኣረጋግጽ እሞ ደጊምካ ፈትን።';

  @override
  String get detectionOfflineIndex => 'ብዘይ ኢንተርኔት ዝልለዩ መዝሙራት';

  @override
  String get detectionOfflineIndexNote =>
      'ምስማዕ ብዘይ ኢንተርኔት ክረኽቦም ኣብዚ ስልኪ ዝዕቀቡ ኣሰራት ድምጺ ናይ መዝገብ መዝሙራት። ናይ ቤተ-መዛግብትካ መዝሙራት ቅድሚት ይመጹ፡ ድሕሪኡ ብብዝሒ ዝተለለዩ። ብ Wi-Fi ይሕደስ።';

  @override
  String get detectionOfflineLibraryOnly => 'ናይ ቤተ-መዛግብተይ መዝሙራት ጥራይ';

  @override
  String detectionOfflineMegabytes(int megabytes) {
    return 'ክሳብ $megabytes MB';
  }

  @override
  String detectionOfflineCoverage(int songs, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      songs,
      locale: localeName,
      other: '$songs መዝሙራት · $size',
      one: '1 መዝሙር · $size',
      zero: 'ገና የለን',
    );
    return '$_temp0';
  }

  @override
  String get editorHint => 'ግጥሚ ኣብዚ ጽሓፍ ወይ ለጥፍ።\n\nኣብ መንጎ ክፍልታት ባዶ መስመር ግደፍ።';

  @override
  String get editorSyncLine => 'ነዚ መስመር ኣተኣሳስር';

  @override
  String get editorSyncBack => 'ናብ ዝሓለፈ መስመር';

  @override
  String get editorSyncStart =>
      'መዝሙር ኣጻውት፤ ነፍሲ ወከፍ መስመር ክጅምር ከሎ ናብ ታሕቲ ዘመልከተ ምልክት ጠውቕ።';

  @override
  String get editorSyncDone =>
      'ኩሎም መስመራት ተተኣሳሲሮም። መስመር ንምንቅስቓስ − ከምኡውን + ተጠቐም፣ ወይ ካብኡ ንምጽዋት ግዜኡ ጠውቕ።';

  @override
  String get editorPlayLine => 'ካብዚ መስመር ጀሚርካ ኣጻውት';

  @override
  String get playerSyncInvite => 'ምስ ሙዚቃ ብሓባር ንኽኸዱ እዞም ግጥምታት ኣተኣሳስር።';

  @override
  String get playerSyncAction => 'ግጥሚ ኣተኣሳስር';

  @override
  String get editorSavedDraft => 'ከም ንድፊ ተዓቂቡ። ኣብ ዝኾነ ግዜ ካብ ዝኣረፍካሉ ቀጽል።';

  @override
  String get draftResumeTitle => 'ንድፍኻ ክትቅጽሎ ዲኻ?';

  @override
  String get draftResumeBody =>
      'ኣብዚ መዝሙር ቅድሚ ሕጂ ጀሚርካ ኔርካ። ካብ ዝኣረፍካሉ ቀጽል፣ ወይ ነቲ ንድፊ ደምሲስካ ከም ብሓድሽ ጀምር።';

  @override
  String get draftResumeContinue => 'ቀጽል';

  @override
  String get draftResumeStartOver => 'ከም ብሓድሽ ጀምር';

  @override
  String get editorLeaveTitle => 'ነዚ ንድፊ ክትዕቅቦ ዲኻ?';

  @override
  String get editorLeaveKeep => 'ንድፊ ዓቅብ';

  @override
  String get contributeFieldGenre => 'ዓይነት (ኣማራጺ)';

  @override
  String get contributeFieldYear => 'ዓመት (ኣማራጺ)';

  @override
  String get contributeYearInvalid => 'ከም 2004 ዝኣመሰለ ዓመት ኣእቱ።';

  @override
  String get fileTagsTitle => 'ፋይል ሙዚቃ';

  @override
  String get fileTagsNote =>
      'ኣማራጺ፦ ካልኦት ኣፕታት ሙዚቃ\'ውን ምእንቲ ከርእይዎ፡ እዚ ሓበሬታ ኣብቲ ኣብዚ ስልኪ ዘሎ ፋይል መዝሙር\'ውን ጸሓፍ። ኣንድሮይድ ቅድም ይሓተካ።';

  @override
  String get fileTagsAlbumArtist => 'ስነ-ጥበበኛ ኣልበም';

  @override
  String get fileTagsYear => 'ዓመት';

  @override
  String get fileTagsGenre => 'ዓይነት';

  @override
  String get fileTagsTrack => 'ቁ. ትራክ';

  @override
  String get fileTagsDisc => 'ቁ. ዲስክ';

  @override
  String get fileTagsSave => 'ኣብ ፋይል ሙዚቃ ዓቅብ';

  @override
  String get fileTagsSaved => 'ኣብ ፋይል ሙዚቃ ተዓቂቡ።';

  @override
  String get fileTagsDenied => 'ፋይል ሙዚቃ ኣይተቐየረን።';

  @override
  String get fileTagsFailed => 'ነዚ ፋይል ሙዚቃ ክቕይሮ ኣይተኻእለን።';

  @override
  String get playerMenuBackground => 'ድሕሪት';

  @override
  String get playerMenuMore => 'ተወሳኺ';

  @override
  String get playerBackgroundCover => 'ሽፋን መዝሙር';

  @override
  String playerBackgroundColor(int number) {
    return 'ሕብሪ $number';
  }

  @override
  String get lyricsNotSent => 'ገና ኣይተላእከን';

  @override
  String get lyricsSendAction => 'ግጥምታት ስደድ';

  @override
  String get contributionKindTranslation => 'ትርጉም';

  @override
  String get lyricsTranslate => 'ግጥሚ ተርጉም';

  @override
  String get lyricsTranslation => 'ትርጉም';

  @override
  String get lyricsTranslationOff => 'ጠፊኡ';

  @override
  String get translateLanguageTitle => 'ናብ ተርጉም';

  @override
  String get translateLanguageSearch => 'ቋንቋታት ድለ';

  @override
  String get translateLanguageNoMatch => 'ዝሰማማዕ ቋንቋ የለን';

  @override
  String get translateLanguageSuggested => 'ዝተመኽሩ';

  @override
  String get translateLanguageAll => 'ኩሎም ቋንቋታት';

  @override
  String get translateLineHint => 'ትርጉም';

  @override
  String get translateNothingYet => 'መጀመርታ እንተወሓደ ሓደ መስመር ተርጉም';

  @override
  String reviewTranslationInto(String language) {
    return 'ናብ $language';
  }

  @override
  String get reviewCheckTranslation => 'ትርጉም ነፍሲ ወከፍ መስመር ዝብሎ ይገልጽ';

  @override
  String translateProgress(int done, int total) {
    return 'ካብ $total መስመራት $done ተተርጒሞም';
  }

  @override
  String get translateInto => 'ናብ ተርጉም';

  @override
  String get lyricsTranslationNoneYet => 'እዚ መዝሙር ክሳብ ሕጂ ትርጉም የብሉን።';

  @override
  String get lyricsTranslateAnother => 'ናብ ካልእ ቋንቋ ተርጉም';

  @override
  String get translateLanguageStarted => 'ኣብዚ ንድፊ';

  @override
  String get translateSendTitle => 'ኣየኖት ትርጉማት ክልኣኽ?';

  @override
  String get translateSendBody => 'ነፍሲ ወከፍ ቋንቋ በበይኑ ይግምገም።';

  @override
  String get songDelete => 'ደምስስ';

  @override
  String get songDeleteTitle => 'ካብ ስልክኻ ይደምሰስ?';

  @override
  String songDeleteMessage(String title) {
    return '“$title” ካብዚ ስልኪ ክድምሰስ እዩ። እዚ ክምለስ ኣይክእልን እዩ።';
  }

  @override
  String songDeleteManyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ደርፍታት',
      one: '1 ደርፊ',
    );
    return '$_temp0 ካብዚ ስልኪ ክድምሰሱ እዮም። እዚ ክምለስ ኣይክእልን እዩ።';
  }

  @override
  String get songDeleteFailed => 'ነቲ ፋይል ምድምሳስ ኣይተኻእለን።';

  @override
  String get libraryTabGenres => 'ዓይነታት';

  @override
  String get unknownGenre => 'ዘይፍለጥ ዓይነት';

  @override
  String genreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ዓይነታት',
      one: '1 ዓይነት',
    );
    return '$_temp0';
  }

  @override
  String get genresEmptyTitle => 'ገና ዓይነት የለን';

  @override
  String get genresEmptyMessage => 'ደርፍታት ብዓይነት ኣብ ፋይሎም ዝተዓቀበ ኣብዚ ይርኣዩ።';

  @override
  String get genreGoneTitle => 'እቲ ዓይነት ኣይተረኽበን';

  @override
  String get genreGoneMessage => 'ካብ ደርፍታትካ እዚ ዓይነት ዘለዎ የለን።';

  @override
  String get contributeSendLive => 'ከም ዝለኣኽካዮ ብቕጽበት ይሕተም።';

  @override
  String contributeSendWaiting(int days) {
    return 'ሓደ ሰብ ጸገም እንተዘይረኺቡሉ ኣብ $days መዓልታት ይሕተም።';
  }

  @override
  String get contributeSendReviewer => 'እዚ ክፋል ተዓጽዩ ስለዘሎ ገምጋሚ ቅድም ለውጥኻ ይርኢ።';

  @override
  String get myContributionsUndone => 'ዝተመልሰ';

  @override
  String myContributionsGoesLive(String date) {
    return '$date ይሕተም';
  }

  @override
  String get myContributionsReviewerLocked => 'ገምጋሚ ቅድም ይርእዮ፦ መዝሙር ተዓጽዩ ኣሎ።';

  @override
  String get myContributionsReviewerStale =>
      'ገምጋሚ ቅድም ይርእዮ፦ ካብ ዝጀመርካ መዝሙር ተቐይሩ።';

  @override
  String get myContributionsReviewerDuplicate =>
      'ገምጋሚ ቅድም ይርእዮ፦ መዝሙር ቅድሚ ሕጂ ኣብ ዜማ ክህሉ ይኽእል።';

  @override
  String get myContributionsReviewerObjection =>
      'ገምጋሚ ቅድም ይርእዮ፦ ሓደ ሰብ ጸገም ረኺቡሉ።';

  @override
  String get myContributionsUndo => 'ምለስ';

  @override
  String get myContributionsUndoTitle => 'እዚ ለውጢ ክምለስ?';

  @override
  String get myContributionsUndoBody => 'መዝሙር ናብ ዝነበሮ ክምለስ እዩ።';

  @override
  String get myContributionsUndoFailed => 'ክምለስ ኣይከኣለን፦ መዝሙር ድሕሪኡ ተቐይሩ።';

  @override
  String contributionUndoneMessage(String title) {
    return '“$title” ተመሊሱ።';
  }

  @override
  String get profileLevelNew => 'ሓድሽ ኣበርካቲ';

  @override
  String get profileLevelTrusted => 'እሙን ኣበርካቲ';

  @override
  String get profileLevelReviewer => 'ገምጋሚ';

  @override
  String get profileLevelAdmin => 'ኣመሓዳሪ';

  @override
  String profilePoints(int count) {
    return '$count ነጥብታት';
  }

  @override
  String get profileToTrusted => 'እሙን ንምዃን፡ ለውጥታትካ ብቕጽበት ምእንቲ ክሕተሙ፦';

  @override
  String profileToTrustedPoints(int count) {
    return 'ተወሳኺ $count ነጥብታት';
  }

  @override
  String profileToTrustedAccepted(int count) {
    return 'ተወሳኺ $count ዝተሓትሙ ኣበርክቶታት';
  }

  @override
  String get profileToTrustedUndone => 'ውሑዳት ዝተነጽጉ ወይ ዝተመልሱ ኣበርክቶታት';

  @override
  String get pointsTitle => 'ነጥብታት';

  @override
  String get pointsEmpty => 'ክሳብ ሕጂ ነጥቢ የለን። ኣበርክቶታትካ ምስ ተሓትሙ ነጥቢ ትረክብ።';

  @override
  String get pointsNewLyrics => 'ሓድሽ ግጥሚ';

  @override
  String get pointsSync => 'ምትእስሳር';

  @override
  String get pointsTranslation => 'ትርጉም';

  @override
  String get pointsCorrection => 'መአረምታ';

  @override
  String get pointsRecording => 'ቅዳሕ';

  @override
  String get pointsUndone => 'ዝተመልሰ';

  @override
  String get pointsRejected => 'ዝተነጽገ';

  @override
  String get pointsReport => 'ዝተረጋገጸ ጸብጻብ';

  @override
  String get wantedTitle => 'ዝድለዩ';

  @override
  String get wantedHint => 'ሰማዕቲ ሓገዝ ዝደልዩሎም መዛሙር።';

  @override
  String get wantedNeedsLyrics => 'ኣብ ስልክኻ፡ ግጥሚ ገና የብሉን';

  @override
  String get wantedSync => 'ምትእስሳር የድልዮ';

  @override
  String get wantedResync => 'ግጥሚ ተቐይሩ፦ ሓድሽ ምትእስሳር የድልዮ';

  @override
  String get wantedReported => 'ተመልኪቱ፦ መአረምታ የድልዮ';

  @override
  String get wantedTranslation => 'ትርጉም የድልዮ';

  @override
  String get reportReasonWrongTranslation => 'ጌጋ ትርጉም';

  @override
  String get reviewWaitingTitle => 'ንምሕታም ኣብ ምጽባይ';

  @override
  String get reviewWaitingEmpty => 'ዝጽበ የለን።';

  @override
  String get reviewObject => 'ተቓወም';

  @override
  String get reviewObjectTitle => 'እንታይ ጌጋ ኣለዎ?';

  @override
  String get reviewObjected => 'ናብ ገምጋሚ ተላኢኹ።';

  @override
  String get creditsTitle => 'ተሳተፍቲ';

  @override
  String get creditsTooltip => 'ነዚ ግጥምታት ዘዳለዉ';

  @override
  String get creditsVerified => 'ዝተረጋገጹ ግጥምታት';

  @override
  String get creditsVerifiedNote => 'ተወዲኡ ተረጋጊጹ። ለውጥታት ቅድም ናብ ገምጋሚ ይኸዱ።';

  @override
  String get creditsLyrics => 'ግጥሚ';

  @override
  String get creditsSync => 'ምስማዕ';

  @override
  String creditsTranslation(String language) {
    return 'ትርጉም · $language';
  }

  @override
  String get contributeYoutubeSyncNote =>
      'ቀጺሉ እቲ ቪድዮ ኣብ ናይ YouTube መጻወቲ ይጻወት፡ ነቲ መስመራት ምስ ሰዓት ከተተኣሳስሮ ትኽእል። ብምጥቃምካ ብውዕል ኣገልግሎት YouTube ትሰማማዕ።';

  @override
  String get youtubeTerms => 'ውዕል YouTube';

  @override
  String get googlePrivacy => 'ፖሊሲ ብሕትውና Google';

  @override
  String get contributeVideoOffline => 'እቲ ቪድዮ ክጽዓን ኣይከኣለን። ርክብካ ኣረጋግጽ።';

  @override
  String get contributeVideoNotFound =>
      'YouTube ነዚ ቪድዮ ክረኽቦ ኣይከኣለን። ብሕታዊ ወይ ዝተደምሰሰ ክኸውን ይኽእል።';

  @override
  String get contributeVideoNotEmbeddable =>
      'ዋና እዚ ቪድዮ ኣብ YouTube ጥራይ ክጻወት ይፈቅድ።';

  @override
  String get contributeVideoProblem => 'እዚ ቪድዮ ኣብዚ ክጻወት ኣይክእልን።';

  @override
  String get tapSyncUseApp => 'መተግበሪ YouTube ተጠቐም';

  @override
  String get tapSyncMessage =>
      'እቲ ቪድዮ ኣብ መተግበሪ YouTube ይኽፈት፡ ኣብ ታሕቲ ንእሽቶ መስኮት ዜማ ይርአ። ነፍሲ ወከፍ መስመር ክጅምር ከሎ ነቲ መልጎም ጠውቕ። ዜማ ኣርእስትን ዝበጽሖ ሰዓትን ናይቲ ቪድዮ ጥራይ የንብብ፡ ኣብዚ ስልኪ። ምስ ወዳእካ ናብ ዜማ ተመለስ።';

  @override
  String get tapSyncNeedsAccess =>
      'እዚ ነቲ ቪድዮ ኣበይ ከም ዝበጽሐ ንምርኣይ ፍቓድ ምልክታ፡ ነቲ መስኮት ንምርኣይ ድማ ኣብ ልዕሊ ካልኦት መተግበሪታት ምርኣይ የድልዮ። ክልቲኡ ፍቐድ፡ ድሕሪኡ ደጊምካ ፈትን።';

  @override
  String get tapSyncStart => 'YouTube ክፈት';

  @override
  String get tapSyncWaiting => 'ነቲ ቪድዮ ኣብ YouTube ኣጻውቶ';

  @override
  String get tapSyncUseVideo => 'ካልእ ቪድዮ? እቲ ቅኑዕ እንተኾይኑ ጠውቕ';

  @override
  String get tapSyncDone => 'ተወዲኡ። ናብ ዜማ ተመለስ';

  @override
  String get tapSyncClose => 'ምትእስሳር ኣቋርጽ';

  @override
  String get homeDetectedUnknown => 'ዜማ ንዚ ክሳብ ሕጂ ግጥሚ የብሉን።';

  @override
  String get homeDetectedFind => 'ነቲ መዝሙር ድለ';

  @override
  String get homeFloatingOffTitle => 'ዝንሳፈፍ ግጥሚ ጠፊኡ ኣሎ';

  @override
  String get homeFloatingOffBody =>
      'ግጥምታት ኣብ YouTube ን Telegram ን ንምርኣይ ዜማ ክልተ ፍቓዳት የድልዮ።';

  @override
  String get homeFloatingOffSetUp => 'ኣዳሉ';

  @override
  String get actionNotNow => 'ሕጂ ኣይኮነን';

  @override
  String get actionContinue => 'ቀጽል';

  @override
  String get notificationAccessMessage =>
      'ዜማ ፍቓድ ምልክታ ዝጥቀመሉ YouTube፡ YouTube Music ወይ Telegram ኣየናይ መዝሙር ይጻወት ከም ዘሎን ዝበጽሖ ሰዓትን ንምርኣይ እዩ፡ ዜማ ዕጹው ኣብ ዝኾነሉ እዋን እውን፡ ነቲ ግጥሚ ንምርኣይ። እዚ ኣብ ስልክኻ ይተርፍ። ዜማ ጽሑፍ ምልክታታትካ ፈጺሙ ኣየንብብን። ኣብ ዝኾነ እዋን ከተጥፍኦ ትኽእል።';
}
