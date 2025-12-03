# Curupira Template

Mix template for creating client-side applications with CurupiraJS.

**Status:** ✅ **Ready to Use** - Updated for production-ready curupira_js + curupira_web

## What is CurupiraJS?

CurupiraJS is a complete Elixir-to-JavaScript compiler that lets you write frontend applications entirely in Elixir. It includes:

- **curupira_js** - Full Elixir 1.17+ to JavaScript transpiler (88/88 tests passing)
- **curupira_web** - DOM manipulation and browser APIs (13/13 tests passing)

## Installation

**Important:** You must install the template first before you can use `mix template curupira`.

### Step 1: Install the Template

The template is defined in `lib/curupira.ex` with `name: :curupira`. Installing it registers this name with Mix.

#### From Source (Recommended for Development)

```bash
cd packages/curupira_template
mix deps.get
mix template.install
```

This installs the template and makes it available as `mix template curupira` globally.

#### From Hex (When Published)

```bash
mix archive.install hex mix_templates
mix template.install hex curupira
```

### Step 2: Verify Installation

```bash
# List installed templates
mix template

# Should show: curupira - Template for client side rendered frontends using Elixir
```

## Usage

### Create a New Project

**After installing the template**, you can create new projects:

```bash
mix template curupira my_app
cd my_app
```

### Or Use the Test App

The repository includes a working example (no template installation needed):

```bash
cd packages/test_app
mix deps.get
mix curupira_js.build
python3 -m http.server 8000
# Visit http://localhost:8000/html/
```

## Quick Start

**Complete workflow from scratch:**

```bash
# 1. Install the template (one-time setup)
cd packages/curupira_template
mix deps.get
mix template.install

# 2. Create new project (can be done from any directory now)
cd ~/projects  # or wherever you want
mix template curupira my_awesome_app
cd my_awesome_app

# Install dependencies
mix deps.get

# Build JavaScript bundle
mix curupira_js.build

# Or use watch mode (auto-recompile on changes)
mix curupira_js.watch

# Serve the HTML (using Python)
python3 -m http.server 8000

# Open http://localhost:8000/html/ in your browser
```

## What's Included

The template generates a complete, working application:

### Project Structure

```
my_app/
├── lib/
│   └── my_app.ex              # Main application module
├── html/
│   └── index.html             # HTML page with embedded CSS
├── priv/
│   └── static/
│       └── js/
│           └── app.js         # Generated JavaScript (after build)
├── test/
│   ├── test_helper.exs
│   └── my_app_test.exs
├── mix.exs                     # Project configuration
└── readme.org                  # Usage instructions
```

### Files Generated

