local M = {}

local build_dir = vim.fn.stdpath("cache") .. "/run"

---@type snacks.win?
local runner_term

local check_script = [=[
set -u
cwd="$1"; shift
compile_n="$1"; shift
compile_cmd=()
for ((i = 0; i < compile_n; i++)); do
  compile_cmd+=("$1"); shift
done
run_cmd=("$@")

red=$'\033[1;31m'
green=$'\033[1;32m'
yellow=$'\033[1;33m'
reset=$'\033[0m'

warn_file=$(mktemp)
out=$(mktemp)
err=$(mktemp)
norm_out=$(mktemp)
norm_exp=$(mktemp)
trap 'rm -f "$warn_file" "$out" "$err" "$norm_out" "$norm_exp"' EXIT

cd "$cwd" || exit 1

if ((compile_n > 0)); then
  if ! "${compile_cmd[@]}" 2>"$warn_file"; then
    printf '%sCOMPILE ERROR%s\n\n' "$red" "$reset"
    cat "$warn_file"
    exit 1
  fi
fi

start_ns=$(date +%s%N)
if [[ -f "$cwd/input.txt" ]]; then
  timeout 5 "${run_cmd[@]}" <"$cwd/input.txt" >"$out" 2>"$err"
  rc=$?
else
  timeout 5 "${run_cmd[@]}" </dev/null >"$out" 2>"$err"
  rc=$?
fi
end_ns=$(date +%s%N)
elapsed_ms=$(( (end_ns - start_ns) / 1000000 ))

normalize() {
  sed -e 's/\r$//' -e 's/[[:space:]]*$//' "$1" | awk '
    NF { found = 1 }
    found { lines[++n] = $0; if (NF) last = n }
    END { for (i = 1; i <= last; i++) print lines[i] }
  '
}

if ((rc == 124)); then
  printf '%sTIME LIMIT (5s)%s  %d ms\n' "$red" "$reset" "$elapsed_ms"
elif ((rc != 0)); then
  printf '%sRUNTIME ERROR (code %d)%s  %d ms\n\n' "$red" "$rc" "$reset" "$elapsed_ms"
  cat "$out"
else
  has_expected=0
  if [[ -f "$cwd/expected.txt" ]]; then
    normalize "$cwd/expected.txt" >"$norm_exp"
    [[ -s "$norm_exp" ]] && has_expected=1
  fi

  if ((has_expected)); then
    normalize "$out" >"$norm_out"
    if cmp -s "$norm_out" "$norm_exp"; then
      printf '%sPASS%s  %d ms\n\n' "$green" "$reset" "$elapsed_ms"
      cat "$out"
    else
      printf '%sWRONG ANSWER%s  %d ms\n\n' "$red" "$reset" "$elapsed_ms"
      diff -u --label expected --label got "$norm_exp" "$norm_out" || true
    fi
  else
    printf '%sDONE%s  %d ms\n\n' "$green" "$reset" "$elapsed_ms"
    cat "$out"
  fi
fi

if [[ -s "$err" ]]; then
  printf '\n%s--- stderr ---%s\n' "$yellow" "$reset"
  cat "$err"
fi

if [[ -s "$warn_file" ]]; then
  printf '\n%s--- warnings ---%s\n' "$yellow" "$reset"
  cat "$warn_file"
fi
]=]

local run_script = [=[
set -u
cwd="$1"; shift
compile_n="$1"; shift
compile_cmd=()
for ((i = 0; i < compile_n; i++)); do
  compile_cmd+=("$1"); shift
done
run_cmd=("$@")

cd "$cwd" || exit 1
if ((compile_n > 0)); then
  "${compile_cmd[@]}" || exit $?
fi
exec "${run_cmd[@]}"
]=]

local function build_commands(mode)
  local ft = vim.bo.filetype
  local source = vim.api.nvim_buf_get_name(0)
  if source == "" then
    return nil, nil
  end

  if ft == "python" then
    return nil, { "python3", source }
  end
  if ft == "go" then
    return nil, { "go", "run", source }
  end
  if ft == "javascript" then
    return nil, { "node", source }
  end
  if ft == "rust" then
    vim.fn.mkdir(build_dir, "p")
    local binary = build_dir .. "/" .. vim.fn.sha256(source):sub(1, 12)
    return { "rustc", "--edition=2024", "-O", source, "-o", binary }, { binary }
  end
  if ft ~= "c" and ft ~= "cpp" then
    return nil, nil
  end

  vim.fn.mkdir(build_dir, "p")
  local binary = build_dir .. "/" .. vim.fn.sha256(source):sub(1, 12)
  local compile = ft == "cpp" and { "g++", "-std=c++20" } or { "gcc", "-std=c17" }
  vim.list_extend(compile, { "-Wall", "-Wextra", "-Wshadow", source, "-o", binary })

  if mode == "sanitize" then
    vim.list_extend(compile, { "-g", "-O1", "-fsanitize=address,undefined", "-DLOCAL" })
  elseif mode == "debug" then
    vim.list_extend(compile, { "-g", "-O0", "-DLOCAL" })
  else
    table.insert(compile, "-O2")
  end

  if ft == "c" then
    table.insert(compile, "-lm")
  end
  return compile, { binary }
