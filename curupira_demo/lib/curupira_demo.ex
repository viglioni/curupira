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
    IO.puts("Starting CurupiraDemo! yayy")

    case DOM.get_element_by_id("CurupiraDemo") do
      {:ok, element} ->
        element
        |> DOM.update(
          inner_html: "<h1>Hello from Curupira!</h1><p>Click me!</p>",
          on_click: fn _event -> IO.puts("Element clicked!") end,
          class: "container",
          style: %{"padding" => "20px", "cursor" => "pointer"}
        )
        |> IO.inspect()

      {:error, :not_found} ->
        IO.puts("Element not found!")
    end
    :ok
  end
end
