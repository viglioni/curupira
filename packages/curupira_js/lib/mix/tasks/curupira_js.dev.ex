defmodule Mix.Tasks.CurupiraJs.Dev do
  use Mix.Task

  @shortdoc "Builds Elixir bundle and starts webpack dev server"

  @moduledoc """
  Combined task that:
  1. Compiles Elixir to JavaScript (curupira_js.build)
  2. Starts webpack dev server

  ## Usage

      $ mix curupira_js.dev

  This is a convenience task for development workflow.
  """

  @impl Mix.Task
  def run(_args) do
    # Step 1: Build JavaScript bundle
    Mix.shell().info("Step 1: Compiling Elixir to JavaScript...")
    Mix.Task.run("curupira_js.build", [])

    # Step 2: Start webpack dev server
    Mix.shell().info("")
    Mix.shell().info("Step 2: Starting webpack dev server...")
    Mix.shell().info("Running: cd frontend && npm run dev")
    Mix.shell().info("")

    # Run webpack dev server
    case System.cmd("npm", ["run", "dev"], cd: "frontend", into: IO.stream()) do
      {_, 0} ->
        :ok

      {_, code} ->
        Mix.raise("Webpack dev server exited with code #{code}")
    end
  end
end
