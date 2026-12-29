(* othello.sig — Reversi/Othello *)
signature OTHELLO =
sig
  val Black : int   val White : int
  type state
  exception IllegalPass
  val startPos   : state
  val get        : state -> int -> int -> int   (* row col -> 0|Black|White;
                                                   Subscript off the board *)
  val toMove     : state -> int
  val legalMoves : state -> (int * int) list    (* (row,col) list *)
  val place      : state -> int -> int -> state option   (* NONE if illegal or off the board *)
  val pass       : state -> state                (* forced pass when no moves;
                                                   raises IllegalPass if the
                                                   mover has a legal move or
                                                   the game is over *)
  val terminal   : state -> bool                 (* neither player can move *)
  val score      : state -> int * int           (* (Black discs, White discs) *)
  val winner     : state -> int option          (* SOME Black/White or NONE=draw *)
  val toString   : state -> string
  val bestMove   : int -> state -> (int * int) option   (* depth *)
end
