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

      fun play ms =
        List.foldl (fn ((r,c), s) => valOf (Othello.place s r c)) s0 ms
      fun checkScore name (b, w) s =
        let val (b', w') = Othello.score s
        in checkIntList name ([b, w], [b', w']) end
      fun refusesPass name s =
        check name ((ignore (Othello.pass s); false)
                    handle Othello.IllegalPass => true)

      val () = section "game over on a placement"
      (* f5 d6 c5 f4 e7 f6 g5 e6 e3: Black captures every White disc *)
      val prev = play [(4,5),(5,3),(4,2),(3,5),(6,4),(5,5),(4,6),(5,4)]
      val () = check "not terminal one move earlier" (not (Othello.terminal prev))
      val over = valOf (Othello.place prev 2 4)
      val () = checkScore "wipe-out 13-0" (13, 0) over
      val () = check "terminal without a pass" (Othello.terminal over)
      val () = check "Black wins" (Othello.winner over = SOME Othello.Black)
      val () = check "no best move" (not (isSome (Othello.bestMove 3 over)))
      (* as in a loop that passes when there is no move and then tests for the end *)
      val () = check "still terminal after another pass"
                 (Othello.terminal (Othello.pass over) handle Othello.IllegalPass => false)

      val () = section "off-board squares"
      (* d3 c3 b3 b2 b1 a3: (2,~1) would alias the empty square (1,7) *)
      val m = play [(2,3),(2,2),(2,1),(1,1),(0,1),(2,0)]
      fun refused name (s, r, c) =
        check name (not (isSome (Othello.place s r c)) handle Subscript => false)
      val () = refused "place at column -1" (m, 2, ~1)
      val () = refused "place at column 8" (m, 2, 8)
      val () = refused "place at row 8" (s0, 8, 0)
      val () = refused "place at row -1" (s0, ~1, 0)
      fun offBoard name (r, c) =
        check name ((ignore (Othello.get s0 r c); false) handle Subscript => true)
      val () = offBoard "get at column 11" (2, 11)
      val () = offBoard "get at column -1" (4, ~4)
      val () = offBoard "get at row 8" (8, 0)
      val () = checkInt "get in the corner" (0, Othello.get s0 7 7)

      val () = section "pass only when forced"
      val () = refusesPass "no pass at the start" s0
      (* White to move with legal moves while Black has none *)
      val w = play [(2,3),(2,2),(2,1),(1,1),(0,1),(0,0),(4,5),(5,3),(6,3)]
      val () = refusesPass "no pass with legal moves" w
      val () = check "and the game goes on" (not (Othello.terminal w))
      (* after a White move that still leaves Black stuck, Black must pass *)
      fun stuck s = null (Othello.legalMoves s) andalso not (Othello.terminal s)
      val b = valOf (List.find stuck
                (List.map (fn (r,c) => valOf (Othello.place w r c)) (Othello.legalMoves w)))
      val () = checkInt "forced pass hands the move to White"
                 (Othello.White, Othello.toMove (Othello.pass b))
    in
      Harness.run ()
    end

  val run = runAll
end
