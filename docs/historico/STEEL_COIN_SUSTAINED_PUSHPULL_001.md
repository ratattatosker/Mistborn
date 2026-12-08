# Superseded implementation note — Steel Coin sustained push/pull 001

This document described an earlier pass that imposed a `0.78 s` grounded response window and tracked multiple active Coin Steelpush interactions independently. Those rules are no longer current and must not be used as the gameplay contract.

The current rule is documented in `docs/historico/STEEL_COIN_SHARED_STEELPUSH_001.md`: Coin Jump is the same sustained Steelpush as Q, differing only in how it starts and in the forced downward direction of the newly spawned coin. The post-contact timer is removed; a new Space×2 starts a new fixed-target action.
