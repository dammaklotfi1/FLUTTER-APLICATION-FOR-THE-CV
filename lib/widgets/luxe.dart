import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Composants communs du design "luxe", réutilisés sur toutes les pages.

// ---------------------------------------------------------------------------
// Survol (souris) : donne l'état "hovered" au widget enfant.
// ---------------------------------------------------------------------------
class Hoverable extends StatefulWidget {
  final Widget Function(BuildContext context, bool hovered) builder;
  final VoidCallback? onTap;
  final String? semanticLabel;

  const Hoverable({
    super.key,
    required this.builder,
    this.onTap,
    this.semanticLabel,
  });

  @override
  State<Hoverable> createState() => _HoverableState();
}

class _HoverableState extends State<Hoverable> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final child = widget.builder(context, _hovered);
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: widget.onTap != null
            ? SystemMouseCursors.click
            : MouseCursor.defer,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: widget.onTap == null
            ? child
            : GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onTap,
                child: child,
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Apparition au défilement : fondu + glissement quand la section arrive
// à l'écran.
// ---------------------------------------------------------------------------
class Reveal extends StatefulWidget {
  final Widget child;
  final Duration delay;

  const Reveal({super.key, required this.child, this.delay = Duration.zero});

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );
  ScrollPosition? _position;
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Animations désactivées par le système : on affiche directement.
    if (MediaQuery.of(context).disableAnimations) {
      _started = true;
      _controller.value = 1;
      return;
    }
    _position?.removeListener(_check);
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (_started || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final screen = MediaQuery.sizeOf(context).height;
    if (top < screen * 0.94) {
      _started = true;
      _position?.removeListener(_check);
      if (widget.delay == Duration.zero) {
        _controller.forward();
      } else {
        _timer = Timer(widget.delay, () {
          if (mounted) _controller.forward();
        });
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _position?.removeListener(_check);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_controller.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, 26 * (1 - t)), child: child),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Logo : losange en dégradé violet -> or + "Portfolios".
// ---------------------------------------------------------------------------
class BrandMark extends StatelessWidget {
  final VoidCallback? onTap;
  final bool compact;

  const BrandMark({super.key, this.onTap, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Hoverable(
      onTap: onTap,
      semanticLabel: 'Portfolios – accueil',
      builder: (context, hovered) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedRotation(
            turns: hovered ? 0.125 : 0,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            child: const DiamondMark(size: 30),
          ),
          if (!compact) ...[
            const SizedBox(width: 10),
            Text('Portfolios', style: AppText.display(26)),
          ],
        ],
      ),
    );
  }
}

class DiamondMark extends StatelessWidget {
  final double size;

  const DiamondMark({super.key, this.size = 30});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Transform.rotate(
        angle: math.pi / 4,
        child: Container(
          margin: EdgeInsets.all(size * 0.16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.12),
            gradient: const LinearGradient(
              colors: [AppColors.violet, Color(0xFFB98BF0), AppColors.gold],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Container(
            margin: EdgeInsets.all(size * 0.16),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(size * 0.06),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Séparateur doré : ligne – losange – ligne.
// ---------------------------------------------------------------------------
class GoldDivider extends StatelessWidget {
  final double width;

  const GoldDivider({super.key, this.width = 220});

  @override
  Widget build(BuildContext context) {
    Widget line(bool reversed) => Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: reversed
                    ? [AppColors.gold, AppColors.gold.withValues(alpha: 0)]
                    : [AppColors.gold.withValues(alpha: 0), AppColors.gold],
              ),
            ),
          ),
        );
    return SizedBox(
      width: width,
      child: Row(
        children: [
          line(false),
          const SizedBox(width: 10),
          Transform.rotate(
            angle: math.pi / 4,
            child: Container(width: 7, height: 7, color: AppColors.gold),
          ),
          const SizedBox(width: 10),
          line(true),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bouton "pilule" : contour fin, se remplit au survol.
// ---------------------------------------------------------------------------
class LuxeButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final IconData? leadingIcon;
  final VoidCallback? onPressed;
  final Color color;
  final bool filled;
  final bool expand;

  const LuxeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.leadingIcon,
    this.color = AppColors.gold,
    this.filled = false,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Hoverable(
        onTap: onPressed,
        semanticLabel: label,
        builder: (context, hovered) {
          final active = filled || hovered;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: color.withValues(alpha: active ? 0.9 : 0.55)),
              gradient: active
                  ? LinearGradient(colors: [
                      color.withValues(alpha: filled ? 0.38 : 0.22),
                      color.withValues(alpha: filled ? 0.16 : 0.06),
                    ])
                  : null,
              boxShadow: active
                  ? [BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 24)]
                  : const [],
            ),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leadingIcon != null) ...[
                  Icon(leadingIcon, size: 18, color: AppColors.text),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  AnimatedSlide(
                    offset: Offset(hovered ? 0.25 : 0, 0),
                    duration: const Duration(milliseconds: 250),
                    child: Icon(icon, size: 18, color: AppColors.text),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Petit bouton rond à icône (modifier, supprimer, menu...).
class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color color;
  final bool active;
  final double size;

  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color = AppColors.gold,
    this.active = false,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Hoverable(
        onTap: onPressed,
        semanticLabel: tooltip,
        builder: (context, hovered) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active || hovered
                ? color.withValues(alpha: 0.16)
                : Colors.white.withValues(alpha: 0.03),
            border: Border.all(
              color: active || hovered
                  ? color.withValues(alpha: 0.8)
                  : AppColors.lineSoft,
            ),
          ),
          child: Icon(icon, size: size * 0.45,
              color: active || hovered ? color : AppColors.text),
        ),
      ),
    );
  }
}

/// Pilule de date ("2023 – 2027", "Été 2026").
class PeriodPill extends StatelessWidget {
  final String text;

