# frozen_string_literal: true

module TestApp
  module Views
    module Posts
      # Exercises Hanami's asset helpers, which need hanami-view and hanami-assets.
      class Media < TestApp::View
        include Phlex::Hanami::Helpers if Hanami.bundled?("hanami-view")

        def view_template
          title { "Media" }
          favicon_tag
          stylesheet_tag "app"
          javascript_tag "app"
          link_to("/posts") { image_tag "logo.png", class: "logo" }
          video_tag "clip.mp4"
          audio_tag { source(src: asset_url("clip.mp3")) }
        end
      end
    end
  end
end
