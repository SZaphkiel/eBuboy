import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/current_user_provider.dart';
import '../../application/feed_providers.dart';
import '../../domain/post.dart';

/// Admin-only bottom sheet that appends a transparency log entry.
Future<void> showStatusUpdateSheet(BuildContext context, Post post) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _StatusUpdateSheet(post: post),
  );
}

class _StatusUpdateSheet extends ConsumerStatefulWidget {
  const _StatusUpdateSheet({required this.post});

  final Post post;

  @override
  ConsumerState<_StatusUpdateSheet> createState() => _StatusUpdateSheetState();
}

class _StatusUpdateSheetState extends ConsumerState<_StatusUpdateSheet> {
  late ReportStatus _status = widget.post.status ?? ReportStatus.pending;
  late double _progress = (widget.post.progressPercent ?? 0).toDouble();
  late final _team = TextEditingController(text: widget.post.assignedTeam);
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _team.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_note.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a short note for the public log.')),
      );
      return;
    }
    setState(() => _saving = true);
    final admin = ref.read(currentUserProvider);
    try {
      await ref
          .read(feedRepositoryProvider)
          .updateStatus(
            postId: widget.post.id,
            status: _status,
            adminUid: admin.uid,
            adminName: admin.displayName,
            note: _note.text.trim(),
            assignedTeam: _team.text.trim().isEmpty ? null : _team.text.trim(),
            progressPercent: _status == ReportStatus.resolved
                ? 100
                : _progress.round(),
          );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Update failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Update status', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(widget.post.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 16),
          SegmentedButton<ReportStatus>(
            segments: [
              for (final s in ReportStatus.values)
                ButtonSegment(value: s, label: Text(s.label)),
            ],
            selected: {_status},
            onSelectionChanged: (s) => setState(() => _status = s.first),
          ),
          if (_status == ReportStatus.inProgress) ...[
            const SizedBox(height: 12),
            Text('Progress: ${_progress.round()}%'),
            Slider(
              value: _progress,
              max: 100,
              divisions: 20,
              onChanged: (v) => setState(() => _progress = v),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _team,
            decoration: const InputDecoration(
              labelText: 'Assigned team',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Public log note',
              hintText: 'e.g. Asphalt delivered, patching starts tomorrow 7 AM',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Publish update'),
          ),
        ],
      ),
    );
  }
}
