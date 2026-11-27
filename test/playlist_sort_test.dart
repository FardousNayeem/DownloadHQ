import 'package:downloadhq/domain/models.dart';
import 'package:downloadhq/domain/playlist_sort.dart';
import 'package:flutter_test/flutter_test.dart';

Playlist _p(String id, String title, {DateTime? synced}) =>
    Playlist(id: id, url: 'u', title: title, entries: const [], lastSynced: synced);

void main() {
  final a = _p('a', 'beta', synced: DateTime(2026, 1, 2));
  final b = _p('b', 'Alpha');
  final c = _p('c', 'gamma', synced: DateTime(2026, 3, 1));
  final lists = [a, b, c];

  List<String> ids(PlaylistSort s) => sortPlaylists(lists, s).map((p) => p.id).toList();

  test('date added keeps the stored order', () => expect(ids(PlaylistSort.added), ['a', 'b', 'c']));
  test('name ignores case', () => expect(ids(PlaylistSort.name), ['b', 'a', 'c']));
  test('last checked puts never checked last', () => expect(ids(PlaylistSort.checked), ['c', 'a', 'b']));
  test('ties keep the stored order', () => expect(ids(PlaylistSort.fresh), ['a', 'b', 'c']));
  test('does not change the input', () {
    sortPlaylists(lists, PlaylistSort.name);
    expect(lists.map((p) => p.id), ['a', 'b', 'c']);
  });
}
