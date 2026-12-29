(* othello.sml — Reversi/Othello, 8×8 board *)
structure Othello :> OTHELLO =
struct
  val Black = 1
  val White = 2
  fun opp p = if p = 1 then 2 else 1

  type state =
    { board : int array    (* 64 cells, row-major: sq = r*8+c, 0=empty *)
    , turn  : int
    }

  exception IllegalPass

  val startPos : state =
    let val b = Array.array (64, 0)
        val () = Array.update (b, 3*8+3, White)
        val () = Array.update (b, 3*8+4, Black)
        val () = Array.update (b, 4*8+3, Black)
        val () = Array.update (b, 4*8+4, White)
    in  { board = b, turn = Black } end

  fun onBoard r c = r >= 0 andalso r < 8 andalso c >= 0 andalso c < 8

  (* r*8+c alone would alias an off-board column to the neighbouring row *)
  fun get (st : state) r c =
    if onBoard r c then Array.sub (#board st, r*8+c) else raise Subscript

  fun toMove (st : state) = #turn st

  val dirs = [(0,1),(0,~1),(1,0),(~1,0),(1,1),(1,~1),(~1,1),(~1,~1)]

  fun flipsInDir (board : int array) r c p dr dc =
    let
      fun walk r' c' acc =
        let val r2 = r'+dr  val c2 = c'+dc
        in  if r2 < 0 orelse r2 >= 8 orelse c2 < 0 orelse c2 >= 8 then []
            else
              let val v = Array.sub (board, r2*8+c2)
              in  if v = 0 then []
                  else if v = p then acc
                  else walk r2 c2 ((r2,c2)::acc)
              end
        end
    in walk r c [] end

  fun allFlips board r c p =
    List.concat (List.map (fn (dr,dc) => flipsInDir board r c p dr dc) dirs)

  fun isLegal board r c p =
    onBoard r c andalso
    Array.sub (board, r*8+c) = 0 andalso not (null (allFlips board r c p))

  fun movesFor board p =
    List.filter (fn (r,c) => isLegal board r c p)
      (List.concat (List.tabulate (8, fn r =>
        List.tabulate (8, fn c => (r,c)))))

  fun legalMoves (st : state) = movesFor (#board st) (#turn st)

  fun place (st : state) r c =
    if not (isLegal (#board st) r c (#turn st)) then NONE
    else
      let
        val b = Array.tabulate (64, fn i => Array.sub (#board st, i))
        val p = #turn st
        val flips = allFlips b r c p
        val () = Array.update (b, r*8+c, p)
        val () = List.app (fn (fr,fc) => Array.update (b, fr*8+fc, p)) flips
      in
        SOME { board = b, turn = opp p }
      end

  (* the game is over when neither player can move *)
  fun terminal (st : state) =
    null (legalMoves st) andalso null (movesFor (#board st) (opp (#turn st)))

  (* also allowed when the game is over, where it changes nothing that matters:
     a caller may pass first and look at `terminal` afterwards *)
  fun pass (st : state) =
    if not (null (legalMoves st)) then raise IllegalPass
    else { board = #board st, turn = opp (#turn st) }

  fun score (st : state) =
    let val b = ref 0  val w = ref 0
        val () = Array.app (fn v =>
          if v = Black then b := !b + 1
          else if v = White then w := !w + 1 else ()) (#board st)
    in (!b, !w) end

  fun winner st =
    let val (b, w) = score st
    in  if b > w then SOME Black else if w > b then SOME White else NONE end

  fun toString (st : state) =
    let
      fun cellChar 1 = "B" | cellChar 2 = "W" | cellChar _ = "."
      fun rowStr r =
        String.concat (List.tabulate (8, fn c => cellChar (get st r c)))
    in
      String.concatWith "\n" (List.tabulate (8, fn r => rowStr r)) ^ "\n"
    end

  local
    structure OG : GAME =
    struct
      type state = { board : int array, turn : int }
      type move  = int * int
      fun hash (st : state) =
        let val h = ref (#turn st)
        in  Array.appi (fn (i,v) => h := !h * 3 + v + i) (#board st) ; !h
        end
      fun moves st =
        let val ms = legalMoves st
        in  if null ms then [(~1,~1)] (* sentinel pass move *)
            else ms
        end
      fun apply st (~1, ~1) = pass st
        | apply st (r, c) = valOf (place st r c)
      val terminal = terminal
      fun eval (st : state) =
        let val (b, w) = score st
        in  if #turn st = Black then b - w else w - b end
    end
    structure S = GameTreeSearch(OG)
  in
    fun bestMove depth (st : state) =
      let val ms = legalMoves st
      in  if null ms then NONE
          else
            case S.bestMove depth st of
              NONE => NONE
            | SOME (~1, ~1) => NONE
            | mv => mv
      end
  end

end
