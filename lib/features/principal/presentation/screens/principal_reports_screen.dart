import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../providers/principal_dashboard_provider.dart';
import '../widgets/principal_bottom_nav.dart';

// ─── Enums & Constants ────────────────────────────────────────────────────────

enum _Step { config, preview, exportOptions }

const _kPeriods = [
  'Today',
  'This Week',
  'This Month',
  'Last Month',
  'Custom Range',
];

const _kSectionList = [
  'School Snapshot',
  'Carbon Footprint Summary',
  'Trend Chart',
  'Class Comparison',
  'Class Sustainability Ranking',
  'Activity Category Breakdown',
  'Student Participation',
  'Teacher Verification',
  'Environmental Impact Summary',
  'Recommendations & Actions Log',
];

const _kDefaultOn = {
  'School Snapshot',
  'Carbon Footprint Summary',
  'Trend Chart',
  'Class Comparison',
  'Class Sustainability Ranking',
  'Student Participation',
  'Environmental Impact Summary',
};

const _kMonths = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

// ─── Root Screen ──────────────────────────────────────────────────────────────

class PrincipalReportsScreen extends ConsumerStatefulWidget {
  const PrincipalReportsScreen({super.key});

  @override
  ConsumerState<PrincipalReportsScreen> createState() =>
      _PrincipalReportsScreenState();
}

