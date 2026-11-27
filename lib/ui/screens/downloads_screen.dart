import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../app/bootstrap.dart';
import '../../app/theme.dart';
import '../../services/download_queue.dart';
import '../format.dart';
import '../widgets/common.dart';
import '../widgets/entry_actions.dart';

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([s.queue, s.library]),
      builder: (context, _) {
        final jobs = s.queue.jobs;
        final q = s.queue;
        final failed = jobs.where((j) => j.state == JobState.failed).length;
        final pending = jobs.length - failed;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Downloads'),
            actions: [
              if (failed > 0) TextButton(onPressed: q.retryAllFailed, child: Text('Retry $failed failed')),
              if (pending > 0 || q.paused)
                IconButton(
                  tooltip: q.paused ? 'Resume all' : 'Pause all',
                  onPressed: q.paused ? q.resumeAll : q.pauseAll,
                  icon: Icon(q.paused ? PhosphorIconsFill.play : PhosphorIconsFill.pause),
                ),
              if (jobs.isNotEmpty)
                PopupMenuButton<VoidCallback>(
                  tooltip: 'More',
                  icon: const Icon(PhosphorIconsBold.dotsThree),
                  onSelected: (action) => action(),
                  itemBuilder: (_) => [
                    if (failed > 0) PopupMenuItem(value: q.clearFailed, child: Text('Clear $failed failed')),
                    PopupMenuItem(value: () => _confirmCancelAll(context, q), child: const Text('Cancel all')),
                  ],
                ),
              const SizedBox(width: 8),
            ],
          ),
          body: jobs.isEmpty && !q.paused
              ? const EmptyState(
                  icon: PhosphorIconsRegular.downloadSimple,
                  title: 'Nothing downloading',
                  body: 'Pick videos in a playlist and tap Download. Finished files show up in their playlist.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: jobs.length + (q.paused ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (q.paused) {
                      if (i == 0) return _PausedBanner(onResume: q.resumeAll);
                      i--;
                    }
                    return _JobRow(job: jobs[i]);
                  },
                ),
        );
      },
    );
  }
}

Future<void> _confirmCancelAll(BuildContext context, DownloadQueue q) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Cancel all downloads?'),
      content: const Text('Every waiting, running and failed download leaves the list. Saved files stay.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Cancel all')),
      ],
    ),
  );
  if (ok ?? false) q.cancelAll();
}

class _PausedBanner extends StatelessWidget {
  const _PausedBanner({required this.onResume});
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(Tokens.gutter, 0, Tokens.gutter, 8),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(Tokens.radiusSurface),
      ),
      child: Row(
        children: [
          Icon(PhosphorIconsRegular.pause, color: cs.primary),
          const SizedBox(width: 12),
          const Expanded(child: Text('Downloads are paused. Stopped ones pick up where they left off.')),
          TextButton(onPressed: onResume, child: const Text('Resume')),
        ],
      ),
    );
  }
}

class _JobRow extends StatelessWidget {
  const _JobRow({required this.job});
  final DownloadJob job;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final entry = s.library.byId(job.playlistId)?.entry(job.entryId);
    final pr = job.progress;
    final status = switch (job.state) {
      JobState.queued when s.queue.paused => 'Paused',
      JobState.queued => 'Waiting',
      JobState.failed => job.error ?? 'Failed',
      JobState.running when job.note != null => job.note!,
      JobState.running => [
        if (pr?.fraction != null) '${(pr!.fraction! * 100).round()}%',
        if (pr?.speedBps != null) formatSpeed(pr!.speedBps),
        if (pr?.eta != null) '${formatDuration(pr!.eta)} left',
      ].join('   '),
    };
    // Long-press or right-click opens the same menu as in the playlist
    // (copy link, skip and so on).
    void actions() => showEntryActions(context, playlistId: job.playlistId, entryId: job.entryId);
    return InkWell(
      onLongPress: entry == null ? null : actions,
      onSecondaryTap: entry == null ? null : actions,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Tokens.gutter, vertical: 8),
        child: Row(
          children: [
            EntryThumb(entry: entry, width: 80),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(job.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.textTheme.bodyLarge),
                  const SizedBox(height: 6),
                  if (job.state == JobState.running && job.note == null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(value: pr?.fraction, minHeight: 3),
                    ),
                  const SizedBox(height: 6),
                  Text(
                    status.isEmpty ? 'Starting' : status,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.bodySmall?.copyWith(
                      color: job.state == JobState.failed ? t.colorScheme.error : null,
                    ),
                  ),
                ],
              ),
            ),
            if (job.state == JobState.failed)
              IconButton(
                tooltip: 'Retry',
                onPressed: () => s.queue.retry(job),
                icon: const Icon(PhosphorIconsRegular.arrowCounterClockwise),
              ),
            IconButton(
              tooltip: job.state == JobState.failed ? 'Dismiss' : 'Cancel',
              onPressed: () => s.queue.cancel(job),
              icon: const Icon(PhosphorIconsRegular.x),
            ),
          ],
        ),
      ),
    );
  }
}
