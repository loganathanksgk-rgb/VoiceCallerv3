// lib/screens/voice_notes_screen.dart
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import '../db/database_helper.dart';
import '../models/models.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';

// ════════════════════════════════════════════════════════════════
// VOICE NOTES LIST SCREEN
// ════════════════════════════════════════════════════════════════
class VoiceNotesScreen extends StatefulWidget {
  const VoiceNotesScreen({super.key});
  @override State<VoiceNotesScreen> createState() => _VoiceNotesScreenState();
}

class _VoiceNotesScreenState extends State<VoiceNotesScreen> {
  final _db = DatabaseHelper.instance;
  List<VoiceNote> _notes = [];
  final _player = AudioPlayer();
  int? _playingId;
  bool _isPlaying = false;

  @override void initState() { super.initState(); _load(); }
  @override void dispose() { _player.dispose(); super.dispose(); }

  Future<void> _load() async {
    final notes = await _db.getNotes();
    if (mounted) setState(() => _notes = notes);
  }

  Future<void> _togglePlay(VoiceNote note) async {
    if (_playingId == note.id && _isPlaying) {
      await _player.pause();
      setState(() => _isPlaying = false);
    } else {
      await _player.stop();
      final file = File(note.filePath);
      if (!await file.exists()) {
        if (mounted) context.showSnack('File not found', isError: true); return;
      }
      await _player.play(DeviceFileSource(note.filePath));
      setState(() { _playingId = note.id; _isPlaying = true; });
      _player.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _isPlaying = false);
      });
    }
  }

  Future<void> _rename(VoiceNote note) async {
    final ctrl = TextEditingController(text: note.name);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename Note'),
        content: TextField(
          controller: ctrl, autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Rename'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      await _db.updateNote(note.copyWith(name: result));
      _load();
    }
  }

  Future<void> _delete(VoiceNote note) async {
    final ok = await showConfirmDialog(context,
        title: 'Delete Note', message: 'Delete "${note.name}"?');
    if (!ok) return;
    await _player.stop();
    final file = File(note.filePath);
    if (await file.exists()) await file.delete();
    await _db.deleteNote(note.id!);
    _load();
    if (mounted) context.showSnack('"${note.name}" deleted');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPage,
      body: Column(children: [
        VCHeader(
          title: 'Voice Notes',
          subtitle: '${_notes.length} / 5 notes stored',
        ),
        // Slot indicator
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(children: [
            ...List.generate(5, (i) => Expanded(
              child: Container(
                margin: const EdgeInsets.only(right: 4),
                height: 6,
                decoration: BoxDecoration(
                  color: i < _notes.length ? AppTheme.primary : AppTheme.divider,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            )),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(children: [
            Text('${5 - _notes.length} slot${5 - _notes.length == 1 ? '' : 's'} available',
                style: GoogleFonts.nunito(fontSize: 12, color: AppTheme.textSecondary)),
            const Spacer(),
            if (_notes.length >= 5)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.warningBg, borderRadius: BorderRadius.circular(8)),
                child: Text('Oldest will be replaced on next save',
                    style: GoogleFonts.nunito(fontSize: 11, color: AppTheme.warning,
                        fontWeight: FontWeight.w600)),
              ),
          ]),
        ),
        Expanded(
          child: _notes.isEmpty
              ? EmptyState(
                  icon: Icons.mic_none,
                  title: 'No voice notes yet',
                  message: 'Record a voice message to use in your campaigns',
                  buttonLabel: 'Record Now',
                  onAction: _openRecording,
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 100),
                  itemCount: _notes.length,
                  itemBuilder: (_, i) => _NoteCard(
                    note: _notes[i],
                    isPlaying: _playingId == _notes[i].id && _isPlaying,
                    onPlay: () => _togglePlay(_notes[i]),
                    onRename: () => _rename(_notes[i]),
                    onDelete: () => _delete(_notes[i]),
                  ),
                ),
        ),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openRecording,
        icon: const Icon(Icons.mic),
        label: Text('Record', style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Future<void> _openRecording() async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => const RecordingScreen()));
    _load();
  }
}

