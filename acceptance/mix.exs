defmodule Acceptance.MixProject do
  use Mix.Project

  def project do
    [
      app: :acceptance,
      version: "0.1.0",
      elixir: "~> 1.20",
      elixirc_paths: ["test/support"],
      deps: [
        {:wallaby, "~> 0.30", runtime: false},
        {:bandit, "~> 1.6"},
        {:websock_adapter, "~> 0.5"},
        {:anubis_mcp, "~> 2.2.0"}
      ]
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end
end
