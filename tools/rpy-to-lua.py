import ast
import argparse
import re
import secrets
import sys
from pathlib import Path

RUNTIME = {
    "label": "label",
    "say": "say",
    "scene": "scene",
    "show": "show",
    "hide": "hide",
    "with": "transition",
    "play_music": "playMusic",
    "stop_music": "stopMusic",
    "jump": "jump",
    "call": "call",
    "return": "returnDialogue",
    "pause": "pause",
    "renpy_quit": "renpyQuit",
    "renpy_jump": "jump",
}


def luaString(value: str) -> str:
    return (
        '"'
        + value.replace("\\", "\\\\")
        .replace('"', '\\"')
        .replace("\r", "\\r")
        .replace("\n", "\\n")
        + '"'
    )


def matchingParenthesis(text: str, open_index: int):
    depth = 0
    quote = None
    escaped = False

    for index in range(open_index, len(text)):
        character = text[index]
        if quote:
            if escaped:
                escaped = False
            elif character == "\\":
                escaped = True
            elif character == quote:
                quote = None
            continue

        if character in "\"'":
            quote = character
        elif character == "(":
            depth += 1
        elif character == ")":
            depth -= 1
            if depth == 0:
                return index

    raise ValueError("unbalanced parentheses in expression")


def translatePythonCalls(expression: str):
    output = []
    index = 0

    while index < len(expression):
        character = expression[index]
        if character in "\"'":
            quote = character
            start = index
            index += 1
            escaped = False
            while index < len(expression):
                current = expression[index]
                index += 1
                if escaped:
                    escaped = False
                elif current == "\\":
                    escaped = True
                elif current == quote:
                    break
            output.append(expression[start:index])
            continue

        eval_match = re.match(r"eval\s*\(", expression[index:])
        if eval_match:
            open_index = index + eval_match.end() - 1
            close_index = matchingParenthesis(expression, open_index)
            inner = expression[open_index + 1 : close_index]
            output.append(f"_G[{luaExpression(inner)}]")
            index = close_index + 1
            continue

        string_match = re.match(r"str\s*\(", expression[index:])
        if string_match:
            output.append("tostring(")
            index += string_match.end()
            continue

        string_index = re.match(
            r"[A-Za-z_][\w]*(?:\[\d+\])+\[0\]",
            expression[index:],
        )
        if string_index:
            value = string_index.group(0)
            output.append(value[:-3] + ":sub(1, 1)")
            index += len(value)
            continue

        output.append(character)
        index += 1

    return "".join(output)


def convertStringAdditions(expression: str):
    if "+" not in expression or not re.search(
        r"""(?:"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*')""", expression
    ):
        return expression

    output = []
    quote = None
    escaped = False

    for index, character in enumerate(expression):
        if quote:
            output.append(character)
            if escaped:
                escaped = False
            elif character == "\\":
                escaped = True
            elif character == quote:
                quote = None
            continue

        if character in "\"'":
            quote = character
            output.append(character)
        elif character == "+":
            previous = next(
                (item for item in reversed(expression[:index]) if not item.isspace()),
                "",
            )
            following = next(
                (item for item in expression[index + 1 :] if not item.isspace()), ""
            )
            if previous and (previous.isalnum() or previous in "_)]}'\"") and following:
                output.append("..")
            else:
                output.append(character)
        else:
            output.append(character)

    return "".join(output)


def luaExpression(value: str) -> str:
    value = value.strip()
    value = translatePythonCalls(value)
    value = convertStringAdditions(value)

    value = re.sub(r"\bTrue\b", "true", value)
    value = re.sub(r"\bFalse\b", "false", value)
    value = re.sub(r"\bNone\b", "nil", value)

    value = re.sub(r"\band\b", "and", value)
    value = re.sub(r"\bor\b", "or", value)
    value = re.sub(r"\bnot\b", "not", value)
    value = value.replace("!=", "~=")

    value = value.replace("//", "/")

    return value


def parseStringLiteral(text: str):
    text = text.strip()

    if len(text) < 2:
        return None

    if text[0] not in "\"'" or text[-1] != text[0]:
        return None

    quote = text[0]
    body = text[1:-1]

    if quote == '"':
        body = body.replace('\\"', '"')
    else:
        body = body.replace("\\'", "'")

    return body


