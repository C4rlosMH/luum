import 'package:flutter/widgets.dart';

import '../luum_theme.dart';
import '../luum_tokens.dart';
import 'luum_action.dart';
import 'luum_icon.dart';
import 'luum_wordmark.dart';
import 'luum_territory_label.dart';
import 'luum_territory_menu.dart';

/// Shared header. When a collapse signal is supplied, search is a disclosure
/// opened only by its own button; the query remains owned by the caller.
class LuumHeader extends StatefulWidget {
  const LuumHeader({
    super.key,
    required this.territory,
    required this.dark,
    required this.onToggleTheme,
    this.search,
    this.onOpenSettings,
    this.collapseSearchOn,
    this.territoryOptions,
    this.selectedTerritory,
    this.onSelectTerritory,
  });
  final String territory;
  final bool dark;
  final VoidCallback onToggleTheme;
  final Widget? search;
  final VoidCallback? onOpenSettings;
  final Listenable? collapseSearchOn;
  final Map<String, String>? territoryOptions;
  final String? selectedTerritory;
  final ValueChanged<String?>? onSelectTerritory;

  @override
  State<LuumHeader> createState() => _LuumHeaderState();
}

class _LuumHeaderState extends State<LuumHeader> {
  bool _expanded = false;
  bool _territoryExpanded = false;

  @override
  void initState() {
    super.initState();
    widget.collapseSearchOn?.addListener(_collapseSearch);
  }

  @override
  void didUpdateWidget(covariant LuumHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.collapseSearchOn != widget.collapseSearchOn) {
      oldWidget.collapseSearchOn?.removeListener(_collapseSearch);
      widget.collapseSearchOn?.addListener(_collapseSearch);
      _expanded = false;
      _territoryExpanded = false;
    }
    if (widget.territoryOptions == null || widget.onSelectTerritory == null) {
      _territoryExpanded = false;
    }
    if (widget.search == null) {
      _expanded = false;
    }
  }

  void _collapseSearch() {
    if ((_expanded || _territoryExpanded) && mounted) {
      setState(() {
        _expanded = false;
        _territoryExpanded = false;
      });
    }
  }

  void _toggleSearch() {
    if (_expanded) {
      _collapseSearch();
      return;
    }
    _anchorHeader();
    setState(() {
      _territoryExpanded = false;
      _expanded = true;
    });
  }

  void _anchorHeader() {
    // Opening a disclosure is an explicit action. Anchor the variable-height
    // floating header at the start before autofocus requests visibility.
    // Merely revealing the compact header never changes the scroll offset.
    final position = Scrollable.maybeOf(context)?.position;
    if (position != null &&
        position.hasContentDimensions &&
        position.pixels != position.minScrollExtent) {
      position.jumpTo(position.minScrollExtent);
    }
  }

  void _toggleTerritory() {
    if (_territoryExpanded) {
      _collapseSearch();
      return;
    }
    _anchorHeader();
    FocusScope.of(context).unfocus();
    setState(() {
      _expanded = false;
      _territoryExpanded = true;
    });
  }

  void _selectTerritory(String? id) {
    _collapseSearch();
    widget.onSelectTerritory?.call(id);
  }

  @override
  void dispose() {
    widget.collapseSearchOn?.removeListener(_collapseSearch);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = LuumTheme.of(context);
    final collapsible =
        widget.search != null && widget.collapseSearchOn != null;
    final showSearch = widget.search != null && (!collapsible || _expanded);
    final selectable =
        widget.territoryOptions != null && widget.onSelectTerritory != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        children: [
          Row(
            children: [
              const LuumWordmark(isotype: true),
              const SizedBox(width: LuumSpacing.sm),
              Expanded(
                child: selectable
                    ? LuumAction(
                        key: const ValueKey('header-territory-toggle'),
                        label: 'Seleccionar territorio: ${widget.territory}',
                        selected: _territoryExpanded,
                        onTap: _toggleTerritory,
                        child: Row(
                          children: [
                            Expanded(
                              child: LuumTerritoryLabel(widget.territory),
                            ),
                            Text(
                              _territoryExpanded ? '⌃' : '⌄',
                              style: TextStyle(color: p.primary),
                            ),
                          ],
                        ),
                      )
                    : LuumTerritoryLabel(widget.territory),
              ),
              const SizedBox(width: LuumSpacing.xs),
              if (collapsible) ...[
                LuumAction(
                  key: const ValueKey('header-search-toggle'),
                  label: _expanded ? 'Contraer búsqueda' : 'Abrir búsqueda',
                  selected: _expanded,
                  onTap: _toggleSearch,
                  child: LuumIcon(LuumGlyph.buscar, color: p.primary, size: 22),
                ),
                const SizedBox(width: LuumSpacing.xs),
              ],
              LuumAction(
                key: const ValueKey('header-settings'),
                label: widget.onOpenSettings != null
                    ? 'Configuración y cuenta'
                    : widget.dark
                    ? 'Activar tema claro'
                    : 'Activar tema oscuro',
                onTap: widget.onOpenSettings ?? widget.onToggleTheme,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.surfaceContainer,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: LuumIcon(
                      LuumGlyph.ajustes,
                      color: p.primary,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (showSearch) ...[const SizedBox(height: 6), widget.search!],
          if (selectable && _territoryExpanded) ...[
            const SizedBox(height: 6),
            LuumTerritoryMenu(
              options: widget.territoryOptions!,
              selected: widget.selectedTerritory,
              onSelected: _selectTerritory,
            ),
          ],
        ],
      ),
    );
  }
}