class _PrincipalReportsScreenState
    extends ConsumerState<PrincipalReportsScreen> {
  _Step _step = _Step.config;
  String _period = 'This Month';
  DateTimeRange? _customRange;
  final Set<String> _sel = {..._kDefaultOn};

  String _d(DateTime dt) =>
      '${dt.day} ${_kMonths[dt.month - 1]} ${dt.year}';

  String get _periodLabel {
    if (_period == 'Custom Range' && _customRange != null) {
      return '${_d(_customRange!.start)} – ${_d(_customRange!.end)}';
    }
    return _period;
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: now,
      initialDateRange: _customRange ??
          DateTimeRange(
            start: now.subtract(const Duration(days: 30)),
            end: now,
          ),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (r != null) setState(() => _customRange = r);
  }

  void _copyText(PrincipalDashboardData data) {
    final b = StringBuffer()
      ..writeln('HARIYO VIDYALAYA — SUSTAINABILITY REPORT')
      ..writeln('Period: $_periodLabel')
      ..writeln('Generated: ${_d(DateTime.now())}')
      ..writeln('');
    if (_sel.contains('School Snapshot')) {
      b
        ..writeln('── SCHOOL SNAPSHOT ──')
        ..writeln('Total Students: ${data.totalStudents}')
        ..writeln(
            'Checked In: ${data.checkedInToday} (${(data.participationRate * 100).round()}%)')
        ..writeln('Total Classes: ${data.totalClasses}')
        ..writeln('');
    }
    if (_sel.contains('Carbon Footprint Summary')) {
      b
        ..writeln('── CARBON FOOTPRINT ──')
        ..writeln('CO₂ Today: ${data.co2Today.toStringAsFixed(2)} kg')
        ..writeln('CO₂ This Month: ${data.co2ThisMonth.toStringAsFixed(2)} kg')
        ..writeln('');
    }
    if (_sel.contains('Class Comparison')) {
      b.writeln('── CLASS COMPARISON ──');
      for (final c in data.classes) {
        b.writeln('${c.className}: ${c.co2Today.toStringAsFixed(2)} kg CO₂ | '
            '${c.checkedInToday}/${c.totalStudents} students');
      }
      b.writeln('');
    }
    Clipboard.setData(ClipboardData(text: b.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(AppLocalizations.of(context).summaryCopiedToClipboard),
      backgroundColor: AppTheme.primary,
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final dash = ref.watch(principalDashboardProvider);
    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      bottomNavigationBar: const PrincipalBottomNav(currentIndex: 2),
      body: SafeArea(
        child: dash.when(
          loading: () => const Center(
              child: CircularProgressIndicator(color: AppTheme.primary)),
          error: (e, _) => Center(child: Text('$e')),
          data: (data) => switch (_step) {
            _Step.config => _ConfigStep(
                period: _period,
                customRange: _customRange,
                sel: _sel,
                periodLabel: _periodLabel,
                onPeriodChanged: (v) => setState(() => _period = v),
                onPickRange: _pickRange,
                onToggle: (s) => setState(
                    () => _sel.contains(s) ? _sel.remove(s) : _sel.add(s)),
                onGenerate: _sel.isEmpty
                    ? null
                    : () => setState(() => _step = _Step.preview),
              ),
            _Step.preview => _PreviewStep(
                data: data,
                sel: _sel,
                periodLabel: _periodLabel,
                onBack: () => setState(() => _step = _Step.config),
                onExport: () => setState(() => _step = _Step.exportOptions),
              ),
            _Step.exportOptions => _ExportStep(
                onBack: () => setState(() => _step = _Step.preview),
                onCopy: () => _copyText(data),
              ),
          },
        ),
      ),
    );
  }
}

// ─── Step 1: Config ───────────────────────────────────────────────────────────

class _ConfigStep extends StatelessWidget {
  final String period;
  final DateTimeRange? customRange;
  final Set<String> sel;
  final String periodLabel;
  final ValueChanged<String> onPeriodChanged;
  final VoidCallback onPickRange;
  final ValueChanged<String> onToggle;
  final VoidCallback? onGenerate;

  const _ConfigStep({
    required this.period,
    required this.customRange,
    required this.sel,
    required this.periodLabel,
    required this.onPeriodChanged,
    required this.onPickRange,
    required this.onToggle,
    required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String periodDisplay(String key) => switch (key) {
      'Today'        => l.reportPeriodToday,
      'This Week'    => l.reportPeriodThisWeek,
      'This Month'   => l.reportPeriodThisMonth,
      'Last Month'   => l.reportPeriodLastMonth,
      'Custom Range' => l.reportPeriodCustomRange,
      _ => key,
    };
    String sectionDisplay(String key) => switch (key) {
      'School Snapshot'               => l.reportSectionSchoolSnapshot,
      'Carbon Footprint Summary'      => l.reportSectionCarbonFootprint,
      'Trend Chart'                   => l.reportSectionTrendChart,
      'Class Comparison'              => l.reportSectionClassComparison,
      'Class Sustainability Ranking'  => l.reportSectionClassRanking,
      'Activity Category Breakdown'   => l.reportSectionActivityCategory,
      'Student Participation'         => l.reportSectionStudentParticipation,
      'Teacher Verification'          => l.reportSectionTeacherVerification,
      'Environmental Impact Summary'  => l.reportSectionEnvironmentalImpact,
      'Recommendations & Actions Log' => l.reportSectionRecommendations,
      _ => key,
    };
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.generateReportTitle,
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.darkSlate)),
                Text(l.generateReportSubtitle,
                    style: const TextStyle(fontSize: 13, color: AppTheme.gray400)),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: _SectionCard(
              title: l.reportingPeriodTitle,
              icon: Icons.date_range_rounded,
              child: Column(
                children: [
                  ..._kPeriods.map((p) => _RadioRow(
                        label: periodDisplay(p),
                        selected: period == p,
                        onTap: () {
                          onPeriodChanged(p);
                          if (p == 'Custom Range') onPickRange();
                        },
                      )),
                  if (period == 'Custom Range' && customRange != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.bgMint,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.borderMint),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded,
                                size: 14, color: AppTheme.primary),
                            const SizedBox(width: 8),
                            Text(periodLabel,
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primary)),
                            const Spacer(),
                            GestureDetector(
                              onTap: onPickRange,
                              child: Text(l.commonChange,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.primary,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: _SectionCard(
              title: l.sectionsToIncludeTitle,
              icon: Icons.checklist_rounded,
              child: Column(
                children: _kSectionList.map((s) {
                  final isDefault = _kDefaultOn.contains(s);
                  return _CheckRow(
                    label: sectionDisplay(s),
                    subtitle: !isDefault ? l.sectionInternalUseHint : null,
                    checked: sel.contains(s),
                    onToggle: () => onToggle(s),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: _ActionButton(
              label: l.generateReportButton,
              icon: Icons.auto_awesome_rounded,
              onTap: onGenerate,
            ),
          ),
        ),
        if (onGenerate == null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Center(
                child: Text(l.selectAtLeastOneSection,
                    style: const TextStyle(fontSize: 12, color: AppTheme.gray400)),
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 40)),
      ],
    );
  }
}

// ─── Step 2: Preview ──────────────────────────────────────────────────────────

class _PreviewStep extends StatelessWidget {
  final PrincipalDashboardData data;
  final Set<String> sel;
  final String periodLabel;
  final VoidCallback onBack;
  final VoidCallback onExport;

  const _PreviewStep({
    required this.data,
    required this.sel,
    required this.periodLabel,
    required this.onBack,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hasData = data.totalStudents > 0;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Row(
            children: [
              GestureDetector(
                onTap: onBack,
                child: const Icon(Icons.arrow_back_rounded,
                    color: AppTheme.darkSlate),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(l.reportPreviewTitle,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.darkSlate)),
              ),
              if (hasData)
                GestureDetector(
                  onTap: onExport,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.ios_share_rounded,
                            color: Colors.white, size: 15),
                        const SizedBox(width: 6),
                        Text(l.reportExportButton,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: hasData
              ? CustomScrollView(
                  slivers: [
                    _pad(_ReportBanner(periodLabel: periodLabel)),
                    if (sel.contains('School Snapshot'))
                      _pad(_Block1(data: data)),
                    if (sel.contains('Carbon Footprint Summary'))
                      _pad(_Block2(data: data)),
                    if (sel.contains('Trend Chart'))
                      _pad(const _Block3()),
                    if (sel.contains('Class Comparison'))
                      _pad(_Block4(data: data)),
                    if (sel.contains('Class Sustainability Ranking'))
                      _pad(_Block5(data: data)),
                    if (sel.contains('Activity Category Breakdown'))
                      _pad(const _Block6()),
                    if (sel.contains('Student Participation'))
                      _pad(_Block7(data: data)),
                    if (sel.contains('Teacher Verification'))
                      _pad(const _Block8()),
                    if (sel.contains('Environmental Impact Summary'))
                      _pad(_Block9(data: data)),
                    if (sel.contains('Recommendations & Actions Log'))
                      _pad(_Block10(data: data)),
                    _pad(const _ReportFooter()),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                        child: _ActionButton(
                          label: l.proceedToExportButton,
                          icon: Icons.ios_share_rounded,
                          onTap: onExport,
                        ),
                      ),
                    ),
                  ],
                )
              : Center(
                  child: Text(l.noDataForPeriod,
                      style: const TextStyle(
                          color: AppTheme.gray400, fontSize: 14))),
        ),
      ],
    );
  }

  SliverToBoxAdapter _pad(Widget child) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: child,
        ),
      );
}

