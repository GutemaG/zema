// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Oromo (`om`).
class AppLocalizationsOm extends AppLocalizations {
  AppLocalizationsOm([String locale = 'om']) : super(locale);

  @override
  String get appTitle => 'Zema';

  @override
  String get navHome => 'Fuula Duraa';

  @override
  String get navSearch => 'Barbaadi';

  @override
  String get navLibrary => 'Kuusaa';

  @override
  String get navContribute => 'Gumaachi';

  @override
  String get homeSettingsTooltip => 'Qindaa\'ina';

  @override
  String get comingSoonTitle => 'Dhiyootti ni dhufa';

  @override
  String get homeSearchTooltip => 'Barbaadi';

  @override
  String get homeShuffleAll => 'Hunda walmaki';

  @override
  String get homeContinueListening => 'Dhaggeeffachuu itti fufi';

  @override
  String homeResumeFrom(String position) {
    return 'Irraa $position itti fufi';
  }

  @override
  String get homeResume => 'Itti fufi';

  @override
  String get homeRecentlyPlayed => 'Dhiyootti kan taphataman';

  @override
  String get homeYourPlaylists => 'Tarreewwan taphaa kee';

  @override
  String get homeSeeAll => 'Hunda ilaali';

  @override
  String get searchScopeAll => 'Hunda';

  @override
  String get searchScopeSongs => 'Faarfannaawwan';

  @override
  String get searchScopeArtists => 'Faarfattoota';

  @override
  String get searchScopeAlbums => 'Albaamiiwwan';

  @override
  String get searchSeeAll => 'Hunda ilaali';

  @override
  String get searchRecentHeading => 'Barbaacha dhiyoo';

  @override
  String get searchClearRecent => 'Hunda qulqulleessi';

  @override
  String searchRemoveRecent(String query) {
    return '$query balleessi';
  }

  @override
  String get searchHintTitle => 'Faarfannaa barbaadi';

  @override
  String get searchHintMessage =>
      'Mata-duree, faarfataa ykn albaamiidhaan barbaadi. Kiiboordiin kamiyyuu ni hojjeta: “kidist” “ቅድስት” ni argata.';

  @override
  String get libraryAccessTitle => 'Muuziqaa bilbila kee irra jiru taphachiisi';

  @override
  String get libraryAccessMessage =>
      'Zema faayiloota sagalee kee tarreessuu fi taphachiisuuf hayyama barbaada. Faayiloota sagalee qofa dubbisa, waan biraa homaa hin dubbisu.';

  @override
  String get libraryAccessAllow => 'Hayyami';

  @override
  String get libraryAccessNotNow => 'Amma miti';

  @override
  String get libraryAccessDeniedTitle => 'Hayyamni muuziqaa cufameera';

  @override
  String get libraryAccessDeniedMessage =>
      'Muuziqaa kee arguu fi taphachiisuuf hayyama faayiloota sagalee kenni.';

  @override
  String get libraryAccessGrant => 'Hayyama kenni';

  @override
  String get libraryAccessSettingsMessage =>
      'Qindaa\'ina bilbila kee keessatti Zemaaf hayyama muuziqaa fi sagalee bani.';

  @override
  String get libraryAccessOpenSettings => 'Qindaa\'ina bani';

  @override
  String get libraryUnsupportedTitle => 'iOS irratti ammallee hin argamu';

  @override
  String get libraryUnsupportedMessage =>
      'Muuziqaa bilbila kee irra jiru taphachiisuun fooyya\'iinsa itti aanuun iPhone irratti ni dhufa.';

  @override
  String get libraryScanning => 'Bilbila kee irratti muuziqaa barbaadaa jira…';

  @override
  String get libraryScanFailedTitle => 'Muuziqaa kee dubbisuun hin danda\'amne';

  @override
  String get libraryScanFailedMessage =>
      'Faayiloota sagalee kee yeroo dubbisu rakkoon uumameera.';

  @override
  String get libraryScanFailedSnack => 'Kuusaa kee haaressuun hin danda\'amne';

  @override
  String get libraryEmptyTitle => 'Muuziqaan hin argamne';

  @override
  String get libraryEmptyMessage =>
      'Faarfannaawwan bilbila kee irratti kuufaman asitti mul\'atu.';

  @override
  String get unknownArtist => 'Faarfataa hin beekamne';

  @override
  String get unknownAlbum => 'Albaamii hin beekamne';

  @override
  String get actionTryAgain => 'Irra deebi\'ii yaali';

