(* test.sml — tests for sml-othello *)
structure Tests =
struct
  open Harness

  fun runAll () =
    let
      val s0 = Othello.startPos

      val () = section "start position"
      val () = checkInt "Black to move" (Othello.Black, Othello.toMove s0)
      val () = check "not terminal" (not (Othello.terminal s0))
      val (b0, w0) = Othello.score s0
      val () = checkInt "2 Black discs" (2, b0)
      val () = checkInt "2 White discs" (2, w0)

      val () = section "legal moves at start = 4"
      val mvs = Othello.legalMoves s0
      val () = checkInt "4 legal moves" (4, List.length mvs)

      val () = section "place and flips"
      (* Black places at (2,3) — a standard opening move.
         This should flip the White disc at (3,3). *)
      val s1 = valOf (Othello.place s0 2 3)
      val () = checkInt "White to move" (Othello.White, Othello.toMove s1)
      val (b1, w1) = Othello.score s1
      val () = checkInt "4 Black discs after first move" (4, b1)
      val () = checkInt "1 White disc after first move" (1, w1)

      val () = section "score sums to 64 at full board"
      (* Play a full random game by always taking the first legal move.
         The final score should sum to 64 (or less if passes occur). *)
      fun playFirst s =
        if Othello.terminal s then s
        else
          case Othello.legalMoves s of
            [] => playFirst (Othello.pass s)
          | (r,c) :: _ => playFirst (valOf (Othello.place s r c))
      val sf = playFirst s0
      val () = check "terminal after full play" (Othello.terminal sf)
      val (bf, wf) = Othello.score sf
      val () = check "score sums to <=64" (bf + wf <= 64)

      val () = section "winner and toString"
      val () = check "toString non-empty" (String.size (Othello.toString s0) > 0)
      val () = check "bestMove SOME at start" (isSome (Othello.bestMove 4 s0))
    in
      Harness.run ()
    end

  val run = runAll
end
