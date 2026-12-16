import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/controller.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StartButton extends ConsumerStatefulWidget {
  const StartButton({super.key});

  @override
  ConsumerState<StartButton> createState() => _StartButtonState();
}

class _StartButtonState extends ConsumerState<StartButton>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  late Animation<double> _animation;
  bool isStart = false;

  @override
  void initState() {
    super.initState();
    isStart = ref.read(isStartProvider);
    _controller = AnimationController(
      vsync: this,
      value: isStart ? 1 : 0,
      duration: const Duration(milliseconds: 200),
    );
    _animation = CurvedAnimation(
      parent: _controller!,
      curve: Curves.easeOutBack,
    );
    ref.listenManual(isStartProvider, (prev, next) {
      if (next != isStart) {
        isStart = next;
        updateController();
      }
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }

  void handleSwitchStart() {
    isStart = !isStart;
    updateController();
    debouncer.call(FunctionTag.updateStatus, () {
      appController.updateStatus(isStart, isInit: !ref.read(initProvider));
    }, duration: commonDuration);
  }

  void updateController() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isStart && mounted) {
        _controller?.forward();
      } else {
        _controller?.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasProfile = ref.watch(
      profilesProvider.select((state) => state.isNotEmpty),
    );
    if (!hasProfile) {
      return Container();
    }
    final scheme = context.colorScheme;
    final isLight = Theme.of(context).brightness == Brightness.light;
    // 优雅版启动按钮：白/深灰胶囊 + 发丝边 + 柔和投影，
    // 蓝色只留给左侧圆形播放/暂停标，计时文字用正文色。
    return AnimatedBuilder(
      animation: _controller!.view,
      builder: (_, child) {
        final textWidth =
            globalState.measure
                .computeTextSize(
                  Text(
                    utils.getTimeDifference(DateTime.now()),
                    style: context.textTheme.titleMedium?.toSoftBold,
                  ),
                )
                .width +
            20;
        return Material(
          color: isLight
              ? scheme.surfaceContainerLowest
              : scheme.surfaceContainer,
          shape: StadiumBorder(side: BorderSide(color: scheme.outlineVariant)),
          elevation: 3,
          shadowColor: Colors.black.withValues(alpha: isLight ? 0.12 : 0.5),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: handleSwitchStart,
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
                      color: scheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: AnimatedIcon(
                      icon: AnimatedIcons.play_pause,
                      progress: _animation,
                      color: scheme.onPrimary,
                      size: 22,
                    ),
                  ),
                ),
                SizedBox(width: textWidth * _animation.value, child: child!),
                SizedBox(width: 8 * _animation.value),
              ],
            ),
          ),
        );
      },
      child: Consumer(
        builder: (_, ref, _) {
          final runTime = ref.watch(runTimeProvider);
          final text = utils.getTimeText(runTime);
          return Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.visible,
            style: Theme.of(context).textTheme.titleMedium?.toSoftBold
                .copyWith(color: scheme.onSurface, letterSpacing: 0.4),
          );
        },
      ),
    );
  }
}