end

local function pack_argv(script, cwd, build, run)
  local argv = { "bash", "-c", script, "_", cwd, tostring(build and #build or 0) }
  if build then
    vim.list_extend(argv, build)
  end
  vim.list_extend(argv, run)
  return argv
end

local function prepare_run(mode)
  vim.cmd("silent update")
  local build, run = build_commands(mode)
  if not run then
    vim.notify("No runner for this filetype", vim.log.levels.WARN)
    return nil
  end
  local program = (build or run)[1]
  if not program or vim.fn.executable(program) == 0 then
    vim.notify((program or "compiler") .. " is not installed", vim.log.levels.ERROR)
    return nil
  end
  return build, run, vim.fn.expand("%:p:h")
end

local function open_runner_terminal(cmd, cwd, opts)
  if runner_term and runner_term:buf_valid() then
    runner_term:close()
  end
  runner_term = Snacks.terminal.open(
    cmd,
    vim.tbl_deep_extend("force", {
      cwd = cwd,
      auto_close = false,
      win = { position = "bottom", height = 0.35 },
    }, opts or {})
  )
end

--- Run against input.txt and diff against expected.txt.
function M.check(sanitize)
  local build, run, cwd = prepare_run(sanitize and "sanitize" or "fast")
  if not run then
    return
  end
  open_runner_terminal(pack_argv(check_script, cwd, build, run), cwd, {
    interactive = false,
    auto_close = false,
    win = { enter = false },
  })
end

--- Build and run interactively in a Snacks terminal.
function M.run()
  local build, run, cwd = prepare_run("fast")
  if not run then
    return
  end
  open_runner_terminal(pack_argv(run_script, cwd, build, run), cwd, {
    interactive = true,
    auto_close = false,
  })
end

--- Open input.txt and expected.txt beside the code.
function M.open_test_files()
  local code_win = vim.api.nvim_get_current_win()
  local dir = vim.fn.expand("%:p:h")
  vim.cmd("botright vsplit " .. vim.fn.fnameescape(dir .. "/input.txt"))
  vim.cmd("vertical resize 40")
  vim.cmd("belowright split " .. vim.fn.fnameescape(dir .. "/expected.txt"))
  vim.api.nvim_set_current_win(code_win)
end

--- Build with -g -O0 and open gdb (Termdebug).
function M.debug()
  local ft = vim.bo.filetype
  if ft ~= "c" and ft ~= "cpp" then
    vim.notify("Debugger: C and C++ only", vim.log.levels.WARN)
    return
  end
  if vim.fn.executable("gdb") == 0 then
    vim.notify("gdb is not installed", vim.log.levels.ERROR)
    return
  end
  local build, run, cwd = prepare_run("debug")
  if not (build and run) then
    return
  end
  vim.system(
    build,
    { text = true, cwd = cwd },
    vim.schedule_wrap(function(result)
      if result.code ~= 0 then
        open_runner_terminal(
          { "bash", "-c", 'printf "%s\n" "$1"', "_", result.stderr },
          cwd,
          { interactive = false, auto_close = false, win = { enter = false } }
        )
        return
      end
      vim.cmd.packadd("termdebug")
      vim.cmd("Termdebug " .. vim.fn.fnameescape(run[1]))
    end)
  )
end

--- Fill an empty .cpp file with a contest template.
function M.insert_template()
  local empty = vim.api.nvim_buf_line_count(0) == 1 and vim.api.nvim_get_current_line() == ""
  if vim.bo.filetype ~= "cpp" or not empty then
    vim.notify("Template needs an empty .cpp file", vim.log.levels.WARN)
    return
  end
  vim.api.nvim_buf_set_lines(0, 0, -1, false, {
    "#include <bits/stdc++.h>",
    "using namespace std;",
    "",
    "void solve() {",
    "    ",
    "}",
    "",
    "int main() {",
    "    ios::sync_with_stdio(false);",
    "    cin.tie(nullptr);",
    "    int t = 1;",
    "    // cin >> t;",
    "    while (t--) solve();",
    "}",
  })
  vim.api.nvim_win_set_cursor(0, { 5, 4 })
end

return M
