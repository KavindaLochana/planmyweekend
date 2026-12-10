import 'package:flutter/material.dart';
import 'package:planmyweekend/core/constants/app_colors.dart';
import 'package:planmyweekend/core/utils/currency_formatter.dart';
import 'package:planmyweekend/core/utils/duration_formatter.dart';
import 'package:planmyweekend/feature/planner/domain/entities/scheduled_activity_entity.dart';

class WeekendPlanTimeline extends StatelessWidget {
  final List<ScheduledActivityEntity> items;
  final void Function(int oldIndex, int newIndex) onReorder;
  final void Function(ScheduledActivityEntity item, bool completed)
  onToggleCompleted;
  final void Function(ScheduledActivityEntity item) onTap;

  const WeekendPlanTimeline({
    super.key,
    required this.items,
    required this.onReorder,
    required this.onToggleCompleted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: items.length,
      onReorder: onReorder,
      itemBuilder: (context, i) {
        final item = items[i];
        return _TimelineRow(
          key: ValueKey(item.itemId),
          index: i,
          item: item,
          isFirst: i == 0,
          isLast: i == items.length - 1,
          onToggle: (v) => onToggleCompleted(item, v),
          onTap: () => onTap(item),
        );
      },
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final int index;
  final ScheduledActivityEntity item;
  final bool isFirst;
  final bool isLast;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;

  const _TimelineRow({
    super.key,
    required this.index,
    required this.item,
    required this.isFirst,
    required this.isLast,
    required this.onToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final done = item.isCompleted;
    final cost = done
        ? 'Spent ${CurrencyFormatter.format(item.actualCostLkr ?? 0)}'
        : CurrencyFormatter.format(item.estimatedCostLkr);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 64,
            child: Padding(
              padding: const EdgeInsets.only(top: 14, right: 6),
              child: Text(
                item.startTime,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 28,
            child: CustomPaint(
              painter: TimelineConnectorPainter(
                isFirst: isFirst,
                isLast: isLast,
                done: done,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                    child: Row(
                      children: [
                        Checkbox(
                          value: done,
                          onChanged: (v) => onToggle(v ?? false),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  decoration: done
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFCCFBF1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      DurationFormatter.format(
                                        item.durationMinutes,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    cost,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.accentDark,
                                    ),
                                  ),
                                ],
                              ),
                              if (item.notes.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    item.notes,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        ReorderableDragStartListener(
                          index: index,
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(Icons.drag_handle),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TimelineConnectorPainter extends CustomPainter {
  final bool isFirst;
  final bool isLast;
  final bool done;

  TimelineConnectorPainter({
    required this.isFirst,
    required this.isLast,
    required this.done,
  });

  static const _nodeY = 24.0;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final line = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.5)
      ..strokeWidth = 2;

    final start = isFirst ? _nodeY : 0.0;
    final end = isLast ? _nodeY : size.height;
    for (var y = start; y < end; y += 9) {
      canvas.drawLine(
        Offset(cx, y),
        Offset(cx, (y + 5).clamp(0, end).toDouble()),
        line,
      );
    }

    canvas.drawCircle(Offset(cx, _nodeY), 8, Paint()..color = Colors.white);
    canvas.drawCircle(
      Offset(cx, _nodeY),
      7,
      Paint()
        ..color = done ? AppColors.success : AppColors.primaryDark
        ..style = done ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(TimelineConnectorPainter old) =>
      old.isFirst != isFirst || old.isLast != isLast || old.done != done;
}
