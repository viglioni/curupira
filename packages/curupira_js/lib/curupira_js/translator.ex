defmodule CurupiraJS.Translator do
  @moduledoc """
  Translates Elixir AST expressions to ESTree JavaScript AST.
  """

  alias ESTree.Tools.Builder, as: J

  @doc """
  Translate an Elixir expression to JavaScript AST.

  ## Examples

      iex> translate("hello")
      %ESTree.Literal{value: "hello"}

      iex> translate(42)
      %ESTree.Literal{value: 42}

      iex> translate(:ok)
      %ESTree.CallExpression{...}  # Symbol.for("ok")

  """

  # Strings
  def translate(value) when is_binary(value) do
    J.literal(value)
  end

  # Integers
  def translate(value) when is_integer(value) do
    J.literal(value)
  end

  # Floats
  def translate(value) when is_float(value) do
    J.literal(value)
  end

  # Booleans
  def translate(true), do: J.literal(true)
  def translate(false), do: J.literal(false)

  # Nil
  def translate(nil), do: J.literal(nil)

  # Atoms (convert to Symbol.for("atom_name"))
  def translate(value) when is_atom(value) do
    J.call_expression(
      J.member_expression(
        J.identifier("Symbol"),
        J.identifier("for")
      ),
      [J.literal(Atom.to_string(value))]
    )
  end

  # Lists (arrays)
  def translate(list) when is_list(list) do
    elements = Enum.map(list, &translate/1)
    J.array_expression(elements)
  end

  # Tuples (convert to {__tuple__: true, values: [...]})
  def translate({:{}, _meta, elements}) do
    values = Enum.map(elements, &translate/1)

    J.object_expression([
      J.property(
        J.identifier("__tuple__"),
        J.literal(true)
      ),
      J.property(
        J.identifier("values"),
        J.array_expression(values)
      )
    ])
  end

  # 2-tuples (special case)
  def translate({a, b}) do
    translate({:{}, [], [a, b]})
  end

  # Struct update: %{struct | field: value}
  def translate({:%{}, _meta, [{:|, _, [struct_var, updates]}]}) do
    # Translate to: new StructType(Object.assign({}, struct_var, {updates}))
    # We need to get the struct type from the variable at runtime
    # For now, we'll use Object.assign with spread operator
    struct_js = translate(struct_var)

    updates_props = Enum.map(updates, fn {key, value} ->
      key_js = if is_atom(key), do: J.literal(Atom.to_string(key)), else: translate(key)
      J.property(key_js, translate(value))
    end)

    # Generate: new struct_var.constructor(Object.assign({}, struct_var, {updates}))
    J.new_expression(
      J.member_expression(struct_js, J.identifier("constructor"), false),
      [
        J.call_expression(
          J.member_expression(J.identifier("Object"), J.identifier("assign"), false),
          [
            J.object_expression([]),
            struct_js,
            J.object_expression(updates_props)
          ]
        )
      ]
    )
  end

  # Range struct - special handling to convert back to Range constructor
  # Elixir compiles 1..10 to %Range{first: 1, last: 10, step: 1}
  def translate({:%{}, _meta, pairs}) when is_list(pairs) do
    case Keyword.get(pairs, :__struct__) do
      Range ->
        # Extract range fields
        first = Keyword.get(pairs, :first)
        last = Keyword.get(pairs, :last)
        step = Keyword.get(pairs, :step)

        # Generate new Range(first, last, step)
        args = if step == 1 or step == -1 do
          # Omit step if it's the default
          [translate(first), translate(last)]
        else
          [translate(first), translate(last), translate(step)]
        end

        J.new_expression(
          J.identifier("Range"),
          args
        )

      _ ->
        # Regular map
        translate_map(pairs)
    end
  end

  # String interpolation: {:<<>>, meta, parts}
  def translate({:<<>>, _meta, parts}) when is_list(parts) do
    # For now, just handle simple strings and skip template literals
    # TODO: Properly implement template literals
    case extract_simple_string(parts) do
      {:ok, str} ->
        J.literal(str)

      :error ->
        # Has interpolation - for now, just return a concatenation
        build_string_concatenation(parts)
    end
  end

  # Assignment operator: var = value
  def translate({:=, _meta, [left, right]}) do
    # Translate the right side first
    js_right = translate(right)

    case left do
      # Simple variable assignment: var = value
      {var, _meta, context} when is_atom(var) and (is_nil(context) or is_atom(context)) ->
        J.assignment_expression(:"=", J.identifier(Atom.to_string(var)), js_right)

      # Tuple pattern matching: {:ok, val} = expr
      # Generate: const val = ((__match__ = expr).__tuple__ && __match__.values[0] === Symbol.for("ok")) ? __match__.values[1] : (() => { throw new Error("Match error") })()
      {:{}, _, elements} ->
        translate_pattern_assignment(elements, js_right)

      # 2-tuple pattern: {key, val} = expr
      {key, value} when not is_list(value) ->
        translate_pattern_assignment([key, value], js_right)

      _ ->
        IO.warn("Unsupported assignment pattern: #{inspect(left)}")
        J.assignment_expression(:"=", J.identifier("_"), js_right)
    end
  end

  # Binary operators
  def translate({op, _meta, [left, right]})
      when op in [:+, :-, :*, :/, :==, :!=, :<, :>, :<=, :>=, :and, :or] do
    js_op = elixir_op_to_js(op)
    J.binary_expression(js_op, translate(left), translate(right))
  end

  # Struct instantiation: %StructName{field: value}
  # IMPORTANT: This must come BEFORE the general function call pattern
  def translate({:%, _meta, [struct_module, {:%{}, _, fields}]}) do
    # Extract struct name - handle both full module path and nested modules
    struct_name = extract_struct_name(struct_module)

    # Convert fields to object properties
    field_props = Enum.map(fields, fn {key, value} ->
      key_js = if is_atom(key), do: J.literal(Atom.to_string(key)), else: translate(key)
      J.property(key_js, translate(value))
    end)

    # Generate: new StructName({field: value, ...})
    J.new_expression(
      J.identifier(struct_name),
      [J.object_expression(field_props)]
    )
  end

  # Function capture: &function/arity
  # MUST come before general patterns
  def translate({:&, _meta, [{:/, _, [{func_name, _, nil}, _arity]}]}) when is_atom(func_name) do
    # Simple function capture - just reference the function name
    # In JavaScript, this is just the function identifier
    J.identifier(Atom.to_string(func_name))
  end

  # Anonymous function definition: fn x -> x * 2 end
  # MUST come before general function call pattern
  def translate({:fn, _meta, clauses}) do
    # For now, only handle single-clause functions
    # Multi-clause anonymous functions would need pattern matching
    case clauses do
      [{:->, _arrow_meta, [params, body]}] ->
        # Translate parameters
        js_params = Enum.map(params, fn
          {name, _param_meta, nil} when is_atom(name) ->
            J.identifier(Atom.to_string(name))

          # Other patterns would need more complex handling
          other ->
            IO.warn("Unsupported anonymous function parameter pattern: #{inspect(other)}")
            J.identifier("_")
        end)

        # Translate body
        js_body = translate(body)

        # Create arrow function with expression body
        J.arrow_function_expression(js_params, [], js_body, false, true, false)

      _multi_clause ->
        IO.warn("Multi-clause anonymous functions not yet supported: #{inspect(clauses)}")
        J.literal(nil)
    end
  end

  # Case expressions: case value do pattern -> expr; ... end
  # MUST come before function call pattern
  def translate({:case, _meta, [value_expr, [do: clauses]]}) do
    # Generate an IIFE that:
    # 1. Evaluates the value expression
    # 2. Tries to match each pattern
    # 3. Returns the body of the first matching pattern
    #
    # JavaScript output:
    # (() => {
    #   const __case_value__ = value;
    #   if (match_pattern1(__case_value__)) { return body1; }
    #   if (match_pattern2(__case_value__)) { return body2; }
    #   throw new Error("No case clause matched");
    # })()

    # Translate the value expression
    js_value = translate(value_expr)

    # Create variable declaration for the case value
    case_var = "__case_value__"
    value_decl = J.variable_declaration(
      [J.variable_declarator(J.identifier(case_var), js_value)],
      :const
    )

    # Translate each clause to an if statement
    clause_stmts = Enum.map(clauses, fn {:->, _arrow_meta, [patterns, body]} ->
      # For now, handle single pattern per clause
      pattern = List.first(patterns)

      # Generate pattern matching condition and body
      {condition, bindings} = translate_pattern_match(pattern, case_var)

      # Translate the clause body
      js_body = translate(body)

      # If we have bindings, wrap the body in a block with const declarations
      body_stmt = if bindings == [] do
        J.return_statement(js_body)
      else
        binding_decls = Enum.map(bindings, fn {var_name, var_value} ->
          J.variable_declaration(
            [J.variable_declarator(J.identifier(var_name), var_value)],
            :const
          )
        end)

        J.block_statement(binding_decls ++ [J.return_statement(js_body)])
      end

      # Create if statement for this clause
      J.if_statement(condition, body_stmt, nil)
    end)

    # Add a throw statement at the end if no pattern matched
    error_throw = J.throw_statement(
      J.new_expression(
        J.identifier("Error"),
        [J.literal("No case clause matched")]
      )
    )

    # Combine all statements
    iife_body = J.block_statement([value_decl] ++ clause_stmts ++ [error_throw])
    iife_func = J.arrow_function_expression([], [], iife_body, false, false, false)

    J.call_expression(iife_func, [])
  end

  # Blocks: (expr1; expr2; expr3)
  # MUST come before function call pattern because {:__block__, meta, exprs} looks like a function call
  def translate({:__block__, _meta, exprs}) when is_list(exprs) do
    # A block in Elixir executes all expressions and returns the last one
    # In JavaScript, we can use a sequence expression or an IIFE
    # Using sequence expression (comma operator): (expr1, expr2, expr3)
    case exprs do
      [] ->
        J.literal(nil)

      [single] ->
        translate(single)

      [_first | _rest] = multiple ->
        # Create an IIFE that executes all expressions
        # (() => { expr1; expr2; return expr3; })()
        statements = multiple
        |> Enum.drop(-1)
        |> Enum.map(fn expr ->
          # Check if this is an assignment with pattern matching
          case expr do
            {:=, _, [left, _right]} when not is_tuple(left) or tuple_size(left) != 3 ->
              # Pattern matching assignment - convert to variable declaration
              js_expr = translate(expr)
              # Extract variable name from assignment
              case js_expr do
                %{type: "AssignmentExpression", left: %{name: var_name}, right: value} ->
                  J.variable_declaration(
                    [J.variable_declarator(J.identifier(var_name), value)],
                    :const
                  )
                _ ->
                  J.expression_statement(js_expr)
              end

            _ ->
              # Regular expression statement
              J.expression_statement(translate(expr))
          end
        end)

        last_expr = translate(List.last(multiple))
        return_stmt = J.return_statement(last_expr)

        iife_body = J.block_statement(statements ++ [return_stmt])
        iife_func = J.arrow_function_expression([], [], iife_body, false, false, false)

        J.call_expression(iife_func, [])
    end
  end

  # Anonymous function call: (fn x -> x * 2 end).(value)
  # Pattern: {{:., meta, [function]}, meta, [args]}
  # MUST come before remote function calls
  def translate({{:., _meta1, [func]}, _meta2, args}) when is_list(args) do
    js_func = translate(func)
    js_args = Enum.map(args, &translate/1)
    J.call_expression(js_func, js_args)
  end

  # Regular range: 1..10
  def translate({:.., _meta, [first, last]}) do
    js_first = translate(first)
    js_last = translate(last)

    J.new_expression(
      J.identifier("Range"),
      [js_first, js_last]
    )
  end

  # Stepped range: 1..10//2
  def translate({:"..//", _meta, [first, last, step]}) do
    js_first = translate(first)
    js_last = translate(last)
    js_step = translate(step)

    J.new_expression(
      J.identifier("Range"),
      [js_first, js_last, js_step]
    )
  end

  # Variable references (including compiler-generated ones)
  def translate({var, _meta, context}) when is_atom(var) and (is_nil(context) or is_atom(context)) do
    J.identifier(Atom.to_string(var))
  end

  # Function calls (local)
  def translate({func, _meta, args}) when is_atom(func) and is_list(args) do
    J.call_expression(
      J.identifier(Atom.to_string(func)),
      Enum.map(args, &translate/1)
    )
  end

  # Remote function calls: Module.function(args)
  def translate({{:., _meta1, [module, func]}, _meta2, args}) do
    case {module, func} do
      # Erlang operators - translate directly to JS operators
      {:erlang, op} when op in [:+, :-, :*, :/, :==, :!=, :<, :>, :<=, :>=, :and, :or] ->
        [left, right] = args
        js_op = elixir_op_to_js(op)
        J.binary_expression(js_op, translate(left), translate(right))

      # Duration.new!/1 - translate to new Duration({...})
      {Duration, :new!} ->
        translate_duration_new(args)

      # Duration.new!/1 with alias form
      {{:__aliases__, _, [:Duration]}, :new!} ->
        translate_duration_new(args)

      # JSON stdlib calls - translate to JSON.function(...) with ! -> _bang
      {{:__aliases__, _, [:JSON]}, _} ->
        translate_stdlib_call("JSON", func, args)
      {JSON, _} ->
        translate_stdlib_call("JSON", func, args)

      # HTTP stdlib calls - translate to HTTP.function(...)
      {{:__aliases__, _, [:HTTP]}, _} ->
        translate_stdlib_call("HTTP", func, args)
      {HTTP, _} ->
        translate_stdlib_call("HTTP", func, args)

      # Enum stdlib calls - translate to Enum.function(...)
      {{:__aliases__, _, [:Enum]}, _} ->
        translate_stdlib_call("Enum", func, args)
      {Enum, _} ->
        translate_stdlib_call("Enum", func, args)

      # String stdlib calls - translate to String.function(...)
      {{:__aliases__, _, [:String]}, _} ->
        translate_stdlib_call("String", func, args)
      {String, _} ->
        translate_stdlib_call("String", func, args)

      # Map stdlib calls - translate to Map.function(...)
      {{:__aliases__, _, [:Map]}, _} ->
        translate_stdlib_call("Map", func, args)
      {Map, _} ->
        translate_stdlib_call("Map", func, args)

      # Other remote calls
      _ ->
        module_name = module_to_string(module)
        func_name = Atom.to_string(func)

        J.call_expression(
          J.member_expression(
            J.identifier(module_name),
            J.identifier(func_name)
          ),
          Enum.map(args, &translate/1)
        )
    end
  end

  # Catch-all for unsupported expressions
  def translate(expr) do
    # For now, return null and warn for anything we don't support yet
    # In the future, this should propagate errors up to the compiler
    IO.warn(CurupiraJS.Error.format(CurupiraJS.Error.translation_error(expr)))
    J.literal(nil)
  end

  # Private helpers

  defp translate_map(pairs) do
    properties =
      Enum.map(pairs, fn {key, value} ->
        # For now, convert atom keys to strings
        key_js =
          cond do
            is_atom(key) -> J.literal(Atom.to_string(key))
            is_binary(key) -> J.literal(key)
            true -> translate(key)
          end

        J.property(key_js, translate(value))
      end)

    J.object_expression(properties)
  end

  defp translate_duration_new(args) do
    # Duration.new!(keyword_list) -> new Duration({...})
    # Args is a list containing a keyword list
    case args do
      # Empty list: Duration.new!([])
      [[]] ->
        J.new_expression(
          J.identifier("Duration"),
          [J.object_expression([])]
        )

      # Keyword list: Duration.new!(hour: 2, minute: 30)
      [keyword_list] when is_list(keyword_list) ->
        # Convert keyword list to object properties
        fields = Enum.map(keyword_list, fn {key, value} ->
          J.property(
            J.identifier(Atom.to_string(key)),
            translate(value)
          )
        end)

        J.new_expression(
          J.identifier("Duration"),
          [J.object_expression(fields)]
        )

      # Fallback
      _ ->
        IO.warn("Unexpected Duration.new! arguments: #{inspect(args)}")
        J.new_expression(
          J.identifier("Duration"),
          [J.object_expression([])]
        )
    end
  end

  defp translate_stdlib_call(module_name, func, args) do
    # Stdlib calls (Enum, String, Map, JSON, HTTP) - translate to module.function(...)
    # These are imported from the runtime library
    # Convert ! to _bang for JavaScript compatibility (encode! -> encode_bang)
    func_name =
      func
      |> Atom.to_string()
      |> String.replace("!", "_bang")

    call_expr = J.call_expression(
      J.member_expression(
        J.identifier(module_name),
        J.identifier(func_name)
      ),
      Enum.map(args, &translate/1)
    )

    # HTTP calls are async and need await
    if module_name == "HTTP" do
      J.await_expression(call_expr)
    else
      call_expr
    end
  end

  defp extract_simple_string(parts) do
    case Enum.all?(parts, &is_binary/1) do
      true ->
        # Simple string, no interpolation
        {:ok, IO.iodata_to_binary(parts)}

      false ->
        # Has interpolation
        :error
    end
  end

  defp build_string_concatenation(parts) do
    # Build string concatenation using + operator
    # parts: [{:"::", meta, [content, {:binary, ...}]}, ...]
    segments =
      Enum.map(parts, fn
        {:"::", _, [content, {:binary, _, _}]} ->
          case content do
            str when is_binary(str) ->
              J.literal(str)

            # Call to String.Chars.to_string
            {{:., _, [String.Chars, :to_string]}, _, [expr]} ->
              translate(expr)

            other ->
              translate(other)
          end

        part when is_binary(part) ->
          J.literal(part)

        other ->
          translate(other)
      end)

    # Chain with + operators
    case segments do
      [] ->
        J.literal("")

      [single] ->
        single

      [first | rest] ->
        Enum.reduce(rest, first, fn segment, acc ->
          J.binary_expression(:+, acc, segment)
        end)
    end
  end

  defp elixir_op_to_js(:+), do: :+
  defp elixir_op_to_js(:-), do: :-
  defp elixir_op_to_js(:*), do: :*
  defp elixir_op_to_js(:/), do: :/
  defp elixir_op_to_js(:==), do: :===
  defp elixir_op_to_js(:!=), do: :!==
  defp elixir_op_to_js(:<), do: :<
  defp elixir_op_to_js(:>), do: :>
  defp elixir_op_to_js(:<=), do: :<=
  defp elixir_op_to_js(:>=), do: :>=
  defp elixir_op_to_js(:and), do: :&&
  defp elixir_op_to_js(:or), do: :||

  defp module_to_string({:__aliases__, _meta, parts}) do
    Enum.map_join(parts, ".", &Atom.to_string/1)
  end

  defp module_to_string(module) when is_atom(module) do
    Atom.to_string(module)
  end

  defp extract_struct_name(module) when is_atom(module) do
    # Get the last part of the module name (e.g., Fixtures.Structs.User -> User)
    module
    |> Atom.to_string()
    |> String.split(".")
    |> List.last()
  end

  defp extract_struct_name({:__aliases__, _meta, parts}) do
    # For aliased modules, use the last part
    parts
    |> List.last()
    |> Atom.to_string()
  end

  # Pattern matching helper - generates condition and variable bindings
  # Returns {condition_ast, [{var_name, value_ast}]}

  # Match any value with underscore
  defp translate_pattern_match({:_, _, _}, _case_var) do
    # Always matches
    {J.literal(true), []}
  end

  # Match variable (binds the value)
  defp translate_pattern_match({var_name, _, nil}, case_var) when is_atom(var_name) do
    # Always matches and binds the variable
    {J.literal(true), [{Atom.to_string(var_name), J.identifier(case_var)}]}
  end

  # Match literal values
  defp translate_pattern_match(literal, case_var) when is_binary(literal) or is_number(literal) or is_boolean(literal) or is_nil(literal) do
    # Check for strict equality
    condition = J.binary_expression(
      :===,
      J.identifier(case_var),
      translate(literal)
    )
    {condition, []}
  end

  # Match atoms
  defp translate_pattern_match(atom, case_var) when is_atom(atom) do
    # Check for equality with Symbol.for("atom")
    condition = J.binary_expression(
      :===,
      J.identifier(case_var),
      translate(atom)
    )
    {condition, []}
  end

  # Match tuples: {:ok, value} or {:error, reason}
  defp translate_pattern_match({:{}, _, elements}, case_var) do
    translate_tuple_pattern(elements, case_var)
  end

  # Match 2-tuples (special syntax): {key, value}
  defp translate_pattern_match({key, value}, case_var) when not is_list(value) do
    translate_tuple_pattern([key, value], case_var)
  end

  # Match lists
  defp translate_pattern_match(list, case_var) when is_list(list) do
    # TODO: Implement list pattern matching
    # For now, just check if it's an array
    {J.call_expression(
      J.member_expression(J.identifier("Array"), J.identifier("isArray")),
      [J.identifier(case_var)]
    ), []}
  end

  # Fallback for unknown patterns
  defp translate_pattern_match(pattern, _case_var) do
    IO.warn("Unsupported pattern in case: #{inspect(pattern)}")
    {J.literal(false), []}
  end

  # Helper for tuple pattern matching
  defp translate_tuple_pattern(elements, case_var) do
    # Generate conditions and bindings for each element
    {conditions, all_bindings} = elements
    |> Enum.with_index()
    |> Enum.map(fn {pattern, index} ->
      # Access tuple element: __case_value__.values[index]
      element_access = J.member_expression(
        J.member_expression(J.identifier(case_var), J.identifier("values")),
        J.literal(index),
        true
      )

      case pattern do
        # Underscore - ignore this element
        {:_, _, _} ->
          {nil, []}

        # Variable binding
        {var_name, _, nil} when is_atom(var_name) ->
          # No condition needed, just bind the variable
          {nil, [{Atom.to_string(var_name), element_access}]}

        # Literal value
        literal when is_binary(literal) or is_number(literal) or is_boolean(literal) or is_nil(literal) ->
          condition = J.binary_expression(:===, element_access, translate(literal))
          {condition, []}

        # Atom
        atom when is_atom(atom) ->
          condition = J.binary_expression(:===, element_access, translate(atom))
          {condition, []}

        # Nested pattern
        _ ->
          # Create a temporary variable for nested pattern matching
          temp_var = "__nested_#{index}__"
          {nested_condition, nested_bindings} = translate_pattern_match(pattern, temp_var)

          # Add temp variable binding
          bindings_with_temp = [{temp_var, element_access}] ++ nested_bindings

          {nested_condition, bindings_with_temp}
      end
    end)
    |> Enum.unzip()

    # Filter out nil conditions
    conditions = Enum.reject(conditions, &is_nil/1)

    # Flatten bindings
    bindings = List.flatten(all_bindings)

    # Check that it's a tuple and has the right length
    is_tuple_check = J.binary_expression(
      :===,
      J.member_expression(J.identifier(case_var), J.identifier("__tuple__")),
      J.literal(true)
    )

    length_check = J.binary_expression(
      :===,
      J.member_expression(
        J.member_expression(J.identifier(case_var), J.identifier("values")),
        J.identifier("length")
      ),
      J.literal(length(elements))
    )

    # Combine all conditions with &&
    all_conditions = [is_tuple_check, length_check] ++ conditions

    final_condition = Enum.reduce(all_conditions, fn cond, acc ->
      J.binary_expression(:&&, acc, cond)
    end)

    {final_condition, bindings}
  end

  # Helper for pattern matching in assignments
  # {:ok, val} = expr  ->  const val = (__match__ => __match__.__tuple__ && __match__.values[0] === Symbol.for("ok") ? __match__.values[1] : throw new Error("Match error"))(expr)
  defp translate_pattern_assignment(elements, js_right) do
    # Generate pattern matching code
    {condition, bindings} = translate_tuple_pattern(elements, "__match__")

    # Extract variable assignments from bindings
    var_names = Enum.map(bindings, fn {var_name, _} -> var_name end)
    |> Enum.reject(fn name -> String.starts_with?(name, "__") end)

    if length(var_names) == 1 do
      # Single variable: {:ok, val} = expr
      # Generate: const val = ((__match__) => { if (condition) return __match__.values[1]; throw new Error("Match error"); })(expr)
      [var_name] = var_names
      binding = Enum.find(bindings, fn {name, _} -> name == var_name end)
      {^var_name, value_access} = binding

      # Create IIFE: ((__match__) => { if (condition) return value; throw error; })(expr)
      iife_param = J.identifier("__match__")

      # if (condition) return value;
      return_stmt = J.return_statement(value_access)
      if_stmt = J.if_statement(condition, return_stmt, nil)

      # throw new Error("Match error")
      throw_stmt = J.throw_statement(
        J.new_expression(J.identifier("Error"), [J.literal("Match error")])
      )

      iife_body = J.block_statement([if_stmt, throw_stmt])
      iife_func = J.arrow_function_expression([iife_param], [], iife_body, false, false, false)

      # Call IIFE with the right-side expression
      iife_call = J.call_expression(iife_func, [js_right])

      # Assign to the variable
      J.assignment_expression(:"=", J.identifier(var_name), iife_call)
    else
      # Multiple variables - would need more complex destructuring
      IO.warn("Pattern assignment with multiple variables not yet fully supported")
      J.assignment_expression(:"=", J.identifier("_"), js_right)
    end
  end
end
