defmodule Acceptance.Owner do
  @moduledoc "The owner of the acceptance stack, using the `matara` command with the token the stack's target holds."

  alias Acceptance.{Matara, Stack}

  def matara(args), do: Matara.run!(["--target", Stack.target() | args])
end
