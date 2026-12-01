let parse path =
  let source = In_channel.with_open_bin path In_channel.input_all ^ "\n" in
  let lexbuf = Lexing.from_string source in
  Lexing.set_filename lexbuf path;
  let fail msg =
    let p = lexbuf.lex_start_p in
    Printf.eprintf "%s:%d:%d: %s\n" path p.pos_lnum (p.pos_cnum - p.pos_bol + 1) msg;
    exit 1
  in
  try Parser.program Lexer.token lexbuf with
  | Lexer.Error msg -> fail msg
  | Parser.Error -> fail (Printf.sprintf "syntax error at %S" (Lexing.lexeme lexbuf))

let () =
  match List.tl (Array.to_list Sys.argv) with
  | [] ->
      prerr_endline "usage: tally <program>...  (files run in order, sharing one bag)";
      exit 2
  | files -> (
      let bag = Eval.create () in
      try List.iter (fun file -> Eval.run bag (parse file)) files
      with Eval.Error msg ->
        Printf.eprintf "tally: %s\n" msg;
        exit 1)
