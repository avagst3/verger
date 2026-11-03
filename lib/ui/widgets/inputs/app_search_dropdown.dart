import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/theme/color_extention.dart';

class AppSearchDropdown extends StatefulWidget {
  final String hint;
  final List<String> items;
  final String? selectedItem;
  final ValueChanged<String> onChanged;

  const AppSearchDropdown({
    super.key,
    required this.hint,
    required this.items,
    this.selectedItem,
    required this.onChanged,
  });

  @override
  State<AppSearchDropdown> createState() => _AppSearchDropdownState();
}

class _AppSearchDropdownState extends State<AppSearchDropdown> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  void _toggleDropdown() {
    if (_isOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    setState(() => _isOpen = false);
  }

  OverlayEntry _createOverlayEntry() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;

    return OverlayEntry(
      builder: (context) => _DropdownMenuOverlay(
        layerLink: _layerLink,
        targetRenderBox: renderBox,
        items: widget.items,
        onItemSelected: (item) {
          widget.onChanged(item);
          _closeDropdown();
        },
        onClose: _closeDropdown,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggleDropdown,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12.0),
          margin: EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: Theme.of(context).extension<VergerColors>()?.placeholder,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isOpen
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurface,
              width: 2.0,
            ),
            boxShadow: _isOpen ? [] : AppShadow.xs,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.selectedItem ?? widget.hint,
                style: widget.selectedItem == null
                    ? TextStyles.placeholder
                    : TextStyles.body,
              ),
              PhosphorIcon(
                _isOpen
                    ? PhosphorIconsFill.caretUp
                    : PhosphorIconsFill.caretDown,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// THE FIX: Extracting the menu into its own StatefulWidget forces it to redraw
// automatically when the keyboard slides up!
// ============================================================================
class _DropdownMenuOverlay extends StatefulWidget {
  final LayerLink layerLink;
  final RenderBox targetRenderBox;
  final List<String> items;
  final ValueChanged<String> onItemSelected;
  final VoidCallback onClose;

  const _DropdownMenuOverlay({
    required this.layerLink,
    required this.targetRenderBox,
    required this.items,
    required this.onItemSelected,
    required this.onClose,
  });

  @override
  State<_DropdownMenuOverlay> createState() => _DropdownMenuOverlayState();
}

class _DropdownMenuOverlayState extends State<_DropdownMenuOverlay> {
  String searchQuery = "";
  late TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;

    Offset buttonPosition = Offset.zero;
    if (widget.targetRenderBox.attached) {
      buttonPosition = widget.targetRenderBox.localToGlobal(Offset.zero);
    }
    final size = widget.targetRenderBox.size;
    final spaceAbove = buttonPosition.dy;
    final spaceBelow = screenHeight - buttonPosition.dy - size.height;

    const double maxHeight = 220.0;

    final bool showOnTop = spaceBelow < maxHeight && spaceAbove > spaceBelow;
    double dyOffset = showOnTop ? -8.0 : 8.0;

    // =========================================================
    // 3. THE KEYBOARD FIX (Your idea applied as an Offset push)
    // =========================================================
    if (keyboardHeight > 0) {
      double keyboardTopY = screenHeight - keyboardHeight;

      // Calculate where the absolute bottom of our menu is trying to render
      double naturalMenuBottom = showOnTop
          ? buttonPosition.dy - 8.0
          : buttonPosition.dy + size.height + 8.0 + maxHeight;

      // If our menu's bottom is overlapping the keyboard, push the menu UP!
      if (naturalMenuBottom > keyboardTopY) {
        double overlap = naturalMenuBottom - keyboardTopY;
        dyOffset -=
            (overlap + 8.0); // Push it up by the overlap amount + an 8px margin
      }
    }

    final filteredItems = widget.items
        .where((item) => item.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onClose,
            child: Container(),
          ),
        ),
        CompositedTransformFollower(
          link: widget.layerLink,
          showWhenUnlinked: false,
          targetAnchor: showOnTop ? Alignment.topLeft : Alignment.bottomLeft,
          followerAnchor: showOnTop ? Alignment.bottomLeft : Alignment.topLeft,

          // Apply our dynamically calculated offset!
          offset: Offset(0.0, dyOffset),

          child: Material(
            color: Colors.transparent,
            child: SizedBox(
              width: size.width,
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 2),
                constraints: const BoxConstraints(
                  maxHeight: maxHeight,
                ), // Fixed max height
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).extension<VergerColors>()?.placeholder,
                  borderRadius: BorderRadius.circular(12),
                  border: AppBorders.full,
                  boxShadow: AppShadow.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextField(
                        controller: searchController,
                        autofocus: true,
                        style: TextStyles.body,
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: "Rechercher...",
                          hintStyle: TextStyles.placeholder,
                          prefixIcon: const Icon(
                            PhosphorIconsBold.magnifyingGlass,
                            size: 24,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              width: 2,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            searchQuery = value;
                          });
                        },
                      ),
                    ),
                    const Divider(height: 2, thickness: 2),
                    Flexible(
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {
                          final item = filteredItems[index];
                          return InkWell(
                            onTap: () => widget.onItemSelected(item),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                                vertical: 12.0,
                              ),
                              child: Text(item, style: TextStyles.body),
                            ),
                          );
                        },
                      ),
                    ),
                    if (filteredItems.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text("Aucun résultat"),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