def splitTopLevelArguments(text: str):
    arguments = []
    start = 0
    depth = 0
    quote = None
    escaped = False

    for index, character in enumerate(text):
        if quote:
            if escaped:
                escaped = False
            elif character == "\\":
                escaped = True
            elif character == quote:
                quote = None
            continue

        if character in "\"'":
            quote = character
        elif character in "([{":
            depth += 1
        elif character in ")]}":
            depth -= 1
            if depth < 0:
                raise ValueError("unbalanced delimiters in argument list")
        elif character == "," and depth == 0:
            argument = text[start:index].strip()
            if argument:
                arguments.append(argument)
            start = index + 1

    if quote or depth:
        raise ValueError("unterminated string or delimiter in argument list")

    argument = text[start:].strip()
    if argument:
        arguments.append(argument)

    return arguments


def splitTopLevelWords(text: str):
    words = []
    start = None
    depth = 0
    quote = None
    escaped = False

    for index, character in enumerate(text):
        if quote:
            if escaped:
                escaped = False
            elif character == "\\":
                escaped = True
            elif character == quote:
                quote = None
            continue

        if character in "\"'":
            quote = character
        elif character in "([{":
            depth += 1
        elif character in ")]}":
            depth -= 1
            if depth < 0:
                raise ValueError("unbalanced delimiters in statement")
        elif character.isspace() and depth == 0:
            if start is not None:
                words.append(text[start:index])
                start = None
        elif start is None:
            start = index

    if quote or depth:
        raise ValueError("unterminated string or delimiter in statement")

    if start is not None:
        words.append(text[start:])

    return words


def splitKeywordArgument(argument: str):
    depth = 0
    quote = None
    escaped = False

    for index, character in enumerate(argument):
        if quote:
            if escaped:
                escaped = False
            elif character == "\\":
                escaped = True
            elif character == quote:
                quote = None
            continue

        if character in "\"'":
            quote = character
        elif character in "([{":
            depth += 1
        elif character in ")]}":
            depth -= 1
        elif character == "=" and depth == 0:
            previous = argument[index - 1] if index > 0 else ""
            following = argument[index + 1] if index + 1 < len(argument) else ""
            if previous not in "=!<>" and following != "=":
                return argument[:index].strip(), argument[index + 1 :].strip()

    return None


def luaArgumentsTable(text: str) -> str:
    fields = []

    for argument in splitTopLevelArguments(text):
        keyword = splitKeywordArgument(argument)
        if keyword:
            name, value = keyword
            if not re.fullmatch(r"[A-Za-z_][\w]*", name):
                raise ValueError(f"unsupported keyword argument name: {name}")
            fields.append(f"{name} = {luaExpression(value)}")
        else:
            fields.append(luaExpression(argument))

    return "{ " + ", ".join(fields) + " }" if fields else "{}"


def parseLabelHeader(line: str):
    match = re.fullmatch(
        r"label\s+([A-Za-z_][\w]*)\s*(?:\((.*)\))?\s*:\s*",
        line.strip(),
    )

    if not match:
        return None

    name = match.group(1)
    parameters = []
    defaults = []

    for argument in splitTopLevelArguments(match.group(2) or ""):
        keyword = splitKeywordArgument(argument)
        if keyword:
            parameter, value = keyword
            if not re.fullmatch(r"[A-Za-z_][\w]*", parameter):
                raise ValueError(f"unsupported label parameter name: {parameter}")
            parameters.append(parameter)
            defaults.append(f"{parameter} = {luaExpression(value)}")
        else:
            if not re.fullmatch(r"[A-Za-z_][\w]*", argument):
                raise ValueError(f"unsupported label parameter: {argument}")
            parameters.append(argument)

    header = f"label({luaString(name)}"
    if parameters:
        header += (
            ", { " + ", ".join(luaString(parameter) for parameter in parameters) + " }"
        )
        header += ", { " + ", ".join(defaults) + " }"
    header += ")"

    return {
        "name": name,
        "parameters": parameters,
        "lua": header,
    }


def advanceTripleQuoteState(line: str, current_quote):
    index = 0

    while index < len(line):
        if current_quote:
            position = line.find(current_quote, index)
            if position < 0:
                return current_quote
            current_quote = None
            index = position + 3
            continue

        positions = [
            (line.find('"""', index), '"""'),
            (line.find("'''", index), "'''"),
        ]
        positions = [item for item in positions if item[0] >= 0]
        if not positions:
            break

        position, current_quote = min(positions, key=lambda item: item[0])
        index = position + 3

    return current_quote


