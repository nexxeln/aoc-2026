%{ open Ast %}

%token <int> INT
%token RANK BY ASC DESC TAKE WHERE FOLD OF KEY COUNT MAX MIN
%token PIPE COMMA PLUS STAR LT LE GT GE EQ NE NEWLINE EOF

%start <Ast.stmt list> program

%%

program:
  | lines = line* EOF { List.filter_map Fun.id lines }

line:
  | s = stmt? NEWLINE { s }

stmt:
  | n = INT { Vote n }
  | p = pipeline { let stages, fold = p in Query (stages, fold) }

pipeline:
  | f = fold { ([], Some f) }
  | s = stage { ([s], None) }
  | s = stage PIPE p = pipeline { let stages, fold = p in (s :: stages, fold) }

stage:
  | RANK BY keys = separated_nonempty_list(COMMA, sort_key) { Rank keys }
  | TAKE n = INT { Take n }
  | WHERE f = field c = cmp n = INT { Where (f, c, n) }

fold:
  | FOLD o = op f = preceded(OF, field)? { (o, Option.value f ~default:Key) }

sort_key:
  | f = field d = dir? { (f, Option.value d ~default:Asc) }

field:
  | KEY { Key }
  | COUNT { Count }

dir:
  | ASC { Asc }
  | DESC { Desc }

cmp:
  | LT { Lt }
  | LE { Le }
  | GT { Gt }
  | GE { Ge }
  | EQ { Eq }
  | NE { Ne }

op:
  | PLUS { Add }
  | STAR { Mul }
  | MAX { Max }
  | MIN { Min }
