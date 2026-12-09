import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;
import 'package:zema_data/zema_data.dart';

import 'import_page.dart';
import 'session.dart';

/// The real page: its address and `localStorage`. Web only.
class PageBrowser implements Browser {
  const PageBrowser();

  @override
  Uri get location => Uri.parse(web.window.location.href);

  @override
  void go(Uri url) => web.window.location.assign(url.toString());

  @override
  void replaceLocation(Uri url) =>
      web.window.history.replaceState(null, '', url.toString());
}

/// The signed-in session, in `localStorage` (only this site can read it).
class LocalSessionStore implements SessionStore {
  const LocalSessionStore();

  static const _key = 'zema.admin.session';

  @override
  Future<String?> read() async => web.window.localStorage.getItem(_key);

  @override
  Future<void> write(String session) async =>
      web.window.localStorage.setItem(_key, session);

  @override
  Future<void> clear() async => web.window.localStorage.removeItem(_key);
}

/// Keeps the sign-in's code verifier while the browser is away at Google.
class LocalRedirectStorage extends GotrueAsyncStorage {
  const LocalRedirectStorage();

  @override
  Future<String?> getItem({required String key}) async =>
      web.window.localStorage.getItem(key);

  @override
  Future<void> setItem({required String key, required String value}) async =>
      web.window.localStorage.setItem(key, value);

  @override
  Future<void> removeItem({required String key}) async =>
      web.window.localStorage.removeItem(key);
}

/// Lets the moderator pick files accepted by [accept]; their names and
/// bytes, none when they cancel.
Future<List<PickedFile>> pickFiles(String accept) async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..multiple = true
    ..accept = accept;
  final picked = Completer<List<web.File>>();
  input
    ..onchange = (web.Event _) {
      final files = input.files;
      picked.complete([
        for (var i = 0; i < (files?.length ?? 0); i++) files!.item(i)!,
      ]);
    }.toJS
    ..addEventListener(
      'cancel',
      (web.Event _) {
        if (!picked.isCompleted) picked.complete(const []);
      }.toJS,
    )
    ..click();
  return [
    for (final file in await picked.future)
      (
        name: file.name,
        bytes: (await file.arrayBuffer().toDart).toDart.asUint8List(),
      ),
  ];
}

/// Saves [text] as a download named [name].
void downloadText(String name, String text) {
  final url = web.URL.createObjectURL(
    web.Blob(
      [utf8.encode(text).toJS].toJS,
      web.BlobPropertyBag(type: 'text/csv;charset=utf-8'),
    ),
  );
  web.HTMLAnchorElement()
    ..href = url
    ..download = name
    ..click();
  web.URL.revokeObjectURL(url);
}