def convertPoemDataBlock(lines, start_index):
    header_indent = len(lines[start_index]) - len(lines[start_index].lstrip(" "))
    body = []
    triple_quote = None
    end_index = start_index + 1

    while end_index < len(lines):
        line = lines[end_index]
        if triple_quote is None and line.strip():
            indent = len(line) - len(line.lstrip(" "))
            if indent <= header_indent:
                break

        body.append(line)
        triple_quote = advanceTripleQuoteState(line, triple_quote)
        end_index += 1

    if not any(re.search(r"\bPoem\s*\(", line) for line in body):
        return None, end_index

    source = "if True:\n" + "\n".join(body)
    try:
        module = ast.parse(source)
    except SyntaxError as error:
        raise ValueError(
            f"Unable to parse Poem declarations near line {start_index + 1}: {error}"
        ) from error

    output = []
    for statement in module.body[0].body:
        if not isinstance(statement, ast.Assign):
            continue
        if not isinstance(statement.value, ast.Call):
            continue
        if (
            not isinstance(statement.value.func, ast.Name)
            or statement.value.func.id != "Poem"
        ):
            continue

        fields = []
        for keyword in statement.value.keywords:
            if keyword.arg is None:
                raise ValueError("Poem declarations cannot use **kwargs")
            try:
                value = ast.literal_eval(keyword.value)
            except (ValueError, TypeError) as error:
                raise ValueError(
                    f"Poem field {keyword.arg} must be a literal value"
                ) from error

            if value is None:
                lua_value = "nil"
            elif isinstance(value, bool):
                lua_value = "true" if value else "false"
            elif isinstance(value, str):
                lua_value = luaString(value)
            elif isinstance(value, (int, float)):
                lua_value = repr(value)
            else:
                raise ValueError(f"unsupported Poem field value for {keyword.arg}")

            fields.append(f"{keyword.arg} = {lua_value}")

        for target in statement.targets:
            if isinstance(target, ast.Name):
                output.append(f'{target.id} = {{ {", ".join(fields)} }}')

    if not output:
        raise ValueError(f"No Poem(...) assignments found near line {start_index + 1}")

    return output, end_index


def splitDialogue(line: str):
    stripped = line.strip()

    if stripped.startswith('"') and stripped.endswith('"'):
        text = parseStringLiteral(stripped)

        if text is None:
            return None

        return None, None, text

    m = re.match(r'^([A-Za-z_][\w]*)(?:\s+(.*?))?\s+(".*")$', stripped)

    if not m:
        return None

    speaker = m.group(1)
    middle = (m.group(2) or "").strip()
    quoted = m.group(3)

    text = parseStringLiteral(quoted)

    if text is None:
        return None

    expression = middle or None

    return speaker, expression, text


def parseShow(line: str):
    m = re.match(r"show\s+(\S+)(.*)$", line.strip())

    if not m:
        return None

    target = m.group(1)
    rest = m.group(2).strip()
    if rest.endswith(":"):
        rest = rest[:-1].rstrip()

    if target == "screen":
        tear_match = re.match(r"tear\s*\(", rest)
        if tear_match:
            open_index = tear_match.end() - 1
            close_index = matchingParenthesis(rest, open_index)
            if rest[close_index + 1 :].strip():
                raise ValueError("unexpected text after screen tear arguments")

            positional_names = (
                "number",
                "offtimeMult",
                "ontimeMult",
                "offsetMin",
                "offsetMax",
                "srf",
            )
            options = ["zorder = 150"]
            positional_index = 0
            for argument in splitTopLevelArguments(rest[open_index + 1 : close_index]):
                keyword = splitKeywordArgument(argument)
                if keyword:
                    name, value = keyword
                    if not re.fullmatch(r"[A-Za-z_][\w]*", name):
                        raise ValueError(f"unsupported screen tear argument: {name}")
                    options.append(f"{name} = {luaExpression(value)}")
                else:
                    if positional_index >= len(positional_names):
                        raise ValueError(
                            "too many positional arguments for screen tear"
                        )
                    name = positional_names[positional_index]
                    options.append(f"{name} = {luaExpression(argument)}")
                    positional_index += 1

            return (
                f'{RUNTIME["show"]}({luaString(target)}, "tear", '
                f'{{ {", ".join(options)} }})'
            )

    parts = splitTopLevelWords(rest)

    expression = None
    zorder = None
    at = None
    behind = None
    layer = None

    i = 0

    while i < len(parts):
        p = parts[i]

        if p == "zorder" and i + 1 < len(parts):
            zorder = luaExpression(parts[i + 1])
            i += 2
            continue
        if p == "at" and i + 1 < len(parts):
            at = parts[i + 1]
            i += 2
            continue
        if p == "behind" and i + 1 < len(parts):
            behind = parts[i + 1]
            i += 2
            continue
        if p == "onlayer" and i + 1 < len(parts):
            layer = parts[i + 1]
            i += 2
            continue
        if expression is None and p not in {"zorder", "at", "behind", "onlayer"}:
            expression = p

        i += 1

    args = [
        luaString(target),
        "nil" if expression is None else luaString(expression),
    ]

    options = []

    if zorder is not None:
        options.append(f"zorder = {zorder}")
    alpha_option = None
    if at is not None:
        malpha = re.fullmatch(r"malpha\s*\((.*)\)", at)
        if malpha:
            arguments = splitTopLevelArguments(malpha.group(1))
            if len(arguments) > 1:
                raise ValueError("malpha accepts at most one argument")
            alpha = luaExpression(arguments[0]) if arguments else "1.0"
            options.append(f"at = {luaString('i11')}")
            alpha_option = f"alpha = function() return {alpha} end"
        else:
            options.append(f"at = {luaString(at)}")
    if alpha_option is not None:
        options.append(alpha_option)
    if behind is not None:
        options.append(f"behind = {luaString(behind)}")
    if layer is not None:
        options.append(f"layer = {luaString(layer)}")

    if options:
        args.append("{ " + ", ".join(options) + " }")
    else:
        args.append("{}")

    return f'{RUNTIME["show"]}({", ".join(args)})'


