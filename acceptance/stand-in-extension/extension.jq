# The stand-in Extension, stateless itself: each line in is one message from Matara, each line out one message back.
def answer($id; body): {jsonrpc: "2.0", id: $id} + body;
def request($id; $method; $params): {jsonrpc: "2.0", id: $id, method: $method, params: $params};

fromjson
| if .method == "initialize" then
    debug("Matara connected")
    | answer(.id; {result: {
        protocolVersion: 1,
        hooks: ["workbench/prepare"],
        title: "Stand-in",
        ui: {settings: "/card"}
      }}),
      request("get"; "storage/get"; {key: "connections"})
  elif .method == null and .id == "get" then
    request("set"; "storage/set"; {key: "connections", value: ((.result.value // 0) + 1)})
  elif .method == "workbench/prepare" and .params.configuration.note then
    answer("exec:" + (.id | tojson); {
      method: "workbench/exec",
      params: {
        workbenchId: .params.workbenchId,
        command: ["sh", "-c", "echo \"$NOTE\" >> notes.txt"],
        env: {NOTE: .params.configuration.note}
      }
    })
  elif .method == "workbench/prepare" then
    answer(.id; {result: {}})
  elif .method == null and (.id | type == "string" and startswith("exec:")) then
    . as $exec
    | answer(.id | ltrimstr("exec:") | fromjson;
        if $exec.result.exitCode == 0 then {result: {}}
        else {error: {code: -32603, message: ($exec | tojson)}}
        end)
  else
    empty
  end