  const PeriodPill(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
        color: AppColors.gold.withValues(alpha: 0.06),
      ),
      child: Text(
        text,
        style: const TextStyle(
            fontSize: 12, color: AppColors.text, fontWeight: FontWeight.w500),
      ),
    );
  }
}

/// Étiquette de technologie / compétence.
class TechChip extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onDelete;

  const TechChip(this.label,
      {super.key, this.color = AppColors.gold, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(11, 5, onDelete == null ? 11 : 4, 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(label,
                style: const TextStyle(fontSize: 12.5, color: Color(0xFFE6E2DA))),
          ),
          if (onDelete != null)
            InkWell(
              onTap: onDelete,
              borderRadius: BorderRadius.circular(10),
              child: const Padding(
                padding: EdgeInsets.all(2),
                child: Icon(Icons.close_rounded, size: 15, color: AppColors.muted),
              ),
            ),
        ],
      ),
    );
  }
}

/// Carte de section du portfolio : icône dorée, titre serif, contenu.
class SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;
  final Widget? trailing;
  final bool compact;

  const SectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    this.trailing,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 18 : 28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            AppColors.surface.withValues(alpha: 0.92),
            AppColors.panel.withValues(alpha: 0.92),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.lineSoft),
        boxShadow: const [
          BoxShadow(color: Color(0x66000000), blurRadius: 30, offset: Offset(0, 14)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.gold, size: 24),
              const SizedBox(width: 14),
              Expanded(child: Text(title, style: AppText.display(compact ? 24 : 28))),
              ?trailing,
            ],
          ),
          SizedBox(height: compact ? 14 : 20),
          child,
        ],
      ),
    );
  }
}

/// Bouton texte "+ Ajouter" des en-têtes de section (mode édition).
class AddButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const AddButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add_rounded, size: 18),
      label: Text(label),
    );
  }
}

/// Icônes Modifier / Supprimer d'un élément (mode édition).
class EditActions extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final String editLabel;
  final String deleteLabel;

  const EditActions({
    super.key,
    required this.onEdit,
    required this.onDelete,
    required this.editLabel,
    required this.deleteLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RoundIconButton(
            icon: Icons.edit_outlined, tooltip: editLabel, onPressed: onEdit, size: 34),
        const SizedBox(width: 6),
        RoundIconButton(
            icon: Icons.delete_outline_rounded,
            tooltip: deleteLabel,
            onPressed: onDelete,
            color: AppColors.danger,
            size: 34),
      ],
    );
  }
}

/// Tuile d'icône dégradée (vignette de projet).
class IconTile extends StatelessWidget {
  final IconData icon;
  final Accent accent;
  final double size;

  const IconTile({super.key, required this.icon, required this.accent, this.size = 52});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.26),
        gradient: LinearGradient(
          colors: [
            accent.main.withValues(alpha: 0.55),
            AppColors.gold.withValues(alpha: 0.30),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Icon(icon, color: AppColors.text, size: size * 0.48),
    );
  }
}
