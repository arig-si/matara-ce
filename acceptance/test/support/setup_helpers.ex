defmodule Acceptance.SetupHelpers do
  @moduledoc "Setup callbacks that put what a test needs in its context."

  alias Acceptance.Owner

  def setup_owner(_context), do: [owner: Owner.new()]
end
