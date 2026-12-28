# Betterleaks dir reports absolute paths in the temporary snapshot.
# Git reports paths relative to the repository at the indicated commit.
def repository_path:
  if $scan == "filesystem" then
    select(startswith($root)) | ltrimstr($root)
  else . end
  | select(length > 0 and length <= 4096)
  | select(test("[[:cntrl:]\\\\]|##\\[|[\u2028\u2029\u202a-\u202e\u2066-\u2069]") | not)
  | select(split("/") | all(. != "" and . != "." and . != ".."));

# Escape workflow command properties after rejecting control characters.
def property:
  gsub("%"; "%25") | gsub(":"; "%3A") | gsub(","; "%2C");

select(type == "array") | .[]
| select(type == "object")
| (.File | strings | repository_path) as $path
| (.StartLine | numbers | select(. >= 1 and . <= 2147483647 and . == floor)) as $line
| (.RuleID | strings | select(test("\\A[A-Za-z0-9._-]{1,128}\\z"))) as $rule
| (if $scan == "history" then
     .Commit | strings | select(test("\\A[0-9a-f]{40}\\z")) | " at commit " + .
   else "" end) as $revision
| "::error file=\($path | property),line=\($line)::Potential secret detected (\($rule))\($revision)."
