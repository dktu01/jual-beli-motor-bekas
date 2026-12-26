import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Baris tautan di bawah formulir autentikasi, misalnya
/// "Belum punya akun dealer? Daftar dealer".
///
/// Pertanyaan dan tautan selalu tampil sebagai satu kesatuan yang terpusat.
/// Tautan menempel rapat pada pertanyaan tanpa padding bawaan [TextButton]
/// yang membuatnya tampak terlempar ke sisi kanan layar. Bila ruang tidak
/// cukup, tautan turun ke baris berikutnya dan tetap terpusat.
class AuthSwitchLink extends StatelessWidget {
  final String question;
  final String action;
  final VoidCallback? onPressed;

  const AuthSwitchLink({
    super.key,
    required this.question,
    required this.action,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 2,
        runSpacing: 0,
        children: [
          Text(
            question,
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              minimumSize: const Size(48, 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(action),
          ),
        ],
      ),
    );
  }
}
