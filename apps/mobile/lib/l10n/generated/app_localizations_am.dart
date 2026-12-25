// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appTitle => 'ዜማ';

  @override
  String get navHome => 'ዋና ገጽ';

  @override
  String get navSearch => 'ፍለጋ';

  @override
  String get navLibrary => 'ቤተ መዛግብት';

  @override
  String get navContribute => 'አስተዋጽኦ';

  @override
  String get homeSettingsTooltip => 'ቅንብሮች';

  @override
  String get comingSoonTitle => 'በቅርቡ ይመጣል';

  @override
  String get homeSearchTooltip => 'ፍለጋ';

  @override
  String get homeShuffleAll => 'ሁሉንም በውዝ';

  @override
  String get homeContinueListening => 'ማዳመጥ ይቀጥሉ';

  @override
  String homeResumeFrom(String position) {
    return 'ከ $position ይቀጥሉ';
  }

  @override
  String get homeResume => 'ቀጥል';

  @override
  String get homeRecentlyPlayed => 'በቅርብ የተጫወቱ';

  @override
  String get homeYourPlaylists => 'የእርስዎ አጫዋች ዝርዝሮች';

  @override
  String get homeSeeAll => 'ሁሉንም ይመልከቱ';

  @override
  String get searchScopeAll => 'ሁሉም';

  @override
  String get searchScopeSongs => 'መዝሙሮች';

  @override
  String get searchScopeArtists => 'ዘማሪያን';

  @override
  String get searchScopeAlbums => 'አልበሞች';

  @override
  String get searchSeeAll => 'ሁሉንም ይመልከቱ';

  @override
  String get searchRecentHeading => 'የቅርብ ጊዜ ፍለጋዎች';

  @override
  String get searchClearRecent => 'ሁሉንም አጽዳ';

  @override
  String searchRemoveRecent(String query) {
    return '$queryን አስወግድ';
  }

  @override
  String get searchHintTitle => 'መዝሙር ይፈልጉ';

  @override
  String get searchHintMessage =>
      'በርዕስ፣ በዘማሪ ወይም በአልበም ይፈልጉ። ማንኛውም የቁልፍ ሰሌዳ ይሰራል፦ “kidist” “ቅድስት”ን ያገኛል።';

  @override
  String get libraryAccessTitle => 'በስልክዎ ላይ ያለውን ሙዚቃ ያጫውቱ';

  @override
  String get libraryAccessMessage =>
      'ዜማ የድምጽ ፋይሎችዎን ለመዘርዘር እና ለማጫወት ፈቃድ ይፈልጋል። የሚያነበው የድምጽ ፋይሎችን ብቻ ነው፣ ሌላ ምንም ነገር አያነብም።';

  @override
  String get libraryAccessAllow => 'ፍቀድ';

  @override
  String get libraryAccessNotNow => 'አሁን አይደለም';

  @override
  String get libraryAccessDeniedTitle => 'የሙዚቃ መዳረሻ ጠፍቷል';

  @override
  String get libraryAccessDeniedMessage =>
      'ሙዚቃዎን ለማየት እና ለማጫወት የድምጽ ፋይሎች መዳረሻን ይፍቀዱ።';

  @override
  String get libraryAccessGrant => 'መዳረሻ ስጥ';

  @override
  String get libraryAccessSettingsMessage =>
      'በስልክዎ ቅንብሮች ውስጥ ለዜማ የሙዚቃ እና የድምጽ መዳረሻን ያብሩ።';

  @override
  String get libraryAccessOpenSettings => 'ቅንብሮችን ክፈት';

  @override
  String get libraryUnsupportedTitle => 'በ iOS ላይ ገና አይገኝም';

  @override
  String get libraryUnsupportedMessage =>
      'በስልክዎ ላይ ያለውን ሙዚቃ ማጫወት በሚቀጥለው ስሪት ወደ iPhone ይመጣል።';

  @override
  String get libraryScanning => 'በስልክዎ ላይ ሙዚቃ በመፈለግ ላይ…';

  @override
  String get libraryScanFailedTitle => 'ሙዚቃዎን ማንበብ አልተቻለም';

  @override
  String get libraryScanFailedMessage => 'የድምጽ ፋይሎችዎን በማንበብ ላይ ስህተት ተፈጥሯል።';

  @override
  String get libraryScanFailedSnack => 'ቤተ መዛግብትዎን ማዘመን አልተቻለም';

  @override
  String get libraryEmptyTitle => 'ምንም ሙዚቃ አልተገኘም';

  @override
  String get libraryEmptyMessage => 'በስልክዎ ላይ የተቀመጡ መዝሙሮች እዚህ ይታያሉ።';

  @override
  String get unknownArtist => 'ያልታወቀ ዘማሪ';

  @override
  String get unknownAlbum => 'ያልታወቀ አልበም';

  @override
  String get actionTryAgain => 'እንደገና ሞክር';

  @override
  String librarySongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙሮች',
      one: '1 መዝሙር',
    );
    return '$_temp0';
  }

  @override
  String get libraryTabTracks => 'መዝሙሮች';

  @override
  String get libraryTabFolders => 'አቃፊዎች';

  @override
  String get libraryTabAlbums => 'አልበሞች';

  @override
  String get libraryTabArtists => 'ዘማሪያን';

  @override
  String get libraryTabFavorites => 'ተወዳጆች';

  @override
  String get libraryTabPlaylists => 'አጫዋች ዝርዝሮች';

  @override
  String get librarySearchHint => 'መዝሙሮችን፣ ዘማሪያንን፣ አልበሞችን ፈልግ';

  @override
  String get libraryClearSearch => 'ፍለጋን አጽዳ';

  @override
  String get libraryNoResultsTitle => 'ምንም አልተገኘም';

  @override
  String get libraryNoResultsMessage => 'ሌላ ቃል ይሞክሩ ወይም አጻጻፉን ያረጋግጡ።';

  @override
  String get librarySortTooltip => 'ደርድር';

  @override
  String get sortTitle => 'ርዕስ';

  @override
  String get sortArtist => 'ዘማሪ';

  @override
  String get sortAlbum => 'አልበም';

  @override
  String get sortDateAdded => 'የተጨመረበት ቀን';

  @override
  String get sortDuration => 'ርዝመት';

  @override
  String get sortAscending => 'ከታች ወደ ላይ';

  @override
  String get sortDescending => 'ከላይ ወደ ታች';

  @override
  String get actionPlay => 'አጫውት';

  @override
  String get actionShuffle => 'በውዝ';

  @override
  String get playerPlay => 'አጫውት';

  @override
  String get playerPause => 'አቁም';

  @override
  String get playerNext => 'ቀጣይ';

  @override
  String get playerPrevious => 'ቀዳሚ';

  @override
  String get playerShuffleOn => 'በውዝ በርቷል';

  @override
  String get playerShuffleOff => 'በውዝ ጠፍቷል';

  @override
  String get playerRepeatOff => 'መድገም ጠፍቷል';

  @override
  String get playerRepeatAll => 'ሁሉንም ድገም';

  @override
  String get playerRepeatOne => 'አንዱን ድገም';

  @override
  String get playerClose => 'ዝጋ';

  @override
  String get playerNowPlaying => 'አሁን በመጫወት ላይ';

  @override
  String get playerOpen => 'አሁን በመጫወት ላይ ያለውን ክፈት';

  @override
  String get playerSeek => 'የመዝሙሩ ቦታ';

  @override
  String get playerNoLyricsInvite => 'እስካሁን ግጥም የለም።\nመጀመሪያ እርስዎ ያክሉት።';

  @override
  String get playerNoLyrics => 'ለዚህ መዝሙር ግጥም የለም';

  @override
  String get playerFindingLyrics => 'በመዝሙሩ ድምጽ ግጥም በመፈለግ ላይ…';

  @override
  String get playbackChannelName => 'ማጫወት';

  @override
  String playerUnplayable(String title) {
    return '$titleን ማጫወት አልተቻለም';
  }

  @override
  String playerMiniLabel(String title, String artist) {
    return '$title፣ $artist';
  }

  @override
  String playerTrackPosition(String position, String duration) {
    return '$position ከ $duration';
  }

  @override
  String get settingsTitle => 'ቅንብሮች';

  @override
  String get settingsSectionGeneral => 'አጠቃላይ';

  @override
  String get settingsSectionAbout => 'ስለ';

  @override
  String get settingsLanguage => 'ቋንቋ';

  @override
  String get settingsAppearance => 'ገጽታ';

  @override
  String get themeModeSystem => 'የስርዓቱ';

  @override
  String get themeModeLight => 'ብርሃን';

  @override
  String get themeModeDark => 'ጨለማ';

  @override
  String get paletteNavy => 'ሰማያዊ';

  @override
  String get paletteWine => 'ወይን';

  @override
  String get settingsVersion => 'ስሪት';

  @override
  String get settingsLicenses => 'የክፍት ምንጭ ፈቃዶች';

  @override
  String get settingsPrivacy => 'የግላዊነት ፖሊሲ';

  @override
  String get settingsTerms => 'የአጠቃቀም ደንቦች';

  @override
  String get settingsFeedback => 'አስተያየት ይላኩ';

  @override
  String get feedbackKindPrompt => 'ስለ ምንድን ነው?';

  @override
  String get feedbackKindProblem => 'የሆነ ችግር አለ';

  @override
  String get feedbackKindIdea => 'ሐሳብ';

  @override
  String get feedbackKindOther => 'ሌላ';

  @override
  String get feedbackMessage => 'መልዕክትዎ';

  @override
  String get feedbackContact => 'ለምላሽ ኢሜይል ወይም ስልክ (አማራጭ)';

  @override
  String get feedbackPrivacyNote =>
      'የመተግበሪያውን ስሪት፣ የስልኩን ስርዓት እና የመተግበሪያውን ቋንቋ አብረን እንልካለን። የይለፍ ቃል አያስገቡ።';

  @override
  String get feedbackCrash => 'የመጨረሻውን ብልሽት ዝርዝር አካትት';

  @override
  String get feedbackCrashNote => 'የስህተቱን ዓይነት እና በመተግበሪያው ውስጥ የተከሰተበትን ቦታ ብቻ።';

  @override
  String get feedbackCrashShow => 'ዝርዝሩን አሳይ';

  @override
  String get feedbackSend => 'ላክ';

  @override
  String get feedbackSent => 'እናመሰግናለን! አስተያየትዎ ደርሶናል።';

  @override
  String get feedbackOffline => 'ግንኙነት የለም። መልዕክትዎ እዚሁ አለ፤ እንደገና ይሞክሩ።';

  @override
  String get feedbackLimited => 'ለዛሬ ከፍተኛውን የአስተያየት መጠን ልከዋል። ነገ እንደገና ይሞክሩ።';

  @override
  String get feedbackFailed => 'አስተያየትዎን መላክ አልተቻለም። ቆይተው እንደገና ይሞክሩ።';

  @override
  String get errorNotFoundTitle => 'ገጹ አልተገኘም';

  @override
  String get errorNotFoundMessage => 'ይህ ገጽ የለም። ለመቀጠል ወደ ዋናው ገጽ ይመለሱ።';

  @override
  String get actionGoHome => 'ወደ ዋና ገጽ ሂድ';

  @override
  String get actionDone => 'ተጠናቋል';

  @override
  String get actionUndo => 'ቀልብስ';

  @override
  String get actionCancel => 'ይቅር';

  @override
  String get actionSave => 'አስቀምጥ';

  @override
  String get queueTitle => 'ወረፋ';

  @override
  String queueUpNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙሮች ቀጥሎ',
      one: '1 መዝሙር ቀጥሎ',
      zero: 'ቀጣይ ምንም የለም',
    );
    return '$_temp0';
  }

  @override
  String get queueClear => 'ወረፋን አጽዳ';

  @override
  String queueRemoved(String title) {
    return '\"$title\" ከወረፋ ተወግዷል';
  }

  @override
  String get queueRemove => 'ከወረፋ አስወግድ';

  @override
  String get queueReorder => 'ለመደርደር ይጎትቱ';

  @override
  String get sleepTitle => 'የእንቅልፍ ሰዓት ቆጣሪ';

  @override
  String sleepMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes ደቂቃዎች',
      one: '1 ደቂቃ',
    );
    return '$_temp0';
  }

  @override
  String get sleepEndOfSong => 'በአሁኑ መዝሙር መጨረሻ';

  @override
  String get sleepEndOfSongShort => 'የመዝሙሩ መጨረሻ';

  @override
  String get sleepCustom => 'ብጁ…';

  @override
  String get sleepCustomTitle => 'ብጁ የእንቅልፍ ሰዓት ቆጣሪ';

  @override
  String get sleepCustomLabel => 'ደቂቃዎች';

  @override
  String sleepCustomRange(int min, int max) {
    return 'ከ $min እስከ $max ደቂቃዎች ያስገቡ';
  }

  @override
  String sleepStopsIn(String time) {
    return 'በ $time ውስጥ ይቆማል';
  }

  @override
  String get sleepStopsAtEndOfSong => 'በዚህ መዝሙር መጨረሻ ላይ ይቆማል';

  @override
  String get sleepCancel => 'ቆጣሪውን ሰርዝ';

  @override
  String get folderPhone => 'ስልክ';

  @override
  String get folderSdCard => 'SD ካርድ';

  @override
  String get folderHide => 'አቃፊውን ደብቅ';

  @override
  String folderMenu(String name) {
    return 'ለ $name ተጨማሪ አማራጮች';
  }

  @override
  String folderHidden(String name) {
    return '\"$name\" ተደብቋል';
  }

  @override
  String get foldersEmptyTitle => 'አቃፊዎች የሉም';

  @override
  String get foldersEmptyMessage => 'በስልክዎ ላይ ሙዚቃ ያላቸው አቃፊዎች እዚህ ይታያሉ።';

  @override
  String get folderGoneTitle => 'አቃፊው አልተገኘም';

  @override
  String get folderGoneMessage =>
      'ይህ አቃፊ አሁን ሙዚቃ የለውም። ተደብቆ ወይም ባዶ ሆኖ ሊሆን ይችላል።';

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count አልበሞች',
      one: '1 አልበም',
    );
    return '$_temp0';
  }

  @override
  String get variousArtists => 'የተለያዩ ዘማሪያን';

  @override
  String get sortAlbumName => 'ስም';

  @override
  String get sortYear => 'ዓመት';

  @override
  String get albumsEmptyTitle => 'አልበሞች የሉም';

  @override
  String get albumsEmptyMessage => 'ከሙዚቃ ፋይሎችዎ የተገኙ አልበሞች እዚህ ይታያሉ።';

  @override
  String get albumGoneTitle => 'አልበሙ አልተገኘም';

  @override
  String get albumGoneMessage => 'ይህ አልበም ከአሁን በኋላ በቤተ መዛግብትዎ ውስጥ የለም።';

  @override
  String durationMinutes(int minutes) {
    return '$minutes ደቂቃ';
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
      other: '$count ዘማሪያን',
      one: '1 ዘማሪ',
    );
    return '$_temp0';
  }

  @override
  String get artistAlbums => 'አልበሞች';

  @override
  String get artistSongs => 'መዝሙሮች';

  @override
  String get artistsEmptyTitle => 'ዘማሪያን የሉም';

  @override
  String get artistsEmptyMessage => 'ከሙዚቃ ፋይሎችዎ የተገኙ ዘማሪያን እዚህ ይታያሉ።';

  @override
  String get artistGoneTitle => 'ዘማሪው አልተገኘም';

  @override
  String get artistGoneMessage => 'ይህ ዘማሪ ከአሁን በኋላ በቤተ መዛግብትዎ ውስጥ የለም።';

  @override
  String get actionCreate => 'ፍጠር';

  @override
  String get actionDelete => 'ሰርዝ';

  @override
  String songMenu(String title) {
    return 'ለ $title ተጨማሪ አማራጮች';
  }

  @override
  String get songPlayNext => 'ቀጥሎ አጫውት';

  @override
  String songPlayingNext(String title) {
    return '\"$title\" ቀጥሎ ይጫወታል';
  }

  @override
  String get songAddToQueue => 'ወደ ወረፋ ጨምር';

  @override
  String songAddedToQueue(String title) {
    return '\"$title\" ወደ ወረፋ ተጨምሯል';
  }

  @override
  String get songAddToPlaylist => 'ወደ አጫዋች ዝርዝር ጨምር';

  @override
  String get songFavorite => 'ወደ ተወዳጆች ጨምር';

  @override
  String get songUnfavorite => 'ከተወዳጆች አስወግድ';

  @override
  String songFavorited(String title) {
    return '\"$title\" ወደ ተወዳጆች ተጨምሯል';
  }

  @override
  String songUnfavorited(String title) {
    return '\"$title\" ከተወዳጆች ተወግዷል';
  }

  @override
  String get songMatchLyrics => 'ግጥም አዛምድ';

  @override
  String get songChangeLyrics => 'ግጥም ቀይር';

  @override
  String get songUnlinkLyrics => 'ግጥም አላቅቅ';

  @override
  String songLyricsLinked(String title) {
    return 'የ$title ግጥም በመታየት ላይ ነው';
  }

  @override
  String songLyricsUnlinked(String title) {
    return 'ለ$title ግጥም የለም';
  }

  @override
  String get songGoToAlbum => 'ወደ አልበም ሂድ';

  @override
  String get songGoToArtist => 'ወደ ዘማሪ ሂድ';

  @override
  String get songHide => 'መዝሙሩን ደብቅ';

  @override
  String songHidden(String title) {
    return '\"$title\" ተደብቋል';
  }

  @override
  String get songShare => 'አጋራ';

  @override
  String get songShareFailed => 'ለዚህ መዝሙር ማጋራትን መክፈት አልተቻለም';

  @override
  String get songShareLink => 'የግጥሙን አገናኝ አጋራ';

  @override
  String get songShareLinkFailed => 'ማጋራትን መክፈት አልተቻለም';

  @override
  String get songShareClip => 'ክሊፕ አጋራ';

  @override
  String get songShareCard => 'የግጥም ካርድ አጋራ';

  @override
  String get cardPreview => 'የምስሉ ቅድመ እይታ';

  @override
  String cardLinesHeading(int max) {
    return 'ስንኞች፣ እስከ $max';
  }

  @override
  String get cardShapeSquare => 'ካሬ';

  @override
  String get cardShapeTall => 'ረጅም';

  @override
  String get cardTextSize => 'የጽሑፍ መጠን';

  @override
  String get cardAlignLeft => 'ግራ';

  @override
  String get cardOwnText => 'የራስዎ ጽሑፍ';

  @override
  String get cardOwnTextHint => 'ሰላምታ፣ ስም ወይም የፈለጉትን ይጨምሩ';

  @override
  String get cardShowLink => 'ሊንኩን በካርዱ ላይ አሳይ';

  @override
  String get cardMovePhoto => 'ፎቶውን ለማንቀሳቀስ በቅድመ እይታው ላይ ይጎትቱት';

  @override
  String get cardPhotoFailed => 'ዜማ ይህን ፎቶ መጠቀም አይችልም። ሌላ ይሞክሩ።';

  @override
  String get cardSaved => 'በጋለሪዎ ተቀምጧል';

  @override
  String get cardSaveFailed => 'ምስሉን ማስቀመጥ አልተቻለም';

  @override
  String get clipTitle => 'ክሊፕ አጋራ';

  @override
  String get clipPreview => 'የቪዲዮው ቅድመ እይታ';

  @override
  String get clipPlay => 'ክሊፑን አጫውት';

  @override
  String get clipStop => 'አቁም';

  @override
  String get clipStartEarlier => 'አንድ ሰከንድ ቀደም ብለህ ጀምር';

  @override
  String get clipStartLater => 'አንድ ሰከንድ ዘግይተህ ጀምር';

  @override
  String get clipEndEarlier => 'አንድ ሰከንድ ቀደም ብለህ ጨርስ';

  @override
  String get clipEndLater => 'አንድ ሰከንድ ዘግይተህ ጨርስ';

  @override
  String get clipWithoutSong => 'ያለ መዝሙሩ';

  @override
  String get clipWithoutSongHint =>
      'ድምጽ አልባ፣ ግጥሞቹ በሰዓቱ የሚታዩ፣ ሙዚቃን ድምጽ ለሚያጠፉ መተግበሪያዎች።';

  @override
  String get clipLines => 'መስመሮች';

  @override
  String clipLinesHint(int max) {
    return 'እነዚህ ግጥሞች የተሰመሩ ስላልሆኑ የመረጧቸው መስመሮች እንደ አንድ ገጽ ይታያሉ። እስከ $max።';
  }

  @override
  String get clipTabClip => 'ክሊፕ';

  @override
  String get clipTabLook => 'ገጽታ';

  @override
  String get clipReplayMotion => 'የመስመሩን ለውጥ እንደገና አሳይ';

  @override
  String get clipLyricsStyle => 'ግጥም';

  @override
  String get clipStyleScroll => 'ተንሸራታች';

  @override
  String get clipStyleLine => 'አንድ መስመር';

  @override
  String get clipAnimation => 'እንቅስቃሴ';

  @override
  String get clipAnimationRise => 'መውጣት';

  @override
  String get clipAnimationFade => 'ማደብዘዝ';

  @override
  String get clipAnimationZoom => 'ማጉላት';

  @override
  String get clipAnimationOutIn => 'ወጥቶ መግባት';

  @override
  String get clipBackground => 'ዳራ';

  @override
  String get clipBackgroundSong => 'የመዝሙሩ ቀለሞች';

  @override
  String get clipBackgroundCover => 'የደበዘዘ ሽፋን';

  @override
  String get clipBackgroundPhoto => 'ፎቶ';

  @override
  String get clipBackgroundVideo => 'ቪዲዮ';

  @override
  String clipVideoStart(String time) {
    return 'ቪዲዮው ከ$time ይጀምራል';
  }

  @override
  String get clipVideoFailed => 'ዜማ ይህን ቪዲዮ መጠቀም አይችልም። ሌላ ይሞክሩ።';

  @override
  String get clipVideoStill =>
      'ይህ ስልክ ክሊፑን ሲሠራ ቪዲዮዎን ማጫወት ስላልቻለ፣ ክሊፑ የማይንቀሳቀስ ምስል አለው።';

  @override
  String get clipVideoSound => 'የቪዲዮው ድምጽ';

  @override
  String get clipVideoSoundMuted => 'ድምጹ ጠፍቷል';

  @override
  String get clipVideoSoundUnder => 'ከመዝሙሩ ሥር በዝግታ ይሰማል';

  @override
  String get clipVideoSoundOnly => 'የቪዲዮው ድምጽ ብቻ፣ ያለ መዝሙሩ';

  @override
  String get clipVideoNoSound => 'ይህ ቪዲዮ ድምጽ የለውም';

  @override
  String get clipVideoSoundFailed => 'ዜማ የቪዲዮውን ድምጽ በዚህ ክሊፕ ውስጥ መጠቀም አልቻለም።';

  @override
  String get clipBackgroundColor => 'ቀለም';

  @override
  String get clipBackgroundMixed => 'ድብልቅ ቀለሞች';

  @override
  String get clipMixBlend => 'ቅልቅል';

  @override
  String get clipMixGlow => 'ፍካት';

  @override
  String get clipMixWaves => 'ሞገድ';

  @override
  String clipColorNumber(int number) {
    return 'ቀለም $number';
  }

  @override
  String get clipDim => 'ግልጽነት';

  @override
  String clipDimPercent(int percent) {
    return '$percent%';
  }

  @override
  String get clipText => 'ጽሑፍ';

  @override
  String get clipTextSmall => 'ትንሽ';

  @override
  String get clipTextMedium => 'መካከለኛ';

  @override
  String get clipTextLarge => 'ትልቅ';

  @override
  String get clipTextTop => 'ላይ';

  @override
  String get clipTextCenter => 'መሃል';

  @override
  String get clipDragToMove => 'ወይም ግጥሞቹን በቅድመ እይታው ላይ በመጎተት የትም ያስቀምጡ';

  @override
  String get clipTextBottom => 'ታች';

  @override
  String clipTextColorNumber(int number) {
    return 'የጽሑፍ ቀለም $number';
  }

  @override
  String get clipTransliteration => 'የላቲን አጻጻፍ';

  @override
  String get clipDetails => 'የመዝሙር ዝርዝሮች';

  @override
  String get clipDetailTitle => 'ርዕስ';

  @override
  String get clipDetailArtist => 'ዘማሪ';

  @override
  String get clipDetailAlbum => 'አልበም';

  @override
  String clipEditName(String name) {
    return '$nameን አርትዕ';
  }

  @override
  String get clipPictures => 'ስዕሎች';

  @override
  String get clipAlbumPicture => 'የአልበም ስዕል';

  @override
  String get clipArtistPicture => 'የዘማሪ ስዕል';

  @override
  String get clipPictureCover => 'የሽፋን ስዕል';

  @override
  String get clipPictureNone => 'ምንም';

  @override
  String get clipPicturePhoto => 'የእርስዎ ፎቶ';

  @override
  String get clipPictureChoose => 'ፎቶ ይምረጡ';

  @override
  String get clipPictureClear => 'ፎቶውን አስወግድ';

  @override
  String get clipMark => 'የዜማ ምልክት';

  @override
  String get clipStart => 'መጀመሪያ';

  @override
  String get clipEnd => 'መጨረሻ';

  @override
  String get clipStartAt => 'ክሊፑ የሚጀምርበት ሰዓት';

  @override
  String get clipEndAt => 'ክሊፑ የሚያበቃበት ሰዓት';

  @override
  String get clipStartAtLine => 'ወይም ከአንድ መስመር ጀምር';

  @override
  String get clipEndAfterLine => 'ወይም ከአንድ መስመር በኋላ ጨርስ';

  @override
  String get clipMinutes => 'ደቂቃ';

  @override
  String get clipSeconds => 'ሰከንድ';

  @override
  String clipUseTime(String time) {
    return '$time ተጠቀም';
  }

  @override
  String clipLength(int seconds) {
    return 'ርዝመት፦ $seconds ሰ';
  }

  @override
  String clipLengthChoice(int seconds) {
    return '$seconds ሰ';
  }

  @override
  String get clipMake => 'ቪዲዮ ፍጠር';

  @override
  String clipMaking(int percent) {
    return 'ቪዲዮ በመፍጠር ላይ… $percent%';
  }

  @override
  String get clipFailed => 'ቪዲዮውን መፍጠር አልተቻለም። እንደገና ይሞክሩ።';

  @override
  String get clipShare => 'አጋራ';

  @override
  String get clipShareFailed => 'ማጋራትን መክፈት አልተቻለም';

  @override
  String get clipSave => 'አስቀምጥ';

  @override
  String get clipSaveFailed => 'ቪዲዮውን ማስቀመጥ አልተቻለም';

  @override
  String get clipCopyright =>
      'አንዳንድ መተግበሪያዎች የቅጂ መብት ያለው ሙዚቃ ያላቸውን ቪዲዮዎች ድምጽ ያጠፋሉ ወይም ያስወግዳሉ።';

  @override
  String get favoritesEmptyTitle => 'ገና ምንም ተወዳጆች የሉም';

  @override
  String get favoritesEmptyMessage =>
      'አሁን በመጫወት ላይ ያለውን ልብ ይንኩ፣ ወይም በመዝሙሩ ምናሌ ውስጥ \"ወደ ተወዳጆች ጨምር\"ን ይምረጡ።';

  @override
  String get playlistNew => 'አዲስ አጫዋች ዝርዝር';

  @override
  String get playlistCreate => 'አጫዋች ዝርዝር ፍጠር';

  @override
  String get playlistCreateHint =>
      'ለበዓል ቀን ወይም ለአገልግሎት የሚሆኑ መዝሙሮችን አንድ ላይ ያስቀምጡ';

  @override
  String get playlistRename => 'አጫዋች ዝርዝር እንደገና ሰይም';

  @override
  String get playlistName => 'ስም';

  @override
  String get playlistDescription => 'መግለጫ (አማራጭ)';

  @override
  String get playlistNameRequired => 'ስም ያስገቡ';

  @override
  String get playlistNameTaken => 'በዚህ ስም አጫዋች ዝርዝር አስቀድመው አለዎት';

  @override
  String playlistMenu(String name) {
    return 'ለ $name ተጨማሪ አማራጮች';
  }

  @override
  String get playlistDelete => 'አጫዋች ዝርዝር ሰርዝ';

  @override
  String get playlistDeleteTitle => 'አጫዋች ዝርዝሩ ይሰረዝ?';

  @override
  String playlistDeleteMessage(String name) {
    return '\"$name\" ይሰረዛል። መዝሙሮቹ በስልክዎ ላይ ይቆያሉ።';
  }

  @override
  String get playlistGoneTitle => 'አጫዋች ዝርዝሩ አልተገኘም';

  @override
  String get playlistGoneMessage => 'ይህ አጫዋች ዝርዝር ተሰርዟል።';

  @override
  String get playlistAddSongs => 'መዝሙሮች ጨምር';

  @override
  String get playlistEmptyTitle => 'ገና መዝሙሮች የሉም';

  @override
  String get playlistEmptyMessage =>
      'ከቤተ መዛግብትዎ መዝሙሮችን ለመምረጥ \"መዝሙሮች ጨምር\"ን ይንኩ።';

  @override
  String get playlistRemove => 'ከአጫዋች ዝርዝር አስወግድ';

  @override
  String playlistRemoved(String title) {
    return '\"$title\" ከአጫዋች ዝርዝሩ ተወግዷል';
  }

  @override
  String playlistAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙሮች ጨምር',
      one: '1 መዝሙር ጨምር',
      zero: 'መዝሙሮች ጨምር',
    );
    return '$_temp0';
  }

  @override
  String get playlistInPlaylist => 'አስቀድሞ በአጫዋች ዝርዝሩ ውስጥ አለ';

  @override
  String selectionCount(int count) {
    return '$count ተመርጠዋል';
  }

  @override
  String get selectionClose => 'ምርጫን ጨርስ';

  @override
  String get selectionSelectAll => 'ሁሉንም ምረጥ';

  @override
  String selectionAddToPlaylistTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙሮችን ወደ አጫዋች ዝርዝር ጨምር',
      one: '1 መዝሙር ወደ አጫዋች ዝርዝር ጨምር',
    );
    return '$_temp0';
  }

  @override
  String selectionAddedToPlaylist(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙሮች ወደ $name ተጨምረዋል',
      one: '1 መዝሙር ወደ $name ተጨምሯል',
      zero: 'ሁሉም አስቀድመው በ $name ውስጥ አሉ',
    );
    return '$_temp0';
  }

  @override
  String selectionAddedToQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙሮች ወደ ወረፋ ተጨምረዋል',
      one: '1 መዝሙር ወደ ወረፋ ተጨምሯል',
    );
    return '$_temp0';
  }

  @override
  String selectionFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙሮች ወደ ተወዳጆች ተጨምረዋል',
      one: '1 መዝሙር ወደ ተወዳጆች ተጨምሯል',
    );
    return '$_temp0';
  }

  @override
  String selectionUnfavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙሮች ከተወዳጆች ተወግደዋል',
      one: '1 መዝሙር ከተወዳጆች ተወግዷል',
    );
    return '$_temp0';
  }

  @override
  String selectionHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙሮች ተደብቀዋል',
      one: '1 መዝሙር ተደብቋል',
    );
    return '$_temp0';
  }

  @override
  String get autoPlaylistsHeading => 'ራስ-ሰር አጫዋች ዝርዝሮች';

  @override
  String get autoRecentlyAdded => 'በቅርብ የተጨመሩ';

  @override
  String get autoMostPlayed => 'በብዛት የተጫወቱ';

  @override
  String get autoRecentlyPlayed => 'በቅርብ የተጫወቱ';

  @override
  String get autoRecentlyAddedEmptyTitle => 'ምንም አዲስ ነገር የለም';

  @override
  String get autoRecentlyAddedEmptyMessage =>
      'ባለፉት 30 ቀናት ወደ ስልክዎ የተጨመሩ መዝሙሮች እዚህ ይታያሉ።';

  @override
  String get autoPlayedEmptyTitle => 'ገና ምንም አልተጫወተም';

  @override
  String get autoMostPlayedEmptyMessage => 'በብዛት የሚያጫውቷቸው መዝሙሮች እዚህ ይታያሉ።';

  @override
  String get autoRecentlyPlayedEmptyMessage =>
      'የሚያጫውቷቸው መዝሙሮች ከአዲሱ ጀምሮ እዚህ ይታያሉ።';

  @override
  String get settingsSectionLibrary => 'ቤተ መዛግብት';

  @override
  String get settingsHiddenFolders => 'የተደበቁ አቃፊዎች';

  @override
  String get settingsHiddenSongs => 'የተደበቁ መዝሙሮች';

  @override
  String get settingsRescan => 'ቤተ መዛግብትን እንደገና ቃኝ';

  @override
  String get settingsRescanning => 'በመቃኘት ላይ…';

  @override
  String settingsRescanDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙሮች ተገኝተዋል',
      one: '1 መዝሙር ተገኝቷል',
    );
    return '$_temp0';
  }

  @override
  String get settingsMinDuration => 'ከዚህ ያነሰ ድምጽን ችላ በል';

  @override
  String get settingsOff => 'ጠፍቷል';

  @override
  String settingsSeconds(int seconds) {
    return '$seconds ሰ';
  }

  @override
  String get actionUnhide => 'አሳይ';

  @override
  String get hiddenFoldersEmptyTitle => 'የተደበቁ አቃፊዎች የሉም';

  @override
  String get hiddenFoldersEmptyMessage =>
      'በቤተ መዛግብት → አቃፊዎች ውስጥ ካለው ምናሌ አቃፊን ይደብቁ።';

  @override
  String get hiddenSongsEmptyTitle => 'የተደበቁ መዝሙሮች የሉም';

  @override
  String get hiddenSongsEmptyMessage => 'መዝሙርን ከምናሌው ይደብቁ።';

  @override
  String get settingsSectionPlayback => 'ማጫወት';

  @override
  String get settingsSleepDefault => 'የእንቅልፍ ሰዓት ቆጣሪ ነባሪ';

  @override
  String get settingsNone => 'ምንም';

  @override
  String get settingsPauseOnUnplug => 'የጆሮ ማዳመጫ ሲነቀል አቁም';

  @override
  String get settingsInterruptions => 'ሌላ መተግበሪያ ድምጽ ሲያሰማ';

  @override
  String get settingsInterruptionsPause => 'አቁም';

  @override
  String get settingsInterruptionsDuck => 'ድምጽ ቀንስ';

  @override
  String get settingsInterruptionsNote => 'ጥሪዎች ሁልጊዜ ያቆማሉ።';

  @override
  String get settingsGapless => 'ያለ ክፍተት ማጫወት';

  @override
  String get playerShowLyrics => 'ግጥም አሳይ';

  @override
  String get playerShowArtwork => 'ሽፋን አሳይ';

  @override
  String get lyricsChorus => 'አዝማች';

  @override
  String get lyricsInstrumental => 'ሙዚቃ ብቻ';

  @override
  String get lyricsShowTransliteration => 'የላቲን አጻጻፍ አሳይ';

  @override
  String get lyricsTextSize => 'የጽሑፍ መጠን';

  @override
  String get lyricsTextSmaller => 'አሳንስ';

  @override
  String get lyricsTextLarger => 'አሳድግ';

  @override
  String get lyricsSyncOffset => 'የማመሳሰል ሰዓት';

  @override
  String get lyricsOffsetEarlier => 'መስመሮችን ቀደም ብለህ አሳይ';

  @override
  String get lyricsOffsetLater => 'መስመሮችን ዘግይተህ አሳይ';

  @override
  String get lyricsOffsetReset => 'ሰዓቱን ዳግም አስጀምር';

  @override
  String get songFloatLyrics => 'ተንሳፋፊ ግጥም';

  @override
  String get songFloatLyricsAllow =>
      'ዜማ በሌሎች መተግበሪያዎች ላይ እንዲታይ ይፍቀዱ፣ ከዚያ እንደገና ይሞክሩ';

  @override
  String get settingsFloatLyrics => 'ከዜማ ስወጣ ግጥሞችን አንሳፍፍ';

  @override
  String get songViewLyrics => 'ግጥም ይመልከቱ';

  @override
  String get searchScopeLyrics => 'ግጥም';

  @override
  String get songDetailLyricsTab => 'ግጥም';

  @override
  String get songDetailInfoTab => 'መረጃ';

  @override
  String get songDetailNotOnPhone => 'በዚህ ስልክ ላይ የለም';

  @override
  String get songPlayVideo => 'ቪዲዮ አጫውት';

  @override
  String get songAddVideoLink => 'የ YouTube አገናኝ ጨምር';

  @override
  String get songDetailAlbum => 'አልበም';

  @override
  String get songDetailArtist => 'ዘማሪ';

  @override
  String get songDetailSource => 'ምንጭ';

  @override
  String get songSourceBundled => 'አብሮ የመጣ ናሙና';

  @override
  String get songSourceLocal => 'የእርስዎ ስልክ';

  @override
  String get lyricsVerse => 'አንቀጽ';

  @override
  String lyricsRepeat(String section, int count) {
    return '$section × $count';
  }

  @override
  String get settingsSectionLyrics => 'ግጥም';

  @override
  String get settingsLyricsDefaultOffset => 'ነባሪ የማመሳሰል ሰዓት';

  @override
  String get settingsLyricsDefaultOffsetNote =>
      'አሁን በመጫወት ላይ ያስተካከሏቸው መዝሙሮች የራሳቸውን ሰዓት ይይዛሉ።';

  @override
  String get catalogRefreshFailed => 'የመዝሙር ዝርዝሩን ማዘመን አልተቻለም። ግንኙነትዎን ያረጋግጡ።';

  @override
  String get catalogNotConfigured => 'የመዝሙር ዝርዝሩ በዚህ ግንባታ ውስጥ አይገኝም።';

  @override
  String get lyricsOfflineTitle => 'ከመስመር ውጭ ነዎት';

  @override
  String get lyricsOfflineMessage =>
      'እነዚህ ግጥሞች ገና አልወረዱም። ከበይነመረብ ጋር ይገናኙ እና እንደገና ይሞክሩ።';

  @override
  String get lyricsLoadFailedTitle => 'ግጥሙን መጫን አልተቻለም';

  @override
  String get lyricsLoadFailedMessage =>
      'እነዚህን ግጥሞች በማምጣት ላይ ስህተት ተፈጥሯል። ከጥቂት ጊዜ በኋላ እንደገና ይሞክሩ።';

  @override
  String get lyricsPreviewOffline => 'ከመስመር ውጭ፦ እነዚህ ግጥሞች ገና አልወረዱም';

  @override
  String get searchCatalogOffline =>
      'ከመስመር ውጭ፦ በዚህ ስልክ ላይ የተቀመጡ ግጥሞችን በማሳየት ላይ';

  @override
  String get searchCatalogFailed => 'ካታሎጉን መፈለግ አልተቻለም';

  @override
  String get settingsLyricsDownloaded => 'የወረዱ ግጥሞች';

  @override
  String settingsLyricsDownloadedValue(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙሮች',
      one: '1 መዝሙር',
    );
    return '$_temp0 · $size';
  }

  @override
  String get settingsLyricsDownloadedNone => 'ገና ምንም የለም';

  @override
  String get settingsLyricsDownloadAll => 'ሁሉንም ግጥሞች ከመስመር ውጭ ለመጠቀም አውርድ';

  @override
  String get settingsLyricsDownloadChecking => 'የመዝሙር ዝርዝሩን በመፈተሽ ላይ…';

  @override
  String settingsLyricsDownloadProgress(int done, int total) {
    return '$done ከ $total';
  }

  @override
  String get settingsLyricsDownloadDone => 'ሁሉም ግጥሞች ወርደዋል';

  @override
  String settingsLyricsDownloadCancelled(int done, int total) {
    return 'ተሰርዟል፦ $done ከ $total ተቀምጧል';
  }

  @override
  String settingsLyricsDownloadOffline(int done, int total) {
    return 'ቆሟል፦ ግንኙነትዎን ያረጋግጡ። $done ከ $total ተቀምጧል';
  }

  @override
  String settingsLyricsDownloadFailed(int done, int total) {
    return 'ቆሟል፦ ስህተት ተፈጥሯል። $done ከ $total ተቀምጧል';
  }

  @override
  String get settingsLyricsDownloadUnavailable => 'በዚህ ግንባታ ውስጥ አይገኝም';

  @override
  String get settingsLyricsClear => 'የወረዱ ግጥሞችን አጽዳ';

  @override
  String get settingsLyricsClearTitle => 'የወረዱ ግጥሞች ይጽዱ?';

  @override
  String get settingsLyricsClearMessage =>
      'መስመር ላይ ሲከፍቷቸው መዝሙሮች እንደገና ይወርዳሉ። ያዛመዷቸው መዝሙሮች እንደተዛመዱ ይቆያሉ።';

  @override
  String get settingsLyricsClearConfirm => 'አጽዳ';

  @override
  String get songDetailRecordingsTab => 'ቅጂዎች';

  @override
  String get songDetailMoreOptions => 'ተጨማሪ አማራጮች';

  @override
  String get songRecordingsEmpty => 'ገና ምንም ቅጂዎች የሉም';

  @override
  String get songRecordingSynced => 'የተመሳሰለ';

  @override
  String get songRecordingTextOnly => 'ጽሑፍ ብቻ';

  @override
  String get songRecordingUsed => 'ለግጥም ጥቅም ላይ የዋለ';

  @override
  String get reportLyrics => 'ስህተት ያለበትን ግጥም ሪፖርት አድርግ';

  @override
  String get reportReasonPrompt => 'ምንድን ነው ስህተቱ?';

  @override
  String get reportReasonWrongWords => 'የተሳሳቱ ቃላት';

  @override
  String get reportReasonWrongTiming => 'የተሳሳተ ሰዓት';

  @override
  String get reportReasonWrongSong => 'የተሳሳተ መዝሙር';

  @override
  String get reportReasonOther => 'ሌላ';

  @override
  String get reportNote => 'ማስታወሻ (አማራጭ)';

  @override
  String get reportSend => 'ላክ';

  @override
  String get reportSent => 'እናመሰግናለን፣ እንመለከተዋለን';

  @override
  String get reportQueued => 'ከመስመር ውጭ ነዎት፣ ስለዚህ በኋላ ይላካል';

  @override
  String get reportLimited => 'ለዛሬ ከፍተኛውን የሪፖርት መጠን ልከዋል። ነገ እንደገና ይሞክሩ።';

  @override
  String get reportFailed => 'ሪፖርቱን መላክ አልተቻለም';

  @override
  String get accountChoiceTitle => 'ወደ ዜማ እንኳን በደህና መጡ';

  @override
  String get accountChoiceMessage =>
      'ያለ መለያ ሁሉም ነገር ይሰራል። ተጨማሪ ነገሮችን ለማግኘት በ Google ይግቡ፦';

  @override
  String get accountBenefitContribute => 'ለሁሉም ሰው ግጥሞችን ያክሉ እና ያርሙ';

  @override
  String get accountBenefitBackup => 'ተወዳጆችዎን፣ አጫዋች ዝርዝሮችዎን እና ቅንብሮችዎን ምትኬ ይያዙ';

  @override
  String get accountBenefitRestore => 'በአዲስ ስልክ ላይ መልሰው ያግኟቸው';

  @override
  String get accountContinueAsGuest => 'እንደ እንግዳ ቀጥል';

  @override
  String get accountSignIn => 'ግባ';

  @override
  String get signInTitle => 'ግባ';

  @override
  String get signInHeading => 'ወደ ዜማ ይግቡ';

  @override
  String get signInWithGoogle => 'በ Google ቀጥል';

  @override
  String get signInGoogleNote =>
      'የእርስዎ የ Google ስም እና ፎቶ ለመገለጫዎ ጥቅም ላይ ይውላሉ። ስሙን በኋላ መቀየር ይችላሉ።';

  @override
  String get signInOffline => 'ግንኙነት የለም። መስመር ላይ ሲሆኑ እንደገና ይሞክሩ።';

  @override
  String get signInFailed => 'መግባት አልተቻለም። እንደገና ይሞክሩ።';

  @override
  String get homeProfileTooltip => 'መገለጫ';

  @override
  String get profileTitle => 'መገለጫ';

  @override
  String get profileGuestName => 'እንግዳ';

  @override
  String get profileSignInCardTitle => 'ተጨማሪ ለማድረግ ይግቡ';

  @override
  String get profileRoleContributor => 'አስተዋጽኦ አድራጊ';

  @override
  String get profileRoleModerator => 'አወያይ';

  @override
  String get profileRoleAdmin => 'አስተዳዳሪ';

  @override
  String get profileSectionGeneral => 'አጠቃላይ';

  @override
  String get profileSectionAccount => 'መለያ';

  @override
  String get profileEditName => 'ስም አርትዕ';

  @override
  String get profileNameLabel => 'የሚታይ ስም';

  @override
  String get profileNameOffline => 'ግንኙነት የለም። ስምዎ አልተቀየረም።';

  @override
  String get profileNameFailed => 'ስምዎን ማስቀመጥ አልተቻለም። እንደገና ይሞክሩ።';

  @override
  String get profileSignOut => 'ውጣ';

  @override
  String get profileSignOutTitle => 'ይውጡ?';

  @override
  String get profileSignOutMessage =>
      'መዝሙሮችዎ፣ አጫዋች ዝርዝሮችዎ እና ተወዳጆችዎ በዚህ ስልክ ላይ ይቆያሉ።';

  @override
  String get profileDeleteAccount => 'መለያ ሰርዝ';

  @override
  String get profileDeleteTitle => 'መለያዎን ይሰርዙ?';

  @override
  String get profileDeleteMessage =>
      'ይህ የዜማ መለያዎን፣ መገለጫዎን እና የደመና ምትኬዎን ይሰርዛል። ያበረከቷቸው ግጥሞች ያለ ስምዎ ይቆያሉ።\n\nበዚህ ስልክ ላይ ያሉ መዝሙሮች፣ አጫዋች ዝርዝሮች እና ተወዳጆች ይቆያሉ።';

  @override
  String get profileDeleteContinue => 'ቀጥል';

  @override
  String get profileDeleteConfirmTitle => 'ይህ ሊቀለበስ አይችልም';

  @override
  String get profileDeleteConfirmMessage =>
      'መለያዎ እና የደመና ምትኬዎ አሁን ይሰረዛሉ፣ እና ይወጣሉ።';

  @override
  String get profileDeleting => 'መለያዎን በመሰረዝ ላይ…';

  @override
  String get profileDeleteOffline => 'ግንኙነት የለም። መለያዎ አልተሰረዘም።';

  @override
  String get profileDeleteFailed => 'መለያዎን መሰረዝ አልተቻለም። በኋላ እንደገና ይሞክሩ።';

  @override
  String get signInPromptTitle => 'ለመቀጠል ይግቡ';

  @override
  String get signInPromptNotNow => 'አሁን አይደለም';

  @override
  String get settingsSectionAccount => 'መለያ';

  @override
  String get settingsAccountBackup => 'መለያ እና ምትኬ';

  @override
  String get backupSignInReason =>
      'ተወዳጆችዎን፣ አጫዋች ዝርዝሮችዎን እና ቅንብሮችዎን ምትኬ ለመያዝ እና በአዲስ ስልክ ላይ ለመመለስ በ Google ይግቡ።';

  @override
  String get backupTitle => 'ምትኬ እና ማመሳሰል';

  @override
  String get backupIncludedTitle => 'ምትኬ የሚያዝላቸው';

  @override
  String get backupIncluded =>
      'ተወዳጆች፣ አጫዋች ዝርዝሮች፣ ለመዝሙሮች የመረጧቸው ግጥሞች፣ የተደበቁ አቃፊዎች እና መዝሙሮች፣ እና ቅንብሮችዎ።';

  @override
  String get backupNotIncludedTitle => 'ምትኬ የማይያዝላቸው';

  @override
  String get backupNotIncluded =>
      'የድምጽ ፋይሎችዎ፣ የማጫወት ታሪክዎ እና የወረዱ ግጥሞች። በአዲስ ስልክ ላይ መዝሙሮች በርዕሳቸው፣ በዘማሪያቸው፣ በርዝመታቸው እና በፋይል ስማቸው እንደገና ይገኛሉ።';

  @override
  String get backupSectionStatus => 'ምትኬ';

  @override
  String get backupLast => 'የመጨረሻ ምትኬ';

  @override
  String get backupNever => 'በጭራሽ';

  @override
  String backupLastAt(String date, String time) {
    return '$date፣ $time';
  }

  @override
  String get backupNow => 'አሁን ምትኬ ያዝ';

  @override
  String get backupAuto => 'ራስ-ሰር ምትኬ';

  @override
  String get backupAutoNote => 'በየቀኑ በ Wi-Fi';

  @override
  String get backupErrorOffline => 'የመጨረሻው ምትኬ አልተሳካም፦ ግንኙነት የለም።';

  @override
  String get backupErrorFailed => 'የመጨረሻው ምትኬ አልተሳካም። በኋላ እንደገና ይሞክሩ።';

  @override
  String get backupErrorOther =>
      'ደመናው ከሌላ ስልክ የመጣ ምትኬ አለው። እሱን ለመተካት አሁን ምትኬ ይያዙ።';

  @override
  String get backupDone => 'ምትኬ ተይዟል';

  @override
  String get backupOffline => 'ግንኙነት የለም። ምትኬዎ አልተቀየረም።';

  @override
  String get backupFailed => 'ምትኬ አልተሳካም። ምትኬዎ አልተቀየረም።';

  @override
  String get backupReplaceTitle => 'የደመናውን ምትኬ ይተኩ?';

  @override
  String backupReplaceMessage(String date) {
    return 'ከ $date የመጣው ምትኬ በሌላ ስልክ የተሰራ ወይም አዲስ ሲጀምሩ የተቀመጠ ነው። አሁን ምትኬ መያዝ በዚህ ስልክ ቤተ መዛግብት ይተካዋል።';
  }

  @override
  String get backupReplace => 'ተካ';

  @override
  String get restoreTitle => 'መልስ';

  @override
  String get restoreLoading => 'ምትኬዎን በመፈለግ ላይ…';

  @override
  String restoreFound(String date, String favorites, String playlists) {
    return 'ከ $date የእርስዎን ምትኬ አግኝተናል፦ $favorites፣ $playlists፣ ቅንብሮች።';
  }

  @override
  String restoreCountFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ተወዳጆች',
      one: '1 ተወዳጅ',
    );
    return '$_temp0';
  }

  @override
  String restoreCountPlaylists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count አጫዋች ዝርዝሮች',
      one: '1 አጫዋች ዝርዝር',
    );
    return '$_temp0';
  }

  @override
  String get restoreMergeNote =>
      'መመለስ በዚህ ስልክ ላይ ካለው ጋር ይጨምራቸዋል፣ እና ቅንብሮችዎን ይተካል። እዚህ ያለ ምንም ነገር አይወገድም።';

  @override
  String get restoreAction => 'መልስ';

  @override
  String get restoreStartFresh => 'አዲስ ጀምር';

  @override
  String get restoreStartFreshNote =>
      'አዲስ ጀምር ምትኬዎን በደመና ውስጥ ያቆያል እና እዚህ ምንም አይቀይርም።';

  @override
  String get restoreNone => 'ለዚህ መለያ ገና ምንም ምትኬ የለም።';

  @override
  String get restoreOffline => 'ግንኙነት የለም። መስመር ላይ ሲሆኑ እንደገና ይሞክሩ።';

  @override
  String get restoreFailed => 'ምትኬዎን መመለስ አልተቻለም። በኋላ እንደገና ይሞክሩ።';

  @override
  String get restoreNewer =>
      'ይህ ምትኬ በአዲስ የዜማ ስሪት የተሰራ ነው። እሱን ለመመለስ መተግበሪያውን ያዘምኑ።';

  @override
  String get restoreRetry => 'እንደገና ሞክር';

  @override
  String get restoreWaitingForScan => 'በዚህ ስልክ ላይ ያሉትን መዝሙሮች በመፈለግ ላይ…';

  @override
  String get restoreRunning => 'በመመለስ ላይ…';

  @override
  String get restoreDoneTitle => 'ተመልሷል';

  @override
  String restoreDoneFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ተወዳጆች ተጨምረዋል',
      one: '1 ተወዳጅ ተጨምሯል',
    );
    return '$_temp0';
  }

  @override
  String restoreDonePlaylists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙሮች ወደ አጫዋች ዝርዝሮች ተጨምረዋል',
      one: '1 መዝሙር ወደ አጫዋች ዝርዝሮች ተጨምሯል',
    );
    return '$_temp0';
  }

  @override
  String restoreDoneChoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count የግጥም ምርጫዎች ተጨምረዋል',
      one: '1 የግጥም ምርጫ ተጨምሯል',
    );
    return '$_temp0';
  }

  @override
  String get restoreDoneSettings => 'ቅንብሮች ተመልሰዋል';

  @override
  String restoreNotFoundTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙሮች በዚህ ስልክ ላይ የሉም',
      one: '1 መዝሙር በዚህ ስልክ ላይ የለም',
    );
    return '$_temp0';
  }

  @override
  String get restoreNotFoundNote =>
      'ተጠብቀው ይቆያሉ፣ እና በዚህ ስልክ ላይ እንደታዩ ወዲያውኑ ይጨመራሉ።';

  @override
  String get restoreDone => 'ተጠናቋል';

  @override
  String get backupRestore => 'ከምትኬ መልስ';

  @override
  String get contributeSubtitle => 'ሁሉም ሰው አብሮ እንዲዘምር ያግዙ';

  @override
  String get contributeHowTitle => 'አስተዋጽኦ ማድረግ እንዴት እንደሚሰራ';

  @override
  String get contributeStepLyrics => 'ግጥሙን ይጻፉ';

  @override
  String get contributeStepLyricsBody =>
      'ቃላቱን ይጻፉ ወይም ይለጥፉ። አንቀጾችን እና አዝማቹን ምልክት ያድርጉ።';

  @override
  String get contributeStepRecording => 'ቅጂ ያገናኙ';

  @override
  String get contributeStepRecordingBody =>
      'የ YouTube አገናኝ፣ የ Telegram ድምጽ፣ ወይም በስልክዎ ላይ ያለ ፋይል።';

  @override
  String get contributeStepSync => 'መስመሮቹን ያመሳስሉ';

  @override
  String get contributeStepSyncBody => 'መዝሙሩን ያጫውቱ እና እያንዳንዱ መስመር ሲጀምር ይንኩ።';

  @override
  String get contributeStepReview => 'ግምገማ';

  @override
  String get contributeStepReviewBody =>
      'አንድ አወያይ ያረጋግጠዋል፣ ከዚያ ሁሉም ሰው አብሮ መዘመር ይችላል።';

  @override
  String get contributeAddLyrics => 'ግጥም ጨምር';

  @override
  String get contributeNoBackend =>
      'ግጥሞችዎ በዚህ ስልክ ላይ ይቆያሉ። ይህ የመተግበሪያው ስሪት ወደ መስመር ላይ ካታሎግ መላክ አይችልም።';

  @override
  String get contributeDraftsTitle => 'ረቂቆች';

  @override
  String get contributeDraftUntitled => 'ርዕስ የሌለው';

  @override
  String contributeDraftSubtitle(String step, String time) {
    return '$step · $time';
  }

  @override
  String get contributeDraftDelete => 'ረቂቅ ሰርዝ';

  @override
  String get contributeDraftDeleteTitle => 'ይህ ረቂቅ ይሰረዝ?';

  @override
  String contributeDraftDeleteMessage(String title) {
    return '“$title” ከዚህ ስልክ ላይ ይሰረዛል።';
  }

  @override
  String get contributeDraftGone => 'ይህ ረቂቅ ከአሁን በኋላ የለም።';

  @override
  String get contributeFieldTitle => 'ርዕስ';

  @override
  String get contributeFieldTransliteration => 'ርዕስ በላቲን ፊደላት (አማራጭ)';

  @override
  String get contributeFieldArtist => 'ዘማሪ ወይም መዘምራን';

  @override
  String get contributeFieldAlbum => 'አልበም (አማራጭ)';

  @override
  String get contributeTitleRequired => 'የመዝሙሩን ርዕስ ያስገቡ';

  @override
  String get contributeTitleTooLong => 'ርዕሱን ከ200 ፊደላት በታች ያድርጉ';

  @override
  String get contributeFieldTooLong =>
      'የላቲን አጻጻፉን፣ ዘማሪውን እና አልበሙን እያንዳንዳቸውን ከ200 ፊደላት በታች ያድርጉ።';

  @override
  String get contributeSavedOnPhone => 'ሲጽፉ በዚህ ስልክ ላይ ይቀመጣል';

  @override
  String contributeBlockVerse(int n) {
    return 'አንቀጽ $n';
  }

  @override
  String contributeBlockChorusN(int n) {
    return 'አዝማች $n';
  }

  @override
  String get contributeBlockBridge => 'ድልድይ';

  @override
  String contributeBlockBridgeN(int n) {
    return 'ድልድይ $n';
  }

  @override
  String get contributeBlockOther => 'ሌላ';

  @override
  String contributeBlockOtherN(int n) {
    return 'ሌላ $n';
  }

  @override
  String get contributeBlockKind => 'የክፍል አይነት';

  @override
  String get contributeBlockMenu => 'የክፍል አማራጮች';

  @override
  String get contributeBlockMoveUp => 'ወደ ላይ ውሰድ';

  @override
  String get contributeBlockMoveDown => 'ወደ ታች ውሰድ';

  @override
  String get contributeBlockShowLatin => 'የላቲን ፊደላት ጨምር';

  @override
  String get contributeBlockHideLatin => 'የላቲን ፊደላት ደብቅ';

  @override
  String get contributeBlockLatin => 'በላቲን ፊደላት (አማራጭ)';

  @override
  String get contributeBlockLatinHelp =>
      'ከላይ ላለው ለእያንዳንዱ መስመር አንድ ረድፍ፣ በተመሳሳይ ቅደም ተከተል።';

  @override
  String get contributeBlockDelete => 'ክፍል ሰርዝ';

  @override
  String contributeBlockDeleteTitle(String block) {
    return '$block ይሰረዝ?';
  }

  @override
  String contributeBlockDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'መስመሮቹ ይሰረዛሉ፣ እና በመጫወቻ ቅደም ተከተሉ ውስጥ ያሉት $count ቦታዎቹ ይወጣሉ።',
      one: 'መስመሮቹ ይሰረዛሉ፣ እና ከመጫወቻ ቅደም ተከተሉ ይወጣል።',
      zero: 'መስመሮቹ ይሰረዛሉ።',
    );
    return '$_temp0';
  }

  @override
  String get contributeBlockHint => 'መስመሮቹን ይጻፉ፣ በእያንዳንዱ ረድፍ አንድ';

  @override
  String get contributeBlockBlankLine =>
      'ባዶ ረድፎችን ያስወግዱ። አዲስ ክፍል ለመጀመር፣ ክፍል ይጨምሩ።';

  @override
  String contributeLineTooLong(int max) {
    return 'እያንዳንዱን መስመር ከ$max ፊደላት በታች ያድርጉ';
  }

  @override
  String contributeTooManyLines(int max) {
    return 'መዝሙሮች እስከ $max የተጻፉ መስመሮች ሊኖራቸው ይችላል።';
  }

  @override
  String get contributeChorusHint =>
      'አዝማቹን አንድ ጊዜ ይጻፉ። ከዚያ በተዘመረ ቁጥር ወደ መጫወቻ ቅደም ተከተሉ ይጨምሩት።';

  @override
  String get contributeAddBlock => 'ክፍል ጨምር';

  @override
  String get contributePasteAll => 'ሁሉንም ጽሑፍ ለጥፍ';

  @override
  String get contributePasteHelp =>
      'ሙሉውን መዝሙር ይለጥፉ። ባዶ መስመር አዲስ ክፍል ይጀምራል፣ እና እንደገና የሚመጣ ክፍል አዝማች ይሆናል።';

  @override
  String get contributePasteReplaces => 'ይህ ያሉዎትን ክፍሎች ይተካል።';

  @override
  String get contributePasteSplit => 'ወደ ክፍሎች ክፈል';

  @override
  String contributePasted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ክፍሎች ተሰርተዋል። አይነቶቻቸውን እና የመጫወቻ ቅደም ተከተሉን ያረጋግጡ።',
      one: '1 ክፍል ተሰርቷል። አይነቱን እና የመጫወቻ ቅደም ተከተሉን ያረጋግጡ።',
    );
    return '$_temp0';
  }

  @override
  String get contributePlayOrder => 'የመጫወቻ ቅደም ተከተል';

  @override
  String get contributePlayOrderHelp => 'ለማንቀሳቀስ ወይም ለማስወገድ አንዱን ይንኩ።';

  @override
  String contributePlayOrderEntry(int n) {
    return 'የመጫወቻ ቅደም ተከተል $nኛ ክፍል';
  }

  @override
  String get contributePlayOrderAdd => 'ጨምር';

  @override
  String get contributePlayOrderEarlier => 'ወደ ፊት ውሰድ';

  @override
  String get contributePlayOrderLater => 'ወደ ኋላ ውሰድ';

  @override
  String get contributePlayOrderRemove => 'አስወግድ';

  @override
  String get contributePlayOrderEmpty => 'ወደ መጫወቻ ቅደም ተከተሉ ቢያንስ አንድ ክፍል ይጨምሩ።';

  @override
  String get contributeNextRecording => 'ቀጣይ፦ ቅጂ አገናኝ';

  @override
  String get contributeRecordingTitle => 'እነዚህ ግጥሞች ለየትኛው ቅጂ ናቸው?';

  @override
  String get contributeRecordingBody =>
      'ሰዓቶች ለአንድ አቀራረብ የተወሰኑ ናቸው። የሚያመሳስሉትን ይምረጡ።';

  @override
  String get contributeRecordingLocal => 'በዚህ ስልክ ላይ ያለ መዝሙር';

  @override
  String get contributeRecordingYoutube => 'የ YouTube አገናኝ';

  @override
  String get contributeRecordingShared => 'ከ Telegram የመጣ ድምጽ';

  @override
  String get contributeRecordingArtist => 'በዚህ ቅጂ ውስጥ ያለ ዘማሪ ወይም መዘምራን';

  @override
  String get contributeChooseSong => 'መዝሙር ይምረጡ';

  @override
  String get contributeChange => 'ቀይር';

  @override
  String get contributeNoSongs => 'በዚህ ስልክ ላይ ገና መዝሙሮች የሉም።';

  @override
  String get contributeYoutubeLink => 'የ YouTube አገናኝ';

  @override
  String get contributeYoutubeBadLink =>
      'ይህ የአንድ ቪዲዮ አገናኝ አይደለም። አገናኙን ከቪዲዮው የማጋራት (Share) ቁልፍ ይቅዱ።';

  @override
  String get contributeYoutubeTitle => 'የቪዲዮ ርዕስ';

  @override
  String get contributeYoutubeOffline =>
      'ቪዲዮውን ማግኘት አልተቻለም። ርዕሱን ይጻፉ ወይም መስመር ላይ እንደገና ይሞክሩ።';

  @override
  String get contributeYoutubeDuration => 'ርዝመት (አማራጭ)';

  @override
  String get contributeYoutubeBadDuration =>
      'ርዝመቱን እንደ ደቂቃ:ሰከንድ ይጻፉ፣ ለምሳሌ 4:05';

  @override
  String get contributeSharedHow =>
      'በ Telegram ውስጥ የድምጹን ምናሌ ይክፈቱ፣ Shareን ይንኩ እና ዜማን ይምረጡ። እዚህ ይከፈታል።';

  @override
  String get contributeNextSync => 'ቀጣይ፦ መስመሮቹን አመሳስል';

  @override
  String get contributeNextReview => 'ቀጣይ፦ ገምግም';

  @override
  String get contributeBack => 'ተመለስ';

  @override
  String get contributeSkipRecording => 'ዝለል፣ ግጥም ብቻ';

  @override
  String get contributeLyricsFirst => 'መጀመሪያ ግጥሞቹን ይጨርሱ።';

  @override
  String get contributeStepLater => 'ይህ ደረጃ በሚቀጥለው ማሻሻያ ይመጣል።';

  @override
  String get contributeShareNeedsBackend =>
      'አስተዋጽኦ ማድረግ የመስመር ላይ ካታሎጉን ይፈልጋል፣ ይህ የመተግበሪያው ስሪት ግን የለውም።';

  @override
  String get contributeSyncNoAudio =>
      'ይህ ቅጂ ከአሁን በኋላ በዚህ ስልክ ላይ ስለሌለ ለማመሳሰል ሊጫወት አይችልም።';

  @override
  String get contributeSyncChooseRecording => 'ሌላ ቅጂ ይምረጡ';

  @override
  String get contributeSyncTapHint => 'ይህ መስመር ሲጀምር ይንኩ';

  @override
  String get contributeSyncEarlier => '0.1 ሰ ቀደም ብሎ (መሄዱን ለመቀጠል ይያዙ)';

  @override
  String get contributeSyncLater => '0.1 ሰ ዘግይቶ (መሄዱን ለመቀጠል ይያዙ)';

  @override
  String get contributeSyncRedo => 'ከዚህ እንደገና አድርግ';

  @override
  String get contributeSyncUndo => 'የመጨረሻውን መንካት ቀልብስ';

  @override
  String get contributeSyncSkip => 'ዝለል፣ ጽሑፍ ብቻ ላክ';

  @override
  String get contributeSyncTap => 'ንካ — ቀጣይ መስመር';

  @override
  String get contributeSyncPressPlay => 'ለመጀመር አጫውትን ይጫኑ';

  @override
  String get contributeSyncBack5 => '−5 ሰ';

  @override
  String get contributeSyncForward5 => '+5 ሰ';

  @override
  String get contributeSyncSpeedNormal => '1×';

  @override
  String get contributeSyncSpeedSlow => '0.75×';

  @override
  String get contributeSyncList => 'ዝርዝር';

  @override
  String get contributeSyncFocus => 'ትኩረት';

  @override
  String get contributeSyncPreview => 'ቅድመ እይታ';

  @override
  String get contributeSyncEndPreview => 'ወደ ማመሳሰል ተመለስ';

  @override
  String get contributeSyncHearIt => 'ሲሰሙት ይንኩ';

  @override
  String contributeSyncTimedAt(String time) {
    return '✓ $time';
  }

  @override
  String get contributeSyncAllTimed => 'እያንዳንዱ መስመር ሰዓት አለው። በቅድመ እይታ ያረጋግጡት።';

  @override
  String get contributeSyncMore => 'ተጨማሪ';

  @override
  String get contributeReviewIntro =>
      'ሁሉንም ነገር ያረጋግጡ፣ ከዚያ ይላኩት። ሁሉም ሰው ከማየቱ በፊት አንድ አወያይ ያረጋግጠዋል።';

  @override
  String get contributeReviewSong => 'መዝሙር';

  @override
  String get contributeReviewLyrics => 'ግጥም';

  @override
  String get contributeReviewRecording => 'ቅጂ';

  @override
  String get contributeReviewSync => 'ሰዓቶች';

  @override
  String get contributeReviewEdit => 'አርትዕ';

  @override
  String get contributeReviewEditSong => 'የመዝሙር ዝርዝሮችን አርትዕ';

  @override
  String get contributeReviewEditLyrics => 'ግጥም አርትዕ';

  @override
  String get contributeReviewEditRecording => 'ቅጂ አርትዕ';

  @override
  String get contributeReviewEditSync => 'ሰዓቶችን አርትዕ';

  @override
  String get contributeReviewNoRecording => 'ቅጂ የለም። ግጥም ብቻ።';

  @override
  String get contributeReviewYoutubeVideo => 'የ YouTube ቪዲዮ';

  @override
  String get contributeReviewSynced => 'የተመሳሰለ';

  @override
  String get contributeReviewTextOnly => 'ጽሑፍ ብቻ';

  @override
  String get contributeSubmit => 'ላክ';

  @override
  String get contributeSubmitSending => 'በመላክ ላይ';

  @override
  String get contributeSubmitSent =>
      'ለግምገማ ተልኳል። ግጥሞቹ አሁን በዚህ ስልክ ላይ ይታያሉ፣ እና አወያይ ካጸደቃቸው በኋላ ለሁሉም ሰው ይታያሉ።';

  @override
  String get contributeSubmitOffline =>
      'ከመስመር ውጭ ነዎት፣ ስለዚህ አልተላከም። ረቂቅዎ ተቀምጧል። መስመር ላይ ሲሆኑ እንደገና ይሞክሩ።';

  @override
  String get contributeSubmitFailed =>
      'አገልጋዩ ችግር ስለነበረበት አልተላከም። ረቂቅዎ ተቀምጧል። እንደገና ይሞክሩ።';

  @override
  String get contributeSubmitSignIn =>
      'ወጥተዋል፣ ስለዚህ አልተላከም። እንደገና ይግቡ፣ ከዚያ ይላኩት። ረቂቅዎ ተቀምጧል።';

  @override
  String contributeSubmitTooManyOpen(int max) {
    return 'አስቀድመው ግምገማ የሚጠባበቁ $max አስተዋጽኦዎች አሉዎት፣ ይህም የሚፈቀደው ከፍተኛው ነው። አንዳንዶቹ ከተገመገሙ በኋላ ይህንን ይላኩ። ረቂቅዎ ተቀምጧል።';
  }

  @override
  String contributeSubmitTooManyToday(int max) {
    return 'በቀን እስከ $max አስተዋጽኦዎች መላክ ይችላሉ። ረቂቅዎ ተቀምጧል። ነገ ይላኩት።';
  }

  @override
  String get contributeSubmitFixLyrics =>
      'በግጥሞቹ ውስጥ የሆነ ነገር ትክክል አይደለም። ያረጋግጧቸው፣ ከዚያ እንደገና ይላኩ።';

  @override
  String get contributeSubmitFixRecording =>
      'ስለ ቅጂው የሆነ ነገር ትክክል አይደለም። ያረጋግጡት፣ ከዚያ እንደገና ይላኩ።';

  @override
  String get contributeSubmitFixSync =>
      'ሰዓቶቹ ከግጥሞቹ ወይም ከቅጂው ጋር አይጣጣሙም። እንደገና ያመሳስሉ፣ ከዚያ ይላኩ።';

  @override
  String get contributeSubmitRefused =>
      'አገልጋዩ አልተቀበለውም። ረቂቅዎ ተቀምጧል። እያንዳንዱን ደረጃ ያረጋግጡ እና እንደገና ይሞክሩ።';

  @override
  String get lyricsPendingReview => 'ግምገማ በመጠባበቅ ላይ';

  @override
  String get contributeSimilarTitle => 'ተመሳሳይ መዝሙር አለ';

  @override
  String get contributeSimilarHelp =>
      'ተመሳሳይ መዝሙር ከሆነ፣ ቅጂዎን ይጨምሩበት ወይም በምትኩ እርማት ይጠቁሙ።';

  @override
  String get contributeSimilarAddRecording => 'ቅጂ ጨምር';

  @override
  String get contributeSimilarCorrect => 'እርማት ጠቁም';

  @override
  String get contributeSimilarIgnore => 'ተመሳሳይ መዝሙር አይደለም';

  @override
  String get contributeSimilarUnavailable =>
      'ያንን መዝሙር መክፈት አልተቻለም። ግንኙነትዎን ያረጋግጡ እና እንደገና ይሞክሩ።';

  @override
  String get contributeEntryAddSongLyrics => 'የዚህን መዝሙር ግጥም ጨምር';

  @override
  String get contributeEntryLinkRecording => 'ቅጂ አገናኝ';

  @override
  String get contributeEntrySyncRecording => 'ይህን ቅጂ አመሳስል';

  @override
  String get contributeCorrectionSuggest => 'እርማት ጠቁም';

  @override
  String get contributeCorrectionNote =>
      'የካታሎጉን ግጥም እያረሙ ነው። ስህተት የሆነውን ብቻ ይቀይሩ፤ አወያይ ያረጋግጠዋል።';

  @override
  String get contributeCorrectionChanges => 'የተቀየሩ መስመሮች';

  @override
  String get contributeCorrectionNoChanges => 'ምንም መስመሮች አልተቀየሩም።';

  @override
  String get contributeCorrectionAdded => 'የተጨመረ';

  @override
  String get contributeCorrectionRemoved => 'የተወገደ';

  @override
  String get contributeCorrectionChanged => 'የተቀየረ';

  @override
  String get contributeCorrectionLosesTimings =>
      'የተዘመሩት መስመሮች ብዛት ስለሚቀየር፣ እነዚህ ቅጂዎች ሰው እንደገና እስኪያመሳስላቸው ድረስ ሰዓቶቻቸውን ያጣሉ፦';

  @override
  String get contributeFlowRecordingTitle => 'ቅጂ አገናኝ';

  @override
  String get contributeFlowSyncTitle => 'ቅጂ አመሳስል';

  @override
  String get myContributionsTitle => 'የእኔ አስተዋጽኦዎች';

  @override
  String get myContributionsPending => 'በመጠባበቅ ላይ';

  @override
  String get myContributionsApproved => 'የታተመ';

  @override
  String get myContributionsNeedsChanges => 'ለውጦች ያስፈልጉታል';

  @override
  String get myContributionsRejected => 'ውድቅ የተደረገ';

  @override
  String get myContributionsEmpty => 'እዚህ ምንም የለም።';

  @override
  String get myContributionsOffline => 'አስተዋጽኦዎችዎን መጫን አልተቻለም። ግንኙነትዎን ያረጋግጡ።';

  @override
  String myContributionsSent(String date) {
    return '$date ተልኳል';
  }

  @override
  String myContributionsReviewed(String date) {
    return '$date ተገምግሟል';
  }

  @override
  String myContributionsComment(String note) {
    return 'አስተያየት፦ $note';
  }

  @override
  String myContributionsReason(String note) {
    return 'ምክንያት፦ $note';
  }

  @override
  String get myContributionsEdit => 'አርትዕ እና እንደገና ላክ';

  @override
  String get myContributionsEditUnavailable =>
      'ይህ ሊስተካከል የሚችለው በተላከበት ስልክ ላይ ብቻ ነው።';

  @override
  String get myContributionsNew => 'አዳዲስ ማሻሻያዎች';

  @override
  String get contributionKindNewSong => 'አዲስ መዝሙር';

  @override
  String get contributionKindCorrection => 'እርማት';

  @override
  String get contributionKindRecording => 'ቅጂ';

  @override
  String get contributionKindSync => 'ማመሳሰል';

  @override
  String contributionApprovedMessage(String title) {
    return '“$title” ጸድቋል።';
  }

  @override
  String contributionNeedsChangesMessage(String title) {
    return '“$title” ለውጦችን ይፈልጋል።';
  }

  @override
  String contributionRejectedMessage(String title) {
    return '“$title” ውድቅ ተደርጓል።';
  }

  @override
  String get actionView => 'ተመልከት';

  @override
  String get profileStatLyrics => 'የተጨመሩ ግጥሞች';

  @override
  String get profileStatSynced => 'የተመሳሰሉ';

  @override
  String get profileStatApproved => 'የጸደቁ';

  @override
  String get reviewQueueTitle => 'የግምገማ ወረፋ';

  @override
  String reviewQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count የሚገመገሙ',
      one: '1 የሚገመገም',
      zero: 'የሚገመገም ምንም የለም',
    );
    return '$_temp0';
  }

  @override
  String get reviewQueueAll => 'ሁሉም';

  @override
  String get reviewQueueEmpty => 'ግምገማ የሚጠብቅ ምንም ነገር የለም።';

  @override
  String get reviewQueueOffline => 'ወረፋውን መጫን አልተቻለም። ግንኙነትዎን ያረጋግጡ።';

  @override
  String reviewQueueBy(String name, String date) {
    return '$name · $date';
  }

  @override
  String get reviewQueueResent => 'ከለውጦች በኋላ እንደገና ተልኳል';

  @override
  String reviewItemPreviousNote(String note) {
    return 'የመጨረሻ አስተያየት፦ $note';
  }

  @override
  String get reviewItemOlderVersion =>
      'በዚህ መዝሙር የቆየ ስሪት ላይ የተመሰረተ ነው። ለውጦቹ አሁንም እንደሚስማሙ ያረጋግጡ።';

  @override
  String get reviewItemYoutube => 'የ YouTube ቪዲዮ';

  @override
  String get reviewItemOpenYoutube => 'በ YouTube ክፈት';

  @override
  String get reviewItemPreview => 'ሰዓቱን በቅድመ እይታ ተመልከት';

  @override
  String get reviewItemStop => 'አቁም';

  @override
  String get reviewItemChecklist => 'የማረጋገጫ ዝርዝር';

  @override
  String get reviewCheckLyrics => 'ግጥሞቹ የተሟሉ እና በትክክል የተጻፉ ናቸው';

  @override
  String get reviewCheckDetails => 'ርዕሱ እና ዘማሪው ትክክል ናቸው';

  @override
  String get reviewCheckContent => 'ማስታወቂያዎች፣ አገናኞች ወይም የግል መረጃዎች የሉም';

  @override
  String get reviewCheckRecording => 'ቅጂው የዚህ መዝሙር ነው';

  @override
  String get reviewCheckTiming => 'መስመሮች በሚዘመሩበት ጊዜ ያበራሉ';

  @override
  String get reviewApprove => 'አጽድቅ';

  @override
  String get reviewRequestChanges => 'ለውጦችን ጠይቅ';

  @override
  String get reviewReject => 'ውድቅ አድርግ';

  @override
  String get reviewNoteChangesTitle => 'ምን መቀየር አለበት?';

  @override
  String get reviewNoteRejectTitle => 'ለምን ውድቅ ይደረጋል?';

  @override
  String get reviewNoteHint => 'አስተዋጽኦ አድራጊው ይህንን ያያል።';

  @override
  String get reviewSend => 'ላክ';

  @override
  String get reviewApproved => 'ጸድቋል።';

  @override
  String get reviewChangesRequested => 'ለለውጦች ተመልሶ ተልኳል።';

  @override
  String get reviewAlreadyReviewed => 'ሌላ ሰው ይህንን አስቀድሞ ገምግሞታል።';

  @override
  String get reviewOffline => 'ግንኙነት የለም። ምንም አልተላከም።';

  @override
  String get reviewFailed => 'ግምገማውን መላክ አልተቻለም። እንደገና ይሞክሩ።';

  @override
  String get songInfoTitle => 'የመዝሙር መረጃን አርትዕ';

  @override
  String get songInfoFieldTitle => 'ርዕስ';

  @override
  String get songInfoFieldArtist => 'ዘማሪ';

  @override
  String get songInfoFieldAlbum => 'አልበም';

  @override
  String get songInfoFieldTrackNumber => 'የትራክ ቁጥር';

  @override
  String get songInfoTitleRequired => 'መዝሙር ርዕስ ያስፈልገዋል።';

  @override
  String get songInfoChooseCover => 'ሽፋን ምረጥ';

  @override
  String get songInfoRemoveCover => 'ሽፋን አስወግድ';

  @override
  String get songInfoReset => 'ወደ ፋይሉ መረጃ መልስ';

  @override
  String get songInfoNote =>
      'አስቀምጥ እነዚህን ለውጦች በዜማ ውስጥ ብቻ ያቆያል። ፋይሉንም ለመቀየር ከታች ያለውን በሙዚቃ ፋይሉ ላይ አስቀምጥ ይጠቀሙ።';

  @override
  String get songInfoSaved => 'የመዝሙር መረጃ ተቀምጧል።';

  @override
  String get songInfoResetDone => 'ወደ ፋይሉ መረጃ ተመልሷል።';

  @override
  String get contributeSaveLocal => 'በዚህ ስልክ ላይ አስቀምጥ';

  @override
  String get contributeSavedLocal =>
      'በዚህ ስልክ ላይ ተቀምጧል። ይህን መዝሙር ሲያጫውቱ ግጥሞቹ ይታያሉ፣ እና የሚያዩት እርስዎ ብቻ ነዎት።';

  @override
  String get contributeReviewGuest =>
      'ያለ መለያ እነዚህን ግጥሞች በዚህ ስልክ ላይ ማስቀመጥ ይችላሉ። ለሁሉም ሰው ለማጋራት፣ ይግቡ እና ለግምገማ ይላኩ።';

  @override
  String get contributeSendSignInReason =>
      'እነዚህን ግጥሞች ለግምገማ ለመላክ በ Google ይግቡ። ሁሉም ሰው ከማየቱ በፊት አወያይ ያረጋግጣቸዋል። ረቂቅዎ ተቀምጧል።';

  @override
  String contributeDraftSavedLocal(String time) {
    return 'በዚህ ስልክ ላይ ተቀምጧል · $time';
  }

  @override
  String get lyricsEditLocal => 'እነዚህን ግጥሞች አርትዕ ወይም ላክ';

  @override
  String get lyricsNotSynced => 'አልተመሳሰለም';

  @override
  String get lyricsFullScreen => 'ሙሉ ማያ ገጽ ግጥም';

  @override
  String get lyricsExitFullScreen => 'ከሙሉ ማያ ገጽ ውጣ';

  @override
  String get listenTooltip => 'መዝሙርን ለይ';

  @override
  String get listenTitle => 'መዝሙርን ለይ';

  @override
  String get listenStart => 'ማዳመጥ ጀምር';

  @override
  String get listenStop => 'ማዳመጥ አቁም';

  @override
  String get listenIdleTitle => 'ምንድን ነው እየተጫወተ ያለው?';

  @override
  String get listenIdleMessage =>
      'ቁልፉን ይንኩ። ዜማ ለጥቂት ሰከንዶች ያዳምጣል እና በዚህ ስልክ ላይ ካሉት መዝሙሮች መካከል ያገኘዋል።';

  @override
  String get listenListening => 'በማዳመጥ ላይ…';

  @override
  String get listenNotFoundTitle => 'ይህን መዝሙር መለየት አልተቻለም';

  @override
  String get listenNotFoundMessage =>
      'ወደ ድምጹ ቀረብ ይበሉ ወይም ጸጥ ባለ ቦታ ይሞክሩ። ለአሁን በዚህ ስልክ ላይ ያሉ መዝሙሮች ብቻ ሊገኙ ይችላሉ።';

  @override
  String get listenDeniedTitle => 'ዜማ ማይክሮፎኑን መጠቀም አይችልም';

  @override
  String get listenDeniedMessage =>
      'መዝሙሮችን ለመለየት በስርዓት ቅንብሮች ውስጥ ማይክሮፎኑን ይፍቀዱ።';

  @override
  String get listenOpenSettings => 'ቅንብሮችን ክፈት';

  @override
  String get listenNothingTitle => 'መዝሙሮችዎን በማዘጋጀት ላይ';

  @override
  String get listenNothingMessage =>
      'ዜማ በዚህ ስልክ ላይ ያሉትን መዝሙሮች እንዲለያቸው እያዘጋጃቸው ነው። ከጥቂት ጊዜ በኋላ እንደገና ይሞክሩ።';

  @override
  String get listenPlayFromHere => 'ከዚህ አጫውት';

  @override
  String listenLibraryReady(int ready, int total) {
    return 'ከ$total መዝሙሮች $ready ለመለየት ዝግጁ ናቸው';
  }

  @override
  String listenLibraryReadyLeft(int ready, int total, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes ደቂቃዎች',
      one: '1 ደቂቃ',
    );
    return 'ከ$total መዝሙሮች $ready ዝግጁ ናቸው · ወደ $_temp0 ቀርቷል';
  }

  @override
  String get listenHintCloser => 'ስልክዎን ወደ ድምጹ ያቅርቡ';

  @override
  String get listenHintAlmost => 'ሊደርስ ነው…';

  @override
  String get listenAgain => 'እንደገና አዳምጥ';

  @override
  String get listenPrivacy => 'ምንም ነገር አይቀረጽም ወይም አይላክም';

  @override
  String listenNowAt(String position) {
    return 'አሁን በ $position';
  }

  @override
  String listenLibraryAllReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝሙሮች ለመለየት ዝግጁ ናቸው',
      one: '1 መዝሙር ለመለየት ዝግጁ ነው',
    );
    return '$_temp0';
  }

  @override
  String get listenDetailsTitle => 'መዝሙሮችን በማዘጋጀት ላይ';

  @override
  String get listenDetailsMessage =>
      'ዜማ እንዴት እንደሚሰማ ለመማር እያንዳንዱን መዝሙር አንድ ጊዜ ያነባል። ከዚህ ገጽ መውጣት ይችላሉ፤ ዜማ ክፍት እስከሆነ ድረስ ይቀጥላል።';

  @override
  String get listenDetailsReady => 'ዝግጁ';

  @override
  String get listenDetailsReading => 'እያንዳንዱን መዝሙር ማንበብ';

  @override
  String get listenDetailsFingerprinting => 'እያንዳንዱን መዝሙር መማር';

  @override
  String get listenDetailsAtOnce => 'በአንድ ጊዜ የሚዘጋጁ መዝሙሮች';

  @override
  String get listenDetailsCores => 'የፕሮሰሰር ኮሮች';

  @override
  String get listenDetailsBatterySaver => 'የባትሪ ቆጣቢ';

  @override
  String get listenDetailsOn => 'በርቷል';

  @override
  String get listenDetailsOff => 'ጠፍቷል';

  @override
  String get listenDetailsDecoder => 'ዲኮደር';

  @override
  String get listenDetailsBatterySaverTip =>
      'የባትሪ ቆጣቢ ይህንን ያዘገየዋል። ስልኩን ቻርጅ ማድረግ ወይም የባትሪ ቆጣቢውን ማጥፋት ያፈጥነዋል።';

  @override
  String listenDetailsSeconds(String seconds) {
    return '$seconds ሰ';
  }

  @override
  String listenDetailsReadyCount(int ready, int total) {
    return '$ready ከ $total';
  }

  @override
  String get listenLoading => 'በመዘጋጀት ላይ…';

  @override
  String get listenDetailsUnreadable => 'ማንበብ አልተቻለም';

  @override
  String get listenFailedTitle => 'ማዳመጥ አልተቻለም';

  @override
  String get listenFailedMessage =>
      'ሌላ መተግበሪያ ማይክሮፎኑን እየተጠቀመ ሊሆን ይችላል። ከጥቂት ጊዜ በኋላ እንደገና ይሞክሩ።';

  @override
  String get listenShowLyrics => 'ግጥም አሳይ';

  @override
  String get listenResync => 'እንደገና አመሳስል';

  @override
  String get listenResyncFailed => 'መዝሙሩን መስማት አልተቻለም። ግጥሞቹ ቦታቸውን ይይዛሉ።';

  @override
  String get keepListening => 'ማዳመጥ ቀጥል';

  @override
  String get keepListeningAbout =>
      'ዜማ በየጥቂት ሰከንዶች ያዳምጣል እና እያንዳንዱ መዝሙር ሲጫወት ይከተላል፣ ማያ ገጹ ቢጠፋም እንኳ። በራሱ ይቆማል።';

  @override
  String get keepListeningAboutOpen =>
      'ዜማ ክፍት ሆኖ እስከቆየ ድረስ በየጥቂት ሰከንዶች ያዳምጣል እና እያንዳንዱ መዝሙር ሲጫወት ይከተላል። በራሱ ይቆማል።';

  @override
  String keepListeningMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes ደቂቃዎች',
      one: '1 ደቂቃ',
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
    return 'እስከ $time';
  }

  @override
  String keepListeningOn(String time) {
    return 'እስከ $time ማዳመጥ ቀጥል';
  }

  @override
  String get keepListeningStop => 'አቁም';

  @override
  String get keepListeningWaiting => 'መዝሙሮችን በማዳመጥ ላይ';

  @override
  String get keepListeningTimeUp => 'ማዳመጥ መቀጠል አብቅቷል፦ ሰዓቱ አልቋል';

  @override
  String get keepListeningMicrophone =>
      'ማዳመጥ መቀጠል ቆሟል፦ ማይክሮፎኑ መስራቱን አቁሟል፣ ምናልባት ለጥሪ ወይም ለሌላ መተግበሪያ';

  @override
  String get listenUnsure =>
      'ይህ ክፍል በመዝሙሩ ውስጥ ይደገማል፣ ስለዚህ ቦታው ትክክል ላይሆን ይችላል። ለማረጋገጥ እንደገና ያመሳስሉ።';

  @override
  String get listenSongEnded => 'መዝሙሩ አልቋል';

  @override
  String get playerNothingTitle => 'ምንም እየተጫወተ አይደለም';

  @override
  String get playerNothingMessage =>
      'ከቤተ መዛግብትዎ መዝሙር ያጫውቱ፣ ወይም በአካባቢዎ የሚጫወተውን መዝሙር ለማግኘት ዜማ እንዲያዳምጥ ያድርጉ።';

  @override
  String get listenHistoryTitle => 'ታሪክ';

  @override
  String get listenHistoryEmptyTitle => 'ገና መዝሙሮች የሉም';

  @override
  String get listenHistoryEmptyMessage =>
      'ማዳመጥ የለያቸው መዝሙሮች እዚህ ይታያሉ። በዚህ ስልክ ላይ ይቆያሉ።';

  @override
  String get listenHistoryClear => 'ሁሉንም አጽዳ';

  @override
  String get listenHistoryClearTitle => 'ታሪኩ ይጽዳ?';

  @override
  String get listenHistoryClearMessage =>
      'እያንዳንዱ መዝሙር ከታሪክ ይወገዳል። መዝሙሮቹ በቤተ መዛግብትዎ ውስጥ ይቆያሉ።';

  @override
  String get listenHistoryRemove => 'ከታሪክ አስወግድ';

  @override
  String listenHistoryAt(String date, String time) {
    return '$date፣ $time';
  }

  @override
  String get listenOpenInApp => 'በዜማ ውስጥ ክፈት';

  @override
  String get listenAddThisSong => 'ይህን መዝሙር ጨምር';

  @override
  String get detectedWrongSong => 'ሌላ መዝሙር ነው?';

  @override
  String get detectedChooseTitle => 'የትኛው መዝሙር እየተጫወተ ነው?';

  @override
  String get settingsSectionOtherApps => 'ሌሎች መተግበሪያዎች';

  @override
  String get detectionSettingsTitle => 'መለየት እና ተንሳፋፊ ግጥም';

  @override
  String get detectionSectionPermissions => 'ፈቃዶች';

  @override
  String get detectionPermissionNotifications => 'የማሳወቂያ መዳረሻ';

  @override
  String get detectionPermissionOverlay => 'በሌሎች መተግበሪያዎች ላይ አሳይ';

  @override
  String get detectionPermissionMicrophone => 'ማይክሮፎን';

  @override
  String get detectionPermissionAllowed => 'ተፈቅዷል';

  @override
  String get detectionPermissionFix => 'አስተካክል';

  @override
  String get detectionSectionDetection => 'መለየት';

  @override
  String get detectionEnabled => 'በሌሎች መተግበሪያዎች ውስጥ ያሉ መዝሙሮችን ለይ';

  @override
  String get detectionShowAs => 'ግጥሙን እንደዚህ አሳይ';

  @override
  String get detectionShowBubble => 'ትንሽ አረፋ';

  @override
  String get detectionShowBar => 'የግጥም አሞሌ';

  @override
  String get detectionSectionAppearance => 'ተንሳፋፊ ግጥም';

  @override
  String get detectionSectionMatching => 'ማዛመድ';

  @override
  String get detectionClearMatches => 'የተመዘገቡ ማዛመዶችን አጽዳ';

  @override
  String get detectionClearMatchesTitle => 'የተመዘገቡ ማዛመዶች ይጽዱ?';

  @override
  String get detectionClearMatchesMessage =>
      'ለቪዲዮዎች የሰጧቸው መልሶች እና የሰዓት ለውጦች ይረሳሉ፣ ስለዚህ ዜማ እንደገና ሊጠይቅ ይችላል።';

  @override
  String get detectionSectionIdentification => 'መለየት';

  @override
  String get detectionClearListenHistory => 'የማዳመጥ ታሪክን አጽዳ';

  @override
  String get detectionClearListenHistoryTitle => 'የማዳመጥ ታሪክ ይጽዳ?';

  @override
  String get detectionClearListenHistoryMessage =>
      'በማዳመጥ የለዩዋቸው መዝሙሮች ከታሪክ ይወገዳሉ።';

  @override
  String get detectionClear => 'አጽዳ';

  @override
  String get detectionPrivacy =>
      'ዜማ በእነዚህ መተግበሪያዎች ውስጥ የሚጫወተውን ርዕስ እና ቦታ ብቻ ያነባል። በድምጽ ሲለይ፣ ከስልክዎ የሚወጡት የጣት አሻራዎች ብቻ ናቸው፣ ቅጂው በፍጹም አይወጣም።';

  @override
  String get detectionBackground => 'ዳራ';

  @override
  String detectionBackgroundNumber(int number) {
    return 'ዳራ $number';
  }

  @override
  String get detectionView => 'የተዘረጋ ግጥም';

  @override
  String get detectionViewFocus => 'አንድ ትልቅ መስመር';

  @override
  String get detectionViewList => 'ሁሉም መስመሮች';

  @override
  String get detectionPreviewLine => 'እየተዘመረ ያለው መስመር';

  @override
  String get detectionPreviewNext => 'ቀጣዩ መስመር';

  @override
  String get onboardingWelcomeTitle => 'ወደ ዜማ እንኳን በደህና መጡ';

  @override
  String get onboardingWelcomeMessage =>
      'መዝሙር እና በስልክዎ ላይ ያለው ሙዚቃ፣ ከግጥም ጋር። ቋንቋዎን ይምረጡ።';

  @override
  String get onboardingHowTitle => 'እንዴት እንደሚሰራ';

  @override
  String get onboardingHowMessage => 'ዜማ ለእርስዎ የሚያደርጋቸው ሶስት ነገሮች።';

  @override
  String get onboardingStepPlay => 'በስልክዎ ላይ ያሉትን መዝሙሮች ያጫውቱ';

  @override
  String get onboardingStepLyrics => 'ግጥሞቹ ሲዘመሩ ይከተሉ';

  @override
  String get onboardingStepOtherApps =>
      'በ YouTube ወይም Telegram መዝሙር እየተጫወቱ ነው? ዜማ ግጥሙን ከላይ ያንሳፍፋል';

  @override
  String get onboardingStepListen => 'በአቅራቢያዎ መዝሙር ሰምተዋል? እሱን ለማግኘት አዳምጥን ይንኩ';

  @override
  String get onboardingPermissionsTitle => 'መዳረሻ ፍቀድ';

  @override
  String get onboardingPermissionsMessage =>
      'እያንዳንዱ የዜማን አንድ ክፍል ያበራል። በኋላ በቅንብሮች ውስጥ መቀየር ይችላሉ።';

  @override
  String get onboardingPermissionMusic => 'የሙዚቃ ፋይሎች';

  @override
  String get onboardingPrivacy =>
      'ዜማ የድምጽ ፋይሎችዎን የሚያነበው እነሱን ለማጫወት ብቻ ነው። መዝሙርን በድምጽ ሲለዩ፣ ከስልክዎ የሚወጣው የጣት አሻራው ብቻ ነው።';

  @override
  String get onboardingNext => 'ቀጣይ';

  @override
  String get onboardingSkip => 'ዝለል';

  @override
  String get onboardingContinue => 'ቀጥል';

  @override
  String get onboardingSkipForNow => 'ለአሁን ዝለል';

  @override
  String get detectionShowOnTap => 'ስነካ ብቻ';

  @override
  String get homeNowDetected => 'አሁን የተገኘ';

  @override
  String get homeShowFloating => 'ተንሳፋፊ ግጥም አሳይ';

  @override
  String get homeOpenLyrics => 'ግጥም ክፈት';

  @override
  String homeDetectedAsk(String title) {
    return 'ይህ $title ነው?';
  }

  @override
  String get homeDetectedYes => 'አዎ';

  @override
  String get homeDetectedChoose => 'ሌላ ምረጥ';

  @override
  String detectedLyricsFrom(String app) {
    return '$appን በመከተል ላይ';
  }

  @override
  String detectedLyricsStopped(String app) {
    return '$app መጫወቱን አቁሟል';
  }

  @override
  String get detectionPermissionBattery => 'ከበስተጀርባ አሂድ';

  @override
  String get detectionSectionBackground => 'መለየት እንዲሰራ ያድርጉ';

  @override
  String get detectionBatterySteps => 'የባትሪ ቆጣቢ ደረጃዎች';

  @override
  String get detectionBatteryTitle => 'ዜማ እንዲሰራ ያድርጉ';

  @override
  String get detectionBatteryIntro =>
      'አንዳንድ ስልኮች ባትሪ ለመቆጠብ ከበስተጀርባ ያሉ መተግበሪያዎችን ያቆማሉ፣ ከዚያ ዜማ በሌሎች መተግበሪያዎች ውስጥ ያሉ መዝሙሮችን ያመልጠዋል። በስልክዎ ላይ፦';

  @override
  String get detectionBatteryOpen => 'ቅንብሮችን ክፈት';

  @override
  String get detectionBatteryXiaomi =>
      'ለዜማ Autostartን ያብሩ፣ ከዚያ በ Battery saver ውስጥ No restrictionsን ይምረጡ።';

  @override
  String get detectionBatterySamsung =>
      'በ Battery ውስጥ Background usage limitsን ይክፈቱ እና ዜማን ወደ Never sleeping apps ይጨምሩ።';

  @override
  String get detectionBatteryHuawei =>
      'በ App launch ውስጥ ለዜማ Manage automaticallyን ያጥፉ እና ሶስቱንም አማራጮች ይፍቀዱ።';

  @override
  String get detectionBatteryOppo =>
      'ዜማ በራሱ እንዲጀምር ይፍቀዱ፣ እና በ Battery ውስጥ ከበስተጀርባ እንቅስቃሴን ይፍቀዱ።';

  @override
  String get detectionBatteryVivo =>
      'ለዜማ Autostartን ያብሩ እና ከፍተኛ የበስተጀርባ ሃይል አጠቃቀምን ይፍቀዱ።';

  @override
  String get detectionBatteryOneplus =>
      'ዜማ በራሱ እንዲጀምር ይፍቀዱ፣ እና በ Battery optimization ውስጥ Don\'t optimizeን ይምረጡ።';

  @override
  String get detectionBatteryTranssion =>
      'በ Phone Master ውስጥ ለዜማ Auto-startን ያብሩ፣ እና ዜማን በቅርብ ጊዜ መተግበሪያዎች ውስጥ ይቆልፉት።';

  @override
  String get detectionBatteryOther =>
      'የዜማን የባትሪ አጠቃቀም ወደ Unrestricted ያድርጉ፣ እና ከበስተጀርባ እንዲጀምር ይፍቀዱለት።';

  @override
  String get listenSavedTitle => 'ከመስመር ውጭ ነዎት';

  @override
  String get listenSavedMessage =>
      'ዜማ የሰማውን አስቀምጧል እና መስመር ላይ ሲመለሱ ይፈልገዋል። መዝሙሩ በታሪክ ውስጥ ይታያል።';

  @override
  String get shareFingerprintsTitle => 'ሌሎች መዝሙሮችን እንዲለዩ ያግዙ?';

  @override
  String get shareFingerprintsMessage =>
      'ዜማ በቤተ መዛግብትዎ ውስጥ ያሉትን መዝሙሮች ትንሽ የጣት አሻራ ወደ ካታሎጉ መላክ ይችላል፣ ስለዚህ የሌሎች ሰዎች ተመሳሳይ መዝሙሮች ስማቸው በደንብ ባይጻፍም እንኳ ግጥማቸውን ያገኛሉ። ከስልክዎ የሚወጡት የጣት አሻራዎች ብቻ ናቸው፣ ድምጹ በፍጹም አይወጣም። ይህንን በቅንብሮች ውስጥ መቀየር ይችላሉ።';

  @override
  String get shareFingerprintsYes => 'አጋራ';

  @override
  String get shareFingerprintsNo => 'አሁን አይደለም';

  @override
  String get detectionShareFingerprints => 'የመዝሙሮቼን የጣት አሻራዎች አጋራ';

  @override
  String get reviewQueueFingerprints => 'ከቤተ መዛግብት የመጡ የጣት አሻራዎች';

  @override
  String reviewFingerprintDetail(
    int phones,
    String fileLength,
    String recordingLength,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      phones,
      locale: localeName,
      other: '$phones ስልኮች',
      one: '1 ስልክ',
    );
    return '$_temp0 · ፋይል $fileLength፣ ቅጂ $recordingLength';
  }

  @override
  String get reviewFingerprintPublish => 'የጣት አሻራን አትም';

  @override
  String get reviewFingerprintDrop => 'የጣት አሻራን ጣል';

  @override
  String get reviewFingerprintFailed =>
      'ያንን ማስቀመጥ አልተቻለም። ግንኙነትዎን ያረጋግጡ እና እንደገና ይሞክሩ።';

  @override
  String get detectionOfflineIndex => 'ከመስመር ውጭ የሚለዩ መዝሙሮች';

  @override
  String get detectionOfflineIndexNote =>
      'ማዳመጥ ያለ በይነመረብ እንዲያገኛቸው በዚህ ስልክ ላይ የሚቀመጡ የካታሎግ መዝሙሮች የጣት አሻራዎች። የቤተ መዛግብትዎ መዝሙሮች መጀመሪያ ይመጣሉ፣ ከዚያ በብዛት የተለዩት። በ Wi-Fi ይዘምናል።';

  @override
  String get detectionOfflineLibraryOnly => 'የእኔ ቤተ መዛግብት መዝሙሮች ብቻ';

  @override
  String detectionOfflineMegabytes(int megabytes) {
    return 'እስከ $megabytes MB';
  }

  @override
  String detectionOfflineCoverage(int songs, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      songs,
      locale: localeName,
      other: '$songs መዝሙሮች · $size',
      one: '1 መዝሙር · $size',
      zero: 'ገና ምንም የለም',
    );
    return '$_temp0';
  }

  @override
  String get editorHint => 'ግጥሙን እዚህ ይጻፉ ወይም ይለጥፉ።\n\nበአንቀጾች መካከል ባዶ መስመር ይተዉ።';

  @override
  String get editorSyncLine => 'ይህን መስመር አመሳስል';

  @override
  String get editorSyncBack => 'ወደ ቀዳሚው መስመር';

  @override
  String get editorSyncStart => 'መዝሙሩን ያጫውቱ፤ እያንዳንዱ መስመር ሲጀምር የታች ቀስቱን ይንኩ።';

  @override
  String get editorSyncDone =>
      'ሁሉም መስመሮች ተመሳስለዋል። መስመርን ለማንቀሳቀስ − እና + ይጠቀሙ፣ ወይም ከዚያ ለማጫወት ሰዓቱን ይንኩ።';

  @override
  String get editorPlayLine => 'ከዚህ መስመር ጀምሮ አጫውት';

  @override
  String get playerSyncInvite => 'ከሙዚቃው ጋር አብረው እንዲሄዱ እነዚህን ግጥሞች ያመሳስሉ።';

  @override
  String get playerSyncAction => 'ግጥሙን አመሳስል';

  @override
  String get editorSavedDraft => 'ስራዎ በዚህ ስልክ ላይ ተቀምጧል። በማንኛውም ጊዜ ካቆሙበት ይቀጥሉ።';

  @override
  String get draftResumeTitle => 'ረቂቅዎን ይቀጥሉ?';

  @override
  String get draftResumeBody =>
      'በዚህ መዝሙር ላይ ቀደም ብለው ጀምረዋል። ካቆሙበት ይቀጥሉ፣ ወይም ያንን ረቂቅ ሰርዘው እንደገና ይጀምሩ።';

  @override
  String get draftResumeContinue => 'ቀጥል';

  @override
  String get draftResumeStartOver => 'እንደገና ጀምር';

  @override
  String get editorLeaveTitle => 'ይህን ረቂቅ ያስቀምጡ?';

  @override
  String get editorLeaveKeep => 'ረቂቁን አስቀምጥ';

  @override
  String get contributeFieldGenre => 'ዘውግ (አማራጭ)';

  @override
  String get contributeFieldYear => 'ዓመት (አማራጭ)';

  @override
  String get contributeYearInvalid => 'እንደ 2004 ያለ ዓመት ያስገቡ።';

  @override
  String get fileTagsTitle => 'የሙዚቃ ፋይል';

  @override
  String get fileTagsNote =>
      'አማራጭ፦ ሌሎች የሙዚቃ መተግበሪያዎችም እንዲያሳዩት እነዚህን መረጃዎች በዚህ ስልክ ላይ ባለው የዘፈኑ ፋይል ውስጥም ይጻፉ። አንድሮይድ መጀመሪያ ይጠይቅዎታል።';

  @override
  String get fileTagsAlbumArtist => 'የአልበም አርቲስት';

  @override
  String get fileTagsYear => 'ዓመት';

  @override
  String get fileTagsGenre => 'ዘውግ';

  @override
  String get fileTagsTrack => 'ትራክ ቁ.';

  @override
  String get fileTagsDisc => 'ዲስክ ቁ.';

  @override
  String get fileTagsSave => 'በሙዚቃ ፋይሉ ላይ አስቀምጥ';

  @override
  String get fileTagsSaved => 'በሙዚቃ ፋይሉ ላይ ተቀምጧል።';

  @override
  String get fileTagsDenied => 'የሙዚቃ ፋይሉ አልተቀየረም።';

  @override
  String get fileTagsFailed => 'ይህን የሙዚቃ ፋይል መቀየር አልተቻለም።';

  @override
  String get playerMenuBackground => 'ዳራ';

  @override
  String get playerMenuMore => 'ተጨማሪ';

  @override
  String get playerBackgroundCover => 'የዘፈኑ ሽፋን';

  @override
  String playerBackgroundColor(int number) {
    return 'ቀለም $number';
  }

  @override
  String get lyricsNotSent => 'ገና አልተላከም';

  @override
  String get lyricsSendAction => 'ግጥሞቹን ላክ';

  @override
  String get contributionKindTranslation => 'ትርጉም';

  @override
  String get lyricsTranslate => 'ግጥሙን ተርጉም';

  @override
  String get lyricsTranslation => 'ትርጉም';

  @override
  String get lyricsTranslationOff => 'ጠፍቷል';

  @override
  String get translateLanguageTitle => 'ወደ ተርጉም';

  @override
  String get translateLanguageSearch => 'ቋንቋዎችን ፈልግ';

  @override
  String get translateLanguageNoMatch => 'የሚዛመድ ቋንቋ የለም';

  @override
  String get translateLanguageSuggested => 'የሚመከሩ';

  @override
  String get translateLanguageAll => 'ሁሉም ቋንቋዎች';

  @override
  String get translateLineHint => 'ትርጉም';

  @override
  String get translateNothingYet => 'መጀመሪያ ቢያንስ አንድ መስመር ተርጉም';

  @override
  String reviewTranslationInto(String language) {
    return 'ወደ $language';
  }

  @override
  String get reviewCheckTranslation => 'ትርጉሙ እያንዳንዱ መስመር የሚለውን ይገልጻል';

  @override
  String translateProgress(int done, int total) {
    return 'ከ$total መስመሮች $done ተተርጉመዋል';
  }

  @override
  String get translateInto => 'ወደ ተርጉም';

  @override
  String get lyricsTranslationNoneYet => 'ይህ መዝሙር እስካሁን ትርጉም የለውም።';

  @override
  String get lyricsTranslateAnother => 'ወደ ሌላ ቋንቋ ተርጉም';

  @override
  String get translateLanguageStarted => 'በዚህ ረቂቅ ውስጥ';

  @override
  String get translateSendTitle => 'የትኞቹን ትርጉሞች ልላክ?';

  @override
  String get translateSendBody => 'እያንዳንዱ ቋንቋ ለብቻው ይገመገማል።';

  @override
  String get songDelete => 'ሰርዝ';

  @override
  String get songDeleteTitle => 'ከስልክዎ ይሰረዝ?';

  @override
  String songDeleteMessage(String title) {
    return '“$title” ከዚህ ስልክ ይሰረዛል። ይህ መመለስ አይቻልም።';
  }

  @override
  String songDeleteManyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ዘፈኖች',
      one: '1 ዘፈን',
    );
    return '$_temp0 ከዚህ ስልክ ይሰረዛሉ። ይህ መመለስ አይቻልም።';
  }

  @override
  String get songDeleteFailed => 'ፋይሉን መሰረዝ አልተቻለም።';

  @override
  String get libraryTabGenres => 'ዘውጎች';

  @override
  String get unknownGenre => 'ያልታወቀ ዘውግ';

  @override
  String genreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ዘውጎች',
      one: '1 ዘውግ',
    );
    return '$_temp0';
  }

  @override
  String get genresEmptyTitle => 'ገና ዘውግ የለም';

  @override
  String get genresEmptyMessage => 'ዘፈኖች በፋይላቸው ውስጥ በተቀመጠው ዘውግ እዚህ ይታያሉ።';

  @override
  String get genreGoneTitle => 'ዘውጉ አልተገኘም';

  @override
  String get genreGoneMessage => 'ከዘፈኖችዎ ይህ ዘውግ ያለው የለም።';

  @override
  String get contributeSendLive => 'እንደላኩት ወዲያውኑ ይታተማል።';

  @override
  String contributeSendWaiting(int days) {
    return 'ማንም ችግር ካላገኘበት በ$days ቀናት ውስጥ ይታተማል።';
  }

  @override
  String get contributeSendReviewer =>
      'ይህ ክፍል ተቆልፏል፤ ስለዚህ ገምጋሚ መጀመሪያ ለውጥዎን ያያል።';

  @override
  String get myContributionsUndone => 'የተቀለበሰ';

  @override
  String myContributionsGoesLive(String date) {
    return '$date ይታተማል';
  }

  @override
  String get myContributionsReviewerLocked => 'ገምጋሚ መጀመሪያ ያየዋል፤ መዝሙሩ ተቆልፏል።';

  @override
  String get myContributionsReviewerStale =>
      'ገምጋሚ መጀመሪያ ያየዋል፤ ከጀመሩ በኋላ መዝሙሩ ተቀይሯል።';

  @override
  String get myContributionsReviewerDuplicate =>
      'ገምጋሚ መጀመሪያ ያየዋል፤ መዝሙሩ ቀድሞ በዜማ ውስጥ ሊኖር ይችላል።';

  @override
  String get myContributionsReviewerObjection =>
      'ገምጋሚ መጀመሪያ ያየዋል፤ አንድ ሰው ችግር አግኝቶበታል።';

  @override
  String get myContributionsUndo => 'ቀልብስ';

  @override
  String get myContributionsUndoTitle => 'ይህን ለውጥ ይቀልብሱ?';

  @override
  String get myContributionsUndoBody => 'መዝሙሩ ወደ ቀድሞው ሁኔታ ይመለሳል።';

  @override
  String get myContributionsUndoFailed => 'መቀልበስ አልተቻለም፤ መዝሙሩ ከዚያ በኋላ ተቀይሯል።';

  @override
  String contributionUndoneMessage(String title) {
    return '“$title” ተቀልብሷል።';
  }

  @override
  String get profileLevelNew => 'አዲስ አበርካች';

  @override
  String get profileLevelTrusted => 'የታመነ አበርካች';

  @override
  String get profileLevelReviewer => 'ገምጋሚ';

  @override
  String get profileLevelAdmin => 'አስተዳዳሪ';

  @override
  String profilePoints(int count) {
    return '$count ነጥቦች';
  }

  @override
  String get profileToTrusted => 'ታማኝ ለመሆን፣ ለውጦችዎ ወዲያውኑ እንዲታተሙ፦';

  @override
  String profileToTrustedPoints(int count) {
    return 'ተጨማሪ $count ነጥቦች';
  }

  @override
  String profileToTrustedAccepted(int count) {
    return 'ተጨማሪ $count የታተሙ አስተዋጽኦዎች';
  }

  @override
  String get profileToTrustedUndone => 'ያነሱ ውድቅ የተደረጉ ወይም የተቀለበሱ አስተዋጽኦዎች';

  @override
  String get pointsTitle => 'ነጥቦች';

  @override
  String get pointsEmpty => 'እስካሁን ነጥብ የለም። አስተዋጽኦዎችዎ ሲታተሙ ነጥብ ያገኛሉ።';

  @override
  String get pointsNewLyrics => 'አዲስ ግጥም';

  @override
  String get pointsSync => 'ማመሳሰል';

  @override
  String get pointsTranslation => 'ትርጉም';

  @override
  String get pointsCorrection => 'እርማት';

  @override
  String get pointsRecording => 'ቅጂ';

  @override
  String get pointsUndone => 'የተቀለበሰ';

  @override
  String get pointsRejected => 'ውድቅ የተደረገ';

  @override
  String get pointsReport => 'የተረጋገጠ ሪፖርት';

  @override
  String get wantedTitle => 'የሚፈለጉ';

  @override
  String get wantedHint => 'አድማጮች እገዛ የሚፈልጉባቸው መዝሙሮች።';

  @override
  String get wantedNeedsLyrics => 'በስልክዎ ላይ፣ ገና ግጥም የለውም';

  @override
  String get wantedSync => 'ማመሳሰል ያስፈልገዋል';

  @override
  String get wantedResync => 'ግጥሙ ተቀይሯል፤ አዲስ ማመሳሰል ያስፈልገዋል';

  @override
  String get wantedReported => 'ሪፖርት ተደርጓል፤ ማስተካከያ ያስፈልገዋል';

  @override
  String get wantedTranslation => 'ትርጉም ያስፈልገዋል';

  @override
  String get reportReasonWrongTranslation => 'የተሳሳተ ትርጉም';

  @override
  String get reviewWaitingTitle => 'ለመታተም በመጠባበቅ ላይ';

  @override
  String get reviewWaitingEmpty => 'የሚጠብቅ ምንም የለም።';

  @override
  String get reviewObject => 'ተቃውም';

  @override
  String get reviewObjectTitle => 'ምን ችግር አለበት?';

  @override
  String get reviewObjected => 'ወደ ገምጋሚ ተልኳል።';

  @override
  String get creditsTitle => 'ተሳታፊዎች';

  @override
  String get creditsTooltip => 'እነዚህን ግጥሞች ያዘጋጁ';

  @override
  String get creditsVerified => 'የተረጋገጡ ግጥሞች';

  @override
  String get creditsVerifiedNote => 'ተጠናቀው ተረጋግጠዋል። ለውጦች መጀመሪያ ወደ ገምጋሚ ይሄዳሉ።';

  @override
  String get creditsLyrics => 'ግጥም';

  @override
  String get creditsSync => 'ማመሳሰል';

  @override
  String creditsTranslation(String language) {
    return 'ትርጉም · $language';
  }

  @override
  String get contributeYoutubeSyncNote =>
      'ቀጥሎ ቪዲዮው በ YouTube ማጫወቻ ውስጥ ይጫወታል፤ መስመሮቹን በሰዓት ማመሳሰል ይችላሉ። እሱን በመጠቀም በ YouTube የአገልግሎት ውል ይስማማሉ።';

  @override
  String get youtubeTerms => 'የ YouTube ውል';

  @override
  String get googlePrivacy => 'የ Google ግላዊነት ፖሊሲ';

  @override
  String get contributeVideoOffline => 'ቪዲዮው ሊጫን አልቻለም። ግንኙነትዎን ያረጋግጡ።';

  @override
  String get contributeVideoNotFound =>
      'YouTube ይህን ቪዲዮ ሊያገኘው አልቻለም። የግል ወይም የተሰረዘ ሊሆን ይችላል።';

  @override
  String get contributeVideoNotEmbeddable =>
      'የዚህ ቪዲዮ ባለቤት በ YouTube ውስጥ ብቻ እንዲጫወት ፈቅዷል።';

  @override
  String get contributeVideoProblem => 'ይህ ቪዲዮ እዚህ ሊጫወት አይችልም።';

  @override
  String get tapSyncUseApp => 'የ YouTube መተግበሪያን ተጠቀም';

  @override
  String get tapSyncMessage =>
      'ቪዲዮው በ YouTube መተግበሪያ ውስጥ ይከፈታል፤ ከታች ትንሽ የዜማ መስኮት ይታያል። እያንዳንዱ መስመር ሲጀምር ቁልፉን ይጫኑ። ዜማ የሚያነበው የቪዲዮውን ርዕስ እና የደረሰበትን ሰዓት ብቻ ነው፣ በዚህ ስልክ ላይ። ሲጨርሱ ወደ ዜማ ይመለሱ።';

  @override
  String get tapSyncNeedsAccess =>
      'ይህ ቪዲዮው የት እንደደረሰ ለማየት የማሳወቂያ መዳረሻ፣ መስኮቱን ለማሳየት ደግሞ በሌሎች መተግበሪያዎች ላይ ማሳየት ያስፈልገዋል። ሁለቱንም ይፍቀዱ፣ ከዚያ እንደገና ይሞክሩ።';

  @override
  String get tapSyncStart => 'YouTube ክፈት';

  @override
  String get tapSyncWaiting => 'ቪዲዮውን በ YouTube ያጫውቱ';

  @override
  String get tapSyncUseVideo => 'ሌላ ቪዲዮ ነው? ትክክለኛው ከሆነ ይንኩ';

  @override
  String get tapSyncDone => 'ተጠናቋል። ወደ ዜማ ተመለስ';

  @override
  String get tapSyncClose => 'ማመሳሰል አቁም';

  @override
  String get homeDetectedUnknown => 'ዜማ ለዚህ ገና ግጥም የለውም።';

  @override
  String get homeDetectedFind => 'መዝሙሩን ፈልግ';

  @override
  String get homeFloatingOffTitle => 'ተንሳፋፊ ግጥም ጠፍቷል';

  @override
  String get homeFloatingOffBody =>
      'ግጥሞችን በ YouTube እና Telegram ላይ ለማሳየት ዜማ ሁለት ፈቃዶች ያስፈልጉታል።';

  @override
  String get homeFloatingOffSetUp => 'አዘጋጅ';

  @override
  String get actionNotNow => 'አሁን አይደለም';

  @override
  String get actionContinue => 'ቀጥል';

  @override
  String get notificationAccessMessage =>
      'ዜማ የማሳወቂያ መዳረሻን የሚጠቀመው YouTube፣ YouTube Music ወይም Telegram የትኛውን መዝሙር እያጫወተ እንደሆነ እና የደረሰበትን ሰዓት ለማየት ነው፣ ዜማ ተዘግቶ ባለበት ጊዜም ጭምር፣ ግጥሙን ለማሳየት። ይህ በስልክዎ ላይ ይቀራል። ዜማ የማሳወቂያዎችዎን ጽሑፍ ፈጽሞ አያነብም። በማንኛውም ጊዜ ማጥፋት ይችላሉ።';
}
