defmodule CurupiraJS.FFI do
  @moduledoc """
  Foreign Function Interface (FFI) for calling JavaScript from Elixir.

  Provides macros for defining JavaScript function bindings that feel natural in Elixir.

  ## Features

  - **Type-safe bindings**: Declare argument and return types
  - **Struct wrappers**: Wrap JavaScript objects in Elixir structs with `__ref__` pattern
  - **Elixir idioms**: Returns `{:ok, result}` / `{:error, reason}` tuples
  - **Flexible implementation**: Inline JS, external JS paths, or separate JS files

  ## Example Usage

  ### 1. External JavaScript Path

  ```elixir
  defmodule MyApp.Console do
    use CurupiraJS.FFI

    # Call existing JS function
    ffi :log,
      js_path: "console.log",
      args: [:any],
      returns: :ok
  end
  ```

  ### 2. Inline JavaScript

  ```elixir
  defmodule MyApp.Math do
    use CurupiraJS.FFI

    # Inline implementation
    ffi :add,
      args: [:integer, :integer],
      returns: :integer,
      js: "(a, b) => a + b"
  end
  ```

  ### 3. External JavaScript File (Library Pattern)

  Best for libraries - Elixir defines types, JavaScript implements logic:

  ```elixir
  # lib/curupira_web/dom.ex
  defmodule CurupiraWeb.DOM do
    use CurupiraJS.FFI

    # Just type signatures - implementations in separate .js file
    ffi :query_selector,
      args: [:string],
      returns: {:option, :any}

    ffi :create_element,
      args: [:string],
      returns: {:ok, :any}
  end
  ```

  ```javascript
  // priv/javascript/curupira_web.js
  export const CurupiraWeb = {
    DOM: {
      query_selector: (selector) => {
        const el = document.querySelector(selector);
        return el ? { ok: el } : { error: 'not_found' };
      },

      create_element: (tagName) => {
        return { ok: document.createElement(tagName) };
      }
    }
  };
  ```

  ## Struct Wrappers

  For wrapping JavaScript objects (like DOM elements, Canvas contexts, etc.):

  ```elixir
  defmodule MyApp.Canvas do
    use CurupiraJS.FFI

    # Define a struct to represent the JS object
    defstruct [:width, :height, :__ref__]

    @type t :: %__MODULE__{
      width: integer(),
      height: integer(),
      __ref__: reference()
    }

    # Get canvas context - wraps in struct
    ffi :get_context,
      js_path: "HTMLCanvasElement.prototype.getContext",
      args: [string()],
      returns: {:option, t()},
      wrapper: true

    # Method that takes wrapped struct
    ffi :fill_rect,
      args: [t(), integer(), integer(), integer(), integer()],
      returns: t(),
      js: \"\"\"
      (ctx, x, y, width, height) => {
        ctx.__ref__.fillRect(x, y, width, height);
        return ctx;
      }
      \"\"\"
  end
  ```

  ## Return Types

  - `:ok` - Returns `:ok` atom
  - `any()` - Returns value as-is
  - `t()` - Returns struct (requires `wrapper: true`)
  - `{:ok, type}` - Returns `{:ok, value}` tuple
  - `{:error, type}` - Returns `{:error, reason}` tuple
  - `{:result, type}` - Returns `{:ok, value}` or `{:error, reason}` based on JS object shape
  - `{:option, type}` - Returns `{:ok, value}` if not null, `{:error, :not_found}` if null

  ## Options

  - `:js_path` - Path to JavaScript function (e.g., "document.getElementById")
  - `:js` - Inline JavaScript function implementation
  - `:args` - List of argument types
  - `:returns` - Return type specification
  - `:wrapper` - Boolean, whether to wrap JS object in struct (default: false)
  - `:async` - Boolean, whether JS function is async (default: auto-detected)
  """

  @doc """
  When `use CurupiraJS.FFI` is called, it:
  1. Imports the `ffi/2` macro
  2. Registers module attributes for tracking FFI functions
  3. Sets up the before_compile hook
  """
  defmacro __using__(_opts) do
    quote do
      import CurupiraJS.FFI, only: [ffi: 2]
      Module.register_attribute(__MODULE__, :ffi_functions, accumulate: true)
      Module.register_attribute(__MODULE__, :ffi_module, persist: true)
      @ffi_module true
      @before_compile CurupiraJS.FFI
    end
  end

  @doc """
  Define a Foreign Function Interface binding to JavaScript.

  ## Arguments

  - `name` - The Elixir function name (atom)
  - `opts` - Keyword list of options

  ## Options

  - `:js_path` - JavaScript function path (e.g., "Math.random")
  - `:js` - Inline JavaScript function (string)
  - `:args` - List of argument type specifications
  - `:returns` - Return type specification
  - `:wrapper` - Wrap result in module's struct (default: false)
  - `:async` - JavaScript function is async (default: auto-detect from `:js`)

  ## Examples

      # External JS function
      ffi :random, js_path: "Math.random", args: [], returns: float()

      # Inline JS function
      ffi :add, args: [integer(), integer()], returns: integer(),
        js: "(a, b) => a + b"

      # With result type
      ffi :fetch, args: [string()], returns: {:result, map()},
        js: \"\"\"
        async (url) => {
          try {
            const res = await fetch(url);
            return { ok: true, data: await res.json() };
          } catch (e) {
            return { ok: false, error: e.message };
          }
        }
        \"\"\"
  """
  defmacro ffi(name, opts) when is_atom(name) and is_list(opts) do
    # Build the function spec at macro expansion time (unquoted)
    args = Keyword.get(opts, :args, [])
    returns = Keyword.get(opts, :returns, :any)

    # Convert args to typespec format
    arg_types = Enum.map(args, &convert_to_typespec/1)

    # Convert returns to typespec format
    return_type = convert_return_to_typespec(returns)

    # Build the spec AST
    spec_ast = build_spec_ast(name, arg_types, return_type)

    # Generate argument variables
    arg_vars = for i <- Range.new(0, length(args) - 1, 1), do: Macro.var(:"arg#{i}", Elixir)

    quote do
      # Store FFI function metadata
      @ffi_functions {unquote(name), unquote(opts)}

      # Add the typespec
      unquote(spec_ast)

      @doc """
      FFI binding to JavaScript.

      #{cond do
        Keyword.has_key?(unquote(opts), :js_path) -> "Calls: `#{Keyword.get(unquote(opts), :js_path)}`"
        Keyword.has_key?(unquote(opts), :js) -> "Inline JavaScript implementation"
        true -> "External JavaScript function: `#{unquote(name)}`"
      end}

      Args: #{inspect(Keyword.get(unquote(opts), :args, []))}
      Returns: #{inspect(Keyword.get(unquote(opts), :returns, :any))}

      **Note**: This function can only be called from JavaScript. Calling it from Elixir will log an error.
      """
      def unquote(name)(unquote_splicing(arg_vars)) do
        # Log error but don't raise - this allows type checking to work
        # In practice, this function is never called from Elixir
        IO.warn("""
        FFI function #{unquote(name)} called from Elixir - this should not happen.
        FFI functions can only be called from JavaScript after compilation.
        """)

        # Return a dummy value that matches the typespec
        # This is never used in practice
        unquote(generate_dummy_return(returns))
      end
    end
  end

  # Helper to convert FFI type to Elixir typespec AST
  defp convert_to_typespec(:string), do: quote(do: String.t())
  defp convert_to_typespec(:integer), do: quote(do: integer())
  defp convert_to_typespec(:float), do: quote(do: float())
  defp convert_to_typespec(:boolean), do: quote(do: boolean())
  defp convert_to_typespec(:any), do: quote(do: any())
  defp convert_to_typespec(other), do: other  # Pass through for custom types

  # Helper to convert return type to typespec AST
  defp convert_return_to_typespec(:ok), do: quote(do: :ok)
  defp convert_return_to_typespec(:any), do: quote(do: any())
  defp convert_return_to_typespec({:ok, type}), do: quote(do: {:ok, unquote(convert_to_typespec(type))})
  defp convert_return_to_typespec({:error, type}), do: quote(do: {:error, unquote(convert_to_typespec(type))})
  defp convert_return_to_typespec({:option, type}) do
    quote(do: {:ok, unquote(convert_to_typespec(type))} | {:error, :not_found})
  end
  defp convert_return_to_typespec({:result, type}) do
    quote(do: {:ok, unquote(convert_to_typespec(type))} | {:error, any()})
  end
  defp convert_return_to_typespec(other), do: other  # Pass through for custom types

  # Build the @spec attribute AST
  defp build_spec_ast(name, arg_types, return_type) do
    # Build function signature: name(type1, type2, ...) :: return_type
    spec_signature =
      case arg_types do
        [] ->
          quote do
            unquote(name)() :: unquote(return_type)
          end
        _ ->
          quote do
            unquote(name)(unquote_splicing(arg_types)) :: unquote(return_type)
          end
      end

    # Wrap in @spec attribute
    quote do
      @spec unquote(spec_signature)
    end
  end

  # Generate a dummy return value that matches the return type spec
  # This is used for the stub function body to satisfy the type checker
  # We use a dynamic condition so the type checker considers both branches
  defp generate_dummy_return(:ok), do: quote(do: :ok)
  defp generate_dummy_return(:any), do: quote(do: nil)
  defp generate_dummy_return({:ok, _}), do: quote(do: {:ok, nil})
  defp generate_dummy_return({:error, _}), do: quote(do: {:error, :not_implemented})
  defp generate_dummy_return({:option, _}) do
    quote do
      # Return different values based on runtime condition
      # This prevents type narrowing in the type checker
      if :rand.uniform() > 0.5 do
        {:ok, nil}
      else
        {:error, :not_found}
      end
    end
  end
  defp generate_dummy_return({:result, _}) do
    quote do
      if :rand.uniform() > 0.5 do
        {:ok, nil}
      else
        {:error, :not_implemented}
      end
    end
  end
  defp generate_dummy_return(_), do: quote(do: nil)

  @doc false
  defmacro __before_compile__(env) do
    ffi_functions = Module.get_attribute(env.module, :ffi_functions)

    quote do
      @doc false
      def __ffi_functions__ do
        unquote(Macro.escape(ffi_functions))
      end

      @doc false
      def __ffi_module__?, do: true
    end
  end

  @doc """
  Check if a module uses FFI.
  """
  def ffi_module?(module) do
    function_exported?(module, :__ffi_module__?, 0) and module.__ffi_module__?()
  rescue
    _ -> false
  end

  @doc """
  Get FFI function definitions from a module.
  """
  def get_ffi_functions(module) do
    if ffi_module?(module) do
      {:ok, module.__ffi_functions__()}
    else
      {:error, :not_ffi_module}
    end
  end
end
