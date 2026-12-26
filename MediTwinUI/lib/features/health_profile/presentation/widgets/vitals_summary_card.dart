import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/health_profile_model.dart';
import '../providers/health_profile_provider.dart';
import 'allergy_chip.dart';

// ─── Card hiển thị chỉ số cơ thể ──────────────────────────────────────────
class VitalsSummaryCard extends ConsumerWidget {
  final HealthProfileModel profile;
  const VitalsSummaryCard({super.key, required this.profile});

  Widget _buildVitalItem(
    BuildContext context,
    String label,
    String value,
    String unit,
  ) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (unit.isNotEmpty) ...[
                  const TextSpan(text: ' '),
                  TextSpan(
                    text: unit,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border.withAlpha(120)),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withAlpha(5),
            blurRadius: 32,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n?.vitalsTitle ?? 'Chỉ số sức khỏe',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              GestureDetector(
                onTap: () => _showSheet(context, ref),
                child: const Icon(
                  Icons.mode_edit_outline_rounded,
                  color: AppColors.primary,
                  size: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildVitalItem(
                context,
                l10n?.weight ?? 'Cân nặng',
                profile.weight > 0 ? profile.weight.toStringAsFixed(1) : '—',
                'kg',
              ),
              _buildVitalItem(
                context,
                l10n?.height ?? 'Chiều cao',
                profile.height > 0 ? profile.height.toStringAsFixed(1) : '—',
                'cm',
              ),
              _buildVitalItem(
                context,
                l10n?.bloodType ?? 'Nhóm máu',
                profile.bloodType.isEmpty || profile.bloodType == 'unknown'
                    ? '—'
                    : profile.bloodType,
                '',
              ),
              _buildVitalItem(
                context,
                'BMI',
                profile.bmi.toStringAsFixed(1),
                '',
              ),
            ],
          ),

          if (profile.allergies.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Divider(color: AppColors.border, height: 1),
            ),
            Text(
              l10n?.allergies ?? 'Dị ứng / Chống chỉ định',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: profile.allergies
                  .map((a) => AllergyChip(label: a))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  void _showSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditSheet(profile: profile, ref: ref),
    );
  }
}

// ─── Bottom Sheet Form ────────────────────────────────────────────────────
class _EditSheet extends StatefulWidget {
  final HealthProfileModel profile;
  final WidgetRef ref;
  const _EditSheet({required this.profile, required this.ref});

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late final TextEditingController _h;
  late final TextEditingController _w;
  late final TextEditingController _allergy;
  late final TextEditingController _conditions;
  bool _saving = false;
  static const _bloodTypes = [
    'unknown',
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];
  late String _blood;

  @override
  void initState() {
    super.initState();
    _h = TextEditingController(
      text: widget.profile.height > 0 ? widget.profile.height.toString() : '',
    );
    _w = TextEditingController(
      text: widget.profile.weight > 0 ? widget.profile.weight.toString() : '',
    );
    _allergy = TextEditingController(text: widget.profile.allergies.join(', '));
    _conditions = TextEditingController(
      text: widget.profile.conditions.join(', '),
    );
    _blood = _bloodTypes.contains(widget.profile.bloodType)
        ? widget.profile.bloodType
        : 'unknown';
  }

  @override
  void dispose() {
    _h.dispose();
    _w.dispose();
    _allergy.dispose();
    _conditions.dispose();
    super.dispose();
  }

  double get _bmi {
    final hh = double.tryParse(_h.text) ?? 0;
    final ww = double.tryParse(_w.text) ?? 0;
    if (hh <= 0 || ww <= 0) return 0;
    final m = hh / 100;
    return ww / (m * m);
  }

  String _bmiLabel(BuildContext context, double b) {
    final isEn = AppLocalizations.of(context)?.localeName == 'en';
    if (b <= 0) return 'N/A';
    if (b < 18.5) return isEn ? 'Underweight' : 'Thiếu cân';
    if (b < 25) return isEn ? 'Normal' : 'Bình thường';
    if (b < 30) return isEn ? 'Overweight' : 'Thừa cân';
    return isEn ? 'Obese' : 'Béo phì';
  }

  Color _bmiColor(double b) {
    if (b <= 0) return AppColors.textSecondary;
    if (b < 18.5) return const Color(0xFFD97706);
    if (b < 25) return const Color(0xFF16A34A);
    if (b < 30) return const Color(0xFFEA580C);
    return const Color(0xFFDC2626);
  }

  Color _bmiBg(double b) {
    if (b <= 0) return AppColors.border.withAlpha(40);
    if (b < 18.5) return const Color(0xFFFEF3C7);
    if (b < 25) return const Color(0xFFF0FDF4);
    if (b < 30) return const Color(0xFFFFF7ED);
    return const Color(0xFFFEF2F2);
  }