def parseHide(line: str):
    m = re.match(r"hide\s+(\S+)(.*)$", line.strip())

    if not m:
        return None

    options = []
    parts = m.group(2).split()
    for index, part in enumerate(parts):
        if part == "onlayer" and index + 1 < len(parts):
            options.append(f"layer = {luaString(parts[index + 1])}")
            break

    if options:
        return f'{RUNTIME["hide"]}({luaString(m.group(1))}, {{ {", ".join(options)} }})'
    return f'{RUNTIME["hide"]}({luaString(m.group(1))})'


def parseScene(line: str):
    m = re.match(r"scene\s+(.+?)(?:\s+with\s+(\S+))?$", line.strip())

    if not m:
        return None

    scene = m.group(1).strip()
    transition = m.group(2)

    if scene.startswith("bg "):
        scene = scene[3:].strip()

    if transition:
        return (
            f'{RUNTIME["scene"]}('
            f"{luaString(scene)}, "
            f"{luaString(transition)}"
            f")"
        )

    return f'{RUNTIME["scene"]}({luaString(scene)})'


def parseTransition(line: str):
    m = re.match(r"with\s+(\S+)", line.strip())

    if not m:
        return None

    return f'{RUNTIME["with"]}({luaString(m.group(1))})'


def parseMusic(line: str):
    m = re.match(r"play\s+music\s+(.+)$", line.strip())

    if m:
        rest = m.group(1).strip()

        if "+" in rest and re.search(r">\s*bgm/[^\"']+\.ogg", rest):
            return f"callback(function() playMusicString({luaExpression(rest)}) end)"

        quoted = re.match(r'^(".*?"|\'.*?\')(.*)$', rest)

        if quoted:
            track = parseStringLiteral(quoted.group(1))
            options_text = quoted.group(2).strip()
        else:
            parts = rest.split()
            track = parts[0]
            options_text = " ".join(parts[1:])

        options = []

        for option_name in ("fadein", "fadeout"):
            option = re.search(rf"\b{option_name}\s+([^\s]+)", options_text)

            if option:
                options.append(f"{option_name} = {luaExpression(option.group(1))}")

        if re.search(r"\bnoloop\b", options_text):
            options.append("loop = false")

        if options:
            option_string = "{ " + ", ".join(options) + " }"
        else:
            option_string = "{}"

        return f'{RUNTIME["play_music"]}' f"({luaString(track)}, {option_string})"

    m = re.match(r"stop\s+music(?:\s+(.+))?$", line.strip())

    if m:
        rest = (m.group(1) or "").strip()

        options = []

        fadeout = re.search(r"\bfadeout\s+([^\s]+)", rest)

        if fadeout:
            options.append(f"fadeout = {luaExpression(fadeout.group(1))}")

        if options:
            option_string = "{ " + ", ".join(options) + " }"
        else:
            option_string = "{}"

        return f'{RUNTIME["stop_music"]}({option_string})'

    return None


