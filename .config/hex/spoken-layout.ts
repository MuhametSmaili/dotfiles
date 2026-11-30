// Changes spoken commands into line breaks, paragraphs, and bullets.
// Keeps the words when they are not a command, for example "a new line" or "newline.tsx".

const COMMAND = /\b(?:write\s|insert\s)?new[\s-]?(line|paragraph|bullet(?:\spoint)?)/gi;

// After one of these words, the phrase is not a command.
const NOUN_MARKERS = new Set(
  "a an the each every another any no per to your my our its".split(" "),
);

const JOINED_AFTER = /^(?:[-\w'’"”]|[./]\w)/;
const NOUN_AFTER = /^\s(?:of|characters?|chars?|breaks?|delimiters?)\b/i;

function isLiteral(before: string, after: string): boolean {
  if (/["“'‘]$/.test(before)) return true;
  if (JOINED_AFTER.test(after) || NOUN_AFTER.test(after)) return true;

  // After a comma, this value is empty. Thus "I need a, new line" is a command.
  const previousWord = before.trimEnd().split(/\W+/).at(-1) ?? "";
  return NOUN_MARKERS.has(previousWord.toLowerCase());
}

function trimBeforeBreak(text: string): string {
  let end = text.length;
  while (end > 0 && /[\s,;]/.test(text.charAt(end - 1))) end--;
  return text.slice(0, end);
}

function skipAfterCommand(text: string, start: number): number {
  let index = start;
  while (/[.,;:!?]/.test(text.charAt(index))) index++;
  while (/\s/.test(text.charAt(index))) index++;
  return index;
}

function layoutFor(kind: string, atStart: boolean): string {
  if (kind === "line") return "\n";
  if (kind === "paragraph") return "\n\n";
  return atStart ? "- " : "\n- ";
}

// Does not change names such as "iPhone" and "index.html".
function capitalize(text: string): string {
  const word = /^\p{Ll}+/u.exec(text)?.[0];
  if (!word) return text;
  if (/^(?:[\p{L}\p{N}_]|[./][\p{L}\p{N}])/u.test(text.slice(word.length))) {
    return text;
  }
  return text.charAt(0).toUpperCase() + text.slice(1);
}

export function spokenLayout(text: string): string {
  let result = "";
  let cursor = 0;

  for (const match of text.matchAll(COMMAND)) {
    const end = match.index + match[0].length;
    // Examine only the adjacent text. This keeps long dictations fast.
    const before = text.slice(Math.max(0, match.index - 20), match.index);
    const after = text.slice(end, end + 20);
    if (isLiteral(before, after)) continue;

    const segment = trimBeforeBreak(text.slice(cursor, match.index));
    result += cursor === 0 ? segment : capitalize(segment);

    result += layoutFor((match[1] ?? "").toLowerCase(), result === "");
    cursor = skipAfterCommand(text, end);
  }

  return cursor === 0 ? text : result + capitalize(text.slice(cursor));
}
