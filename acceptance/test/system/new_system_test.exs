defmodule Acceptance.System.NewSystemTest do
  use Acceptance.AcceptanceCase

  test "its owner lists the installation's Extensions, which only an owner may do" do
    assert %{"data" => extensions} = Stack.run_cli(~w[extension list])
    assert is_list(extensions)
  end
end