def parseRenpyMusicCall(code: str):
    match = re.fullmatch(r"renpy\.music\.(play|stop)\s*\((.*)\)", code.strip())

    if not match:
        return None

    operation = match.group(1)
    positional = []
    options = []

    for argument in splitTopLevelArguments(match.group(2)):
        keyword = splitKeywordArgument(argument)
        if keyword:
            name, value = keyword
            if not re.fullmatch(r"[A-Za-z_][\w]*", name):
                raise ValueError(f"unsupported music option name: {name}")
            options.append(f"{name} = {luaExpression(value)}")
        else:
            positional.append(argument)

    option_table = "{ " + ", ".join(options) + " }" if options else "{}"

    if operation == "play":
        if not positional:
            raise ValueError("renpy.music.play requires a track argument")

        track = positional[0].strip()
        audio_reference = re.fullmatch(r"audio\.([A-Za-z_][\w]*)", track)
        if audio_reference:
            track = luaString(audio_reference.group(1))
        else:
            track = luaExpression(track)

        return f"_playMusic({track}, {option_table})"

    return f"_stopMusic({option_table})"


def parseRenpyDisplayMenu(code: str):
    match = re.fullmatch(r"renpy\.display_menu\s*\((.*)\)", code.strip())
    if not match:
        return None

    items = None
    interact = None
    screen = None
    positional = []
    for argument in splitTopLevelArguments(match.group(1)):
        keyword = splitKeywordArgument(argument)
        if keyword:
            name, value = keyword
            if name == "items":
                items = value
            elif name == "interact":
                interact = value
            elif name == "screen":
                screen = value
        else:
            positional.append(argument)

    if items is None and positional:
        items = positional[0]
    if items is None:
        raise ValueError("renpy.display_menu requires items")
    if interact is not None and luaExpression(interact) != "false":
        raise ValueError("only non-interactive renpy.display_menu is supported")

    items = items.strip()
    if not (items.startswith("[") and items.endswith("]")):
        raise ValueError("renpy.display_menu items must be a list literal")

    lua_items = []
    for item in splitTopLevelArguments(items[1:-1]):
        item = item.strip()
        if item.startswith("(") and item.endswith(")"):
            item = item[1:-1]
        fields = splitTopLevelArguments(item)
        if not fields:
            continue
        caption = parseStringLiteral(fields[0])
        if caption is None:
            raise ValueError("non-interactive menu captions must be string literals")
        lua_items.append(f"{{ text = {luaString(caption)} }}")

    if screen is None:
        screen_option = ""
    else:
        screen_option = f", screen = {luaExpression(screen)}"

    return (
        f'displayMenu({{ {", ".join(lua_items)} }}, '
        f"{{ interact = false{screen_option} }})"
    )


def parseJumpCall(line: str):
    m = re.match(r"jump\s+(.+)$", line.strip())

    if m:
        return f'{RUNTIME["jump"]}({luaString(m.group(1).strip())})'

    m = re.match(r"call\s+expression\s+(.+)$", line.strip())

    if m:
        expression = luaExpression(m.group(1).strip())
        return f'callback(function() {RUNTIME["call"]}({expression}) end)'

    m = re.fullmatch(
        r"call\s+([A-Za-z_][\w]*)\s*(?:\((.*)\))?",
        line.strip(),
    )

    if m:
        label = luaString(m.group(1))
        arguments = m.group(2)
        if arguments is None:
            return f'{RUNTIME["call"]}({label})'
        return f'{RUNTIME["call"]}({label}, {luaArgumentsTable(arguments)})'

    return None


def parsePause(line: str):
    m = re.match(r"pause(?:\s+(.+))?$", line.strip())

    if not m:
        return None

    value = m.group(1)

    if value:
        value = luaExpression(value)
    else:
        value = "nil"

    return f'{RUNTIME["pause"]}({value})'


