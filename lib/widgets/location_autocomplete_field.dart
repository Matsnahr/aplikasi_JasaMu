import 'package:flutter/material.dart';
import '../data/indonesia_regions.dart';

/// Widget field lokasi dengan autocomplete berdasarkan data wilayah Indonesia.
/// Saat user mengetik, muncul dropdown rekomendasi daerah yang cocok.
class LocationAutocompleteField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final Color accentColor;

  const LocationAutocompleteField({
    super.key,
    required this.controller,
    this.hint = 'Ketik nama daerah...',
    this.accentColor = const Color(0xFFEA580C),
  });

  @override
  State<LocationAutocompleteField> createState() =>
      _LocationAutocompleteFieldState();
}

class _LocationAutocompleteFieldState extends State<LocationAutocompleteField> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  final FocusNode _focusNode = FocusNode();
  List<String> _suggestions = [];
  bool _isSelecting = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!_focusNode.hasFocus && !_isSelecting) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted && !_focusNode.hasFocus && !_isSelecting) {
          _removeOverlay();
        }
      });
    }
  }

  void _onTextChanged() {
    if (_isSelecting) return;
    final query = widget.controller.text.trim();
    if (query.isEmpty) {
      _suggestions = [];
      _removeOverlay();
      return;
    }

    // Filter daftar wilayah yang mengandung kata kunci (case-insensitive)
    final filtered = indonesiaRegions
        .where((r) => r.toLowerCase().contains(query.toLowerCase()))
        .take(7)
        .toList();

    if (filtered.isEmpty) {
      _suggestions = [];
      _removeOverlay();
      return;
    }

    _suggestions = filtered;
    _showOverlay();
  }

  void _selectSuggestion(String item) {
    _isSelecting = true;
    _removeOverlay();
    widget.controller.text = item;
    widget.controller.selection = TextSelection.fromPosition(
      TextPosition(offset: item.length),
    );
    _focusNode.unfocus();
    if (mounted) {
      setState(() {});
    }
    Future.delayed(const Duration(milliseconds: 200), () {
      _isSelecting = false;
    });
  }

  void _showOverlay() {
    _removeOverlay();
    final overlay = Overlay.of(context);
    _overlayEntry = _buildOverlayEntry();
    overlay.insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _buildOverlayEntry() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 4),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(14),
            shadowColor: Colors.black26,
            child: Container(
              constraints: const BoxConstraints(maxHeight: 280),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: widget.accentColor.withValues(alpha: 0.2),
                  width: 1.5,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: _suggestions.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    color: Colors.grey.shade100,
                  ),
                  itemBuilder: (ctx, index) {
                    final item = _suggestions[index];
                    final parts = item.split(', ');
                    final kecamatan = parts.isNotEmpty ? parts[0] : item;
                    final rest = parts.length > 1
                        ? parts.sublist(1).join(', ')
                        : '';
                    final query = widget.controller.text.trim().toLowerCase();
                    return _SuggestionTile(
                      kecamatan: kecamatan,
                      rest: rest,
                      query: query,
                      accentColor: widget.accentColor,
                      onTap: () => _selectSuggestion(item),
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

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: _focusNode.hasFocus
              ? Border.all(
                  color: widget.accentColor.withValues(alpha: 0.5),
                  width: 1.5,
                )
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                style: const TextStyle(fontSize: 13),
              ),
            ),
            // Ikon lokasi dengan tombol clear
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: widget.controller.text.isNotEmpty
                  ? GestureDetector(
                      key: const ValueKey('clear'),
                      onTap: () {
                        widget.controller.clear();
                        _removeOverlay();
                        _focusNode.requestFocus();
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Icon(
                          Icons.close_rounded,
                          color: Colors.grey.shade500,
                          size: 18,
                        ),
                      ),
                    )
                  : Padding(
                      key: const ValueKey('pin'),
                      padding: const EdgeInsets.only(right: 12),
                      child: Icon(
                        Icons.location_on_rounded,
                        color: widget.accentColor.withValues(alpha: 0.7),
                        size: 20,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tile satu item rekomendasi dengan highlighting kata yang dicari
class _SuggestionTile extends StatelessWidget {
  final String kecamatan;
  final String rest;
  final String query;
  final Color accentColor;
  final VoidCallback onTap;

  const _SuggestionTile({
    required this.kecamatan,
    required this.rest,
    required this.query,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => onTap(),
      child: InkWell(
        onTap: onTap,
        child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.place_rounded,
                size: 16,
                color: accentColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HighlightedText(
                    text: kecamatan,
                    query: query,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                    highlightColor: const Color(0xFFEA580C),
                  ),
                  if (rest.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    _HighlightedText(
                      text: rest,
                      query: query,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                      highlightColor: const Color(0xFFEA580C),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.north_west_rounded,
              size: 14,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    ),
  );
  }
}

/// Widget text dengan highlighting pada bagian yang cocok dengan query
class _HighlightedText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle style;
  final Color highlightColor;

  const _HighlightedText({
    required this.text,
    required this.query,
    required this.style,
    required this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) {
      return Text(text, style: style, overflow: TextOverflow.ellipsis);
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final idx = lowerText.indexOf(lowerQuery, start);
      if (idx == -1) {
        spans.add(TextSpan(text: text.substring(start), style: style));
        break;
      }
      if (idx > start) {
        spans.add(TextSpan(text: text.substring(start, idx), style: style));
      }
      spans.add(
        TextSpan(
          text: text.substring(idx, idx + query.length),
          style: style.copyWith(
            color: highlightColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      start = idx + query.length;
    }

    return RichText(
      text: TextSpan(children: spans),
      overflow: TextOverflow.ellipsis,
    );
  }
}
