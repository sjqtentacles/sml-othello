(* othello.sig — Reversi/Othello *)
signature OTHELLO =
sig
  val Black : int   val White : int
  type state
  val startPos   : state
  val get        : state -> int -> int -> int   (* row col -> 0|Black|White *)
  val toMove     : state -> int
  val legalMoves : state -> (int * int) list    (* (row,col) list *)
  val place      : state -> int -> int -> state option   (* NONE if illegal *)
  val pass       : state -> state                (* forced pass when no moves *)
  val terminal   : state -> bool
  val score      : state -> int * int           (* (Black discs, White discs) *)
  val winner     : state -> int option          (* SOME Black/White or NONE=draw *)
  val toString   : state -> string
  val bestMove   : int -> state -> (int * int) option   (* depth *)
end
