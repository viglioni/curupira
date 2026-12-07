defmodule Mix.Tasks do
  defmodule __MODULE__.Watch.Compile do
    use Mix.Task
    require Logger

    @shortdoc "Watch files and compile on change"
    def run(_) do
      # Start file_system watcher
      Application.ensure_all_started(:file_system)

      # Get port from config
      port = Application.get_env(:curupira_demo, :port, 5050)

      # Start webpack dev server
      spawn(fn ->
        System.cmd("npm", ["run", "dev"],
          cd: "frontend",
          env: [{"PORT", to_string(port)}],
          into: IO.stream(:stdio, :line))
      end)

      # Start file watcher for Elixir files
      {:ok, pid} = FileSystem.start_link(dirs: ["lib/"])
      FileSystem.subscribe(pid)

      Logger.info("Watching Elixir files in lib/...")
      Logger.info("Frontend dev server starting on port #{port}...")

      # Initial build
      Mix.Task.run("curupira_js.build")

      # Watch loop
      watch_loop()
    end

    defp watch_loop do
      receive do
        {:file_event, _pid, {path, events}} ->
          # Filter out Emacs/editor temp files and only process real .ex/.exs files
          basename = Path.basename(path)
          is_real_file = (String.ends_with?(path, ".ex") or String.ends_with?(path, ".exs")) and
                        not String.starts_with?(basename, ".#") and
                        not String.starts_with?(basename, "#") and
                        not String.ends_with?(basename, "~")

          if is_real_file and (:modified in events or :inodemetamod in events) do
            Logger.info("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
            Logger.info("📝 File changed: #{path}")
            Logger.info("🔧 Events: #{inspect(events)}")
            Logger.info("🔄 Rebuilding...")

            # Small delay to ensure file is fully written
            Process.sleep(100)

            # Recompile Elixir
            Mix.Task.rerun("compile")

            # Rebuild CurupiraJS bundle
            Mix.Task.rerun("curupira_js.build")

            Logger.info("✓ Build complete")
            Logger.info("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
          end

          watch_loop()

        msg ->
          Logger.debug("Received: #{inspect(msg)}")
          watch_loop()
      end
    end
  end

  defmodule __MODULE__.Port.Kill do
    use Mix.Task
    require Logger

    @shortdoc "Kill process using port from config, defaulting to 5050"
    def run(_) do
      port_number = Application.get_env(:curupira_demo, :port, 5050)
      Logger.info("Finding process using port #{port_number}...")

      with {output, 0} <- System.cmd("sh", ["-c", "lsof -ti :#{port_number}"]),
           pid <- String.trim(output),
           _ <- Logger.info("Killing process #{pid}..."),
           {_, 0} <- System.cmd("kill", ["-9", pid]),
           _ <- Logger.info("Process killed.") do
        :ok
      else
        {_error, 1} ->
          Logger.info("No process found in port #{port_number}.")
          :ok

        {error, code} ->
          Logger.error("Command failed with code #{code}: #{error}")

          :error
      end
    end
  end
end
