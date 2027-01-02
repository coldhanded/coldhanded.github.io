/**
 * Entropic site configuration. Make site-specific changes here; keep the type
 * import and `satisfies EntropicConfig` for editor completion and configuration
 * checks.
 *
 * Optional fields inherit defaults when omitted or set to undefined (without
 * quotes). For example, home.asciiArt: undefined uses the built-in banner;
 * replace undefined with a backtick string to supply your own multiline
 * artwork.
 *
 * Theme defaults (ASCII banner, colors, fonts, sizes, effects, and text grid)
 * live in src/config/defaults.ts. General feature and volume defaults are
 * applied in src/config/resolve.ts; option-specific defaults are described
 * beside the fields. Customize values here instead of copying defaults or
 * editing those internal files.
 *
 * Appearance, textmode, effects, and particle page overrides merge by field,
 * ignoring undefined values. Arrays replace the entire list; numeric ranges
 * need both endpoints. false, 0, "", and [] keep their documented meanings and
 * do not select defaults. For example, itemPrefix: "" hides the prefix, while
 * asciiArt: "" is invalid. Use null only where explicitly supported, such as
 * buttons.artwork.fallback: null. Required fields still need values, including
 * site identity, the selected artwork mode's required parameters, and the
 * email/key settings when WKD is enabled.
 *
 * Use pnpm dev to preview edits; configuration changes may restart the dev
 * server. Production values are captured by pnpm build and require a rebuild to
 * change. pnpm check:config validates values; pnpm check also checks types and
 * formatting.
 */
import type { EntropicConfig } from "./src/config/types";