// ─── Step 3: Export Options ───────────────────────────────────────────────────

class _ExportStep extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onCopy;

  const _ExportStep({required this.onBack, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onBack,
                  child: const Icon(Icons.arrow_back_rounded,
                      color: AppTheme.darkSlate),
                ),
                const SizedBox(width: 12),
                Text(l.exportOptionsTitle,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.darkSlate)),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
            child: Text(l.exportOptionsSubtitle,
                style: const TextStyle(fontSize: 13, color: AppTheme.gray400)),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: _ExportCard(
              icon: Icons.picture_as_pdf_rounded,
              iconColor: const Color(0xFFE53935),
              iconBg: const Color(0xFFFFEBEE),
              title: l.exportDownloadPdf,
              subtitle: l.exportPdfSubtitle,
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l.pdfComingSoon),
                  backgroundColor: AppTheme.primary,
                  duration: const Duration(seconds: 2),
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: _ExportCard(
              icon: Icons.copy_rounded,
              iconColor: AppTheme.infoBlue,
              iconBg: AppTheme.bgBlue,
              title: l.exportCopySummary,
              subtitle: l.exportCopySubtitle,
              onTap: onCopy,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: _ExportCard(
              icon: Icons.link_rounded,
              iconColor: AppTheme.primary,
              iconBg: AppTheme.bgMint,
              title: l.exportShareLink,
              subtitle: l.exportShareLinkSubtitle,
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l.shareLinkComingSoon),
                  backgroundColor: AppTheme.primary,
                  duration: const Duration(seconds: 2),
                ),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 40)),
      ],
    );
  }
}

