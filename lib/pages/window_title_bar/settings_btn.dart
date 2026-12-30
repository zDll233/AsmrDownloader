import 'package:asmr_downloader/pages/settings/settings_page.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:flutter/material.dart';

/// 打开设置页面的按钮 (与兄弟项目 Again 保持统一)。
class SettingsBtn extends StatelessWidget {
  const SettingsBtn({
    super.key,
    this.buttonWidth = 34.0,
    this.buttonHeight = 34.0,
  });

  final double buttonWidth;
  final double buttonHeight;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    return IconButton(
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SettingsPage()),
        );
      },
      style: IconButton.styleFrom(
        hoverColor: apple.hoverFill,
        highlightColor: apple.selectedFill,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      iconSize: 19,
      padding: EdgeInsets.zero,
      constraints: BoxConstraints.tightFor(
        width: buttonWidth,
        height: buttonHeight,
      ),
      tooltip: '设置',
      icon: Icon(
        Icons.settings_rounded,
        color: apple.textSecondary,
      ),
    );
  }
}
