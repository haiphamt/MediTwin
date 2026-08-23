import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/health_profile_model.dart';
import '../providers/health_profile_provider.dart';
import 'allergy_chip.dart';

// ─── Card hiển thị chỉ số cơ thể ──────────────────────────────────────────
class VitalsSummaryCard extends ConsumerWidget {
  final HealthProfileModel profile;
  const VitalsSummaryCard({super.key, required this.profile});



  Widget _buildVitalItem(BuildContext context, String label, String value, String unit) {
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
                  'Chỉ số cơ thể',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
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
              _buildVitalItem(context, 'Cân nặng', profile.weight.toStringAsFixed(1), 'kg'),
              _buildVitalItem(context, 'Chiều cao', profile.height.toStringAsFixed(0), 'cm'),
              _buildVitalItem(context, 'Nhóm máu', profile.bloodType, ''),
              _buildVitalItem(context, 'BMI', profile.bmi.toStringAsFixed(1), ''),
            ],
          ),

          if (profile.allergies.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Divider(color: AppColors.border, height: 1),
            ),
            Text(
              'Dị ứng / Chống chỉ định',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: profile.allergies.map((a) => AllergyChip(label: a)).toList(),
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
  late String _blood;

  @override
  void initState() {
    super.initState();
    _h = TextEditingController(text: widget.profile.height.toStringAsFixed(0));
    _w = TextEditingController(text: widget.profile.weight.toStringAsFixed(1));
    _allergy = TextEditingController(text: widget.profile.allergies.join(', '));
    _blood = widget.profile.bloodType.toUpperCase().trim();
    if (_blood.isEmpty) _blood = 'O';
  }

  @override
  void dispose() {
    _h.dispose(); _w.dispose(); _allergy.dispose();
    super.dispose();
  }

  double get _bmi {
    final hh = double.tryParse(_h.text) ?? 0;
    final ww = double.tryParse(_w.text) ?? 0;
    if (hh <= 0 || ww <= 0) return 0;
    final m = hh / 100;
    return ww / (m * m);
  }

  String _bmiLabel(double b) {
    if (b <= 0) return 'N/A';
    if (b < 18.5) return 'Thiếu cân';
    if (b < 25) return 'Bình thường';
    if (b < 30) return 'Thừa cân';
    return 'Béo phì';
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

  String _bmiTip(double b) {
    if (b < 18.5) return 'Nên tăng cường dinh dưỡng\nvà bổ sung protein.';
    if (b < 25) return 'Tuyệt vời! Duy trì\nlối sống lành mạnh.';
    if (b < 30) return 'Cần kiểm soát chế độ\năn uống và tập luyện.';
    return 'Nên tham khảo bác sĩ\nvề chế độ giảm cân.';
  }

  double _bmiPercent(double b) {
    if (b < 10) return 0.0;
    if (b < 18.5) return ((b - 10) / 8.5) * 0.4625;
    if (b < 25) return 0.4625 + ((b - 18.5) / 6.5) * 0.1625;
    if (b < 30) return 0.625 + ((b - 25) / 5) * 0.125;
    return (0.75 + ((b - 30) / 10) * 0.25).clamp(0.0, 1.0);
  }

  void _save() {
    final hh = double.tryParse(_h.text) ?? widget.profile.height;
    final ww = double.tryParse(_w.text) ?? widget.profile.weight;
    final str = _allergy.text.trim();
    final al = str.isEmpty
        ? <String>[]
        : str.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

    widget.ref.read(healthProfileProvider.notifier).updateProfile(
      widget.profile.copyWith(
        height: hh, weight: ww, bloodType: _blood,
        allergies: al, lastUpdated: DateTime.now(),
      ),
    );
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Đã cập nhật chỉ số cơ thể!'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bmi = _bmi;
    final bc = _bmiColor(bmi);
    final bl = _bmiLabel(bmi);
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
                width: 40, height: 4,
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2)),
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
                        Text('Cập nhật chỉ số',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const Text('Điền đầy đủ để tính BMI chính xác',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                          color: AppColors.border.withAlpha(150),
                          borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.close_rounded,
                          size: 18, color: AppColors.textSecondary),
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
                    title: 'Thông số đo lường',
                    icon: Icons.straighten_rounded,
                    color: AppColors.primary,
                    child: Row(
                      children: [
                        Expanded(child: _Field(
                          ctrl: _h, label: 'Chiều cao',
                          suffix: 'cm', hint: '170',
                          icon: Icons.height_rounded,
                          type: TextInputType.number,
                          onChange: (_) => setState(() {}),
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _Field(
                          ctrl: _w, label: 'Cân nặng',
                          suffix: 'kg', hint: '65.0',
                          icon: Icons.monitor_weight_outlined,
                          type: const TextInputType.numberWithOptions(decimal: true),
                          onChange: (_) => setState(() {}),
                        )),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // ── 2. Nhóm máu ──────────────────────────────
                  _Card(
                    title: 'Nhóm máu',
                    icon: Icons.bloodtype_outlined,
                    color: const Color(0xFFEE5E5E),
                    child: Row(
                      children: ['A', 'B', 'AB', 'O'].asMap().entries.map((e) {
                        final t = e.value;
                        final sel = _blood == t;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: e.key < 3 ? 8 : 0),
                            child: GestureDetector(
                              onTap: () => setState(() => _blood = t),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  color: sel ? AppColors.primary : AppColors.background,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: sel ? AppColors.primary : AppColors.border,
                                    width: sel ? 2 : 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(t,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: sel ? Colors.white : AppColors.textPrimary)),
                                    const SizedBox(height: 3),
                                    Text('Nhóm $t',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            fontSize: 9,
                                            color: sel ? Colors.white70 : AppColors.textSecondary)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // ── 3. BMI live preview ───────────────────────
                  _Card(
                    title: 'Chỉ số BMI (tự động tính)',
                    icon: Icons.analytics_outlined,
                    color: bmi > 0 ? bc : AppColors.textSecondary,
                    child: bmi > 0 ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // value row
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: bc.withAlpha(50))),
                          child: Row(
                            children: [
                              Container(
                                width: 50, height: 50,
                                decoration: BoxDecoration(
                                    color: bc.withAlpha(30),
                                    shape: BoxShape.circle),
                                child: Icon(Icons.person_outline_rounded,
                                    color: bc, size: 26),
                              ),
                              const SizedBox(width: 14),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(bmi.toStringAsFixed(2),
                                      style: TextStyle(
                                          fontSize: 30,
                                          fontWeight: FontWeight.w900,
                                          color: bc, height: 1.0)),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 9, vertical: 3),
                                    decoration: BoxDecoration(
                                        color: bc,
                                        borderRadius: BorderRadius.circular(20)),
                                    child: Text(bl,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Text(_bmiTip(bmi),
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                      fontSize: 10, color: bc,
                                      fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        // range labels
                        Row(
                          children: [
                            Expanded(flex: 185, child: _RangeLabel('Thiếu cân', '< 18.5', const Color(0xFFD97706))),
                            const SizedBox(width: 3),
                            Expanded(flex: 65, child: _RangeLabel('Bình thường', '18.5–25', const Color(0xFF16A34A))),
                            const SizedBox(width: 3),
                            Expanded(flex: 50, child: _RangeLabel('Thừa cân', '25–30', const Color(0xFFEA580C))),
                            const SizedBox(width: 3),
                            Expanded(flex: 100, child: _RangeLabel('Béo phì', '≥ 30', const Color(0xFFDC2626))),
                          ],
                        ),
                        const SizedBox(height: 6),
                        // colored track
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            height: 12, width: double.infinity,
                            child: Row(
                              children: [
                                Expanded(flex: 185, child: Container(color: const Color(0xFFD97706))),
                                const SizedBox(width: 3),
                                Expanded(flex: 65, child: Container(color: const Color(0xFF16A34A))),
                                const SizedBox(width: 3),
                                Expanded(flex: 50, child: Container(color: const Color(0xFFEA580C))),
                                const SizedBox(width: 3),
                                Expanded(flex: 100, child: Container(color: const Color(0xFFDC2626))),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        LayoutBuilder(builder: (ctx2, cons) {
                          final offset = (_bmiPercent(bmi) * cons.maxWidth)
                              .clamp(0.0, cons.maxWidth - 16.0);
                          return SizedBox(
                            height: 18, width: double.infinity,
                            child: Stack(children: [
                              Positioned(
                                left: offset,
                                child: Icon(Icons.arrow_drop_up_rounded,
                                    color: bc, size: 22),
                              ),
                            ]),
                          );
                        }),
                      ],
                    ) : const Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Row(children: [
                        Icon(Icons.info_outline_rounded,
                            size: 14, color: AppColors.textSecondary),
                        SizedBox(width: 8),
                        Expanded(child: Text(
                          'Nhập chiều cao & cân nặng để xem BMI.',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 12),
                        )),
                      ]),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // ── 4. Dị ứng ─────────────────────────────────
                  _Card(
                    title: 'Dị ứng / Chống chỉ định',
                    icon: Icons.warning_amber_rounded,
                    color: AppColors.error,
                    child: Column(
                      children: [
                        _Field(
                          ctrl: _allergy,
                          label: 'Liệt kê dị ứng (cách nhau dấu phẩy)',
                          icon: Icons.format_list_bulleted_rounded,
                          hint: 'VD: Penicillin, Hải sản...',
                          onChange: null,
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.error.withAlpha(14),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.error.withAlpha(45)),
                          ),
                          child: Row(children: [
                            Icon(Icons.info_outline_rounded,
                                size: 14, color: AppColors.error.withAlpha(180)),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Thông tin này hiển thị nổi bật trên hồ sơ để bác sĩ nhận biết khi điều trị.',
                                style: TextStyle(
                                    fontSize: 11, color: AppColors.textSecondary),
                              ),
                            ),
                          ]),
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
                      blurRadius: 16, offset: const Offset(0, -4)),
                ],
              ),
              child: Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text('Hủy',
                        style: TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_rounded, color: Colors.white, size: 18),
                        SizedBox(width: 6),
                        Text('Lưu thay đổi',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15)),
                      ],
                    ),
                  ),
                ),
              ]),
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
  const _Card({required this.title, required this.icon, required this.color, required this.child});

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
                      borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, color: color, size: 14),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: AppColors.textPrimary)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.border, height: 1),
          Padding(
            padding: const EdgeInsets.all(14),
            child: child,
          ),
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
          fontWeight: FontWeight.w600, color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 18),
        suffixText: suffix,
        suffixStyle: const TextStyle(
            color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        hintStyle: const TextStyle(color: AppColors.border, fontSize: 12),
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
        Text(name,
            style: TextStyle(
                fontSize: 8, fontWeight: FontWeight.bold, color: color),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
        Text(range,
            style: const TextStyle(
                fontSize: 7, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
      ],
    );
  }
}