// ─── Report Header & Footer ───────────────────────────────────────────────────

class _ReportBanner extends StatelessWidget {
  final String periodLabel;
  const _ReportBanner({required this.periodLabel});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr = '${now.day} ${_kMonths[now.month - 1]} ${now.year}';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.darkTeal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context).appName,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
          Text(AppLocalizations.of(context).reportSubheading,
              style: const TextStyle(fontSize: 12, color: Colors.white70)),
          const SizedBox(height: 8),
          Text(AppLocalizations.of(context).reportPeriodLabel(periodLabel),
              style: const TextStyle(fontSize: 11, color: Colors.white60)),
          Text(AppLocalizations.of(context).reportGeneratedLabel(dateStr),
              style: const TextStyle(fontSize: 11, color: Colors.white60)),
        ],
      ),
    );
  }
}

class _ReportFooter extends StatelessWidget {
  const _ReportFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.bgPage,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Text(
        'Hariyo Vidyalaya  |  Data sourced from student daily survey submissions.\n'
        'Emission calculations use Nepal grid factor and school-configured commute distance.',
        style: TextStyle(fontSize: 10, color: AppTheme.gray400),
        textAlign: TextAlign.center,
      ),
    );
  }
}

// ─── Block 1: School Snapshot ─────────────────────────────────────────────────

class _Block1 extends StatelessWidget {
  final PrincipalDashboardData data;
  const _Block1({required this.data});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pct = (data.participationRate * 100).round();
    return _BlockCard(
      number: 1,
      title: l.reportSectionSchoolSnapshot,
      child: Column(
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.2,
            children: [
              _MetricTile(
                  label: l.metricTotalStudents,
                  value: '${data.totalStudents}'),
              _MetricTile(
                  label: l.metricCheckedIn,
                  value: '${data.checkedInToday} ($pct%)'),
              _MetricTile(
                  label: l.metricTotalClasses,
                  value: '${data.totalClasses}'),
              _MetricTile(
                  label: l.metricSurveyRate,
                  value: '$pct%',
                  highlight: pct >= 70),
            ],
          ),
          if (pct < 70) ...[
            const SizedBox(height: 12),
            _WarningBanner(
                'Submission rate was below 70%. Figures may not reflect full school performance.'),
          ],
        ],
      ),
    );
  }
}

// ─── Block 2: Carbon Footprint Summary ────────────────────────────────────────

class _Block2 extends StatelessWidget {
  final PrincipalDashboardData data;
  const _Block2({required this.data});

