import 'models.dart';

/// Orders for the Library list. [added] keeps the stored order.
enum PlaylistSort {
  added('Date added'),
  name('Name'),
  checked('Last checked'),
  fresh('Most new videos');

  const PlaylistSort(this.label);
  final String label;
}

/// Returns a sorted copy. Ties keep the stored order.
List<Playlist> sortPlaylists(List<Playlist> lists, PlaylistSort by) {
  final indexed = [for (var i = 0; i < lists.length; i++) (i, lists[i])];
  int cmp((int, Playlist) a, (int, Playlist) b) {
    final r = switch (by) {
      PlaylistSort.added => 0,
      PlaylistSort.name => a.$2.title.toLowerCase().compareTo(b.$2.title.toLowerCase()),
      // Never checked goes last.
      PlaylistSort.checked => (b.$2.lastSynced ?? DateTime(0)).compareTo(a.$2.lastSynced ?? DateTime(0)),
      PlaylistSort.fresh => b.$2.newCount.compareTo(a.$2.newCount),
    };
    return r != 0 ? r : a.$1.compareTo(b.$1);
  }

  indexed.sort(cmp);
  return [for (final (_, p) in indexed) p];
}
