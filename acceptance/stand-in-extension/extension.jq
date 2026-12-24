# The stand-in Extension, stateless: each line in is one message from Matara, each line out one message back.
def answer($id; body): {jsonrpc: "2.0", id: $id} + body;

fromjson
| if .method == "initialize" then
    debug("Matara connected") | answer(.id; {result: {protocolVersion: 1, hooks: ["workbench/prepare"]}})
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
