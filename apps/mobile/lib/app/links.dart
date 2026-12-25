/// Zema's public web pages, served with the admin website.
abstract final class ZemaLinks {
  /// The public page of the catalog song [id]: its lyrics, and its video
  /// when it has one. Opens in Zema on phones that have it
  /// (AndroidManifest.xml and the site's assetlinks.json).
  static Uri song(String id) => Uri.https('zema-admin.pages.dev', '/s/$id');

  /// What sharing a song's link sends: its name, then the link.
  static String songText({
    required String id,
    required String title,
    String? artist,
  }) =>
      '${artist == null || artist.isEmpty ? title : '$title – $artist'}'
      '\n${song(id)}';

  static final privacy = Uri.parse('https://zema-admin.pages.dev/privacy');
  static final terms = Uri.parse('https://zema-admin.pages.dev/terms');

  /// YouTube asks apps showing its player to link to these.
  static final youtubeTerms = Uri.parse('https://www.youtube.com/t/terms');
  static final googlePrivacy = Uri.parse('https://policies.google.com/privacy');
}
