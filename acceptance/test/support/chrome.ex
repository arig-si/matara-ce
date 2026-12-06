defmodule Acceptance.Chrome do
  @moduledoc """
  The Chrome and chromedriver the browser tests use.

  Those that `task acceptance:install_browser` put in `~/.cache/chrome-for-testing` win over the machine's own.
  """

  @cache Path.join([System.user_home!(), ".cache", "chrome-for-testing"])
  @chrome_commands ~w[google-chrome google-chrome-stable chromium chromium-browser]
  @chrome_app "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

  @doc "Points Wallaby at them and prints their versions, or says what is missing and stops."
  def configure! do
    chrome =
      installed(["chrome/*/chrome-*/chrome", "chrome/*/chrome-*/*.app/Contents/MacOS/*"]) ||
        machine_chrome()

    chromedriver =
      installed(["chromedriver/*/chromedriver-*/chromedriver"]) ||
        System.find_executable("chromedriver")

    missing = for {nil, name} <- [{chrome, "Chrome"}, {chromedriver, "chromedriver"}], do: name

    if missing != [] do
      IO.puts(
        :stderr,
        "The browser tests need #{Enum.join(missing, " and ")}. `task acceptance:install_browser` installs both."
      )

      System.halt(1)
    end

    IO.puts("Browser: #{version(chrome)}, #{version(chromedriver)}")

    Application.put_env(:wallaby, :chromedriver,
      path: chromedriver,
      binary: chrome,
      headless: System.get_env("ACCEPTANCE_HEADFUL") == nil
    )
  end

  defp installed(patterns) do
    patterns
    |> Enum.flat_map(&Path.wildcard(Path.join(@cache, &1)))
    |> Enum.max(fn -> nil end)
  end

  defp machine_chrome do
    Enum.find_value(@chrome_commands, &System.find_executable/1) ||
      if File.exists?(@chrome_app), do: @chrome_app
  end

  defp version(command) do
    {output, 0} = System.cmd(command, ["--version"])
    String.trim(output)
  end
end
