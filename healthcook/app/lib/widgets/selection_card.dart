import 'package:flutter/material.dart';
import '../core/theme.dart';

/// The mint-bordered card on the onboarding screens: a 2-column grid of options the user
/// can tap to select (more than one allowed), with "Skip" and the "< 1 2 >" pager at the bottom.
///
/// The options are split into pages of [perPage] (6 = three rows of two).
/// The pager only flips between these pages inside the card; it never changes screen.
/// Add more options to the list and extra pages appear by themselves.
class SelectionCard extends StatefulWidget {
  const SelectionCard({
    super.key,
    required this.caption,
    required this.options,
    required this.selected,
    required this.onToggle,
    required this.onSkip,
    this.perPage = 6,
  });

  final String caption;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final VoidCallback onSkip;
  final int perPage;

  @override
  State<SelectionCard> createState() => _SelectionCardState();
}

class _SelectionCardState extends State<SelectionCard> {
  int _page = 1;

  int get _pageCount => (widget.options.length / widget.perPage).ceil().clamp(1, 999);

  @override
  Widget build(BuildContext context) {
    final start = (_page - 1) * widget.perPage;
    final end = (start + widget.perPage).clamp(0, widget.options.length);
    final pageOptions = widget.options.sublist(start, end);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(
        border: Border.all(color: kMintBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.caption, style: const TextStyle(fontSize: 11, color: kTextGrey)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 16,
            childAspectRatio: 3,
            children: [
              for (final option in pageOptions)
                _OptionTile(
                  label: option,
                  selected: widget.selected.contains(option),
                  onTap: () => widget.onToggle(option),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton(
                onPressed: widget.onSkip,
                style: TextButton.styleFrom(foregroundColor: kTextDark, padding: EdgeInsets.zero),
                child: const Text('Skip', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
              const Spacer(),
              PageNumbers(page: _page, pageCount: _pageCount, onPageTap: (p) => setState(() => _page = p)),
            ],
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(10);
    return Material(
      color: selected ? kMint : Colors.white,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: selected ? kGreen : kFieldBorder, width: selected ? 1.5 : 1),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: kTextDark),
          ),
        ),
      ),
    );
  }
}

/// "< 1 2 >" page numbers. The current page has a mint background.
/// Also used by the Profile screen's Health Condition and Diet Preference cards.
class PageNumbers extends StatelessWidget {
  const PageNumbers({super.key, required this.page, required this.pageCount, required this.onPageTap});

  final int page;
  final int pageCount;
  final ValueChanged<int> onPageTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _arrow(Icons.chevron_left, page > 1 ? () => onPageTap(page - 1) : null),
        for (int i = 1; i <= pageCount; i++)
          GestureDetector(
            onTap: () => onPageTap(i),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: i == page ? kMint : Colors.transparent,
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text('$i', style: const TextStyle(fontSize: 14, color: kTextDark)),
            ),
          ),
        _arrow(Icons.chevron_right, page < pageCount ? () => onPageTap(page + 1) : null),
      ],
    );
  }

  Widget _arrow(IconData icon, VoidCallback? onTap) => GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Icon(icon, size: 20, color: onTap == null ? kStepInactive : kTextDark),
        ),
      );
}
