// lib/screens/reports_screen.dart
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../db/database_helper.dart';
import '../models/models.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';

// ════════════════════════════════════════════════════════════════
// REPORTS LIST SCREEN
// ════════════════════════════════════════════════════════════════
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _db = DatabaseHelper.instance;
  List<Campaign> _campaigns = [];

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final c = await _db.getCampaigns();
    if (mounted) setState(() => _campaigns = c.where((x) => x.status == 'DONE' || x.status == 'CANCELLED' || x.status == 'RUNNING').toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPage,
      body: Column(children: [
        VCHeader(title: 'Reports', subtitle: '${_campaigns.length} campaign(s) with results'),
        Expanded(
          child: _campaigns.isEmpty
              ? const EmptyState(
                  icon: Icons.assessment_outlined,
                  title: 'No reports yet',
                  message: 'Run a campaign to see call reports here',
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 40),
                  itemCount: _campaigns.length,
                  itemBuilder: (_, i) => _CampaignReportCard(
                    campaign: _campaigns[i],
                    onTap: () => _openDetail(_campaigns[i]),
                  ),
                ),
        ),
      ]),
    );
  }

  Future<void> _openDetail(Campaign c) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => ReportDetailScreen(campaign: c)));
  }
}

class _CampaignReportCard extends StatelessWidget {
  final Campaign campaign;
  final VoidCallback onTap;
  const _CampaignReportCard({required this.campaign, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final attended = campaign.attendedCount;
    final total = campaign.totalContacts;
    final pct = total > 0 ? (attended / total) : 0.0;
    final date = DateFormat('dd MMM yyyy').format(
        DateTime.fromMillisecondsSinceEpoch(campaign.createdAt));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Material(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.divider)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(campaign.name, style: GoogleFonts.nunito(
                    fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary))),
                StatusBadge(status: campaign.status),
              ]),
              const SizedBox(height: 6),
              Row(children: [
                Icon(Icons.group_outlined, size: 13, color: AppTheme.textHint),
                const SizedBox(width: 4),
                Text(campaign.groupName, style: GoogleFonts.nunito(
                    fontSize: 13, color: AppTheme.textSecondary)),
                const SizedBox(width: 12),
                Icon(Icons.calendar_today_outlined, size: 13, color: AppTheme.textHint),
                const SizedBox(width: 4),
                Text(date, style: GoogleFonts.nunito(fontSize: 13, color: AppTheme.textSecondary)),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _MiniStat('Total', '$total', AppTheme.primary)),
                const SizedBox(width: 8),
                Expanded(child: _MiniStat('Attended', '$attended', AppTheme.success)),
                const SizedBox(width: 8),
                Expanded(child: _MiniStat('Missed', '${total - attended}', AppTheme.error)),
              ]),
              const SizedBox(height: 10),
              VCProgressBar(value: pct, color: AppTheme.success),
              const SizedBox(height: 4),
              Text('${(pct * 100).round()}% attendance rate',
                  style: GoogleFonts.nunito(fontSize: 12, color: AppTheme.textSecondary)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label, value; final Color color;
  const _MiniStat(this.label, this.value, this.color);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10)),
    child: Column(children: [
      Text(value, style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
      Text(label, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: color.withOpacity(0.8))),
    ]),
  );
}

// ════════════════════════════════════════════════════════════════
// REPORT DETAIL SCREEN
// ════════════════════════════════════════════════════════════════
class ReportDetailScreen extends StatefulWidget {
  final Campaign campaign;
  const ReportDetailScreen({super.key, required this.campaign});
  @override State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> with SingleTickerProviderStateMixin {
  final _db = DatabaseHelper.instance;
  List<CallLog> _logs = [];
  String _filter = 'ALL'; // ALL, ATTENDED, UNATTENDED, FULL
  bool _exporting = false;
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    _load();
  }

  @override void dispose() { _tabCtrl.dispose(); super.dispose(); }

  Future<void> _load() async {
    final logs = await _db.getLogsByCampaign(widget.campaign.id!);
    if (mounted) setState(() => _logs = logs);
  }

  List<CallLog> get _filtered {
    return switch (_filter) {
      'ATTENDED'   => _logs.where((l) => l.isAttended).toList(),
      'UNATTENDED' => _logs.where((l) => !l.isAttended).toList(),
      'FULL'       => _logs.where((l) => l.isFullListen).toList(),
      _            => _logs,
    };
  }

