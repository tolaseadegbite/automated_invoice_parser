# AGENTS.md — Automated Invoice Parser

## Build / Lint / Test Commands

### Setup & Dev
- `bin/setup` — First-time project setup (installs deps, creates DB, runs migrations)
- `bin/dev` — Start development server with Foreman (Rails + Tailwind + Solid Queue)
- `bin/rails server` — Start server directly (skips background processes)

### Running Tests
Test framework is **Minitest** (not RSpec). All tests live under `test/`.

- `bin/rails test` — Run all tests (excluding system tests)
- `bin/rails test:system` — Run system tests only
- `bin/rails test test/models/invoice_test.rb` — Run a single test file
- `bin/rails test test/models/invoice_test.rb:25` — Run a single test by line number
- `bin/rails db:test:prepare` — Recreate test database before running tests

### Linting & Static Analysis
- `bin/rubocop` — Lint Ruby files (uses `rubocop-rails-omakase` style)
- `bin/rubocop -a` — Auto-correct safe offenses
- `bin/rubocop -A` — Auto-correct all offenses (including unsafe)

### Security Audits
- `bin/brakeman --no-pager` — Scan for Rails security vulnerabilities
- `bin/bundler-audit` — Check gems for known vulnerabilities
- `bin/importmap audit` — Check JavaScript dependencies for vulnerabilities

### Full CI Pipeline
```bash
bin/ci
```
Runs: setup → rubocop → bundler-audit → importmap audit → brakeman → rails test → db:seed:replant

### Database
- `bin/rails db:migrate` — Run pending migrations
- `bin/rails db:rollback` — Roll back the last migration
- `bin/rails db:seed` — Seed the development database
- `bin/rails db:test:prepare` — Prepare test database

### Generators
- `bin/rails g model Invoice amount:decimal status:string` — Generate model + migration + test stub
- `bin/rails g controller invoices` — Generate controller + views + helper + test stub
- `bin/rails g migration AddPaidAtToInvoices paid_at:datetime` — Generate migration only

### Other
- `bin/rails routes` — List all routes
- `bin/rails console` — Open Rails console
- `bin/rails credentials:edit` — Edit encrypted credentials
- `bin/jobs` — Run Solid Queue worker in foreground

---

## Code Style Guidelines

### Imports / Requires
- Use `require_relative` for local files (Ruby stdlib style, not `require` with absolute paths)
- Use `require "library"` for gems (handled by Bundler, no need to call Bundler.setup in app code)
- Do NOT use `require "rails/all"` outside of `config/application.rb`

### Formatting
- **2-space soft tabs** (no tabs, per `rubocop-rails-omakase`)
- No trailing whitespace, no blank lines at end of file
- Max line length: **120 characters**
- One blank line between method definitions
- Use `symbol: value` (JSON-style) hash syntax — never `:symbol => value`
- Use `do...end` for multi-line blocks, `{ }` for single-line blocks
- Prefer single-quoted strings when no interpolation is needed

### Ruby Syntax
- Always use `def method_name` with parentheses for parameters
- Use `return` only when early returning; otherwise rely on implicit return of last expression
- Use `&.` safe navigation operator instead of `try()`
- Use `case`/`when` instead of long `if/elsif` chains
- Prefer `Array(...)` and `Array.wrap(...)` over `[...].flatten` patterns

### Rails Patterns
- Models: inherit from `ApplicationRecord` (which uses `primary_abstract_class`)
- Controllers: inherit from `ApplicationController`
- Jobs: inherit from `ApplicationJob`
- Mailers: inherit from `ApplicationMailer`
- All new `lib/` subdirectories with `.rb` files must be added to `config.autoload_lib` in `config/application.rb`
- Use `strict_loading` for N+1 prevention on associations

### Naming Conventions
| What | Convention | Example |
|------|-----------|---------|
| Files/directories | `snake_case` | `invoice_parser.rb` |
| Classes/Modules | `CamelCase` | `InvoiceParser` |
| Methods | `snake_case` | `parse_invoice` |
| Variables | `snake_case` | `invoice_total` |
| DB columns | `snake_case` | `paid_at` |
| DB tables | `snake_case` (plural) | `invoices` |
| Controllers | `PluralCamelCase` | `InvoicesController` |
| Models | `SingularCamelCase` | `Invoice` |
| Migrations | `CamelCase_snake_case` | `AddPaidAtToInvoices` |
| Fixtures | `snake_case` (plural YAML) | `invoices.yml` |
| Stimulus controllers | snake_case file, CamelCase class | `clipboard_controller.js` → `ClipboardController` |
| Test files | `snake_case` prefixed with `test_` | `test/models/invoice_test.rb` |

### Error Handling
- **Controllers:** Use `rescue_from` at the top of the class for global handling. Use `respond_to` blocks with explicit status codes.
- **Models:** Use Active Record validations (`validates`, `validate`). Raise domain-specific errors from service objects, not from models.
- **Jobs:** Use `retry_on` for transient failures (deadlocks, network), `discard_on` for permanent failures (deserialization errors).
- **General:** Rescue specific exception classes, never `rescue Exception` or bare `rescue`. Use `StandardError` when a broad catch is needed.

### Testing Conventions
- Use Minitest test methods: `test "description" do` or `def test_name`
- Use fixtures (YAML under `test/fixtures/`) for test data — loaded automatically by `fixtures :all` in `test_helper.rb`
- Tests run in parallel via `parallelize(workers: :number_of_processors)` (set in `test_helper.rb`)
- System tests use Capybara + Selenium (configured in `Gemfile`)
- Use `assert_difference`, `assert_raises`, `assert_response`, `assert_redirected_to` Rails assertions
- Prefer `assert_equal expected, actual` (expected first)

### Frontend
- **JavaScript:** Import maps (no Webpack/Node build). Stimulus controllers in `app/javascript/controllers/`. Pin new packages via `bin/importmap pin <package>`.
- **CSS:** Tailwind CSS via `tailwindcss-rails` gem. Custom CSS in `app/assets/stylesheets/application.css` (which uses `@tailwind` directives).
- **Views:** Use `.erb` templates. Use Turbo Drive for navigation, Turbo Streams for live updates.

### Migration Style
- Use `add_column`, `remove_column`, `rename_column` individually per change
- Use `change` method for reversible migrations; use `up`/`down` only when irreversible
- Add `null: false` and `default:` where appropriate
- Index foreign keys explicitly unless using `references`

### Environment
- **Ruby:** `ruby-3.4.7` (`.ruby-version`)
- **Rails:** `~> 8.1.3`
- **Database:** PostgreSQL primary (via `pg` gem); SQLite for Solid Cache, Solid Queue, Solid Cable
- **Deployment:** Kamal (Docker-based), Dockerfile at project root
