defmodule Mix.Tasks.CurupiraJs.Build do
  use Mix.Task

  @shortdoc "Builds JavaScript bundle from Elixir modules"

  @moduledoc """
  Compiles Elixir modules to JavaScript and bundles them into a single file.

  ## Configuration

  In your `mix.exs`:

      def project do
        [
          curupira_js: [
            input: [MyApp.Site, MyApp.Helper],  # Entry modules
            output: "js/elixir_bundle.js"       # Output path (default)
          ]
        ]
      end

  ## Usage

      $ mix curupira_js.build

  This will:
  1. Find all dependencies of the entry modules
  2. Compile them to JavaScript
  3. Bundle into a single file
  4. Write to the output path
  """

  alias CurupiraJS.{DependencyWalker, Compiler, Bundler}

  @impl Mix.Task
  def run(_args) do
    # Ensure the project is compiled first
    Mix.Task.run("compile", [])

    # Get configuration
    config = Mix.Project.config()[:curupira_js] || []

    entry_modules = config[:input] |> List.wrap()
    output_path = Keyword.get(config, :output, "js/elixir_bundle.js")

    if entry_modules == [] do
      Mix.raise("""
      No entry modules configured!

      Add to your mix.exs:

        def project do
          [
            curupira_js: [
              input: [MyApp.Site],
              output: "js/elixir_bundle.js"
            ]
          ]
        end
      """)
    end

    Mix.shell().info("Building JavaScript bundle...")
    Mix.shell().info("Entry modules: #{inspect(entry_modules)}")

    # Step 1: Walk dependency tree
    Mix.shell().info("Walking dependency tree...")

    case DependencyWalker.walk(entry_modules) do
      {:ok, all_modules} ->
        module_count = MapSet.size(all_modules)
        Mix.shell().info("Found #{module_count} module(s) to compile")

        # Step 2: Compile all modules
        Mix.shell().info("Compiling modules...")

        modules_list = MapSet.to_list(all_modules)

        case Compiler.compile(modules_list, source_maps: false) do
          {:ok, %{output_files: files}} ->
            # Extract module code
            modules_with_code = Enum.map(files, fn %{path: path, content: js_code} ->
              # Extract module name from path: "path/Elixir.Module.Name.js" -> Module.Name
              module_name =
                path
                |> Path.basename(".js")
                |> String.replace_prefix("Elixir.", "")
                |> String.to_atom()

              {module_name, js_code}
            end)

            # Step 3: Bundle
            Mix.shell().info("Bundling modules...")

            {:ok, bundled_code} = Bundler.bundle(modules_with_code)

            # Step 4: Write to file
            Mix.shell().info("Writing bundle to #{output_path}...")

            # Ensure directory exists
            output_path |> Path.dirname() |> File.mkdir_p!()

            File.write!(output_path, bundled_code)

            # Step 5: Copy runtime library
            copy_runtime_library(output_path)

            Mix.shell().info([:green, "✓ Bundle created: #{output_path}"])
            Mix.shell().info("  Modules: #{module_count}")
            Mix.shell().info("  Size: #{byte_size(bundled_code)} bytes")

          {:error, error} ->
            Mix.raise("Compilation failed: #{inspect(error)}")
        end

      {:error, reason} ->
        Mix.raise("Dependency walking failed: #{inspect(reason)}")
    end
  end

  # Copy runtime library files to output directory
  defp copy_runtime_library(output_path) do
    # Get destination directory (lib/ next to the output bundle)
    dest_dir = output_path |> Path.dirname() |> Path.join("lib")

    # Create destination directory
    File.mkdir_p!(dest_dir)

    # Copy curupira_js runtime library
    copy_js_files(Application.app_dir(:curupira_js, "priv/javascript/lib"), dest_dir)

    # Copy curupira_web library if it's a dependency
    if Code.ensure_loaded?(CurupiraWeb) do
      # For local path dependencies, find the actual source directory
      curupira_web_js = case Mix.Project.deps_paths()[:curupira_web] do
        nil ->
          # Hex dependency - use _build
          Path.join(:code.lib_dir(:curupira_web), "js")

        path ->
          # Local path dependency - use source directory
          Path.join(path, "js")
      end

      if File.exists?(curupira_web_js) do
        copy_js_files(curupira_web_js, dest_dir)
      end
    end

    Mix.shell().info("  Runtime library: #{dest_dir}")
  end

  defp copy_js_files(source_dir, dest_dir) do
    if File.exists?(source_dir) do
      source_dir
      |> File.ls!()
      |> Enum.filter(&String.ends_with?(&1, ".js"))
      |> Enum.each(fn file ->
        source_file = Path.join(source_dir, file)
        dest_file = Path.join(dest_dir, file)
        File.cp!(source_file, dest_file)
      end)
    end
  end
end
