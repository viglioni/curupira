defmodule CurupiraDemo do
  @moduledoc """
  Main entry point for CurupiraDemo application.

  This module uses CurupiraJS to compile Elixir to JavaScript,
  and CurupiraWeb for DOM manipulation.
  """

  alias CurupiraWeb.DOM

  @doc """
  Application entry point.
  Called when the JavaScript bundle loads.
  """
  @spec main() :: :ok
  def main do
    IO.puts("Starting CurupiraDemo....") # this console.logs!

    DOM.get_by_id("CurupiraDemo")
    |> IO.puts()
  end

  defp setup_app do
    
  end
end
