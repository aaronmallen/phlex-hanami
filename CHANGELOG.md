# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [v0.5.0] - 2027-01-01

### Changed

- With `Phlex::Hanami::Helpers`, `form_for` and Hanami's other markup helpers write to the page, so they no longer need
  `raw`. `raw(form_for(...))` still works. `form_for` now returns nil, so if you use its result as a string, wrap the
  call in `capture`. A block given to one of these helpers can write Phlex markup.

### Fixed

- Hanami's `favicon_tag`, `image_tag`, `javascript_tag`, `stylesheet_tag`, `video_tag`, `audio_tag`, `link_to` and
  `csrf_meta_tags` work in a view that includes `Phlex::Hanami::Helpers`. Each one raised `ArgumentError`, because it
  calls `tag` with no arguments and got Phlex's `tag` instead of Hanami's tag builder.

## [v0.4.0] - 2026-12-31

### Added

- Support for Phlex 3. Phlex 2 still works. Your next `bundle update` can move the app to Phlex 3, which drops a content
  block passed to `new` without raising, so read the [Phlex 3 upgrade guide] first. To stay on Phlex 2, add
  `gem "phlex", "~> 2"` to your Gemfile.

## [v0.3.1] - 2026-11-11

### Changed

- migrated project to <https://aaronmallen.dev>

## [v0.3.0] - 2026-10-07

### Changed

- A view's `routes`, `path` and `url` now use the app's routes, even in a slice with a routes file of its own. That
  slice's own routes knew only its own names and dropped the prefix it is mounted at, so `path(:posts)` in a slice
  mounted at `/blog` gave `"/posts"`. A view now names the route the way an action does: `path(:blog_posts)` gives
  `"/blog/posts"`. Slices mounted at `"/"` keep their names. With hanami-view bundled, Hanami builds the context, so
  the fix comes with Hanami's next release. ([#7](https://aaronmallen.dev/github-archive/phlex-hanami/issues/7))

### Fixed

