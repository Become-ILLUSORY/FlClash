import 'package:fl_clash/common/common.dart';
import 'package:flutter/material.dart';

import 'builder.dart';

/// 三个页面右下角统一的胶囊按钮：白/深灰底 + 发丝边 + 蓝色圆标 + 黑字，
/// 与仪表盘启动按钮同一视觉语言。滚动时文字收起、只剩圆标（原行为保留）。
class CommonFloatingActionButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Icon icon;
  final String label;

  const CommonFloatingActionButton({
    super.key,
    this.onPressed,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isLight = colorScheme.brightness == Brightness.light;
    return FloatingActionButtonExtendedBuilder(
      builder: (isExtended) {
        return Material(
          color: isLight
              ? colorScheme.surfaceContainerLowest
              : colorScheme.surfaceContainer,
          shape: StadiumBorder(
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
          elevation: 3,
          shadowColor: Colors.black.withValues(alpha: isLight ? 0.12 : 0.5),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Container(
                    height: 40,
                    width: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: IconTheme(
                      data: IconThemeData(
                        color: colorScheme.onPrimary,
                        size: 22,
                      ),
                      child: icon,
                    ),
                  ),
                ),
                AnimatedSize(
                  alignment: Alignment.centerLeft,
                  duration: midDuration,
                  curve: Curves.easeOutBack,
                  child: AnimatedOpacity(
                    duration: midDuration,
                    opacity: isExtended ? 1.0 : 0.4,
                    curve: Curves.linear,
                    child: isExtended
                        ? Padding(
                            padding: const EdgeInsets.only(right: 20),
                            child: Text(
                              label,
                              softWrap: false,
                              style: context.textTheme.titleMedium?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
