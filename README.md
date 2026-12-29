# sml-othello

[![CI](https://github.com/sjqtentacles/sml-othello/actions/workflows/ci.yml/badge.svg)](https://github.com/sjqtentacles/sml-othello/actions/workflows/ci.yml)

Pure Standard ML **Reversi/Othello**: disc flipping in 8 directions, pass handling, terminal detection, and search via the vendored `sml-gametree` alpha-beta engine.

## Running `make example` prints:

```
=== Othello / Reversi ===
Start:
........
........
........
...WB...
...BW...
........
........
........
Legal moves: 4

After Black (2,3):
........
........
...B....
...BB...
...BW...
........
........
........
Score: Black=4 White=1
Best move (depth 4): (2,3)
```

## API

```sml
val startPos   : state
val legalMoves : state -> (int * int) list
val place      : state -> int -> int -> state option
val pass       : state -> state     (* raises IllegalPass unless forced *)
exception IllegalPass
val terminal   : state -> bool      (* neither player can move *)
val score      : state -> int * int   (* (Black, White) disc counts *)
val winner     : state -> int option
val bestMove   : int -> state -> (int * int) option
val toString   : state -> string
val get        : state -> int -> int -> int
val toMove     : state -> int
val Black : int   val White : int
```

## Build & test

```sh
make test && make test-poly && make example
```

## Tests

**30 deterministic checks**: start position discs, 4 legal moves, flip after first move, full-game play-out, bestMove, toString, game end on a placement, off-board squares, illegal and forced passes.

## License

MIT. See [LICENSE](LICENSE).
