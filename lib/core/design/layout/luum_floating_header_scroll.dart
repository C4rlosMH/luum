import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/widgets.dart';

/// Shared scroll layout: the supplied header participates in scroll geometry.
/// No domain state or duplicate header instances. Reports forward scrolling.
class LuumFloatingHeaderScroll extends StatelessWidget {
  const LuumFloatingHeaderScroll({
    super.key,
    required this.header,
    required this.children,
    required this.padding,
    required this.background,
    this.onScrollAway,
  });

  final Widget header;
  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final Color background;
  final VoidCallback? onScrollAway;

  @override
  Widget build(BuildContext context) =>
      NotificationListener<UserScrollNotification>(
        onNotification: (notification) {
          if (notification.depth == 0 &&
              notification.direction == ScrollDirection.reverse) {
            onScrollAway?.call();
          }
          return false;
        },
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverFloatingHeader(
              snapMode: FloatingHeaderSnapMode.scroll,
              child: ColoredBox(color: background, child: header),
            ),
            SliverPadding(
              padding: padding,
              sliver: SliverList(delegate: SliverChildListDelegate(children)),
            ),
          ],
        ),
      );
}
