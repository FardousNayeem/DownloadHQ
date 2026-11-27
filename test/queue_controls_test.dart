import 'dart:async';

import 'package:downloadhq/data/json_store.dart';
import 'package:downloadhq/data/repositories.dart';
import 'package:downloadhq/domain/models.dart';
import 'package:downloadhq/engine/engine.dart';
import 'package:downloadhq/services/download_queue.dart';
import 'package:downloadhq/services/library_service.dart';
import 'package:downloadhq/services/settings_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemRepo implements LibraryRepository {
  List<Playlist> saved = [];
  @override
  Future<List<Playlist>> load() async => saved;
  @override
  Future<void> save(List<Playlist> p) async => saved = p;
}

class _NullStore implements JsonStore {
  @override
  dynamic noSuchMethod(Invocation i) => Future.value();
}

/// Runs until finished from the test or cancelled.
class _HeldTask implements DownloadTask {
  final _done = Completer<DownloadedFile>();
  bool cancelled = false;
  @override
  Stream<DownloadProgress> get progress => const Stream.empty();
  @override
  Future<DownloadedFile> get result => _done.future;
  @override
  void cancel() {
    cancelled = true;
    if (!_done.isCompleted) _done.completeError(DownloadCancelled());
  }

  void finish() => _done.complete(const DownloadedFile(filePath: '/x.mp4'));
  void fail(String msg) => _done.completeError(EngineException(msg));
}

class _HeldEngine implements YtDlpEngine {
  final tasks = <_HeldTask>[];
  @override
  DownloadTask download(DownloadSpec spec) {
    final t = _HeldTask();
    tasks.add(t);
    return t;
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

Future<void> _tick() => Future<void>.delayed(const Duration(milliseconds: 5));

Future<(DownloadQueue, _HeldEngine)> _queue() async {
  final engine = _HeldEngine();
  final lib = LibraryService(_MemRepo(), engine);
  await lib.load();
  lib.addFromWeb([
    for (final id in ['v1', 'v2']) RemoteEntry(id: id, title: id, url: 'https://www.youtube.com/watch?v=$id'),
  ], const DownloadPrefs(mode: MediaMode.video));
  final settings = SettingsService(SettingsRepository(_NullStore(), '/dl'), const AppSettings(downloadDir: '/dl'));
  final q = DownloadQueue(engine, lib, settings, retryDelay: (_) => Duration.zero);
  return (q, engine);
}

void main() {
  test('pause stops running jobs and starts nothing until resumed', () async {
    final (q, engine) = await _queue();
    q.enqueue(Playlist.webId, ['v1', 'v2']);
    await _tick();
    final started = engine.tasks.length;
    expect(started, greaterThan(0));

    q.pauseAll();
    await _tick();
    expect(q.paused, isTrue);
    expect(engine.tasks.every((t) => t.cancelled), isTrue);
    expect(q.jobs.map((j) => j.state), everyElement(JobState.queued));
    expect(engine.tasks, hasLength(started));

    q.resumeAll();
    await _tick();
    expect(q.paused, isFalse);
    expect(engine.tasks.length, greaterThan(started));
    q.cancelAll();
  });

  test('clear failed drops only failed jobs, cancel all empties the list', () async {
    final (q, engine) = await _queue();
    q.enqueue(Playlist.webId, ['v1']);
    await _tick();
    engine.tasks.single.fail('Video unavailable');
    await _tick();
    q.enqueue(Playlist.webId, ['v2']);
    await _tick();
    expect(q.jobs.map((j) => j.state), [JobState.failed, JobState.running]);

    q.clearFailed();
    expect(q.jobs.map((j) => j.title), ['v2']);

    q.cancelAll();
    await _tick();
    expect(q.jobs, isEmpty);
    expect(engine.tasks.last.cancelled, isTrue);
  });

  test('retry all clears the old note', () async {
    final (q, engine) = await _queue();
    q.enqueue(Playlist.webId, ['v1']);
    await _tick();
    engine.tasks.single.fail('Video unavailable');
    await _tick();
    q.jobs.single.note = 'stale';
    q.pauseAll();
    q.retryAllFailed();
    expect(q.jobs.single.state, JobState.queued);
    expect(q.jobs.single.note, isNull);
  });
}