  String _bmiTip(BuildContext context, double b) {
    final isEn = AppLocalizations.of(context)?.localeName == 'en';
    if (b < 18.5) {
      return isEn
          ? 'Consider increasing\nnutrition & protein.'
          : 'Nên tăng cường dinh dưỡng\nvà bổ sung protein.';
    }
    if (b < 25) {
      return isEn
          ? 'Great! Keep up\na healthy lifestyle.'
          : 'Tuyệt vời! Duy trì\nlối sống lành mạnh.';
    }
    if (b < 30) {
      return isEn
          ? 'Monitor your diet\nand exercise habits.'
          : 'Cần kiểm soát chế độ\năn uống và tập luyện.';
    }
    return isEn
        ? 'Consult a doctor\nfor weight guidance.'
        : 'Nên tham khảo bác sĩ\nvề chế độ giảm cân.';
  }

  double _bmiPercent(double b) {
    if (b < 10) return 0.0;
    if (b < 18.5) return ((b - 10) / 8.5) * 0.4625;
    if (b < 25) return 0.4625 + ((b - 18.5) / 6.5) * 0.1625;
    if (b < 30) return 0.625 + ((b - 25) / 5) * 0.125;
    return (0.75 + ((b - 30) / 10) * 0.25).clamp(0.0, 1.0);
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    double? parse(TextEditingController controller) {
      final input = controller.text.trim().replaceAll(',', '.');
      if (input.isEmpty) return 0;
      final value = double.tryParse(input);
      return value != null && value.isFinite && value > 0 ? value : null;
    }

    List<String> names(TextEditingController controller) => controller.text
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();

    final height = parse(_h);
    final weight = parse(_w);
    if (height == null || weight == null || height > 300 || weight > 700) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập chiều cao và cân nặng hợp lệ.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await widget.ref
          .read(healthProfileProvider.notifier)
          .updateProfile(
            widget.profile.copyWith(
              height: height,
              weight: weight,
              bloodType: _blood,
              allergies: names(_allergy),
              conditions: names(_conditions),
            ),
          );
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n?.success ?? 'Đã cập nhật chỉ số cơ thể!')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEn = l10n?.localeName == 'en';
    final bmi = _bmi;
    final bc = _bmiColor(bmi);
    final bl = _bmiLabel(context, bmi);
    final bg = _bmiBg(bmi);
    final bottom = MediaQuery.of(context).padding.bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (ctx, sc) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            // drag handle
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n?.vitalsTitle ?? 'Cập nhật chỉ số',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          isEn
                              ? 'Fill in to calculate BMI accurately'
                              : 'Điền đầy đủ để tính BMI chính xác',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.border.withAlpha(150),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Divider(color: AppColors.border, height: 1),