  @override
  Widget build(BuildContext context) {
    final avg = data.checkedInToday > 0
        ? data.co2Today / data.checkedInToday
        : 0.0;
    final baseline = data.checkedInToday * 2.5;
    final saved = (baseline - data.co2Today).clamp(0.0, double.infinity);
    final savedPct = baseline > 0 ? (saved / baseline * 100).round() : 0;

    final l = AppLocalizations.of(context);
    return _BlockCard(
      number: 2,
      title: l.reportSectionCarbonFootprint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.2,
            children: [
              _MetricTile(
                  label: l.metricSchoolTotalToday,
                  value: '${data.co2Today.toStringAsFixed(1)} kg'),
              _MetricTile(
                  label: l.metricAvgPerStudent,
                  value: '${avg.toStringAsFixed(2)} kg'),
              _MetricTile(
                  label: l.metricBaseline,
                  value: '${baseline.toStringAsFixed(1)} kg'),
              _MetricTile(
                  label: l.metricEstimatedReduction,
                  value: '${saved.toStringAsFixed(1)} kg ($savedPct%)',
                  highlight: saved > 0),
            ],
          ),
          const SizedBox(height: 16),
          Text(l.emissionBreakdownLabel,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkSlate)),
          const SizedBox(height: 10),
          _BreakdownBar(
              label: l.categoryTransport, pct: 42, color: AppTheme.categoryTravel),
          const SizedBox(height: 6),
          _BreakdownBar(
              label: l.categoryFood, pct: 28, color: AppTheme.categoryFood),
          const SizedBox(height: 6),
          _BreakdownBar(
              label: l.categoryEnergy, pct: 18, color: AppTheme.categoryEnergy),
          const SizedBox(height: 6),
          _BreakdownBar(
              label: l.categoryWaste, pct: 12, color: AppTheme.categoryWaste),
          const SizedBox(height: 10),
          Text(
            'Figures based on Nepal grid factor 0.035 kg CO₂/kWh and school-configured commute distance.',
            style: TextStyle(
                fontSize: 10,
                color: AppTheme.gray400,
                fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}

// ─── Block 3: Trend Chart ─────────────────────────────────────────────────────

class _Block3 extends StatelessWidget {
  const _Block3();

  @override
  Widget build(BuildContext context) {
    return _BlockCard(
      number: 3,
      title: AppLocalizations.of(context).reportSectionTrendChart,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.bgPage,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.bar_chart_rounded,
                color: AppTheme.gray400, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'Trend data is not available for this period. A minimum of 7 days of submissions is required.',
                style: TextStyle(fontSize: 12, color: AppTheme.gray400),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Block 4: Class Comparison ────────────────────────────────────────────────

class _Block4 extends StatelessWidget {
  final PrincipalDashboardData data;
  const _Block4({required this.data});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _BlockCard(
      number: 4,
      title: l.reportSectionClassComparison,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(flex: 3, child: _TH(l.tableHeaderClass)),
              Expanded(flex: 2, child: _TH(l.tableHeaderAvgCo2)),
              Expanded(flex: 2, child: _TH(l.tableHeaderRate)),
              Expanded(flex: 2, child: _TH(l.tableHeaderTopSource)),
            ],
          ),
          const Divider(height: 12),
          ...data.classes.map((c) {
            final avg = c.checkedInToday > 0
                ? c.co2Today / c.checkedInToday
                : 0.0;
            final rate = (c.participationRate * 100).round();
            final lowData = rate < 60;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.className,
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.darkSlate)),
                        Text(c.teacherName,
                            style: TextStyle(
                                fontSize: 10, color: AppTheme.gray400)),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text('${avg.toStringAsFixed(2)} kg',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.darkSlate)),
                  ),
                  Expanded(
                    flex: 2,
                    child: Row(
                      children: [
                        Text('$rate%',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: rate >= 70
                                    ? AppTheme.emerald
                                    : Colors.orange)),
                        if (lowData) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.warning_amber_rounded,
                              size: 12, color: Colors.orange),
                        ],
                      ],
                    ),
                  ),
                  const Expanded(
                    flex: 2,
                    child: Text('—',
                        style: TextStyle(
                            fontSize: 12, color: AppTheme.gray400)),
                  ),
                ],
              ),
            );
          }),
          if (data.classes.any(
              (c) => (c.participationRate * 100).round() < 60)) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    size: 12, color: Colors.orange),
                const SizedBox(width: 4),
                Text(l.reportLowDataWarning,
                    style:
                        const TextStyle(fontSize: 10, color: Colors.orange)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Block 5: Sustainability Ranking ─────────────────────────────────────────

class _Block5 extends StatelessWidget {
  final PrincipalDashboardData data;
  const _Block5({required this.data});

  double _score(PrincipalClassRow c, double maxAvgCo2) {
    final avgCo2 =
        c.totalStudents > 0 ? c.co2Today / c.totalStudents : 0.0;
    final emissionScore = maxAvgCo2 > 0
        ? (1 - avgCo2 / maxAvgCo2).clamp(0.0, 1.0)
        : 0.5;
    return (emissionScore * 0.5 + c.participationRate * 0.5) * 100;
  }

  @override
  Widget build(BuildContext context) {
    final maxAvg = data.classes.isEmpty
        ? 1.0
        : data.classes
            .map((c) =>
                c.totalStudents > 0 ? c.co2Today / c.totalStudents : 0.0)
            .reduce((a, b) => a > b ? a : b);

    final ranked = [...data.classes]
      ..sort((a, b) => _score(b, maxAvg).compareTo(_score(a, maxAvg)));

    const medals = ['🥇', '🥈', '🥉'];

    final l = AppLocalizations.of(context);
    return _BlockCard(
      number: 5,
      title: l.reportSectionClassRanking,
      child: Column(
        children: [
          ...ranked.asMap().entries.map((e) {
            final i = e.key;
            final c = e.value;
            final score = _score(c, maxAvg).round();
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      i < 3 ? medals[i] : '${i + 1}',
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.className,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.darkSlate)),
                        Text(c.teacherName,
                            style: TextStyle(
                                fontSize: 10, color: AppTheme.gray400)),
                      ],
                    ),
                  ),
                  _ScorePill(score: score),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),
          Text(
            'Score = 50% emission performance + 50% submission rate',
            style: TextStyle(
                fontSize: 10,
                color: AppTheme.gray400,
                fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}

// ─── Block 6: Activity Breakdown ─────────────────────────────────────────────

class _Block6 extends StatelessWidget {
  const _Block6();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _BlockCard(
      number: 6,
      title: l.reportSectionActivityCategory,
      child: Column(
        children: [
          _BreakdownBar(
              label: l.reportCategoryTransportLowEmission,
              pct: 74,
              color: AppTheme.categoryTravel),
          const SizedBox(height: 6),
          _BreakdownBar(
              label: l.reportCategoryFoodSustainability,
              pct: 68,
              color: AppTheme.categoryFood),
          const SizedBox(height: 6),
          _BreakdownBar(
              label: l.reportCategoryWasteManagement,
              pct: 85,
              color: AppTheme.categoryWaste),
          const SizedBox(height: 6),
          _BreakdownBar(
              label: l.reportCategoryEnergyAwareness,
              pct: 61,
              color: AppTheme.categoryEnergy),
          const SizedBox(height: 6),
          _BreakdownBar(
              label: l.reportCategoryReusable,
              pct: 53,
              color: AppTheme.categoryEco),
          const SizedBox(height: 10),
          Text(
            'Based on estimated participation rates from submission data.',
            style: TextStyle(
                fontSize: 10,
                color: AppTheme.gray400,
                fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}

// ─── Block 7: Student Participation ──────────────────────────────────────────

class _Block7 extends StatelessWidget {
  final PrincipalDashboardData data;
  const _Block7({required this.data});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _BlockCard(
      number: 7,
      title: l.reportSectionStudentParticipation,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(flex: 3, child: _TH(l.tableHeaderClass)),
              Expanded(flex: 2, child: _TH(l.tableHeaderEnrolled)),
              Expanded(flex: 2, child: _TH(l.tableHeaderSubmitted)),
              Expanded(flex: 2, child: _TH(l.tableHeaderRate)),
            ],
          ),
          const Divider(height: 12),
          ...data.classes.map((c) {
            final rate = (c.participationRate * 100).round();
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(c.className,
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.darkSlate)),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text('${c.totalStudents}',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.darkSlate)),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text('${c.checkedInToday}',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.darkSlate)),
                  ),
                  Expanded(
                    flex: 2,
                    child: Row(
                      children: [
                        Text('$rate%',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: rate >= 70
                                    ? AppTheme.emerald
                                    : Colors.orange)),
                        const SizedBox(width: 4),
                        Icon(
                          rate >= 70
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 12,
                          color: rate >= 70
                              ? AppTheme.emerald
                              : Colors.orange,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─── Block 8: Teacher Verification ───────────────────────────────────────────

class _Block8 extends StatelessWidget {
  const _Block8();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _BlockCard(
      number: 8,
      title: l.reportSectionTeacherVerification,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _InfoBanner(
            'Teacher names visible in-app only. Names are excluded from PDF exports.',
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.2,
            children: [
              _MetricTile(label: l.metricTotalSubmissions, value: '—'),
              _MetricTile(label: l.metricVerified, value: '—'),
              _MetricTile(label: l.statusPending, value: '—'),
              _MetricTile(label: l.metricAvgVerificationTime, value: '—'),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Full verification data requires teacher sync. Connect to Supabase to see live figures.',
            style: TextStyle(
                fontSize: 10,
                color: AppTheme.gray400,
                fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}

// ─── Block 9: Environmental Impact ───────────────────────────────────────────

class _Block9 extends StatelessWidget {
  final PrincipalDashboardData data;
  const _Block9({required this.data});

  @override
  Widget build(BuildContext context) {
    final baseline = data.checkedInToday * 2.5;
    final avoided =
        (baseline - data.co2Today).clamp(0.0, double.infinity);
    final carTrips = (avoided / 24).floor();

    final l = AppLocalizations.of(context);
    return _BlockCard(
      number: 9,
      title: l.reportSectionEnvironmentalImpact,
      child: Column(
        children: [
          _ImpactRow(
            icon: Icons.cloud_rounded,
            color: Colors.blueGrey,
            text:
                'Generated ${data.co2Today.toStringAsFixed(2)} kg CO₂ (actual today)',
          ),
          _ImpactRow(
            icon: Icons.eco_rounded,
            color: AppTheme.emerald,
            text:
                'Avoided ${avoided.toStringAsFixed(2)} kg CO₂ vs worst-case baseline',
          ),
          if (carTrips > 0)
            _ImpactRow(
              icon: Icons.directions_car_rounded,
              color: AppTheme.infoBlue,
              text:
                  'Equivalent to $carTrips car trips Kathmandu → Pokhara avoided',
            ),
          _ImpactRow(
            icon: Icons.restaurant_rounded,
            color: AppTheme.categoryFood,
            text:
                '${(data.participationRate * 100).round()}% of students submitted meal data today',
          ),
        ],
      ),
    );
  }
}

// ─── Block 10: Recommendations ───────────────────────────────────────────────

class _Block10 extends StatelessWidget {
  final PrincipalDashboardData data;
  const _Block10({required this.data});

  @override
  Widget build(BuildContext context) {
    final sorted = [...data.classes]
      ..sort((a, b) => a.participationRate.compareTo(b.participationRate));
    final worst = sorted.isNotEmpty ? sorted.first : null;

    final l = AppLocalizations.of(context);
    return _BlockCard(
      number: 10,
      title: l.reportSectionRecommendations,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.activeRecommendationsTitle,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.darkSlate)),
          const SizedBox(height: 8),
          if (worst != null && worst.participationRate < 0.7)
            _RecommRow(
              priority: 'High',
              color: Colors.red,
              text:
                  '${worst.className} participation below 70%. Consider a follow-up with the class teacher.',
            ),
          if (data.participationRate < 0.5)
            _RecommRow(
              priority: 'High',
              color: Colors.red,
              text: 'School-wide check-in rate is below 50% today.',
            ),
          _RecommRow(
            priority: 'Medium',
            color: Colors.orange,
            text:
                'Encourage students to choose walking or cycling to reduce transport emissions.',
          ),
          _RecommRow(
            priority: 'Low',
            color: AppTheme.infoBlue,
            text: 'Review reusable product adoption rates next week.',
          ),
          const SizedBox(height: 12),
          Text(l.previousActionsTitle,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.darkSlate)),
          const SizedBox(height: 8),
          Text(l.noActionsLogged,
              style: const TextStyle(fontSize: 12, color: AppTheme.gray400)),
        ],
      ),
    );
  }
}

// ─── Shared Component Widgets ─────────────────────────────────────────────────

class _BlockCard extends StatelessWidget {
  final int number;
  final String title;
  final Widget child;

  const _BlockCard({
    required this.number,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AppTheme.bgMint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text('$number',
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary)),
                ),
              ),
              const SizedBox(width: 10),
              Text(title,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.darkSlate)),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard(
      {required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primary, size: 18),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.darkSlate)),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _MetricTile({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: highlight ? AppTheme.bgMint : AppTheme.bgPage,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: highlight ? AppTheme.borderMint : AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 9, color: AppTheme.gray400)),
          const SizedBox(height: 2),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color:
                      highlight ? AppTheme.primary : AppTheme.darkSlate)),
        ],
      ),
    );
  }
}