def convertDollar(line: str):
    code = line.strip()[1:].strip()

    def asCallback(statement):
        return f"callback(function() {statement} end)"

    augmented_assignment = re.fullmatch(
        r"([A-Za-z_][\w]*)\s*(\*\*=|\+=|-=|\*=|/=|%=)\s*(.+)",
        code,
    )
    if augmented_assignment:
        target, operator, value = augmented_assignment.groups()
        lua_operator = {"**=": "^"}.get(operator, operator[:-1])
        return asCallback(f"{target} = {target} {lua_operator} {luaExpression(value)}")

    if code == "renpy.quit()":
        return asCallback(f'{RUNTIME["renpy_quit"]}()')

    m = re.match(r"renpy\.jump\((.+)\)$", code)

    if m:
        jump = f'{RUNTIME["renpy_jump"]}({luaExpression(m.group(1))})'
        return asCallback(jump)

    music_call = parseRenpyMusicCall(code)
    if music_call:
        return asCallback(music_call)

    display_menu_call = parseRenpyDisplayMenu(code)
    if display_menu_call:
        return asCallback(display_menu_call)

    if re.match(r"^[A-Za-z_][\w.]*\s*\(.*\)$", code):
        return asCallback(luaExpression(code))

    m = re.match(r"^([A-Za-z_][\w]*(?:\.[A-Za-z_][\w]*)*)\s*=\s*(.+)$", code)

    if m:
        assignment = f"{m.group(1)} = {luaExpression(m.group(2))}"
        return asCallback(assignment)

    return None


def commentBlock(lines, prefix="-- RENPY"):
    out = []

    for line in lines:
        if line.strip():
            out.append(f"{prefix}: {line.strip()}")
        else:
            out.append(prefix)

    return out


def convertCondition(condition: str) -> str:
    condition = condition.strip()

    if condition.endswith(":"):
        condition = condition[:-1].rstrip()

    negated_comparison = re.fullmatch(
        r"not\s+(.+?)\s*(==|!=|>=|<=|>|<)\s*(.+)",
        condition,
    )
    if negated_comparison:
        left, operator, right = negated_comparison.groups()
        operator = "~=" if operator == "!=" else operator
        return f"not ({luaExpression(left)} {operator} " f"{luaExpression(right)})"

    return luaExpression(condition)


def parseMenuChoice(line: str):
    match = re.fullmatch(
        r"""((?:"(?:\\.|[^"\\])*")|(?:'(?:\\.|[^'\\])*'))(?:\s+if\s+(.+?))?\s*:\s*(?:#.*)?""",
        line.strip(),
    )

    if not match:
        return None

    text = parseStringLiteral(match.group(1))

    if text is None:
        return None

    return text, match.group(2)


def generatedLabel(state, kind):
    label = f"__rpy_{kind}_{secrets.token_hex(8)}"

    while label in state["labels"]:
        label = f"__rpy_{kind}_{secrets.token_hex(8)}"

    state["labels"].add(label)
    return label


def parseIfHeader(line: str):
    stripped = line.strip()
    match = re.fullmatch(r"if\s+(.+?)\s*:\s*", stripped)

    if match:
        return "if", convertCondition(match.group(1))

    match = re.fullmatch(r"elif\s+(.+?)\s*:\s*", stripped)

    if match:
        return "elif", convertCondition(match.group(1))

    if re.fullmatch(r"else\s*:\s*", stripped):
        return "else", None

    return None


def parseIfBlock(lines, start_index, current_label, state):
    if_indent = len(lines[start_index]) - len(lines[start_index].lstrip(" "))
    end_index = start_index + 1

    while end_index < len(lines):
        line = lines[end_index]
        if line.strip():
            indent = len(line) - len(line.lstrip(" "))

            if indent <= if_indent:
                header = parseIfHeader(line) if indent == if_indent else None
                if not header or header[0] == "if":
                    break

        end_index += 1

    branches = []
    index = start_index

    while index < end_index:
        header = parseIfHeader(lines[index])

        if not header:
            break

        body_start = index + 1
        body_end = body_start

        while body_end < end_index:
            body_line = lines[body_end]
            if body_line.strip():
                body_indent = len(body_line) - len(body_line.lstrip(" "))

                if body_indent <= if_indent:
                    break

            body_end += 1

        branches.append(
            {
                "kind": header[0],
                "condition": header[1],
                "label": generatedLabel(state, "if"),
                "body": lines[body_start:body_end],
            }
        )

        index = body_end

    if not branches:
        raise ValueError(f"if statement at line {start_index + 1} has no branches")

    output = ["callback(function()"]

    for branch in branches:
        if branch["kind"] == "if":
            output.append(f'    if {branch["condition"]} then')
        elif branch["kind"] == "elif":
            output.append(f'    elseif {branch["condition"]} then')
        else:
            output.append("    else")

        output.append(
            f'        {RUNTIME["call"]}({luaString(branch["label"])}, nil, true)'
        )

    output.extend(["    end", "end)"])

    for branch in branches:
        output.append(f'label({luaString(branch["label"])})')
        body = "\n".join(branch["body"])
        output.extend(convert(body, state, branch["label"]).splitlines())
        output.append(f'{RUNTIME["return"]}(true)')

    if current_label is not None:
        output.append(f"label({luaString(current_label)})")

    return output, end_index, current_label


