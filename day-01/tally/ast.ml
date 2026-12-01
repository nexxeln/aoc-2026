type field = Key | Count
type dir = Asc | Desc
type cmp = Lt | Le | Gt | Ge | Eq | Ne
type op = Add | Mul | Max | Min

type stage =
  | Rank of (field * dir) list
  | Take of int
  | Where of field * cmp * int

type stmt =
  | Vote of int
  | Query of stage list * (op * field) option
