# Tech Docs — Network Command Reference

A static command-reference site generated with Ruby. Content lives in YAML files;
the generator renders a single self-contained HTML page (no internet or server required).

## Usage

```bash
ruby generate.rb        # regenerate site/index.html from data/*.yml
```

Then open `site/index.html` in a browser. From Windows that's:

```
C:\Users\Anna\Desktop\Codestuff\Tech_docs\site\index.html
```

Or serve it locally with Ruby's built-in web server:

```bash
ruby -run -e httpd site -p 8080     # then browse to http://localhost:8080
```

## Features

- **Sidebar navigation** — device tabs (Cisco / Juniper / Jetson Nano / Java) with clickable topic sections
- **Live search** — the bar at the top filters all commands for the active device;
  press `/` to jump to it, `Esc` to clear
- **Copy buttons** — hover any command; copy strips the `R1(config)#` prompt so the
  paste is directly runnable
- **Light/dark theme** — follows your OS preference automatically

## Adding content

Each device is a file in `data/`. Structure:

```yaml
id: cisco               # unique slug
name: "Cisco IOS"       # tab / heading label
order: 1                # tab ordering
tagline: "Router & switch command reference"
sections:
  - id: my-section      # unique within the device
    title: "Section Title"
    groups:
      - title: "Group of related commands"
        note: "Optional prose note shown above the commands"
        entries:
          - cmd: "R1(config)# some command"
            desc: "What it does"
```

To add a brand-new device, drop a new `.yml` file in `data/` — it's picked up
automatically. For long-form reference material (concepts, benchmarks, glossary
entries) rather than one-line commands, set `expand: true` on an entry and use
`meta: [{label, value}, ...]` and/or `examples: [{code, result, note}, ...]`
instead of a flat `desc` — it renders as a collapsible box instead of a single row.
