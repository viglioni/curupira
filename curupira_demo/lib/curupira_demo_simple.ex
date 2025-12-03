defmodule CurupiraDemoSimple do
  @moduledoc """
  Simplified version to test CurupiraWeb integration
  """

  alias CurupiraWeb.DOM

  def main do
    IO.puts("Testing CurupiraWeb.DOM integration...")

    # Test DOM query
    DOM.query_selector("#app")
  end
end
