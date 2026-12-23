import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/backend/backend_providers.dart';
import '../../../app/database/catalog_dao.dart';
import '../../../app/database/database_provider.dart';
import '../../../app/preferences_provider.dart';

final _log = Logger('catalog.index');

/// What [CatalogIndexRefresher.refresh] did.
enum IndexRefresh {
  /// Fetched and saved.
  refreshed,

  /// Checked: the catalog still has the saved index.
  unchanged,

  /// Skipped: the saved index is recent enough.
  fresh,

  /// Skipped: this build has no backend.
  notConfigured,
}

/// Keeps the phone's copy of the catalog's song index up to date.
class CatalogIndexRefresher {
  CatalogIndexRefresher({
    required this._catalog,
    required this._dao,
    required this._preferences,
  });

  /// How old the index may get before Zema starting or coming back to the
  /// front fetches it again.
  static const maxAge = Duration(minutes: 30);

  /// Where the time of the last refresh is kept (milliseconds since epoch).
  static const refreshedAtKey = 'catalog.indexRefreshedAt';

  /// Where the [CatalogRepository.indexStamp] of the saved index is kept.
  static const stampKey = 'catalog.indexStamp';

  final CatalogRepository? _catalog;
  final CatalogDao _dao;
  final SharedPreferences _preferences;
  Future<IndexRefresh>? _running;

  /// When the index was last refreshed, or null if never.
  DateTime? get refreshedAt => switch (_preferences.getInt(refreshedAtKey)) {
    final ms? => DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
    null => null,
  };

  /// Fetches the index and replaces the saved one, unless it is younger than
  /// [maxAge] (ignored when [force]). Calls made while one runs share it.
  ///
  /// Throws the catalog's [ZemaFailure] when fetching fails; the saved index
  /// is then left as it was.
  Future<IndexRefresh> refresh({bool force = false}) =>
      _running ??= _refresh(force).whenComplete(() => _running = null);

  Future<IndexRefresh> _refresh(bool force) async {
    final catalog = _catalog;
    if (catalog == null) return IndexRefresh.notConfigured;
    final last = refreshedAt;
    if (!force && last != null && clock.now().difference(last) < maxAge) {
      return IndexRefresh.fresh;
    }
    // Read before the index: a change in between is then fetched next time.
    final stamp = await catalog.indexStamp();
    final unchanged =
        stamp != null &&
        last != null &&
        stamp == _preferences.getString(stampKey);
    if (unchanged) {
      await _saveRefreshedAt();
      _log.info('Song index unchanged');
      return IndexRefresh.unchanged;
    }
    final entries = await catalog.index();
    await _dao.replaceAll(entries);
    if (stamp != null) {
      await _preferences.setString(stampKey, stamp);
    } else if (_preferences.containsKey(stampKey)) {
      await _preferences.remove(stampKey);
    }
    await _saveRefreshedAt();
    _log.info('Song index refreshed: ${entries.length} songs');
    return IndexRefresh.refreshed;
  }

  Future<void> _saveRefreshedAt() =>
      _preferences.setInt(refreshedAtKey, clock.now().millisecondsSinceEpoch);
}

final catalogIndexRefresherProvider = Provider<CatalogIndexRefresher>(
  (ref) => CatalogIndexRefresher(
    catalog: ref.watch(catalogRepositoryProvider),
    dao: ref.watch(databaseProvider).catalogDao,
    preferences: ref.watch(sharedPreferencesProvider),
  ),
);

/// The phone's copy of the catalog's song index, by ID. Empty until the
/// first refresh.
final catalogEntriesProvider = StreamProvider<List<CatalogEntry>>(
  (ref) => ref.watch(databaseProvider).catalogDao.watchEntries(),
);

/// How long a failed refresh of the index waits before each try again.
const catalogRetryDelays = [
  Duration(seconds: 15),
  Duration(minutes: 1),
  Duration(minutes: 5),
];

/// Refreshes the index when the app starts or comes back to the front, if
/// it is stale. Failing is normal offline, so it is only logged. Kept alive
/// by the app shell, which also refreshes it when one of the user's
/// contributions is approved.
final catalogStartupRefreshProvider = Provider<void>((ref) {
  Timer? retry;
  var failures = 0;
  void refresh() {
    retry?.cancel();
    retry = null;
    unawaited(
      ref
          .read(catalogIndexRefresherProvider)
          .refresh()
          .then<void>((_) => failures = 0)
          .catchError((Object e) {
            _log.info('Song index not refreshed', e);
            // A slow answer or a bad connection must not leave a new phone
            // without songs until the app is opened again.
            if (failures < catalogRetryDelays.length) {
              retry = Timer(catalogRetryDelays[failures++], refresh);
            }
          }, test: (e) => e is ZemaFailure),
    );
  }

  refresh();
  final lifecycle = AppLifecycleListener(
    onResume: () {
      failures = 0;
      refresh();
    },
  );
  ref.onDispose(() {
    retry?.cancel();
    lifecycle.dispose();
  });
});
