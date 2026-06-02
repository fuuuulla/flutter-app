import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class SearchBarWidget extends StatefulWidget {
  final String        hint;
  final ValueChanged<String> onChanged;
  final VoidCallback?  onClear;

  const SearchBarWidget({
    required this.onChanged,
    this.hint    = 'Search...',
    this.onClear,
    super.key,
  });

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  final _ctrl = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      setState(() => _hasText = _ctrl.text.isNotEmpty);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppColors.creamDark),
      ),
      child: TextField(
        controller: _ctrl,
        onChanged:  widget.onChanged,
        style:      const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          hintText:      widget.hint,
          hintStyle: TextStyle(
              color: AppColors.brown.withValues(alpha: 0.5), fontSize: 14),
          prefixIcon: Icon(
              Icons.search, color: AppColors.brown.withValues(alpha: 0.6),
              size: 20),
          suffixIcon: _hasText
              ? IconButton(
                  icon:    Icon(Icons.close, color: AppColors.brown,
                      size: 18),
                  onPressed: () {
                    _ctrl.clear();
                    widget.onChanged('');
                    widget.onClear?.call();
                  },
                )
              : null,
          border:         InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 0, vertical: 0),
        ),
      ),
    );
  }
}