def parseMenuBlock(lines, start_index, current_label, state):
    menu_indent = len(lines[start_index]) - len(lines[start_index].lstrip(" "))
    end_index = start_index + 1

    while end_index < len(lines):
        line = lines[end_index]
        if line.strip():
            indent = len(line) - len(line.lstrip(" "))
            if indent <= menu_indent:
                break

        end_index += 1

    first_choice_index = None
    choice_indent = None

    for index in range(start_index + 1, end_index):
        line = lines[index]
        if not line.strip():
            continue

        if parseMenuChoice(line):
            first_choice_index = index
            choice_indent = len(line) - len(line.lstrip(" "))
            break

    if first_choice_index is None:
        raise ValueError(f"menu at line {start_index + 1} has no choices")

    output = []
    prompt = "\n".join(lines[start_index + 1 : first_choice_index])
    output.extend(convert(prompt, state, current_label).splitlines())

    choices = []
    index = first_choice_index

    while index < end_index:
        line = lines[index]

        if not line.strip():
            index += 1
            continue

        indent = len(line) - len(line.lstrip(" "))
        parsed_choice = parseMenuChoice(line) if indent == choice_indent else None

        if not parsed_choice:
            index += 1
            continue

        text, condition = parsed_choice
        body_start = index + 1
        body_end = body_start

        while body_end < end_index:
            body_line = lines[body_end]
            if body_line.strip():
                body_indent = len(body_line) - len(body_line.lstrip(" "))
                if body_indent <= choice_indent:
                    break

            body_end += 1

        option_label = generatedLabel(state, "option")

        choices.append(
            {
                "text": text,
                "condition": condition,
                "label": option_label,
                "body": lines[body_start:body_end],
            }
        )

        index = body_end

    if not choices:
        raise ValueError(f"menu at line {start_index + 1} has no choices")

    output.append("menu({")

    for choice in choices:
        fields = [
            f"text = {luaString(choice['text'])}",
            f"action = function() call({luaString(choice['label'])}, nil, true) end",
        ]

        if choice["condition"]:
            condition = luaExpression(choice["condition"])
            fields.append(f"condition = function() return {condition} end")

        output.append("    { " + ", ".join(fields) + " },")

    output.append("})")

    for choice in choices:
        output.append(f'label({luaString(choice["label"])})')

        body = "\n".join(choice["body"])
        output.extend(convert(body, state, choice["label"]).splitlines())
        output.append(f'{RUNTIME["return"]}(true)')

    if current_label is not None:
        output.append(f"label({luaString(current_label)})")

    return output, end_index


