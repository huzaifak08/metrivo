import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/converter_controller.dart';
import '../data/units_data.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/category_chips.dart';
import '../widgets/converter_card.dart';
import '../widgets/quick_reference_list.dart';
import '../widgets/unit_picker_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  /// Content never grows wider than this on tablets and desktops.
  static const double maxContentWidth = 560;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = ConverterController();
  late final _text = TextEditingController(text: _controller.input);
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_syncText);
  }

  @override
  void dispose() {
    _controller.removeListener(_syncText);
    _controller.dispose();
    _text.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Keeps the text field in step when the controller changes the input
  /// itself (swap, clear, sign toggle, category change).
  void _syncText() {
    final input = _controller.input;
    if (_text.text == input) return;
    _text.value = TextEditingValue(
      text: input,
      selection: TextSelection.collapsed(offset: input.length),
    );
  }

  Future<void> _pickFrom() async {
    _focusNode.unfocus();
    final unit = await showUnitPicker(
      context,
      title: 'Convert from',
      units: _controller.category.units,
      selected: _controller.from,
    );
    if (unit != null) _controller.setFrom(unit);
  }

  Future<void> _pickTo() async {
    _focusNode.unfocus();
    final unit = await showUnitPicker(
      context,
      title: 'Convert to',
      units: _controller.category.units,
      selected: _controller.to,
    );
    if (unit != null) _controller.setTo(unit);
  }

  Future<void> _copyResult() async {
    final text = _controller.copyableResult;
    final symbol = _controller.to.symbol;
    await Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.lightImpact();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppTheme.cyan,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text('Copied $text $symbol')),
            ],
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    const hPad = EdgeInsets.symmetric(horizontal: 20);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyle(brightness),
      child: Scaffold(
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: _focusNode.unfocus,
          child: SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: HomeScreen.maxContentWidth,
                ),
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) {
                    final c = _controller;
                    return ListView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.only(
                        top: 16,
                        bottom: 24 + bottomInset,
                      ),
                      children: [
                        const Padding(padding: hPad, child: AppHeader()),
                        const SizedBox(height: 24),
                        CategoryChips(
                          categories: UnitsData.categories,
                          selected: c.category,
                          onSelected: c.selectCategory,
                          padding: hPad,
                        ),
                        const SizedBox(height: 24),
                        _CategoryTransition(
                          categoryId: c.category.id,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: hPad,
                                child: ConverterCard(
                                  controller: c,
                                  textController: _text,
                                  focusNode: _focusNode,
                                  onPickFrom: _pickFrom,
                                  onPickTo: _pickTo,
                                  onCopy: _copyResult,
                                ),
                              ),
                              const SizedBox(height: 32),
                              Padding(
                                padding: hPad,
                                child: QuickReferenceList(
                                  entries: c.quickReference,
                                  selectedTo: c.to,
                                  onSelect: c.setTo,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Plays a gentle fade + slide whenever [categoryId] changes, without
/// rebuilding the child subtree (so the text field keeps its state).
class _CategoryTransition extends StatefulWidget {
  const _CategoryTransition({required this.categoryId, required this.child});

  final String categoryId;
  final Widget child;

  @override
  State<_CategoryTransition> createState() => _CategoryTransitionState();
}

class _CategoryTransitionState extends State<_CategoryTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
    value: 1,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _anim,
    curve: Curves.easeOutCubic,
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.2,
    end: 1,
  ).animate(_curve);
  late final Animation<Offset> _offset = Tween<Offset>(
    begin: const Offset(0, 0.02),
    end: Offset.zero,
  ).animate(_curve);

  @override
  void didUpdateWidget(covariant _CategoryTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categoryId != widget.categoryId) {
      _anim.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}