- **lib/my_app.ex** - Example DOM manipulation with button and event handler
- **html/index.html** - Modern HTML template with embedded CSS and JavaScript loader
- **mix.exs** - Configured with curupira_js compiler and both dependencies
- **readme.org** - Detailed usage instructions and examples
- **test/** - Basic test structure

### Configuration

The template sets up:

```elixir
# mix.exs
def project do
  [
    app: :my_app,
    version: "0.1.0",
    elixir: "~> 1.17",
    compilers: Mix.compilers() ++ [:curupira_js],  # Auto-compile JS
    curupira_js: [
      input: MyApp,                            # Entry module
      output: "priv/static/js/app.js"         # Output bundle
    ]
  ]
end

def deps do
  [
    {:curupira_js, path: "../curupira_script"},
    {:curupira_web, path: "../curupira_web"}
  ]
end
```

## Example Code

The generated app includes a working example with DOM manipulation and event handling:

```elixir
defmodule MyApp do
  @moduledoc """
  Main application module for MyApp.
  """

  alias CurupiraWeb.DOM

  def main do
    IO.puts("Starting MyApp...")
    setup_app()
  end

  defp setup_app do
    case DOM.query_selector("#app") do
      {:ok, app} ->
        # Create heading
        {:ok, heading} = DOM.create_element("h1")
        heading = DOM.set_inner_text(heading, "Welcome to MyApp!")
        heading = DOM.add_class(heading, "title")

        # Create button with event handler
        {:ok, button} = DOM.create_element("button")
        button = DOM.set_inner_text(button, "Click me!")
        button = DOM.on_click(button, fn _event ->
          IO.puts("Button clicked!")
          update_message("Button was clicked!")
        end)

        # Create message element
        {:ok, message} = DOM.create_element("p")
        message = DOM.add_class(message, "message")
        message = DOM.set_inner_text(message, "Click the button above!")

        # Append all to DOM
        app = DOM.append_child(app, heading)
        app = DOM.append_child(app, button)
        DOM.append_child(app, message)
        :ok

      :error ->
        IO.puts("Warning: #app element not found")
        :ok
    end
  end

  defp update_message(text) do
    case DOM.query_selector(".message") do
      {:ok, msg} -> DOM.set_inner_text(msg, text)
      :error -> :ok
    end
  end
end
```

## Features

### What You Can Build

With CurupiraJS and this template, you can build:

- **Interactive Web Apps** - Full DOM manipulation and event handling
- **Form Applications** - With validation and submission
- **Data Visualization** - Using HTML Canvas
- **Real-time Apps** - With HTTP client for API calls
- **UI Components** - Reusable Elixir modules

### Available APIs

**DOM Manipulation (35+ functions):**
- Query and create elements
- Manage classes and styles
- Handle form inputs and checkboxes
- Navigate DOM tree
- Focus and scroll control

**Event Handling (12 handlers + utilities):**
- Click, change, input, submit
- Keyboard events (keydown, keyup)
- Mouse events (enter, leave)
- Focus events (focus, blur)
- Event utilities (preventDefault, stopPropagation)

**Browser Features:**
- HTTP client (GET, POST, PUT, DELETE)
- JSON encode/decode
- Console logging via IO.puts

## Development

### Building

```bash
# One-time build
mix curupira_js.build

# Watch mode (auto-rebuild on file changes)
mix curupira_js.watch

# With Mix compiler (runs on `mix compile`)
mix compile
```

### Testing

```bash
# Run Elixir tests
mix test

# Test in browser
python3 -m http.server 8000
# Visit http://localhost:8000/html/
```

### Project Commands

```bash
# Get dependencies
mix deps.get

# Clean build
mix clean

# Compile everything
mix compile

# Build JavaScript
mix curupira_js.build

# Watch mode
mix curupira_js.watch
```

## Requirements

- **Elixir:** 1.17+
- **Erlang/OTP:** 26+
- **Node.js:** Not required! (Optional for testing JS directly)
- **Browser:** Any modern browser (Chrome 90+, Firefox 88+, Safari 14+, Edge 90+)

## Dependencies

The template uses local path dependencies within the monorepo:

```elixir
{:curupira_js, path: "../curupira_script"}
{:curupira_web, path: "../curupira_web"}
```

When publishing to Hex, these would be:

```elixir
{:curupira_js, "~> 0.33"}
{:curupira_web, "~> 0.1"}
```

## Examples

See the working example app at `packages/test_app/` which demonstrates:

- DOM element creation and manipulation
- Event handling (click events)
- Class management
- Message updates
- Modern HTML/CSS

## Troubleshooting

### Template Not Found

```bash
# Error: mix template curupira not found
# Solution: Install the template first

cd packages/curupira_template
mix deps.get
mix template.install

# Verify installation
mix template
# Should list: curupira - Template for client side rendered frontends using Elixir
```

### JavaScript Not Generated

```bash
# Ensure you've built the bundle
mix curupira_js.build

# Check output location
ls priv/static/js/
# Should see: app.js
```

### Module Not Found

```bash
# Ensure dependencies are installed
mix deps.get

# Clean and recompile
mix clean && mix compile
```

### HTML Not Loading

```bash
# Check you're in the right directory
cd packages/test_app  # or your app

# Serve from project root
python3 -m http.server 8000

# Visit the html/ directory
# http://localhost:8000/html/
```

### File Changes Not Detected

```bash
# Make sure watch mode is running
mix curupira_js.watch

# Check watched directories (should show lib/)
# Only .ex files trigger rebuild (not .exs)
```

## Learning Resources

### Documentation

- **Main README:** [../../readme.org](../../readme.org)
- **CurupiraJS Docs:** [../curupira_script/readme.org](../curupira_script/readme.org)
- **CurupiraWeb Docs:** [../curupira_web/README.md](../curupira_web/README.md)

### Examples

- **Test App:** [../test_app/](../test_app/)
- **Event Examples:** [../curupira_web/examples/](../curupira_web/examples/)

### External

- **Elixir:** https://elixir-lang.org/
- **MDN Web Docs:** https://developer.mozilla.org/

## How It Works

The template system uses [mix_templates](https://hex.pm/packages/mix_templates) to generate new projects.

### Template Registration

The template name is defined in `lib/curupira.ex`:

```elixir
defmodule Curupira do
  use MixTemplates,
    name: :curupira,                    # ← Template name used in `mix template curupira`
    short_desc: "Template for client side rendered frontends using Elixir",
    source_dir: "../template"           # ← Where template files are stored
end
```

When you run `mix template.install`, this module is evaluated and the template is registered globally with the name `:curupira`.

### Template Files

Template files are stored in `template/$PROJECT_NAME$/`:

```
template/
└── $PROJECT_NAME$/
    ├── lib/
    │   └── $PROJECT_NAME$.ex
    ├── html/
    │   └── index.html
    ├── test/
    ├── mix.exs
    └── readme.org
```

Variables like `$PROJECT_NAME$` and `@project_name_camel_case` are automatically replaced when generating a new project.

### Generation Process

1. User runs: `mix template curupira my_app`
2. Mix looks up the registered `:curupira` template
3. Files from `template/$PROJECT_NAME$/` are copied
4. Variables are replaced:
   - `$PROJECT_NAME$` → `my_app`
   - `@project_name_camel_case` → `MyApp`
   - `@project_name` → `:my_app`
5. New project is created in `my_app/` directory

## Contributing

Found a bug or want to improve the template? Contributions welcome!

1. Fork the repository
2. Create a feature branch
3. Test your changes
4. Submit a pull request

## License

MIT License - See [LICENSE](../../LICENSE)

## Links

- **Main Repository:** https://github.com/viglioni/curupira
- **Project README:** [readme.org](../../readme.org)

Part of the [Curupira project](../../readme.org).

---

**Version:** 0.1.0
**Last Updated:** 2025-12-02
**Status:** ✅ Ready to Use
**Test Coverage:** Template generates working apps with all features