def convert(source: str, _state=None, _current_label=None) -> str:
    lines = source.splitlines()

    output = []

    if _state is None:
        labels = set()

        for line in lines:
            header = parseLabelHeader(line.strip())
            if header:
                labels.add(header["name"])

        _state = {
            "labels": labels,
        }

    i = 0

    in_python = False
    python_indent = None

    lua_indent = 0

    current_label = _current_label

    def emit(text=""):
        output.append(("    " * lua_indent) + text)

    while i < len(lines):
        original = lines[i]

        stripped = original.strip()

        indent = len(original) - len(original.lstrip(" "))

        if not stripped:
            output.append("")
            i += 1
            continue

        if in_python:
            if indent <= python_indent:
                in_python = False
                python_indent = None
                continue

            emit(f"-- PYTHON: {stripped}")

            i += 1
            continue

        label_header = parseLabelHeader(stripped)
        if label_header:
            if current_label is not None and current_label != "showpoem":
                emit(f'{RUNTIME["jump"]}({luaString(label_header["name"])})')
            emit(label_header["lua"])
            current_label = label_header["name"]
            i += 1

            if current_label == "showpoem":
                emit(
                    "callback(function() "
                    "if poem then "
                    "startPoemState(poem, { music = music, track = track, "
                    "revert_music = revert_music, img = img, where = where, "
                    "paper = paper }) "
                    "else executeReturn() end end)"
                )

                while i < len(lines):
                    next_line = lines[i]
                    if next_line.strip():
                        indent = len(next_line) - len(next_line.lstrip(" "))
                        if indent == 0 and parseLabelHeader(next_line.strip()):
                            break
                    i += 1
                continue

            continue

        if re.fullmatch(r"init\s+python\s*:\s*", stripped):
            poem_data, next_index = convertPoemDataBlock(lines, i)

            if poem_data:
                emit("-- ADVANCED RENPY: init python Poem data")
                for poem_line in poem_data:
                    emit(poem_line)
            else:
                emit("-- ADVANCED RENPY: init python")
                for python_line in lines[i + 1 : next_index]:
                    if python_line.strip():
                        emit(f"-- PYTHON: {python_line.strip()}")
                    else:
                        emit("-- PYTHON")

            i = next_index
            continue

        if re.fullmatch(
            r"(?:image|transform|style|screen|layeredimage|translate|voice|window|camera)\b.*:\s*(?:#.*)?",
            stripped,
        ):
            emit(f"-- ADVANCED RENPY: {stripped}")
            block_indent = indent
            i += 1
            while i < len(lines):
                block_line = lines[i]
                if block_line.strip():
                    block_line_indent = len(block_line) - len(block_line.lstrip(" "))
                    if block_line_indent <= block_indent:
                        break
                i += 1
            continue

        if re.fullmatch(r"menu\s*:\s*(?:#.*)?", stripped):
            menu_output, next_index = parseMenuBlock(
                lines,
                i,
                current_label,
                _state,
            )

            for menu_line in menu_output:
                emit(menu_line)

            i = next_index
            continue

        if stripped == "python:":
            emit("-- ADVANCED RENPY: python:")

            in_python = True
            python_indent = indent

            i += 1
            continue

        if stripped.startswith("$"):
            converted = convertDollar(stripped)

            if converted:
                emit(converted)
            else:
                for line in commentBlock([stripped]):
                    emit(line)

            i += 1
            continue

        if_header = parseIfHeader(stripped)

        if if_header and if_header[0] == "if":
            if_output, next_index, current_label = parseIfBlock(
                lines,
                i,
                current_label,
                _state,
            )

            for if_line in if_output:
                emit(if_line)

            i = next_index
            continue

        if if_header and if_header[0] in {"elif", "else"}:
            emit(f"-- RENPY: {stripped}")
            i += 1
            continue

        if stripped == "return":
            emit(f'{RUNTIME["return"]}()')

            i += 1
            continue

        converted = parseJumpCall(stripped)

        if converted:
            emit(converted)

            i += 1
            continue

        converted = parsePause(stripped)

        if converted:
            emit(converted)

            i += 1
            continue

        converted = parseShow(stripped)

        if converted:
            emit(converted)

            i += 1
            continue

        converted = parseHide(stripped)

        if converted:
            emit(converted)

            i += 1
            continue

        converted = parseScene(stripped)

        if converted:
            emit(converted)

            i += 1
            continue

        converted = parseTransition(stripped)

        if converted:
            emit(converted)

            i += 1
            continue

        converted = parseMusic(stripped)

        if converted:
            emit(converted)

            i += 1
            continue

        dialogue = splitDialogue(stripped)

        if dialogue:
            speaker, expression, text = dialogue

            if speaker is None:
                emit(f'{RUNTIME["say"]}' f"(nil, {luaString(text)})")

            else:
                args = [
                    luaString(speaker),
                    luaString(text),
                ]

                if expression is not None:
                    args.append(luaString(expression))

                emit(f'{RUNTIME["say"]}' f'({", ".join(args)})')

            i += 1
            continue

        if re.match(
            r"(while|for|transform|init|define|default|image|style|screen|translate|voice|window|camera|layeredimage)\b",
            stripped,
        ):
            emit(f"-- ADVANCED RENPY: {stripped}")

            i += 1
            continue

        emit(f"-- RENPY: {stripped}")

        i += 1

    return "\n".join(output) + "\n"


def main():
    parser = argparse.ArgumentParser(description="Convert Ren'Py script to Lua")

    parser.add_argument("input", help="Input .rpy file")

    parser.add_argument("output", nargs="?", help="Output .lua file")

    args = parser.parse_args()

    source = Path(args.input).read_text(encoding="utf-8")

    result = convert(source)

    if args.output:
        Path(args.output).write_text(result, encoding="utf-8")
    else:
        sys.stdout.write(result)


if __name__ == "__main__":
    main()
