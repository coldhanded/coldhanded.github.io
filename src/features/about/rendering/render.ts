import { textmodeConfig } from "@/config/server";
import { link, padCells, textHtml, wrapWordsCells } from "@/shared/textmode";
import { lifeFrameLines } from "@/shared/textmode/life";

const artIndent = textmodeConfig.volumeArtIndent;
const rightColumn = textmodeConfig.volumeRightColumn;
const innerWidth = rightColumn - 1;
const contentWidth = innerWidth - 2;
const paragraphWidth = contentWidth - 4;

const aboutParagraphs = [
  "Cold Hands.",
  "I like building practical systems and figuring out how the things I use actually work.",
  "Mostly that means self-hosting, networking, privacy, open-source software, and keeping my data somewhere I control.",
  "This is a place where I document some of my projects and write down what worked and what didn't, so I don't have to figure it out twice.",
  "The rest of the time I'm listening to music, playing games, messing with old hardware, or getting sidetracked by whatever grabbed my attention that week."
];

const postscript = [
  "  ──[ EOF ]──────────────────────────────────────────────────────────────────//───",
  "",
  "  Tinkerer. Pragmatist. Minimalist.",
  "  Debugging perfectionism."
];

export function renderAboutPre(): string {
  return `\n${renderAboutFrame()}\n\n${textHtml(postscript.join("\n"))}\n\n  ~ ${link("/", "[home]")}\n`;
}

function renderAboutFrame(): string {
  const imageRows = lifeFrameLines();
  const contentLines = aboutParagraphs.flatMap((paragraph, index) => [
    ...(index === 0 ? [] : [""]),
    ...wrapWordsCells(paragraph, paragraphWidth).map((line) => `  ${line}`)
  ]);

  const lines = [
    ...imageRows.slice(0, 14).map((_, row) => `${" ".repeat(artIndent)}${textHtml(imageRows[row] ?? "")}`),
    `${textHtml(`┌${"─".repeat(artIndent - 1)}`)}${textHtml(imageRows[14] ?? "")}`,
    `${textHtml(`│ ${padCells("", artIndent - 2)}`)}${textHtml(imageRows[15] ?? "")}`,
    `${textHtml(`│ ${padCells("[ About ] - A little context.", artIndent - 2)}`)}${textHtml(imageRows[16] ?? "")}`,
    frameLine(""),
    ...contentLines.map(frameLine),
    frameLine(""),
    textHtml(`└${"─".repeat(innerWidth)}┘`)
  ];

  return lines.join("\n");
}

function frameLine(input: string): string {
  return textHtml(`│ ${padCells(input, contentWidth)} │`);
}