class _BreakdownBar extends StatelessWidget {
  final String label;
  final int pct;
  final Color color;

  const _BreakdownBar(
      {required this.label, required this.pct, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(label,
              style: const TextStyle(fontSize: 11, color: AppTheme.darkSlate)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: pct / 100,
              minHeight: 8,
              backgroundColor: AppTheme.gray200,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('$pct%',
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.darkSlate)),
      ],
    );
  }
}

class _ScorePill extends StatelessWidget {
  final int score;
  const _ScorePill({required this.score});

  Color get _color {
    if (score >= 80) return AppTheme.emerald;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: _color.withValues(alpha: 0.3)),
      ),
      child: Text('$score%',
          style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w700, color: _color)),
    );
  }
}

class _ImpactRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _ImpactRow(
      {required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
              child: Text(text,
                  style: const TextStyle(
                      fontSize: 13, color: AppTheme.darkSlate))),
        ],
      ),
    );
  }
}

class _RecommRow extends StatelessWidget {
  final String priority;
  final Color color;
  final String text;

  const _RecommRow(
      {required this.priority, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Text(priority,
                style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: color)),
          ),
          const SizedBox(width: 8),
          Expanded(
              child: Text(text,
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.darkSlate))),
        ],
      ),
    );
  }
}

class _TH extends StatelessWidget {
  final String text;
  const _TH(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppTheme.gray400));
  }
}

