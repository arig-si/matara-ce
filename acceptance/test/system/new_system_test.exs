defmodule Acceptance.System.NewSystemTest do
  use ExUnit.Case, async: true

  alias Acceptance.Owner

  test "its owner lists the installation's Extensions, which only an owner may do" do
    assert %{"data" => extensions} = Owner.matara(~w[extension list])
    assert is_list(extensions)
  end
end
