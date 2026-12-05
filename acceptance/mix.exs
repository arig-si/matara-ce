defmodule Acceptance.MixProject do
  use Mix.Project

  def project do
    [
      app: :acceptance,
      version: "0.1.0",
      elixir: "~> 1.20",
      elixirc_paths: ["test/support"]
    ]
  end
end
