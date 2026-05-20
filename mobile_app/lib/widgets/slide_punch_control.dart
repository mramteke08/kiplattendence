import 'package:flutter/material.dart';

class SlidePunchControl extends StatefulWidget {
  const SlidePunchControl({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onSubmit,
    this.enabled = true,
    this.loading = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Future<void> Function() onSubmit;
  final bool enabled;
  final bool loading;

  @override
  State<SlidePunchControl> createState() => _SlidePunchControlState();
}

class _SlidePunchControlState extends State<SlidePunchControl> {
  double _drag = 0;
  bool _submitting = false;

  Future<void> _complete(double maxDrag) async {
    if (_submitting || !widget.enabled || widget.loading) return;
    if (_drag < maxDrag * .72) {
      setState(() => _drag = 0);
      return;
    }

    setState(() {
      _drag = maxDrag;
      _submitting = true;
    });

    await widget.onSubmit();
    if (!mounted) return;
    setState(() {
      _drag = 0;
      _submitting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final disabled = !widget.enabled || widget.loading || _submitting;
    final foreground = disabled ? Theme.of(context).disabledColor : widget.color;

    return LayoutBuilder(
      builder: (context, constraints) {
        const knobSize = 58.0;
        final maxDrag = (constraints.maxWidth - knobSize - 8).clamp(0.0, double.infinity);

        return GestureDetector(
          onHorizontalDragUpdate: disabled
              ? null
              : (details) {
                  setState(() {
                    _drag = (_drag + details.delta.dx).clamp(0.0, maxDrag);
                  });
                },
          onHorizontalDragEnd: disabled ? null : (_) => _complete(maxDrag),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 66,
            decoration: BoxDecoration(
              color: foreground.withOpacity(disabled ? .08 : .12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: foreground.withOpacity(disabled ? .18 : .35)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 160),
                  opacity: disabled ? .55 : 1,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(width: 52),
                      Text(
                        widget.loading || _submitting ? 'Processing...' : widget.label,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: foreground,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.keyboard_double_arrow_right, color: foreground),
                    ],
                  ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 120),
                  left: 4 + _drag,
                  top: 4,
                  child: Container(
                    width: knobSize,
                    height: knobSize,
                    decoration: BoxDecoration(
                      color: disabled ? Theme.of(context).colorScheme.surfaceContainerHighest : widget.color,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.14),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: widget.loading || _submitting
                        ? const Padding(
                            padding: EdgeInsets.all(18),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(widget.icon, color: Colors.white),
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
