open Ast

exception Error of string

type bag = (int, int) Hashtbl.t

let create () : bag = Hashtbl.create 1024

let cast bag id =
  Hashtbl.replace bag id (1 + Option.value (Hashtbl.find_opt bag id) ~default:0)

let get field (key, count) = match field with Key -> key | Count -> count

let compare_by keys a b =
  List.fold_left
    (fun acc (field, dir) ->
      if acc <> 0 then acc
      else
        let c = compare (get field a) (get field b) in
        match dir with Asc -> c | Desc -> -c)
    0 keys

let holds cmp a b =
  match cmp with
  | Lt -> a < b
  | Le -> a <= b
  | Gt -> a > b
  | Ge -> a >= b
  | Eq -> a = b
  | Ne -> a <> b

let apply entries = function
  | Rank keys -> List.stable_sort (compare_by keys) entries
  | Take n -> List.filteri (fun i _ -> i < n) entries
  | Where (field, cmp, n) -> List.filter (fun e -> holds cmp (get field e) n) entries

let fold (op, field) entries =
  match op, List.map (get field) entries with
  | Add, xs -> List.fold_left ( + ) 0 xs
  | Mul, xs -> List.fold_left ( * ) 1 xs
  | (Max | Min), [] -> raise (Error "fold max/min over an empty stream")
  | Max, x :: xs -> List.fold_left max x xs
  | Min, x :: xs -> List.fold_left min x xs

let query bag stages folding =
  let entries =
    Hashtbl.fold (fun key count acc -> (key, count) :: acc) bag [] |> List.sort compare
  in
  let entries = List.fold_left apply entries stages in
  match folding with
  | Some f -> Printf.printf "%d\n" (fold f entries)
  | None -> List.iter (fun (key, count) -> Printf.printf "%d\t%d\n" key count) entries

let run bag =
  List.iter (function Vote id -> cast bag id | Query (stages, folding) -> query bag stages folding)
