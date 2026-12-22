# Signs Claude Code in with a long-lived token of your subscription. Sourced by scripts/stack/login.sh.
command -v claude >/dev/null || die "claude is not on PATH"

echo "==> claude setup-token: sign in, then copy the token it prints"
claude setup-token

read -rsp "Paste the token here (it stays hidden) and press Enter: " token
echo
token=${token//[[:space:]]/}
[[ $token == sk-ant-* ]] || die "that is not a Claude token: it starts with sk-ant-. Nothing was saved."

file=$SECRETS/harnesses/claude-code.env
echo "CLAUDE_CODE_OAUTH_TOKEN=$token" | write_private "$file"
echo "saved in $file; it is used from the next agent that starts"