class _NoteCard extends StatelessWidget {
  final VoiceNote note;
  final bool isPlaying;
  final VoidCallback onPlay, onRename, onDelete;
  const _NoteCard({required this.note, required this.isPlaying,
      required this.onPlay, required this.onRename, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isPlaying ? AppTheme.primary : AppTheme.divider,
              width: isPlaying ? 1.5 : 1),
        ),
        child: Row(children: [
          // Play button
          GestureDetector(
            onTap: onPlay,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: isPlaying ? AppTheme.primary : AppTheme.primaryBg,
                shape: BoxShape.circle,
              ),
              child: Icon(isPlaying ? Icons.pause : Icons.play_arrow,
                  color: isPlaying ? Colors.white : AppTheme.primary, size: 24),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(note.name, style: GoogleFonts.nunito(
                  fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              // Waveform visualization (decorative bars)
              SizedBox(
                height: 20,
                child: Row(
                  children: List.generate(24, (i) {
                    final heights = [8.0, 14.0, 6.0, 18.0, 10.0, 16.0, 8.0, 20.0,
                        12.0, 7.0, 15.0, 9.0, 18.0, 11.0, 6.0, 14.0, 8.0, 16.0,
                        10.0, 20.0, 7.0, 13.0, 9.0, 5.0];
                    return Container(
                      margin: const EdgeInsets.only(right: 2),
                      width: 3,
                      height: heights[i % heights.length],
                      decoration: BoxDecoration(
                        color: isPlaying
                            ? AppTheme.primary.withOpacity(0.6 + (i % 3) * 0.1)
                            : AppTheme.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 4),
              Row(children: [
                Icon(Icons.access_time, size: 12, color: AppTheme.textHint),
                const SizedBox(width: 4),
                Text(note.durationFormatted,
                    style: GoogleFonts.nunito(fontSize: 12, color: AppTheme.textSecondary)),
              ]),
            ],
          )),
          PopupMenuButton<String>(
            onSelected: (v) { if (v == 'rename') onRename(); else onDelete(); },
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'rename',
                  child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 10), Text('Rename')])),
              const PopupMenuItem(value: 'delete',
                  child: Row(children: [Icon(Icons.delete_outline, size: 18, color: Colors.red), SizedBox(width: 10), Text('Delete', style: TextStyle(color: Colors.red))])),
            ],
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.more_vert, color: AppTheme.textHint, size: 20),
            ),
          ),
        ]),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// RECORDING SCREEN
