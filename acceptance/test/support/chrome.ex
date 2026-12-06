defmodule Acceptance.Chrome do
  @moduledoc "The Chrome and chromedriver the browser tests need, which the machine provides."

  @chrome_commands ~w[google-chrome google-chrome-stable chromium chromium-browser]
  @chrome_app "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

  @doc "Prints the versions of Chrome and chromedriver, or says what is missing and stops."
  def announce! do
    chrome = find_chrome()
    chromedriver = System.find_executable("chromedriver")

    missing =
      [{chrome, "Chrome"}, {chromedriver, "chromedriver"}]
      |> Enum.filter(&(elem(&1, 0) == nil))
      |> Enum.map(&elem(&1, 1))

    if missing != [] do
      IO.puts(:stderr, "The browser tests need #{Enum.join(missing, " and ")} on this machine.")
      System.halt(1)
    end

    IO.puts("Browser: #{version(chrome)}, #{version(chromedriver)}")
  end

  defp find_chrome do
    Enum.find_value(@chrome_commands, &System.find_executable/1) ||
      if File.exists?(@chrome_app), do: @chrome_app
  end

  defp version(command) do
    {output, 0} = System.cmd(command, ["--version"])
    String.trim(output)
  end
end
