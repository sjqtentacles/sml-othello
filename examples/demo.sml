(* examples/demo.sml — sml-othello *)
val () =
  let
    val s0 = Othello.startPos
    val () = print "=== Othello / Reversi ===\n"
    val () = print ("Start:\n" ^ Othello.toString s0)
    val () = print ("Legal moves: " ^ Int.toString (List.length (Othello.legalMoves s0)) ^ "\n")
    val s1 = valOf (Othello.place s0 2 3)
    val () = print ("\nAfter Black (2,3):\n" ^ Othello.toString s1)
    val (b,w) = Othello.score s1
    val () = print ("Score: Black=" ^ Int.toString b ^ " White=" ^ Int.toString w ^ "\n")
    val () = print ("Best move (depth 4): ")
    val () = case Othello.bestMove 4 s0 of
               NONE => print "none\n"
             | SOME (r,c) => print ("(" ^ Int.toString r ^ "," ^ Int.toString c ^ ")\n")
  in () end