// ════════════════════════════════════════════════════════════════
class RecordingScreen extends StatefulWidget {
  const RecordingScreen({super.key});
  @override State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen> with TickerProviderStateMixin {
  final _db = DatabaseHelper.instance;
  final _recorder = AudioRecorder();
  final _player = AudioPlayer();
  final _nameCtrl = TextEditingController();

  String? _recordedPath;
  bool _isRecording = false;
  bool _isPlaying = false;
  bool _showSave = false;
  int _elapsedSec = 0;
  int _recordedDurationMs = 0;
  Timer? _timer;

  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.9, end: 1.1).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _pulseCtrl.stop();
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _isPlaying = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    _player.dispose();
    _nameCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    final granted = await Permission.microphone.request();
    if (!granted.isGranted) {
      if (mounted) context.showSnack('Microphone permission required', isError: true);
      return;
    }
    final dir = await getApplicationDocumentsDirectory();
    final notesDir = Directory('${dir.path}/voice_notes');
    await notesDir.create(recursive: true);
    final path = '${notesDir.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000), path: path);
    setState(() { _isRecording = true; _elapsedSec = 0; _showSave = false; _recordedPath = path; });
    _pulseCtrl.repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSec++);
    });
  }

  Future<void> _stopRecording() async {
    _timer?.cancel();
    _pulseCtrl.stop();
    final path = await _recorder.stop();
    _recordedDurationMs = _elapsedSec * 1000;
    setState(() { _isRecording = false; _showSave = true; if (path != null) _recordedPath = path; });
  }

  Future<void> _togglePlay() async {
    if (_recordedPath == null) return;
    if (_isPlaying) {
      await _player.pause();
      setState(() => _isPlaying = false);
    } else {
      await _player.play(DeviceFileSource(_recordedPath!));
      setState(() => _isPlaying = true);
    }
  }

  void _discard() {
    if (_recordedPath != null) File(_recordedPath!).delete().catchError((_) {});
    setState(() { _showSave = false; _recordedPath = null; _elapsedSec = 0; });
    _nameCtrl.clear();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      context.showSnack('Please enter a name for this note', isError: true); return;
    }
    if (_recordedPath == null) return;

    final note = VoiceNote(
      name: name,
      filePath: _recordedPath!,
      durationMs: _recordedDurationMs,
    );
    await _db.insertNote(note);
    if (mounted) { Navigator.pop(context); context.showSnack('"$name" saved'); }
  }

  String get _timeStr {
    final m = _elapsedSec ~/ 60;
    final s = _elapsedSec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPage,
      appBar: AppBar(title: const Text('Record Voice Note')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const Spacer(),
          // ── Timer display ──
          Text(_timeStr,
              style: GoogleFonts.nunito(fontSize: 64, fontWeight: FontWeight.w300,
                  color: _isRecording ? AppTheme.error : AppTheme.textPrimary,
                  letterSpacing: -2)),
          const SizedBox(height: 8),
          Text(_isRecording ? 'Recording…' : _showSave ? 'Recording complete' : 'Ready to record',
              style: GoogleFonts.nunito(fontSize: 16, color: AppTheme.textSecondary)),
          const SizedBox(height: 48),
          // ── Record button ──
          ScaleTransition(
            scale: _isRecording ? _pulseAnim : const AlwaysStoppedAnimation(1.0),
            child: GestureDetector(
              onTap: _isRecording ? _stopRecording : (_showSave ? null : _startRecording),
              child: Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isRecording ? AppTheme.error : AppTheme.primary,
                  boxShadow: [
                    BoxShadow(
                      color: (_isRecording ? AppTheme.error : AppTheme.primary).withOpacity(0.35),
                      blurRadius: 24, spreadRadius: 4,
                    ),
                  ],
                ),
                child: Icon(
                  _isRecording ? Icons.stop : Icons.mic,
                  color: Colors.white, size: 44,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _isRecording ? 'Tap to stop' : _showSave ? '' : 'Tap to start recording',
            style: GoogleFonts.nunito(fontSize: 14, color: AppTheme.textHint),
          ),
          const SizedBox(height: 32),
          // ── Playback & Save (shown after recording) ──
          if (_showSave) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Column(children: [
                // Playback row
                Row(children: [
                  GestureDetector(
                    onTap: _togglePlay,
                    child: Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBg, shape: BoxShape.circle),
                      child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow,
                          color: AppTheme.primary, size: 22),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Preview recording',
                          style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary)),
                      Text('Duration: $_timeStr',
                          style: GoogleFonts.nunito(fontSize: 12, color: AppTheme.textSecondary)),
                    ],
                  )),
                ]),
                const SizedBox(height: 16),
                // Name input
                TextFormField(
                  controller: _nameCtrl,
                  autofocus: true,
                  style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w600),
                  decoration: const InputDecoration(
                    labelText: 'Note name',
                    hintText: 'e.g. Birthday Message, Event Reminder…',
                    prefixIcon: Icon(Icons.label_outline),
                  ),
                ),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _discard,
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Discard'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.error,
                        side: const BorderSide(color: AppTheme.error),
                        minimumSize: const Size(0, 46),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save_outlined, size: 18),
                      label: const Text('Save Note'),
                      style: ElevatedButton.styleFrom(minimumSize: const Size(0, 46)),
                    ),
                  ),
                ]),
              ]),
            ),
          ],
          const Spacer(),
        ]),
      ),
    );
  }
}