            // scrollable body
            Expanded(
              child: ListView(
                controller: sc,
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                children: [
                  // ── 1. Thông số đo lường ─────────────────────
                  _Card(
                    title: l10n?.vitalsTitle ?? 'Thông số đo lường',
                    icon: Icons.straighten_rounded,
                    color: AppColors.primary,
                    child: Row(
                      children: [
                        Expanded(
                          child: _Field(
                            ctrl: _h,
                            label: l10n?.height ?? 'Chiều cao',
                            suffix: 'cm',
                            hint: '170',
                            icon: Icons.height_rounded,
                            type: TextInputType.number,
                            onChange: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _Field(
                            ctrl: _w,
                            label: l10n?.weight ?? 'Cân nặng',
                            suffix: 'kg',
                            hint: '65.0',
                            icon: Icons.monitor_weight_outlined,
                            type: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChange: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // ── 2. Nhóm máu ──────────────────────────────
                  _Card(
                    title: l10n?.bloodType ?? 'Nhóm máu',
                    icon: Icons.bloodtype_outlined,
                    color: const Color(0xFFEE5E5E),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final type in _bloodTypes)
                          ChoiceChip(
                            label: Text(
                              type == 'unknown'
                                  ? (isEn ? 'Unknown' : 'Chưa rõ')
                                  : type,
                            ),
                            selected: _blood == type,
                            onSelected: _saving
                                ? null
                                : (_) => setState(() => _blood = type),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // ── 3. BMI live preview ───────────────────────
                  _Card(
                    title: isEn
                        ? 'BMI Index (Auto-calculated)'
                        : 'Chỉ số BMI (tự động tính)',
                    icon: Icons.analytics_outlined,
                    color: bmi > 0 ? bc : AppColors.textSecondary,
                    child: bmi > 0
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // value row
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: bc.withAlpha(50)),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        color: bc.withAlpha(30),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.person_outline_rounded,
                                        color: bc,
                                        size: 26,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          bmi.toStringAsFixed(2),
                                          style: TextStyle(
                                            fontSize: 30,
                                            fontWeight: FontWeight.w900,
                                            color: bc,
                                            height: 1.0,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: bc,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            bl,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    Text(
                                      _bmiTip(context, bmi),
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: bc,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              // range labels
                              Row(
                                children: [
                                  Expanded(
                                    flex: 185,
                                    child: _RangeLabel(
                                      isEn ? 'Underweight' : 'Thiếu cân',
                                      '< 18.5',
                                      const Color(0xFFD97706),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Expanded(
                                    flex: 65,
                                    child: _RangeLabel(
                                      isEn ? 'Normal' : 'Bình thường',
                                      '18.5–25',
                                      const Color(0xFF16A34A),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Expanded(
                                    flex: 50,
                                    child: _RangeLabel(
                                      isEn ? 'Overweight' : 'Thừa cân',
                                      '25–30',
                                      const Color(0xFFEA580C),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Expanded(
                                    flex: 100,
                                    child: _RangeLabel(
                                      isEn ? 'Obese' : 'Béo phì',
                                      '≥ 30',
                                      const Color(0xFFDC2626),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              // colored track
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox(
                                  height: 12,
                                  width: double.infinity,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 185,
                                        child: Container(
                                          color: const Color(0xFFD97706),
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      Expanded(
                                        flex: 65,
                                        child: Container(
                                          color: const Color(0xFF16A34A),
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      Expanded(
                                        flex: 50,
                                        child: Container(
                                          color: const Color(0xFFEA580C),
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      Expanded(
                                        flex: 100,
                                        child: Container(
                                          color: const Color(0xFFDC2626),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              LayoutBuilder(
                                builder: (ctx2, cons) {
                                  final offset =
                                      (_bmiPercent(bmi) * cons.maxWidth).clamp(
                                        0.0,
                                        cons.maxWidth - 16.0,
                                      );
                                  return SizedBox(
                                    height: 18,
                                    width: double.infinity,
                                    child: Stack(
                                      children: [
                                        Positioned(
                                          left: offset,
                                          child: Icon(
                                            Icons.arrow_drop_up_rounded,
                                            color: bc,
                                            size: 22,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          )
                        : Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.info_outline_rounded,
                                  size: 14,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    isEn
                                        ? 'Enter height & weight to calculate BMI.'
                                        : 'Nhập chiều cao & cân nặng để xem BMI.',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),

                  const SizedBox(height: 14),

                  // ── 4. Dị ứng ─────────────────────────────────
                  _Card(
                    title: l10n?.allergies ?? 'Dị ứng / Chống chỉ định',
                    icon: Icons.warning_amber_rounded,
                    color: AppColors.error,
                    child: Column(
                      children: [
                        _Field(
                          ctrl: _allergy,
                          label: isEn
                              ? 'List allergies (comma-separated)'
                              : 'Liệt kê dị ứng (cách nhau dấu phẩy)',
                          icon: Icons.format_list_bulleted_rounded,
                          hint: 'VD: Penicillin, Seafood...',
                          onChange: null,
                        ),
                        const SizedBox(height: 12),
                        _Field(
                          ctrl: _conditions,
                          label: isEn
                              ? 'Conditions (comma-separated)'
                              : 'Bệnh nền (cách nhau dấu phẩy)',
                          icon: Icons.health_and_safety_outlined,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),

            // action bar
            Container(
              padding: EdgeInsets.fromLTRB(16, 12, 16, bottom + 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: const Border(top: BorderSide(color: AppColors.border)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textPrimary.withAlpha(8),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: Text(
                        l10n?.cancel ?? 'Hủy',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _saving
                                  ? 'Đang lưu…'
                                  : (l10n?.saveChanges ?? 'Lưu thay đổi'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Reusable section card ─────────────────────────────────────────────────
class _Card extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget child;
  const _Card({
    required this.title,
    required this.icon,
    required this.color,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withAlpha(180)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withAlpha(22),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 14),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.border, height: 1),
          Padding(padding: const EdgeInsets.all(14), child: child),
        ],
      ),
    );
  }
}

// ─── Styled input field ────────────────────────────────────────────────────
class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final String? suffix;
  final String? hint;
  final TextInputType type;
  final void Function(String)? onChange;
  const _Field({
    required this.ctrl,
    required this.label,
    required this.icon,
    this.suffix,
    this.hint,
    this.type = TextInputType.text,
    this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      keyboardType: type,
      onChanged: onChange,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixText: suffix,
        suffixStyle: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
        ),
        hintStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
        ),
      ),
    );
  }
}

// ─── BMI range label ───────────────────────────────────────────────────────
class _RangeLabel extends StatelessWidget {
  final String name;
  final String range;
  final Color color;
  const _RangeLabel(this.name, this.range, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          name,
          style: TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.bold,
            color: color,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          range,
          style: const TextStyle(fontSize: 7, color: AppColors.textSecondary),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