  Future<void> _exportExcel() async {
    setState(() => _exporting = true);
    try {
      final excel = Excel.createExcel();
      final sheet = excel['Call Report'];
      excel.delete('Sheet1');

      // Header row
      final headers = ['Name', 'Phone', 'Group', 'Status', 'Attended?',
          'Full Listen?', 'Duration (s)', 'Message Played %', 'Attempts', 'Called At'];
      for (int i = 0; i < headers.length; i++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = CellStyle(
          bold: true,
          backgroundColorHex: ExcelColor.fromHexString('#0D7377'),
          fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
          fontSize: 11,
        );
      }

      // Data rows
      for (int i = 0; i < _logs.length; i++) {
        final l = _logs[i];
        final row = i + 1;
        final bg = i % 2 == 0
            ? ExcelColor.fromHexString('#E0F5F3')
            : ExcelColor.fromHexString('#FFFFFF');

        final rowData = [
          l.contactName, l.phoneNumber, l.groupName,
          l.callStatus, l.isAttended ? 'Yes' : 'No',
          l.isFullListen ? 'Yes' : 'No',
          l.durationSec.toString(),
          '${l.messagePlayedPct}%',
          l.attemptNumber.toString(),
          DateFormat('dd-MMM-yyyy HH:mm').format(
              DateTime.fromMillisecondsSinceEpoch(l.calledAt)),
        ];

        for (int j = 0; j < rowData.length; j++) {
          final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: j, rowIndex: row));
          cell.value = TextCellValue(rowData[j]);
          cell.cellStyle = CellStyle(backgroundColorHex: bg);
        }
      }

