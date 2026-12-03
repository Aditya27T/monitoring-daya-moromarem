import 'package:material_ui/material_ui.dart';

const kPageBg = Color(0xFFFDEEEA);
const kPrimary = Color(0xFF9A1B00);
const kNavBg = Color(0xFFF2453B);
const kMuted = Color(0xFF8A8A8A);
const kPowerColor = Color(0xFFF2C500);
const kCurrentColor = Color(0xFF2EA043);
const kVoltageColor = Color(0xFFE02424);

const kTitleStyle = TextStyle(fontSize: 24, fontWeight: FontWeight.w700);

BoxDecoration cardDecoration({double radius = 20}) => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(radius),
  boxShadow: const [
    BoxShadow(color: Color(0x14000000), blurRadius: 20, offset: Offset(0, 6)),
  ],
);

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