- Mail views and layouts follow `config.actions.view_name_inference_base`. A slice that sets it to `"ui.views"` now
  finds `ui.views.mailers.welcome`, `ui.views.layout` and `ui.views.mailers.layout`, where before it looked only
  under `views`. ([#6](https://aaronmallen.dev/github-archive/phlex-hanami/issues/6))

## [v0.2.2] - 2026-09-26

### Added

- A kind for `prop` in `Phlex::Hanami::Props`, as its third argument: `:positional`, `:*` for the leftover
  positional arguments as an Array, or `:**` for the leftover keywords as a Hash. A component can now take
  `prop :attributes, Types::Hash, :**` and pass HTML attributes through to its tag. A view with a `:**` prop receives
  every exposure and request param.
- `prop?`, for a prop the caller can leave out. When they do, it holds `Phlex::Hanami::Props::UNSET` rather than
  `nil`, so a form can use the session's CSRF token by default and none when passed `token: nil`.
- A block on `prop`, which runs on the new instance and coerces the value before the type sees it.
- `reader:`, `writer:` and `predicate:` options on `prop`, each taking `:public`, `:protected` or `:private`. The
  writer checks the value against the type.
- `after_initialize`, which a class can define to run once every prop is set.

### Changed

- A prop whose type accepts `nil`, such as `Types::String.optional` or `NilClass`, is now optional and `nil` when
  left out. It used to be required.
- A default proc now runs on the new instance rather than on its own, so it can read the props declared above it. A
  proc that relied on `self` being the class it was written in needs to change.

## [v0.2.1] - 2026-09-26

### Added

- `Phlex::Hanami::Props`, an opt in `prop` for views and components typed with dry-types. The type coerces as
  well as checks, so a view can turn a request param into an Integer. Literal still works as before.

## [v0.2.0] - 2026-09-10

First stable release by the new maintainer. It shares no code with 0.1.0, so treat an upgrade from 0.1.0 as a move
to a new gem and start from the [usage docs]. The
alpha sections below record each change as it landed. This section gathers them in one place.

### Added

- `Phlex::Hanami::View` and `Phlex::Hanami::Layout`, the base classes for a view and a layout, and
  `Phlex::Hanami::Renderable` for a `Phlex::HTML` base class you already have.
- Auto render. An action renders the Phlex view whose container key matches its own, so
  `MyApp::Actions::Posts::Index` renders `MyApp::Views::Posts::Index` with no `response.render` call and no
  configuration. An action with no matching view renders nothing, so a slice can move to Phlex one action at a time.
- A view receives the exposures and params its `initialize` asks for and drops the rest, so a stray query param does
  not raise. An initializer that takes `**` receives all of it.
- A layout convention: `Views::Layout` in a slice wraps that slice's views. `layout` sets a different one, and
  `layout nil` opts out. The view renders before its layout, so a `content_for` set in the view shows up in the
  layout's `head`.
- The view context in every view and every component under it: `path`, `url`, `asset_url`, `content_for`,
  `csrf_token`, `flash`, `session`, `request` and more. A view reads the same whether or not hanami-view is bundled.
- `t`, which resolves a relative key against the view's container key, so `t(".title")` in
  `MyApp::Views::Posts::Index` looks up `posts.index.title`.
- `Phlex::Hanami::Helpers`, an opt in for Hanami's helper library, such as `form_for` and `format_number`. It needs
  hanami-view. Their output renders as markup rather than escaped twice, and Phlex keeps its own `raw` and `tag`.
- `Phlex::Hanami::Component` for everything below a view, `Phlex::Hanami::Contextual` for a component base class you
  already have, and support for [Phlex kits](https://www.phlex.fun/components/kits.html).
- Phlex views for [hanami-mailer](https://github.com/hanami/mailer), through `Phlex::Hanami::Mailer::View` and
  `Phlex::Hanami::Mailer::Layout`. A mailer renders the view whose container key matches its own, and the gem builds
  the plain text part from the HTML unless the view defines `text_body`.
- `Phlex::Hanami::Testing::ViewHelpers`, for testing a view or a component without a request, and
  `require "phlex/hanami/rspec"` to include them in every example group tagged `type: :view`.
- RBS signatures for the public API, shipped in `sig`.
- Usage docs for every part of the gem, including how it hooks into Hanami and why code reloading needs no extra
  work.

## [v0.2.0-alpha.3] - 2026-09-06

### Added

- `Phlex::Hanami::Component`, the base class for everything below a view. It reads the same view context a view
  does, and has neither a layout nor the `call` contract Hanami renders a view through, so Hanami cannot render one
  by accident.
- `Phlex::Hanami::Contextual`, the view context and the slice on their own, for a component base class you already
  have. `Phlex::Hanami::Renderable` includes it and adds the view half.
- Support for [Phlex kits]. Extend a component namespace with `Phlex::Kit`, include it in a base view, and a view
  calls its components as methods. A kit registers in the slice container as the module, so `slice["components"]`
  returns the kit rather than raising `NoMethodError`.
- `Phlex::Hanami::Testing::ViewHelpers`, for testing a view or a component without a request. `render` renders the
  instance you give it, `view_context` builds the context an action would have, and `view_request` fakes a request
  for the session, the flash and the CSRF token.
- `require "phlex/hanami/rspec"` includes those helpers into every RSpec example group tagged `type: :view`. Under
  any other framework, require `phlex/hanami/testing` and include the module where your view tests run.
- RBS signatures for the public API, shipped in `sig`.
- Documentation for [components](docs/usage/components.md), [testing](docs/usage/testing.md) and
  [responses](docs/usage/responses.md).

[Phlex kits]: https://www.phlex.fun/components/kits.html

## [v0.2.0-alpha.2] - 2026-09-05

### Added

- Phlex views for [hanami-mailer]. A mailer renders the Phlex class whose container key matches its own, so
  `MyApp::Mailers::Welcome` renders `MyApp::Views::Mailers::Welcome` with no configuration.
- `Phlex::Hanami::Mailer::View` and `Phlex::Hanami::Mailer::Layout`, and `Phlex::Hanami::Mailer::Renderable` for an
  existing `Phlex::HTML` base class.
- A plain text alternative part, converted from the rendered HTML by `Phlex::Hanami::Mailer::Text`. Override
  `text_body` on the view to write it by hand.
- A mail layout convention: `Views::Mailers::Layout` in a slice wraps that slice's mail views.
- Usage documentation under [docs/usage](docs/usage/README.md), covering views, layouts, the view context,
  helpers, mailers and how the gem hooks into Hanami.
- `Phlex::Hanami::MailerViewError`, raised when a mailer is paired with a Phlex view that is not a mail view,
  rather than sending a message whose plain text part is markup.

### Changed

- `url` in a view returns a String. Hanami's routes helper returns a `URI`, which Phlex rejects as an attribute
  value, so `a(href: url(:posts))` raised.

### Fixed

- `path` in a mail view raises `Phlex::Hanami::RelativePathError` instead of writing a relative link an email client
  cannot follow.

[hanami-mailer]: https://github.com/hanami/mailer

## [v0.2.0-alpha.1] - 2026-09-04

Initial alpha release by the new maintainer [@aaronmallen](https://aaronmallen.dev/aaron).

## [v0.1.0] - 2024-12-07

Initial release, by the previous maintainer [@stephannv](https://github.com/stephannv).

[Phlex 3 upgrade guide]: https://www.phlex.fun/miscellaneous/v3-upgrade
[usage docs]: https://aaronmallen.dev/github-archive/phlex-hanami/src/branch/main/docs/usage
[Unreleased]: https://aaronmallen.dev/aaron/phlex-hanami/compare/0.5.0...HEAD
[v0.5.0]: https://aaronmallen.dev/aaron/phlex-hanami/compare/0.4.0...0.5.0
[v0.4.0]: https://aaronmallen.dev/aaron/phlex-hanami/compare/0.3.1...0.4.0
[v0.3.1]: https://aaronmallen.dev/aaron/phlex-hanami/src/tag/0.3.1
[v0.3.0]: https://aaronmallen.dev/github-archive/phlex-hanami/compare/0.2.2...0.3.0
[v0.2.2]: https://aaronmallen.dev/github-archive/phlex-hanami/compare/0.2.1...0.2.2
[v0.2.1]: https://aaronmallen.dev/github-archive/phlex-hanami/compare/0.2.0...0.2.1
[v0.2.0]: https://aaronmallen.dev/github-archive/phlex-hanami/compare/0.2.0-alpha.3...0.2.0
[v0.2.0-alpha.3]: https://aaronmallen.dev/github-archive/phlex-hanami/compare/0.2.0-alpha.2...0.2.0-alpha.3
[v0.2.0-alpha.2]: https://aaronmallen.dev/github-archive/phlex-hanami/compare/0.2.0-alpha.1...0.2.0-alpha.2
[v0.2.0-alpha.1]: https://aaronmallen.dev/github-archive/phlex-hanami/releases/tag/0.2.0-alpha.1
[v0.1.0]: https://aaronmallen.dev/github-archive/phlex-hanami/releases/tag/v0.1.0
