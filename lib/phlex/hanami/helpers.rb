# frozen_string_literal: true

require "hanami/view"
require "hanami/extensions/view/standard_helpers"

# Hanami's helpers return `SafeString`s meant to be interpolated into a template. Marking the class
# as a Phlex safe object lets Phlex emit them without escaping — both through `raw` and, more often,
# as the return value of a block.
Hanami::View::HTML::SafeString.include(Phlex::SGML::SafeObject)

module Phlex
  module Hanami
    # Hanami's standard helper library, for Phlex views that want it.
    #
    # Opt in per base class; it is not included in {View}, because it adds around twenty methods and
    # needs the hanami-view gem, and neither should depend on what happens to be in your Gemfile.
    #
    # @example
    #   module MyApp
    #     class View < Phlex::Hanami::View
    #       include Phlex::Hanami::Helpers
    #     end
    #   end
    #
    #   class Edit < MyApp::View
    #     def view_template
    #       form_for("post", path(:posts)) { |f| f.text_field(:title) + f.submit("Save") }
    #     end
    #   end
    #
    # Most of Hanami's helpers duplicate something Phlex already does better — Phlex escapes by
    # default and is itself a tag builder — so reach for `form_for`, `format_number` and the asset
    # helpers, and write everything else as ordinary Phlex.
    #
    # @api public
    # @since 0.2.0
    module Helpers
      # Hanami's helper library defines two methods Phlex already owns.
      #
      # Both of Hanami's return strings to interpolate; Phlex's write into the output buffer.
      # Letting Hanami's win breaks `raw` silently — the helper's output simply never appears — and
      # `raw` is the method you need in order to emit a helper's result at all.
      #
      # @api private
      # @since 0.2.0
      OVERRIDDEN_METHODS = {
        raw: Phlex::SGML.instance_method(:raw),
        tag: Phlex::HTML.instance_method(:tag),
      }.freeze #: Hash[Symbol, UnboundMethod]

      # Phlex's implementations, mixed back in over Hanami's.
      #
      # A call with no positional argument goes to Hanami's. Phlex's methods always take one, and
      # Hanami's own helpers call a bare `tag` to get their tag builder.
      #
      # @api private
      # @since 0.2.0
      PhlexMethods = ::Module.new do
        OVERRIDDEN_METHODS.each do |name, method|
          define_method(name) do |*args, **options, &block|
            next super(**options, &block) if args.empty?

            method.bind_call(self, *args, **options, &block)
          end
        end
      end #: Module

      # Hanami's markup helpers, writing to the buffer as Phlex's own elements do.
      #
      # Hanami's return a string, which Phlex drops unless it is all a block has to show. These return
      # nil, so `raw(form_for(...))` still writes the form once. A block may write Phlex markup or
      # return a string, as a Phlex block may.
      #
      # @api private
      # @since 0.5.0
      OutputHelpers = ::Module.new do
        %i[
          audio_tag csrf_meta_tags favicon_tag form_for image_tag javascript_tag link_to stylesheet_tag video_tag
        ].each do |name|
          next unless ::Hanami::Extensions::View::StandardHelpers.method_defined?(name)

          define_method(name) do |*args, **options, &block|
            content = block && lambda do |*yielded|
              returned = nil
              written = capture do
                returned = block.call(*yielded)
                nil
              end
              written.empty? ? returned : written.html_safe
            end

            raw(super(*args, **options, &content))
          end
        end
      end #: Module

      # @api private
      # @since 0.2.0
      #: (singleton(::Phlex::SGML)) -> void
      def self.included(view_class)
        view_class.include(::Hanami::Extensions::View::StandardHelpers)
        view_class.include(PhlexMethods)
        view_class.include(OutputHelpers)
      end
    end
  end
end
