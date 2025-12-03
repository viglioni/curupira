defmodule CurupiraDemo.MixProject do
  use Mix.Project

  def project do
    [
      app: :curupira_demo,
      version: "0.1.0",
      elixir: "~> 1.17",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      compilers: Mix.compilers() ++ [:curupira_js],
      # CurupiraJS configuration
      curupira_js: [
        # Entry module. Can also be a list of modules
        input: CurupiraDemoSimple,
        output: "frontend/js/elixir_bundle.js"
      ]
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      {:curupira_js, path: "../packages/curupira_js"},
      {:curupira_web, path: "../packages/curupira_web"},
      {:mix_test_watch, "~> 1.0", only: :dev, runtime: false},
      {:file_system, "~> 1.0", only: :dev}
    ]
  end
end
