import 'dart:async';

import 'package:flutter/widgets.dart';

import 'components/luum_card_favorite.dart';
import 'controllers/favorite_action_controller.dart';
import 'controllers/favorite_cards_controller.dart';

/// The composition root keys this scope by account; it is destroyed on logout.
class FavoriteCardsScope extends StatefulWidget {
  const FavoriteCardsScope({
    super.key,
    required this.load,
    required this.edit,
    this.sync,
    required this.builder,
  });
  final FavoriteInventoryLoader load;
  final FavoriteEditor edit;
  final FavoriteSynchronizer? sync;
  final Widget Function(BuildContext, Widget Function(String)) builder;

  @override
  State<FavoriteCardsScope> createState() => _FavoriteCardsScopeState();
}

class _FavoriteCardsScopeState extends State<FavoriteCardsScope> {
  late final _controller = FavoriteCardsController(
    widget.load,
    widget.edit,
    synchronize: widget.sync,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => widget.builder(
      context,
      (id) => LuumCardFavorite(
        state: _controller.stateFor(id),
        busy: _controller.busy,
        signedIn: true,
        canSync: widget.sync != null,
        retry: _controller.error != null,
        onPressed: () => unawaited(_controller.activate(id)),
      ),
    ),
  );
}
