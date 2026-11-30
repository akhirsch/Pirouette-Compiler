module Make : functor (M : Ast.AST) -> sig
  val process_parsed_ast : M.decl list -> M.decl list
end