      // Summary section
      final summaryRow = _logs.length + 2;
      void addSummary(int col, String label, String value, String hexColor) {
        final labelCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: summaryRow));
        labelCell.value = TextCellValue(label);
        labelCell.cellStyle = CellStyle(bold: true, fontSize: 10,
            backgroundColorHex: ExcelColor.fromHexString(hexColor),
            fontColorHex: ExcelColor.fromHexString('#1A2E2E'));
        final valCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: summaryRow + 1));
        valCell.value = TextCellValue(value);
        valCell.cellStyle = CellStyle(bold: true, fontSize: 14,
            backgroundColorHex: ExcelColor.fromHexString(hexColor));
      }

      final attended = _logs.where((l) => l.isAttended).length;
      final fullListen = _logs.where((l) => l.isFullListen).length;
      addSummary(0, 'TOTAL', '${_logs.length}',          '#E0F5F3');
      addSummary(1, 'ATTENDED', '$attended',              '#D5F5E3');
      addSummary(2, 'UNATTENDED', '${_logs.length - attended}', '#FDEDEC');
      addSummary(3, 'FULL LISTEN', '$fullListen',         '#FEF9E7');
      addSummary(4, 'PARTIAL', '${attended - fullListen}','#EBF5FB');

      // Column widths
      sheet.setColWidth(0, 22); sheet.setColWidth(1, 16);
      sheet.setColWidth(2, 16); sheet.setColWidth(3, 14);
      sheet.setColWidth(4, 12); sheet.setColWidth(5, 12);
      sheet.setColWidth(6, 14); sheet.setColWidth(7, 18);
      sheet.setColWidth(8, 10); sheet.setColWidth(9, 22);

      // Save file
      final dir = await getApplicationDocumentsDirectory();
      final reportsDir = Directory('${dir.path}/Reports');
      await reportsDir.create(recursive: true);
      final fileName = 'Report_${widget.campaign.name.replaceAll(' ', '_')}_'
          '${DateFormat('ddMMMyyyy').format(DateTime.now())}.xlsx';
      final file = File('${reportsDir.path}/$fileName');
      final bytes = excel.save();
      if (bytes != null) await file.writeAsBytes(bytes);

      if (mounted) {
        await Share.shareXFiles([XFile(file.path)],
            subject: 'VoiceCaller Report - ${widget.campaign.name}',
            text: 'Call report for campaign "${widget.campaign.name}"');
      }
    } catch (e) {
      if (mounted) context.showSnack('Export failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.campaign;
    final attended = _logs.where((l) => l.isAttended).length;
    final fullListen = _logs.where((l) => l.isFullListen).length;
    final unattended = _logs.length - attended;

    return Scaffold(
      backgroundColor: AppTheme.bgPage,
      appBar: AppBar(
        title: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _exporting
                ? const Padding(padding: EdgeInsets.all(14),
                    child: SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)))
                : IconButton(
                    onPressed: _logs.isEmpty ? null : _exportExcel,
                    icon: const Icon(Icons.download_outlined),
                    tooltip: 'Export Excel',
                  ),
          ),
        ],
      ),
      body: Column(children: [
        // Summary stats
        Container(
          color: AppTheme.primary,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Column(children: [
            Row(children: [
              Expanded(child: _StatBox('Total', '${c.totalContacts}', Colors.white70)),
              Expanded(child: _StatBox('Called', '${_logs.length}', Colors.white70)),
              Expanded(child: _StatBox('Attended', '$attended', const Color(0xFFA8F0CC))),
              Expanded(child: _StatBox('Missed', '$unattended', const Color(0xFFFFB3AE))),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _StatBox('Full Listen', '$fullListen', const Color(0xFFFFE082))),
              Expanded(child: _StatBox('Partial', '${attended - fullListen}', const Color(0xFFB3E5FC))),
              Expanded(child: _StatBox('Rate', '${c.totalContacts > 0 ? (attended * 100 / c.totalContacts).round() : 0}%',
                  const Color(0xFFA8F0CC))),
              Expanded(child: _StatBox('Retries', '${c.maxRetries}', Colors.white70)),
            ]),
          ]),
        ),

        // Filter tabs
        Container(
          color: AppTheme.bgCard,
          child: TabBar(
            controller: _tabCtrl,
            onTap: (i) => setState(() => _filter = ['ALL', 'ATTENDED', 'UNATTENDED', 'FULL'][i]),
            labelColor: AppTheme.primary,
            unselectedLabelColor: AppTheme.textHint,
            indicatorColor: AppTheme.primary,
            labelStyle: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700),
            tabs: [
              Tab(text: 'All (${_logs.length})'),
              Tab(text: 'Attended ($attended)'),
              Tab(text: 'Missed ($unattended)'),
              Tab(text: 'Full ($fullListen)'),
            ],
          ),
        ),

        // Logs list
        Expanded(
          child: _filtered.isEmpty
              ? const EmptyState(
                  icon: Icons.phone_missed_outlined,
                  title: 'No records',
                  message: 'No call logs match this filter',
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 32),
                  itemCount: _filtered.length,
                  itemBuilder: (_, i) => _LogRow(log: _filtered[i]),
                ),
        ),
      ]),
      floatingActionButton: _logs.isEmpty ? null : FloatingActionButton.extended(
        onPressed: _exporting ? null : _exportExcel,
        icon: _exporting
            ? const SizedBox(width: 18, height: 18,
                child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.download_outlined),
        label: Text('Download Excel',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label, value; final Color valueColor;
  const _StatBox(this.label, this.value, this.valueColor);
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: GoogleFonts.nunito(
        fontSize: 22, fontWeight: FontWeight.w800, color: valueColor)),
    Text(label, style: GoogleFonts.nunito(fontSize: 11, color: Colors.white60)),
  ]);
}

class _LogRow extends StatelessWidget {
  final CallLog log;
  const _LogRow({required this.log});

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('dd MMM, hh:mm a')
        .format(DateTime.fromMillisecondsSinceEpoch(log.calledAt));
    final color = log.isAttended ? AppTheme.success : AppTheme.error;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.divider),
        ),
        child: Row(children: [
          // Status dot
          Container(
            width: 10, height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          // Avatar
          ContactAvatar(name: log.contactName, color: color, size: 40),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(log.contactName, style: GoogleFonts.nunito(
                fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(log.phoneNumber, style: GoogleFonts.nunito(
                fontSize: 12, color: AppTheme.textSecondary)),
            Text(time, style: GoogleFonts.nunito(fontSize: 11, color: AppTheme.textHint)),
          ])),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            StatusBadge(status: log.callStatus),
            const SizedBox(height: 4),
            if (log.isAttended)
              Text('${log.messagePlayedPct}% heard',
                  style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600,
                      color: AppTheme.success))
            else
              Text('Attempt #${log.attemptNumber}',
                  style: GoogleFonts.nunito(fontSize: 11, color: AppTheme.textHint)),
            if (log.durationSec > 0)
              Text('${log.durationSec}s',
                  style: GoogleFonts.nunito(fontSize: 11, color: AppTheme.textHint)),
          ]),
        ]),
      ),
    );
  }
}
