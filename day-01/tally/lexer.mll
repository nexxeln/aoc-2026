{
open Parser

exception Error of string

let keyword = function
  | "rank" -> RANK
  | "by" -> BY
  | "asc" -> ASC
  | "desc" -> DESC
  | "take" -> TAKE
  | "where" -> WHERE
  | "fold" -> FOLD
  | "of" -> OF
  | "key" -> KEY
  | "count" -> COUNT
  | "max" -> MAX
  | "min" -> MIN
  | w -> raise (Error (Printf.sprintf "unknown word %S" w))
}

rule token = parse
  | [' ' '\t' '\r']+ { token lexbuf }
  | '#' [^ '\n']* { token lexbuf }
  | '\n' { Lexing.new_line lexbuf; NEWLINE }
  | ['0'-'9']+ as n { INT (int_of_string n) }
  | ['a'-'z']+ as w { keyword w }
  | '|' { PIPE }
  | ',' { COMMA }
  | '+' { PLUS }
  | '*' { STAR }
  | "<=" { LE }
  | ">=" { GE }
  | "!=" { NE }
  | '<' { LT }
  | '>' { GT }
  | '=' { EQ }
  | eof { EOF }
  | _ as c { raise (Error (Printf.sprintf "unexpected character %C" c)) }
