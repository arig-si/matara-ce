defmodule Acceptance.Stack do
  @moduledoc "The acceptance stack as `task acceptance:up` leaves it."

  alias Acceptance.Matara

  @name "acceptance"

  def target, do: @name

  def up? do
    File.exists?(Matara.path()) and
      match?(
        {:ok, %{"data" => %{"running" => true}}},
        Matara.run(~w[docker status --name #{@name}])
      )
  end
end