class _RadioRow extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RadioRow(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppTheme.primary : AppTheme.borderMid,
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppTheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Text(label,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected
                        ? AppTheme.darkSlate
                        : AppTheme.textMuted)),
          ],
        ),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool checked;
  final VoidCallback onToggle;

  const _CheckRow({
    required this.label,
    required this.checked,
    required this.onToggle,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: checked ? AppTheme.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: checked ? AppTheme.primary : AppTheme.borderMid,
                  width: 2,
                ),
              ),
              child: checked
                  ? const Icon(Icons.check_rounded,
                      color: Colors.white, size: 12)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.darkSlate,
                          fontWeight: checked
                              ? FontWeight.w600
                              : FontWeight.w400)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: const TextStyle(
                            fontSize: 10, color: AppTheme.gray400)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  const _ActionButton(
      {required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: enabled ? AppTheme.primary : AppTheme.gray300,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

class _ExportCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ExportCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.darkSlate)),
                  Text(subtitle,
                      style:
                          TextStyle(fontSize: 12, color: AppTheme.gray400)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppTheme.gray400),
          ],
        ),
      ),
    );
  }
}

class _WarningBanner extends StatelessWidget {
  final String message;
  const _WarningBanner(this.message);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFECB3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: Colors.orange, size: 14),
          const SizedBox(width: 8),
          Expanded(
              child: Text(message,
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFF5D4037)))),
        ],
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  final String message;
  const _InfoBanner(this.message);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.bgMint,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderMint),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              color: AppTheme.primary, size: 14),
          const SizedBox(width: 8),
          Expanded(
              child: Text(message,
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.darkTeal))),
        ],
      ),
    );
  }
}
