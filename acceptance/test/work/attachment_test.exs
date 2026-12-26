defmodule Acceptance.Work.AttachmentTest do
  use Acceptance.AcceptanceCase

  setup :setup_floor_folder_minimal

  @tag :tmp_dir
  test "owner attaches a file to a Work Order and downloads it from the Floor", ctx do
    %{floor_folder: folder, floor_name: name, tmp_dir: dir} = ctx
    bytes = :crypto.strong_rand_bytes(1_000_000)
    file = Path.join(dir, "drawing.bin")
    File.write!(file, bytes)

    %{"floor_id" => floor} = Stack.run_cli(~w[floor load #{folder}])

    assert %{"root_work_item" => %{"attachments" => [%{"file_sha256" => sha256}]}} =
             create_work_order(name, "say-hello", inputs: [file])

    assert Stack.download_file!(floor, sha256) == bytes
  end
end