  @override
  String librarySongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfannaa $count',
      one: 'Faarfannaa 1',
    );
    return '$_temp0';
  }

  @override
  String get libraryTabTracks => 'Faarfannaa';

  @override
  String get libraryTabFolders => 'Uffataalee';

  @override
  String get libraryTabAlbums => 'Albaamiiwwan';

  @override
  String get libraryTabArtists => 'Faarfattoota';

  @override
  String get libraryTabFavorites => 'Jaallatamoo';

  @override
  String get libraryTabPlaylists => 'Tarree taphaa';

  @override
  String get librarySearchHint => 'Faarfannaa, faarfattoota, albaamii barbaadi';

  @override
  String get libraryClearSearch => 'Barbaacha qulqulleessi';

  @override
  String get libraryNoResultsTitle => 'Wanti argame hin jiru';

  @override
  String get libraryNoResultsMessage =>
      'Jecha biraa yaali ykn qubee isaa mirkaneessi.';

  @override
  String get librarySortTooltip => 'Tartiibessi';

  @override
  String get sortTitle => 'Mata-duree';

  @override
  String get sortArtist => 'Faarfataa';

  @override
  String get sortAlbum => 'Albaamii';

  @override
  String get sortDateAdded => 'Guyyaa itti dabalame';

  @override
  String get sortDuration => 'Dheerina';

  @override
  String get sortAscending => 'Gadiirraa ol';

  @override
  String get sortDescending => 'Olirraa gadi';

  @override
  String get actionPlay => 'Taphachiisi';

  @override
  String get actionShuffle => 'Walmaki';

  @override
  String get playerPlay => 'Taphachiisi';

  @override
  String get playerPause => 'Dhaabi';

  @override
  String get playerNext => 'Itti aanu';

  @override
  String get playerPrevious => 'Kan duraa';

  @override
  String get playerShuffleOn => 'Walmakuun banaadha';

  @override
  String get playerShuffleOff => 'Walmakuun cufaameera';

  @override
  String get playerRepeatOff => 'Irra deebi\'uun cufameera';

  @override
  String get playerRepeatAll => 'Hunda irra deebi\'i';

  @override
  String get playerRepeatOne => 'Tokko irra deebi\'i';

  @override
  String get playerClose => 'Cufi';

  @override
  String get playerNowPlaying => 'Amma taphachaa jira';

  @override
  String get playerOpen => 'Amma taphachaa jiru bani';

  @override
  String get playerSeek => 'Iddoo faarfannaa';

  @override
  String get playerNoLyricsInvite =>
      'Ammaaf walaloon hin jiru.\nIsin jalqaba itti dabalaa.';

  @override
  String get playerNoLyrics => 'Faarfannaa kanaaf walaloon hin jiru';

  @override
  String get playerFindingLyrics =>
      'Sagalee faarfannaatiin walaloo barbaadaa jira…';

  @override
  String get playbackChannelName => 'Taphachiisuu';

  @override
  String playerUnplayable(String title) {
    return '$title taphachiisuun hin danda\'amne';
  }

  @override
  String playerMiniLabel(String title, String artist) {
    return '$title, $artist';
  }

  @override
  String playerTrackPosition(String position, String duration) {
    return '$duration keessaa $position';
  }

  @override
  String get settingsTitle => 'Qindaa\'ina';

  @override
  String get settingsSectionGeneral => 'Waliigala';

  @override
  String get settingsSectionAbout => 'Waa\'ee';

  @override
  String get settingsLanguage => 'Afaan';

  @override
  String get settingsAppearance => 'Mul\'ata';

  @override
  String get themeModeSystem => 'Sirnaa';

  @override
  String get themeModeLight => 'Ifaa';

  @override
  String get themeModeDark => 'Dukkana';

  @override
  String get paletteNavy => 'Cuquliisa';

  @override
  String get paletteWine => 'Wayinii';

  @override
  String get settingsVersion => 'Fooyya\'iinsa';

  @override
  String get settingsLicenses => 'Hayyamoota madda banaa';

  @override
  String get settingsPrivacy => 'Imaammata dhuunfaa';

  @override
  String get settingsTerms => 'Haala itti fayyadamaa';

  @override
  String get settingsFeedback => 'Yaada ergi';

  @override
  String get feedbackKindPrompt => 'Waa\'ee maalii?';

  @override
  String get feedbackKindProblem => 'Rakkoon jira';

  @override
  String get feedbackKindIdea => 'Yaada haaraa';

  @override
  String get feedbackKindOther => 'Kan biraa';

  @override
  String get feedbackMessage => 'Ergaa kee';

  @override
  String get feedbackContact =>
      'Deebii argachuuf imeelii ykn bilbila (dirqama miti)';

  @override
  String get feedbackPrivacyNote =>
      'Lakkoofsa gosa appii, sirna bilbilaa fi afaan appii waliin ni ergina. Jecha icciitii hin galchin.';

  @override
  String get feedbackCrash => 'Bal\'ina cufamuu tasaa isa dhumaa dabali';

  @override
  String get feedbackCrashNote =>
      'Gosa dogoggoraa fi bakka appii keessatti itti uumame qofa.';

  @override
  String get feedbackCrashShow => 'Bal\'ina isaa ilaali';

  @override
  String get feedbackSend => 'Ergi';

  @override
  String get feedbackSent => 'Galatoomi! Yaada kee argannee jirra.';

  @override
  String get feedbackOffline =>
      'Walqunnamtiin hin jiru. Ergaan kee ammayyuu asuma jira; irra deebi\'ii yaali.';

  @override
  String get feedbackLimited =>
      'Yaada har\'aa isa ol\'aanaa ergiteerta. Boru irra deebi\'ii yaali.';

  @override
  String get feedbackFailed =>
      'Yaada kee erguun hin danda\'amne. Booda irra deebi\'ii yaali.';

  @override
  String get errorNotFoundTitle => 'Fuulli hin argamne';

  @override
  String get errorNotFoundMessage =>
      'Fuulli kun hin jiru. Itti fufuuf gara Fuula Duraatti deebi\'i.';

  @override
  String get actionGoHome => 'Gara Fuula Duraa deemi';

  @override
  String get actionDone => 'Xumurame';

  @override
  String get actionUndo => 'Deebisi';

  @override
  String get actionCancel => 'Haqi';

  @override
  String get actionSave => 'Olkaa\'i';

  @override
  String get queueTitle => 'Dabaree';

  @override
  String queueUpNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfannaawwan $count itti aanu',
      one: 'Faarfannaan 1 itti aana',
      zero: 'Itti aanee homtuu hin jiru',
    );
    return '$_temp0';
  }

  @override
  String get queueClear => 'Dabaree qulqulleessi';

  @override
  String queueRemoved(String title) {
    return '\"$title\" dabaree keessaa haqameera';
  }

  @override
  String get queueRemove => 'Dabaree keessaa haqi';

  @override
  String get queueReorder => 'Tartiibessuuf harkisi';

  @override
  String get sleepTitle => 'Sa\'aatii hirribaa';

  @override
  String sleepMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Daqiiqaa $minutes',
      one: 'Daqiiqaa 1',
    );
    return '$_temp0';
  }

  @override
  String get sleepEndOfSong => 'Dhuma faarfannaa kanaatti';

  @override
  String get sleepEndOfSongShort => 'Dhuma faarfannaa';

  @override
  String get sleepCustom => 'Kan biraa…';

  @override
  String get sleepCustomTitle => 'Sa\'aatii hirribaa kan biraa';

  @override
  String get sleepCustomLabel => 'Daqiiqaawwan';

  @override
  String sleepCustomRange(int min, int max) {
    return 'Daqiiqaa $min hanga $max galchi';
  }

  @override
  String sleepStopsIn(String time) {
    return '$time keessatti dhaabbata';
  }

  @override
  String get sleepStopsAtEndOfSong =>
      'Dhuma faarfannaa kanaa irratti dhaabbata';

  @override
  String get sleepCancel => 'Sa\'aaticha haqi';

  @override
  String get folderPhone => 'Bilbila';

  @override
  String get folderSdCard => 'Kaardii SD';

  @override
  String get folderHide => 'Uffataa dhoksi';

  @override
  String folderMenu(String name) {
    return 'Filannoo dabalataa ${name}f';
  }

  @override
  String folderHidden(String name) {
    return '\"$name\" dhokfameera';
  }

  @override
  String get foldersEmptyTitle => 'Uffataaleen hin jiran';

  @override
  String get foldersEmptyMessage =>
      'Uffataaleen bilbila kee irratti muuziqaa qaban asitti mul\'atu.';

  @override
  String get folderGoneTitle => 'Uffataan hin argamne';

  @override
  String get folderGoneMessage =>
      'Uffataan kun amma muuziqaa hin qabu. Dhokfamuu ykn duwwaa ta\'uu danda\'a.';

  @override
  String albumCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Albaamii $count',
      one: 'Albaamii 1',
    );
    return '$_temp0';
  }

  @override
  String get variousArtists => 'Faarfattoota adda addaa';

  @override
  String get sortAlbumName => 'Maqaa';

  @override
  String get sortYear => 'Bara';

  @override
  String get albumsEmptyTitle => 'Albaamiin hin jiru';

  @override
  String get albumsEmptyMessage =>
      'Albaamiiwwan faayiloota muuziqaa kee keessaa asitti mul\'atu.';

  @override
  String get albumGoneTitle => 'Albaamiin hin argamne';

  @override
  String get albumGoneMessage =>
      'Albaamiin kun si\'achi kuusaa kee keessa hin jiru.';

  @override
  String durationMinutes(int minutes) {
    return 'daq. $minutes';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return 'sa $hours daq $minutes';
  }

  @override
  String artistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfattoota $count',
      one: 'Faarfataa 1',
    );
    return '$_temp0';
  }

  @override
  String get artistAlbums => 'Albaamiiwwan';

  @override
  String get artistSongs => 'Faarfannaawwan';

  @override
  String get artistsEmptyTitle => 'Faarfattoonni hin jiran';

  @override
  String get artistsEmptyMessage =>
      'Faarfattoonni faayiloota muuziqaa kee keessaa asitti mul\'atu.';

  @override
  String get artistGoneTitle => 'Faarfataan hin argamne';

  @override
  String get artistGoneMessage =>
      'Faarfataan kun si\'achi kuusaa kee keessa hin jiru.';

  @override
  String get actionCreate => 'Uumi';

  @override
  String get actionDelete => 'Haqi';

  @override
  String songMenu(String title) {
    return 'Filannoo dabalataa ${title}f';
  }

  @override
  String get songPlayNext => 'Itti aansee taphachiisi';

  @override
  String songPlayingNext(String title) {
    return '\"$title\" itti aanee taphata';
  }

  @override
  String get songAddToQueue => 'Dabareetti dabali';

  @override
  String songAddedToQueue(String title) {
    return '\"$title\" dabareetti dabalameera';
  }

  @override
  String get songAddToPlaylist => 'Tarree taphaatti dabali';

  @override
  String get songFavorite => 'Jaallatamootti dabali';

  @override
  String get songUnfavorite => 'Jaallatamoo keessaa haqi';

  @override
  String songFavorited(String title) {
    return '\"$title\" jaallatamootti dabalameera';
  }

  @override
  String songUnfavorited(String title) {
    return '\"$title\" jaallatamoo keessaa haqameera';
  }

  @override
  String get songMatchLyrics => 'Walaloo walqabsiisi';

  @override
  String get songChangeLyrics => 'Walaloo jijjiiri';

  @override
  String get songUnlinkLyrics => 'Walaloo adda baasi';

  @override
  String songLyricsLinked(String title) {
    return 'Walaloon $title mul\'achaa jira';
  }

  @override
  String songLyricsUnlinked(String title) {
    return '${title}f walaloon hin jiru';
  }

  @override
  String get songGoToAlbum => 'Gara albaamii deemi';

  @override
  String get songGoToArtist => 'Gara faarfataa deemi';

  @override
  String get songHide => 'Faarfannaa dhoksi';

  @override
  String songHidden(String title) {
    return '\"$title\" dhokfameera';
  }

  @override
  String get songShare => 'Qoodi';

  @override
  String get songShareFailed =>
      'Faarfannaa kanaaf qooduu banuun hin danda\'amne';

  @override
  String get songShareLink => 'Geessituu walaloo qoodi';

  @override
  String get songShareLinkFailed => 'Qooduu banuun hin danda\'amne';

  @override
  String get songShareClip => 'Kiliippii qoodi';

  @override
  String get songShareCard => 'Kaardii walaloo qoodi';

  @override
  String get cardPreview => 'Dur-mul\'ata suuraa';

  @override
  String cardLinesHeading(int max) {
    return 'Sararoota, hanga $max';
  }

  @override
  String get cardShapeSquare => 'Iskuweerii';

  @override
  String get cardShapeTall => 'Dheeraa';

  @override
  String get cardTextSize => 'Hamma barreeffamaa';

  @override
  String get cardAlignLeft => 'Bitaa';

  @override
  String get cardOwnText => 'Barreeffama kee';

  @override
  String get cardOwnTextHint =>
      'Nagaa gaafannaa, maqaa ykn waan barbaadde dabali';

  @override
  String get cardShowLink => 'Liinkii kaardii irratti agarsiisi';

  @override
  String get cardMovePhoto => 'Suuraa sochoosuuf dur-mul\'ata irratti harkisi';

  @override
  String get cardPhotoFailed =>
      'Zema suuraa kana fayyadamuu hin danda\'u. Kan biraa yaali.';

  @override
  String get cardSaved => 'Gaalarii keessatti olkaa\'ameera';

  @override
  String get cardSaveFailed => 'Suuraa olkaa\'uun hin danda\'amne';

  @override
  String get clipTitle => 'Kiliippii qoodi';

  @override
  String get clipPreview => 'Dur-mul\'ata viidiyoo';

  @override
  String get clipPlay => 'Kiliippii taphachiisi';

  @override
  String get clipStop => 'Dhaabi';

  @override
  String get clipStartEarlier => 'Sekondii tokko dursii jalqabi';

  @override
  String get clipStartLater => 'Sekondii tokko boodatti jalqabi';

  @override
  String get clipEndEarlier => 'Sekondii tokko dursii xumuri';

  @override
  String get clipEndLater => 'Sekondii tokko boodatti xumuri';

  @override
  String get clipWithoutSong => 'Faarfannaa malee';

  @override
  String get clipWithoutSongHint =>
      'Sagalee malee, walaloo yeroon walsimu waliin, appiiwwan muuziqaa cufaniif.';

  @override
  String get clipLines => 'Sararoota';

  @override
  String clipLinesHint(int max) {
    return 'Walaloon kun yerootti hin qindaa\'in waan ta\'eef sararoonni filatte akka fuula tokkootti mul\'atu. Hanga $max.';
  }

  @override
  String get clipTabClip => 'Kiliippii';

  @override
  String get clipTabLook => 'Mul\'ata';

  @override
  String get clipReplayMotion => 'Jijjiirama sararaa irra deebi\'ii agarsiisi';

  @override
  String get clipLyricsStyle => 'Walaloo';

  @override
  String get clipStyleScroll => 'Socho\'aa';

  @override
  String get clipStyleLine => 'Sarara tokko';

  @override
  String get clipAnimation => 'Sochii';

  @override
  String get clipAnimationRise => 'Ol ka\'uu';

  @override
  String get clipAnimationFade => 'Dhaamsuu';

  @override
  String get clipAnimationZoom => 'Guddisuu';

  @override
  String get clipAnimationOutIn => 'Bahee seenuu';

  @override
  String get clipBackground => 'Duubbee';

  @override
  String get clipBackgroundSong => 'Halluuwwan faarfannaa';

  @override
  String get clipBackgroundCover => 'Haguuggii dhaamaa';

  @override
  String get clipBackgroundPhoto => 'Suuraa';

  @override
  String get clipBackgroundVideo => 'Viidiyoo';

  @override
  String clipVideoStart(String time) {
    return 'Viidiyoon $time irraa jalqaba';
  }

  @override
  String get clipVideoFailed =>
      'Zema viidiyoo kana fayyadamuu hin danda\'u. Kan biraa yaali.';

  @override
  String get clipVideoStill =>
      'Bilbilli kun yeroo kiliippii hojjetu viidiyoo kee taphachiisuu hin dandeenye, kanaaf suuraa hin sochoone qaba.';

  @override
  String get clipVideoSound => 'Sagalee viidiyoo';

  @override
  String get clipVideoSoundMuted => 'Cufaadha';

  @override
  String get clipVideoSoundUnder => 'Faarfannaa jalatti suuta dhaga\'ama';

  @override
  String get clipVideoSoundOnly => 'Sagalee viidiyoo qofa, faarfannaa malee';

  @override
  String get clipVideoNoSound => 'Viidiyoon kun sagalee hin qabu';

  @override
  String get clipVideoSoundFailed =>
      'Zema sagalee viidiyoo kiliippii kana keessatti fayyadamuu hin dandeenye.';

  @override
  String get clipBackgroundColor => 'Halluu';

  @override
  String get clipBackgroundMixed => 'Halluuwwan walmakaa';

  @override
  String get clipMixBlend => 'Makaa';

  @override
  String get clipMixGlow => 'Ifa';

  @override
  String get clipMixWaves => 'Dambalii';

  @override
  String clipColorNumber(int number) {
    return 'Halluu $number';
  }

  @override
  String get clipDim => 'Ifaafi dukkana';

  @override
  String clipDimPercent(int percent) {
    return '$percent%';
  }

  @override
  String get clipText => 'Barreeffama';

  @override
  String get clipTextSmall => 'Xiqqaa';

  @override
  String get clipTextMedium => 'Giddugaleessa';

  @override
  String get clipTextLarge => 'Guddaa';

  @override
  String get clipTextTop => 'Ol';

  @override
  String get clipTextCenter => 'Gidduu';

  @override
  String get clipDragToMove =>
      'Ykn walaloo dur-mul\'ata irratti harkisuun iddoo barbaaddetti kaa\'i';

  @override
  String get clipTextBottom => 'Gadi';

  @override
  String clipTextColorNumber(int number) {
    return 'Halluu barreeffamaa $number';
  }

  @override
  String get clipTransliteration => 'Qubee Laatiinii';

  @override
  String get clipDetails => 'Ibsa faarfannaa';

  @override
  String get clipDetailTitle => 'Mata-duree';

  @override
  String get clipDetailArtist => 'Faarfataa';

  @override
  String get clipDetailAlbum => 'Albaamii';

  @override
  String clipEditName(String name) {
    return '$name gulaali';
  }

  @override
  String get clipPictures => 'Suuraalee';

  @override
  String get clipAlbumPicture => 'Suuraa albaamii';

  @override
  String get clipArtistPicture => 'Suuraa faarfataa';

  @override
  String get clipPictureCover => 'Suuraa haguuggii';

  @override
  String get clipPictureNone => 'Homaa';

  @override
  String get clipPicturePhoto => 'Suuraa kee';

  @override
  String get clipPictureChoose => 'Suuraa filadhu';

  @override
  String get clipPictureClear => 'Suuraa haqi';

  @override
  String get clipMark => 'Mallattoo Zema';

  @override
  String get clipStart => 'Jalqaba';

  @override
  String get clipEnd => 'Xumura';

  @override
  String get clipStartAt => 'Kiliippiin yeroo itti jalqabu';

  @override
  String get clipEndAt => 'Kiliippiin yeroo itti xumuramu';

  @override
  String get clipStartAtLine => 'Yookaan sarara tokko irraa jalqabi';

  @override
  String get clipEndAfterLine => 'Yookaan sarara tokko booda xumuri';

  @override
  String get clipMinutes => 'daq';

  @override
  String get clipSeconds => 'sek';

  @override
  String clipUseTime(String time) {
    return '$time fayyadami';
  }

  @override
  String clipLength(int seconds) {
    return 'Dheerina: sek $seconds';
  }

  @override
  String clipLengthChoice(int seconds) {
    return 'sek $seconds';
  }

  @override
  String get clipMake => 'Viidiyoo hojjedhu';

  @override
  String clipMaking(int percent) {
    return 'Viidiyoo hojjechaa jira… $percent%';
  }

  @override
  String get clipFailed =>
      'Viidiyoo hojjechuun hin danda\'amne. Irra deebi\'ii yaali.';

  @override
  String get clipShare => 'Qoodi';

  @override
  String get clipShareFailed => 'Qooduu banuun hin danda\'amne';

  @override
  String get clipSave => 'Olkaa\'i';

  @override
  String get clipSaveFailed => 'Viidiyoo olkaa\'uun hin danda\'amne';

  @override
  String get clipCopyright =>
      'Appiiwwan tokko tokko viidiyoowwan muuziqaa mirga waraabbi qaban sagalee cufu ykn haqu.';

  @override
  String get favoritesEmptyTitle => 'Ammallee jaallatamaan hin jiru';

  @override
  String get favoritesEmptyMessage =>
      'Amma taphachaa jiru irratti mallattoo onnee tuqi, ykn baafata faarfannaa keessaa \"Jaallatamootti dabali\" filadhu.';

  @override
  String get playlistNew => 'Tarree taphaa haaraa';

  @override
  String get playlistCreate => 'Tarree taphaa uumi';

  @override
  String get playlistCreateHint =>
      'Faarfannaawwan guyyaa ayyaanaa ykn tajaajilaaf ta\'an walitti qabi';

  @override
  String get playlistRename => 'Maqaa tarree taphaa jijjiiri';

  @override
  String get playlistName => 'Maqaa';

  @override
  String get playlistDescription => 'Ibsa (filannoo)';

  @override
  String get playlistNameRequired => 'Maqaa galchi';

  @override
  String get playlistNameTaken => 'Maqaa kanaan tarree taphaa duraan qabda';

  @override
  String playlistMenu(String name) {
    return 'Filannoo dabalataa ${name}f';
  }

  @override
  String get playlistDelete => 'Tarree taphaa haqi';

  @override
  String get playlistDeleteTitle => 'Tarreen taphaa haqamuu?';

  @override
  String playlistDeleteMessage(String name) {
    return '\"$name\" ni haqama. Faarfannaawwan bilbila kee irratti hafu.';
  }

  @override
  String get playlistGoneTitle => 'Tarreen taphaa hin argamne';

  @override
  String get playlistGoneMessage => 'Tarreen taphaa kun haqameera.';

  @override
  String get playlistAddSongs => 'Faarfannaa dabali';

  @override
  String get playlistEmptyTitle => 'Ammallee faarfannaan hin jiru';

  @override
  String get playlistEmptyMessage =>
      'Kuusaa kee keessaa faarfannaawwan filachuuf \"Faarfannaa dabali\" tuqi.';

  @override
  String get playlistRemove => 'Tarree taphaa keessaa haqi';

  @override
  String playlistRemoved(String title) {
    return '\"$title\" tarree taphaa keessaa haqameera';
  }

  @override
  String playlistAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfannaa $count dabali',
      one: 'Faarfannaa 1 dabali',
      zero: 'Faarfannaa dabali',
    );
    return '$_temp0';
  }

  @override
  String get playlistInPlaylist => 'Duraan tarree taphaa keessa jira';

  @override
  String selectionCount(int count) {
    return '$count filatamaniiru';
  }

  @override
  String get selectionClose => 'Filannoo xumuri';

  @override
  String get selectionSelectAll => 'Hunda filadhu';

  @override
  String selectionAddToPlaylistTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfannaa $count tarree taphaatti dabali',
      one: 'Faarfannaa 1 tarree taphaatti dabali',
    );
    return '$_temp0';
  }

  @override
  String selectionAddedToPlaylist(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfannaawwan $count ${name}tti dabalamaniiru',
      one: 'Faarfannaan 1 ${name}tti dabalameera',
      zero: 'Hundi duraan $name keessa jiru',
    );
    return '$_temp0';
  }

  @override
  String selectionAddedToQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfannaawwan $count dabareetti dabalamaniiru',
      one: 'Faarfannaan 1 dabareetti dabalameera',
    );
    return '$_temp0';
  }

  @override
  String selectionFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfannaawwan $count jaallatamootti dabalamaniiru',
      one: 'Faarfannaan 1 jaallatamootti dabalameera',
    );
    return '$_temp0';
  }

  @override
  String selectionUnfavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfannaawwan $count jaallatamoo keessaa haqamaniiru',
      one: 'Faarfannaan 1 jaallatamoo keessaa haqameera',
    );
    return '$_temp0';
  }

  @override
  String selectionHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfannaawwan $count dhokfamaniiru',
      one: 'Faarfannaan 1 dhokfameera',
    );
    return '$_temp0';
  }

  @override
  String get autoPlaylistsHeading => 'Tarreewwan taphaa ofumaa';

  @override
  String get autoRecentlyAdded => 'Dhiyootti kan dabalaman';

  @override
  String get autoMostPlayed => 'Baay\'ee kan taphataman';

  @override
  String get autoRecentlyPlayed => 'Dhiyootti kan taphataman';

  @override
  String get autoRecentlyAddedEmptyTitle => 'Wanti haaraan hin jiru';

  @override
  String get autoRecentlyAddedEmptyMessage =>
      'Faarfannaawwan guyyoota 30 darban keessatti bilbila keetti dabalaman asitti mul\'atu.';

  @override
  String get autoPlayedEmptyTitle => 'Ammallee homtuu hin taphatamne';

  @override
  String get autoMostPlayedEmptyMessage =>
      'Faarfannaawwan baay\'ee taphachiiftu asitti mul\'atu.';

  @override
  String get autoRecentlyPlayedEmptyMessage =>
      'Faarfannaawwan taphachiiftu kan dhiyoo dursa ta\'ee asitti mul\'atu.';

  @override
  String get settingsSectionLibrary => 'Kuusaa';

  @override
  String get settingsHiddenFolders => 'Uffataalee dhokfaman';

  @override
  String get settingsHiddenSongs => 'Faarfannaawwan dhokfaman';

  @override
  String get settingsRescan => 'Kuusaa irra deebi\'ii sakatta\'i';

  @override
  String get settingsRescanning => 'Sakatta\'aa jira…';

  @override
  String settingsRescanDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfannaawwan $count argamaniiru',
      one: 'Faarfannaan 1 argameera',
    );
    return '$_temp0';
  }

  @override
  String get settingsMinDuration => 'Sagalee kanaa gadi ta\'e bira darbi';

  @override
  String get settingsOff => 'Cufame';

  @override
  String settingsSeconds(int seconds) {
    return 'sek $seconds';
  }

  @override
  String get actionUnhide => 'Mul\'isi';

  @override
  String get hiddenFoldersEmptyTitle => 'Uffataaleen dhokfaman hin jiran';

  @override
  String get hiddenFoldersEmptyMessage =>
      'Kuusaa → Uffataalee keessatti baafata isaa irraa uffataa dhoksi.';

  @override
  String get hiddenSongsEmptyTitle => 'Faarfannaawwan dhokfaman hin jiran';

  @override
  String get hiddenSongsEmptyMessage => 'Faarfannaa baafata isaa irraa dhoksi.';

  @override
  String get settingsSectionPlayback => 'Taphachiisuu';

  @override
  String get settingsSleepDefault => 'Durtii sa\'aatii hirribaa';

  @override
  String get settingsNone => 'Homaa';

  @override
  String get settingsPauseOnUnplug => 'Maayikiin gurraa yoo buqqa\'u dhaabi';

  @override
  String get settingsInterruptions => 'Yeroo appiin biraa sagalee dhageessisu';

  @override
  String get settingsInterruptionsPause => 'Dhaabi';

  @override
  String get settingsInterruptionsDuck => 'Sagalee hir\'isi';

  @override
  String get settingsInterruptionsNote => 'Bilbiltoonni yeroo hunda dhaabu.';

  @override
  String get settingsGapless => 'Addaan cituu malee taphachiisi';

  @override
  String get playerShowLyrics => 'Walaloo agarsiisi';

  @override
  String get playerShowArtwork => 'Suuraa haguuggii agarsiisi';

  @override
  String get lyricsChorus => 'Deebii';

  @override
  String get lyricsInstrumental => 'Muuziqaa qofa';

  @override
  String get lyricsShowTransliteration => 'Qubee Laatiinii agarsiisi';

  @override
  String get lyricsTextSize => 'Hanga barreeffamaa';

  @override
  String get lyricsTextSmaller => 'Xiqqeessi';

  @override
  String get lyricsTextLarger => 'Guddisi';

  @override
  String get lyricsSyncOffset => 'Yeroo walsimsiisaa';

  @override
  String get lyricsOffsetEarlier => 'Sararoota dursii agarsiisi';

  @override
  String get lyricsOffsetLater => 'Sararoota boodatti agarsiisi';

  @override
  String get lyricsOffsetReset => 'Yeroo deebisii jalqabi';

  @override
  String get songFloatLyrics => 'Walaloo bololi\'aa';

  @override
  String get songFloatLyricsAllow =>
      'Zema appiiwwan biroo irratti akka mul\'atu hayyami, sana booda irra deebi\'ii yaali';

  @override
  String get settingsFloatLyrics =>
      'Yeroon Zema keessaa bahu walaloo bololiisi';

  @override
  String get songViewLyrics => 'Walaloo ilaali';

  @override
  String get searchScopeLyrics => 'Walaloo';

  @override
  String get songDetailLyricsTab => 'Walaloo';

  @override
  String get songDetailInfoTab => 'Odeeffannoo';

  @override
  String get songDetailNotOnPhone => 'Bilbila kana irratti hin jiru';

  @override
  String get songPlayVideo => 'Viidiyoo taphachiisi';

  @override
  String get songAddVideoLink => 'Geessituu YouTube dabali';

  @override
  String get songDetailAlbum => 'Albaamii';

  @override
  String get songDetailArtist => 'Faarfataa';

  @override
  String get songDetailSource => 'Madda';

  @override
  String get songSourceBundled => 'Fakkeenya waliin dhufe';

  @override
  String get songSourceLocal => 'Bilbila kee';

  @override
  String get lyricsVerse => 'Bo\'oo';

  @override
  String lyricsRepeat(String section, int count) {
    return '$section × $count';
  }

  @override
  String get settingsSectionLyrics => 'Walaloo';

  @override
  String get settingsLyricsDefaultOffset => 'Durtii yeroo walsimsiisaa';

  @override
  String get settingsLyricsDefaultOffsetNote =>
      'Faarfannaawwan Amma taphachaa jiru keessatti sirreessite yeroo mataa isaanii qabatu.';

  @override
  String get catalogRefreshFailed =>
      'Tarree faarfannaa haaressuun hin danda\'amne. Quunnamtii kee mirkaneessi.';

  @override
  String get catalogNotConfigured =>
      'Tarreen faarfannaa ijaarsa kana keessatti hin argamu.';

  @override
  String get lyricsOfflineTitle => 'Intarneetii hin qabdu';

  @override
  String get lyricsOfflineMessage =>
      'Walaloon kun ammallee hin buufamne. Intarneetii waliin walqabsiisii irra deebi\'ii yaali.';

  @override
  String get lyricsLoadFailedTitle => 'Walaloo fe\'uun hin danda\'amne';

  @override
  String get lyricsLoadFailedMessage =>
      'Walaloo kana fiduu irratti rakkoon uumameera. Yeroo muraasa booda irra deebi\'ii yaali.';

  @override
  String get lyricsPreviewOffline =>
      'Intarneetii malee: walaloon kun ammallee hin buufamne';

  @override
  String get searchCatalogOffline =>
      'Intarneetii malee: walaloo bilbila kana irratti kuufaman agarsiisaa jira';

  @override
  String get searchCatalogFailed => 'Galmee barbaaduun hin danda\'amne';

  @override
  String get settingsLyricsDownloaded => 'Walaloo buufaman';

  @override
  String settingsLyricsDownloadedValue(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfannaa $count',
      one: 'Faarfannaa 1',
    );
    return '$_temp0 · $size';
  }

  @override
  String get settingsLyricsDownloadedNone => 'Ammallee homtuu hin jiru';

  @override
  String get settingsLyricsDownloadAll =>
      'Intarneetii malee itti fayyadamuuf walaloo hunda buusi';

  @override
  String get settingsLyricsDownloadChecking =>
      'Tarree faarfannaa sakatta\'aa jira…';

  @override
  String settingsLyricsDownloadProgress(int done, int total) {
    return '$total keessaa $done';
  }

  @override
  String get settingsLyricsDownloadDone => 'Walaloon hundi buufamaniiru';

  @override
  String settingsLyricsDownloadCancelled(int done, int total) {
    return 'Haqameera: $total keessaa $done olkaa\'ameera';
  }

  @override
  String settingsLyricsDownloadOffline(int done, int total) {
    return 'Dhaabbateera: quunnamtii kee mirkaneessi. $total keessaa $done olkaa\'ameera';
  }

  @override
  String settingsLyricsDownloadFailed(int done, int total) {
    return 'Dhaabbateera: rakkoon uumameera. $total keessaa $done olkaa\'ameera';
  }

  @override
  String get settingsLyricsDownloadUnavailable =>
      'Ijaarsa kana keessatti hin argamu';

  @override
  String get settingsLyricsClear => 'Walaloo buufaman qulqulleessi';

  @override
  String get settingsLyricsClearTitle => 'Walaloon buufaman haqamu?';

  @override
  String get settingsLyricsClearMessage =>
      'Yeroo intarneetii irratti bantu faarfannaawwan irra deebi\'anii buufamu. Faarfannaawwan walqabsiifte akkuma walqabatanitti turu.';

  @override
  String get settingsLyricsClearConfirm => 'Qulqulleessi';

  @override
  String get songDetailRecordingsTab => 'Waraabbiiwwan';

  @override
  String get songDetailMoreOptions => 'Filannoo dabalataa';

  @override
  String get songRecordingsEmpty => 'Ammallee waraabbiin hin jiru';

  @override
  String get songRecordingSynced => 'Kan walsime';

  @override
  String get songRecordingTextOnly => 'Barreeffama qofa';

  @override
  String get songRecordingUsed => 'Walaloof kan oole';

  @override
  String get reportLyrics => 'Walaloo dogoggoraa gabaasi';

  @override
  String get reportReasonPrompt => 'Maaltu dogoggore?';

  @override
  String get reportReasonWrongWords => 'Jechoota dogoggoraa';

  @override
  String get reportReasonWrongTiming => 'Yeroo dogoggoraa';

  @override
  String get reportReasonWrongSong => 'Faarfannaa dogoggoraa';

  @override
  String get reportReasonOther => 'Kan biraa';

  @override
  String get reportNote => 'Yaadannoo (filannoo)';

  @override
  String get reportSend => 'Ergi';

  @override
  String get reportSent => 'Galatoomi, ni ilaalla';

  @override
  String get reportQueued => 'Intarneetii hin qabdu, kanaafuu booda ergama';

  @override
  String get reportLimited =>
      'Gabaasa har\'aa isa ol\'aanaa ergiteerta. Boru irra deebi\'ii yaali.';

  @override
  String get reportFailed => 'Gabaasa erguun hin danda\'amne';

  @override
  String get accountChoiceTitle => 'Baga gara Zema nagaan dhuftan';

  @override
  String get accountChoiceMessage =>
      'Akkaawuntii malee wanti hundi ni hojjeta. Caalaatti argachuuf Google\'n seeni:';

  @override
  String get accountBenefitContribute =>
      'Nama hundaaf walaloo dabaliitii sirreessi';

  @override
  String get accountBenefitBackup =>
      'Jaallatamoo, tarree taphaa fi qindaa\'ina kee kuufadhu';

  @override
  String get accountBenefitRestore => 'Bilbila haaraa irratti deebifadhu';

  @override
  String get accountContinueAsGuest => 'Akka keessummaatti itti fufi';

  @override
  String get accountSignIn => 'Seeni';

  @override
  String get signInTitle => 'Seeni';

  @override
  String get signInHeading => 'Gara Zema seeni';

  @override
  String get signInWithGoogle => 'Google\'n itti fufi';

  @override
  String get signInGoogleNote =>
      'Maqaa fi suuraan Google kee piroofaayilii keetiif oolu. Booda maqaa jijjiiruu dandeessa.';

  @override
  String get signInOffline =>
      'Quunnamtiin hin jiru. Yeroo intarneetii argattu irra deebi\'ii yaali.';

  @override
  String get signInFailed => 'Seenuun hin danda\'amne. Irra deebi\'ii yaali.';

  @override
  String get homeProfileTooltip => 'Piroofaayilii';

  @override
  String get profileTitle => 'Piroofaayilii';

  @override
  String get profileGuestName => 'Keessummaa';

  @override
  String get profileSignInCardTitle => 'Caalaatti hojjechuuf seeni';

  @override
  String get profileRoleContributor => 'Gumaachaa';

  @override
  String get profileRoleModerator => 'To\'ataa';

  @override
  String get profileRoleAdmin => 'Bulchaa';

  @override
  String get profileSectionGeneral => 'Waliigala';

  @override
  String get profileSectionAccount => 'Akkaawuntii';

  @override
  String get profileEditName => 'Maqaa gulaali';

  @override
  String get profileNameLabel => 'Maqaa mul\'atu';

  @override
  String get profileNameOffline =>
      'Quunnamtiin hin jiru. Maqaan kee hin jijjiiramne.';

  @override
  String get profileNameFailed =>
      'Maqaa kee olkaa\'uun hin danda\'amne. Irra deebi\'ii yaali.';

  @override
  String get profileSignOut => 'Bahi';

  @override
  String get profileSignOutTitle => 'Bahu?';

  @override
  String get profileSignOutMessage =>
      'Faarfannaawwan, tarreen taphaa fi jaallatamoon kee bilbila kana irratti hafu.';

  @override
  String get profileDeleteAccount => 'Akkaawuntii haqi';

  @override
  String get profileDeleteTitle => 'Akkaawuntii kee haquu?';

  @override
  String get profileDeleteMessage =>
      'Kun akkaawuntii Zema, piroofaayilii fi kuufama duumessaa kee haqa. Walaloon ati gumaachite maqaa kee malee ni turu.\n\nFaarfannaawwan, tarreen taphaa fi jaallatamoon bilbila kana irra jiran ni turu.';

  @override
  String get profileDeleteContinue => 'Itti fufi';

  @override
  String get profileDeleteConfirmTitle => 'Kun deebi\'uu hin danda\'u';

  @override
  String get profileDeleteConfirmMessage =>
      'Akkaawuntii fi kuufamni duumessaa kee amma ni haqamu, ni baatas.';

  @override
  String get profileDeleting => 'Akkaawuntii kee haqaa jira…';

  @override
  String get profileDeleteOffline =>
      'Quunnamtiin hin jiru. Akkaawuntiin kee hin haqamne.';

  @override
  String get profileDeleteFailed =>
      'Akkaawuntii kee haquun hin danda\'amne. Booda irra deebi\'ii yaali.';

  @override
  String get signInPromptTitle => 'Itti fufuuf seeni';

  @override
  String get signInPromptNotNow => 'Amma miti';

  @override
  String get settingsSectionAccount => 'Akkaawuntii';

  @override
  String get settingsAccountBackup => 'Akkaawuntii fi kuufama';

  @override
  String get backupSignInReason =>
      'Jaallatamoo, tarree taphaa fi qindaa\'ina kee kuufachuufi bilbila haaraa irratti deebisuuf Google\'n seeni.';

  @override
  String get backupTitle => 'Kuufama fi walsimsiisa';

  @override
  String get backupIncludedTitle => 'Waan kuufamu';

  @override
  String get backupIncluded =>
      'Jaallatamoo, tarree taphaa, walaloo faarfannaaf filatte, uffataalee fi faarfannaawwan dhokfaman, fi qindaa\'ina kee.';

  @override
  String get backupNotIncludedTitle => 'Waan hin kuufamne';

  @override
  String get backupNotIncluded =>
      'Faayiloota sagalee kee, seenaa taphaa fi walaloo buufaman. Bilbila haaraa irratti faarfannaawwan mata-duree, faarfataa, dheerina fi maqaa faayilaatiin irra deebi\'anii argamu.';

  @override
  String get backupSectionStatus => 'Kuufama';

  @override
  String get backupLast => 'Kuufama dhumaa';

  @override
  String get backupNever => 'Gonkumaa';

  @override
  String backupLastAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String get backupNow => 'Amma kuufadhu';

  @override
  String get backupAuto => 'Kuufama ofumaa';

  @override
  String get backupAutoNote => 'Guyyaa guyyaan Wi-Fi\'n';

  @override
  String get backupErrorOffline =>
      'Kuufamni dhumaa hin milkoofne: quunnamtiin hin jiru.';

  @override
  String get backupErrorFailed =>
      'Kuufamni dhumaa hin milkoofne. Booda irra deebi\'ii yaali.';

  @override
  String get backupErrorOther =>
      'Duumessi kuufama bilbila biraa irraa qaba. Bakka buusuuf amma kuufadhu.';

  @override
  String get backupDone => 'Kuufameera';

  @override
  String get backupOffline =>
      'Quunnamtiin hin jiru. Kuufamni kee hin jijjiiramne.';

  @override
  String get backupFailed =>
      'Kuufamni hin milkoofne. Kuufamni kee hin jijjiiramne.';

  @override
  String get backupReplaceTitle => 'Kuufama duumessaa bakka buusuu?';

  @override
  String backupReplaceMessage(String date) {
    return 'Kuufamni guyyaa $date bilbila biraa irratti hojjetame ykn yeroo haaraa jalqabde olkaa\'ame. Amma kuufachuun kuusaa bilbila kanaatiin bakka buusa.';
  }

  @override
  String get backupReplace => 'Bakka buusi';

  @override
  String get restoreTitle => 'Deebisi';

  @override
  String get restoreLoading => 'Kuufama kee barbaadaa jira…';

  @override
  String restoreFound(String date, String favorites, String playlists) {
    return 'Kuufama kee guyyaa $date argineerra: $favorites, $playlists, qindaa\'ina.';
  }

  @override
  String restoreCountFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jaallatamoo $count',
      one: 'Jaallatamaa 1',
    );
    return '$_temp0';
  }

  @override
  String restoreCountPlaylists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tarree taphaa $count',
      one: 'Tarree taphaa 1',
    );
    return '$_temp0';
  }

  @override
  String get restoreMergeNote =>
      'Deebisuun wanta bilbila kana irra jirutti dabala, qindaa\'ina kees bakka buusa. Wanti as jiru homtuu hin haqamu.';

  @override
  String get restoreAction => 'Deebisi';

  @override
  String get restoreStartFresh => 'Haaraa jalqabi';

  @override
  String get restoreStartFreshNote =>
      'Haaraa jalqabuun kuufama kee duumessa keessa kaa\'ee asitti homaa hin jijjiiru.';

  @override
  String get restoreNone => 'Akkaawuntii kanaaf ammallee kuufamni hin jiru.';

  @override
  String get restoreOffline =>
      'Quunnamtiin hin jiru. Yeroo intarneetii argattu irra deebi\'ii yaali.';

  @override
  String get restoreFailed =>
      'Kuufama kee deebisuun hin danda\'amne. Booda irra deebi\'ii yaali.';

  @override
  String get restoreNewer =>
      'Kuufamni kun fooyya\'iinsa Zema haaraadhaan hojjetame. Deebisuuf appicha haaromsi.';

  @override
  String get restoreRetry => 'Irra deebi\'ii yaali';

  @override
  String get restoreWaitingForScan =>
      'Faarfannaawwan bilbila kana irra jiran barbaadaa jira…';

  @override
  String get restoreRunning => 'Deebisaa jira…';

  @override
  String get restoreDoneTitle => 'Deebi\'eera';

  @override
  String restoreDoneFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jaallatamoon $count dabalamaniiru',
      one: 'Jaallatamaan 1 dabalameera',
    );
    return '$_temp0';
  }

  @override
  String restoreDonePlaylists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfannaawwan $count tarree taphaatti dabalamaniiru',
      one: 'Faarfannaan 1 tarree taphaatti dabalameera',
    );
    return '$_temp0';
  }

  @override
  String restoreDoneChoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filannoowwan walaloo $count dabalamaniiru',
      one: 'Filannoon walaloo 1 dabalameera',
    );
    return '$_temp0';
  }

  @override
  String get restoreDoneSettings => 'Qindaa\'inni deebi\'eera';

  @override
  String restoreNotFoundTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfannaawwan $count bilbila kana irra hin jiran',
      one: 'Faarfannaan 1 bilbila kana irra hin jiru',
    );
    return '$_temp0';
  }

  @override
  String get restoreNotFoundNote =>
      'Olkaa\'amanii turu, akkuma bilbila kana irratti mul\'ataniin ni dabalamu.';

  @override
  String get restoreDone => 'Xumurame';

  @override
  String get backupRestore => 'Kuufama irraa deebisi';

  @override
  String get contributeSubtitle => 'Namni hundi waliin akka faarfatu gargaari';

  @override
  String get contributeHowTitle => 'Gumaachuun akkamitti akka hojjetu';

  @override
  String get contributeStepLyrics => 'Walaloo barreessi';

  @override
  String get contributeStepLyricsBody =>
      'Jechoota barreessi ykn maxxansi. Bo\'oo fi deebii mallatteessi.';

  @override
  String get contributeStepRecording => 'Waraabbii walqabsiisi';

  @override
  String get contributeStepRecordingBody =>
      'Geessituu YouTube, sagalee Telegram, ykn faayila bilbila kee irra jiru.';

  @override
  String get contributeStepSync => 'Sararoota walsimsiisi';

  @override
  String get contributeStepSyncBody =>
      'Faarfannaa taphachiisii yeroo sararri tokkoon tokkoon jalqabu tuqi.';

  @override
  String get contributeStepReview => 'Sakatta\'iinsa';

  @override
  String get contributeStepReviewBody =>
      'To\'ataan ni mirkaneessa, sana booda namni hundi waliin faarfachuu danda\'a.';

  @override
  String get contributeAddLyrics => 'Walaloo dabali';

  @override
  String get contributeNoBackend =>
      'Walaloon kee bilbila kana irratti hafa. Fooyya\'iinsi appii kun gara galmee sarara irraatti erguu hin danda\'u.';

  @override
  String get contributeDraftsTitle => 'Qophaa\'inoota';

  @override
  String get contributeDraftUntitled => 'Mata-duree hin qabne';

  @override
  String contributeDraftSubtitle(String step, String time) {
    return '$step · $time';
  }

  @override
  String get contributeDraftDelete => 'Qophaa\'ina haqi';

  @override
  String get contributeDraftDeleteTitle => 'Qophaa\'inni kun haqamuu?';

  @override
  String contributeDraftDeleteMessage(String title) {
    return '“$title” bilbila kana irraa ni haqama.';
  }

  @override
  String get contributeDraftGone => 'Qophaa\'inni kun si\'achi hin jiru.';

  @override
  String get contributeFieldTitle => 'Mata-duree';

  @override
  String get contributeFieldTransliteration =>
      'Mata-duree qubee Laatiiniin (filannoo)';

  @override
  String get contributeFieldArtist => 'Faarfataa ykn garee faarfattootaa';

  @override
  String get contributeFieldAlbum => 'Albaamii (filannoo)';

  @override
  String get contributeTitleRequired => 'Mata-duree faarfannaa galchi';

  @override
  String get contributeTitleTooLong => 'Mata-duree qubee 200 gadi godhi';

  @override
  String get contributeFieldTooLong =>
      'Qubee Laatiinii, faarfataa fi albaamii tokkoon tokkoon isaanii qubee 200 gadi godhi.';

  @override
  String get contributeSavedOnPhone =>
      'Yeroo barreessitu bilbila kana irratti olkaa\'ama';

  @override
  String contributeBlockVerse(int n) {
    return 'Bo\'oo $n';
  }

  @override
  String contributeBlockChorusN(int n) {
    return 'Deebii $n';
  }

  @override
  String get contributeBlockBridge => 'Riqicha';

  @override
  String contributeBlockBridgeN(int n) {
    return 'Riqicha $n';
  }

  @override
  String get contributeBlockOther => 'Kan biraa';

  @override
  String contributeBlockOtherN(int n) {
    return 'Kan biraa $n';
  }

  @override
  String get contributeBlockKind => 'Gosa kutaa';

  @override
  String get contributeBlockMenu => 'Filannoo kutaa';

  @override
  String get contributeBlockMoveUp => 'Ol siqsi';

  @override
  String get contributeBlockMoveDown => 'Gadi siqsi';

  @override
  String get contributeBlockShowLatin => 'Qubee Laatiinii dabali';

  @override
  String get contributeBlockHideLatin => 'Qubee Laatiinii dhoksi';

  @override
  String get contributeBlockLatin => 'Qubee Laatiiniin (filannoo)';

  @override
  String get contributeBlockLatinHelp =>
      'Sarara armaan olii tokkoon tokkoon isaa tartiiba walfakkaatuun.';

  @override
  String get contributeBlockDelete => 'Kutaa haqi';

  @override
  String contributeBlockDeleteTitle(String block) {
    return '$block haqamuu?';
  }

  @override
  String contributeBlockDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Sararoonni isaa ni haqamu, bakkeewwan isaa $count tartiiba taphaa keessaa ni baafamu.',
      one: 'Sararoonni isaa ni haqamu, tartiiba taphaa keessaas ni baafama.',
      zero: 'Sararoonni isaa ni haqamu.',
    );
    return '$_temp0';
  }

  @override
  String get contributeBlockHint =>
      'Sararoota barreessi, tokkoon tokkoon isaa sarara tokko';

  @override
  String get contributeBlockBlankLine =>
      'Sararoota duwwaa haqi. Kutaa haaraa jalqabuuf, kutaa dabali.';

  @override
  String contributeLineTooLong(int max) {
    return 'Tokkoon tokkoon sararaa qubee $max gadi godhi';
  }

  @override
  String contributeTooManyLines(int max) {
    return 'Faarfannaawwan sararoota barreeffaman hanga $max qabaachuu danda\'u.';
  }

  @override
  String get contributeChorusHint =>
      'Deebii al tokko barreessi. Sana booda yeroo faarfatamu hunda tartiiba taphaatti dabali.';

  @override
  String get contributeAddBlock => 'Kutaa dabali';

  @override
  String get contributePasteAll => 'Barreeffama hunda maxxansi';

  @override
  String get contributePasteHelp =>
      'Faarfannaa guutuu maxxansi. Sararri duwwaan kutaa haaraa jalqaba, kutaan irra deebi\'amee dhufu immoo deebii ta\'a.';

  @override
  String get contributePasteReplaces => 'Kun kutaawwan qabdu bakka buusa.';

  @override
  String get contributePasteSplit => 'Gara kutaawwaniitti qoodi';

  @override
  String contributePasted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Kutaawwan $count hojjetamaniiru. Gosa isaanii fi tartiiba taphaa mirkaneessi.',
      one: 'Kutaan 1 hojjetameera. Gosa isaa fi tartiiba taphaa mirkaneessi.',
    );
    return '$_temp0';
  }

  @override
  String get contributePlayOrder => 'Tartiiba taphaa';

  @override
  String get contributePlayOrderHelp =>
      'Sochoosuuf ykn balleessuuf tokko tuqi.';

  @override
  String contributePlayOrderEntry(int n) {
    return 'Seensa ${n}ffaa tartiiba taphaa';
  }

  @override
  String get contributePlayOrderAdd => 'Dabali';

  @override
  String get contributePlayOrderEarlier => 'Dursi';

  @override
  String get contributePlayOrderLater => 'Duuba siqsi';

  @override
  String get contributePlayOrderRemove => 'Balleessi';

  @override
  String get contributePlayOrderEmpty =>
      'Tartiiba taphaatti yoo xiqqaate kutaa tokko dabali.';

  @override
  String get contributeNextRecording => 'Itti aanu: waraabbii walqabsiisi';

  @override
  String get contributeRecordingTitle => 'Walaloon kun waraabbii kamiif?';

  @override
  String get contributeRecordingBody =>
      'Yeroon dhiyeessii tokko qofaaf. Isa ittiin walsimsiistu filadhu.';

  @override
  String get contributeRecordingLocal => 'Faarfannaa bilbila kana irra jiru';

  @override
  String get contributeRecordingYoutube => 'Geessituu YouTube';

  @override
  String get contributeRecordingShared => 'Sagalee Telegram irraa';

  @override
  String get contributeRecordingArtist =>
      'Faarfataa ykn garee faarfattootaa waraabbii kana keessaa';

  @override
  String get contributeChooseSong => 'Faarfannaa filadhu';

  @override
  String get contributeChange => 'Jijjiiri';

  @override
  String get contributeNoSongs =>
      'Bilbila kana irratti ammallee faarfannaan hin jiru.';

  @override
  String get contributeYoutubeLink => 'Geessituu YouTube';

  @override
  String get contributeYoutubeBadLink =>
      'Kun geessituu viidiyoo tokkoo miti. Geessituu qabduu Qooduu (Share) viidiyichaa irraa waraabbadhu.';

  @override
  String get contributeYoutubeTitle => 'Mata-duree viidiyoo';

  @override
  String get contributeYoutubeOffline =>
      'Viidiyicha barbaaduun hin danda\'amne. Mata-duree isaa barreessi ykn intarneetii irratti irra deebi\'ii yaali.';

  @override
  String get contributeYoutubeDuration => 'Dheerina (filannoo)';

  @override
  String get contributeYoutubeBadDuration =>
      'Dheerina akka daqiiqaa:sekondiitti barreessi, akka 4:05';

  @override
  String get contributeSharedHow =>
      'Telegram keessatti baafata sagalee bani, Share tuqiitii Zema filadhu. Asitti banama.';

  @override
  String get contributeNextSync => 'Itti aanu: sararoota walsimsiisi';

  @override
  String get contributeNextReview => 'Itti aanu: sakatta\'i';

  @override
  String get contributeBack => 'Deebi\'i';

  @override
  String get contributeSkipRecording => 'Irra darbi, walaloo qofa';

  @override
  String get contributeLyricsFirst => 'Dura walaloo xumuri.';

  @override
  String get contributeStepLater =>
      'Tarkaanfiin kun fooyya\'iinsa itti aanuun ni dhufa.';

  @override
  String get contributeShareNeedsBackend =>
      'Gumaachuun galmee sarara irraa barbaada, fooyya\'iinsi appii kun garuu hin qabu.';

  @override
  String get contributeSyncNoAudio =>
      'Waraabbiin kun si\'achi bilbila kana irra waan hin jirreef walsimsiisuuf taphachuu hin danda\'u.';

  @override
  String get contributeSyncChooseRecording => 'Waraabbii biraa filadhu';

  @override
  String get contributeSyncTapHint => 'Yeroo sararri kun jalqabu tuqi';

  @override
  String get contributeSyncEarlier => 'sek 0.1 dursi (ittuma fufuuf qabadhu)';

  @override
  String get contributeSyncLater => 'sek 0.1 boodatti (ittuma fufuuf qabadhu)';

  @override
  String get contributeSyncRedo => 'Asirraa irra deebi\'i';

  @override
  String get contributeSyncUndo => 'Tuqaatii dhumaa deebisi';

  @override
  String get contributeSyncSkip => 'Irra darbi, barreeffama qofa ergi';

  @override
  String get contributeSyncTap => 'Tuqi — sarara itti aanu';

  @override
  String get contributeSyncPressPlay => 'Jalqabuuf taphachiisi tuqi';

  @override
  String get contributeSyncBack5 => '−5 sek';

  @override
  String get contributeSyncForward5 => '+5 sek';

  @override
  String get contributeSyncSpeedNormal => '1×';

  @override
  String get contributeSyncSpeedSlow => '0.75×';

  @override
  String get contributeSyncList => 'Tarree';

  @override
  String get contributeSyncFocus => 'Xiyyeeffannoo';

  @override
  String get contributeSyncPreview => 'Dur-mul\'ata';

  @override
  String get contributeSyncEndPreview => 'Gara walsimsiisaatti deebi\'i';

  @override
  String get contributeSyncHearIt => 'Yeroo dhageessu tuqi';

  @override
  String contributeSyncTimedAt(String time) {
    return '✓ $time';
  }

  @override
  String get contributeSyncAllTimed =>
      'Sararri hundi yeroo qaba. Dur-mul\'ataan mirkaneessi.';

  @override
  String get contributeSyncMore => 'Dabalata';

  @override
  String get contributeReviewIntro =>
      'Waan hunda mirkaneessii ergi. Namni hundi osoo hin argin to\'ataan ni mirkaneessa.';

  @override
  String get contributeReviewSong => 'Faarfannaa';

  @override
  String get contributeReviewLyrics => 'Walaloo';

  @override
  String get contributeReviewRecording => 'Waraabbii';

  @override
  String get contributeReviewSync => 'Yeroowwan';

  @override
  String get contributeReviewEdit => 'Gulaali';

  @override
  String get contributeReviewEditSong => 'Ibsa faarfannaa gulaali';

  @override
  String get contributeReviewEditLyrics => 'Walaloo gulaali';

  @override
  String get contributeReviewEditRecording => 'Waraabbii gulaali';

  @override
  String get contributeReviewEditSync => 'Yeroowwan gulaali';

  @override
  String get contributeReviewNoRecording =>
      'Waraabbiin hin jiru. Walaloo qofa.';

  @override
  String get contributeReviewYoutubeVideo => 'Viidiyoo YouTube';

  @override
  String get contributeReviewSynced => 'Kan walsime';

  @override
  String get contributeReviewTextOnly => 'Barreeffama qofa';

  @override
  String get contributeSubmit => 'Ergi';

  @override
  String get contributeSubmitSending => 'Ergaa jira';

  @override
  String get contributeSubmitSent =>
      'Sakatta\'iinsaaf ergameera. Walaloon isaa amma bilbila kana irratti mul\'ata, to\'ataan erga mirkaneessee booda nama hundaaf ni mul\'ata.';

  @override
  String get contributeSubmitOffline =>
      'Intarneetii hin qabdu, kanaafuu hin ergamne. Qophaa\'inni kee olkaa\'ameera. Yeroo intarneetii argattu irra deebi\'ii yaali.';

  @override
  String get contributeSubmitFailed =>
      'Sarvarri rakkoo qaba ture, kanaafuu hin ergamne. Qophaa\'inni kee olkaa\'ameera. Irra deebi\'ii yaali.';

  @override
  String get contributeSubmitSignIn =>
      'Baateerta, kanaafuu hin ergamne. Irra deebi\'ii seeni, sana booda ergi. Qophaa\'inni kee olkaa\'ameera.';

  @override
  String contributeSubmitTooManyOpen(int max) {
    return 'Duraan gumaachawwan sakatta\'iinsa eegaa jiran $max qabda, kun isa ol\'aanaa hayyamamuudha. Erga tokko tokko sakatta\'amanii booda kana ergi. Qophaa\'inni kee olkaa\'ameera.';
  }

  @override
  String contributeSubmitTooManyToday(int max) {
    return 'Guyyaatti gumaachawwan hanga $max erguu dandeessa. Qophaa\'inni kee olkaa\'ameera. Boru ergi.';
  }

  @override
  String get contributeSubmitFixLyrics =>
      'Walaloo keessatti wanti tokko sirrii miti. Mirkaneessii irra deebi\'ii ergi.';

  @override
  String get contributeSubmitFixRecording =>
      'Waa\'ee waraabbichaa wanti tokko sirrii miti. Mirkaneessii irra deebi\'ii ergi.';

  @override
  String get contributeSubmitFixSync =>
      'Yeroowwan walaloo ykn waraabbii waliin hin walsimne. Irra deebi\'ii walsimsiisii ergi.';

  @override
  String get contributeSubmitRefused =>
      'Sarvarri hin fudhanne. Qophaa\'inni kee olkaa\'ameera. Tarkaanfii hunda mirkaneessii irra deebi\'ii yaali.';

  @override
  String get lyricsPendingReview => 'Sakatta\'iinsa eegaa jira';

  @override
  String get contributeSimilarTitle => 'Faarfannaan walfakkaatu jira';

  @override
  String get contributeSimilarHelp =>
      'Faarfannaa walfakkaataa yoo ta\'e, waraabbii kee itti dabali ykn sirreeffama yaada kenni.';

  @override
  String get contributeSimilarAddRecording => 'Waraabbii dabali';

  @override
  String get contributeSimilarCorrect => 'Sirreeffama yaada kenni';

  @override
  String get contributeSimilarIgnore => 'Faarfannaa walfakkaataa miti';

  @override
  String get contributeSimilarUnavailable =>
      'Faarfannaa sana banuun hin danda\'amne. Quunnamtii kee mirkaneessii irra deebi\'ii yaali.';

  @override
  String get contributeEntryAddSongLyrics => 'Walaloo faarfannaa kanaa dabali';

  @override
  String get contributeEntryLinkRecording => 'Waraabbii walqabsiisi';

  @override
  String get contributeEntrySyncRecording => 'Waraabbii kana walsimsiisi';

  @override
  String get contributeCorrectionSuggest => 'Sirreeffama yaada kenni';

  @override
  String get contributeCorrectionNote =>
      'Walaloo galmee sirreessaa jirta. Wanta dogoggoraa qofa jijjiiri; to\'ataan ni mirkaneessa.';

  @override
  String get contributeCorrectionChanges => 'Sararoota jijjiiraman';

  @override
  String get contributeCorrectionNoChanges => 'Sararri jijjiirame hin jiru.';

  @override
  String get contributeCorrectionAdded => 'Kan dabalame';

  @override
  String get contributeCorrectionRemoved => 'Kan haqame';

  @override
  String get contributeCorrectionChanged => 'Kan jijjiirame';

  @override
  String get contributeCorrectionLosesTimings =>
      'Lakkoofsi sararoota faarfatamanii waan jijjiiramuuf, waraabbiiwwan kun hanga namni biraa irra deebi\'ee walsimsiisutti yeroo isaanii dhabu:';

  @override
  String get contributeFlowRecordingTitle => 'Waraabbii walqabsiisi';

  @override
  String get contributeFlowSyncTitle => 'Waraabbii walsimsiisi';

  @override
  String get myContributionsTitle => 'Gumaachawwan koo';

  @override
  String get myContributionsPending => 'Eegaa jira';

  @override
  String get myContributionsApproved => 'Maxxanfame';

  @override
  String get myContributionsNeedsChanges => 'Jijjiirama barbaada';

  @override
  String get myContributionsRejected => 'Fudhatama dhabe';

  @override
  String get myContributionsEmpty => 'Asitti homtuu hin jiru.';

  @override
  String get myContributionsOffline =>
      'Gumaachawwan kee fe\'uun hin danda\'amne. Quunnamtii kee mirkaneessi.';

  @override
  String myContributionsSent(String date) {
    return '$date ergame';
  }

  @override
  String myContributionsReviewed(String date) {
    return '$date sakatta\'ame';
  }

  @override
  String myContributionsComment(String note) {
    return 'Yaada: $note';
  }

  @override
  String myContributionsReason(String note) {
    return 'Sababa: $note';
  }

  @override
  String get myContributionsEdit => 'Gulaaliitii irra deebi\'ii ergi';

  @override
  String get myContributionsEditUnavailable =>
      'Kun bilbila irraa ergame irratti qofa gulaalamuu danda\'a.';

  @override
  String get myContributionsNew => 'Haaromfama haaraa';

  @override
  String get contributionKindNewSong => 'Faarfannaa haaraa';

  @override
  String get contributionKindCorrection => 'Sirreeffama';

  @override
  String get contributionKindRecording => 'Waraabbii';

  @override
  String get contributionKindSync => 'Walsimsiisuu';

  @override
  String contributionApprovedMessage(String title) {
    return '“$title” mirkanaa\'eera.';
  }

  @override
  String contributionNeedsChangesMessage(String title) {
    return '“$title” jijjiirama barbaada.';
  }

  @override
  String contributionRejectedMessage(String title) {
    return '“$title” fudhatama dhabeera.';
  }

  @override
  String get actionView => 'Ilaali';

  @override
  String get profileStatLyrics => 'Walaloo dabalame';

  @override
  String get profileStatSynced => 'Kan walsiman';

  @override
  String get profileStatApproved => 'Kan mirkanaa\'an';

  @override
  String get reviewQueueTitle => 'Dabaree sakatta\'iinsaa';

  @override
  String reviewQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sakatta\'aman',
      one: '1 sakatta\'amu',
      zero: 'Kan sakatta\'amu hin jiru',
    );
    return '$_temp0';
  }

  @override
  String get reviewQueueAll => 'Hunda';

  @override
  String get reviewQueueEmpty => 'Wanti sakatta\'iinsa eegu hin jiru.';

  @override
  String get reviewQueueOffline =>
      'Dabaree fe\'uun hin danda\'amne. Quunnamtii kee mirkaneessi.';

  @override
  String reviewQueueBy(String name, String date) {
    return '$name · $date';
  }

  @override
  String get reviewQueueResent => 'Jijjiirama booda irra deebi\'amee ergame';

  @override
  String reviewItemPreviousNote(String note) {
    return 'Yaada dhumaa: $note';
  }

  @override
  String get reviewItemOlderVersion =>
      'Fooyya\'iinsa moofaa faarfannaa kanaa irratti hundaa\'a. Jijjiiramni ammas akka walsimu mirkaneessi.';

  @override
  String get reviewItemYoutube => 'Viidiyoo YouTube';

  @override
  String get reviewItemOpenYoutube => 'YouTube irratti bani';

  @override
  String get reviewItemPreview => 'Yeroo dur-mul\'ataan ilaali';

  @override
  String get reviewItemStop => 'Dhaabi';

  @override
  String get reviewItemChecklist => 'Tarree mirkaneessaa';

  @override
  String get reviewCheckLyrics =>
      'Walaloon guutuu fi sirriitti kan barreeffamedha';

  @override
  String get reviewCheckDetails => 'Mata-duree fi faarfataan sirriidha';

  @override
  String get reviewCheckContent =>
      'Beeksisni, geessituun ykn odeeffannoon dhuunfaa hin jiru';

  @override
  String get reviewCheckRecording => 'Waraabbiin kan faarfannaa kanaati';

  @override
  String get reviewCheckTiming => 'Sararoonni yeroo faarfataman ni ifu';

  @override
  String get reviewApprove => 'Mirkaneessi';

  @override
  String get reviewRequestChanges => 'Jijjiirama gaafadhu';

  @override
  String get reviewReject => 'Kuffisi';

  @override
  String get reviewNoteChangesTitle => 'Maaltu jijjiiramuu qaba?';

  @override
  String get reviewNoteRejectTitle => 'Maaliif kuffifama?';

  @override
  String get reviewNoteHint => 'Gumaachaan kana ni arga.';

  @override
  String get reviewSend => 'Ergi';

  @override
  String get reviewApproved => 'Mirkanaa\'eera.';

  @override
  String get reviewChangesRequested => 'Jijjiiramaaf deebi\'ee ergameera.';

  @override
  String get reviewAlreadyReviewed => 'Namni biraa duraan kana sakatta\'eera.';

  @override
  String get reviewOffline => 'Quunnamtiin hin jiru. Homtuu hin ergamne.';

  @override
  String get reviewFailed =>
      'Sakatta\'iinsa erguun hin danda\'amne. Irra deebi\'ii yaali.';

  @override
  String get songInfoTitle => 'Odeeffannoo faarfannaa gulaali';

  @override
  String get songInfoFieldTitle => 'Mata-duree';

  @override
  String get songInfoFieldArtist => 'Faarfataa';

  @override
  String get songInfoFieldAlbum => 'Albaamii';

  @override
  String get songInfoFieldTrackNumber => 'Lakkoofsa faarfannaa';

  @override
  String get songInfoTitleRequired => 'Faarfannaan mata-duree barbaada.';

  @override
  String get songInfoChooseCover => 'Haguuggii filadhu';

  @override
  String get songInfoRemoveCover => 'Haguuggii haqi';

  @override
  String get songInfoReset => 'Gara odeeffannoo faayilaatti deebisi';

  @override
  String get songInfoNote =>
      'Olkaa\'i jijjiirama kana Zema keessatti qofa tursa. Faayilichas jijjiiruuf, armaan gadii Faayilii muuziqaa irratti olkaa\'i fayyadami.';

  @override
  String get songInfoSaved => 'Odeeffannoon faarfannaa olkaa\'ameera.';

  @override
  String get songInfoResetDone => 'Gara odeeffannoo faayilaatti deebi\'eera.';

  @override
  String get contributeSaveLocal => 'Bilbila kana irratti olkaa\'i';

  @override
  String get contributeSavedLocal =>
      'Bilbila kana irratti olkaa\'ameera. Yeroo faarfannaa kana taphachiistu walaloon ni mul\'ata, si qofatu arga.';

  @override
  String get contributeReviewGuest =>
      'Akkaawuntii malee walaloo kana bilbila kana irratti olkaa\'uu dandeessa. Nama hundaaf qooduuf, seeniitii sakatta\'iinsaaf ergi.';

  @override
  String get contributeSendSignInReason =>
      'Walaloo kana sakatta\'iinsaaf erguuf Google\'n seeni. Namni hundi osoo hin argin to\'ataan ni mirkaneessa. Qophaa\'inni kee olkaa\'ameera.';

  @override
  String contributeDraftSavedLocal(String time) {
    return 'Bilbila kana irratti olkaa\'ameera · $time';
  }

  @override
  String get lyricsEditLocal => 'Walaloo kana gulaali ykn ergi';

  @override
  String get lyricsNotSynced => 'Hin walsimne';

  @override
  String get lyricsFullScreen => 'Walaloo iskiriinii guutuu';

  @override
  String get lyricsExitFullScreen => 'Iskiriinii guutuu keessaa bahi';

  @override
  String get listenTooltip => 'Faarfannaa adda baasi';

  @override
  String get listenTitle => 'Faarfannaa adda baasi';

  @override
  String get listenStart => 'Dhaggeeffachuu jalqabi';

  @override
  String get listenStop => 'Dhaggeeffachuu dhaabi';

  @override
  String get listenIdleTitle => 'Maaltu taphachaa jira?';

  @override
  String get listenIdleMessage =>
      'Qabduu tuqi. Zema sekondii muraasaaf dhaggeeffatee faarfannaawwan bilbila kana irra jiran keessaa argata.';

  @override
  String get listenListening => 'Dhaggeeffachaa jira…';

  @override
  String get listenNotFoundTitle =>
      'Faarfannaa kana adda baasuun hin danda\'amne';

  @override
  String get listenNotFoundMessage =>
      'Sagaleetti siqi ykn bakka callisaa ta\'etti yaali. Ammaaf faarfannaawwan bilbila kana irra jiran qofatu argamuu danda\'a.';

  @override
  String get listenDeniedTitle =>
      'Zema maayikiroofoonii fayyadamuu hin danda\'u';

  @override
  String get listenDeniedMessage =>
      'Faarfannaawwan adda baasuuf qindaa\'ina sirnaa keessatti maayikiroofoonii hayyami.';

  @override
  String get listenOpenSettings => 'Qindaa\'ina bani';

  @override
  String get listenNothingTitle => 'Faarfannaawwan kee qopheessaa jira';

  @override
  String get listenNothingMessage =>
      'Zema faarfannaawwan bilbila kana irra jiran akka adda baasuuf qopheessaa jira. Yeroo muraasa booda irra deebi\'ii yaali.';

  @override
  String get listenPlayFromHere => 'Asirraa taphachiisi';

  @override
  String listenLibraryReady(int ready, int total) {
    return '$total keessaa faarfannaawwan $ready adda baasuuf qophaa\'aniiru';
  }

  @override
  String listenLibraryReadyLeft(int ready, int total, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'daq. $minutes',
      one: 'daq. 1',
    );
    return '$total keessaa $ready qophaa\'aniiru · gara $_temp0 hafeera';
  }

  @override
  String get listenHintCloser => 'Bilbila kee sagaleetti dhiyeessi';

  @override
  String get listenHintAlmost => 'Ga\'uuf jedha…';

  @override
  String get listenAgain => 'Irra deebi\'ii dhaggeeffadhu';

  @override
  String get listenPrivacy => 'Homtuu hin waraabamu ykn hin ergamu';

  @override
  String listenNowAt(String position) {
    return 'Amma $position irratti';
  }

  @override
  String listenLibraryAllReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfannaawwan $count adda baasuuf qophaa\'aniiru',
      one: 'Faarfannaan 1 adda baasuuf qophaa\'eera',
    );
    return '$_temp0';
  }

  @override
  String get listenDetailsTitle => 'Faarfannaawwan qopheessuu';

  @override
  String get listenDetailsMessage =>
      'Zema akkamitti akka dhaga\'amu baruuf tokkoon tokkoon faarfannaa al tokko dubbisa. Fuula kana keessaa bahuu dandeessa; hanga Zema banaa ta\'etti itti fufa.';

  @override
  String get listenDetailsReady => 'Qophaa\'e';

  @override
  String get listenDetailsReading => 'Tokkoon tokkoon faarfannaa dubbisuu';

  @override
  String get listenDetailsFingerprinting =>
      'Tokkoon tokkoon faarfannaa barachuu';

  @override
  String get listenDetailsAtOnce => 'Faarfannaawwan yeroo tokkotti';

  @override
  String get listenDetailsCores => 'Kooriiwwan piroosesaraa';

  @override
  String get listenDetailsBatterySaver => 'Qusataa baatirii';

  @override
  String get listenDetailsOn => 'Banaadha';

  @override
  String get listenDetailsOff => 'Cufaameera';

  @override
  String get listenDetailsDecoder => 'Diikoodara';

  @override
  String get listenDetailsBatterySaverTip =>
      'Qusataan baatirii kana ni suuta\'a. Bilbila chaarjii gochuun ykn qusataa baatirii cufuun ni saffisiisa.';

  @override
  String listenDetailsSeconds(String seconds) {
    return 'sek $seconds';
  }

  @override
  String listenDetailsReadyCount(int ready, int total) {
    return '$total keessaa $ready';
  }

  @override
  String get listenLoading => 'Qophaa\'aa jira…';

  @override
  String get listenDetailsUnreadable => 'Dubbisuun hin danda\'amne';

  @override
  String get listenFailedTitle => 'Dhaggeeffachuun hin danda\'amne';

  @override
  String get listenFailedMessage =>
      'Appiin biraa maayikiroofoonii fayyadamaa jira ta\'a. Yeroo muraasa booda irra deebi\'ii yaali.';

  @override
  String get listenShowLyrics => 'Walaloo agarsiisi';

  @override
  String get listenResync => 'Irra deebi\'ii walsimsiisi';

  @override
  String get listenResyncFailed =>
      'Faarfannicha dhaga\'uun hin danda\'amne. Walaloon iddoo isaa qabata.';

  @override
  String get keepListening => 'Dhaggeeffachuu itti fufi';

  @override
  String get keepListeningAbout =>
      'Zema sekondii muraasa muraasaan dhaggeeffatee faarfannaa tokkoon tokkoon yeroo taphatu hordofa, iskiriiniin yoo cufameyyuu. Ofumaan dhaabbata.';

  @override
  String get keepListeningAboutOpen =>
      'Hanga Zema banaa ta\'ee turutti sekondii muraasa muraasaan dhaggeeffatee faarfannaa yeroo taphatu hordofa. Ofumaan dhaabbata.';

  @override
  String keepListeningMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Daqiiqaa $minutes',
      one: 'Daqiiqaa 1',
    );
    return '$_temp0';
  }

  @override
  String keepListeningHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Sa\'aatii $hours',
      one: 'Sa\'aatii 1',
    );
    return '$_temp0';
  }

  @override
  String keepListeningUntil(String time) {
    return 'Hanga $time';
  }

  @override
  String keepListeningOn(String time) {
    return 'Hanga $time dhaggeeffachuu itti fufi';
  }

  @override
  String get keepListeningStop => 'Dhaabi';

  @override
  String get keepListeningWaiting => 'Faarfannaawwan dhaggeeffachaa jira';

  @override
  String get keepListeningTimeUp =>
      'Dhaggeeffachuu itti fufuun xumurameera: yeroon dhumateera';

  @override
  String get keepListeningMicrophone =>
      'Dhaggeeffachuu itti fufuun dhaabbateera: maayikiroofooniin hojjechuu dhaabeera, tarii bilbila ykn appii biraaf';

  @override
  String get listenUnsure =>
      'Kutaan kun faarfannaa keessatti irra deebi\'ama, kanaafuu iddoon isaa dogoggoruu danda\'a. Mirkaneessuuf irra deebi\'ii walsimsiisi.';

  @override
  String get listenSongEnded => 'Faarfannichi xumurameera';

  @override
  String get playerNothingTitle => 'Homtuu taphachaa hin jiru';

  @override
  String get playerNothingMessage =>
      'Kuusaa kee keessaa faarfannaa taphachiisi, ykn faarfannaa naannoo keetti taphachaa jiru argachuuf Zema akka dhaggeeffatu godhi.';

  @override
  String get listenHistoryTitle => 'Seenaa';

  @override
  String get listenHistoryEmptyTitle => 'Ammallee faarfannaan hin jiru';

  @override
  String get listenHistoryEmptyMessage =>
      'Faarfannaawwan Dhaggeeffachuun adda baase asitti mul\'atu. Bilbila kana irratti hafu.';

  @override
  String get listenHistoryClear => 'Hunda qulqulleessi';

  @override
  String get listenHistoryClearTitle => 'Seenaan haqamuu?';

  @override
  String get listenHistoryClearMessage =>
      'Faarfannaan hundi seenaa keessaa haqama. Faarfannaawwan kuusaa kee keessatti hafu.';

  @override
  String get listenHistoryRemove => 'Seenaa keessaa haqi';

  @override
  String listenHistoryAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String get listenOpenInApp => 'Zema keessatti bani';

  @override
  String get listenAddThisSong => 'Faarfannaa kana dabali';

  @override
  String get detectedWrongSong => 'Faarfannaa biraati?';

  @override
  String get detectedChooseTitle => 'Faarfannaa kamtu taphachaa jira?';

  @override
  String get settingsSectionOtherApps => 'Appiiwwan biroo';

  @override
  String get detectionSettingsTitle => 'Adda baasuu fi walaloo bololi\'aa';

  @override
  String get detectionSectionPermissions => 'Hayyamoota';

  @override
  String get detectionPermissionNotifications => 'Hayyama beeksisaa';

  @override
  String get detectionPermissionOverlay => 'Appiiwwan biroo irratti agarsiisi';

  @override
  String get detectionPermissionMicrophone => 'Maayikiroofoonii';

  @override
  String get detectionPermissionAllowed => 'Hayyamameera';

  @override
  String get detectionPermissionFix => 'Sirreessi';

  @override
  String get detectionSectionDetection => 'Adda baasuu';

  @override
  String get detectionEnabled =>
      'Faarfannaawwan appiiwwan biroo keessaa adda baasi';

  @override
  String get detectionShowAs => 'Walaloo akka kanaatti agarsiisi';

  @override
  String get detectionShowBubble => 'Kubbaa xiqqaa';

  @override
  String get detectionShowBar => 'Baar walaloo';

  @override
  String get detectionSectionAppearance => 'Walaloo bololi\'aa';

  @override
  String get detectionSectionMatching => 'Walqabsiisuu';

  @override
  String get detectionClearMatches => 'Walqabsiisota yaadataman qulqulleessi';

  @override
  String get detectionClearMatchesTitle => 'Walqabsiisonni yaadataman haqamu?';

  @override
  String get detectionClearMatchesMessage =>
      'Deebii fi jijjiiramni yeroo viidiyoowwaniif goote ni irraanfatamu, kanaafuu Zema irra deebi\'ee gaafachuu danda\'a.';

  @override
  String get detectionSectionIdentification => 'Adda baasuu';

  @override
  String get detectionClearListenHistory =>
      'Seenaa dhaggeeffannaa qulqulleessi';

  @override
  String get detectionClearListenHistoryTitle =>
      'Seenaan dhaggeeffannaa haqamuu?';

  @override
  String get detectionClearListenHistoryMessage =>
      'Faarfannaawwan dhaggeeffachuun adda baaste seenaa keessaa haqamu.';

  @override
  String get detectionClear => 'Qulqulleessi';

  @override
  String get detectionPrivacy =>
      'Zema mata-duree fi iddoo wanta appiiwwan kana keessatti taphatuu qofa dubbisa. Sagaleedhaan yeroo adda baasu, mallattoo qubaa qofatu bilbila kee keessaa baha, waraabbiin gonkumaa hin bahu.';

  @override
  String get detectionBackground => 'Duubee';

  @override
  String detectionBackgroundNumber(int number) {
    return 'Duubee $number';
  }

  @override
  String get detectionView => 'Walaloo bal\'ate';

  @override
  String get detectionViewFocus => 'Sarara guddaa tokko';

  @override
  String get detectionViewList => 'Sararoota hunda';

  @override
  String get detectionPreviewLine => 'Sarara faarfatamaa jiru';

  @override
  String get detectionPreviewNext => 'Sarara itti aanu';

  @override
  String get onboardingWelcomeTitle => 'Baga gara Zema nagaan dhuftan';

  @override
  String get onboardingWelcomeMessage =>
      'Faarfannaa fi muuziqaa bilbila kee irra jiru, walaloo waliin. Afaan kee filadhu.';

  @override
  String get onboardingHowTitle => 'Akkamitti akka hojjetu';

  @override
  String get onboardingHowMessage => 'Wantoota sadii Zema siif godhu.';

  @override
  String get onboardingStepPlay =>
      'Faarfannaawwan bilbila kee irra jiran taphachiisi';

  @override
  String get onboardingStepLyrics => 'Walaloon yeroo faarfatamu hordofi';

  @override
  String get onboardingStepOtherApps =>
      'YouTube ykn Telegram irratti faarfannaa taphachaa jirtaa? Zema walaloo isaa gubbaatti bololiisa';

  @override
  String get onboardingStepListen =>
      'Dhiyoo keetti faarfannaa dhageessee? Argachuuf Dhaggeeffadhu tuqi';

  @override
  String get onboardingPermissionsTitle => 'Hayyama kenni';

  @override
  String get onboardingPermissionsMessage =>
      'Tokkoon tokkoon isaa kutaa Zema tokko bana. Booda Qindaa\'ina keessatti jijjiiruu dandeessa.';

  @override
  String get onboardingPermissionMusic => 'Faayiloota muuziqaa';

  @override
  String get onboardingPrivacy =>
      'Zema faayiloota sagalee kee kan dubbisu taphachiisuuf qofa. Yeroo sagaleedhaan faarfannaa adda baastu, mallattoo qubaa qofatu bilbila kee keessaa baha.';

  @override
  String get onboardingNext => 'Itti aanu';

  @override
  String get onboardingSkip => 'Irra darbi';

  @override
  String get onboardingContinue => 'Itti fufi';

  @override
  String get onboardingSkipForNow => 'Ammaaf irra darbi';

  @override
  String get detectionShowOnTap => 'Yeroon tuqu qofa';

  @override
  String get homeNowDetected => 'Amma argame';

  @override
  String get homeShowFloating => 'Walaloo bololi\'aa agarsiisi';

  @override
  String get homeOpenLyrics => 'Walaloo bani';

  @override
  String homeDetectedAsk(String title) {
    return 'Kun ${title}dhaa?';
  }

  @override
  String get homeDetectedYes => 'Eeyyee';

  @override
  String get homeDetectedChoose => 'Kan biraa filadhu';

  @override
  String detectedLyricsFrom(String app) {
    return '$app hordofaa jira';
  }

  @override
  String detectedLyricsStopped(String app) {
    return '$app taphachuu dhaabeera';
  }

  @override
  String get detectionPermissionBattery => 'Duubaatti hojjedhu';

  @override
  String get detectionSectionBackground => 'Adda baasuun akka hojjetu godhi';

  @override
  String get detectionBatterySteps => 'Tarkaanfiiwwan qusataa baatirii';

  @override
  String get detectionBatteryTitle => 'Zema akka hojjetu godhi';

  @override
  String get detectionBatteryIntro =>
      'Bilbiloonni tokko tokko baatirii qusachuuf appiiwwan duubaa dhaabu, sana booda Zema faarfannaawwan appiiwwan biroo keessaa dhaba. Bilbila kee irratti:';

  @override
  String get detectionBatteryOpen => 'Qindaa\'ina bani';

  @override
  String get detectionBatteryXiaomi =>
      'Zemaaf Autostart bani, sana booda Battery saver keessatti No restrictions filadhu.';

  @override
  String get detectionBatterySamsung =>
      'Battery keessatti Background usage limits banii Zema gara Never sleeping apps dabali.';

  @override
  String get detectionBatteryHuawei =>
      'App launch keessatti Zemaaf Manage automatically cufii filannoowwan sadanuu hayyami.';

  @override
  String get detectionBatteryOppo =>
      'Zema ofumaan akka jalqabu hayyami, Battery keessattis sochii duubaa hayyami.';

  @override
  String get detectionBatteryVivo =>
      'Zemaaf Autostart banii itti fayyadama humna duubaa ol\'aanaa hayyami.';

  @override
  String get detectionBatteryOneplus =>
      'Zema ofumaan akka jalqabu hayyami, Battery optimization keessattis Don\'t optimize filadhu.';

  @override
  String get detectionBatteryTranssion =>
      'Phone Master keessatti Zemaaf Auto-start bani, appiiwwan dhiyoo keessattis Zema cufi (lock).';

  @override
  String get detectionBatteryOther =>
      'Itti fayyadama baatirii Zema gara Unrestricted godhi, duubaattis akka jalqabu hayyami.';

  @override
  String get listenSavedTitle => 'Intarneetii hin qabdu';

  @override
  String get listenSavedMessage =>
      'Zema waan dhaga\'e olkaa\'eera, yeroo intarneetii argattu ni barbaada. Faarfannichi Seenaa keessatti mul\'ata.';

  @override
  String get shareFingerprintsTitle =>
      'Namoonni biroon faarfannaawwan akka adda baasan gargaaruu?';

  @override
  String get shareFingerprintsMessage =>
      'Zema mallattoo qubaa xiqqaa faarfannaawwan kuusaa kee keessaa gara galmeetti erguu danda\'a, kanaafuu faarfannaawwan walfakkaatan namoota biroo maqaan isaanii sirriitti yoo hin barreeffamneyyuu walaloo isaanii argatu. Mallattoo qubaa qofatu bilbila kee keessaa baha, sagaleen gonkumaa hin bahu. Qindaa\'ina keessatti kana jijjiiruu dandeessa.';

  @override
  String get shareFingerprintsYes => 'Qoodi';

  @override
  String get shareFingerprintsNo => 'Amma miti';

  @override
  String get detectionShareFingerprints =>
      'Mallattoo qubaa faarfannaawwan koo qoodi';

  @override
  String get reviewQueueFingerprints => 'Mallattoo qubaa kuusaawwan irraa';

  @override
  String reviewFingerprintDetail(
    int phones,
    String fileLength,
    String recordingLength,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      phones,
      locale: localeName,
      other: 'Bilbiloota $phones',
      one: 'Bilbila 1',
    );
    return '$_temp0 · faayila $fileLength, waraabbii $recordingLength';
  }

  @override
  String get reviewFingerprintPublish => 'Mallattoo qubaa maxxansi';

  @override
  String get reviewFingerprintDrop => 'Mallattoo qubaa gati';

  @override
  String get reviewFingerprintFailed =>
      'Sana olkaa\'uun hin danda\'amne. Quunnamtii kee mirkaneessii irra deebi\'ii yaali.';

  @override
  String get detectionOfflineIndex =>
      'Faarfannaawwan intarneetii malee adda bahan';

  @override
  String get detectionOfflineIndexNote =>
      'Mallattoo qubaa faarfannaawwan galmee Dhaggeeffachuun intarneetii malee akka argatuuf bilbila kana irratti olkaa\'aman. Faarfannaawwan kuusaa kee dursa dhufu, sana booda warri baay\'ee adda bahan. Wi-Fi\'n haaromfama.';

  @override
  String get detectionOfflineLibraryOnly => 'Faarfannaawwan kuusaa koo qofa';

  @override
  String detectionOfflineMegabytes(int megabytes) {
    return 'Hanga MB $megabytes';
  }

  @override
  String detectionOfflineCoverage(int songs, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      songs,
      locale: localeName,
      other: 'Faarfannaawwan $songs · $size',
      one: 'Faarfannaa 1 · $size',
      zero: 'Ammallee homtuu hin jiru',
    );
    return '$_temp0';
  }

  @override
  String get editorHint =>
      'Walaloo asitti barreessi ykn maxxansi.\n\nGidduu kutaalee sarara duwwaa dhiisi.';

  @override
  String get editorSyncLine => 'Sarara kana walsimsiisi';

  @override
  String get editorSyncBack => 'Gara sarara duraatti';

  @override
  String get editorSyncStart =>
      'Faarfannaa taphachiisii yeroo sararri tokkoon tokkoon jalqabu xiyya gadii tuqi.';

  @override
  String get editorSyncDone =>
      'Sararri hundi walsimeera. Sarara socho\'suuf − fi + fayyadami, ykn achii taphachiisuuf yeroo isaa tuqi.';

  @override
  String get editorPlayLine => 'Sarara kana irraa taphachiisi';

  @override
  String get playerSyncInvite =>
      'Walaloon kun muuziqaa wajjin akka deemuuf walsimsiisi.';

  @override
  String get playerSyncAction => 'Walaloo walsimsiisi';

  @override
  String get editorSavedDraft =>
      'Akka wixineetti olkaa\'ameera. Yeroo barbaadde bakka dhaabde irraa itti fufi.';

  @override
  String get draftResumeTitle => 'Wixinee kee itti fufta?';

  @override
  String get draftResumeBody =>
      'Faarfannaa kana irratti duraan jalqabdeetta. Bakka dhaabde irraa itti fufi, ykn wixinee sana haqiitii haaraa jalqabi.';

  @override
  String get draftResumeContinue => 'Itti fufi';

  @override
  String get draftResumeStartOver => 'Haaraa jalqabi';

  @override
  String get editorLeaveTitle => 'Wixinee kana olkaa\'ta?';

  @override
  String get editorLeaveKeep => 'Wixinee olkaa\'i';

  @override
  String get contributeFieldGenre => 'Gosa (filannoo)';

  @override
  String get contributeFieldYear => 'Bara (filannoo)';

  @override
  String get contributeYearInvalid => 'Bara akka 2004 galchi.';

  @override
  String get fileTagsTitle => 'Faayilii muuziqaa';

  @override
  String get fileTagsNote =>
      'Filannoo: appiileen muuziqaa biroos akka agarsiisaniif, odeeffannoo kana faayilii faarfannaa bilbila kana irra jiru keessattis barreessi. Androidiin dura si gaafata.';

  @override
  String get fileTagsAlbumArtist => 'Artistii albamii';

  @override
  String get fileTagsYear => 'Bara';

  @override
  String get fileTagsGenre => 'Gosa';

  @override
  String get fileTagsTrack => 'Lakk. traakii';

  @override
  String get fileTagsDisc => 'Lakk. diskii';

  @override
  String get fileTagsSave => 'Faayilii muuziqaa irratti olkaa\'i';

  @override
  String get fileTagsSaved => 'Faayilii muuziqaa irratti olkaa\'ameera.';

  @override
  String get fileTagsDenied => 'Faayiliin muuziqaa hin jijjiiramne.';

  @override
  String get fileTagsFailed =>
      'Faayilii muuziqaa kana jijjiiruun hin danda\'amne.';

  @override
  String get playerMenuBackground => 'Duuba';

  @override
  String get playerMenuMore => 'Dabalata';

  @override
  String get playerBackgroundCover => 'Haguuggii sirbaa';

  @override
  String playerBackgroundColor(int number) {
    return 'Halluu $number';
  }

  @override
  String get lyricsNotSent => 'Ammallee hin ergamne';

  @override
  String get lyricsSendAction => 'Walaloo ergi';

  @override
  String get contributionKindTranslation => 'Hiika';

  @override
  String get lyricsTranslate => 'Walaloo hiiki';

  @override
  String get lyricsTranslation => 'Hiika';

  @override
  String get lyricsTranslationOff => 'Dhaamsameera';

  @override
  String get translateLanguageTitle => 'Gara hiiki';

  @override
  String get translateLanguageSearch => 'Afaanota barbaadi';

  @override
  String get translateLanguageNoMatch => 'Afaan walsimu hin jiru';

  @override
  String get translateLanguageSuggested => 'Kan yaadame';

  @override
  String get translateLanguageAll => 'Afaanota hunda';

  @override
  String get translateLineHint => 'Hiika';

  @override
  String get translateNothingYet => 'Dura yoo xiqqaate sarara tokko hiiki';

  @override
  String reviewTranslationInto(String language) {
    return 'Gara $language';
  }

  @override
  String get reviewCheckTranslation =>
      'Hiikni waan sarari tokkoon tokkoon jedhu ibsa';

  @override
  String translateProgress(int done, int total) {
    return 'Sarara $total keessaa $done hiikameera';
  }

  @override
  String get translateInto => 'Gara hiiki';

  @override
  String get lyricsTranslationNoneYet =>
      'Faarfannaan kun hanga ammaatti hiika hin qabu.';

  @override
  String get lyricsTranslateAnother => 'Gara afaan biraatti hiiki';

  @override
  String get translateLanguageStarted => 'Wixineessa kana keessa';

  @override
  String get translateSendTitle => 'Hiikota kamiin ergita?';

  @override
  String get translateSendBody =>
      'Afaan tokkoon tokkoon kophaatti sakatta\'ama.';

  @override
  String get songDelete => 'Haqi';

  @override
  String get songDeleteTitle => 'Bilbila kee irraa haqamuu?';

  @override
  String songDeleteMessage(String title) {
    return '“$title” bilbila kana irraa ni haqama. Kun deebi\'uu hin danda\'u.';
  }

  @override
  String songDeleteManyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faarfannaaleen $count',
      one: 'Faarfannaan 1',
    );
    return '$_temp0 bilbila kana irraa ni haqamu. Kun deebi\'uu hin danda\'u.';
  }

  @override
  String get songDeleteFailed => 'Faayilicha haquun hin danda\'amne.';

  @override
  String get libraryTabGenres => 'Gosoota';

  @override
  String get unknownGenre => 'Gosa hin beekamne';

  @override
  String genreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gosoota $count',
      one: 'Gosa 1',
    );
    return '$_temp0';
  }

  @override
  String get genresEmptyTitle => 'Ammaaf gosni hin jiru';

  @override
  String get genresEmptyMessage =>
      'Faarfannaawwan gosa faayila isaanii keessatti kuufameen asitti mul\'atu.';

  @override
  String get genreGoneTitle => 'Gosni hin argamne';

  @override
  String get genreGoneMessage =>
      'Faarfannaawwan kee keessaa gosa kana kan qabu hin jiru.';

  @override
  String get contributeSendLive => 'Akkuma ergitaniin ni maxxanfama.';

  @override
  String contributeSendWaiting(int days) {
    return 'Namni rakkoo yoo hin argatin, guyyoota $days keessatti ni maxxanfama.';
  }

  @override
  String get contributeSendReviewer =>
      'Kutaan kun cufameera, kanaaf gamaggamaan jijjiirama kee dursee ilaala.';

  @override
  String get myContributionsUndone => 'Deebi\'e';

  @override
  String myContributionsGoesLive(String date) {
    return '$date ni maxxanfama';
  }

  @override
  String get myContributionsReviewerLocked =>
      'Gamaggamaan dursee ilaala: faarfannaan cufameera.';

  @override
  String get myContributionsReviewerStale =>
      'Gamaggamaan dursee ilaala: erga jalqabdee booda faarfannaan jijjiirameera.';

  @override
  String get myContributionsReviewerDuplicate =>
      'Gamaggamaan dursee ilaala: faarfannaan duraan Zema keessa jiraachuu danda\'a.';

  @override
  String get myContributionsReviewerObjection =>
      'Gamaggamaan dursee ilaala: namni tokko rakkoo itti argateera.';

  @override
  String get myContributionsUndo => 'Deebisi';

  @override
  String get myContributionsUndoTitle => 'Jijjiirama kana deebiftaa?';

  @override
  String get myContributionsUndoBody =>
      'Faarfannaan akka duraanii ta\'ee deebi\'a.';

  @override
  String get myContributionsUndoFailed =>
      'Deebisuun hin danda\'amne: faarfannaan sana booda jijjiirameera.';

  @override
  String contributionUndoneMessage(String title) {
    return '“$title” deebi\'eera.';
  }

  @override
  String get profileLevelNew => 'Gumaachaa haaraa';

  @override
  String get profileLevelTrusted => 'Gumaachaa amanamaa';

  @override
  String get profileLevelReviewer => 'Gamaggamaa';

  @override
  String get profileLevelAdmin => 'Bulchaa';

  @override
  String profilePoints(int count) {
    return 'Qabxii $count';
  }

  @override
  String get profileToTrusted =>
      'Amanamaa ta\'uuf, akka jijjiiramni kee battalumatti maxxanfamuuf:';

  @override
  String profileToTrustedPoints(int count) {
    return 'Qabxii $count dabalataa';
  }

  @override
  String profileToTrustedAccepted(int count) {
    return 'Gumaacha maxxanfame $count dabalataa';
  }

  @override
  String get profileToTrustedUndone => 'gumaacha kufaa ykn deebi\'e xiqqaa';

  @override
  String get pointsTitle => 'Qabxii';

  @override
  String get pointsEmpty =>
      'Ammaaf qabxiin hin jiru. Yeroo gumaachi kee maxxanfamu qabxii argatta.';

  @override
  String get pointsNewLyrics => 'Walaloo haaraa';

  @override
  String get pointsSync => 'Walsimsiisuu';

  @override
  String get pointsTranslation => 'Hiika';

  @override
  String get pointsCorrection => 'Sirreeffama';

  @override
  String get pointsRecording => 'Waraabbii';

  @override
  String get pointsUndone => 'Deebi\'e';

  @override
  String get pointsRejected => 'Fudhatama dhabe';

  @override
  String get pointsReport => 'Gabaasa mirkanaa\'e';

  @override
  String get wantedTitle => 'Barbaachisoo';

  @override
  String get wantedHint =>
      'Faarfannaawwan dhaggeeffattoonni gargaarsa barbaadan.';

  @override
  String get wantedNeedsLyrics => 'Bilbila kee irra, walaloo hin qabu';

  @override
  String get wantedSync => 'Walsimsiisuu barbaada';

  @override
  String get wantedResync =>
      'Walaloon jijjiirameera: walsimsiisuu haaraa barbaada';

  @override
  String get wantedReported => 'Gabaafameera: sirreeffama barbaada';

  @override
  String get wantedTranslation => 'Hiika barbaada';

  @override
  String get reportReasonWrongTranslation => 'Hiika dogoggoraa';

  @override
  String get reviewWaitingTitle => 'Maxxanfamuuf eegaa jira';

  @override
  String get reviewWaitingEmpty => 'Wanti eegaa jiru hin jiru.';

  @override
  String get reviewObject => 'Mormi';

  @override
  String get reviewObjectTitle => 'Maaltu dogoggora?';

  @override
  String get reviewObjected => 'Gamaggamaatti ergameera.';

  @override
  String get creditsTitle => 'Hirmaattota';

  @override
  String get creditsTooltip => 'Jechoota kana kan qopheessan';

  @override
  String get creditsVerified => 'Jechoota mirkanaaʼan';

  @override
  String get creditsVerifiedNote =>
      'Xumuramee mirkanaaʼeera. Jijjiiramni dura gara gamaaggamaatti deema.';

  @override
  String get creditsLyrics => 'Jechoota';

  @override
  String get creditsSync => 'Walsimsiisuu';

  @override
  String creditsTranslation(String language) {
    return 'Hiikkaa · $language';
  }

  @override
  String get contributeYoutubeSyncNote =>
      'Itti aansee viidiyoon taphachiisaa YouTube keessatti taphata, sararoota yeroodhaan walsimsiisuu dandeessa. Isa fayyadamuun Haala Tajaajila YouTube irratti walii galta.';

  @override
  String get youtubeTerms => 'Haala YouTube';

  @override
  String get googlePrivacy => 'Imaammata dhuunfaa Google';

  @override
  String get contributeVideoOffline =>
      'Viidiyoon fe\'amuu hin dandeenye. Walqunnamtii kee mirkaneessi.';

  @override
  String get contributeVideoNotFound =>
      'YouTube viidiyoo kana argachuu hin dandeenye. Dhuunfaa yookaan haqame ta\'uu danda\'a.';

  @override
  String get contributeVideoNotEmbeddable =>
      'Abbaan viidiyoo kanaa YouTube keessatti qofa akka taphatu hayyama.';

  @override
  String get contributeVideoProblem =>
      'Viidiyoon kun asitti taphachuu hin danda\'u.';

  @override
  String get tapSyncUseApp => 'Appii YouTube fayyadami';

  @override
  String get tapSyncMessage =>
      'Viidiyoon appii YouTube keessatti banama, foddaan Zema xiqqaan jalaan mul\'ata. Sararri tokkoon tokkoon yeroo jalqabu furtuu tuqi. Zema mata duree fi iddoo viidiyoon ga\'e qofa dubbisa, bilbila kana irratti. Yeroo xumurtu gara Zema deebi\'i.';

  @override
  String get tapSyncNeedsAccess =>
      'Kun bakka viidiyoon ga\'e arguuf Hayyama beeksisaa, foddaa agarsiisuuf immoo Appiiwwan biroo irratti agarsiisuu barbaada. Lamaanuu hayyami, sana booda irra deebi\'ii yaali.';

  @override
  String get tapSyncStart => 'YouTube bani';

  @override
  String get tapSyncWaiting => 'Viidiyicha YouTube irratti taphachiisi';

  @override
  String get tapSyncUseVideo => 'Viidiyoo biraa? Sirrii yoo ta\'e tuqi';

  @override
  String get tapSyncDone => 'Xumurame. Gara Zema deebi\'i';

  @override
  String get tapSyncClose => 'Walsimsiisuu dhaabi';

  @override
  String get homeDetectedUnknown => 'Zema ammaaf walaloo kanaa hin qabu.';

  @override
  String get homeDetectedFind => 'Faarfannaa barbaadi';

  @override
  String get homeFloatingOffTitle => 'Walaloon bololi\'aan cufaadha';

  @override
  String get homeFloatingOffBody =>
      'YouTube fi Telegram irratti walaloo agarsiisuuf Zema hayyama lama si irraa barbaada.';

  @override
  String get homeFloatingOffSetUp => 'Qopheessi';

  @override
  String get actionNotNow => 'Amma miti';

  @override
  String get actionContinue => 'Itti fufi';

  @override
  String get notificationAccessMessage =>
      'Zema Hayyama beeksisaa kan fayyadamu YouTube, YouTube Music yookaan Telegram faarfannaa kam akka taphachiisaa jiru fi iddoo inni ga\'e arguuf, yeroo Zema cufaa ta\'ettis, walaloo agarsiisuuf. Kun bilbila kee irratti hafa. Zema barreeffama beeksisa keetii gonkumaa hin dubbisu. Yeroo barbaaddetti cufuu dandeessa.';
}
