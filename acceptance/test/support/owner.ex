defmodule Acceptance.Owner do
  @moduledoc "The owner of the acceptance stack, using the `matara` command with the token the stack's target holds."

  alias Acceptance.Stack

  @unset Enum.map(~w[MATARA_URL MATARA_TOKEN MATARA_TARGET], &{&1, nil})

  def matara(args) do
    case System.cmd(Stack.cli(), ["--target", Stack.target(), "--output", "json" | args],
           env: @unset
         ) do
      {output, 0} -> JSON.decode!(output)
      {_, status} -> raise "matara #{Enum.join(args, " ")} exited with status #{status}"
    end
  end
end