export default {
  // Site identity. url is an HTTP(S) origin without a subpath, query, or
  // fragment; canonical links, Open Graph, RSS, and sitemap addresses use it.
  site: {
    url: "https://coldhands.net/",
    name: "Cold Hands",
    description: "Somewhere between a workshop and an archive.",
    // Sharing image: src is a path from public/ (starting with /), or an
    // absolute HTTP(S) URL. width and height are the image dimensions in px.
    // alt conveys the image's meaningful text/content for accessibility.
    // type is the actual image MIME type; omit it if unknown.
    socialImage: {
      src: "/assets/social/coldhands-og.png",
      alt: "Cold Hands — Research Philes: Things I built, broke, fixed, and wrote down.",
      type: "image/png",
      width: 1200,
      height: 630
    }
  },
  home: {
    // Single-line text; sections/items can override prefix individually. ""
    // omits it.
    sectionPrefix: undefined,
    itemPrefix: undefined,
    // Home banner: undefined keeps the built-in Entropic art. Use a backtick
    // string for custom multiline art.
    asciiArt: ` ▄████▄   ▒█████   ██▓    ▓█████▄  ██░ ██  ▄▄▄       ███▄    █ ▓█████▄   ██████
▒██▀ ▀█  ▒██▒  ██▒▓██▒    ▒██▀ ██▌▓██░ ██▒▒████▄     ██ ▀█   █ ▒██▀ ██▌▒██    ▒
▒▓█    ▄ ▒██░  ██▒▒██░    ░██   █▌▒██▀▀██░▒██  ▀█▄  ▓██  ▀█ ██▒░██   █▌░ ▓██▄
▒▓▓▄ ▄██▒▒██   ██░▒██░    ░▓█▄   ▌░▓█ ░██ ░██▄▄▄▄██ ▓██▒  ▐▌██▒░▓█▄   ▌  ▒   ██▒
▒ ▓███▀ ░░ ████▓▒░░██████▒░▒████▓ ░▓█▒░██▓ ▓█   ▓██▒▒██░   ▓██░░▒████▓ ▒██████▒▒
░ ░▒ ▒  ░░ ▒░▒░▒░ ░ ▒░▓  ░ ▒▒▓  ▒  ▒ ░░▒░▒ ▒▒   ▓▒█░░ ▒░   ▒ ▒  ▒▒▓  ▒ ▒ ▒▓▒ ▒ ░
  ░  ▒     ░ ▒ ▒░ ░ ░ ▒  ░ ░ ▒  ▒  ▒ ░▒░ ░  ▒   ▒▒ ░░ ░░   ░ ▒░ ░ ▒  ▒ ░ ░▒  ░ ░
░        ░ ░ ░ ▒    ░ ░    ░ ░  ░  ░  ░░ ░  ░   ▒      ░   ░ ░  ░ ░  ░ ░  ░  ░
░ ░          ░ ░      ░  ░   ░     ░  ░  ░      ░  ░         ░    ░          ░
░                          ░                                    ░`,
    sections: [
      {
        title: "TL;DR",
        items: [
          {
            label: "Things I built, broke, fixed, and wrote down."
          },
          {
            label: "About",
            href: "/about/"
          },
          {
            label: "GitHub",
            linkLabel: "@coldhanded",
            href: "https://github.com/coldhanded",
            external: true
          }
        ]
      },
      {
        title: "PHILES",
        volumes: {
          include: [0, 1, 2],
          sort: "asc",
          showEmpty: false
        }
      },
      {
        title: "COMMS",
        items: [
          {
            label: "Memos",
            href: "https://wall.coldhands.net/",
            external: true
          },
          {
            label: "Mail: sysop@coldhands.net",
            linkLabel: "sysop@coldhands.net",
            href: "mailto:sysop@coldhands.net"
          }
        ]
      }
    ]
  },
  // Article features and reading behavior.
  philes: {
    // Inspect selected numbers and bytes. Defaults to true; false disables it.
    inspect: true,
    // Share and open links to selected article text. Defaults to true.
    fragmentLinks: true,
    // Each article keeps one algorithm, chosen from its URL. false hides all article artwork.
    // Frontmatter decoration: maze (or life, sort, bits, asm, reorder, false) pins an article's effect.
    decoration: {
      effects: ["life", "maze", "sort", "bits", "asm", "reorder"],
      animated: true, // New effects only: false keeps a still frame.
      speed: 1 // New effects only: playback multiplier, 0.25..4. Life keeps its original behavior.
    }
  },

  // 88x31 buttons. Each item has label, imageSrc, and exactly one action:
  // href: an HTTP(S), mailto:, or local URL; copyText: the text to copy when
  // clicked.
  // imageSrc: /assets/88x31/name.gif maps to public/assets/88x31/name.gif;
  // HTTP(S) image URLs also work.
  buttons: {
    // Shuffle once per production build (including Vercel); the order stays
    // fixed until the next build.
    // Defaults to true. Set false to use items order; local development always
    // uses items order.
    shuffleOnBuild: false,
    items: [
      {
        label: "take my button",
        href: "https://coldhands.net",
        imageSrc: "/assets/88x31/coldhands.png"
      },
      {
        label: "my mesh vpn",
        href: "https://tailscale.com/",
        imageSrc: "/assets/88x31/tailscale.gif"
      },
      {
        label: "will never go back to stock",
        href: "https://grapheneos.org/",
        imageSrc: "/assets/88x31/grapheneos.gif"
      },
      {
        label: "support the right to repair",
        href: "https://www.canrepair.ca/",
        imageSrc: "/assets/88x31/repair.jpg"
      },
      {
        label: "preserve everything",
        href: "https://archive.org/",
        imageSrc: "/assets/88x31/preserve.gif"
      },
      {
        label: "hack the planet!",
        href: "https://hackers-1995.vercel.app/",
        imageSrc: "/assets/88x31/hacktheplanet.gif"
      },
      {
        label: "my current foobar2000 theme",
        href: "https://github.com/ericzhang12111-cell/RhinE",
        imageSrc: "/assets/88x31/foobar2000.gif"
      },
      {
        label: "can't live without it",
        href: "https://jellyfin.org/",
        imageSrc: "/assets/88x31/jellyfin.gif"
      },
      {
        label: "arcades are dead, mame is forever",
        href: "https://www.mamedev.org/",
        imageSrc: "/assets/88x31/mame.gif"
      },
      {
        label: "the greatest console ever released",
        href: "https://web.archive.org/web/20010709083517/http://www.sega.com/sega/index.jhtml",
        imageSrc: "/assets/88x31/dreamcast.png"
      },
      {
        label: "launch half-life on steam",
        href: "steam://launch/70",
        imageSrc: "/assets/88x31/hl.gif"
      },
      {
        label: "check out my anilist",
        href: "https://anilist.co/user/Coldhanded/animelist",
        imageSrc: "/assets/88x31/anilist.png"
      },
      {
        label: "add me on steam",
        href: "steam://url/SteamIDPage/76561198018982397",
        imageSrc: "/assets/88x31/steam.gif"
      },
      {
        label: "add me on discord",
        copyText: "coldhands",
        imageSrc: "/assets/88x31/discord.gif"
      },
      {
        label: "my pgp key",
        href: "/assets/pgp/public-key.asc",
        imageSrc: "/assets/88x31/pgp.gif"
      }
    ],
    // Set buttons.artwork to false or use one of these selection objects:
    // { mode: "fixed", preset: "nagaraNozomi" } always displays that preset.
    // { mode: "daily", timeZone: "Asia/Shanghai" } chooses once per calendar
    // day in that time zone.
    // { mode: "interval", hours: 6 } chooses every 6 hours on UTC boundaries;
    // hours is an integer, 1..8760.
    // { mode: "visit" } chooses on each page load; consecutive choices may
    // repeat.
    // { mode: "custom", artwork: {
    //   source: "/assets/my-art.png", displayWidthPx: 240,
    //   displayHeightPx: 160, placement: "top-right", badgeOverlapPx: 20
    // } } displays your own image.
    // In custom mode, the image settings live in buttons.artwork.artwork:
    // source: /assets/my-art.png maps to public/assets/my-art.png; HTTP(S)
    // image URLs also work.
    // displayWidthPx/displayHeightPx set the rendered size in CSS pixels.
    // placement accepts "top", "top-left", "top-right", "bottom",
    // "bottom-left", "bottom-right", "left", "right".
    // badgeOverlapPx controls overlap with the badge panel, in CSS pixels.
    // Optional companion is a second image object with source, displayWidthPx,
    // displayHeightPx, and placement: "bottom-left" or "bottom-right".
    // With mode: "daily", "interval", or "visit", add buttons.artwork.presets
    // to limit the pool, e.g. presets: ["catsTote", "nagaraNozomi"]. Use unique
    // preset IDs; omit the field for all presets.
    // An empty presets array is invalid.
    artwork: {
      mode: "fixed",
      preset: "denjiPochitaToast"
      // For mode: "daily" (required). IANA time zone defining the day boundary,
      // e.g. "UTC".
      // timeZone: "America/Toronto",
      // For mode: "daily" or "interval". A non-empty string; changing it
      // produces a different schedule.
      // seed: "entropic-artwork-v1",
      // For mode: "daily", "interval", or "visit". Preset shown without
      // JavaScript; null omits that image.
      // fallback: "nagaraNozomi"
    }
  },
  theme: {
    // theme.appearance groups are colors, fonts, and sizing; supply only the
    // fields you want to override.
    // Optional theme.appearance.fonts example:
    // { asciiFamily: "MyMono", asciiUrl: "/assets/fonts/my-mono.woff2",
    //   asciiFormat: "woff2" }.
    // asciiFamily names the font; asciiUrl points to its file; asciiFormat
    // matches that file's format.
    // Optional theme.appearance.sizing example:
    // { textSize: "14px", textCell: "8px", homeSize: "14px" }.
    // textSize is the ASCII text size; textCell is one character's width;
    // homeSize is the homepage text size.
    // sizing also accepts cjkSize and cjkLinkSize for ordinary and linked CJK
    // glyphs. All sizes are CSS lengths.
    appearance: {
      // theme.appearance.colors values are CSS color strings, e.g. "#93ffd7",
      // "rgb(147 255 215)", "transparent".
      // background applies to inner pages; homeBackground applies to the
      // homepage.
      // Optional particle colors in this same object:
      // particleHome/particleHomeGlow (homepage),
      // particleVolume/particleVolumeGlow (volume pages),
      // particlePage/particlePageGlow (articles).
      colors: {
        background: "#1c1c1c",
        homeBackground: "#1c1c1c",
        foreground: "#fefefe",
        link: "#93ffd7",
        linkHover: "#c7ffe9",
        linkHoverBackground: "#153329",
        particleHome: "#6f8f84",
        particleHomeGlow: "#3a4a45",
        particlePage: "#6f8f84",
        particlePageGlow: "#3a4a45",
        particleVolume: "#6f8f84",
        particleVolumeGlow: "#3a4a45"
      }
    },
    // Optional theme.textmode is a sibling of appearance and effects:
    // { columns: 90, bodyWidth: 80 }.
    // Its fields count character cells: columns (full text grid),
    // bodyWidth (article line width), textIndent (article indentation),
    // articleArtIndent/volumeArtIndent (ASCII artwork start columns), and
    // volumeRightColumn (right-hand alignment column on volume pages).
    // theme.textmode.mobileFitBreakpoint is the maximum viewport width for
    // mobile text fitting, in CSS pixels.
    effects: {
      // theme.effects.particles controls floating background symbols: undefined
      // (defaults), false, or an overrides object.
      // Example particles object:
      // { pages: { home: { desktopCount: 60, mobileCount: 20 } } }.
      // Under particles.pages, "home", "volume", and "article" each accept:
      // desktopCount/mobileCount: particle counts (integers, 0..1000;
      // lower-power devices may use fewer).
      // opacity: random [minimum, maximum] base opacity, e.g. [0.2, 0.5],
      // within 0..1.
      // pointerScale: pointer interaction strength (0..100; 1 is normal, 0
      // removes pointer influence).
      // The following fields go directly in theme.effects.particles, outside
      // pages:
      // chars: symbols to sample, e.g. [".", "*", ":"]; a non-empty array of
      // non-whitespace strings.
      // mobileBreakpoint: viewport cutoff for mobile settings (CSS px); coarse
      // pointers also use those settings.
      // contentSafeWidth: central area avoided when spawning particles on wide
      // volume/article pages (CSS px).
      // pointerInfluenceRadius: radius around the mouse/touch point that
      // affects particles (CSS px).
      // driftX/driftY: random [minimum, maximum] movement in CSS px per motion
      // step; positive means right/down.
      // phaseStep: random [minimum, maximum] brightness-flicker phase advance,
      // in radians per motion step.
      // Example ranges: driftX: [-0.28, 0.28], driftY: [-0.72, -0.2],
      // phaseStep: [0.03, 0.085].
      particles: undefined,
      // theme.effects.homeAsciiGlitch distorts the homepage ASCII banner.
      // Set homeAsciiGlitch to undefined (defaults), false, or an object such
      // as { minIntervalMs: 2000, maxIntervalMs: 8000 }.
      // Fields inside homeAsciiGlitch:
      // minIntervalMs/maxIntervalMs: shortest/longest pause between bursts, in
      // milliseconds (at least 1).
      // frameMinMs/frameMaxMs: shortest/longest duration of each active glitch
      // frame, in milliseconds (at least 1).
      // burstFrameMin/burstFrameMax: number of active frames per burst
      // (integers, 1..1000).
      // mutationRatioMin/mutationRatioMax: character-mutation intensity (0..1);
      // larger values change more characters.
      // lineShiftChance: base chance of horizontal line distortion (0..1).
      homeAsciiGlitch: undefined,
      // CVE circuit signals: undefined keeps the defaults; false makes the banner and timeline static.
      // cycleMs: each route's repeat cycle in milliseconds (1000..120000).
      // Three routes in each circuit run at evenly spaced phases; a larger value slows the motion
      // and increases the pause between signals.
      // signalSize: signal and arrival-node size at default text sizing (integer, 1..6).
      cveCircuit: { cycleMs: 14000, signalSize: 3 }
    }
  },
  // Vercel Web Analytics.
  analytics: true,
  // Web Key Directory: public key discovery by email address.
  wkd: {
    enabled: true,
    // Must match an email UID in the public key; its domain sets the WKD URL.
    email: "sysop@coldhands.net",
    // Repository-relative PUBLIC key export (not a private key). Changes
    // require a rebuild.
    publicKeyPath: "public/assets/pgp/public-key.asc"
  },
  // Keys match src/content/philes/volume-<n>/; override only needed fields.
  // Optional: subtitle, listLabel, entryPrefix, entryLabel ("index"/"year"),
  // reverseEntryNumbers.
  // decoration: "circuit" / "archive" / "study" / "prism" / "life" (default),
  // or false to hide the header artwork. The four illustrations also accept
  // { kind, animated?: boolean, speed?: 0.25..4 }; study adds calendar: { month, day }.
  // phileSort.by: "date"/"order"; direction: "asc"/"desc". postscript: text
  // lines, or [] to hide it.
  volumes: {
    "0": {
      title: "[ Projects ]",
      decoration: "circuit",
      subtitle: "",
      listLabel: "Volume 0 - Projects",
      entryPrefix: "P",
      phileSort: {
        by: "order",
        direction: "asc"
      },
      postscript: [
        "  ──[ EOF ]──────────────────────────────────────────────────────────────────//───",
        "",
        "  Focus is a matter of deciding what things",
        "  you're not going to do.",
        "",
        "  - John Carmack"
      ]
    },
    "1": {
      title: "[ Notes ]",
      decoration: "archive",
      subtitle: "",
      listLabel: "Volume 1 - Notes",
      entryPrefix: "N",
      phileSort: {
        by: "date",
        direction: "desc"
      },
      postscript: [
        "  ──[ EOF ]──────────────────────────────────────────────────────────────────//───",
        "",
        "  I do not always know what I want, but I do know",
        "  what I don't want.",
        "",
        "  - Stanley Kubrick"
      ]
    },
    "2": {
      title: "[ Year-End Wrap-ups ]",
      decoration: {
        kind: "study",
        calendar: {
          month: 12,
          day: 31
        }
      },
      subtitle: "",
      listLabel: "Volume 2 - Year-End Wrap-ups",
      entryLabel: "year",
      phileSort: {
        by: "date",
        direction: "desc"
      },
      postscript: ["  ──[ EOF ]──────────────────────────────────────────────────────────────────//───"]
    }
  }
} as const satisfies EntropicConfig;
